# Changelog

## [0.27.7](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.27.6...v0.27.7) (2026-12-25)


### Bug Fixes

* **ansible:** refresh the k3s installer checksum ([4a52bff](https://github.com/KevinDeBenedetti/k3s-lab/commit/4a52bffac4f3eb1dd4a86d904c38aa63c89c667e)), closes [#207](https://github.com/KevinDeBenedetti/k3s-lab/issues/207)
* **ansible:** wait for the node to be Ready, not for the API server to answer ([42dd8be](https://github.com/KevinDeBenedetti/k3s-lab/commit/42dd8becf2ba25a30e9ea6461266fc7674eb4145)), closes [#199](https://github.com/KevinDeBenedetti/k3s-lab/issues/199)

## [0.27.6](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.27.5...v0.27.6) (2026-12-23)


### Bug Fixes

* **deps:** update all non-major ([136ecf8](https://github.com/KevinDeBenedetti/k3s-lab/commit/136ecf8525077c282ccc154e22dec59e105f82cd))

## [0.27.5](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.27.4...v0.27.5) (2026-12-22)


### Bug Fixes

* **ansible:** render k3s-db-backup.sh and set the sysctls the kubelet requires ([31f59bf](https://github.com/KevinDeBenedetti/k3s-lab/commit/31f59bfa0753353cda3e022719e99bda782fcbc3)), closes [#195](https://github.com/KevinDeBenedetti/k3s-lab/issues/195) [#196](https://github.com/KevinDeBenedetti/k3s-lab/issues/196)

## [0.27.4](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.27.3...v0.27.4) (2026-12-18)


### Bug Fixes

* **ansible:** refresh the k3s installer checksum and the example k3s_version ([0fdbbe9](https://github.com/KevinDeBenedetti/k3s-lab/commit/0fdbbe949588b0ccfdef63c13b6d7ab4c3e5708c)), closes [#183](https://github.com/KevinDeBenedetti/k3s-lab/issues/183)
* **deps:** update all major ([6a92ab4](https://github.com/KevinDeBenedetti/k3s-lab/commit/6a92ab4eb9853b09649f3260c9c69d4b5bf854fd))
* **deps:** update all non-major ([b993348](https://github.com/KevinDeBenedetti/k3s-lab/commit/b99334834f453fbc7fd7658130b3204d951dcd62))
* **platform-security:** exempt Tetragon's mount-bpf-fs init container from the resource rule ([a1a4e1a](https://github.com/KevinDeBenedetti/k3s-lab/commit/a1a4e1af541ea7c138970e1e8edbb055829b3d87))
* **platform-traefik:** keep the v3.7.23 pin on subchart 43.3.0 ([4860b34](https://github.com/KevinDeBenedetti/k3s-lab/commit/4860b34f9cbfa74eff66810c564dab7153676899))
* **platform-traefik:** pin the proxy to v3.7.23 for three advisories ([0dbc0d0](https://github.com/KevinDeBenedetti/k3s-lab/commit/0dbc0d0501b3dc6e4ea73cfd8a0176e930a712b4))
* **scripts:** feed grep -q without a pipe under pipefail ([d2b08c5](https://github.com/KevinDeBenedetti/k3s-lab/commit/d2b08c5de38aadd41faad6c84208df499c8e3a7e)), closes [#169](https://github.com/KevinDeBenedetti/k3s-lab/issues/169)

## [0.27.3](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.27.2...v0.27.3) (2026-12-11)


### Bug Fixes

* **platform-traefik:** pin the proxy to v3.7.21 for four advisories ([81672ae](https://github.com/KevinDeBenedetti/k3s-lab/commit/81672aed86b6707cf46ad9628ad0d79956c425df)), closes [#180](https://github.com/KevinDeBenedetti/k3s-lab/issues/180)

## [0.27.2](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.27.1...v0.27.2) (2026-12-11)


### Bug Fixes

* **deps:** update hashicorp/vault docker tag to v2 ([43778d5](https://github.com/KevinDeBenedetti/k3s-lab/commit/43778d553e0195ceb4ede1c314f26188929699c1))

## [0.27.1](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.27.0...v0.27.1) (2026-12-06)


### Bug Fixes

* **deps:** update helm release vault to v0.35.0 ([6c93a5d](https://github.com/KevinDeBenedetti/k3s-lab/commit/6c93a5de57dccf9d02f0e737f8712a4991bd14f4))
* **platform-monitoring:** default Loki to a single tenant and validate the Alloy config ([a14bda2](https://github.com/KevinDeBenedetti/k3s-lab/commit/a14bda2e8900d57a82f1d97827ef4d3fa9a60586)), closes [#161](https://github.com/KevinDeBenedetti/k3s-lab/issues/161) [#162](https://github.com/KevinDeBenedetti/k3s-lab/issues/162)

## [0.27.0](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.26.0...v0.27.0) (2026-11-25)


### ⚠ BREAKING CHANGES

* platform-monitoring no longer renders the promtail DaemonSet. Values set under `promtail:` are ignored; move them to `alloy:`.

### Features

* replace Promtail with Grafana Alloy and harden the chart checks ([60f61c0](https://github.com/KevinDeBenedetti/k3s-lab/commit/60f61c0c7db6d9ccbe7fe6383da33ddfd0ea785e)), closes [#150](https://github.com/KevinDeBenedetti/k3s-lab/issues/150) [#151](https://github.com/KevinDeBenedetti/k3s-lab/issues/151) [#152](https://github.com/KevinDeBenedetti/k3s-lab/issues/152) [#153](https://github.com/KevinDeBenedetti/k3s-lab/issues/153) [#154](https://github.com/KevinDeBenedetti/k3s-lab/issues/154) [#155](https://github.com/KevinDeBenedetti/k3s-lab/issues/155)


### Bug Fixes

* **charts/platform-traefik:** bump traefik subchart to 42.4.3 (proxy v3.7.20) ([1ad9e1e](https://github.com/KevinDeBenedetti/k3s-lab/commit/1ad9e1eb010683550b80e8fd331dd49925625152))

## [0.26.0](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.25.0...v0.26.0) (2026-11-23)


### ⚠ BREAKING CHANGES

* the Kyverno policies are now policies.kyverno.io/v1 ValidatingPolicy objects: an ArgoCD AppProject that whitelists cluster-scoped kinds must add policies.kyverno.io/ValidatingPolicy. The kubernetes/components/* directories are kind: Component and must be listed under components:, no longer under resources:.

### Features

* fix the 2026-11 audit findings ([#121](https://github.com/KevinDeBenedetti/k3s-lab/issues/121), [#123](https://github.com/KevinDeBenedetti/k3s-lab/issues/123)–[#135](https://github.com/KevinDeBenedetti/k3s-lab/issues/135)) ([a776d32](https://github.com/KevinDeBenedetti/k3s-lab/commit/a776d32dcf17cfa4930549d8cc34a23bdb80380b)), closes [#124](https://github.com/KevinDeBenedetti/k3s-lab/issues/124) [#125](https://github.com/KevinDeBenedetti/k3s-lab/issues/125) [#126](https://github.com/KevinDeBenedetti/k3s-lab/issues/126) [#127](https://github.com/KevinDeBenedetti/k3s-lab/issues/127) [#128](https://github.com/KevinDeBenedetti/k3s-lab/issues/128) [#129](https://github.com/KevinDeBenedetti/k3s-lab/issues/129) [#130](https://github.com/KevinDeBenedetti/k3s-lab/issues/130) [#131](https://github.com/KevinDeBenedetti/k3s-lab/issues/131) [#132](https://github.com/KevinDeBenedetti/k3s-lab/issues/132) [#133](https://github.com/KevinDeBenedetti/k3s-lab/issues/133) [#134](https://github.com/KevinDeBenedetti/k3s-lab/issues/134) [#140](https://github.com/KevinDeBenedetti/k3s-lab/issues/140) [#141](https://github.com/KevinDeBenedetti/k3s-lab/issues/141)


### Bug Fixes

* **argocd:** deploy on a machine with no Helm repositories ([aebdfeb](https://github.com/KevinDeBenedetti/k3s-lab/commit/aebdfeb8c1aaec8730c5e8a8bcfb9aea57c6652c))

## [0.25.0](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.24.1...v0.25.0) (2026-11-16)


### ⚠ BREAKING CHANGES

* **vault:** OIDC needs all five of OIDC_CLIENT_ID, OIDC_CLIENT_SECRET, OIDC_ISSUER_URL, VAULT_DOMAIN and ADMIN_EMAIL; a partial set now stops vault:init/vault:configure before anything is written. vault:configure now also enables KV v2 at secret/ and writes the Kubernetes auth config. The vault tasks no longer pass variables through env: blocks, so VAULT_POD and VAULT_NAMESPACE come from .env or the environment, not from includes: vars:.

### Features

* **vault:** one Vault bootstrap module behind a kubectl seam ([eb9b792](https://github.com/KevinDeBenedetti/k3s-lab/commit/eb9b792b32835801dbd8d6713fd3aef75ef3deee))

## [0.24.1](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.24.0...v0.24.1) (2026-10-13)


### Bug Fixes

* **platform-deployment:** align subchart pins on the latest published versions ([7c48fc5](https://github.com/KevinDeBenedetti/k3s-lab/commit/7c48fc52b6a6db1b7b7cf5be2f042ab94649ea3e))

## [0.24.0](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.23.1...v0.24.0) (2026-10-12)


### Features

* **charts:** enable generic dashboards as optional toggles ([eddb887](https://github.com/KevinDeBenedetti/k3s-lab/commit/eddb8870b2753db70257a3692e30205f088ec5f7))

## [0.23.1](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.23.0...v0.23.1) (2026-09-14)


### Bug Fixes

* **ci:** remove dependency on private infra repo for Traefik advisories ([87e7cfc](https://github.com/KevinDeBenedetti/k3s-lab/commit/87e7cfce367843a6a5f29aa25d4459d7f97c2638))

## [0.23.0](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.22.0...v0.23.0) (2026-09-09)


### ⚠ BREAKING CHANGES

* **platform-vault-seeder:** The secret path for GitHub Container Registry tokens has been renamed from `secret/ghcr/pull` to `secret/ghcr`. The seeder now uses `kv patch` instead of `kv put` to avoid overwriting the `push-token` key, which is managed separately by infrastructure CI cutover procedures.

### Bug Fixes

* **platform-vault-seeder:** rename GHCR secret path and update seeder logic ([f50ed88](https://github.com/KevinDeBenedetti/k3s-lab/commit/f50ed8846bb6c9ed1c6eecc37e6f60ae6d749f70))

## [0.22.0](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.21.0...v0.22.0) (2026-09-07)


### Features

* **ci,charts:** add loop-body trap shape check and finalize deprecation of legacy alias ([e5ad4d4](https://github.com/KevinDeBenedetti/k3s-lab/commit/e5ad4d4762827258e7676e9d042570d11a67a2eb))


### Bug Fixes

* **traefik:** bump subchart 41.4.0 -&gt; 41.5.0, v3.7.13 patches 5 same-day advisories ([6452230](https://github.com/KevinDeBenedetti/k3s-lab/commit/6452230db24fc8f6d68d213efe58f2bad1ae5911))

## [0.21.0](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.20.0...v0.21.0) (2026-08-20)


### Features

* **ci:** arm the daily kyverno-crds schedule ([8a91d10](https://github.com/KevinDeBenedetti/k3s-lab/commit/8a91d1070c346a206b5ce0224ee9f75c8a7d09c9))

## [0.20.0](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.19.0...v0.20.0) (2026-08-19)


### Miscellaneous Chores

* release 0.20.0 ([c93db0e](https://github.com/KevinDeBenedetti/k3s-lab/commit/c93db0e33c17405b19b0d01402a98efdd0d52bcc))

## [0.19.0](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.18.4...v0.19.0) (2026-08-06)


### ⚠ BREAKING CHANGES

* **ci:** The CI workflow now enforces stricter checks on rendered Helm chart images, requiring that repository and tag pins match between values.yaml and the actual rendered manifests.

### Features

* **ci:** add rendered image pin verification and update environment examples ([f442c8d](https://github.com/KevinDeBenedetti/k3s-lab/commit/f442c8d4f7d28a8131bac9ee1b5ddec7d56fdd1d))

## [0.18.4](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.18.3...v0.18.4) (2026-08-05)


### Bug Fixes

* **ci:** pin workflow SHAs, restrict permissions, verify k3s installer ([766e756](https://github.com/KevinDeBenedetti/k3s-lab/commit/766e756e346e200811db55f592a61fe278290a5b))

## [0.18.3](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.18.2...v0.18.3) (2026-08-04)


### Bug Fixes

* add script to check deployed pins and update CI workflow ([f716f9f](https://github.com/KevinDeBenedetti/k3s-lab/commit/f716f9fdf581fb78236793b619627697b4ad4eeb))

## [0.18.2](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.18.1...v0.18.2) (2026-08-04)


### Bug Fixes

* **charts:** update deployment and fix installation issues ([51f3466](https://github.com/KevinDeBenedetti/k3s-lab/commit/51f3466a59d97ce2c94539161d18673500d1a5c7))

## [0.18.1](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.18.0...v0.18.1) (2026-08-03)


### Bug Fixes

* **charts/platform-deployment:** align subchart pins to 0.18.0 ([525feab](https://github.com/KevinDeBenedetti/k3s-lab/commit/525feab6365718f5da5bb3a65a7b7f5145e9bf44))

## [0.18.0](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.17.0...v0.18.0) (2026-08-03)


### Features

* **traefik-advisories:** update workflow to check all pinned charts ([5a67ad6](https://github.com/KevinDeBenedetti/k3s-lab/commit/5a67ad6ff65788f1940b36f537104670dbb2e08e))


### Bug Fixes

* **security:** pin traefik v3.7.10 and bump cert-manager to v1.20.3 ([acfc7ee](https://github.com/KevinDeBenedetti/k3s-lab/commit/acfc7ee4e3dfeab024b64ce708f0dc9057aed323))

## [0.17.0](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.16.0...v0.17.0) (2026-08-03)


### ⚠ BREAKING CHANGES

* **infra:** 

### Bug Fixes

* **charts/platform-deployment:** update dependencies to latest versions ([b21ccf6](https://github.com/KevinDeBenedetti/k3s-lab/commit/b21ccf6e4ab41e3c022011d054c158d8ec7cdc70))
* **infra:** update pins and add tests for deployed charts ([83e2aab](https://github.com/KevinDeBenedetti/k3s-lab/commit/83e2aabd52e4ecd07839cd04422dfbe0a72a7907))

## [0.16.0](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.15.0...v0.16.0) (2026-08-01)


### ⚠ BREAKING CHANGES

* 

### Features

* Add comprehensive CI checks for Traefik and umbrella pins ([7a24f7b](https://github.com/KevinDeBenedetti/k3s-lab/commit/7a24f7b63cb37cbbdb4dfa381cd5e5e284ad49ad))

## [0.15.0](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.14.0...v0.15.0) (2026-07-30)


### ⚠ BREAKING CHANGES

* **scripts/check-traefik-image.sh:** Add script to register Helm repositories before building dependencies
* The `docs` workflow now requires the `traefik-image` job to complete successfully before proceeding. This ensures that any changes to Traefik image pinning are properly validated before publishing updates.

### Features

* Introduce Traefik image pin check and update CI workflows ([11e0865](https://github.com/KevinDeBenedetti/k3s-lab/commit/11e086540be013e4abed162f9904a6c982a954cf))
* **scripts/check-traefik-image.sh:** Add script to register Helm repositories before building dependencies ([e553d51](https://github.com/KevinDeBenedetti/k3s-lab/commit/e553d51276c4332fa24e850a07a181e00a7d04d0))

## [0.14.0](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.13.2...v0.14.0) (2026-07-25)


### ⚠ BREAKING CHANGES

* **deps:** remove TODO.md and update CI workflow
* **charts/platform-traefik:** This change modifies the CI pipeline and updates dependency handling. Existing pipelines may need adjustments after merging.

### Bug Fixes

* **charts/platform-traefik:** add dependency update step and fix CI pipeline ([04b41c1](https://github.com/KevinDeBenedetti/k3s-lab/commit/04b41c132bde21b29852d34f9e7ab15d7e2f612a))


### Miscellaneous Chores

* **deps:** remove TODO.md and update CI workflow ([6496a57](https://github.com/KevinDeBenedetti/k3s-lab/commit/6496a57d15119140cb4e1582311a11ba965de7d2))

## [0.13.2](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.13.1...v0.13.2) (2026-07-21)


### Bug Fixes

* **ci:** push the exact chart archive instead of a prefix glob ([bc5da66](https://github.com/KevinDeBenedetti/k3s-lab/commit/bc5da666ebd61f3af103b527b40ee9f588b89f9e))

## [0.13.1](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.13.0...v0.13.1) (2026-07-21)


### Bug Fixes

* **ci:** raise GHCR retention to 30 and track all charts in release-please ([834be1c](https://github.com/KevinDeBenedetti/k3s-lab/commit/834be1c223e2f13a7b44bfd31fe9f2bfef0b6431))

## [0.13.0](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.12.0...v0.13.0) (2026-07-21)

Les versions 1.2.0, 1.3.0 et 1.4.0 ont été produites par erreur (commit
`Release-As: 1.2.0`) et n'ont jamais été taguées ni releasées. Elles sont
renumérotées ici en 0.13.0 pour rester sur la ligne 0.x.


### Features

* **charts/platform-vault-seeder/templates/configmap-apps.yaml:** update URL encoding for sensitive values ([1916a41](https://github.com/KevinDeBenedetti/k3s-lab/commit/1916a41eb61e92ac5d21ea03d961cdfb30a24a0b))
* **ansible/roles/common:** add log-only config for chkrootkit daily scan ([3f7b080](https://github.com/KevinDeBenedetti/k3s-lab/commit/3f7b080377bf6f24740ba83a3f075090e96b359f))


### Bug Fixes

* **traefik:** bump subchart 40.2.0 -> 40.3.0 and pin proxy v3.7.8 ([7c84052](https://github.com/KevinDeBenedetti/k3s-lab/commit/7c840527))

## [0.12.0](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.11.2...v0.12.0) (2026-06-29)


### Features

* **ansible:** add dynamic MOTD for server overview on SSH login ([f9381ca](https://github.com/KevinDeBenedetti/k3s-lab/commit/f9381ca174800861fca65bbdeded2e19fabb51f3))

## [0.11.2](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.11.1...v0.11.2) (2026-06-16)


### Bug Fixes

* update wireguard ([81a9788](https://github.com/KevinDeBenedetti/k3s-lab/commit/81a97881935f677df07ad5575b54d7616e65b25c))

## [0.11.1](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.11.0...v0.11.1) (2026-06-11)


### Bug Fixes

* security ([2822852](https://github.com/KevinDeBenedetti/k3s-lab/commit/2822852eeb1a8738f11d6819deeccc76966471ea))
* security & improvements ([cb7d1be](https://github.com/KevinDeBenedetti/k3s-lab/commit/cb7d1be76670aa19c5414aa092f539bef5db9e57))

## [0.11.0](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.10.0...v0.11.0) (2026-06-02)


### Features

* Add vault-seeder Helm chart with job configurations and validation scripts ([7dc5d8e](https://github.com/KevinDeBenedetti/k3s-lab/commit/7dc5d8e1e8d76763db6a21c88508eefda686c3b7))

## [0.10.0](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.9.1...v0.10.0) (2026-06-02)


### Features

* **helm:** Add platform-deployment umbrella chart (v0.1.0) ([26271c0](https://github.com/KevinDeBenedetti/k3s-lab/commit/26271c007ae335b4777bb461a66692c46c4d63e8))
* **kubernetes:** add Kustomize components for app modularity ([e3d5c04](https://github.com/KevinDeBenedetti/k3s-lab/commit/e3d5c04267a99981d18554371fa10f173fa3e30f))


### Bug Fixes

* **ci:** Fix GitHub Actions validation for platform-deployment chart ([f3d6960](https://github.com/KevinDeBenedetti/k3s-lab/commit/f3d6960e63cbfe8df5b647cc77af9542d0526301))
* **platform-argocd:** bump to 0.9.2 — increase controller memory default to 2Gi (OOMKill prevention) ([5909fcf](https://github.com/KevinDeBenedetti/k3s-lab/commit/5909fcf2e7de931f6a20432300fc323a45492aa4))

## [0.9.1](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.9.0...v0.9.1) (2026-06-01)


### Bug Fixes

* refactor Makefiles to Taskfiles and Update Load Env Script ([e7d7783](https://github.com/KevinDeBenedetti/k3s-lab/commit/e7d77832b8490da69405813be1bfc498c6c1f7c0))

## [0.9.0](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.8.0...v0.9.0) (2026-05-31)


### Features

* **charts:** update chart versions and dependencies for platform-argocd, platform-external-secrets, platform-monitoring, platform-security, and platform-traefik ([8756683](https://github.com/KevinDeBenedetti/k3s-lab/commit/8756683a3aad18a08f66b95db67ead7eec47f67e))

## [0.8.0](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.7.4...v0.8.0) (2026-05-25)


### Features

* add root Taskfile.yml for standalone k3s-lab usage ([2fc313e](https://github.com/KevinDeBenedetti/k3s-lab/commit/2fc313e6cfa1c20735eece5b3db81bc031616acc))
* **scripts:** add vault-seed.sh — extracted from vault.mk inline shell ([d6ad15e](https://github.com/KevinDeBenedetti/k3s-lab/commit/d6ad15e29810432ed244fb5c7d6cbe6b0b1291d0))
* **taskfiles:** add argocd.yml — ArgoCD deployment and management tasks ([ae60dc2](https://github.com/KevinDeBenedetti/k3s-lab/commit/ae60dc2cd976049f7b34f0801ffb2c15e987eb6f))
* **taskfiles:** add deploy.yml — secret creation and grafana oauth tasks ([37d2ece](https://github.com/KevinDeBenedetti/k3s-lab/commit/37d2ece42aae3d17736dbff8df70b42b08f72519))
* **taskfiles:** add provision.yml — Ansible provisioning tasks ([daa15d3](https://github.com/KevinDeBenedetti/k3s-lab/commit/daa15d3328e94634503bc2803036fa84f379f53f))
* **taskfiles:** add ssh.yml — SSH access tasks ([fdbac45](https://github.com/KevinDeBenedetti/k3s-lab/commit/fdbac45cca8c9f2149c43728fc50b2181058ca13))
* **taskfiles:** add status.yml — cluster status and health check tasks ([98cf48a](https://github.com/KevinDeBenedetti/k3s-lab/commit/98cf48a2afbe92396b05bd86fd7ae193637bf5f9))
* **taskfiles:** add vault.yml — Vault + ESO tasks ([2a8b61c](https://github.com/KevinDeBenedetti/k3s-lab/commit/2a8b61c3e046d851657a581268b3867da30d67ab))
* **taskfiles:** update argocd and vault taskfiles for improved admin commands ([fecdcff](https://github.com/KevinDeBenedetti/k3s-lab/commit/fecdcff5ffaacc14fc0c424a50ee2c72edf79d50))
* update CI workflows and cleanup packages; refine vault configurations and documentation ([d095987](https://github.com/KevinDeBenedetti/k3s-lab/commit/d095987938853e2981dc425fa83478623c1c9bba))
* **vault.mk:** add VAULT_CONFIGURE_SCRIPT / VAULT_SEED_SCRIPT override hooks ([6719158](https://github.com/KevinDeBenedetti/k3s-lab/commit/6719158df3736b0fce5109e6d66d51feac7c852c))


### Bug Fixes

* **gitleaks:** add global allowlist for historical commits with placeholder values ([b57496a](https://github.com/KevinDeBenedetti/k3s-lab/commit/b57496ad953e6946f37cbdfa4b825f085bedf9eb))

## [0.7.4](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.7.3...v0.7.4) (2026-04-23)


### Bug Fixes

* enhance Falco dashboard with improved metrics, dynamic data sources, and updated visualizations ([76d56d4](https://github.com/KevinDeBenedetti/k3s-lab/commit/76d56d482ba69fa4ad26def11c801b7503f3f5b9))

## [0.7.3](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.7.2...v0.7.3) (2026-04-18)


### Bug Fixes

* add retry logic for helm dependency update in release workflow ([3bfaf09](https://github.com/KevinDeBenedetti/k3s-lab/commit/3bfaf09296c05d1aaeaf624f3b78e28d3485aa70))

## [0.7.2](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.7.1...v0.7.2) (2026-04-18)


### Bug Fixes

* update Prometheus queries in Grafana Falco dashboard to use correct metric names ([e0e50c6](https://github.com/KevinDeBenedetti/k3s-lab/commit/e0e50c605c818743ddea21953bf74d028ed7b9b7))

## [0.7.1](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.7.0...v0.7.1) (2026-04-18)


### Bug Fixes

* remove unnecessary issues permission from release workflow ([99d4945](https://github.com/KevinDeBenedetti/k3s-lab/commit/99d4945daaf8775397bf31f1d36ece15af1be817))
* restore issues permission in release workflow ([78a703a](https://github.com/KevinDeBenedetti/k3s-lab/commit/78a703aba90e511f21f54c3390b297ca20fd1523))

## [0.7.0](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.6.0...v0.7.0) (2026-04-18)


### Features

* add platform-traefik Helm chart with initial configuration and values ([00f3c34](https://github.com/KevinDeBenedetti/k3s-lab/commit/00f3c34fc2330bcf8437e06d91489258735517dd))


### Bug Fixes

* update release-please config to include platform-cert-manager and platform-external-secrets, and update platform-traefik version to 0.1.1 ([610ff0b](https://github.com/KevinDeBenedetti/k3s-lab/commit/610ff0b7bc61cc62ea88cdcbd1ed26c67a6128b9))
* update Traefik values.yaml to correct HTTP to HTTPS redirection configuration ([9aeaf00](https://github.com/KevinDeBenedetti/k3s-lab/commit/9aeaf00a8f50e3886fa655bbe0812a9f28f57f0c))

## [0.6.0](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.5.3...v0.6.0) (2026-04-17)


### Features

* add platform-cert-manager and platform-external-secrets Helm charts with initial configurations ([6976456](https://github.com/KevinDeBenedetti/k3s-lab/commit/6976456ad238a2077d7096859c7db033b31f69a9))

## [0.5.3](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.5.2...v0.5.3) (2026-04-17)


### Bug Fixes

* add .editorconfig and ansible.cfg files, update SSH_USER in configuration, and implement unit tests for logging and variable requirements ([5d93a7a](https://github.com/KevinDeBenedetti/k3s-lab/commit/5d93a7ae61cd44c0fb288c24062a119a2f692860))
* update platform-monitoring charts to version 0.6.0 and add new Grafana dashboards for Falco, Kubernetes, Tetragon, and Trivy ([aa2f621](https://github.com/KevinDeBenedetti/k3s-lab/commit/aa2f6218901d0d4f9325a144962a311179b75da7))

## [0.5.2](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.5.1...v0.5.2) (2026-04-17)


### Bug Fixes

* disable CodeQL analysis due to unsupported languages in the repository ([8c94631](https://github.com/KevinDeBenedetti/k3s-lab/commit/8c94631eb90c3174b7bfbc9f3e07c6997ebfb9e5))
* enable CodeQL analysis, improve error handling in k3s checks, and update WireGuard configuration ([71ac577](https://github.com/KevinDeBenedetti/k3s-lab/commit/71ac5773867cd87290e0b7482f7dbf4cdc9126e0))

## [0.5.1](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.5.0...v0.5.1) (2026-04-17)


### Bug Fixes

* enhance security and logging configurations across k3s and WireGuard setups ([0d1eac2](https://github.com/KevinDeBenedetti/k3s-lab/commit/0d1eac25c639972c7f25201385e1c9ee2a9176ce))

## [0.5.0](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.4.6...v0.5.0) (2026-04-17)


### Features

* add Grafana Loki datasource configuration and remove legacy datasource entries ([4c3e8d6](https://github.com/KevinDeBenedetti/k3s-lab/commit/4c3e8d630940f251db15eb0f71fc448d7e10a039))

## [0.4.6](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.4.5...v0.4.6) (2026-04-17)


### Bug Fixes

* update Helm chart versions to 0.4.5, refactor CI workflows, and enhance Grafana OAuth deployment ([74efec3](https://github.com/KevinDeBenedetti/k3s-lab/commit/74efec3406ea0ca0519af0e12ebc4afe8f52f24b))

## [0.4.5](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.4.4...v0.4.5) (2026-04-16)


### Bug Fixes

* refactor Makefiles and Scripts for Improved Structure and Functionality ([7d01cb9](https://github.com/KevinDeBenedetti/k3s-lab/commit/7d01cb98245b13904e4d1a3a887e985c3fc3fe43))

## [0.4.4](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.4.3...v0.4.4) (2026-04-16)


### Bug Fixes

* add scripts for Grafana OAuth deployment and Cloudflare API token seeding, enhance inventory generation ([62ca74e](https://github.com/KevinDeBenedetti/k3s-lab/commit/62ca74e013276a92432a2a152175d59e4c098859))

## [0.4.3](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.4.2...v0.4.3) (2026-04-16)


### Bug Fixes

* update Makefile and scripts for improved validation and secret management ([e88cfb9](https://github.com/KevinDeBenedetti/k3s-lab/commit/e88cfb900fd0541a2ac41ef3c5f879abcde8e675))

## [0.4.2](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.4.1...v0.4.2) (2026-04-16)


### Bug Fixes

* improve script initialization by adding dynamic sourcing for script-init.sh ([fa952ac](https://github.com/KevinDeBenedetti/k3s-lab/commit/fa952ac5578d8cf2b7fcbd644a71870c3a90dd6d))
* restructure documentation and deployment scripts for ArgoCD integration ([ed811d5](https://github.com/KevinDeBenedetti/k3s-lab/commit/ed811d552e6f3e4bf8d0a89e22ee194f31ece75d))

## [0.4.1](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.4.0...v0.4.1) (2026-04-16)


### Bug Fixes

* replace hardcoded vault pod name with variable for improved flexibility ([b859050](https://github.com/KevinDeBenedetti/k3s-lab/commit/b8590503fea5d033af5298b1080e65936253165d))

## [0.4.0](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.3.1...v0.4.0) (2026-04-16)


### Features

* enhance WireGuard role with improved key management and configuration updates ([7d6eb07](https://github.com/KevinDeBenedetti/k3s-lab/commit/7d6eb07233ffae82c4e408559cc3eca47fbf7eda))

## [0.3.1](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.3.0...v0.3.1) (2026-04-15)


### Bug Fixes

* refactor provisioning workflow to use Ansible ([cffe97b](https://github.com/KevinDeBenedetti/k3s-lab/commit/cffe97bcc5d230ce55245bd96387afaaa62074da))

## [0.3.0](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.2.1...v0.3.0) (2026-04-15)


### Features

* implement WireGuard role with configuration, handlers, and tasks ([340cf2f](https://github.com/KevinDeBenedetti/k3s-lab/commit/340cf2f54475771fdbe0348965e7f4a47d806683))
* update platform chart defaults and resource limits for security and monitoring components ([0683184](https://github.com/KevinDeBenedetti/k3s-lab/commit/0683184f5276424cc819f182844aaf083367ccbe))

## [0.2.1](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.2.0...v0.2.1) (2026-04-15)


### Bug Fixes

* update GitHub Actions to use checkout@v5 and setup-helm@v5 ([137af67](https://github.com/KevinDeBenedetti/k3s-lab/commit/137af671bf0960ce364cf885684894886afc652b))

## [0.2.0](https://github.com/KevinDeBenedetti/k3s-lab/compare/v0.1.0...v0.2.0) (2026-04-15)


### Features

* add release automation with release-please and update chart versions to 0.2.0 ([867ac1c](https://github.com/KevinDeBenedetti/k3s-lab/commit/867ac1c02f9a2f7f540d21f8ef2473c3cc541a9b))


### Bug Fixes

* remove deprecated Kubernetes manifests and Helm values for ExternalSecrets, Traefik, Grafana, and Vault ([49f56b1](https://github.com/KevinDeBenedetti/k3s-lab/commit/49f56b15ea36a167e8ba962dad9c7cc02c184f84))
