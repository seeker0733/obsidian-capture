#!/usr/bin/env bash
# find-vault.sh - 定位 Obsidian vault 根目录
# 优先级：
#   1. $OBSIDIAN_VAULT 环境变量（显式指定）
#   2. obsidian.json 中 open:true 的 vault
#   3. obsidian.json 中任意一个 vault
#   4. FALLBACK_VAULT 硬编码
# 输出：vault 根目录绝对路径；失败时退出码 1，无输出。

set -euo pipefail

# 你的默认 vault（脚本找不到配置时兜底用）
FALLBACK_VAULT="${OBSIDIAN_VAULT_FALLBACK:-$HOME/obsidian/seeker}"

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

# 4. 兜底
if [ -d "$FALLBACK_VAULT" ]; then
  echo "$FALLBACK_VAULT"
  exit 0
fi

exit 1
