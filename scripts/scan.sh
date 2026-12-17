#!/usr/bin/env bash
# Read-only disk usage report. Never deletes anything.
set -u
DATA="/System/Volumes/Data"

echo "=== df ==="
df -h "$DATA" | tail -1

echo
echo "=== home top ==="
du -sh "$HOME"/* 2>/dev/null | sort -rh | head -25

echo
echo "=== ~/Library top ==="
du -sh "$HOME"/Library/* 2>/dev/null | sort -rh | head -25

echo
echo "=== hidden home top ==="
du -sh "$HOME"/.[a-zA-Z]* 2>/dev/null | sort -rh | head -25

echo
echo "=== Orca worktrees ==="
du -sh "$HOME"/orca/workspaces/*/* 2>/dev/null | sort -rh | head -25

echo
echo "=== Disk-O cache (do NOT delete) ==="
du -sh "$HOME/Library/Containers/Mail.Ru.DiskO.as/Data/Disk-O.as.mounts" 2>/dev/null || true

echo
echo "=== Parallels (do NOT delete) ==="
du -sh "$HOME"/Parallels/* 2>/dev/null || true

echo
echo "=== Homebrew top ==="
du -sh /opt/homebrew/Cellar/* 2>/dev/null | sort -rh | head -10
