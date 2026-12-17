#!/usr/bin/env bash
# Safe caches, logs, dev caches, old Node/Rust toolchains. Dry-run by default.
set -u
source "$(dirname "$0")/common.sh"
parse_mode "$@"
df_report

hr; log "== Stale logs =="
truncate_file "/opt/homebrew/var/log/php-fpm.log"
truncate_file "$HOME/Library/Logs/wb-hub-proxy.agent.err"
truncate_file "$HOME/Library/Logs/wkbdy2api.agent.log"
rm_path "$HOME/Library/Application Support/Code/logs"
rm_path "$HOME/Library/Application Support/orca/logs"
rm_path "$HOME/Library/Containers/Mail.Ru.DiskO.as/Data/Library/Application Support/Disk-O/logs"

hr; log "== Browser/app caches (keep top-level dirs) =="
empty_dir "$HOME/Library/Caches/Firefox"
empty_dir "$HOME/Library/Caches/Google"
for d in \
  "$HOME/Library/Caches/Yandex" \
  "$HOME/Library/Caches/node-gyp" \
  "$HOME/Library/Caches/composer" \
  "$HOME/Library/Caches/Thunderbird" \
  "$HOME/Library/Caches/com.stablyai.orca" \
  "$HOME/Library/Caches/orca-updater" \
  "$HOME/Library/Caches/typescript" \
  "$HOME/Library/Caches/GeoServices" \
  "$HOME/Library/Caches/CloudKit" \
  "$HOME/Library/Caches/com.apple.helpd" \
  "$HOME/Library/Caches/com.apple.preferencepanes.usercache" \
  "$HOME/Library/Caches/ru.keepcoder.Telegram" \
  "$HOME/Library/Caches/com.colliderli.iina" \
  "$HOME/Library/Caches/bun" \
  "$HOME/Library/Caches/com.colliderli.iina" \
  "$HOME/Library/Application Support/Code/CachedData" \
  "$HOME/Library/Application Support/Code/Cache" \
  "$HOME/Library/Application Support/Code/CachedExtensionVSIXs" \
  "$HOME/Library/Application Support/obsidian/Cache" \
  "$HOME/Library/Application Support/obsidian/Code Cache" \
  "$HOME/Library/Containers/com.apple.wallpaper.agent/Data/Library/Caches/com.apple.wallpaper.caches"; do
  rm_path "$d"
done

hr; log "== Dev package caches =="
if [ "$MODE" = "apply" ]; then
  log "go clean -modcache"; go clean -modcache 2>/dev/null || true
  log "npm cache clean --force"; npm cache clean --force >/dev/null 2>&1 || true
  log "uv cache clean"; (uv cache clean >/dev/null 2>&1 || true)
  log "pip3 cache purge"; (pip3 cache purge >/dev/null 2>&1 || true)
  log "brew cleanup/autoremove"; (brew cleanup --prune=all >/dev/null 2>&1 || true); (brew autoremove >/dev/null 2>&1 || true)
else
  log "[dry-run] go clean -modcache; npm cache clean --force; uv cache clean; pip3 cache purge; brew cleanup --prune=all; brew autoremove"
fi
rm_path "$HOME/.bun/install/cache"
rm_path "$HOME/.cargo/registry/cache"
rm_path "$HOME/.cargo/registry/src"

hr; log "== Old Node versions (keep v22.23.4 default and v22.20.0 with global packages) =="
for v in v16.20.2 v18.20.8 v20.19.5 v24.21.0 v22.23.1; do
  if [ -d "$HOME/.nvm/versions/node/$v" ]; then
    log "nvm uninstall $v"
    if [ "$MODE" = "apply" ]; then
      source "$HOME/.nvm/nvm.sh" 2>/dev/null && nvm uninstall "$v" >/dev/null 2>&1 || true
    fi
  fi
done

hr; log "== Old Rust nightly =="
if rustup toolchain list 2>/dev/null | grep -q nightly-2025-11-15; then
  log "rustup toolchain uninstall nightly-2025-11-15-aarch64-apple-darwin"
  if [ "$MODE" = "apply" ]; then
    rustup toolchain uninstall nightly-2025-11-15-aarch64-apple-darwin >/dev/null 2>&1 || true
  fi
fi

df_report
log "Done ($MODE)."
