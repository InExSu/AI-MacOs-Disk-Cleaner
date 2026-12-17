---
name: macos-disk-cleaner
license: MIT
description: >-
  Clean a macOS SSD safely: caches, logs, dev tool caches, old Node/Rust toolchains,
  browser/Telegram/Godot/VS Code caches, old Orca worktrees and Disk-O offline cache via
  the app GUI. Activates on «очисти диск», «мало места на SSD», «что можно удалить»,
  «disk cleanup», «free up space» on macOS. Do NOT apply to Windows/Linux, and never
  delete Parallels VMs or Disk-O mount data manually.
---

# macOS Disk Cleaner

This skill captures a real 2026-12-17 cleanup on a macOS dev machine with Parallels,
Disk-O, Orca worktrees and many AI CLI tools. It is deliberately conservative:
caches and stale workspaces only.

## Hard prohibitions

- **Parallels VM:** never delete `~/Parallels/*.pvm`. Report it as large but forbidden.
- **Disk-O mounts:** never `rm -rf ~/Library/Containers/Mail.Ru.DiskO.as/Data/Disk-O.as.mounts`.
  It mirrors the cloud; deletions can propagate. Use the Disk-O GUI:
  Настройки → «Доступ к файлам без сети» → «Автоматически запоминать файлы» → Настроить,
  reduce the fast-access cache size or disable it after verifying files are in the cloud.
- **Active work:** never remove an Orca worktree with live terminals, recent edits,
  uncommitted changes, or an active automation. Check with:
  - `orca workspace cleanup preview`
  - `orca terminal list --json`
  - `git -C <worktree> status --porcelain`
  - file mtimes excluding `node_modules`/`.git`
- **Profiles/data:** never delete browser/Telegram profiles, only their cache subdirectories.
- Never touch `/System`, `/Library/Developer/CommandLineTools`, `/Applications`.

## Workflow

1. Report current usage: `df -h /System/Volumes/Data`.
2. Find top consumers: `du -sh ~/* ~/Library/* ~/.[a-zA-Z]* 2>/dev/null | sort -rh | head`.
3. Run scripts in this repo with `--dry-run` first. Apply one script at a time and re-check `df`.
4. For Disk-O, hand off GUI steps to the user if background clicks are not verified; never force it.

## Cleanup checklist

### 1. Caches and logs

- Truncate huge stale logs: `: > /opt/homebrew/var/log/php-fpm.log` (was 913 MB).
- Remove (contents only, keep running apps alive):
  - `~/Library/Caches/Firefox/*`, `~/Library/Caches/Google/*` (contents only; dirs may be recreated)
  - `~/Library/Caches/Yandex`, `node-gyp`, `composer`, `Thunderbird`, `com.stablyai.orca`, `orca-updater`, `typescript`, `GeoServices`, `CloudKit`, `com.apple.helpd`, `bun`
  - `~/Library/Application Support/Code/logs`, `CachedData`, `Cache`, `CachedExtensionVSIXs`
  - `~/Library/Application Support/orca/logs`
  - `~/Library/Application Support/obsidian/Cache`, `Code Cache`
  - wallpaper cache under `~/Library/Containers/com.apple.wallpaper.agent/.../Caches`
  - `~/Library/Containers/Mail.Ru.DiskO.as/Data/Library/Application Support/Disk-O/logs`

### 2. Dev caches

```bash
go clean -modcache
rm -rf ~/.bun/install/cache
rm -rf ~/.cargo/registry/cache ~/.cargo/registry/src
npm cache clean --force
uv cache clean; pip3 cache purge
pnpm store prune
brew cleanup --prune=all; brew autoremove
```

### 3. Old runtimes (verify with `nvm current` / PATH first)

Keep the version in PATH and versions with needed global packages. On this machine:
keep `v22.23.4` (default) and `v22.20.0` (many global CLIs). Removed:
`v16.20.2 v18.20.8 v20.19.5 v24.21.0 v22.23.1`.
Rust nightly `nightly-2025-11-15` was removed; stable kept.

### 4. Application caches

- Godot: keep current editor templates (4.6.1.stable for Godot 4.6.1); delete older `export_templates/*` and `templates/*`.
- VS Code: delete all `WebStorage/*/CacheStorage`, old `User/workspaceStorage` dirs (mtime >14d), old `User/History` dirs (>30d).
- Firefox: keep `Profiles/if9g9sv2.Default User`; delete orphan profiles and `Crash Reports`.
- Telegram: quit app, remove old `telegram-cloud-*_partial` and stale `cache/` files, reopen app. Verify app state.

### 5. Orca worktrees

Use `orca worktree rm --worktree path:<dir> --delete-branch --json`.
Prefer `--delete-branch` only when Orca proves the branch is merged. Never use plain `rm -rf`
on a Git worktree: it leaves `.git/worktrees` metadata behind.

### 6. Disk-O GUI

User opened Disk-O → Настройки → «Автоматически запоминать файлы» → Настроить.
The panel showed the fast-access cache size slider (was 3.9 GB; max 387 GB) and the
separate `Disk-O.as.mounts` folder (160 GB) is the offline mirror. Set the slider low
only after confirming files are safely in the cloud. Do not script the mount deletion.

## Results of the original run

- Before: 417 GB used / 23 GB free on `/System/Volumes/Data`.
- After: 363 GB used / 76 GB free.
- Freed mostly by removing 11 stale Orca worktrees (~50 GB) plus caches/toolchains.
- Disk-O and Parallels were left intact.
