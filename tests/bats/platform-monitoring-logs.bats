#!/usr/bin/env bats
# tests/bats/platform-monitoring-logs.bats — The log shipper of charts/platform-monitoring
#
# Grafana Alloy replaced the end-of-life promtail subchart on 2026-11-25. Its
# whole pipeline is one string in values.yaml, which no linter here reads: a
# wrong push URL or a missing mount renders fine and ships nothing. These tests
# freeze the parts of it that fail silently.
#
# Offline on purpose: they read Chart.yaml, Chart.lock and values.yaml, never a
# render, because the vendored subcharts (`charts/**/charts/*.tgz`) are
# gitignored and absent from a clean checkout.

REPO_ROOT="$(cd "$(dirname "$BATS_TEST_FILENAME")/../.." && pwd)"
CHART="${REPO_ROOT}/charts/platform-monitoring"

setup() {
  source "${REPO_ROOT}/lib/chart-deps.sh"
}

alloy_config() {
  yq -r '.alloy.alloy.configMap.content' "${CHART}/values.yaml"
}

@test "the log shipper is alloy, in Chart.yaml and in Chart.lock alike" {
  run chart_dep_names "${CHART}/Chart.yaml"
  [[ $'\n'"$output"$'\n' == *$'\n'alloy$'\n'* ]]
  [[ "$output" != *promtail* ]]
  # A Chart.lock left behind makes `helm dependency build` fail on every check.
  run yq -r '.dependencies[].name' "${CHART}/Chart.lock"
  [[ $'\n'"$output"$'\n' == *$'\n'alloy$'\n'* ]]
  [[ "$output" != *promtail* ]]
}

@test "no values are left under the removed promtail key" {
  # Helm ignores values for a subchart that is not declared: a leftover block
  # would read as configuration and configure nothing.
  run yq -r '.promtail // "absent"' "${CHART}/values.yaml"
  [ "$output" = "absent" ]
}

@test "alloy pushes to the Loki subchart by its short name" {
  # `fullnameOverride: loki` names the service; a namespace-qualified URL only
  # resolves when the chart is installed into that namespace.
  [ "$(yq -r '.loki.fullnameOverride' "${CHART}/values.yaml")" = "loki" ]
  run alloy_config
  [[ "$output" == *'url = "http://loki:3100/loki/api/v1/push"'* ]]
}

@test "the alloy config carries no template braces" {
  # The alloy chart renders the config through `tpl`: a `{{` in it is evaluated
  # as a Helm template, or fails the render.
  run alloy_config
  [ -n "$output" ]
  [[ "$output" != *'{{'* ]]
}

@test "the path alloy tails is mounted from the node, read-only" {
  run alloy_config
  [[ "$output" == *'/var/log/pods/'* ]]
  [ "$(yq -r '.alloy.controller.volumes.extra[] | select(.name == "pods") | .hostPath.path' "${CHART}/values.yaml")" = "/var/log/pods" ]
  [ "$(yq -r '.alloy.alloy.mounts.extra[] | select(.name == "pods") | .mountPath' "${CHART}/values.yaml")" = "/var/log/pods" ]
  [ "$(yq -r '.alloy.alloy.mounts.extra[] | select(.name == "pods") | .readOnly' "${CHART}/values.yaml")" = "true" ]
}

@test "the alloy container declares requests and a memory limit" {
  # scripts/check-resource-limits.sh asserts this on the render, in CI; this is
  # its offline copy for the one container this chart sizes itself.
  [ "$(yq -r '.alloy.alloy.resources.requests.cpu' "${CHART}/values.yaml")" != "null" ]
  [ "$(yq -r '.alloy.alloy.resources.requests.memory' "${CHART}/values.yaml")" != "null" ]
  [ "$(yq -r '.alloy.alloy.resources.limits.memory' "${CHART}/values.yaml")" != "null" ]
}

@test "the shipper, Loki and Grafana agree on the tenant" {
  # With auth_enabled, Loki refuses a push or a query that carries no tenant
  # (401 no org id): the shipper and the datasource must both send one, or
  # neither may. The defaults ship a single-tenant Loki.
  local auth datasource
  auth="$(yq -r '.loki.loki.auth_enabled' "${CHART}/values.yaml")"
  datasource="$(cat "${CHART}/templates/grafana-loki-datasource.yaml")"
  # The attribute, not the word: a comment may name it.
  run bash -c "yq -r '.alloy.alloy.configMap.content' '${CHART}/values.yaml' | grep -cE '^[[:space:]]*tenant_id[[:space:]]*='"
  if [ "$auth" = "true" ]; then
    [ "$output" -ge 1 ]
    [[ "$datasource" == *'X-Scope-OrgID'* ]]
  else
    [ "$auth" = "false" ]
    [ "$output" = "0" ]
    [[ "$datasource" != *'X-Scope-OrgID'* ]]
  fi
}

@test "Loki defaults to a single tenant" {
  # The common single-node choice. A cluster that turns multi-tenancy on sets
  # a tenant in the shipper and the datasource too (test above).
  [ "$(yq -r '.loki.loki.auth_enabled' "${CHART}/values.yaml")" = "false" ]
}

# scripts/check-alloy-config.sh hands the config string to `alloy validate`.
# These tests replace Alloy with a stub (ALLOY_BIN): the real parse runs in CI.

stub_alloy() {
  # Records its arguments and a copy of the file it was asked to validate,
  # then exits with STUB_EXIT.
  local stub="${BATS_TEST_TMPDIR}/alloy"
  cat >"$stub" <<STUB
#!/usr/bin/env bash
printf '%s\n' "\$@" >"${BATS_TEST_TMPDIR}/args"
cp "\${@: -1}" "${BATS_TEST_TMPDIR}/validated.alloy"
exit \${STUB_EXIT:-0}
STUB
  chmod +x "$stub"
  echo "$stub"
}

@test "check-alloy-config validates the chart's alloy config, verbatim" {
  ALLOY_BIN="$(stub_alloy)" run "${REPO_ROOT}/scripts/check-alloy-config.sh"
  [ "$status" -eq 0 ]
  [ "$(head -1 "${BATS_TEST_TMPDIR}/args")" = "validate" ]
  alloy_config >"${BATS_TEST_TMPDIR}/expected.alloy"
  cmp "${BATS_TEST_TMPDIR}/expected.alloy" "${BATS_TEST_TMPDIR}/validated.alloy"
}

@test "check-alloy-config fails when alloy rejects the config" {
  STUB_EXIT=1 ALLOY_BIN="$(stub_alloy)" run "${REPO_ROOT}/scripts/check-alloy-config.sh"
  [ "$status" -ne 0 ]
  [[ "$output" == *'does not validate'* ]]
}

@test "check-alloy-config fails when the chart has no alloy config" {
  # An empty string would validate as an empty pipeline.
  local chart="${BATS_TEST_TMPDIR}/chart"
  mkdir -p "$chart"
  echo 'alloy: {}' >"${chart}/values.yaml"
  CHART_DIR="$chart" ALLOY_BIN="$(stub_alloy)" run "${REPO_ROOT}/scripts/check-alloy-config.sh"
  [ "$status" -ne 0 ]
  [[ "$output" == *'no alloy.alloy.configMap.content'* ]]
  [ ! -e "${BATS_TEST_TMPDIR}/args" ]
}
