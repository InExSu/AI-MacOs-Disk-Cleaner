# AI-MacOs-Disk-Cleaner

Опыт безопасной очистки SSD на macOS: кэши, логи, dev-кэши, старые Node/Rust-тулчейны,
кэши браузеров/Telegram/Godot/VS Code, старые worktree Orca и офлайн-кэш Disk-O.

**Главное правило: никогда не удалять Parallels VM (`~/Parallels/*.pvm`) и не трогать руками
`Disk-O.as.mounts` — это может удалить файлы из облака.**

## Состав

- `SKILL.md` — краткое правило для агента: как безопасно чистить диск.
- `skills/macos-disk-cleaner/SKILL.md` — та же инструкция в формате skills-совместимого пакета.
- `scripts/scan.sh` — только читает и показывает, кто занимает место (dry-run, без удаления).
- `scripts/clean_safe.sh` — безопасные кэши/логи/dev-кэши/старые Node/Rust/shop-кэши (dry-run по умолчанию).
- `scripts/clean_apps.sh` — кэши приложений: Godot, VS Code, Firefox (dry-run по умолчанию).
- `scripts/clean_telegram_media.sh` — старый медиа-кэш Telegram с остановкой приложения (dry-run по умолчанию).
- `scripts/clean_orca_worktrees.sh` — удаляет только старые Orca worktree через `orca worktree rm` (dry-run по умолчанию).
- `docs/2026-12-17-cleanup-report.md` — что реально было сделано и сколько освобождено.

## Быстрый старт

```bash
cd /Users/michaelpopov/Documents/GitHub/_Different/AI/AI-MacOs-Disk-Cleaner

# 1) посмотреть, кто ест место (безопасно, ничего не удаляет)
./scripts/scan.sh

# 2) посмотреть, что удалят скрипты
./scripts/clean_safe.sh --dry-run
./scripts/clean_apps.sh --dry-run
./scripts/clean_telegram_media.sh --dry-run
./scripts/clean_orca_worktrees.sh 7 --dry-run

# 3) применять по одному скрипту, проверяя df после каждого
./scripts/clean_safe.sh
df -h /System/Volumes/Data
```

## Запрещено

- Удалять `~/Parallels/Windows 11.pvm` или любые `.pvm` (даже если кажется, что не используются).
- Удалять `~/Library/Containers/Mail.Ru.DiskO.as/Data/Disk-O.as.mounts` руками: Disk-O синхронизирует это с облаком.
- Чистить активные Orca worktree с незакоммиченными изменениями, live-терминалами или свежей активностью.
- Удалять активные/profile-директории Firefox/Chrome/Telegram; чистить только кэш.
- Трогать системные каталоги `/System`, `/Library/Developer/CommandLineTools`, `/Applications`.

## Результат 2026-12-17

До очистки: ~417 ГБ занято, ~23 ГБ свободно. После: ~363 ГБ занято, ~76 ГБ свободно
(основное — старые Orca worktree). Disk-O и Parallels остались нетронутыми.
