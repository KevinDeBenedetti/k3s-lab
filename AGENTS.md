# k3s-lab

Bootstrap toolkit for a homelab k3s cluster: Ansible roles, shell scripts, `lib/`
helpers, Taskfiles and the `charts/platform-*` Helm charts. It is self-contained
and knows nothing about any particular cluster: never make a change here for the
needs of one cluster, and never point anything here at a real one.

## Versioning — read before touching a version

- The whole repository shares **one version** on the **0.x line**. Never suggest
  1.x, a major bump, or a `Release-As:` footer.
- One release-please component (`.github/release/release-please-config.json`).
  It bumps every `charts/*/Chart.yaml` (`version`, plus `appVersion` for
  `platform-deployment`) and the `platform-*` pins of the umbrella.
- **Never edit those fields by hand.** Only third-party dependency versions
  (argo-cd, traefik, kyverno, …) are edited manually (or by Renovate).
- A new chart needs one `extra-files` entry for its `Chart.yaml` in the
  release-please config.
- Tags are bare `vX.Y.Z`. Scripts only ever source `lib/` from the local
  checkout — nothing is curled from GitHub at run time.
- release-please's baseline is the latest GitHub **Release**, not the manifest.
  After creating a release by hand, wait until it is published before re-running
  the Release workflow.
- `release-charts.yml` publishes missing chart versions to GHCR, the umbrella
  **last** (its pins resolve to subcharts pushed in the same run).
  `check-umbrella-pins.sh` compares the pins with the in-repo charts, never
  with the registry.

## Verify

```bash
bats tests/bats                       # all unit tests (~240)
./scripts/check-umbrella-pins.sh      # umbrella pins == in-repo chart versions
shellcheck -S warning scripts/*.sh lib/*.sh
actionlint .github/workflows/*.yml
```

Pre-commit hooks (`prek.toml`) enforce, among others, that files with a shebang
are executable — new `.bats` and `.sh` files need `chmod +x`.

## Conventions

- Conventional Commits. Chart-only changes still release the whole repo.
- **No AI attribution** in commits, PRs or CI workflows.
- Dev ports follow the global slot registry (`~/.claude/dev-ports.md`).
- Every `lib/*.sh` helper has a matching `tests/bats/*.bats`.

## Scope

This repo **installs**: nodes (Ansible), k3s, and the platform charts. Day-2
operations — app deployments, pin bumps, drift and advisory watches on what a
cluster runs, backups shipped off-site — belong to the user's own config repo,
not here.

## Cluster state

This repo has no cluster of its own and no kubeconfig. Checks that need a
cluster (`scripts/check-kyverno-crds.sh`) run against
whatever the current kube context is — a homelab, or a throwaway k3d cluster —
and must never be pointed at a production cluster from here. Use
`ansible/inventory.example.yml` and `docs/homelab.md` for a test bed.

## Secrets

`.env` files are out of reach of the agent; hand over the values to paste
instead of editing them. Charts are pushed to GHCR with the workflow's own
`GITHUB_TOKEN`; release-please runs on that same `GITHUB_TOKEN` too (no App or
PAT — the repo setting "Allow GitHub Actions to create and approve pull
requests" must stay on).

## Agent skills

### Issue tracker

GitHub Issues of KevinDeBenedetti/k3s-lab, through the `gh` CLI. See `.agents/issue-tracker.md`.

### Triage labels

The five default labels, each named after its role (`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`). See `.agents/triage-labels.md`.

### Domain docs

Single-context: `GLOSSARY.md` and `docs/adr/` (created with the first decision) at the repo root. See `.agents/domain.md`.
