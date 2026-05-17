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

| Our commit | Subject | Upstream target | Status |
| --- | --- | --- | --- |
| `eb643e2` | `chore(gitops-engine): drop dead autoscaling/v2beta1 and v2beta2 references` | `argoproj/argo-cd` | not yet submitted |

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

_(empty)_
