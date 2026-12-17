# Очистка SSD macOS — отчёт 2026-12-17

## Исходная ситуация

- `/System/Volumes/Data`: 460 ГБ всего, занято ~417 ГБ, свободно ~23 ГБ (95%).
- Крупнейшие потребители:
  - 160 ГБ — `~/Library/Containers/Mail.Ru.DiskO.as/.../Disk-O.as.mounts` (офлайн-копии облака Mail.ru Disk-O)
  - 98 ГБ — `~/Parallels/Windows 11.pvm` (**запрещено удалять**, по требованию пользователя)
  - 92 ГБ — `~/orca/workspaces/igrasu.ru` (23 Git worktree)
  - 33 ГБ — `~/Documents/GitHub` (в основном `_Different/_Games/igrasu.ru`)
  - 14 ГБ — `/opt/homebrew`, 13 ГБ — `~/.local`, 6 ГБ — `~/.nvm`

## Что сделано

### 1. Кэши и логи (~2,6 ГБ)

Удалены/урезаны: лог `php-fpm.log` (913 МБ), логи wb-hub/wkbdy2api,
кэши Firefox/Google/Yandex/node-gyp/composer/Thunderbird/Orca updater/Obsidian/VS Code/wallpaper,
логи VS Code/Orca/Disk-O.

### 2. Dev-кэши и старые тулчейны (~5,6 ГБ)

- `go clean -modcache`, `npm cache clean --force`, `uv cache clean`, `pip3 cache purge`
- удалены `~/.bun/install/cache`, `~/.cargo/registry/{cache,src}`
- `brew cleanup --prune=all && brew autoremove`
- удалены Node v16.20.2, v18.20.8, v20.19.5, v24.21.0, v22.23.1
  (оставлены v22.23.4 по умолчанию и v22.20.0 с большим числом глобальных пакетов)
- удалён Rust nightly-2025-11-15

### 3. Кэши приложений (~3,3 ГБ)

- Godot: удалены старые export templates (3.5, 4.3, 4.6.2) и `templates/` 3.x, оставлен 4.6.1
- VS Code: `WebStorage/*/CacheStorage`, 130 старых workspaceStorage, 2068 старых History
- Firefox: 3 неиспользуемых профиля и Crash Reports
- Telegram: при закрытом приложении удалены старые `telegram-cloud-*` и `cache/`, приложение переоткрыто

### 4. Старые Orca worktree (~50 ГБ)

Удалены через `orca worktree rm --worktree path:<dir> --delete-branch --json`
только worktree без live-терминалов, без незакоммиченных изменений и без недавней активности:
`opah`, `sauger`, `disaster-simulator-3872`, `kotoblocks-3877`, `swingverse-3875`,
`solis-isle-3880`, `interactive-robot-kinematics-3887`, `issue-3884`, `issue-3893`,
`issue-3915`, `auto-05-00-run-10-20261217T0200`.

Оставлены активные: `issue-3900`, `issue-3898`, `decoraki-3813-2`, `issue-3806`,
`issue-3916` (live terminal), `issue-3697`, `issue-3575`, `game-tests-2300`, `issue-3723-ironfront`.

### 5. Disk-O (GUI)

Через `orca computer` (Qt-окно без accessibility-дерева, только скриншоты/клики) открыто
«НастройкиDisk-O → Доступ к файлам без сети → Автоматически запоминать файлы → Настроить».
Показывается переключатель «Использовать быстрый доступ» и ползунок объёма кэша
(текущее значение ~3.9 ГБ для «быстрого доступа»; общий `Disk-O.as.mounts` ещё ~132 ГБ).
Пользователь должен сам решить, уменьшать ли кэш и отключать ли офлайн-доступ, потому что
удаление в смонтированной папке опасно для облачных файлов.

## Результат

- Было: ~417 ГБ занято / ~23 ГБ свободно
- Стало после чистки: ~363 ГБ занято / ~76 ГБ свободно
- Parallels VM и Disk-O монтированные данные не удалялись.

## Уроки

1. Qt-приложение Disk-O не отдаёт accessibility-дерево через Orca computer; работать можно только по скриншоту/координатам, и лучше не делать это в фоне без визуального подтверждения.
2. `orca workspace cleanup preview` может ничего не предлагать удалять, хотя на диске лежит десятки ГБ старых worktree; проверять нужно вручную (`git status`, live terminals, mtime).
3. `orca worktree rm --delete-branch` успешно удалил worktree, у которых ветка уже влита/запушена;有些 ветки остались (`branch=False`), но сами каталоги удалены.
4. Медиа-кэш Telegram лучше чистить только при закрытом приложении и только `telegram-cloud-*` + `cache/`.
5. Скрипты в этом репозитории делают dry-run по умолчанию и не трогают Parallels/Disk-O mounts.
