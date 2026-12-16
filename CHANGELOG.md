# 更新日志

版本以 `plugin.version.json` 为唯一来源，并同步 `pyproject.toml` 与 `.codebuddy-plugin/plugin.json`。

## 1.6.0（2026-12-15，stage-6：发布打包）

### 新增

- `scripts/build_release.py`：可重复构建可直接上传的发布包 `dist/film-asset-analyzer-1.6.0.zip`，生成 SHA-256 校验文件与 `dist/RELEASE_MANIFEST.json` 发布清单。
- 构建自检：把 zip 解压到临时目录后自动执行 `standalone --check` 与 `standalone --diagnose`（含真实 stdio 握手），`--run-tests` 可继续跑全量 pytest。
- 首次运行自动安装依赖：发布包不携带虚拟环境，`bootstrap.py` 在宿主 Python 缺少依赖时自动在 `<PLUGIN_DATA>/.venv` 创建虚拟环境并安装 `requirements.txt`；安装日志只写 stderr，不污染 MCP stdio 协议通道；失败给出中文修复建议（含 `PIP_INDEX_URL` 镜像提示）。
- 发布包文档自动脱敏：构建时把开发机个人路径替换为 `<用户名>` / `<插件根目录>` 等占位符。
- `docs/19-发布包说明与上传指南.md`：打包产物、解压结构、上传步骤、首次运行说明与发布检查清单。

### 变更

- `.codebuddy-plugin/plugin.json` 版本同步为 `1.6.0`，补充 `license`（MIT）与中文关键词。
- `mcp.json` 改为通过 `FILM_ASSET_PLUGIN_DATA` 注入插件持久数据目录（用于存放自动安装的虚拟环境）；不再把用户项目数据放进会被卸载清理的插件目录，项目数据继续使用系统默认用户数据目录。
- `pyproject.toml` 版本统一为 `1.6.0`。

### 修复

- 修复插件清单 `version` 长期停留在 `1.0.0` 与版本文件不一致的问题。
- 修复发布包在全新机器上依赖宿主 Python 已装全部依赖、且没有虚拟环境时无法启动的问题。

## 1.5.0（2026-12-15，stage-5：独立标准 MCP 插件）

- 独立性重构：消除 WorkBuddy / 模型 / 用户名 / 绝对路径 / 操作系统 / 全局 Python 包依赖；程序与数据分离。
- MCP 协议标准化：官方 SDK、stdio 传输、协议版本协商（实测 2025-11-25）、75 个工具、7 个固定资源 + 2 个 URI 模板。
- 统一分析入口 `start_script_analysis`、12 状态任务状态机、断点续传、`continue_analysis` 自动收尾。
- 三种资产分析模式：`lean` / `standard` / `premium`（不使用固定倍数扩量）。
- 宿主模型协同机制与可选 Sampling / 外部 API 预留层。
- 跨 AI 客户端适配：`clients/` 元数据、9 个配置模板、配置生成程序（自动备份 + 增量合并）、兼容性矩阵。
- 独立启动入口 `standalone.py`（`--check` / `--diagnose` / `--serve`）与中文诊断工具。

## 1.0.0（stage-1 ~ stage-4）

- 阶段一：项目架构、11 份中文设计文档、插件清单与 stdio MCP 骨架。
- 阶段二：完整影视资产拆解规则文档、10 个机器可执行规则配置、21 类资产、21 个版本轴、26 种图片类型、32 项完整性检查、JSON Schema、模型指令与多题材用例。
- 阶段三：核心程序（SQLite 25 张表、剧本导入解析、长剧本分块、资产管理、去重、图片需求、完整性检查、增量更新、MCP 服务与 30+ 工具）及真实协议层测试。
- 阶段四：专业 Excel 导出（19 个工作表、一图一行、5 类图表、公式、条件格式、列分组、等比缩略图）与测试。
