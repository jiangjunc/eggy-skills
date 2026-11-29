# Changelog

本项目遵循 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/) 的结构，版本号使用 `MAJOR.MINOR.PATCH`。

## [1.0.0] - 2026-11-29

首个公开发行版：把原先分散的 14 个蛋仔派对开发技能合并成一个可导入 Agent 的技能包，并把两个常用编辑器工具随包分发。

### Added

- **统一入口** `eggy/SKILL.md`：先确认 FS 帧同步还是 SE 状态同步，再按任务阶段路由到子技能；汇总通用约定与职责边界。
- **14 个子技能**：
  - 引擎线无关：`eggy-design`、`eggy-dev-plan`、`eggy-shot`；
  - FS 线：`eggy-lua-coding`、`eggy-editor-cli`、`eggy-qa`、`eggy-playtest`、`eggy-dev-debug`、`eggy-log-triage`；
  - SE 线：`eggy-se-lua-coding`、`eggy-se-editor-cli`、`eggy-se-qa`、`eggy-se-perf`、`eggy-se-plugin-dev`。
- **12 个子特性**：EUI 开发与编辑、单位、客户端服务端通信、单资产发布、GM 面板、单元 / 集成 / EUI 测试等，由父技能按规则进入。
- **随包工具 `bin/eui.exe` 2.0.0**（来自 [EUIExport](https://github.com/jiangjunc/EUIExport)）：离线把地图 EUI 还原成 `UIData.json` / `UITree.md` / `README.md`，只读不改图；新增 `references/_shared/eui-export.md` 统一说明命令、产物阅读顺序、导出目录与常见坑。
- **随包工具 `bin/eggy-shot.exe` 2.0.0**（来自 [eggy-shot](https://github.com/jiangjunc/eggy-shot)）：模块 / 任意矩形截图、按 PID 或序号锁定实例、AVI·MP4·PNG 序列录屏、JPEG 帧流；新增 `bin/eggy-modules.ini.example` 与 `bin/eggy-shot-LICENSE.txt`。
- **官方资源预览** `official-assets/`：世界单位 / 特效 / 模型 / 图片 / 时装 CSV 与预览图，配套 `references/_shared/asset-catalog.md`。
- **共享文档** `references/_shared/tooling.md`：`editor-cli`、`eggy-shot`、`eui` 的唯一定位说明与截屏通道选择表。
- 仓库工程：README、MIT LICENSE、CHANGELOG、CONTRIBUTING、发行打包脚本（PowerShell / bash）与 GitHub Actions 自动发版。

### Changed

- 所有子技能从多层嵌套目录同步下移到同一 `references/` 层级，内部相对链接保持有效。
- 截屏规范统一：游戏画面走 `editor-cli screenshot game`，编辑器窗口与面板走 `eggy-shot`，EUI 结构核对走 `eui export`；`eggy-shot` 不再由 `editor-cli screenshot editor` 替代。
- FS / SE 两条线的 EUI 文档、编辑器 CLI、QA 子技能全部接入 `eui` 快照流程：改界面前先导出，改完再对比。

### Notes

- 发行包 `eggy-skills-vX.Y.Z.zip` 解压后只有一个顶层 `eggy/` 目录，直接放进 Agent 的 skills 目录即可。
- `bin/` 内两个 exe 仅支持 Windows 10/11；macOS 可使用全部文档型子技能。
- 技能包内的 API 说明是开发实践沉淀，不替代官方文档；官方编辑器升级后如出现行为差异，以实测为准。
