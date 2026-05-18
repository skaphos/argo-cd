# Upstreaming log (outbound)

This file tracks the **outbound** direction — Skaphos-originated changes
proposed back to upstream `argoproj/argo-cd` (or, if it is revived,
`argoproj/gitops-engine`).

Our stance: this fork exists to unblock Skaphos products, **not** to diverge.
Every Skaphos commit in this repo should be shaped so it can be PR'd to
upstream verbatim (or with at most a trivial rebase). The fork dissolves when
upstream can absorb the work.

## Author checklist (before merging a Skaphos change)

- [ ] Commit is **atomic** — one logical change per commit.
- [ ] Subject line is upstream-style (`fix: …`, `feat: …`, `chore: …`).
- [ ] Body explains the problem in upstream-relevant terms (no Skaphos-only
      jargon, no Linear-ticket-only references — link the public ADR
      instead).
- [ ] Change does **not** introduce a Skaphos-specific abstraction into a
      shared path. If it must, file a tracking row below explaining why.
- [ ] Add a row to the **Pending outbound** table below.

## Pending outbound

Skaphos commits that are ready to PR upstream but haven't been submitted yet.

Listed roughly in dependency order — the bumps depend on the dead-code
removal, and the lint/staticcheck clean-ups depend on the bumps. When
upstreaming, prefer bundling 1+5+8 as a single "lift the k8s.io
ceiling" PR (they jointly unblock v0.35+) and the rest as their own
small PRs.

| # | Our commit | Subject | Upstream target | Status |
| --- | --- | --- | --- | --- |
| 1 | `eb643e2` | `chore(gitops-engine): drop dead autoscaling/v2beta1 and v2beta2 references` | `argoproj/argo-cd` | not yet submitted |
| 2 | `775d146` | `chore(deps): bump k8s.io to v0.35.5 (kubernetes v1.35.5)` | `argoproj/argo-cd` | not yet submitted |
| 3 | `626c831` | `chore(deps): bump k8s.io to v0.36.1 (kubernetes v1.36.1)` | `argoproj/argo-cd` | not yet submitted |
| 4 | `2c78077` | `chore: make hack/update_static_schema.sh portable` (BSD `sed -i ''` silently no-ops on GNU sed; the script never worked on Linux) | `argoproj/argo-cd` | not yet submitted |
| 5 | `4f1d275` | `chore(scheme): regenerate static parser from k8s.io/client-go@v0.36.1` (consequence of bumps; not standalone, lands with 2/3) | `argoproj/argo-cd` | not yet submitted |
| 6 | `30f94e0` | `chore: drop two unused helpers flagged by staticcheck (U1000)` (`max` predates Go 1.21 builtin; `newCRDVersionConverter` never wired in) | `argoproj/argo-cd` | not yet submitted |
| 7 | `2a52857` | `fix(cache): iterate all namespaces in checkPermission (SA4004)` (**real bug** — multi-namespace RBAC mode only ever inspected the first namespace; author had left `//FIXME`) | `argoproj/argo-cd` | not yet submitted |
| 8 | `04528bb` | `chore: clear SA1019 deprecations on Endpoints + FieldsV1` (migrates `FieldsV1.Raw` → `GetRawReader`/`SetRawBytes`; targeted ignores for intentional `corev1.Endpoints` usage) | `argoproj/argo-cd` | not yet submitted |
| 9 | `83bc966` | `fix(scheme,deps): prune runtime-only API groups + bump golang.org/x/net` (drops admission/authentication/authorization/imagepolicy install — never appear in manifests; bumps `x/net` to clear GO-2026-4918) | `argoproj/argo-cd` | not yet submitted |
| 10 | `42749e8` | `chore(lint): baseline minimal .golangci.yaml; fix errcheck + QF1008` (Skaphos-local `.golangci.yaml` plus two real fixes — `Fprintf` errcheck and `.Fake.` redundancy) | `argoproj/argo-cd` (config split: file is Skaphos-only, the two code fixes are upstreamable) | not yet submitted |
| 11 | `ee9f0ce` | `ci: promote lint + staticcheck from advisory to required` | **Skaphos-only** — relates to this fork's `.github/workflows/ci.yml`, no upstream analogue | n/a |

## Submitted upstream

Once an upstream PR is open, move the row here with a link.

| Our commit | Upstream PR | Status |
| --- | --- | --- |

_(empty)_

## Merged upstream

Once an upstream PR merges, move the row here. When the merged upstream
commit lands in our next inbound sync, drop the corresponding Skaphos
commit (or rebase it out) so the fork's diff against upstream shrinks.

| Our commit | Upstream commit | Notes |
| --- | --- | --- |

_(empty)_

## Deliberately not upstreamed

Changes we intend to keep Skaphos-local indefinitely. Each entry needs a
**reason** — without one, it belongs in **Pending outbound**.

| Our commit | Subject | Reason |
| --- | --- | --- |
| `3669644` | `chore(module): rename to github.com/skaphos/gitops-engine` | The module rename is the fork mechanism itself; not applicable upstream. |
| `c76831d` | `chore: add NOTICE, UPSTREAM_SYNC, UPSTREAMING, REUSE, sync-upstream.sh` | Fork-specific dressing (this file, the sync script, the NOTICE attribution, the REUSE blanket-license config). |
| `7fbfc72` | `ci: add GitHub Actions CI + dependabot` | Fork-specific CI. Upstream argo-cd has its own pipeline. |
| `9c6cc5d` | `ci: mark staticcheck advisory pending upstream fixes` | Superseded by `ee9f0ce`'s promotion-to-required after upstream-side fixes were applied in this fork; no upstream relevance. |
| `ee9f0ce` | `ci: promote lint + staticcheck from advisory to required` | Fork-specific CI tuning. |
