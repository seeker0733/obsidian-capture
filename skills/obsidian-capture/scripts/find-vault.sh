#!/usr/bin/env bash
# find-vault.sh - 定位 Obsidian vault 根目录
# 优先级：
#   1. $OBSIDIAN_VAULT 环境变量（用户显式指定）
#   2. obsidian.json 中 open:true 的 vault
#   3. obsidian.json 中任意一个 vault
#   失败：退出码 1，输出错误信息到 stderr（提示用户自己提供路径），不硬编码猜测。
# 输出（成功）：vault 根目录绝对路径

set -euo pipefail

# 1. 环境变量显式指定
if [ -n "${OBSIDIAN_VAULT:-}" ]; then
  echo "$OBSIDIAN_VAULT"
  exit 0
fi

# 定位 obsidian.json（macOS / Linux 常见位置）
OBSIDIAN_JSON=""
for p in \
  "$HOME/Library/Application Support/obsidian/obsidian.json" \
  "$HOME/.config/obsidian/obsidian.json" \
  "$HOME/.obsidian/obsidian.json"; do
  if [ -f "$p" ]; then
    OBSIDIAN_JSON="$p"
    break
  fi
done

# 2/3. 从 obsidian.json 解析 vault
if [ -n "$OBSIDIAN_JSON" ] && command -v python3 >/dev/null 2>&1; then
  VAULT="$(python3 - "$OBSIDIAN_JSON" <<'PY'
import json, sys
try:
    with open(sys.argv[1]) as f:
        data = json.load(f)
except Exception:
    sys.exit(0)
vaults = data.get("vaults", {})
if not vaults:
    sys.exit(0)
# 优先 open:true
for v in vaults.values():
    if v.get("open") and v.get("path"):
        print(v["path"])
        sys.exit(0)
# 否则取任意一个
for v in vaults.values():
    if v.get("path"):
        print(v["path"])
        sys.exit(0)
PY
)"
  if [ -n "$VAULT" ] && [ -d "$VAULT" ]; then
    echo "$VAULT"
    exit 0
  fi
fi

# 4. 找不到：不硬编码猜测，明确报错提示用户
echo "错误：无法自动定位 Obsidian vault。" >&2
echo "请设置环境变量 OBSIDIAN_VAULT 指向你的 vault 目录，例如：" >&2
echo "  export OBSIDIAN_VAULT=\"\$HOME/Documents/MyVault\"" >&2
echo "然后在 Claude Code 里重试。" >&2
exit 1
