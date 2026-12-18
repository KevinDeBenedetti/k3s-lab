#!/usr/bin/env bats
# tests/bats/k3s-installer-checksum.bats — the get.k3s.io pin of both k3s roles
#
# The server and agent roles download the same installer script and verify it
# against their own `k3s_installer_checksum` default. A digest refreshed in only
# one of them fails the agent play after the server play has already succeeded,
# so the two defaults must stay identical, and each must keep the form the
# roles assert (sha256:<64 hex>). Whether the digest matches today's script
# needs the network and is checked by hand (see the history comment above the
# value in ansible/roles/k3s_server/defaults/main.yml).

REPO_ROOT="$(cd "$(dirname "$BATS_TEST_FILENAME")/../.." && pwd)"
SERVER_DEFAULTS="${REPO_ROOT}/ansible/roles/k3s_server/defaults/main.yml"
AGENT_DEFAULTS="${REPO_ROOT}/ansible/roles/k3s_agent/defaults/main.yml"

checksum() { yq -r '.k3s_installer_checksum' "$1"; }

@test "the server role pins the installer as sha256:<64 hex>" {
  [[ "$(checksum "$SERVER_DEFAULTS")" =~ ^sha256:[0-9a-f]{64}$ ]]
}

@test "the agent role pins the installer as sha256:<64 hex>" {
  [[ "$(checksum "$AGENT_DEFAULTS")" =~ ^sha256:[0-9a-f]{64}$ ]]
}

@test "the server and agent roles pin the same installer" {
  server="$(checksum "$SERVER_DEFAULTS")"
  agent="$(checksum "$AGENT_DEFAULTS")"
  [ "$server" = "$agent" ]
}
