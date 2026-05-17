#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Skaphos
# SPDX-License-Identifier: Apache-2.0
#
# sync-upstream.sh — pull patches from argoproj/argo-cd/gitops-engine/ into
# this fork. Run quarterly (or per the cadence in UPSTREAM_SYNC.md) and
# whenever a CVE in the v0.34 baseline matters to a code path we use.
#
# Mechanics
# ---------
#   1. Fetches argoproj/argo-cd master into a local cache remote.
#   2. Reads the last-synced upstream SHA from UPSTREAM_SYNC.md.
#   3. Computes <last>..<head> restricted to gitops-engine/ and exports it
#      as a series of git-format-patch files with the gitops-engine/ prefix
#      stripped (so they apply at this repo's root).
#   4. Creates a branch sync/upstream-YYYY-MM off main.
#   5. Applies the patches with `git am --keep-cr --whitespace=fix`. On the
#      first conflict the script stops; resolve, `git am --continue`, and
#      rerun the script with --resume to pick up where it left off.
#   6. Prints a final summary of applied / skipped patches.
#
# Usage
# -----
#   ./scripts/sync-upstream.sh                # full sync, current month branch
#   ./scripts/sync-upstream.sh --dry-run      # show what would be applied
#   ./scripts/sync-upstream.sh --resume       # re-enter after a `git am` stop
#   ./scripts/sync-upstream.sh --upstream-ref <ref>
#                                              # sync up to a specific upstream
#                                              # ref instead of upstream master
#
# The script is deliberately verbose because this workflow runs infrequently;
# every quarter you should be able to read what it did from the transcript.

set -Eeuo pipefail

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------

UPSTREAM_REPO_URL="${UPSTREAM_REPO_URL:-https://github.com/argoproj/argo-cd.git}"
UPSTREAM_REMOTE="${UPSTREAM_REMOTE:-upstream-monorepo}"
UPSTREAM_BRANCH="${UPSTREAM_BRANCH:-master}"
UPSTREAM_SUBDIR="${UPSTREAM_SUBDIR:-gitops-engine}"
SYNC_LOG_FILE="${SYNC_LOG_FILE:-UPSTREAM_SYNC.md}"
PATCH_DIR="${PATCH_DIR:-/tmp/skaphos-gitops-engine-upstream-patches}"

DRY_RUN=0
RESUME=0
UPSTREAM_REF=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) DRY_RUN=1; shift ;;
    --resume) RESUME=1; shift ;;
    --upstream-ref) UPSTREAM_REF="$2"; shift 2 ;;
    -h|--help)
      sed -n '2,30p' "$0"
      exit 0
      ;;
    *) echo "Unknown argument: $1" >&2; exit 2 ;;
  esac
done

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

log() { printf '[sync-upstream] %s\n' "$*"; }
die() { printf '[sync-upstream] ERROR: %s\n' "$*" >&2; exit 1; }

require_clean_tree() {
  if ! git diff --quiet --ignore-submodules HEAD; then
    die "working tree has uncommitted changes. Commit or stash before syncing."
  fi
  if [[ -n "$(git status --porcelain --untracked-files=normal)" ]]; then
    die "working tree has untracked files. Clean them up before syncing."
  fi
}

last_synced_sha() {
  # Extract the SHA from `Last synced: argoproj/argo-cd@<sha>` in UPSTREAM_SYNC.md
  local sha
  sha="$(grep -E '^Last synced: `argoproj/argo-cd@' "$SYNC_LOG_FILE" \
         | head -n1 \
         | sed -E 's/^Last synced: `argoproj\/argo-cd@([a-f0-9]+)`.*/\1/')"
  [[ -n "$sha" ]] || die "could not read last-synced SHA from $SYNC_LOG_FILE"
  printf '%s' "$sha"
}

ensure_upstream_remote() {
  if ! git remote get-url "$UPSTREAM_REMOTE" >/dev/null 2>&1; then
    log "adding remote $UPSTREAM_REMOTE -> $UPSTREAM_REPO_URL"
    git remote add "$UPSTREAM_REMOTE" "$UPSTREAM_REPO_URL"
  fi
  log "fetching $UPSTREAM_REMOTE/$UPSTREAM_BRANCH"
  git fetch --no-tags --prune "$UPSTREAM_REMOTE" "$UPSTREAM_BRANCH"
}

resolve_upstream_head() {
  if [[ -n "$UPSTREAM_REF" ]]; then
    printf '%s' "$UPSTREAM_REF"
  else
    printf '%s' "$UPSTREAM_REMOTE/$UPSTREAM_BRANCH"
  fi
}

# ---------------------------------------------------------------------------
# Resume path: pick up after a `git am` conflict
# ---------------------------------------------------------------------------

if [[ "$RESUME" -eq 1 ]]; then
  if [[ ! -d "$PATCH_DIR" ]]; then
    die "no patch dir at $PATCH_DIR — nothing to resume."
  fi
  log "resuming git am from $PATCH_DIR"
  # The .git/rebase-apply directory tells us we were mid-`git am`.
  if [[ -d .git/rebase-apply ]]; then
    log "git am is mid-flight; user should have resolved conflicts and run \`git am --continue\`."
    log "re-running \`git am --continue\` for safety."
    git am --continue
  fi
  log "applying remaining patches"
  git am --keep-cr --whitespace=fix "$PATCH_DIR"/*.patch
  log "resume complete. Update '$SYNC_LOG_FILE' Last-synced line by hand and open the PR."
  exit 0
fi

# ---------------------------------------------------------------------------
# Pre-flight
# ---------------------------------------------------------------------------

require_clean_tree
ensure_upstream_remote

LAST_SHA="$(last_synced_sha)"
UPSTREAM_HEAD="$(resolve_upstream_head)"
UPSTREAM_HEAD_SHA="$(git rev-parse "$UPSTREAM_HEAD")"

if [[ "$LAST_SHA" == "$UPSTREAM_HEAD_SHA" ]] \
  || git merge-base --is-ancestor "$UPSTREAM_HEAD_SHA" "$LAST_SHA"; then
  log "nothing to sync: last-synced ($LAST_SHA) already includes $UPSTREAM_HEAD ($UPSTREAM_HEAD_SHA)."
  exit 0
fi

log "computing patch range ${LAST_SHA}..${UPSTREAM_HEAD_SHA} restricted to '$UPSTREAM_SUBDIR/'"

# ---------------------------------------------------------------------------
# Export patches
# ---------------------------------------------------------------------------

rm -rf "$PATCH_DIR"
mkdir -p "$PATCH_DIR"

# --relative strips the gitops-engine/ prefix from paths in the diff hunks so
# the patches apply at this repo's root.
git -C "$(git rev-parse --show-toplevel)" \
  format-patch \
  --relative="$UPSTREAM_SUBDIR/" \
  -o "$PATCH_DIR" \
  "${LAST_SHA}..${UPSTREAM_HEAD_SHA}" \
  -- "$UPSTREAM_SUBDIR/" \
  >/dev/null

PATCH_COUNT="$(find "$PATCH_DIR" -maxdepth 1 -name '*.patch' | wc -l | tr -d ' ')"
log "exported $PATCH_COUNT patch(es) to $PATCH_DIR"

if [[ "$PATCH_COUNT" -eq 0 ]]; then
  log "range is non-empty but no patches touched '$UPSTREAM_SUBDIR/'. Bumping the"
  log "Last-synced SHA in $SYNC_LOG_FILE is sufficient; no branch needed."
  exit 0
fi

if [[ "$DRY_RUN" -eq 1 ]]; then
  log "dry-run: patches that would be applied:"
  ls -1 "$PATCH_DIR"
  exit 0
fi

# ---------------------------------------------------------------------------
# Apply patches
# ---------------------------------------------------------------------------

SYNC_BRANCH="sync/upstream-$(date -u +%Y-%m)"
if git show-ref --verify --quiet "refs/heads/$SYNC_BRANCH"; then
  die "branch '$SYNC_BRANCH' already exists. Delete it or rename, then rerun."
fi

DEFAULT_BASE="${SYNC_BASE_BRANCH:-main}"
log "creating branch '$SYNC_BRANCH' off '$DEFAULT_BASE'"
git checkout -b "$SYNC_BRANCH" "$DEFAULT_BASE"

log "applying patches with \`git am --keep-cr --whitespace=fix\`"
if ! git am --keep-cr --whitespace=fix "$PATCH_DIR"/*.patch; then
  cat <<EOF >&2

[sync-upstream] git am stopped due to a conflict or rejected hunk.

  Next steps:
    1. Resolve conflicts in the affected files.
    2. \`git add <files>\` and \`git am --continue\`.
       (Or \`git am --skip\` to drop the offending patch — record it in
        UPSTREAM_SYNC.md "Deliberately skipped patches".)
    3. Rerun this script with --resume to apply the remaining patches:
         ./scripts/sync-upstream.sh --resume

EOF
  exit 1
fi

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------

log "applied $PATCH_COUNT patch(es) onto '$SYNC_BRANCH'"
log "remember to:"
log "  - update the Last-synced line in $SYNC_LOG_FILE to $UPSTREAM_HEAD_SHA"
log "  - push '$SYNC_BRANCH' and open a PR titled: chore(sync): upstream ${UPSTREAM_HEAD_SHA:0:7}"

exit 0
