#!/usr/bin/env bash
# =============================================================================
# k3s-node-ready.sh — is this node Ready, as reported by the k3s that runs now?
#
# Run on the node by the k3s_server role (ansible.builtin.script), which retries
# it until it exits 0.
#
# An API server that answers proves nothing about the node. A kubelet that
# refuses to start takes k3s down with it, systemd starts k3s again, and between
# two crashes `kubectl get nodes` exits 0 all the same (#199):
#   - on a fresh install with no node at all, since the kubelet dies before it
#     registers one;
#   - on a node that worked before with Ready, since the API server keeps the
#     last status it was sent. `kubectl wait --for=condition=Ready` takes it too.
# So the status must also be newer than the k3s process. And k3s must have stayed
# up for a while: one that cannot set up its network (a k3s_node_ip that no
# interface has) dies a second or two after its node reported Ready, every time.
# All these times come from this node's clock.
#
# Usage:  k3s-node-ready.sh [--no-cni]
#         --no-cni: the network plugin is installed later, and the node cannot
#         be Ready before that. Its network is then all it may miss.
# Output: one line on the node; when it is not up, then the state of k3s and the
#         end of its log.
# Exit:   0 the node is up, 1 it is not.
# =============================================================================
set -euo pipefail
export LC_ALL=C

# The kubelet's own credentials. They name the node, whatever --node-name or
# --with-node-id made of its host name, and may read that Node object only.
# Its last line is the answer, or the error: warnings can come before.
kubectl() {
  k3s kubectl --kubeconfig /var/lib/rancher/k3s/agent/kubelet.kubeconfig \
    --request-timeout=5s "$@" 2>&1
}

# prop <name> — a property of the k3s unit; a time is printed in UTC.
prop() { TZ=UTC systemctl show k3s -p "$1" | sed -n "s/^$1=//p"; }

# since <name> — a time of the k3s unit, written as in the node status so that the
# two compare as text: "Wed 2026-12-23 19:00:00 UTC" becomes 2026-12-23T19:00:00Z.
since() {
  [[ "$(prop "$1")" =~ ([0-9]{4}-[0-9]{2}-[0-9]{2})\ ([0-9]{2}:[0-9]{2}:[0-9]{2}) ]] &&
    echo "${BASH_REMATCH[1]}T${BASH_REMATCH[2]}Z"
}

# stayed_up <seconds> — has systemd seen k3s up for that long?
stayed_up() {
  [[ "$(prop ActiveState)" == active &&
    "$(since ActiveEnterTimestamp)" < "$(TZ=UTC printf '%(%FT%TZ)T' "$((EPOCHSECONDS - $1))")" ]]
}

# not_ready <reason> — print it with the state and the log of k3s; exit 1.
not_ready() {
  local restarts loop=0
  restarts="$(prop NRestarts)"
  if ((restarts > 0)) && ! stayed_up 30; then loop=1; fi
  echo "$1"
  echo "k3s is $(prop ActiveState) ($(prop SubState)), restarted $restarts times."
  # The last lines of a k3s that restarts in a loop are those of its next start.
  # End at its last stop instead: systemd logs one of these two lines for every
  # stop, whatever the exit code. Or at the reason, when k3s gives one before it
  # shuts down: what it logs after that would only push the reason out.
  journalctl -u k3s -n 3000 -o cat --no-pager |
    awk -v loop="$loop" '
      { line[NR] = $0 }
      loop && /Shutdown request received: / { why = NR }
      loop && /^k3s\.service: (Failed with result|Deactivated successfully)/ { stop = why ? why : NR; why = 0 }
      END {
        print "The end of its log" (stop ? " before its last stop" : "") " (journalctl -u k3s):"
        last = stop ? stop : NR
        for (i = last > 20 ? last - 19 : 1; i <= last; i++) print "  " line[i]
      }'
  exit 1
}

user="$(kubectl auth whoami -o jsonpath='{.status.userInfo.username}')" ||
  not_ready "Cannot ask the API server as this node: ${user##*$'\n'}"
node="${user##*system:node:}"

condition="$(kubectl get node "$node" -o jsonpath='{range .status.conditions[?(@.type=="Ready")]}{.status}{"\t"}{.lastHeartbeatTime}{"\t"}{.reason}{": "}{.message}{end}')" ||
  not_ready "Cannot read node $node: ${condition##*$'\n'}"
IFS=$'\t' read -r ready reported why <<<"${condition##*$'\n'}"

# Read after the status: had k3s restarted in between, the start is the newer one.
started="$(since ExecMainStartTimestamp)" || not_ready "k3s is not running."

# What the kubelet reports without a network plugin. It would put a second reason
# next to this one in brackets.
no_network="KubeletNotReady: container runtime network not ready:"

if [[ ! "$reported" > "$started" ]]; then
  not_ready "Node $node has not reported since k3s started, at $started. Its last status: ${reported:-none}."
elif [[ "$ready" != True ]] && ! [[ "${1:-}" == --no-cni && "$why" == "$no_network"* ]]; then
  not_ready "Node $node is not Ready. $why"
elif ! stayed_up 30; then
  not_ready "Node $node reports, but k3s has not been up for 30 seconds yet."
elif [[ "$ready" == True ]]; then
  echo "Node $node is Ready."
else
  echo "Node $node reports, and waits for its network plugin. $why"
fi
