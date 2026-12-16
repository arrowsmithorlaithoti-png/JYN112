@echo off
REM Windows 手动启动 MCP 服务（一般无需手动运行，宿主 AI 客户端通过其 MCP 配置自动拉起）
setlocal
cd /d "%~dp0"

if not exist ".venv\Scripts\python.exe" (
  echo 首次运行：创建虚拟环境并安装依赖… 1>&2
  python -m venv .venv
  .venv\Scripts\python.exe -m pip install --upgrade pip
  .venv\Scripts\python.exe -m pip install -r requirements.txt
)

set PYTHONPATH=%CD%\src;%PYTHONPATH%
set FILM_ASSET_PLUGIN_ROOT=%CD%
.venv\Scripts\python.exe -m film_asset_analyzer.server
endlocal
