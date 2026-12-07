#!/usr/bin/env bats
# tests/bats/check-scripts-help.bats — `--help` of every scripts/check-*.sh
#
# Each script's --help prints its header comment, whole: the lines between its
# first two `# ====…` rules, without the `# `. A hard-coded line range
# (`sed -n '2,24p'`) drifted from the header it was cut for: it printed a rule,
# and a header that grew would have lost its last lines.

REPO_ROOT="$(cd "$(dirname "$BATS_TEST_FILENAME")/../.." && pwd)"

@test "every check script's --help prints its whole header, without the rules" {
  local script header rules wrong=()
  for script in "${REPO_ROOT}"/scripts/check-*.sh; do
    mapfile -t rules < <(grep -n -E '^# ={10,}' "$script" | cut -d: -f1)
    header=""
    if [ "${#rules[@]}" -ge 2 ]; then
      header="$(sed -n "$((rules[0] + 1)),$((rules[1] - 1))p" "$script" | sed -E 's/^# ?//')"
    fi
    run "$script" --help
    if [ -z "$header" ] || [ "$status" -ne 0 ] || [ "$output" != "$header" ]; then
      wrong+=("$(basename "$script")")
    fi
  done
  [ "${#wrong[@]}" -eq 0 ] || { printf 'wrong --help: %s\n' "${wrong[@]}"; false; }
}
