#!/usr/bin/env bash
# Remove only stale Orca worktrees. Dry-run by default.
# Usage: clean_orca_worktrees.sh [DAYS] [--dry-run|--apply]
set -u
source "$(dirname "$0")/common.sh"

DAYS=7
POSITIONAL=()
for arg in "$@"; do
  case "$arg" in
    --apply) MODE="apply" ;;
    --dry-run) MODE="dry-run" ;;
    -h|--help) echo "Usage: $0 [DAYS] [--dry-run|--apply]"; exit 0 ;;
    *) POSITIONAL+=("$arg") ;;
  esac
done
[ "${#POSITIONAL[@]}" -gt 0 ] && DAYS="${POSITIONAL[0]}"

BASE="${ORCA_WORKSPACE_BASE:-$HOME/orca/workspaces/igrasu.ru}"
df_report
hr; log "== Orca worktrees older than $DAYS days (mode=$MODE) =="

if ! command -v orca >/dev/null 2>&1; then
  log "orca CLI not found; nothing removed."
  exit 0
fi

# Active terminals/workspaces must be excluded.
ACTIVE_PATHS=$(orca terminal list --json 2>/dev/null | python3 -c '
import sys,json
try:
 j=json.load(sys.stdin)
 for t in j.get("result",{}).get("terminals",[]):
  p=t.get("worktreePath")
  if p: print(p)
except Exception: pass
' 2>/dev/null)

for d in "$BASE"/*/; do
  [ -d "$d" ] || continue
  d="${d%/}"
  b=$(basename "$d")
  [ -e "$d/.git" ] || { log "skip $b (not a git worktree)"; continue; }

  # Keep recent directories.
  if ! find "$d" -maxdepth 0 -mtime "+$DAYS" | grep -q .; then
    log "skip $b (modified within $DAYS days)"
    continue
  fi

  # Keep worktrees with live Orca terminals.
  if printf '%s\n' "$ACTIVE_PATHS" | grep -Fxq "$d"; then
    log "skip $b (live terminal)"
    continue
  fi

  # Keep dirty worktrees and worktrees with recent non-generated file edits.
  dirty=$(git -C "$d" status --porcelain 2>/dev/null | wc -l | tr -d ' ')
  if [ "$dirty" != "0" ]; then log "skip $b (dirty: $dirty files)"; continue; fi
  recent=$(find "$d" -type f -mmin -1440 \
    ! -path "*/node_modules/*" ! -path "*/.git/*" ! -path "*/vendor/composer/*" 2>/dev/null | wc -l | tr -d ' ')
  if [ "$recent" != "0" ]; then log "skip $b ($recent files edited in last 24h)"; continue; fi

  sz=$(du -sh "$d" 2>/dev/null | cut -f1)
  log "remove $b ($sz)"
  if [ "$MODE" = "apply" ]; then
    out=$(orca worktree rm --worktree "path:$d" --delete-branch --json 2>&1)
    printf '%s\n' "$out" | head -c 400
    printf '\n'
  fi
done

df_report
log "Done ($MODE). Never use plain rm -rf on a Git worktree: it leaves .git/worktrees metadata."
