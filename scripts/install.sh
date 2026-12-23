#!/bin/bash
# Install or update DeskSweep from the bundled app archive.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
ASSET="$ROOT/assets/DeskSweep.app.zip"
APP_NAME="DeskSweep.app"
OPEN_AFTER=1

for arg in "$@"; do
  case "$arg" in
    --no-open) OPEN_AFTER=0 ;;
    -h|--help)
      echo "用法: bash scripts/install.sh [--no-open]"
      echo "环境变量: DESKSWEEP_DEST=/path  指定安装目录（默认 /Applications，不可写时用 ~/Applications）"
      exit 0 ;;
    *) echo "未知参数: $arg" >&2; exit 2 ;;
  esac
done

if [ "$(uname -s)" != "Darwin" ]; then
  echo "DeskSweep 仅支持 macOS。" >&2; exit 1
fi
MACOS_MAJOR="$(sw_vers -productVersion | cut -d. -f1)"
if [ "$MACOS_MAJOR" -lt 14 ]; then
  echo "需要 macOS 14 或更新版本（当前 $(sw_vers -productVersion)）。" >&2; exit 1
fi
if [ "$(uname -m)" != "arm64" ]; then
  echo "提示: 当前预编译版为 Apple Silicon (arm64) 构建，Intel Mac 可能无法运行。" >&2
fi
if [ ! -f "$ASSET" ]; then
  echo "缺少安装包: $ASSET" >&2; exit 1
fi

DEST="${DESKSWEEP_DEST:-}"
if [ -z "$DEST" ]; then
  if [ -w /Applications ]; then DEST="/Applications"; else DEST="$HOME/Applications"; fi
fi
mkdir -p "$DEST"
TARGET="$DEST/$APP_NAME"

TMP="$(mktemp -d "${TMPDIR:-/tmp}/desksweep-install.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT
echo "解压并校验安装包..."
ditto -x -k "$ASSET" "$TMP"
NEW="$TMP/$APP_NAME"
if [ ! -d "$NEW" ]; then
  echo "安装包内容异常：未找到 $APP_NAME" >&2; exit 1
fi
if ! codesign --verify --deep --strict "$NEW" 2>/dev/null; then
  echo "应用签名校验失败，安装包可能不完整。" >&2; exit 1
fi
xattr -dr com.apple.quarantine "$NEW" 2>/dev/null || true
NEW_VER="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$NEW/Contents/Info.plist" 2>/dev/null || echo '?')"
NEW_SHA="$(shasum -a 256 "$NEW/Contents/MacOS/DeskSweep" | awk '{print $1}')"

SAME=0
if [ -d "$TARGET" ] && codesign --verify --deep --strict "$TARGET" 2>/dev/null; then
  OLD_SHA="$(shasum -a 256 "$TARGET/Contents/MacOS/DeskSweep" 2>/dev/null | awk '{print $1}')"
  [ -n "$OLD_SHA" ] && [ "$OLD_SHA" = "$NEW_SHA" ] && SAME=1
fi

if [ "$SAME" = "1" ]; then
  echo "已安装相同版本 DeskSweep $NEW_VER: $TARGET"
else
  if pgrep -f "$TARGET/Contents/MacOS/DeskSweep" >/dev/null 2>&1; then
    echo "退出正在运行的旧版本..."
    pkill -f "$TARGET/Contents/MacOS/DeskSweep" 2>/dev/null || true
    sleep 1
  fi
  rm -rf "$TARGET"
  ditto "$NEW" "$TARGET"
  xattr -dr com.apple.quarantine "$TARGET" 2>/dev/null || true
  if ! codesign --verify --deep --strict "$TARGET" 2>/dev/null; then
    echo "安装后签名校验失败。" >&2; exit 1
  fi
  echo "已安装 DeskSweep $NEW_VER 到 $TARGET"
fi

if [ "$OPEN_AFTER" = "1" ]; then
  echo "启动 DeskSweep..."
  open "$TARGET"
  echo "已打开。应用在菜单栏显示为圆形图标，首次真实扫描时请在 系统设置 → 隐私与安全性 中允许访问桌面并控制 Finder。"
else
  OPEN_CMD="open \"$TARGET\""
  echo "未启动（--no-open）。需要时运行: $OPEN_CMD"
fi
