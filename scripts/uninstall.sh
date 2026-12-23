#!/bin/bash
# Remove DeskSweep.app. Data is kept unless --purge is given.
set -euo pipefail

PURGE=0
for arg in "$@"; do
  case "$arg" in
    --purge) PURGE=1 ;;
    -h|--help)
      echo "用法: bash scripts/uninstall.sh [--purge]"
      echo "  --purge  同时删除清扫历史 (~/Library/Application Support/DeskSweep) 与设置 (local.lyf.desksweep)"
      exit 0 ;;
    *) echo "未知参数: $arg" >&2; exit 2 ;;
  esac
done

REMOVED=0
check_dir() {
  local app="$1/DeskSweep.app"
  if [ -d "$app" ]; then
    if pgrep -f "$app/Contents/MacOS/DeskSweep" >/dev/null 2>&1; then
      pkill -f "$app/Contents/MacOS/DeskSweep" 2>/dev/null || true
      sleep 1
    fi
    rm -rf "$app"
    echo "已移除 $app"
    REMOVED=1
  fi
}

if [ -n "${DESKSWEEP_DEST:-}" ]; then
  check_dir "$DESKSWEEP_DEST"
else
  check_dir "/Applications"
  check_dir "$HOME/Applications"
fi

if [ "$PURGE" = "1" ]; then
  rm -rf "$HOME/Library/Application Support/DeskSweep"
  defaults delete local.lyf.desksweep 2>/dev/null || true
  echo "已清除历史记录与设置。"
else
  echo "历史记录与设置已保留（~/Library/Application Support/DeskSweep，local.lyf.desksweep）；加 --purge 可一并清除。"
fi
[ "$REMOVED" = "1" ] || echo "未找到已安装的 DeskSweep.app。"
