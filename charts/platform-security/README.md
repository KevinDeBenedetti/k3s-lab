# platform-security

Runtime security and admission control: Falco, Tetragon, Trivy Operator and
Kyverno, plus six Kyverno cluster policies this chart owns.

| | |
|---|---|
| Subcharts | `falco` [`9.2.2`](https://falcosecurity.github.io/charts), `falcosidekick` [`0.14.3`](https://falcosecurity.github.io/charts), `tetragon` [`1.8.0`](https://helm.cilium.io), `trivy-operator` [`0.39.0`](https://aquasecurity.github.io/helm-charts), `kyverno` [`3.10.0`](https://kyverno.github.io/kyverno/) |
| Namespace (convention) | `security` — set at install time; this chart neither creates nor enforces it |
| Per-cluster overrides | `<your-repo>/platform/security/values.yaml` |

## Installing on a cluster without the Kyverno CRDs

The six ValidatingPolicies below and the Kyverno engine that evaluates them
cannot be created by the same Helm release on a cluster that does not already
have the Kyverno CRDs. Helm builds and validates **every** rendered manifest
against the API server before applying any of it, so a `ValidatingPolicy`
whose kind is not yet registered fails the whole install:

```
no matches for kind "ValidatingPolicy" in version "policies.kyverno.io/v1"
ensure CRDs are installed first
```

This is not a packaging mistake here: Kyverno delivers its CRDs through a
`crds` subchart rendered from `templates/` rather than from a `crds/`
directory — deliberately, since Helm never upgrades what it finds in `crds/`.
Upstream answers the same constraint by publishing `kyverno` and
`kyverno-policies` as two separate charts.

So on a **blank** cluster, install in two steps:

```bash
helm install security . --set kyvernoPolicies.enabled=false
helm upgrade security . --reuse-values --set kyvernoPolicies.enabled=true
```

`kyvernoPolicies.enabled` defaults to **`true`** on purpose: everywhere the
CRDs already exist — re-installs, upgrades, and ArgoCD, which retries until
they do — the policies must ship with the chart. A security chart that
silently enforces nothing is a worse outcome than one that fails loudly. The
`platform-deployment` umbrella is the one place that flips it to `false`, for
its first install only, and its `NOTES.txt` says so every time.

> [!IMPORTANT]
> **The six Kyverno policies default to `Audit`, not `Enforce`.** They record
> violations in a PolicyReport and let the pod through. Nothing is rejected at
> admission until you set `kyvernoPolicies.failureAction: Enforce`.
>
> This was the reverse until 2026-08-05, when an audit found the policies had
> shipped hardcoded to `Enforce` while being installed on no cluster at all — so
> the setting had never been exercised against a real workload. `Audit` first is
> the only way to learn what a cluster actually violates before it starts losing
> pods over it.

## Kyverno policies

All six are `ValidatingPolicy` (`policies.kyverno.io/v1`, CEL expressions),
gated collectively on `kyverno.enabled` **and** `kyvernoPolicies.enabled` — the
engine and the policies are separate switches, for the reason above. Their
action comes from a single value:

```yaml
kyvernoPolicies:
  failureAction: Audit   # or Enforce
```

It renders into each policy's `spec.validationActions`: `[Audit]`, or `[Deny]`
for `Enforce`. Until #140 they were legacy `kyverno.io/v1` `ClusterPolicy`
objects, which Kyverno 1.20 no longer executes; the pinned Kyverno (1.18.1)
already serves `policies.kyverno.io/v1`, so the move needed no engine bump.
`tests/bats/kyverno-policies.bats` evaluates every policy with the Kyverno CLI
against `tests/fixtures/kyverno/`, which is what proves they still run.

> [!IMPORTANT]
> **Upgrading from 0.25 or earlier:** a cluster whose ArgoCD AppProject
> whitelists cluster-scoped kinds must add `policies.kyverno.io/ValidatingPolicy`
> to `clusterResourceWhitelist`. Without it the policies are refused and the
> Application stays `OutOfSync`/`Healthy` — the August 2026 failure below. The
> old ClusterPolicies are removed by the upgrade, as resources the release no
> longer renders.

The old value key
`kyvernoPolicies.validationFailureAction` was a deprecated alias until
2026-08-20; it is now **rejected** with an explicit error rather than ignored,
since Helm would otherwise drop the unknown key in silence and revert the
install to the default.

### Checking the policies actually landed

```bash
scripts/check-kyverno-crds.sh              # CRDs + the policies really exist
scripts/check-kyverno-crds.sh --crds-only  # installability only
```

Rendering six policies is not the same as having six policies. The chart can be
correct, the render valid, and the cluster still hold none of them — either
because the Kyverno CRDs are not installed yet (the first-install order below),
or because something upstream refused the kind. The second is not theoretical:
in August 2026 the ArgoCD AppProject did not whitelist `kyverno.io/ClusterPolicy`
(the kind they had then) and rejected all six for 32 hours, with the Application reporting
`OutOfSync`/`Healthy` throughout. This script is the only check here that looks
at a cluster, so it is the only one that can tell the difference.

### Going from Audit to Enforce

Deploy with `Audit`, let the background scan run, then read what actually
violates:

```bash
kubectl get policyreport -A
kubectl get clusterpolicyreport
```

Fix or exclude each violation, then flip to `Enforce`. Treat it as a per-policy
decision rather than one switch for the whole set — `require-ro-rootfs` and
`require-non-root` are the two that most workloads fail first, and they can stay
on `Audit` long after the other four are enforced. Per-policy overrides go
through Kyverno's own `failureActionOverrides`, alongside `failureAction` on
the rule's `validate` block.

Every policy carries its **own** exclusion list — they are not uniform, and the
differences are deliberate: each one exempts exactly the platform namespaces
whose components cannot satisfy that particular rule. `kube-system` and
`kyverno` are the only two excluded everywhere.

| Policy | Requires | Also excluded |
|---|---|---|
| `disallow-latest-tag` | an explicit image tag, not `:latest` | — |
| `disallow-privilege-escalation` | `allowPrivilegeEscalation: false` | `vault` |
| `require-non-root` | `securityContext.runAsNonRoot: true` | `argocd`, `vault`, `ingress` |
| `require-pod-resources` | CPU and memory requests and a memory limit, on containers and init containers (a CPU limit is optional) | `argocd`, `cert-manager`, `external-secrets`, `vault` |
| `restrict-capabilities` | all capabilities dropped | `argocd`, `vault`, `ingress`, `cert-manager`, `monitoring` |
| `require-ro-rootfs` | read-only root filesystem | `argocd`, `vault`, `monitoring`, `external-secrets`, `cert-manager`, `ingress` |

Read that column as a map of which components fall short of which control: the
further down the table, the more of the platform has to be exempted. The lists
live in the policy templates, so widening one means editing the template, not
the values.

One exemption is not a namespace: `require-pod-resources` (and
`scripts/check-resource-limits.sh`, its CI mirror) skips the `mount-bpf-fs`
init container of `quay.io/cilium/tetragon`. Tetragon 1.8 renders it when the
agent is not privileged (the default), and its chart offers no key for its
resources. A regular container of that name, or that init container from
another registry, is still checked.

There is no per-policy toggle: either switch set to `false` removes all six —
`kyvernoPolicies.enabled: false` keeps the engine and drops the policies,
`kyverno.enabled: false` drops both.

## The other three tools

- **Falco** (`modern_ebpf` driver) — syscall-level runtime detection. The
  heaviest component here (`200m`/`256Mi` up to `400m`/`512Mi`).
- **Falcosidekick** is **disabled by default**, because it is only useful once
  `falcosidekick.config.webhook.address` points somewhere real (Slack,
  PagerDuty, …). Enabling it without an address gets you a pod that forwards
  alerts nowhere.
- **Tetragon** — eBPF process and network observability.
- **Trivy Operator** — continuous vulnerability scanning, with
  `ignoreUnfixed: true` (findings with no available fix are not reported) and a
  24h scan interval and report TTL. The node collector is **off**, so this scans
  workloads rather than the host.

  **Disabled by default since 2026-08-05.** Many setups install the upstream
  `aquasecurity/trivy-operator` chart directly into `trivy-system`, and two operators reconciling the same
  `VulnerabilityReport` CRDs is not a configuration worth having. Set
  `trivy-operator.enabled: true` only on a cluster where nothing else provides
  it.

Kyverno exposes metrics with a `ServiceMonitor` labelled `release: prometheus`
to match the Prometheus selector in
[`platform-monitoring`](../platform-monitoring/README.md), and only emits events
for policy *failures* (`generateSuccessEvents: false`) to keep the event stream
readable.

## Values

| Key | Default | Note |
|---|---|---|
| `falco.enabled` | `true` | `modern_ebpf` driver |
| `falcosidekick.enabled` | `false` | needs `config.webhook.address` first |
| `tetragon.enabled` | `true` | |
| `trivy-operator.enabled` | `false` | opt-in, often deployed upstream instead; `ignoreUnfixed: true`, 24h interval when on |
| `trivy-operator.nodeCollector.enabled` | `false` | workloads only |
| `kyverno.enabled` | `true` | the admission engine; `false` also drops the policies |
| `kyvernoPolicies.enabled` | `true` | the six policies; needs the CRDs to already exist |
| `kyvernoPolicies.failureAction` | `Audit` | `Enforce` rejects non-compliant pods at admission; the old `validationFailureAction` key now fails the render |
| `kyverno.metrics.serviceMonitor.enabled` | `true` | `release: prometheus` |
| `kyverno.generateSuccessEvents` | `false` | failures only |

## See also

- [`platform-base`](../platform-base/README.md) — Pod Security Standards labels, the namespace-level equivalent
- [`platform-monitoring`](../platform-monitoring/README.md) — dashboards for Falco, Tetragon and Trivy
- [`platform-deployment`](../platform-deployment/README.md) — umbrella chart
