---
name: macos-disk-cleaner
description: >-
  Safe macOS SSD cleanup: caches, logs, dev tool caches, old Node/Rust toolchains,
  browser/Telegram/Godot/VS Code caches, old Orca worktrees, Disk-O offline cache via GUI.
  Use when the user asks «очисти диск», «мало места на SSD», «что можно удалить»,
  «disk cleanup», «free up space» on macOS. Never delete Parallels VM or Disk-O mount data.
---

# macOS Disk Cleaner

##invocation
Read `skills/macos-disk-cleaner/SKILL.md` in this repo for the full checklist. Run scripts in `scripts/` with `--dry-run` first.

## Non-negotiable safety rules

1. **Parallels VM — never delete.** `~/Parallels/*.pvm`, especially `Windows 11.pvm`, is forbidden even if unused.
2. **Disk-O mount — never `rm` it.** `~/Library/Containers/Mail.Ru.DiskO.as/Data/Disk-O.as.mounts` is the cloud mirror; manual deletion can delete cloud files. Use Disk-O GUI → Настройки → «Автоматически запоминать файлы» → Настроить / set cache size.
3. Dry-run first, then apply one step at a time with `df -h /System/Volumes/Data` between steps.
4. Keep recent/active worktrees. Use `orca terminal list --json` and `orca workspace cleanup preview` before removing any Orca worktree.
5. Delete caches, never live profiles/settings/databases.

## Verified cleanup order (2026-12-17)

1. Truncate huge stale logs (e.g. `/opt/homebrew/var/log/php-fpm.log` 913 MB), remove app caches/logs (Firefox/Google/Yandex/node-gyp/composer/Thunderbird/Orca updater/VS Code logs & CachedData/Obsidian Cache/wallpaper cache/Disk-O logs).
2. Dev caches: `go clean -modcache`, remove `~/.bun/install/cache`, `~/.cargo/registry/{cache,src}`, `npm cache clean --force`, `uv cache clean`, `pip3 cache purge`, `brew cleanup --prune=all && brew autoremove`.
3. Old runtimes: `nvm uninstall v16.20.2 v18.20.8 v20.19.5 v24.21.0 v22.23.1` (keep default `v22.23.4` and `v22.20.0` with many global packages), `rustup toolchain uninstall nightly-2025-11-15-aarch64-apple-darwin`.
4. App caches: Godot old export templates, VS Code WebStorage/CacheStorage + old workspaceStorage/History, Firefox orphan profiles/crash reports, Telegram old cloud media cache with app quit/reopen.
5. Old Orca worktrees: `orca worktree rm --worktree path:<dir> --delete-branch --json` only after `git status`, `orca terminal list`, and activity checks. Skip dirty/recent/live worktrees.
6. Disk-O: GUI only, set «Объем памяти для хранения файлов» / disable fast access; verify cloud has files first.

## Scripts

- `scripts/scan.sh` — read-only top usage report.
- `scripts/clean_safe.sh` — steps 1–3.
- `scripts/clean_apps.sh` — step 4 (except Telegram).
- `scripts/clean_telegram_media.sh` — Telegram step 4.
- `scripts/clean_orca_worktrees.sh DAYS` — step 5, default 7 days.

Every destructive script takes `--dry-run` by default; pass `--apply` to actually delete.
