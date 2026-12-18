#!/usr/bin/env bats
# tests/bats/kernel-defaults.bats — the kernel values `--protect-kernel-defaults`
# demands are set by the roles before k3s starts.
#
# With that flag the kubelet no longer sets these sysctls itself: it compares
# each one and refuses to start unless it equals the value below exactly, so a
# fresh node crash-loops (#196). The expected values are the kubelet's own,
# copied from setupKernelTunables in pkg/kubelet/cm/container_manager_linux.go
# and k8s.io/component-helpers/node/util/sysctl (Kubernetes v1.37.4). They are
# literals on purpose: a test that read them from the role would agree with any
# typo in it.

REPO_ROOT="$(cd "$(dirname "$BATS_TEST_FILENAME")/../.." && pwd)"
COMMON_DEFAULTS="${REPO_ROOT}/ansible/roles/common/defaults/main.yml"
SERVER_DEFAULTS="${REPO_ROOT}/ansible/roles/k3s_server/defaults/main.yml"

# sysctl_default <key> — the value common_sysctl sets for it, or `null`.
sysctl_default() { yq -r ".common_sysctl[\"$1\"]" "$COMMON_DEFAULTS"; }

@test "the server still passes --protect-kernel-defaults (else these values are moot)" {
  yq -r '.k3s_extra_server_args' "$SERVER_DEFAULTS" | grep -q -- '--protect-kernel-defaults'
}

@test "common_sysctl sets every kernel value the kubelet demands under --protect-kernel-defaults" {
  missing=()
  while read -r key want; do
    got="$(sysctl_default "$key")"
    [ "$got" = "$want" ] || missing+=("${key}: want ${want}, got ${got}")
  done <<'EOF'
vm.overcommit_memory 1
vm.panic_on_oom 0
kernel.panic 10
kernel.panic_on_oops 1
kernel.keys.root_maxkeys 1000000
kernel.keys.root_maxbytes 25000000
EOF
  printf '%s\n' "${missing[@]}"
  [ "${#missing[@]}" -eq 0 ]
}
