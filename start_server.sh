#!/usr/bin/env bash
# macOS / Linux 手动启动 MCP 服务（一般无需手动运行，宿主 AI 客户端通过其 MCP 配置自动拉起）
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

if [ ! -d .venv ]; then
  echo "首次运行：创建虚拟环境并安装依赖…" >&2
  python3 -m venv .venv
  .venv/bin/python -m pip install --upgrade pip
  .venv/bin/python -m pip install -r requirements.txt
fi

export PYTHONPATH="$ROOT/src${PYTHONPATH:+:$PYTHONPATH}"
export FILM_ASSET_PLUGIN_ROOT="$ROOT"
exec .venv/bin/python -m film_asset_analyzer.server
