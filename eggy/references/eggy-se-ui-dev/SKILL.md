---
name: eggy-se-ui-dev
description: |
  蛋仔状态同步（SE）编辑器的地图 UI / EggyUI 开发技能。覆盖编辑时 EUI 节点操作、运行时 EggyUI 代码生成、样式与资源预设、HTML 视觉预览和 UI 试玩自测。
  使用场景：在编辑器中创建、修改、查询 UI 节点，切换画布与 UI 编辑模式；生成或修改 Lua UI 代码，调整布局、样式和交互；接入官方图片、音频资源；执行 UI 截图验收和试玩自测。
---

# 地图 UI 开发指南

本技能统一处理地图中的 UI 工作。先判断当前属于编辑时操作、运行时开发还是 UI 测试，再读取对应文档。

## 模式选择

| 任务 | 使用方式 | 入口 |
|---|---|---|
| 在编辑器中创建、查询、修改、删除 EUI 节点，调整层级、画布或编辑模式 | 编辑时操作用 `EUIService` / `EUINode` | [编辑时 EUI 操作](references/editor/SKILL.md) |
| 编写或修改 Lua UI 代码，使用 EggyUI 组件、预设、布局、样式和动画 | 运行时用 `World:CreateUnit` / `EuiManager` | [运行时 EggyUI 开发](references/game/SKILL.md) |
| 为 UI 准备试玩步骤、执行自测脚本、截图验收并修复问题 | 使用 UI 试玩自测流程和脚本框架 | [UI 试玩自测](references/playtest/SKILL.md) |

## 统一工作流

1. **判断边界**：编辑时操作走 `EUIService`；运行时 UI 走 EggyUI API。两套 API 不混用。
2. **读取规范**：编辑时先读接口和属性文档；运行时先读 API 速查、审美规范和对应组件文档；测试先读 testspec 与测试流程。
3. **实现并自检**：检查资源 URI、坐标、可见性、节点 Name、模块初始化和交互绑定。
4. **验证结果**：编辑时用截图确认画布和视觉结果；运行时按场景测试或人工截图验收；测试失败时先定位 UI 代码，再调整测试。

## 编辑时入口

- [编辑时 EUI 操作](references/editor/SKILL.md)：画布确认、节点创建与查询、属性和层级修改、编辑模式切换、截图验收。
- [EUIService / EUINode 接口](references/editor/references/editor-eui-api.md)：编辑器中的方法、参数和返回值。
- [节点类型与属性清单](references/editor/references/eui-node-property.md)：可创建节点、公共属性、各类型专属属性和值格式。

## 运行时入口

- [运行时 EggyUI 开发](references/game/SKILL.md)：需求梳理、方案确认、代码生成、模块规范和测试衔接。
- [API 速查](references/game/api/api-cheatsheet.md)：每次生成代码前必读。
- [审美规范](references/game/ui-aesthetics-guide.md)：风格、色值、弹窗和布局原则。
- [EUI 常见坑](references/game/eggyui-pitfalls-summary.md)：资源、属性、容器和显隐问题。
- [HTML 预览流程](references/game/workflows/html-preview-flow.md)：复杂视觉需求先确认视觉方向，再翻译为 Lua。
- [Testspec 格式](references/game/testspec-format.md)：UI 测试规格的章节和写法。
- [2D UI 小游戏](references/game/mini-game/README.md)：帧循环、输入、空间、流程、手感与性能。

组件 API 文档位于 `references/game/api/`，按钮、图片、文本、富文本、输入框、列表、布局、网格、表格、裁剪、特效、进度条、场景 UI 和 CoreGui 均在其中。

预设资源位于 `references/game/presets/`：

- `ui-button-presets.md`
- `ui-framework-presets.md`
- `ui-progress-presets.md`
- `ui-common-presets.md`
- `ui-gameplay-presets.md`
- `eui_img_presets/`：完整图片预设索引和分类表

## 试玩自测入口

- [UI 试玩自测](references/playtest/SKILL.md)：试玩步骤准备、自测脚本、日志轮询、截图审查和修复循环。
- [UI 自测脚本框架](references/playtest/references/ui-playtest-framework.lua)：复制到项目 `client/test/ui/ui_playtest_framework.lua` 使用。

试玩自测资产统一放在 `client/test/ui/`，不注册到公共测试入口。试玩自测不修改 `client/main.lua`，通过 `$CLI exec --platform client` 动态注入。脚本断言负责节点结构和状态，截图视觉效果由试玩者或 AI 读图判断；每个试玩轮次只设置一个最终视觉检查点。

## 硬约束

- 编辑时节点通过 `editor:GetService("EUIService")` 获取；运行时节点通过 `game:GetService("World"):CreateUnit(...)` 创建。
- 图片和音频使用完整 URI：`official://image/{ID}`、`official://audio/{ID}`。
- 向量和颜色使用 `Vector2.New` / `Vector3.New` / `Color.New`，不使用表字面量。
- 运行时 UI 模块禁止在 `require` 时创建节点或绑定事件；统一由 `Init()` 进入。
- 可点击、可测试和动态节点必须设置稳定的 `Name`，同一模块内不得重复。
- 尺寸和位置按运行时分辨率计算，不硬编码固定屏幕尺寸。
- 试玩自测脚本必须使用 `RunService:IsStudio()` 守卫，非 Studio 环境直接返回，不创建节点、计时器或事件。
- 编辑时与运行时 API 不得互相替代；不确定的签名、属性或资源 ID 查询当前官方文档。

## 范围说明

H5 插件界面不在本技能范围内。
