#!/usr/bin/env bash
# 构建发行包：dist/eggy-skills-vX.Y.Z.zip（顶层只有 eggy/）+ SHA256
set -euo pipefail

VERSION="${1:-v1.0.0}"
case "$VERSION" in
  v*) ;;
  *) VERSION="v$VERSION" ;;
esac

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if [ ! -f "eggy/SKILL.md" ]; then
  echo "找不到 eggy/SKILL.md，请在仓库根目录执行" >&2
  exit 1
fi
for f in "eggy/bin/eggy-shot.exe" "eggy/bin/eui.exe"; do
  [ -f "$f" ] || { echo "缺少随包工具：$f" >&2; exit 1; }
done

rm -rf dist
mkdir -p dist
ZIP="dist/eggy-skills-$VERSION.zip"

# -y 保留符号链接（当前没有），排除系统垃圾文件
zip -qr "$ZIP" eggy \
  -x "*.DS_Store" \
  -x "__pycache__/*" \
  -x "*/__pycache__/*"

# 校验顶层目录
TOPS="$(zipinfo -1 "$ZIP" | awk -F/ '{print $1}' | sort -u)"
if [ "$TOPS" != "eggy" ]; then
  echo "zip 顶层目录不是唯一的 eggy/：$TOPS" >&2
  exit 1
fi

if command -v sha256sum >/dev/null 2>&1; then
  HASH="$(sha256sum "$ZIP" | awk '{print $1}')"
else
  HASH="$(shasum -a 256 "$ZIP" | awk '{print $1}')"
fi
printf '%s  %s\n' "$HASH" "$(basename "$ZIP")" > "$ZIP.sha256"

SIZE="$(du -h "$ZIP" | cut -f1)"
COUNT="$(find eggy -type f | wc -l | tr -d ' ')"

echo
echo "完成：$ZIP"
echo "  版本：$VERSION"
echo "  文件：$COUNT 个 / $SIZE"
echo "  SHA256：$HASH"
