#!/usr/bin/env bash
# Remove stale Telegram cloud media cache. Dry-run by default.
# Only touches the postbox/media cache, never the account database or settings.
set -u
source "$(dirname "$0")/common.sh"
parse_mode "$@"
df_report

BASE="${TELEGRAM_BASE:-$HOME/Library/Group Containers/6N38VWS5BX.ru.keepcoder.Telegram/stable/account-10948311523500567232/postbox/media}"
AGE_DAYS="${TELEGRAM_AGE_DAYS:-2}"

if [ ! -d "$BASE" ]; then
  log "Telegram media dir not found: $BASE"
  df_report
  exit 0
fi

hr; log "== Telegram media cache =="
du -sh "$BASE" 2>/dev/null || true
log "Removing telegram-cloud-* files older than $AGE_DAYS days and partial downloads."

if [ "$MODE" = "apply" ]; then
  osascript -e 'tell application "Telegram" to quit' >/dev/null 2>&1 || true
  sleep 3
  if pgrep -x Telegram >/dev/null 2>&1 || pgrep -f "/Applications/Telegram.app/Contents/MacOS/Telegram" >/dev/null 2>&1; then
    log "ERROR: Telegram is still running; aborting to avoid corrupting cache."
    exit 1
  fi
fi

find "$BASE" -maxdepth 1 -type f -name 'telegram-cloud-*' -mtime "+$AGE_DAYS" -print 2>/dev/null | while IFS= read -r f; do
  log "remove $f ($(du -sh "$f" 2>/dev/null | cut -f1))"
  run "rm -f \"$f\""
done
rm_path "$BASE/cache"

if [ "$MODE" = "apply" ]; then
  open -a Telegram >/dev/null 2>&1 || true
  log "Telegram reopened."
fi

df_report
log "Done ($MODE)."
