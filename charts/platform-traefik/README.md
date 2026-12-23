# platform-traefik

Wrapper around the upstream Traefik chart, with defaults suited to a
single-node k3s: HTTP → HTTPS redirect, CRD + Ingress providers, dashboard
disabled, resource limits sized for a small node.

| | |
|---|---|
| Subchart | `traefik` [`43.3.1`](https://traefik.github.io/charts) |
| Deployed proxy | `docker.io/traefik:v3.7.23` (`traefik.image.tag` pin, instead of the subchart's vulnerable `v3.8.2` — see below) |
| Per-cluster overrides | `<your-repo>/platform/traefik/values.yaml` |

> The two versions in that table are copies of `Chart.lock` and of the value
> `lib/traefik-pin.sh` resolves. They are **verified, not generated**:
> `scripts/check-traefik-image.sh` fails if either falls out of step, so a
> subchart bump is not finished until this page agrees with it. The advisory
> table further down intentionally names older versions and is not checked.

> [!IMPORTANT]
> Before adding `traefik.image.tag` or bumping the subchart, read
> [The `traefik.io/proxy-max-version` constraint](#the-traefikioproxy-max-version-constraint).
> This ceiling is invisible from the parent chart and has already caused two
> outages.

## The `traefik.io/proxy-max-version` constraint

### What it is

The upstream Traefik chart declares, **in its `Chart.yaml` annotations**, the
range of proxy versions it knows how to configure:

```yaml
# charts/traefik/Chart.yaml (subchart 43.3.1)
annotations:
  traefik.io/proxy-min-version: v3.7.0
  traefik.io/proxy-max-version: v3.8.2
appVersion: v3.8.2
```

`templates/requirements.yaml` compares the proxy version against that range on
every render. That is where the trap lies: **none of this is visible from
`charts/platform-traefik/`**. Neither the annotation nor the `fail` shows up
until you open the subchart tarball. `helm lint` does not see them either, since
it does not download dependencies.

### How the proxy version is determined

`traefik.proxyVersion` (in the subchart's `_helpers.tpl`) resolves, in order:

1. `versionOverride` if set — **it short-circuits everything else**;
2. otherwise `image.tag`;
3. otherwise the subchart's `.Chart.AppVersion` (`v3.8.2` with 43.3.1).

Since 2026-12-11 we sit on step 2 again: `traefik.image.tag`, now `v3.7.23`,
seven advisories having landed against `v3.7.20`, the appVersion of 42.4.3.
Subchart 43.3.1 ships `v3.8.2`, which the three advisories of 2026-12-18
cover too, so the pin stays (see the history below). Between 2026-10-23 and
2026-12-11 we sat on step 3, with no pin. Keep the pin only while an advisory
is ahead of upstream: drop it at the first subchart bump whose appVersion
catches up. The pinless
state is also a trap in the other direction: *forgetting* `image.tag` back
when it was load-bearing raised no error at all, it just silently downgraded
the proxy. `lib/traefik-pin.sh` mirrors steps 2 and 3 so that both checks
always speak about the version really shipped, whether or not a pin exists.

| | `traefik.image.tag` set | not set |
|---|---|---|
| Version deployed | the pin | subchart appVersion |
| What the checks compare against | the pin | subchart appVersion |
| When it applies | an advisory is ahead of upstream (**today**) | upstream is current |

### What fails, and what only warns

Since subchart **41.0.0**, the guard has been relaxed
(`relax max-version guard to warn on minor/patch, fail only on major mismatch`):

| Situation | Effect |
|---|---|
| Proxy below `proxy-min-version` | **`fail`** — render impossible |
| Proxy whose **major** exceeds `proxy-max-version` | **`fail`** — render impossible |
| Proxy at a minor/patch above the max | warning in `NOTES.txt` only |

Since subchart 43.3.0 the `v3.7.23` pin sits inside its `v3.7.0` – `v3.8.2`
range and trips none of these. We were in the third row between 2026-12-11
and 2026-12-18, the pin above the `v3.7.20` ceiling of 42.4.3, and between
2026-07-22 and 2026-07-30 too. Without a pin the proxy *is* the subchart's
appVersion, so it sits exactly on the ceiling and trips none of these.

Before 41.0.0, the third row was a `fail` too. That is the root cause of the two
outages on **2026-07-20** and **2026-07-21**: `platform-traefik` was published as
0.13.0, 0.13.1 and then 0.13.2 in an unrenderable state without any CI
complaining — `helm lint` alone does not download dependencies, so the
subchart's `fail` was never reached. Fixed since by `run-template: true` in
`.github/workflows/ci.yml`.

### Why `versionOverride` is no longer used

`versionOverride: v3.7.4` was the 2026-07-22 escape hatch: it made the chart lie
about the proxy version to get back under the ceiling, while `image.tag` really
deployed v3.7.8.

It was **removed** when moving to 41.0.2 (2026-07-28), and should not come back
without a precise reason. The hidden cost: `requirements.yaml` uses that version
not only for the ceiling, but also for around twenty feature-gating guards
(`accessLog.dualOutput` >= v3.7.0, `providers.*.crossProviderNamespaces` >=
v3.7.1, `http.underscoreHeadersStrategy` >= v3.7.6, …). Lying about the version
makes the chart take the wrong decision on all of those at once.

### Procedure — pinning the proxy ahead of the subchart

Needed when an advisory lands before upstream ships the fix. Prefer bumping the
subchart (next section); pin only when upstream has nothing newer to offer.

1. Check that the gap is only a minor/patch one. **A major above the ceiling
   cannot be worked around**: the subchart has to be bumped.
2. Add `traefik.image.tag` to [`values.yaml`](values.yaml), documenting the
   advisory or the reason right above it. Both checks pick the pin up
   automatically — it takes precedence over the subchart's appVersion.
3. Render and verify the image actually produced:

   ```bash
   ./scripts/check-traefik-image.sh
   ```

4. Replay the check with the cluster overlay:

   ```bash
   ./scripts/check-traefik-image.sh -- -f ../<your-repo>/platform/traefik/values.yaml
   ```

### Procedure — bumping the subchart

1. Bump `version` in [`Chart.yaml`](Chart.yaml), then
   `helm dependency update charts/platform-traefik`.
2. Read the upstream changelog for **values breakages**: the schema declares
   `additionalProperties: false`, so a renamed key is not ignored, it is
   **fatal**. 41.0.0 renamed `logs.general` → `log` and `logs.access` →
   `accessLog` this way.
3. Read the new `proxy-min-version` / `proxy-max-version` annotations, and the
   new `appVersion`: with no pin set, that appVersion *is* the proxy you are
   about to deploy.
4. If a pin is currently set, check whether the new appVersion has caught up
   with it — if so, drop the pin rather than carrying it forward.
5. `./scripts/check-traefik-image.sh` must pass, and
   `./scripts/check-traefik-advisories.sh` must come back clean on the version
   the bump lands on.

## Proxy version history — why there was a pin

The proxy version is a **security decision**, not a preference: for most of
July 2026 the upstream chart lagged behind the proxy's own fixes, so
`traefik.image.tag` was carried here to get ahead of it.

| Advisory | Affected versions | Patched in |
|---|---|---|
| `GHSA-cxjq-mrr5-89rv` — auth bypass via path traversal in `ReplacePathRegex` | v3.7.0 – v3.7.6 | v3.7.7 |
| `GHSA-3ccp-42pg-hgv6` — cross-user response poisoning via proxied CONNECT | <= v3.7.8 | v3.7.9 |
| `GHSA-fgjj-px3w-67xx` (HIGH) — Gateway API route identity collision, cross-namespace backend hijacking | v3.7.0 – v3.7.9 | v3.7.10 |
| `GHSA-62fc-8686-hfmq` — `allowCrossNamespace=false` bypass via `@kubernetescrd` TraefikService backendRef | v3.7.0 – v3.7.9 | v3.7.10 |
| `GHSA-6765-c87h-8mrf` — BasicAuth singleflight key collision, identity spoofing | v3.7.0 – v3.7.9 | v3.7.10 |
| `GHSA-5w68-77r2-r64c` (CRITICAL) — complete authentication bypass in the `digestAuth` middleware | v3.0.0 – v3.7.10 | v3.7.11 |
| `GHSA-m6wx-622r-48r9` (HIGH) — Kubernetes Ingress service middleware bypasses `crossProviderNamespaces` | v3.7.1 – v3.7.10 | v3.7.11 |
| `GHSA-j994-9gqj-9hwq` (HIGH) — same-host Ingress TLS option conflict disables client-certificate authentication | v3.7.0 – v3.7.10 | v3.7.11 |
| `GHSA-g55h-rg46-x9c5` (HIGH) — TLS option confusion in multi-host routers can bypass mTLS for protected hosts | v3.0.0 – v3.7.10 | v3.7.11 |
| `GHSA-cjr6-pf59-jq29` (HIGH) — ingress-nginx `from-to-www-redirect` sibling router serves the auth-protected backend without auth | v3.7.0 – v3.7.11 | v3.7.12 |
| `GHSA-7ghq-v6jf-g56c` — `respondingTimeouts.readTimeout` not applied to HTTP/3, leaving slow-body uploads unbounded | v3.0.0 – v3.7.11 | v3.7.12 |
| `GHSA-rf44-j88r-hh8c` — ForwardAuth identity spoofing via dot-form header alias | v3.0.0 – v3.7.11 | v3.7.12 |
| `GHSA-qqjf-53cj-pwvv` (CRITICAL) — Traefik HTTP/3 backend NTLM connection reuse | v3.0.0 – v3.7.12 | v3.7.13 |
| `GHSA-v67p-phpq-fc8x` (HIGH) — entrypoint header-name sanitization bypassed via request trailers | v3.2.0 – v3.7.12 | v3.7.13 |
| `GHSA-f52w-8j3h-j724` (HIGH) — rootless HTTP/1 request-target routes as "/" but is forwarded verbatim, bypassing path-scoped routing, middleware guards and access logging | v3.0.0 – v3.7.12 | v3.7.13 |
| `GHSA-w4v4-9rw7-5326` (HIGH) — inconsistent interpretation of HTTP requests (request/response smuggling) and incorrect authorization | v3.4.2 – v3.7.12 | v3.7.13 |
| `GHSA-8fcf-v89g-xpg6` — BasicAuth singleflight coalescing reintroduces an unauthenticated username-enumeration timing oracle | v3.6.11 – v3.7.12 | v3.7.13 |
| `GHSA-fh26-gfpp-7xxx` (HIGH) — `snicheck` skips the check when `req.TLS` is nil (HTTP/2 `:scheme http`) | v3.0.0 – v3.7.13 | v3.7.14 |
| `GHSA-qvj7-gq9c-hp7q` (HIGH) — Ingress NGINX provider: ssl-passthrough sibling HTTP router serves the auth-protected backend without auth | v3.7.13 | v3.7.14 |
| `GHSA-53qr-784g-cj35` (HIGH) — FastProxy backend connection pool leaks connection-bound NTLM/Negotiate identity to unauthenticated clients | v3.2.0 – v3.7.13 | v3.7.14 |
| `GHSA-rv2h-qh7j-xrjw` (HIGH) — Ingress-NGINX provider: colliding `auth-tls-secret` names merge two client CAs into one TLS option | v3.7.0 – v3.7.13 | v3.7.14 |
| `GHSA-qm9f-w54v-q2qh` (HIGH) — preauthenticated Negotiate contaminates the globally shared backend connection pool | v3.0.0 – v3.7.13 | v3.7.14 |
| `GHSA-mwrr-6hp4-pxr6` (HIGH) — Ingress-NGINX provider forwards forged `Ssl-Client-*` identity headers on its HTTP route | v3.7.0 – v3.7.13 | v3.7.14 |
| `GHSA-mhjw-hmjv-p99x` (medium) — unsynchronized write to the per-connection sticky round tripper shared by concurrent HTTP/2 streams | v3.0.0 – v3.7.13 | v3.7.14 |
| `GHSA-cw35-4q88-3rmp` (HIGH) — connection-scoped NTLM/Kerberos sticky round tripper not keyed by service, applying one service's TLS client config to another | v3.0.0 – v3.7.13 | v3.7.14 |
| `GHSA-ww7c-q3mv-xx22` (HIGH) — data race on the shared `bufio.Reader` after an HTTP/1 upgrade in FastProxy panics the whole process | v3.2.0 – v3.7.14 | v3.7.15 |
| `GHSA-p8wx-ph99-xgcr` (HIGH) — ingress-nginx provider: mTLS (`auth-tls-secret`) silently disabled for a host when another Ingress on the same host has no matching annotation | v3.7.0 – v3.7.14 | v3.7.15 |
| `GHSA-28hp-c82p-8vqj` (low) — Ingress NGINX provider: TLS-option cache hit skips the cross-namespace authorization check on CA secrets | v3.7.11 – v3.7.14 | v3.7.15 |
| `GHSA-hrpp-p4fc-wwf8` (HIGH) — ForwardAuth shares the auth-server connection pool, leaking NTLM/Negotiate-bound identity across clients | v3.0.0 – v3.7.15 | v3.7.16 |
| `GHSA-xv5x-242w-7hf7` (HIGH) — per-connection backend transport leak from unauthenticated Negotiate/NTLM headers | v3.7.14 – v3.7.16 | v3.7.17 |
| `GHSA-p956-6gvv-mxqp` (HIGH) — incomplete fix for `GHSA-hrpp-p4fc-wwf8`: ForwardAuth NTLM authentication bypass via `Proxy-Authorization` | v3.0.0 – v3.7.17 | v3.7.18 |
| `GHSA-x5pf-cqh3-2gv8` (HIGH) — unauthenticated memory-exhaustion DoS through the Compress middleware's zstd encoder state | v3.1.0 – v3.7.17 | v3.7.18 |
| `GHSA-ccgh-9g52-6vwg` (HIGH) — ingress-nginx provider: `auth-tls-secret` verification bypass and `Ssl-Client-*` header spoofing on shared hosts | v3.7.15 – v3.7.17 | v3.7.18 |
| `GHSA-cp28-5662-543f` (HIGH) — `sanitizePath` keeps path-parameter dot-segments (`/..;x/`), bypassing path-based authorization | v3.0.0 – v3.7.17 | v3.7.18 |
| `GHSA-rr42-h8r2-f28g` (medium) — unbounded BasicAuth password length, CPU amplification through MD5-crypt before authentication | v3.0.0 – v3.7.17 | v3.7.18 |
| `GHSA-3rh5-223h-cpwr` (HIGH) — unauthenticated memory exhaustion: the Compress middleware's Brotli writer holds megabytes per in-flight response, unbounded | v3.0.0 – v3.7.19 | v3.7.20 |
| `GHSA-42x2-976f-ph52` (medium) — provider credentials exposed in debug logs, support dumps and anonymous usage statistics | v3.0.0 – v3.7.19 | v3.7.20 |
| `GHSA-9657-c2gv-wjpj` (medium) — trailing-dot hosts evade TLS-option conflict detection | v3.0.0 – v3.7.19 | v3.7.20 |
| `GHSA-h422-c34x-hh7w` (HIGH) — entrypoint TLS options shared by pointer across routers, so another provider's same-named option can replace an mTLS option | v3.7.5 – v3.7.20 | v3.7.21 |
| `GHSA-mr26-95m4-7g93` (HIGH) — WASM plugin mounts follow symbolic links and give the guest access to the host filesystem | v3.7.0 – v3.7.20 | v3.7.21 |
| `GHSA-wggr-xpvg-397w` (HIGH) — Kubernetes providers: `crossProviderNamespaces: []`, documented as deny-all, is decoded as unset and allows every cross-provider reference | v3.7.1 – v3.7.20 | v3.7.21 |
| `GHSA-m3gr-xf9r-m4pm` (HIGH) — the file provider silently disables client-certificate authentication when a CA file cannot be read | v3.0.0 – v3.7.20 | v3.7.21 |
| `GHSA-jh7r-pf92-7jp8` (HIGH) — Compress middleware: unbounded `Accept-Encoding` parsing allows unauthenticated memory exhaustion | v3.0.2 – v3.7.22 | v3.7.23 |
| `GHSA-h7j7-gm2j-mq6j` (HIGH) — Kubernetes Ingress NGINX provider: a forged `X-Original-URL` header bypasses `auth-url` external authentication | v3.5.0-rc1 – v3.7.22 | v3.7.23 |
| `GHSA-7vpc-68c2-vjw4` (HIGH) — unbounded TLS handshake on TCP routers with TLS termination allows stalled connections | v3.0.0 – v3.7.22 | v3.7.23 |

`GHSA-8rxv-jg7p-wvg3`, which motivated the original pin, **does not concern
us**: it targets the `kubernetesIngressNGINX` provider, which we do not enable.

Chart **41.1.0** (2026-07-30) ships appVersion `v3.7.9` — the exact version the
pin was then forcing — so the pin was dropped on 2026-07-30: it had become a
duplicate statement of upstream's own value, and a duplicate that only drifts.

It came **back** on 2026-08-03, when the three v3.7.10 advisories landed with
no upstream chart shipping the fix (41.1.1 still declares appVersion v3.7.9) —
the exact scenario the escape hatch exists for.

It was dropped again on 2026-09-07: by then seven more advisories had landed
against `v3.7.10` (one CRITICAL, four HIGH, two medium — see table above),
patched across v3.7.11 and v3.7.12. Rather than chase the pin forward a
second time, the subchart was bumped straight to **41.4.0** (2026-08-27),
which ships appVersion `v3.7.12` — clearing every one of them, upstream
having caught back up.

That lasted only hours: five more advisories against `v3.7.12` were
published later the same day (2026-09-07), one of them CRITICAL
(`GHSA-qqjf-53cj-pwvv`, HTTP/3 backend NTLM connection reuse — see table
above), all patched in `v3.7.13`. Chart **41.5.0**, published the same day,
already ships that appVersion, so the subchart was bumped again rather than
pinning ahead of it. Drop this pattern's future pin at the first subchart
bump whose appVersion catches up with it.

The pin came **back** on 2026-10-08: eight more advisories (seven HIGH, one
medium — mostly the NTLM/Negotiate backend pool and the Ingress-NGINX
provider) were published on 2026-10-07 against `v3.7.13`, all patched in
`v3.7.14`. Chart 41.7.0 ships that appVersion upstream but was not yet
published to the Helm repo (latest: 41.6.1, still `v3.7.13`), so
`traefik.image.tag: v3.7.14` was set rather than waiting. It was bumped to
`v3.7.15` on 2026-10-19 (three advisories published 2026-10-16), the
published subcharts (41.7.1, 42.0.0) still shipping `v3.7.14`.

It was dropped on 2026-10-23: `GHSA-hrpp-p4fc-wwf8` (HIGH, published
2026-10-21) covers up to `v3.7.15` and is patched in `v3.7.16`, which chart
**42.1.1** onwards already ships. The subchart was bumped straight to
**42.1.3** rather than chasing the pin. The 42.0.0 major requires Kubernetes
>= 1.30 (pin `k3s_version` to v1.30 or later); its other breaking changes only
concern Traefik Hub, which we do not enable.

On 2026-11-12 six advisories (five HIGH, one medium) were found against
`v3.7.16`, patched in `v3.7.17` and `v3.7.18`. Chart **42.4.0**, published the
same day, ships `v3.7.18`, so the subchart was bumped rather than pinned. Its
stricter values schema also rejected our top-level `service.type`, a key the
chart never read: it moved to `service.spec.type`. The render otherwise only
gains upstream's new 5s `requestAcceptGraceTimeout` on both entry points.

On 2026-11-24 three advisories (one HIGH, two medium) were published against
`v3.7.19` and earlier, all patched in `v3.7.20`. Chart **42.4.3**, published
the same day, ships `v3.7.20`, so the subchart was bumped rather than pinned.
The render only changes the image tag and the chart labels (the pod template
no longer carries `helm.sh/chart`). Chart 43.0.0 (`v3.8.0`), also out that
day, is a major and was left for a separate bump.

The pin came **back** on 2026-12-11: four HIGH advisories were published on
2026-12-09 and 2026-12-11 against `v3.7.20` and earlier, all patched in
`v3.7.21` (released 2026-12-07). No 42.x subchart ships it (42.4.3, the
latest, still declares `v3.7.20`), and the 43.x line (43.2.0 ships `v3.8.1`)
is a major, still left for its own bump. So `traefik.image.tag: v3.7.21` was
set: one patch above the 42.4.3 ceiling, which only warns.

The pin was bumped to `v3.7.23` on 2026-12-18: three HIGH advisories were
published that day against `v3.7.22` and earlier, all patched in `v3.7.23`
(released 2026-12-17). 42.4.3 is still the latest 42.x subchart, so the pin
moved rather than the subchart; three patches above its ceiling still only
warn.

The subchart moved to **43.3.0** the same day. Its only breaking change drops
support for proxies before `v3.7` and Hub before `v3.21`. Its appVersion,
`v3.8.2`, is covered by the same three advisories (patched in `v3.8.3`), so
the `v3.7.23` pin stays. It now sits inside the chart's `v3.7.0` – `v3.8.2`
range instead of above the ceiling, and the proxy stays on the 3.7 line: the
Gateway API v1.7.0 CRDs that upstream asks for before proxy v3.8 are not
needed yet. Drop the pin at the first 43.x subchart that ships `v3.8.3` or
later, after installing those CRDs.

Subchart **43.3.1** (released upstream on 2026-12-17) only adds support for
Traefik Hub `v3.21.16`. It still ships `v3.8.2`, with the same proxy range, so
the pin stays.

> [!WARNING]
> Dropping the pin removed a redundancy, **not** the risk. The version still
> goes stale silently, and now nothing in this repository even names it:
> `GHSA-3ccp` was published **12 days** after we froze v3.7.8, with nothing to
> signal it, and an upstream chart sitting on a vulnerable appVersion would be
> just as quiet. Always query the **repository** advisories, never the global
> database — see [Looking Traefik advisories up](#looking-traefik-advisories-up):
>
> ```bash
> gh api /repos/traefik/traefik/security-advisories \
>   --jq '.[] | {ghsa_id, severity, published_at, vulnerable: [.vulnerabilities[].vulnerable_version_range]}'
> ```
>
> `scripts/check-traefik-advisories.sh` automates exactly this comparison
> against the version we really deploy, and the `traefik-advisories` workflow
> runs it daily.

> [!CAUTION]
> **"What this repo deploys" and "what the cluster runs" are different
> questions.** The cluster resolves a *published* chart, pinned in
> your config repo's ApplicationSet, which can lag this source by any number of
> releases. Between 2026-07-27 and 2026-08-01 the two disagreed: this repository
> was on v3.7.9 and the daily watch reported clean every morning, while a
> deployment ran v3.7.8 under `GHSA-3ccp` because it still pinned the previous
> chart. Fixing the version here does **not** fix production — it has
> to be released *and* pinned, and watching that is the job of the repository
> that deploys the cluster.

## Looking Traefik advisories up

Getting this wrong has already cost us a wrong conclusion recorded for nine
days: a 404 was read as "that CVE is made up", and the mistaken finding was then
propagated into a triage comment elsewhere. Two rules.

**1. To list what affects Traefik, query the repository, not the global
database.** Only the advisories that were assigned a CVE ID are mirrored
globally; the ones without one exist *only* on the repository endpoint:

| Advisory | CVE | `GET /advisories/<GHSA>` |
|---|---|---|
| `GHSA-xf64-8mw2-4gr2` | CVE-2026-48020 | found |
| `GHSA-6jwx-7vp4-9847` | CVE-2026-40912 | found |
| `GHSA-6384-m2mw-rf54` | CVE-2026-35051 | found |
| `GHSA-3ccp-42pg-hgv6` | *none* | **404** |
| `GHSA-cxjq-mrr5-89rv` | *none* | **404** |
| `GHSA-8rxv-jg7p-wvg3` | *none* | **404** |

So a 404 there proves nothing at all — and `GHSA-3ccp`, the one that mattered
most to us, is in the 404 column.

**2. To go from a CVE ID to an advisory, use the query parameter.** The path
form takes a *GHSA* ID, so handing it a CVE returns 404 — which reads exactly
like "this CVE does not exist", and is what misled us:

```bash
gh api "/advisories?cve_id=CVE-2026-48020"   # ✅ correct
gh api /advisories/CVE-2026-48020            # ❌ always 404, whatever the CVE
```

## Values

All values are passed to the subchart under the `traefik:` key. See
[`values.yaml`](values.yaml) for the defaults, and
`helm show values oci://ghcr.io/kevindebenedetti/charts/platform-traefik` for the
full list.

| Key | Default | Note |
|---|---|---|
| `traefik.image.tag` | *unset* | escape hatch only — see above |
| `traefik.ingressRoute.dashboard.enabled` | `false` | exposed separately if needed |
| `traefik.ports.web` | `8000`, exposed as `80` | redirects to `websecure` |
| `traefik.ports.websecure` | `8443`, exposed as `443` | |
| `traefik.providers.kubernetesCRD.enabled` | `true` | `allowCrossNamespace: true` |
| `traefik.providers.kubernetesIngress.enabled` | `true` | |
| `traefik.service.type` | `LoadBalancer` | klipper-lb on k3s |
| `traefik.log.level` | `INFO` | `log`, not `logs.general` (41.0.0 breakage) |
| `traefik.accessLog.enabled` | `true` | `accessLog`, not `logs.access` |

## See also

- [`scripts/check-traefik-image.sh`](../../scripts/check-traefik-image.sh) — render conformance check
- [`scripts/check-traefik-advisories.sh`](../../scripts/check-traefik-advisories.sh) — advisory watch, on the version *this repo* would deploy
- [`lib/traefik-pin.sh`](../../lib/traefik-pin.sh) — resolves the effective proxy version for both checks
- [`platform-deployment`](../platform-deployment/README.md) — umbrella chart that embeds this one
- [Upstream Traefik chart](https://github.com/traefik/traefik-helm-chart)
