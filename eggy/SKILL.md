---
name: eggy
description: >
  蛋仔派对编辑器全链路开发技能包，覆盖两条引擎线：帧同步（FS）与状态同步（SE）。
  包含游戏设计顾问、开发计划管理、编辑器 CLI 操作、Lua 开发、EUI（UI 界面）开发、
  试玩与自动跑测、日志报错排查、功能测试与回归测试、性能优化、UGC 插件（H5）开发、窗口 / 模块截图与录屏等 14 个子技能。
  使用场景：开发蛋仔派对地图或玩法、编写或调试 EggyAPI Lua 代码、通过 editor-cli 操控编辑器
  （试玩/停止试玩、检查状态、场景搭建）、开发或改造 EUI 界面（含离线还原 UI 结构）、排查编辑器报错与调试失败、
  优化地图渲染与物理性能、开发基于 PyQt5 WebChannel 的 H5 插件、对新增或修改的功能做测试验证、
  将模糊玩法创意转化为系统设计文档、制定开发 TODO / Plan。
  关键词：蛋仔派对、蛋仔、EggyParty、eggy、编辑器、editor-cli、editor_cli、EggyAPI、Lua、
  帧同步、FS、状态同步、SE、地图编辑、场景搭建、试玩、playtest、跑测、自动测试、
  报错排查、日志、log、调试、debug、性能优化、perf、渲染开销、物理开销、
  EUI、UI 界面、界面开发、按钮染色、EUI 导出、eui、eui.exe、EUIExport、UIData.json、
  UITree.md、UI 结构还原、UI 树、UI 快照、UGC 插件、H5 插件、WebChannel、PyQt5、
  游戏设计、玩法设计、系统设计、开发计划、TODO、Plan、任务跟踪、
  QA、测试指南、单元测试、集成测试、GM 面板、回归测试、
  CreateUnit、LoadUnitAsset、World:CreateUnit、official://image、
  test/testspec、testspec、发布、Publish、单资产发布、
  客户端服务端通信、server-client-msg、单位、Unit、资产、
  模型预览、特效预览、插件开发、编辑器 API、脚本执行、Lua 脚本、
  截图、截屏、screenshot、eggy-shot、窗口截图、模块截图、局部截图、录屏、
  多开截图、PNG 序列、JPEG 帧流、--region、--record、--multi、视觉检查。
  当用户提到蛋仔派对编辑器、地图开发、玩法开发、EUI 界面、试玩测试、编辑器报错，
  或需要性能优化 / UGC H5 插件 / 开发计划 / 功能测试时使用本技能。
---

# 蛋仔派对编辑器开发技能包

这是蛋仔派对（EggyParty）编辑器的全链路开发技能包，合并了 14 个子技能，覆盖从玩法设计、
开发计划、编辑器操作、Lua 编码、EUI 界面、测试验证、报错排查、性能优化到 UGC 插件开发的完整流程。

## 通用约定（所有子技能共用）

1. **工具定位统一查** [`references/_shared/tooling.md`](references/_shared/tooling.md)：`editor-cli`、`eggy-shot` 与 `eui` 的位置、定位脚本、截屏通道选择都写在那里，子技能不再各自重复本机路径。
2. **EUI 改动前后先导出快照**：要读或改已有界面前，先用技能包 `bin/eui.exe export` 导出一份只读快照（`UITree.md` 看层级、`UIData.json` 查字段、`README.md` 查字段字典），改完再导一次对比节点树。命令、导出目录与坑见 [`references/_shared/eui-export.md`](references/_shared/eui-export.md)；在线实时读写仍归 `<线>-editor-cli` 的 EUI 子特性。
3. **代码同步闸门**：若工作区的 Lua 由编辑器插件自动同步（编辑即生效），跳过；否则试玩 / 跑测前先 `$CLI --json code diff`，脏且为本会话所改则 `$CLI code push` 再试玩，脏且非本会话所改则报告用户决定。机制见对应线的 `references/code-sync.md`。
4. **截屏通道按目标选**：游戏画面 / EUI 用 `$CLI screenshot game`；编辑器窗口（含编辑器 UI）用 `eggy-shot`，只看某个面板用 `eggy-shot --modules` 后 `--region <id>`，要录操作过程用 `eggy-shot --record`；要纯净场景用 `$CLI screenshot offscreen`（待 CLI 落地，当前会报错）。抓完先读 JSON 自述（含 `capture.unstable` / `detail_ratio`）再解读图像。
5. **不写死本机路径**：技能文档只描述相对位置、`~/.eggitor/` 或环境变量；需要绝对路径时向用户索取，不把某台机器的目录写进文档。
6. **用官方资源前先看预览图**：查找或调用官方资源（世界单位 / 特效 / 模型 / 图片 / 时装）时，先按编号到技能包内 `official-assets/` 的对应 CSV 取预览图，**打开确认形态、颜色、风格与尺寸感**，符合需求再用该 ID；预览为空时说明官方无图。清单与流程见 [`references/_shared/asset-catalog.md`](references/_shared/asset-catalog.md)。

## 公共工具与共享文档

| 文档 | 位置 | 用途 |
| --- | --- | --- |
| 工具定位 | `references/_shared/tooling.md` | `editor-cli` / `eggy-shot` / `eui` 在哪、怎么定位、截屏通道怎么选 |
| EUI 离线导出 | `references/_shared/eui-export.md` | `eui` 命令、产物阅读顺序、导出目录、常见坑 |
| 官方资源预览 | `references/_shared/asset-catalog.md` | 世界单位 / 特效 / 模型 / 图片 / 时装预览与选型 |

## ⚠️ 第一步：先确认引擎线

蛋仔派对编辑器分为**两条互不兼容的引擎线**，两者的 Lua API 风格、单位创建方式、EUI 属性写法都不同。
**在做任何事之前，必须先确认当前项目属于哪一条线**，然后只加载该线对应的子技能：

| 引擎线 | 识别特征 | 子技能前缀 |
| --- | --- | --- |
| **FS 帧同步** | 地图/玩法使用帧同步；API 为点号风格；EUI 属性用扁平方法（如 `set_ui_opacity`）；权威事实源是 `api-cheatsheet.md` | `eggy-*`（无 `se`） |
| **SE 状态同步** | 地图/玩法使用状态同步；API 为冒号风格（如 `World:CreateUnit`）；EUI 用公开构造入口 + 公开属性；权威事实源是 `api/eui-fact-check.md` | `eggy-se-*` |

若无法从上下文判断，**直接询问用户当前项目的引擎线**，不要凭猜测选择子技能。
跨线套用 API 是本项目最常见的致命错误来源。

## 子技能目录

所有子技能位于 `references/<子技能>/SKILL.md`（相对于本技能目录）。

### 引擎线无关（3 个）

| 路径 | 何时加载 | 内容 |
| --- | --- | --- |
| `references/eggy-design/SKILL.md` | 开发者有一个模糊的游戏创意，需要梳理核心机制、规则体系、胜负条件和系统拆分 | 游戏设计顾问。通过结构化对话将模糊玩法想法转化为可落地的系统设计文档。 |
| `references/eggy-dev-plan/SKILL.md` | 需要为整个游戏、某个系统或单一功能制定开发计划；更新已有计划、标记任务完成 | 游戏开发管理。按范围自动评估复杂度，生成适配粒度的 Markdown TODO / Plan 文件，保存至项目目录，支持进度跟踪。 |
| `references/eggy-shot/SKILL.md` | 需要截取编辑器窗口 / 某个面板、多开批量截图、或录一段操作过程（视觉验证、跑测、被遮挡或最小化时） | 窗口 / 模块截图与录屏工具（2.0.0）。按模块或任意矩形截图、按 PID/序号锁定实例、AVI/MP4/PNG 序列录屏、JPEG 帧流；输出 PNG 字节流 + JSON 元信息；替代 `editor-cli screenshot editor`。 |

### FS 帧同步线（6 个）

| 路径 | 何时加载 | 内容 |
| --- | --- | --- |
| `references/eggy-lua-coding/SKILL.md` | 编写游戏运行时 Lua 代码、开发自定义玩法/地图、了解 EggyAPI | Lua 开发指南（帧同步）。开发流程、API 探索、核心代码模式、编码规则。EUI 开发见其内嵌子特性目录 `references/eggy-lua-coding/references/features/eggy-eui-lua-dev/`。 |
| `references/eggy-editor-cli/SKILL.md` | 试玩/停止试玩、检查编辑器状态、编辑 UI 界面、场景搭建 | 编辑器操作指南（帧同步）。通过 `editor-cli.exe` 子命令与 `exec` 能力操控编辑器。EUI 见内嵌子特性目录 `references/eggy-editor-cli/references/features/eggy-editor-cli-eui/`。 |
| `references/eggy-qa/SKILL.md` | 帧同步地图功能的回归测试、功能添加与修改后的测试验证 | 测试指南。EUI 见内嵌子特性目录 `references/eggy-qa/references/features/eggy-qa-eui/`。 |
| `references/eggy-playtest/SKILL.md` | 修改完成后的试玩测试验证 | 自动跑测流程。循环执行「试玩 → 等待 → 停止 → 读日志 → 修复」，直到无报错或达 5 轮上限。 |
| `references/eggy-dev-debug/SKILL.md` | 地图编辑过程中遇到 bug，需要定位与解决 | 编辑器排错。 |
| `references/eggy-log-triage/SKILL.md` | 用户说"有报错/排查错误/调试失败" | 报错排查指南。通过 CLI `log` 子命令 / `log.txt` 读取编辑器日志，分析错误并给出修复建议。 |

### SE 状态同步线（5 个）

| 路径 | 何时加载 | 内容 |
| --- | --- | --- |
| `references/eggy-se-lua-coding/SKILL.md` | 编写蛋仔派对状态同步 Lua 代码 | Lua 开发指南（状态同步）。开发流程、API 探索、核心代码模式、编码规则。子特性：EUI（`-eui`）、单位（`-unit`）、客户端服务端通信（`-server-client-msg`）。 |
| `references/eggy-se-editor-cli/SKILL.md` | 试玩/停止试玩、检查状态、编辑 UI、场景搭建、模拟测试 | 编辑器操作指南（状态同步）。子特性：EUI 编辑（`-eui`）、单资产发布（`-publish`）。**SE 线 CLI/EditorAPI 用法的权威来源。** |
| `references/eggy-se-qa/SKILL.md` | 状态同步地图功能的回归测试、功能添加与修改后的验证 | 质量保证测试指南。含单元测试、集成测试、GM 面板、EUI 测试四个子特性。 |
| `references/eggy-se-perf/SKILL.md` | 地图卡顿、想优化场景性能、减少渲染或物理负担 | 性能优化指南。两段式：**编辑时标记设置** + **引擎运行时自动优化**。 |
| `references/eggy-se-plugin-dev/SKILL.md` | 创建 UGC 插件前端界面（HTML/CSS/JS）、通过 WebChannel 调用编辑器 API、执行 Lua 脚本 | UGC 插件（H5）开发指南。基于 PyQt5 WebChannel 的前后端通信。 |

## 职责边界（避免重叠与越权）

| 子技能 | 只负责 | 不负责 |
| --- | --- | --- |
| `eggy-design` | 玩法/系统设计文档 | 写代码、改工程 |
| `eggy-dev-plan` | TODO / Plan 文件与进度 | 替用户拍板技术方案、直接实现 |
| `<线>-lua-coding` | 运行时 Lua 代码与 API 用法 | 操作编辑器（试玩/搭场景交给 `editor-cli`） |
| `<线>-editor-cli` | 编辑器状态、试玩、场景/EUI/发布等编辑态 | 设计玩法、编写游戏逻辑 |
| `eggy-playtest` | 改完代码后的「试玩 → 日志 → 修复」闭环（上限 5 轮） | 设计测试用例、判断功能是否正确 |
| `<线>-qa` | 测试策略、用例、断言与回归 | 替代自动跑测循环、做玩法设计 |
| `eggy-log-triage` | 读日志、归因、给修复建议 | 未经确认就大改业务代码 |
| `eggy-dev-debug` | 编辑期 bug 的定位与验证修复 | 自动跑测循环（交给 `eggy-playtest`） |
| `eggy-se-perf` | 性能诊断与优化 | 功能开发 |
| `eggy-se-plugin-dev` | H5 插件前后端 | 编辑器内 EUI 编辑（交给 `eggy-se-editor-cli`） |
| `eggy-shot` | 窗口 / 模块截图与录屏（`--region`、`--multi`、`--record`、`--stream`） | 截图判读结论、引擎帧抓取（交给 `screenshot game`） |
| `eui export` | 把地图 EUI 离线还原成只读快照（`UIData.json` / `UITree.md` / `README.md`） | 在线增删改节点、读未保存状态（交给 `<线>-editor-cli` 的 EUI 子特性） |

冲突时以"当前任务阶段"为准：改代码 → coding；操作编辑器 → editor-cli；验证 → qa / playtest。不要用下游子技能替代上游职责。

## 使用流程

1. **先确认引擎线**（见上方第一步），再决定加载 FS 还是 SE 的子技能。

2. **按需加载一到两个子技能**，不要一次性读取整个目录。用 read 工具打开对应的
   `references/<子技能>/SKILL.md`，并严格遵循其中的工作流与规则——它是该主题的权威依据，
   包含编码约束、API 事实源位置和陷阱清单。

3. **按任务阶段串联子技能**。典型顺序：
   - 创意阶段 → `eggy-design`
   - 计划阶段 → `eggy-dev-plan`
   - 摸清现有界面 → `bin/eui.exe export` 取 UI 快照（见 `references/_shared/eui-export.md`）
   - 开发阶段 → `<线>-lua-coding`（EUI 需求转其子特性）
   - 编辑器操作 → `<线>-editor-cli`
   - 验证阶段 → `<线>-qa`、`eggy-playtest`（自动跑测）
   - 出错时 → `eggy-dev-debug`、`eggy-log-triage`
   - 性能问题 → `eggy-se-perf`（SE 线）
   - 插件开发 → `eggy-se-plugin-dev`

4. **不得凭记忆使用 EggyAPI 或 EUI API。** 子技能会指向各自的 API 事实源
   （FS 线 `api-cheatsheet.md`；SE 线 `api/eui-fact-check.md`）。
   写 EUI 代码前，特别是涉及"按钮染色 / SetColor / Color ="时，必须先查阅对应事实源。

5. **子特性通过父技能进入。** 部分子技能内部还有更细的 `references/features/<子特性>/` 目录
   （共 12 个子特性），由父技能的 SKILL.md 按其规则路由，不需要单独调用。

6. **产出中说明加载了哪些子技能**，便于用户追溯依据。

## 子技能之间的引用关系

各子技能内部保留了原有的相互引用，且路径全部有效：

- `eggy-se-perf` → `../eggy-se-editor-cli/SKILL.md`（CLI / EditorAPI 权威）、`../eggy-dev-debug/SKILL.md`（运行时异常联动排查）
- `eggy-se-qa` 的 EUI 子特性 → `eggy-se-lua-coding` 的 EUI 子特性（测试规格格式复用）
- `eggy-se-qa-gm-panel` → 需显式激活 `eggy-se-lua-coding-eui` 子特性并实际读取其文档

由于所有子技能同步下移到同一 `references/` 层级，这些相对链接保持原样有效，无需改写。
