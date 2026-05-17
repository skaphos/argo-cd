# Upstream sync log (inbound)

Last synced: `argoproj/argo-cd@a39953d` (2026-05-15)

This file tracks the **inbound** direction — pulling patches from
`argoproj/argo-cd/gitops-engine/` into this fork. The **outbound** direction
(Skaphos changes proposed back to upstream) is tracked separately in
[`UPSTREAMING.md`](UPSTREAMING.md).

Inbound sync uses
`git format-patch --relative=gitops-engine/` followed by `git am` into this
repo. See [`scripts/sync-upstream.sh`](scripts/sync-upstream.sh).

The `baseline-upstream-a39953d` tag marks the byte-equivalent extraction
point against upstream commit `a39953d`. Every commit *after* that tag is
either a Skaphos modification or a backported upstream patch.

## Cadence

- Every `argo-cd` minor release **or** quarterly, whichever fires first.
- Out-of-band syncs for CVEs that affect code paths we use.

## How to run a sync

```bash
./scripts/sync-upstream.sh
```

The script fetches the upstream argo-cd repo, computes the commit range
since the last-synced SHA recorded in this file, exports patches restricted
to `gitops-engine/`, and applies them onto a fresh `sync/upstream-YYYY-MM`
branch. Conflicts and failed `git am` runs are surfaced for human resolution.

After a successful sync:

1. Update the **Last synced** line at the top of this file with the new
   upstream SHA and date.
2. Append any deliberately-skipped patches to the table below.
3. Open a PR titled `chore(sync): upstream <short-sha>`.

## Deliberately skipped patches

Patches we declined to apply, with one-line rationale. Each entry is the
upstream commit's short SHA and the reason. Future sync runs must skip
these by passing `--exclude-commits` (or equivalent flag) to the helper
script.

| Upstream SHA | Subject | Reason |
| --- | --- | --- |

_(empty — this is the first sync)_
