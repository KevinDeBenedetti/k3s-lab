#!/usr/bin/env bash
# =============================================================================
# check-alloy-config.sh — Parse the Alloy pipeline of charts/platform-monitoring
# with the Alloy release the alloy subchart ships.
#
# Why this check exists: the log shipper's whole pipeline is one string in
# values.yaml (`alloy.alloy.configMap.content`). check-yaml sees a string and
# `helm template` renders it verbatim, so a syntax error or a misspelt
# component passes every other check and only shows up when the DaemonSet
# crash-loops on a cluster. `alloy validate` fails on syntax errors, missing
# components, name conflicts, and missing or unknown properties; it does not
# run the pipeline (a wrong URL or label still passes).
#
# The Alloy version is the appVersion of the alloy chart locked in Chart.lock
# (the vendored .tgz files are gitignored), so a subchart bump checks the
# config against the new release on its own. The binary comes from the GitHub
# release, checked against its SHA256SUMS.
#
# Usage:
#   scripts/check-alloy-config.sh
#
# Environment:
#   ALLOY_BIN  an alloy binary to use instead of downloading one
#   CHART_DIR  the chart to read (default: charts/platform-monitoring)
# =============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# shellcheck source=../lib/log.sh
source "$REPO_ROOT/lib/log.sh"
# shellcheck source=../lib/chart-deps.sh
source "$REPO_ROOT/lib/chart-deps.sh"

CHART_DIR="${CHART_DIR:-$REPO_ROOT/charts/platform-monitoring}"

case "${1:-}" in
  "") ;;
  -h|--help) awk 'NR > 1 { if (/^# ={10,}/) { if (++rule == 2) exit; next } sub(/^# ?/, ""); print }' "${BASH_SOURCE[0]}"; exit 0 ;;
  *) log_error "Unknown option: $1"; exit 2 ;;
esac

# A throwaway Helm repository config and cache, which also holds the config
# and the Alloy download, removed on exit (chart_deps_isolate owns the EXIT
# trap). Without it, `helm show chart --repo` below checks the chart against
# every repository of the caller's own Helm and fails on one whose index was
# never fetched ("no cached repo found"): it did on a workstation, while CI,
# with no repository configured, passed.
chart_deps_isolate alloy-config-check
WORK_DIR="$CHART_DEPS_HOME"

# ─── Extract ────────────────────────────────────────────────────────────────
CONFIG="$WORK_DIR/config.alloy"
yq -r '.alloy.alloy.configMap.content // ""' "$CHART_DIR/values.yaml" >"$CONFIG"
if ! grep -q '[^[:space:]]' "$CONFIG"; then
  log_error "no alloy.alloy.configMap.content in $CHART_DIR/values.yaml"
  exit 1
fi

# ─── Alloy ──────────────────────────────────────────────────────────────────
install_alloy() {
  local lock="$CHART_DIR/Chart.lock" chart_version repo app os arch asset base
  chart_version="$(yq -r '.dependencies[] | select(.name == "alloy") | .version' "$lock")"
  repo="$(yq -r '.dependencies[] | select(.name == "alloy") | .repository' "$lock")"
  app="$(helm show chart alloy --repo "$repo" --version "$chart_version" | yq -r '.appVersion')"
  log_info "alloy subchart ${chart_version} ships ${app}"

  os="$(uname -s | tr '[:upper:]' '[:lower:]')"
  case "$(uname -m)" in
    x86_64|amd64) arch=amd64 ;;
    arm64|aarch64) arch=arm64 ;;
    *) log_error "no alloy release for $(uname -m)"; exit 1 ;;
  esac
  asset="alloy-${os}-${arch}.zip"
  base="https://github.com/grafana/alloy/releases/download/${app}"
  (
    cd "$WORK_DIR"
    curl -fsSLO "${base}/${asset}"
    curl -fsSLO "${base}/SHA256SUMS"
    # The archive must be listed in the release's checksums, and match.
    grep " ${asset}\$" SHA256SUMS >"${asset}.sha256"
    if command -v sha256sum >/dev/null; then
      sha256sum -c "${asset}.sha256"
    else
      shasum -a 256 -c "${asset}.sha256"
    fi
    unzip -q "$asset"
  )
  ALLOY="$WORK_DIR/alloy-${os}-${arch}"
  chmod +x "$ALLOY"
}

# install_alloy sets ALLOY. It is called neither in a command substitution nor
# after `||`: set -e is off in both, and a checksum mismatch would go through.
ALLOY="${ALLOY_BIN:-}"
if [ -z "$ALLOY" ]; then
  install_alloy
fi

# ─── Validate ───────────────────────────────────────────────────────────────
if ! "$ALLOY" validate "$CONFIG"; then
  log_error "alloy.alloy.configMap.content in $CHART_DIR/values.yaml does not validate"
  exit 1
fi
log_ok "the alloy config of $(basename "$CHART_DIR") validates"
