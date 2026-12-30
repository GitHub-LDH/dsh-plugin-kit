#!/usr/bin/env bash
set -euo pipefail

EXPECTED_DSH_VERSION="0.4.0-rc.2"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
TARBALL_DIR="$SCRIPT_DIR/tarballs"
DSH_CLI="${DSH_CLI:-}"
PROFILE="desktop"

usage() {
  cat <<'EOF'
Usage: ./install.sh [--profile NAME] [--dsh-cli PATH]

Offline installer for dsh-plugin-kit (DeepSeek Harness 0.4.0-rc.2).

Options:
  -p, --profile NAME   DSH profile to install into (default: desktop)
  -c, --dsh-cli PATH   Path to the dsh CLI executable (default: $DSH_CLI or dsh on PATH)
  -h, --help           Show this help
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    -p|--profile)
      [ "$#" -ge 2 ] || { echo "错误：$1 需要一个参数。" >&2; exit 2; }
      PROFILE="$2"; shift 2 ;;
    -c|--dsh-cli)
      [ "$#" -ge 2 ] || { echo "错误：$1 需要一个参数。" >&2; exit 2; }
      DSH_CLI="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "错误：未知参数 $1" >&2; usage >&2; exit 2 ;;
  esac
done

[ -n "$PROFILE" ] || { echo "错误：profile 不能为空。" >&2; exit 2; }
if [ -z "$DSH_CLI" ]; then
  if command -v dsh >/dev/null 2>&1; then
    DSH_CLI="$(command -v dsh)"
  else
    echo "错误：未找到 DSH CLI。请用 --dsh-cli 指定 dsh 可执行文件，或设置 DSH_CLI 环境变量。" >&2
    exit 1
  fi
fi
if [ ! -f "$DSH_CLI" ] || [ ! -x "$DSH_CLI" ]; then
  echo "错误：DSH CLI 不存在或不可执行：$DSH_CLI" >&2
  exit 1
fi

# Require the exact DSH version this kit was built and tested for.
if ! DSH_VERSION_OUTPUT="$("$DSH_CLI" --version 2>/dev/null | tr -d '\r' | head -n 1 | tr -d '[:space:]')"; then
  echo "错误：无法运行 DSH CLI 获取版本：$DSH_CLI" >&2
  exit 1
fi
if [ "$DSH_VERSION_OUTPUT" != "$EXPECTED_DSH_VERSION" ]; then
  echo "错误：DSH 版本不匹配：需要 $EXPECTED_DSH_VERSION，检测到 '$DSH_VERSION_OUTPUT'。本离线包只验证了 $EXPECTED_DSH_VERSION。" >&2
  exit 1
fi
echo "[dsh-plugin-kit] DSH 版本：$DSH_VERSION_OUTPUT；目标 profile：$PROFILE"

# Verify SHA-256 checksums before touching the profile.
if [ ! -f "$TARBALL_DIR/SHA256SUMS.txt" ]; then
  echo "错误：找不到校验文件：$TARBALL_DIR/SHA256SUMS.txt" >&2
  exit 1
fi
(
  cd "$TARBALL_DIR"
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum -c SHA256SUMS.txt
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 -c SHA256SUMS.txt
  else
    echo "错误：找不到 sha256sum 或 shasum，无法校验离线包。" >&2
    exit 1
  fi
) || { echo "错误：离线包校验失败。" >&2; exit 1; }

COMMON_ARGS=(plugin --profile "$PROFILE" add --offline --ignore-scripts --registry=http://127.0.0.1:9)

echo "[dsh-plugin-kit] 第 1 步：离线安装 Claude 预设、Deep PTC 与 OPS..."
"$DSH_CLI" "${COMMON_ARGS[@]}" \
  "$TARBALL_DIR/dsh-claude-preset-1.0.4.tgz" \
  "$TARBALL_DIR/dsh-deep-ptc-mode-3.7.0.tgz" \
  "$TARBALL_DIR/dsh-ops-0.5.13.tgz"

echo "[dsh-plugin-kit] 第 2 步：离线安装 Claude 预设的 0.4.0-rc.2 兼容补丁..."
"$DSH_CLI" "${COMMON_ARGS[@]}" "$TARBALL_DIR/local-dsh-claude-preset-compat-1.0.0.tgz"

echo "[dsh-plugin-kit] 安装完成。请完全退出并重新启动 DeepSeek Harness，然后到 设置 -> 插件 确认插件已启用；新会话中应可选择 Deep PTC 与 Claude Code 预设。"
