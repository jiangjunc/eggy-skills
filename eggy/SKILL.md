---
name: eggy
description: >
  蛋仔派对编辑器全链路开发技能包，覆盖两条引擎线：帧同步（FS）与状态同步（SE）。
  子技能按职责拆分：游戏设计、开发计划、编辑器 CLI 操作（试玩/状态/场景/EUI/蒙太奇）、Lua 运行时开发、
  EUI / EggyUI 界面开发、场景搭建（白模/物理/材质/皮肤）、资产管理（官方资源/自定义资产/发布）、
  Lua 测试自动化与 QA、自动跑测、日志报错排查、性能优化、UGC 插件（H5）开发、窗口/模块截图与录屏。
  关键词：蛋仔派对、蛋仔、EggyParty、eggy、编辑器、editor-cli、editor_cli、EggyAPI、Lua、
  帧同步、FS、状态同步、SE、地图编辑、场景搭建、白模、布局、材质、皮肤、贴图、多槽位皮肤、
  试玩、playtest、跑测、自动测试、单元测试、E2E、报错排查、日志、debug、性能优化、
  EUI、EggyUI、UI 界面、界面开发、按钮、滑动条、摇杆、约束、富文本、UI 预设、EUI 导出、
  UGC 插件、H5 插件、WebChannel、PyQt5、蒙太奇、montage、剪辑、
  游戏设计、玩法设计、系统设计、开发计划、TODO、Plan、QA、回归测试、
  CreateUnit、World:CreateUnit、official://image、资产、资源、发布、Publish、
  客户端服务端通信、单位、Unit、模型预览、特效预览、截图、截屏、eggy-shot、录屏。
  当用户提到蛋仔派对编辑器、地图开发、玩法开发、EUI 界面、场景搭建、资产/皮肤、试玩测试、
  编辑器报错，或需要性能优化 / UGC H5 插件 / 开发计划 / 功能测试时使用本技能。
---

# 蛋仔派对编辑器开发技能包

覆盖从玩法设计、开发计划、编辑器操作、Lua 编码、EUI 界面、场景搭建、资产管理、测试验证、
报错排查、性能优化到 UGC 插件开发的完整流程。

## 同步状态（先读这一段）

- `references/` 下的官方子技能目录**原样镜像**编辑器随附的官方 skills：
  `~/.eggitor/fs/.codemaker/skills`（FS）与 `~/.eggitor/se/.codemaker/skills`（SE），
  本机快照 **2026-11-28**，同步日 **2026-12-11**。
- 因此：**不要手改 `references/<子技能>/` 下的官方文件**——下次同步会整目录覆盖。
  本地补充一律写在根 `SKILL.md` 或 `references/_shared/` 里。
- 官方 skills 覆盖不到的新增 API，集中记在
  [`references/_shared/official-api-changelog.md`](references/_shared/official-api-changelog.md)（2026-10~12 变更台账）。
- 被新官方技能替代的旧本地文档归档在 `references/_archive/`（维护者本地保留，不随仓库分发；需要时找维护者索取）。

## 通用约定（所有子技能共用）

1. **官方全局规则先读**：对应线的红线、术语、CLI 定位都写在
   [`references/_shared/rules/eggy-fs.mdc`](references/_shared/rules/eggy-fs.mdc) 与
   [`references/_shared/rules/eggy-se.mdc`](references/_shared/rules/eggy-se.mdc) 里，进去干活前先看。
2. **工具定位统一查** [`references/_shared/tooling.md`](references/_shared/tooling.md)：`editor-cli`、`eggy-shot`、`eui` 的位置与截屏通道选择都写在那里，子技能不再各自重复本机路径。
3. **EUI 改动前后先导出快照**：要读或改已有界面前，先用 `bin/eui.exe export` 导出一份只读快照（`UITree.md` 看层级、`UIData.json` 查字段、`README.md` 查字段字典），改完再导一次对比。命令与坑见 [`references/_shared/eui-export.md`](references/_shared/eui-export.md)；在线实时读写归 `<线>-editor-cli` / `eggy-se-ui-dev` 的编辑态能力。
4. **代码同步闸门**：若工作区 Lua 由编辑器插件自动同步（编辑即生效），跳过；否则试玩 / 跑测前先 `$CLI --json code diff`，脏且为本会话所改则 `$CLI code push` 再试玩，脏且非本会话所改则报告用户决定。机制见对应线的 `references/code-sync.md`。
5. **截屏通道按目标选**：游戏画面 / EUI 用 `$CLI screenshot game`；编辑器窗口（含编辑器 UI）用 `eggy-shot`，只看某个面板用 `eggy-shot --modules` 后 `--region <id>`，要录操作过程用 `eggy-shot --record`；要纯净场景用 `$CLI screenshot offscreen`（待 CLI 落地，当前会报错）。抓完先读 JSON 自述（含 `capture.unstable` / `detail_ratio`）再解读图像。
6. **不写死本机路径**：文档只描述相对位置、`~/.eggitor/` 或环境变量；需要绝对路径时向用户索取。
7. **用官方资源前先看预览图**：查官方资源（世界单位 / 特效 / 模型 / 图片 / 时装）时，先按编号到 `official-assets/` 的对应 CSV 取预览图，确认形态、颜色、风格与尺寸感，符合需求再用该 ID；预览为空说明官方无图。清单与流程见 [`references/_shared/asset-catalog.md`](references/_shared/asset-catalog.md)。
8. **新 API 先查台账**：写不熟悉的接口前，先翻 [`official-api-changelog.md`](references/_shared/official-api-changelog.md)；那里没有又在近两个月新增的，按台账第 6 节核对（`ReflectionService` / `editor-cli docs search` / 官方类型索引）。

## ⚠️ 第一步：先确认引擎线

两条引擎线的 Lua API 风格、单位创建方式、EUI 属性写法都不同，**跨线套用是最常见的致命错误来源**。做任何事之前先确认当前项目属于哪条线，然后只加载该线子技能：

| 引擎线 | 识别特征 | 子技能前缀 |
| --- | --- | --- |
| **FS 帧同步** | 地图/玩法使用帧同步；API 为点号风格；EUI 属性用扁平方法（如 `set_ui_opacity`）；权威事实源是 `api-cheatsheet.md` | `eggy-*`（无 `se`） |
| **SE 状态同步** | 地图/玩法使用状态同步；API 为冒号风格（如 `World:CreateUnit`）；EUI 用公开构造入口 + 公开属性；权威事实源是 `api/eui-fact-check.md` | `eggy-se-*` |

若无法从上下文判断，**直接询问用户当前项目的引擎线**，不要猜。

## 子技能目录

所有子技能位于 `references/<子技能>/SKILL.md`。

### 引擎线无关（2 个，官方）

| 路径 | 何时加载 | 内容 |
| --- | --- | --- |
| `references/eggy-design/SKILL.md` | 有模糊的游戏创意，需要梳理核心机制、规则体系、胜负条件和系统拆分 | 游戏设计顾问：结构化对话 → 可落地的系统设计文档。 |
| `references/eggy-dev-plan/SKILL.md` | 为整个游戏 / 某个系统 / 单一功能制定计划，或更新已有计划、标记完成 | 开发管理：按范围评估复杂度，生成适配粒度的 Markdown TODO / Plan。 |

### FS 帧同步线（官方 5 个 + 本地 2 个）

| 路径 | 何时加载 | 内容 |
| --- | --- | --- |
| `references/eggy-lua-coding/SKILL.md` | 写运行时 Lua、开发自定义玩法/地图、了解 EggyAPI | Lua 开发指南：流程、API 探索、核心代码模式、编码规则；含 `demos/`（8 个示例）与 `patterns/`；EUI 见子特性 `features/eggy-eui-lua-dev/`。 |
| `references/eggy-editor-cli/SKILL.md` | 试玩/停止试玩、查编辑器状态、场景搭建、编辑 UI、蒙太奇剪辑 | 编辑器操作指南：`editor-cli.exe` 子命令与 `exec`。子特性：`features/eggy-editor-cli-eui/`（EUI 编辑）、`features/eggy-editor-cli-montage/`（蒙太奇/剪辑，含查询脚本与数据包）。 |
| `references/eggy-qa/SKILL.md` | 现有功能回归、功能新增/修改后的测试验证 | FS 功能测试指南；EUI 见子特性 `references/features/eggy-qa-eui/`（含测试框架与用例模板）。 |
| `references/eggy-playtest/SKILL.md` | 改完代码后的自动验证 | 自动跑测闭环：试玩 → 等待 → 停止 → 读日志 → 修复，最多 5 轮。 |
| `references/eggy-log-triage/SKILL.md` | 用户说"有报错 / 排查 / 调试失败" | 通过 CLI `log` 子命令 / `log.txt` 读日志、归因、给修复建议。 |
| `references/eggy-dev-debug/SKILL.md`（本地补充） | 编辑期 bug 需要定位与验证修复 | 编辑器排错手册。 |
| `references/eggy-shot/SKILL.md`（本地工具） | 需要截编辑器窗口/面板、多开批量截图、录屏 | `eggy-shot 2.0.0`：模块/矩形截图、按 PID 锁定、AVI/MP4/PNG 序列、JSON 元信息。 |

### SE 状态同步线（官方 8 个）

| 路径 | 何时加载 | 内容 |
| --- | --- | --- |
| `references/eggy-se-lua-coding/SKILL.md` | 写状态同步 Lua 代码 | Lua 开发指南：流程、API 探索、编码规则；子特性 `features/eggy-se-lua-coding-unit/`（单位）、`features/eggy-se-lua-coding-server-client-msg/`（双端通信）；`demos/` 4 个示例。UI 见 `eggy-se-ui-dev`。 |
| `references/eggy-se-editor-cli/SKILL.md` | 试玩/停止、查状态、CLI 操作 | 编辑器操作指南：CLI 命令、`references/capture.md`（截图）、`code-sync.md`、`state-awareness.md`、`editing/unit-attr-json.md`。**SE 线 CLI 用法的权威来源。** |
| `references/eggy-se-ui-dev/SKILL.md` | 建/改/查 UI 节点、切换画布、生成 EggyUI 代码、UI 预设与截图验收 | UI 开发：`references/editor/`（编辑态 EUI 节点与属性）、`references/game/`（运行时 EggyUI：`api/` 14 篇控件文档、`presets/`、`styles/`、`mini-game/`、`testspec`）、`references/playtest/`（UI 试玩自测框架）。 |
| `references/eggy-se-scene-building/SKILL.md` | 按参考图/平面图/文字搭场景、白模、物理通行、材质与皮肤挂载 | 场景搭建：`references/visual/`（布局、几何校准、材质、脚本化搭建、验收）、`references/physical/`（碰撞与通行）、`references/common/`（编辑器操作、坑）、`assets/`（材质预设、原生组件数据、脚本模板）。 |
| `references/eggy-se-asset-management/SKILL.md` | 查官方资源、盘点/整理自定义资产、查引用、导入导出、跨图复用、发布、皮肤字段 | 资产管理：`catalog-and-transfer.md`、`organization-and-cleanup.md`、`publish.md`、`skins.md`、`state-awareness.md`。 |
| `references/eggy-se-lua-test-automation/SKILL.md` | 单元测试、运行时集成测试、跨端 E2E、框架接入 | 测试自动化：`test-framework.md`、`testing-guide.md`、`framework/common/test/*.lua`（可直接落盘的测试框架）。 |
| `references/eggy-se-perf/SKILL.md` | 地图卡顿、优化渲染/物理开销 | 两段式优化：编辑时标记设置 + 引擎运行时自动优化；见 `static-optimization.md`。 |
| `references/eggy-se-plugin-dev/SKILL.md` | H5 插件前后端、通过 WebChannel 调编辑 API、跑 Lua | UGC 插件开发：`api-reference.md`、`editor-api-se.md`（编辑态 API 全量）、`editor-api-se-cheatsheet.md`（速查）、`preview-system.md`、`chrome77-compat.md`；含 `lib/model_preview`。 |

## 职责边界（避免重叠与越权）

| 子技能 | 只负责 | 不负责 |
| --- | --- | --- |
| `eggy-design` | 玩法/系统设计文档 | 写代码、改工程 |
| `eggy-dev-plan` | TODO / Plan 与进度 | 替用户拍板方案、直接实现 |
| `<线>-lua-coding` | 运行时 Lua 与 API 用法 | 操作编辑器（试玩/搭场景交给 CLI 技能） |
| `<线>-editor-cli` | 编辑器状态、试玩、编辑态操作 | 设计玩法、写游戏逻辑 |
| `eggy-se-ui-dev` | UI 节点、EggyUI 代码、样式与预设 | 玩法逻辑、场景物理搭建 |
| `eggy-se-scene-building` | 场景结构、白模、材质、碰撞通行 | 玩法逻辑、UI |
| `eggy-se-asset-management` | 资源查找/整理/引用/发布、皮肤字段 | 场景摆放、皮肤挂载、运行时加载 |
| `eggy-playtest` | 「试玩 → 日志 → 修复」闭环（≤5 轮） | 设计用例、判断功能对不对 |
| `<线>-qa` / `eggy-se-lua-test-automation` | 测试策略、用例、断言、回归、E2E | 替代自动跑测循环、做玩法设计 |
| `eggy-log-triage` | 读日志、归因、给建议 | 未经确认就大改业务代码 |
| `eggy-se-perf` | 性能诊断与优化 | 功能开发 |
| `eggy-se-plugin-dev` | H5 插件前后端 | 编辑器内 UI 编辑（交给 `eggy-se-ui-dev`） |
| `eggy-shot` | 窗口/模块截图、录屏 | 截图判读结论、引擎帧抓取（交给 `screenshot game`） |
| `eui export` | 离线还原 UI 只读快照 | 在线增删改节点（交给编辑态技能） |

冲突时以"当前任务阶段"为准：改代码 → coding；操作编辑器 → editor-cli；搭场景 → scene-building；做界面 → ui-dev；找/理资源 → asset-management；验证 → qa / test-automation / playtest。不要用下游替代上游职责。

## 使用流程

1. **先确认引擎线**，再决定加载 FS 还是 SE 的子技能；同时读该线的 `_shared/rules/eggy-*.mdc`。
2. **按需加载一到两个子技能**，不要一次读完整个目录。打开 `references/<子技能>/SKILL.md`，严格按其工作流执行——它是该主题的权威依据。
3. **按阶段串联**：创意 → `eggy-design`；计划 → `eggy-dev-plan`；摸清现有 UI → `bin/eui.exe export`；开发 → `<线>-lua-coding` / `eggy-se-ui-dev` / `eggy-se-scene-building`；资源 → `eggy-se-asset-management`；编辑器操作 → `<线>-editor-cli`；验证 → `<线>-qa` / `eggy-se-lua-test-automation` / `eggy-playtest`；出错 → `eggy-log-triage` / `eggy-dev-debug`；性能 → `eggy-se-perf`；插件 → `eggy-se-plugin-dev`。
4. **不得凭记忆使用 EggyAPI 或 EUI API**：子技能会指向各自的 API 事实源（FS `api-cheatsheet.md`；SE `api/eui-fact-check.md` + `api/*.md`）。涉及"按钮染色 / SetColor / Color ="时尤其先查；近两个月新增的接口先查 `_shared/official-api-changelog.md`。
5. **子特性通过父技能进入**：`references/features/<子特性>/` 由父技能 SKILL.md 路由，不单独调用。
6. **产出中说明加载了哪些子技能**，便于用户追溯依据。
