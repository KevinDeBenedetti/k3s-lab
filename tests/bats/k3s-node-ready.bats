#!/usr/bin/env bats
# tests/bats/k3s-node-ready.bats — ansible/roles/k3s_server/files/k3s-node-ready.sh
#
# The script decides whether a provisioning may go on after k3s started. A false
# "Ready" lets the play end on a node whose k3s restarts in a loop (#199); a
# false "not Ready" fails it on a healthy one. It runs here against fakes of the
# node's tools (k3s, systemctl, journalctl) that answer in their real format.

REPO_ROOT="$(cd "$(dirname "$BATS_TEST_FILENAME")/../.." && pwd)"
SCRIPT="${REPO_ROOT}/ansible/roles/k3s_server/files/k3s-node-ready.sh"

setup() {
  BIN="${BATS_TEST_TMPDIR}/bin"
  mkdir -p "$BIN"

  # `k3s kubectl` with the kubelet's own credentials: they name the node, and
  # may read that Node object only.
  fake k3s '
    [[ "$1 $2 $3" == "kubectl --kubeconfig /var/lib/rancher/k3s/agent/kubelet.kubeconfig" ]] ||
      { echo "fake k3s: not the kubelet credentials: $*" >&2; exit 64; }
    if [[ -n "${API_DOWN:-}" ]]; then
      echo "The connection to the server 127.0.0.1:6443 was refused - did you specify the right host or port?" >&2
      exit 1
    fi
    [[ -z "${KUBECTL_WARNS:-}" ]] || echo "$KUBECTL_WARNS" >&2
    case "$*" in
      *" auth whoami "*) printf "system:node:node-a" ;;
      *" get node node-a "*)
        [[ -n "${NODE_STATUS:-}" ]] ||
          { echo "Error from server (NotFound): nodes \"node-a\" not found" >&2; exit 1; }
        printf "%b" "$NODE_STATUS" ;;
      *) echo "Error from server (Forbidden): node \"node-a\" cannot read it: $*" >&2; exit 1 ;;
    esac'

  # The k3s that runs now started at 19:00:00 UTC, and was up at once. systemctl
  # prints a time in the zone of its caller.
  export STARTED_UTC='Wed 2026-12-23 19:00:00 UTC' STARTED_LOCAL='Wed 2026-12-23 20:00:00 CET'
  export ACTIVE=active SUB=running RESTARTS=0
  fake systemctl '
    [[ "$1 $2" == "show k3s" ]] || { echo "fake systemctl: $*" >&2; exit 64; }
    if [[ "${TZ:-}" == UTC ]]; then started="$STARTED_UTC"; else started="$STARTED_LOCAL"; fi
    printf "ActiveState=%s\nSubState=%s\nNRestarts=%s\nExecMainStartTimestamp=%s\nActiveEnterTimestamp=%s\n" \
      "$ACTIVE" "$SUB" "$RESTARTS" "$started" "${UP_UTC:-$started}"'

  export JOURNAL="${BATS_TEST_TMPDIR}/journal"
  : >"$JOURNAL"
  fake journalctl '
    [[ " $* " == *" -u k3s "* ]] || { echo "fake journalctl: $*" >&2; exit 64; }
    lines=1000000
    while [[ $# -gt 0 ]]; do [[ "$1" != -n ]] || lines="$2"; shift; done
    tail -n "$lines" "$JOURNAL"'
  export PATH="${BIN}:${PATH}"
}

# fake <name> <body> — a stub on PATH.
fake() {
  printf '#!/usr/bin/env bash\n%s\n' "$2" >"${BIN}/$1"
  chmod +x "${BIN}/$1"
}

# ago <seconds> <format> — that long before now, in UTC.
ago() { TZ=UTC printf "%($2)T" "$((EPOCHSECONDS - $1))"; }

# ready <status> <heartbeat> [reason: message] — the node's Ready condition.
ready() { export NODE_STATUS="$1\t$2\t${3:-KubeletReady: kubelet is posting ready status}"; }

# What the kubelet reports as long as no network plugin works, flannel included.
NO_NETWORK='KubeletNotReady: container runtime network not ready: NetworkReady=false reason:NetworkPluginNotReady message:Network plugin returns error: cni plugin not initialized'

@test "a node its running k3s reported Ready is Ready" {
  ready True 2026-12-23T19:00:20Z
  run "$SCRIPT"
  [ "$status" -eq 0 ]
  [[ "$output" == *"Node node-a is Ready"* ]]
}

# The API server keeps the last status a kubelet sent. A node that was Ready
# before a restart therefore still reads Ready while its new k3s dies in a loop.
# kubectl tries again when a first request is refused, and logs it all the same.
@test "a warning kubectl prints next to its answer changes nothing" {
  export KUBECTL_WARNS='E1223 19:00:31.114395    9000 memcache.go:381] "Couldn'"'"'t get current server API group list" err="connection refused"'
  ready True 2026-12-23T19:00:20Z
  run "$SCRIPT"
  [ "$status" -eq 0 ]
  [ "$output" = "Node node-a is Ready." ]
}

@test "a Ready reported before the running k3s started is not Ready" {
  ready True 2026-12-23T18:58:00Z
  run "$SCRIPT"
  [ "$status" -eq 1 ]
  [[ "$output" == *"2026-12-23T18:58:00Z"* ]]
  [[ "$output" == *"2026-12-23T19:00:00Z"* ]]
}

# With a k3s_node_ip that no interface has, k3s sets up its network last: it dies
# a second or two after its node reported Ready, every time.
@test "a Ready node does not count before its k3s has stayed up for 30 seconds" {
  ready True "$(ago 4 %FT%TZ)"
  STARTED_UTC="$(ago 90 '%a %F %T UTC')" UP_UTC="$(ago 5 '%a %F %T UTC')" run "$SCRIPT"
  [ "$status" -eq 1 ]
  [[ "$output" == *"has not been up for 30 seconds"* ]]
  STARTED_UTC="$(ago 90 '%a %F %T UTC')" UP_UTC="$(ago 60 '%a %F %T UTC')" run "$SCRIPT"
  [ "$status" -eq 0 ]
}

# Until systemd sees it up again, the time it keeps is that of the last crash's k3s.
@test "a Ready node does not count while its k3s is still starting" {
  ready True 2026-12-23T19:00:20Z
  UP_UTC='Wed 2026-12-23 18:59:00 UTC' ACTIVE=activating SUB=start run "$SCRIPT"
  [ "$status" -eq 1 ]
}

@test "a node that reports it is not Ready is not Ready, with its own reason" {
  ready False 2026-12-23T19:00:20Z "$NO_NETWORK"
  run "$SCRIPT"
  [ "$status" -eq 1 ]
  [[ "$output" == *"cni plugin not initialized"* ]]
}

@test "a node whose kubelet went silent is not Ready" {
  ready Unknown 2026-12-23T19:00:20Z 'NodeStatusUnknown: Kubelet stopped posting node status.'
  run "$SCRIPT"
  [ "$status" -eq 1 ]
  [[ "$output" == *"Kubelet stopped posting node status"* ]]
}

# A kubelet that dies before its first report never registers its node, and
# `kubectl get nodes` then exits 0 with an empty list (#196).
@test "a node the API server does not know is not Ready" {
  run "$SCRIPT"
  [ "$status" -eq 1 ]
  [[ "$output" == *'nodes "node-a" not found'* ]]
}

@test "an API server that does not answer is not Ready" {
  ready True 2026-12-23T19:00:20Z
  API_DOWN=1 run "$SCRIPT"
  [ "$status" -eq 1 ]
  [[ "$output" == *"127.0.0.1:6443 was refused"* ]]
}

@test "a k3s with no known start time is not Ready" {
  ready True 2026-12-23T19:00:20Z
  STARTED_UTC='' run "$SCRIPT"
  [ "$status" -eq 1 ]
}

# start <name> — the log of one k3s start, long enough to push out what precedes it.
start() { seq -f "$1 start-up line %g" 60; }

@test "in a restart loop, the log shown ends at the last stop, with what caused it" {
  export ACTIVE=activating SUB=auto-restart RESTARTS=12
  {
    echo 'time="2026-12-23T18:59:50Z" level=error msg="Shutdown request received: \"the reason of the stop before\""'
    echo 'k3s.service: Deactivated successfully.'
    start last
    echo 'I1223 19:00:09.114395    6394 policy_none.go:47] "Start"'
    echo 'E1223 19:00:09.114723    6394 kubelet.go:1850] "Failed to start ContainerManager" err="[invalid kernel flag: vm/overcommit_memory, expected value: 1, actual value: 0]"'
    echo 'k3s.service: Main process exited, code=exited, status=1/FAILURE'
    echo "k3s.service: Failed with result 'exit-code'."
    echo 'k3s.service: Consumed 4.328s CPU time over 8.758s wall clock time, 259.1M memory peak.'
    echo 'k3s.service: Scheduled restart job, restart counter is at 12.'
    start next
  } >"$JOURNAL"
  run "$SCRIPT"
  [ "$status" -eq 1 ]
  [[ "$output" == *"invalid kernel flag: vm/overcommit_memory"* ]]
  [[ "$output" == *"activating (auto-restart), restarted 12 times"* ]]
  [[ "$output" != *"next start-up line"* ]]
}

# systemd logs the exit code of a failure only: a k3s that shuts itself down and
# exits 0 leaves no "Main process exited" line.
@test "in a restart loop where k3s exits 0, the log shown still ends at the last stop" {
  export ACTIVE=activating SUB=start RESTARTS=4
  {
    start last
    echo 'Error: failed to validate kubelet configuration, error: invalid configuration: maxPods (--max-pods) -5 must not be a negative number'
    echo "k3s.service: Failed with result 'protocol'."
    echo 'k3s.service: Scheduled restart job, restart counter is at 4.'
    start next
  } >"$JOURNAL"
  run "$SCRIPT"
  [ "$status" -eq 1 ]
  [[ "$output" == *"maxPods (--max-pods) -5 must not be a negative number"* ]]
  [[ "$output" != *"next start-up line"* ]]
}

# k3s logs its shutdown for seconds after it has said why it stops, more so on a
# node with workloads.
@test "in a restart loop, the log shown ends with the reason k3s gives for its stop" {
  export ACTIVE=activating SUB=start RESTARTS=24
  {
    start last
    echo 'time="2026-12-23T19:00:27Z" level=error msg="Shutdown request received: \"failed to start networking: unable to initialize network policy controller: error getting node subnet: failed to find interface with specified node ip\""'
    seq -f 'shutdown line %g' 60
    echo 'k3s.service: Deactivated successfully.'
    start next
  } >"$JOURNAL"
  API_DOWN=1 run "$SCRIPT"
  [ "$status" -eq 1 ]
  [[ "${lines[-1]}" == *"failed to find interface with specified node ip"* ]]
}

# A stop from another day explains nothing about a node that is not Ready now,
# even though systemd still counts the restart that followed it.
@test "a k3s that has stayed up shows its last log lines, not an old stop" {
  export RESTARTS=1
  ready False 2026-12-23T19:00:20Z "$NO_NETWORK"
  {
    echo 'last week: the reason of an old crash'
    echo "k3s.service: Failed with result 'exit-code'."
    start current
  } >"$JOURNAL"
  run "$SCRIPT"
  [ "$status" -eq 1 ]
  [[ "$output" == *"current start-up line 60"* ]]
  [[ "$output" != *"old crash"* ]]
}

# The role restarts k3s to load a setting: that stop explains nothing either.
@test "a k3s on its first start shows its last log lines, not the stop before it" {
  export ACTIVE=activating SUB=start RESTARTS=0
  {
    echo 'the k3s that ran before'
    echo 'k3s.service: Deactivated successfully.'
    start current
  } >"$JOURNAL"
  API_DOWN=1 run "$SCRIPT"
  [ "$status" -eq 1 ]
  [[ "$output" == *"current start-up line 60"* ]]
  [[ "$output" != *"ran before"* ]]
}

@test "a Ready node shows no log" {
  ready True 2026-12-23T19:00:20Z
  start current >"$JOURNAL"
  run "$SCRIPT"
  [ "$status" -eq 0 ]
  [ "${#lines[@]}" -eq 1 ]
}

# With flannel off, the network plugin is installed after the play. Until then the
# kubelet reports that its network is missing, which is all it may report.
@test "without a network plugin, a node that only misses its network is enough" {
  ready False 2026-12-23T19:00:20Z "$NO_NETWORK"
  run "$SCRIPT" --no-cni
  [ "$status" -eq 0 ]
  [[ "$output" == *"cni plugin not initialized"* ]]
}

@test "without a network plugin, a node that misses anything else still fails" {
  ready False 2026-12-23T19:00:20Z "KubeletNotReady: [container runtime is down, ${NO_NETWORK#*: }]"
  run "$SCRIPT" --no-cni
  [ "$status" -eq 1 ]
  [[ "$output" == *"container runtime is down"* ]]
}

@test "without a network plugin, an old report or a k3s just started still fails" {
  ready False 2026-12-23T18:58:00Z "$NO_NETWORK"
  run "$SCRIPT" --no-cni
  [ "$status" -eq 1 ]
  ready False "$(ago 4 %FT%TZ)" "$NO_NETWORK"
  STARTED_UTC="$(ago 90 '%a %F %T UTC')" UP_UTC="$(ago 5 '%a %F %T UTC')" run "$SCRIPT" --no-cni
  [ "$status" -eq 1 ]
}

# A run limited to one tag restarts k3s too, and must then wait for the node.
@test "the role waits for the node under every tag that restarts k3s" {
  tasks="${REPO_ROOT}/ansible/roles/k3s_server/tasks/main.yml"
  restart="$(yq -r '.[] | select(.name == "Restart k3s*") | .tags | sort | join(",")' "$tasks")"
  wait="$(yq -r '.[] | select(.name == "Wait for the node to be Ready") | .tags | sort | join(",")' "$tasks")"
  [ -n "$restart" ]
  [ "$wait" = "$restart" ]
}

# k3s may need the tunnel to start (k3s_node_ip, k3s_flannel_iface): set up after
# it, the tunnel would never come, since the wait stops the play first. And in a
# play before, not a role before: the wireguard handler restarts the tunnel when
# its play ends, on a first install under the k3s that was just installed.
@test "the playbooks set the tunnel up in a play before the one that installs k3s" {
  for book in site k3s-server; do
    plays="$(yq -r '.[] | (.roles // []) | join("+")' "${REPO_ROOT}/ansible/playbooks/${book}.yml" | paste -sd' ' -)"
    echo "${book}: ${plays}"
    [[ " ${plays%%k3s_server*}" == *" wireguard "* ]]
  done
}
