# AI影视资产拆解助手（film-asset-analyzer）

> 开源许可证：**MIT**（见 `LICENSE`）。欢迎 Issue / PR 与二次开发。

> 阶段六完成：**可直接上传的发布包**（`dist/film-asset-analyzer-1.6.0.zip`）。75 个 MCP 工具、7 个固定资源 + 2 个 URI 模板、36 个自动化测试通过（另 1 项手动启用的首次安装实测）；发布包解压自检通过，宿主 Python 缺依赖时首次运行自动安装。
> 纯本地 MCP 连接器插件，不含任何 Skill / SKILL.md；不绑定任何 AI 客户端、模型或操作系统。

一个标准 MCP **stdio 服务插件**。服务端负责确定性工作：导入解析剧本、管理项目数据、维护资产与关联、规则校验、增量对比、统计与专业 Excel 导出。语义推理由**宿主 AI 模型**通过多轮 MCP 工具调用完成；服务端不调用客户端内部接口，不假设支持 MCP Sampling。

- 插件目录名：`film-asset-analyzer`，版本 **1.6.0 (stage-6)**（见 `plugin.version.json`，同步 `pyproject.toml` 与 `.codebuddy-plugin/plugin.json`）
- MCP 服务名：`film-assets`（stdio，协议版本由官方 SDK 协商，实测 2025-11-25）
- 数据目录：**与程序分离**，默认 Windows `%APPDATA%\film-asset-analyzer`、macOS `~/Library/Application Support/film-asset-analyzer`、Linux `~/.local/share/film-asset-analyzer`；可用 `FILM_ASSET_DATA_DIR` 覆盖
- 源码布局：`src/film_asset_analyzer/`

## 发布包（可直接上传）

```bash
# 构建 dist/film-asset-analyzer-<version>.zip + .sha256 + RELEASE_MANIFEST.json
.venv/bin/python scripts/build_release.py            # Windows: .venv\Scripts\python.exe
.venv/bin/python scripts/build_release.py --run-tests  # 额外在解压目录跑全量 pytest
```

- zip 根即插件根（`.codebuddy-plugin/plugin.json`、`mcp.json`、`src/`、`rules/`…），解压即用；不含 `.venv`、缓存、数据库、个人路径。
- 构建自带解压自检：解压到全新临时目录执行 `--check` 与 `--diagnose`（真实 stdio 握手）。
- 发布包不携带虚拟环境：首次启动时 `bootstrap.py` 在宿主 Python 缺依赖的情况下会自动在 `<PLUGIN_DATA>/.venv` 创建虚拟环境并安装 `requirements.txt`（仅首次、需联网，日志只写 stderr，不污染 stdio）。
- 用户项目数据继续写入系统默认用户数据目录，卸载插件不会删除项目数据。
- 包结构、上传步骤、首次运行与检查清单见 `docs/19-发布包说明与上传指南.md`。

## 快速开始

```bash
# 1) 建立独立虚拟环境（不修改系统 Python）
python3 -m venv .venv                      # Windows 用 python
# 2) 安装依赖（实测版本见 requirements.locked.txt）
.venv/bin/python -m pip install -r requirements.txt   # Windows 用 .venv\Scripts\python.exe
# 3) 在项目虚拟环境内可编辑安装本插件（--no-deps 保证不改动已锁定依赖版本）
.venv/bin/python -m pip install -e . --no-deps
# 4) 启动检查 / 完整诊断（可从任意工作目录运行，无需手工设置 PYTHONPATH）
.venv/bin/python -m film_asset_analyzer.standalone --check
.venv/bin/python -m film_asset_analyzer.standalone --diagnose
# 也可用统一控制台入口：.venv/bin/film-asset-analyzer --diagnose
# 5) 手动启动服务（调试用；AI 客户端按配置自动拉起）
.venv/bin/python -m film_asset_analyzer.standalone --serve
# 6) 运行全部测试
.venv/bin/python -m pytest tests/ -q
```

## 接入 AI 客户端

```bash
python clients/config_generator.py --list                       # 兼容性清单
python clients/config_generator.py --client workbuddy --apply   # 写入（自动备份 + 增量合并）
python clients/config_generator.py --all --apply
python clients/config_generator.py --client workbuddy --uninstall
```

生成器按实际安装位置动态生成配置，正确处理中文/空格/特殊字符路径，**只新增/更新 `film-assets` 条目**，保留其他全部 MCP 服务。

WorkBuddy 界面启用：左侧边栏 **专家 · 技能 · 连接器** → **连接器** → 右上角 **自定义连接器** → **添加 MCP / 配置 MCP** → 保存后点 **信任** → 状态灯变绿。
其他客户端见 `clients/<name>/install.md`；兼容性结论见 `clients/compatibility-matrix.md`。

## 新客户端如何自动发现用法

无需聊天记录，直接：
1. 调用 `get_plugin_capabilities`（用途、功能范围、分析流程、规则索引、提交格式、校验要求、Excel 导出、续跑、错误恢复）；
2. 或读取 MCP 资源 `film-asset://capabilities`、`film-asset://rules/{key}`、`film-asset://prompts/{key}`；
3. 用户提供剧本时调用统一入口 `start_script_analysis`，按返回的 `immediate_next` 推进；
4. 全部块完成后调用 `continue_analysis` 自动完成校验、图片需求计算与 Excel 导出；
5. 重新打开对话凭 `project_id` 调用 `get_analysis_task_status` / `continue_analysis` 继续。

所有带 `project_id` 的工具返回都在 `meta` 中附带任务状态、剩余任务与下一步操作。

## 目录结构

```
film-asset-analyzer/
├── .codebuddy-plugin/plugin.json   插件清单（version 1.6.0，无 skills 字段）
├── mcp.json                        WorkBuddy 插件形态的 stdio 服务配置
├── plugin.version.json             版本管理唯一来源
├── CHANGELOG.md                    版本更新日志
├── ai.workbuddy/assets/icon.svg    插件图标
├── src/film_asset_analyzer/        Python 源码包（核心程序）
│   ├── standalone.py               独立启动入口（任意 cwd + 启动自检）
│   ├── server.py / transport.py    MCP 入口与传输层抽象（stdio / HTTP 预留）
│   ├── bootstrap.py                跨平台解释器引导（首次运行自动建 venv 装依赖）
│   ├── config.py / security.py    数据目录管理 / 安全性与配置增量合并
│   ├── runtime.py / diagnostics.py 启动检查 / 中文诊断报告
│   ├── version.py / capabilities.py 版本 / 功能自动发现与 MCP 资源内容
│   ├── task_state.py / analysis_modes.py / llm_provider.py  状态机 / 三种模式 / 模型协同预留
│   ├── models/schemas.py          Pydantic v2 数据模型
│   ├── db/                        25 张表 / 事务 / 迁移 / 项目隔离仓储
│   ├── parsers/                   DOCX/PDF/TXT/MD 与结构识别
│   ├── analysis/rule_loader.py    加载规则配置并写入分类种子
│   ├── rules/                     规则引擎（仅标准库）
│   ├── services/                  项目/剧本/资产/去重/分析/协同 6 大服务
│   ├── exporters/                 专业 Excel 导出（9 模块）
│   └── tools/                     75 个 MCP 工具 + 7 资源 + 2 模板
├── rules/                          规则体系（10 配置 + Schema + 6 指令 + 6 用例）
├── clients/                        8 客户端适配（元数据/模板/生成程序/安装说明/兼容性矩阵）
├── docs/                           19 份中文文档（01~19）
├── scripts/build_release.py        发布打包脚本（生成可上传 zip + 校验）
├── tests/                          36 个测试 + 8 类剧本夹具
├── dist/                           发布产物（构建生成，不纳入版本管理）
├── start_server.sh / .bat          手动启动脚本
├── requirements.txt / .locked.txt  依赖声明 / 实测版本
└── pyproject.toml
```

## 规则体系自检（无需安装依赖）

```bash
PYTHONPATH=src python -m film_asset_analyzer.rules.rule_report --cases
```

## 文档索引

| 文档 | 内容 |
|---|---|
| `docs/01~11` | 产品需求、架构、目录、数据库、资产结构、工具接口、分析流程、长剧本、接入、计划、测试方案 |
| `docs/12~13` | 阶段三开发说明与测试报告 |
| `docs/14~15` | 阶段四专业 Excel 导出开发说明与测试报告 |
| `docs/16-阶段五开发说明.md` | 独立性重构、模块清单、协议标准化、统一入口、三种模式、数据与程序分离、安全加固 |
| `docs/17-阶段五MCP协议测试报告.md` | 32 项测试、WorkBuddy 真实接入 11 项逐项结果、兼容性状态、已修复问题 |
| `docs/18-插件启动与验证指南.md` | 存放路径、如何启动、如何接入、如何验证、故障速查 |
| `docs/19-发布包说明与上传指南.md` | 发布产物、包结构、构建与上传步骤、首次运行自动安装、检查清单 |
| `clients/compatibility-matrix.md` | 8 个客户端官方核对结果与六种测试状态 |

## Excel 导出调用

```
export_professional_workbook(project_id, output_path?, include_images?, image_dir?)
export_asset_list(project_id, ...)   # 兼容入口，同样产出专业工作簿
```

工作簿含 19 表：00 总览（KPI + 5 类动态图表 + 跳转）、01 总清单（一图一行）、02-10 分类资产表（无数据自动隐藏）、11 分集分场、12 复用、13 依赖、14 待确认、15 进度（下拉+公式）、16 变更、17 完整性检查、18 使用说明。所有数据来自真实 SQLite。
