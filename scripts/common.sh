#!/usr/bin/env bash
# Shared helpers. Source from other scripts.
set -u

MODE="${MODE:-dry-run}"

usage_common() {
  cat <<'EOF'
Safety: scripts are dry-run by default.
  --dry-run  print actions only (default)
  --apply    actually perform deletions
EOF
}

parse_mode() {
  MODE="dry-run"
  for arg in "$@"; do
    case "$arg" in
      --apply) MODE="apply" ;;
      --dry-run) MODE="dry-run" ;;
      -h|--help) usage_common; exit 0 ;;
    esac
  done
}

hr() { printf '%s\n' "------------------------------------------------------------"; }

log() { printf '%s\n' "$*"; }

run() {
  if [ "$MODE" = "apply" ]; then
    eval "$@"
  else
    printf '[dry-run] %s\n' "$*"
  fi
}

df_report() {
  hr
  log "Disk usage:"
  df -h /System/Volumes/Data | tail -1
}

# Remove a path or its contents safely. Keeps running apps' top-level dir.
rm_path() {
  local p="$1"
  [ -e "$p" ] || return 0
  log "remove $p ($(du -sh "$p" 2>/dev/null | cut -f1))"
  run "rm -rf \"$p\""
}

# Empty a directory but keep the directory itself (e.g. browser caches while app runs).
empty_dir() {
  local d="$1"
  [ -d "$d" ] || return 0
  log "empty $d ($(du -sh "$d" 2>/dev/null | cut -f1))"
  run "rm -rf \"$d\"/* \"$d\"/.[!.]* 2>/dev/null || true"
}

# Truncate a file in place (preserves permissions/inode).
truncate_file() {
  local f="$1"
  [ -f "$f" ] || return 0
  log "truncate $f ($(du -sh "$f" 2>/dev/null | cut -f1))"
  run ": > \"$f\""
}
