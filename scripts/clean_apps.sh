#!/usr/bin/env bash
# Godot / VS Code / Firefox cache cleanup. Dry-run by default.
set -u
source "$(dirname "$0")/common.sh"
parse_mode "$@"
df_report

hr; log "== Godot: keep only the export templates matching the installed Godot version =="
# Installed Godot.app was 4.6.1 -> keep 4.6.1.stable. Change if you upgrade Godot.
GODOT_KEEP="${GODOT_KEEP:-4.6.1.stable}"
G="$HOME/Library/Application Support/Godot"
for d in "$G/export_templates"/* "$G/templates"/*; do
  [ -d "$d" ] || continue
  b=$(basename "$d")
  if [ "$b" != "$GODOT_KEEP" ]; then rm_path "$d"; fi
done

hr; log "== VS Code: webview cache, old workspaceStorage and History =="
find "$HOME/Library/Application Support/Code/WebStorage" -maxdepth 2 -type d -name CacheStorage 2>/dev/null | while IFS= read -r d; do rm_path "$d"; done
find "$HOME/Library/Application Support/Code/User/workspaceStorage" -maxdepth 1 -mindepth 1 -type d -mtime +14 2>/dev/null | while IFS= read -r d; do rm_path "$d"; done
find "$HOME/Library/Application Support/Code/User/History" -maxdepth 1 -mindepth 1 -type d -mtime +30 2>/dev/null | while IFS= read -r d; do rm_path "$d"; done

hr; log "== Firefox: keep the default profile, delete orphan profiles and crash reports =="
FP="$HOME/Library/Application Support/Firefox/Profiles"
DEFAULT_PROFILE=$(grep -A1 '^\[Profile' "$HOME/Library/Application Support/Firefox/profiles.ini" 2>/dev/null | grep '^Path=' | head -1 | cut -d= -f2 | xargs basename 2>/dev/null)
[ -n "$DEFAULT_PROFILE" ] || DEFAULT_PROFILE="if9g9sv2.Default User"
for d in "$FP"/*; do
  [ -d "$d" ] || continue
  [ "$(basename "$d")" = "$DEFAULT_PROFILE" ] && continue
  rm_path "$d"
done
rm_path "$HOME/Library/Application Support/Firefox/Crash Reports"

df_report
log "Done ($MODE). Restart VS Code / Godot only if you want to verify clean state."
