# Changelog

本项目遵循 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/) 的结构，版本号使用 `MAJOR.MINOR.PATCH`。

## [1.1.0] - 2026-12-11

与编辑器随附官方 skills（FS / SE 两条线）做了一次全量对齐：覆盖 213 个官方文件（新增 108、更新 36），子技能从 14 个扩到 17 个。

### Added

- **SE 新子技能 4 个**：`eggy-se-ui-dev`（编辑态 EUI 节点 + 运行时 EggyUI 全量控件文档、预设、样式、小游戏模板）、`eggy-se-scene-building`（布局与几何校准、碰撞通行、材质与皮肤挂载、脚本化搭建）、`eggy-se-asset-management`（资源查找、资产整理、引用查询、发布、皮肤字段）、`eggy-se-lua-test-automation`（可直接落盘的单元 / 集成 / E2E 测试框架）。
- **FS 蒙太奇子特性** `features/eggy-editor-cli-montage/`：轨道与 socket 查询脚本、数据包，配合 `eggy-editor-cli` 做剪辑类操作。
- **官方全局规则** `eggy/references/_shared/rules/eggy-fs.mdc`、`eggy-se.mdc`：红线、术语、CLI 定位，进子技能前先读。
- **API 变更台账** `eggy/references/_shared/official-api-changelog.md`：2026-10~12 两条线的版本差异、编辑器新服务、`Color` → `Color3` 等易错点与核对方式。
- 根 `SKILL.md` 重写：新增"同步状态""通用约定（8 条）""职责边界"，明确官方目录不可手改、本地增补只进 `_shared/`。

### Changed

- SE 线测试职责从 `eggy-se-qa` 迁移到 `eggy-se-lua-test-automation`，旧 SE QA / EUI / 发布 / 场景文档退出主线。
- `eggy-se-lua-coding` 的 EUI 内容剥离，UI 统一走 `eggy-se-ui-dev`；FS / SE 各自的事实源与子特性入口重新对齐官方结构。
- `official-assets/` 与各子技能 `demos/`、`patterns/` 随官方版本一并更新。

### Fixed

- 修正 39 个被压缩工具转成乱码的中文文件名（`eui_img_presets` 预设文档），恢复为 UTF-8 原名，与官方目录逐一对齐。

### Notes

- 被替代的旧文档归档在 `eggy/references/_archive/`（`*.zip` 已在 `.gitignore` 中排除，不随仓库分发）。
- 官方快照日 2026-11-28，本版同步日 2026-12-11；官方编辑器再升级后按 README「与官方编辑器 skills 同步」重新对齐。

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
