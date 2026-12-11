---
name: eggy-editor-eui-ops-se
description: |
  蛋仔状态同步（SE）编辑器的 EUI 编辑时操作技能。通过 editor-cli.exe 执行 Lua，调用 editor_sdk 的 EUIService 接口，在编辑器中直接创建、修改、管理 UI 节点。

  仅在蛋仔状态同步（SE）编辑器中适用（`status` 输出 `editor_mode  se`）。不对帧同步编辑器执行本文的操作。

  使用场景：
  - 在编辑器中创建/删除/修改 EUI 节点时
  - 查询编辑器 EUI 节点树结构、属性时
  - 调整编辑器 EUI 节点层级、位置、尺寸时
  - 打开/退出/切换 UI 编辑模式时
  - 用户提到"编辑器里加个UI"、"在编辑器创建按钮"、"编辑时操作EUI"、"EUIService"等关键词时
---

# 编辑器 EUI 操作指南

## 概述

通过 `editor-cli.exe exec` 执行 Lua 表达式，调用 `editor_sdk` 中 `EUIService` 的接口，在编辑模式下直接操控 EUI 节点。
运行时 EUI 开发在 Lua 脚本中用 `World:CreateUnit` + `localPlayer.PlayerGui.EuiManager`，请按 [运行时 EggyUI 开发](../game/SKILL.md) 执行。本文档用于**编辑器内**直接操作场景中的 UI 节点。

- **CLI 路径**: 用户目录，Windows `%USERPROFILE%\.eggitor\cli\editor-cli.exe`、macOS `~/.eggitor/cli/editor-cli`；本文统一写作 `$CLI`
- **实例定位**: `--editor-instance <地图名|pid|端口>`。多实例并行时**必须**显式指定，先跑 `editor-instances list` 确认目标；省略会回落到「已保存的或最近的实例」，未必是你眼前那个。
- **命令格式**: `$CLI --editor-instance <地图名|pid> exec "<Lua表达式>"`
- **服务获取方式**: `editor:GetService('EUIService')`（`editor` 为全局对象）

**推荐写法**：先取服务实例到局部变量，再链式调用，命令更简洁：

```lua
local eui = editor:GetService('EUIService')
if not eui:OpenEUIEditor() then return false end
local nodes = eui:GetDescendants()
return #nodes
```

## ⚠️ 编辑器适用范围

本技能仅适用于**状态同步编辑器**。状态同步编辑器与帧同步编辑器使用不同的 API 方法体系：

| 编辑器类型 | API 方法体系 | 示例（设置坐标 100, 200） |
|-----------|-------------|--------------------------|
| **状态同步编辑器**（本技能） | `EUIService` + `EUINode` 对象接口 | `node:SetProperty('Position', {100.0, 200.0})` |
| 帧同步编辑器（不适用本文） | `EditorAPI.snake_case` 全局对象 | 不使用上述接口 |

> **确认编辑器模式**：执行 `status` 命令，查看 `editor_mode` 字段：
> - `editor_mode  se` → **状态同步编辑器**，适用本技能
> - 其他值 → 不执行本文的编辑时 EUI 操作

数值按属性类型书写：`Float` 以及 Vector2/Vector4 中的浮点分量统一使用小数字面量；`Int` 属性使用整数。

```lua
local node = editor:GetService('EUIService'):FindFirstChild('标题')
if not node then return false end
return node:SetProperty('Position', {100.0, 100.0})
```

## ⚠️ 前置条件

1. **编辑器已连接且模式匹配**：用 `status` 检查连接状态，并确认 `editor_mode  se`
2. **UI 编辑器已打开**：需先调用 `EUIService:OpenEUIEditor()` 或手动打开
3. **确认处于 UI 编辑模式**：`EUIService:IsInEUIEditMode()` 返回 true
4. **切换到目标画布**：开始编辑时显式切换到要操作的画布并确认成功，避免修改了其他画布却看不到结果；创建画布不等于已切换到该画布。

### 画布确认（轻量检查）

- 开始编辑目标画布时，必须显式切换并检查返回 `true`：普通画布在普通画布编辑模式下调用 `SwitchCanvas(canvas)`；场景界面画布调用 `SwitchToSceneUICanvasEditMode(layer)`。新建画布后同样需要切换，不能把创建成功当作切换成功。后续节点查询、创建和修改限定在该目标画布内；全场景名称查询可能命中其他画布，不能直接将首个同名节点作为修改目标。
- 同一画布内连续编辑和截图沿用已确认的上下文，不逐节点、逐批次重复确认或强制切换。只有画布上下文变化或预览与修改结果不符时，再检查当前画布与操作目标是否一致；验收应看到本次修改的画布。
- `GetParent()` 只能辅助核对节点归属，不能查询当前显示画布。当前画布无法确定时，使用已核实的接口查询，或显式切换到已确定的目标画布并检查结果；不臆造查询接口，不默认新建画布。

```bash
# 检查连接和编辑器模式（输出中 editor_mode 应为 se）
$CLI --editor-instance <地图名|pid> status

# 打开 UI 编辑器
$CLI --editor-instance <地图名|pid> exec "return editor:GetService('EUIService'):OpenEUIEditor()"

# 确认处于 UI 编辑模式
$CLI --editor-instance <地图名|pid> exec "return editor:GetService('EUIService'):IsInEUIEditMode()"
```

## ⚠️ 重要：用显式 `return` 获取结果

编辑器平台可同步返回结果，Lua 必须显式写 `return <表达式>`。默认输出适合人工查看；需要判断 `success`、读取 `result` 或交给程序解析时加 `--json`。`print` 只写入编辑器日志，不会作为当前 `exec` 的控制台返回值；除确有必要的情况外，不要再通过日志回捞结果。

```bash
# 人工查看：控制台直接输出节点数量，例如 9
$CLI --editor-instance <地图名|pid> exec "local eui = editor:GetService('EUIService'); if not eui:OpenEUIEditor() then return false end; local nodes = eui:GetDescendants(); return #nodes"

# 机器解析：同一查询增加 --json，节点数量位于 result 字段
$CLI --editor-instance <地图名|pid> --json exec "local eui = editor:GetService('EUIService'); if not eui:OpenEUIEditor() then return false end; local nodes = eui:GetDescendants(); return #nodes"

# 查询单个节点时返回名称和类型，不直接 return EUINode
$CLI --editor-instance <地图名|pid> exec "local node = editor:GetService('EUIService'):FindFirstChild('按钮1'); if not node then return nil end; return {name=node:GetName(), unitType=node:GetUnitType()}"
```

`--json` 输出的关键字段如下（其余执行元数据省略）：

```json
{
  "success": true,
  "execution_mode": "sync_eval",
  "result": 9,
  "runtime": "editor"
}
```

### editor-cli 通用约束

> CLI 定位与通用约束见仓库常驻的 editor-cli 规则；命令全集与选项见 CLI 使用手册。

EUI 操作补充：`result: null` 也可能是 Lua 返回了 `nil`、漏写 `return`，或场景画布创建接口存在返回值缺陷；先检查节点是否存在、接口返回值和参数，再查日志。不要仅凭 `null` 重放创建脚本。

> ⚠️ **平台差异**：上面这套只对**编辑器平台**（默认，不带 `-p`）成立 —— 它是 `sync_eval`，有返回值。若是试玩中注入客户端代码（`exec -p client`），那是 `async_submit`、**确实没有返回值**，仍需靠日志标记回捞。**不要**把这个限制反推到编辑时调用上。

### exec 执行预算与失败恢复

- 编辑器同步执行 Lua 默认有 **5 秒执行预算**，通过 Lua 指令监视回调检查。它与 CLI 的 `--timeout` 请求等待时间独立；编辑器进程的 `EDITOR_CLI_EVAL_BUDGET` 可覆盖默认值，因此不要把 5 秒视为所有版本、环境的固定值。
- 遇到 `error_code=-32017` 且 `abort_reason=timeout`，拆分执行脚本；仅增大 `--timeout` 不会增加该预算。其他请求超时或编译错误应按实际错误分类处理。
- 写操作采用小批次。已有测试环境可先按**每批不超过 12 次创建或属性写入**安排，再根据实际耗时缩小；这是经验起点，不保证不超时。按操作量拆分，不固定每个节点或每个界面必须调用几次。有限查询可合并，避免无限遍历。
- 普通执行不能依赖整段失败自动回滚。超时后，先检查**失败批次**涉及节点是否存在、类型和父级是否正确，再核对计划写入的属性，只补缺失节点及不一致属性，不要整段重放。节点识别遵循下文的名称消歧规则。
- 每批保留目标节点和预期属性清单，返回节点完整路径（`GetFullPath()`）及关键回读值；创建返回 `nil` 也先查实际状态。CLI 支持某个事务选项不代表当前编辑器具备相应能力。

## ⚠️ 重要：图片节点资源参数（URI 用法）

图片节点通过 `EUINode:SetProperty('Image', uri)` 设置资源：

| 传值形式 | 说明 |
|---------|------|
| `custom://{uuid}` | 推荐的自定义资产 URI，经 AssetService 异步解析 |
| `official://image/{id}` | 官方资源 URI |
| `""` | 无图（节点初始为空白） |

```lua
local eui = editor:GetService('EUIService')
local image = eui:FindFirstChild('图片')
if not image then return false end
return image:SetProperty('Image', 'official://image/10011')
```

## 工作流程

### 0. UI 设计规划（创建节点前必须完成）

> **核心原则**：适配模式是布局设计的必选项，不是截图发现偏移后才补的属性。先确定父级变化时节点应如何定位、是否拉伸，再计算当前分辨率的坐标尺寸。禁止仅凭当前画布显示正确就认为布局设计完成。

在执行创建/修改操作之前，必须先完成相关规划并输出方案。新建界面输出完整计划；局部修改只说明受影响区域及其布局策略，不重复规划整个界面。

#### 0.1 分析需求，确定界面结构

- 这个界面的功能是什么？（主界面、弹窗、HUD、设置面板……）
- 屏幕如何分区？（标题区占上方多少、内容区占中间多少、按钮区占下方多少）
- 节点层级怎么组织？（背景 → 面板/遮罩 → 子元素，哪些是父子关系）
- **先选适配模式，再定坐标**：对主要容器及直接相对可变尺寸父级定位的控件，分别确定水平、垂直方向是贴边、比例定位还是双侧拉伸，并明确尺寸是否保持。组内固定布局应说明由哪个容器承担适配，布局管理的子节点标记为“由父布局管理”，不能用“无需适配”跳过判断。
- **把设计意图落到实际 Mode**：边缘绝对约束用对应 `AdaptMode=1`，比例边距用 `2`，不使用的约束用 `0`；比例位置用 `AnchorX/YAdaptMode=1` 并清除同轴边缘约束。模式定义见 [响应式布局属性](references/eui-node-property.md#响应式布局属性)。不能只写“居中”“贴右”而不确定其模式组合。
- **读取默认值不等于完成选型**：普通节点默认左、底约束，不能直接用于右上 HUD、比例居中或拉伸区域。已有布局只有在回读模式与本次设计意图一致时才保留；画布约束不可修改，场景界面画布不套用普通节点约束。

#### 0.2 样式决策（颜色、对齐、字体）

**背景与前景是一起决策的**，不能选完背景再凑前景颜色：
- 背景偏亮/白色 → 标题用深色文字 + 浅色描边（如深蓝+白描边）
- 背景偏暗/深色 → 标题用亮色文字 + 深色描边（如白色+黑描边）
- 背景色彩丰富 → 在前景元素下垫半透明深色底板，保证对比度

**文本对齐是基本功**——标题、居中提示必须设水平居中对齐：
- `TextHorizontalAlignment` = 1（居中）
- `TextVerticalAlignment` = 1（垂直居中）
- 不要用调 x 坐标的方式"凑"居中效果

**按钮文字**也要考虑字号与按钮尺寸的匹配。

#### 0.3 输出创建计划与适配意图

新建界面列出所有要创建的节点；局部布局修改只列受影响节点。计划必须包含“适配模式”列，注明两轴策略和实际 Mode 组合；由父布局管理的子节点或适配容器内的固定布局可注明管理者，不展开重复配置。不额外输出第二套适配表。基础坐标与尺寸依据父节点当前 `Size`，下表示例的 1920×1080 不作为默认画布尺寸。

下表仅为紧凑展示：`L/R/T/B` 分别指 `Left/Right/Top/BottomAdaptMode`，`AX/AY` 指 `AnchorX/AnchorYAdaptMode`；实际 API 写完整属性名。样例假定父级为 1920×1080、节点 `Anchor={0.5,0.5}`，模式设置后回读实际边距或位置比例。

```
| # | 节点名 | 类型 | 资源(URI/预设) | 父节点 | x | y | w | h | 适配模式 | 关键属性 |
|---|--------|------|----------------|--------|---|---|---|---|----------|----------|
| 1 | bg | Image | official://image/32007 | canvas | 960 | 540 | 1920 | 1080 | 四侧拉伸：L/R/T/B=1，AX/AY=0 | 破晓，原图 2538×1280；拉伸铺满画布，宽高比与原图不同 |
| 2 | title | Label | — | canvas | 960 | 960 | 600 | 80 | 水平比例居中、贴顶：AX=1，T=1，L/R/B/AY=0 | 居中对齐, 字号60, 白色+黑描边 |
| 3 | btn1 | Button | official://image/10066 | canvas | 960 | 520 | 300 | 90 | 双轴比例定位：AX/AY=1，L/R/T/B=0 | 文字"开始", 保持尺寸 |
```

#### 0.4 默认适配规则（轻量执行）

- **默认生成具备适配能力的布局，不默认执行全量分辨率测试**。所有界面应用本节；HUD 另按 [HUD 适配经验](references/eui-node-property.md#hud-适配经验) 选型，不重复执行操作或截图流程。
- **容器适配屏幕，子节点保持组内关系**：优先让主要容器承担适配，不要求每个节点都设置 Adapt；列表、网格等布局管理的子节点通过布局参数定位。
- 贴边控件使用对应单侧约束；居中容器使用比例定位并清除同轴边缘约束；可拉伸内容区使用同轴双侧约束。比例定位不等于比例缩放，具体模式见 [响应式布局属性](references/eui-node-property.md#响应式布局属性)。
- 图标、头像、按钮默认保持设计尺寸与宽高比，不为适配屏幕随意双轴拉伸。底板需要拉伸时按资源条件配置 `StretchArea`；文本根据该类型支持的属性确定换行、截断或缩字号策略，不靠无限缩小字号解决空间不足。
- 已有界面先读取并保留适配意图；优先级为用户明确需求、已有自定义布局 > HUD 场景建议 > 通用默认策略。API 限制与同轴约束冲突规则始终必须遵守。
- 同批操作合并读取父级、写入属性与最终回读，只返回受影响节点的关键值；详细参考仅在属性或布局策略不明确时读取，不逐属性增加对话轮次。

**布局完成检查点**：本批创建或布局修改必须将计划中的适配模式落实到节点；先设置基础几何，再清除冲突约束、设置目标模式和已确认的参数，最后批量回读相关 Mode、适配参数及几何值，与设计意图对照。仅改 `Position` / `Size`、只声明“支持适配”或只检查当前截图均不算完成；明确由父布局或适配容器管理的固定子布局除外。不影响布局的属性修改不重复此检查，多分辨率截图仍按第 6.6 节触发。

**确认计划包含适配模式及尺寸策略后，再进入下面的执行步骤。**

---

### 1. 查询节点

以下示例中的 `按钮1`、`面板` 等名称需替换为当前地图中的实际节点名；节点不存在时查询返回 `nil` 或空表，写操作返回 `false`。

**先消歧再修改**：`eui:FindFirstChild(name)` 跨当前 EUI 场景中的画布查名称，只返回第一个匹配，不保证重名结果的稳定顺序。创建或修改前遍历 `eui:GetDescendants()`，按 `GetName()` 过滤出全部同名候选，并返回各候选的 `GetFullPath()`、`GetUnitType()` 与父节点名称；只有名称、类型、父节点均符合预期且候选唯一时才复用。多个匹配时按完整路径和类型定位，在同一次 `exec` 内直接操作定位到的节点对象，不直接修改第一个；完整路径也相同（同父同名）时无法稳定区分，停止并请用户在编辑器中改名或指定目标。新建节点使用任务范围内唯一的名称。

`node:FindFirstChild(name)` 只查直接子节点，`node:FindFirstChild(name, true)` 才查后代。下文简化示例中的按名查询均以已确认唯一目标为前提。完整候选查询见 [API 参考](references/editor-eui-api.md#按名称查询候选并消歧)。

```bash
# 获取所有 EUI 节点的名称和类型
$CLI --editor-instance <地图名|pid> exec "local eui = editor:GetService('EUIService'); if not eui:OpenEUIEditor() then return false end; local nodes = eui:GetDescendants(); local result = {}; for i, node in ipairs(nodes) do result[i] = {name=node:GetName(), unitType=node:GetUnitType()} end; return result"

# 按名称查找节点
$CLI --editor-instance <地图名|pid> exec "local node = editor:GetService('EUIService'):FindFirstChild('按钮1'); if not node then return nil end; return {name=node:GetName(), unitType=node:GetUnitType()}"

# 获取节点类型
$CLI --editor-instance <地图名|pid> exec "local node = editor:GetService('EUIService'):FindFirstChild('按钮1'); return node and node:GetUnitType() or nil"

# 获取节点子节点
$CLI --editor-instance <地图名|pid> exec "local node = editor:GetService('EUIService'):FindFirstChild('面板'); if not node then return {} end; local result = {}; for i, child in ipairs(node:GetChildren()) do result[i] = child:GetName() end; return result"

# 获取节点父节点
$CLI --editor-instance <地图名|pid> exec "local node = editor:GetService('EUIService'):FindFirstChild('按钮1'); if not node then return nil end; local parent = node:GetParent(); return parent and parent:GetName() or nil"

```

### 2. 创建节点

`CreateEUINode` 的 `parent` 传 `EUINode` 对象。位置和尺寸传 `Vector2.New(x, y)`，其中分量使用小数；`Vector2` 在编辑器 exec 环境中为全局对象。`pos` / `size` 传 `nil` 分别使用默认 `(0.0, 0.0)` / `(100.0, 100.0)`。省略二者但指定名称时写 `CreateEUINode(type, parent, nil, nil, name)`。
完整的 `unitType` 列表见 [可用节点类型和属性清单](references/eui-node-property.md#可创建节点类型)。

坐标与布局约定：

- 普通父子节点的局部坐标以父节点左下角为原点，x 向右、y 向上。`Position` 指向节点的**锚点**；仅当 `Anchor={0.5,0.5}` 时指向中心，已有节点和预设应先读回 Anchor。
- 无旋转、单位缩放下，节点局部左下角为 `Position − Anchor·Size`。这不是旋转、缩放后截图像素包围盒的计算公式；列表、网格等布局管理的子节点应通过布局参数定位。
- 中心锚点下居中放置：`Position={父宽/2,父高/2}`。贴父左下角：`Anchor={0.0,0.0}`、`Position={0.0,0.0}`。
- **先读再算**：读取父节点当前 `Size`，判空后用 `[1]` / `[2]` 计算，不按 1920×1080 或截图像素尺寸硬算。PC 编辑器显示 EUI 时窗口变化会同步适配后的 UI 分辨率；画布尺寸不等于截图尺寸。
- **先基础几何，后自适应**：确定父级、Anchor、Size、Position，清除同轴冲突约束，再设置 Adapt 模式和参数，并一起回读。编辑态再次修改 Position、Size 或 Anchor 会重新计算自适应参数；切换模式也可能按当前布局推导参数，因此模式设置后再设置目标参数值并核验。修改父级后也应重新检查相关几何和适配关系；参数单位、范围或可写性不明确时先核实，不猜测比例值。
- 窗口变化可能走约束布局或简化缩放路径，不能统一假设等比缩放。需要贴边、居中或拉伸时读 [响应式布局规则](references/eui-node-property.md#响应式布局属性)，在目标模式下验证。

```bash
# 创建普通画布层
$CLI --editor-instance <地图名|pid> exec "local node = editor:GetService('EUIService'):CreateEUICanvasLayer('新画布'); return node and {name=node:GetName(), unitType=node:GetUnitType()} or nil"

# 创建图片节点
$CLI --editor-instance <地图名|pid> exec "local eui = editor:GetService('EUIService'); local parent = eui:FindFirstChild('新画布'); if not parent then return nil end; local node = eui:CreateEUINode('EUIImage', parent, Vector2.New(0.0, 0.0), Vector2.New(100.0, 100.0), '关闭图标'); if not node then return nil end; node:SetProperty('Image', 'official://image/10011'); return {name=node:GetName(), unitType=node:GetUnitType()}"

# 创建文本节点
$CLI --editor-instance <地图名|pid> exec "local eui = editor:GetService('EUIService'); local parent = eui:FindFirstChild('新画布'); if not parent then return nil end; local node = eui:CreateEUINode('EUITextLabel', parent, Vector2.New(0.0, 0.0), Vector2.New(200.0, 40.0), '标题'); if not node then return nil end; node:SetProperty('Text', '你好世界'); return {name=node:GetName(), unitType=node:GetUnitType()}"

# 创建按钮节点
$CLI --editor-instance <地图名|pid> exec "local eui = editor:GetService('EUIService'); local parent = eui:FindFirstChild('新画布'); if not parent then return nil end; local node = eui:CreateEUINode('EUIButton', parent, Vector2.New(0.0, 0.0), Vector2.New(274.0, 122.0), '确认按钮'); if not node then return nil end; node:SetProperty('ButtonText', '确认'); return {name=node:GetName(), unitType=node:GetUnitType()}"

```

**场景界面画布单独处理**：当前核对版本的 `CreateEUISceneCanvasLayer()` 有双重包装缺陷，可能创建成功却返回 `nil`。创建前记录现有 `EUISceneNode` 的 `GetFullPath()` 列表，调用一次后重新遍历，按完整路径计数差集确认新增节点；只有新增恰好一个、且该完整路径在调用后唯一时才继续，改名后另行回读。新增节点与已有场景画布同名而无法区分时停止，请用户在编辑器中确认。不要因返回 `nil` 重复创建。步骤与示例见 [场景画布创建兼容流程](references/editor-eui-api.md#创建场景界面画布当前版本兼容流程)。

### 3. 获取/修改节点属性

```bash
# 获取当前属性值
$CLI --editor-instance <地图名|pid> exec "local node = editor:GetService('EUIService'):FindFirstChild('按钮1'); if not node then return nil end; return node:GetProperty('Position')"

# 使用 PascalCase 属性名修改属性，完整清单见 eui-node-property.md
$CLI --editor-instance <地图名|pid> exec "local node = editor:GetService('EUIService'):FindFirstChild('按钮1'); return node and node:SetProperty('Position', {100.0, 200.0}) or false"
$CLI --editor-instance <地图名|pid> exec "local node = editor:GetService('EUIService'):FindFirstChild('按钮1'); return node and node:SetProperty('Visible', true) or false"
$CLI --editor-instance <地图名|pid> exec "local node = editor:GetService('EUIService'):FindFirstChild('标题'); return node and node:SetProperty('Text', '新文本') or false"

# 写入后回读最终值
$CLI --editor-instance <地图名|pid> exec "local node = editor:GetService('EUIService'):FindFirstChild('标题'); if not node then return nil end; return node:GetProperty('Text')"
```

`SetProperty` 的 Vector2 写成 `{100.0, 200.0}`；`GetProperty('Position')`、`GetProperty('Size')`、`GetProperty('Anchor')` 成功返回时用 `v[1]` / `v[2]` 读取，Color 用 `[1]` 至 `[4]` 读取 RGBA。节点或属性不可用时可能为 `nil`，先判空再取分量；不要用 `.x` / `.X`。这与 `CreateEUINode` 使用 `Vector2.New(x, y)` 对象的参数格式不同。

不确定属性名时先用 `node:GetEditableProperties()` 查询该类型支持的 PascalCase 名称；该接口不返回类型、枚举范围或当前值，仍需对照属性参考。

### 4. 层级管理

```bash
# 移动节点到新父节点下
$CLI --editor-instance <地图名|pid> exec "local eui = editor:GetService('EUIService'); local node = eui:FindFirstChild('按钮1'); local parent = eui:FindFirstChild('面板'); return node and parent and node:SetParent(parent) or false"

# 调整显示层级
$CLI --editor-instance <地图名|pid> exec "local node = editor:GetService('EUIService'):FindFirstChild('按钮1'); return node and node:SetProperty('LocalZOrder', 10) or false"

# 删除节点
$CLI --editor-instance <地图名|pid> exec "local node = editor:GetService('EUIService'):FindFirstChild('临时节点'); return node and node:Destroy() or false"
```

### 5. 编辑模式切换

场景界面画布切换先枚举 `EUISceneNode`：没有候选时先按[创建场景界面画布兼容流程](references/editor-eui-api.md#创建场景界面画布当前版本兼容流程)创建，再重新查询；多个候选时按 `GetFullPath()` 消歧，见[按名称查询候选并消歧](references/editor-eui-api.md#按名称查询候选并消歧)。下面命令初次保持 `targetPath = nil`；多个候选时将其改为已确认的完整路径后重跑。指定路径无匹配时重新查询，不据此新建；同一路径仍有多个候选时停止并请用户改名或指定目标。只有候选唯一才执行切换。

```bash
# 打开 UI 编辑器
$CLI --editor-instance <地图名|pid> exec "return editor:GetService('EUIService'):OpenEUIEditor()"

# 检查是否在 UI 编辑模式
$CLI --editor-instance <地图名|pid> exec "return editor:GetService('EUIService'):IsInEUIEditMode()"

# 退出 UI 编辑器，回到场景编辑状态（未处于 UI 编辑模式时直接返回 true）
$CLI --editor-instance <地图名|pid> exec "return editor:GetService('EUIService'):ExitEUIEditor()"

# 切换到场景界面画布编辑模式（多个候选时先查询，再填写 targetPath）
$CLI --editor-instance <地图名|pid> exec "local eui = editor:GetService('EUIService'); if not eui:OpenEUIEditor() then return false end; local targetPath = nil; local layers, paths = {}, {}; for _, node in ipairs(eui:GetDescendants()) do if node:GetUnitType() == 'EUISceneNode' and (not targetPath or node:GetFullPath() == targetPath) then layers[#layers + 1] = node; paths[#paths + 1] = node:GetFullPath() end end; if #layers ~= 1 then return {count=#layers, paths=paths} end; return eui:SwitchToSceneUICanvasEditMode(layers[1])"

# 切换回普通画布编辑模式
$CLI --editor-instance <地图名|pid> exec "return editor:GetService('EUIService'):SwitchToNormalCanvasEditMode()"

# 传入节点对象切换普通画布（将主画布替换为实际名称）
$CLI --editor-instance <地图名|pid> --json exec "local eui = editor:GetService('EUIService'); if not eui:OpenEUIEditor() then return false end; if eui:IsInSceneUICanvasEditMode() then if not eui:SwitchToNormalCanvasEditMode() then return false end end; return eui:SwitchCanvas(eui:FindFirstChild('主画布'))"

# 按名称切换普通画布（已处于普通画布编辑模式；同名取第一个）
$CLI --editor-instance <地图名|pid> --json exec "return editor:GetService('EUIService'):SwitchCanvasByName('主画布')"

# 检查是否在场景界面画布编辑模式
$CLI --editor-instance <地图名|pid> exec "return editor:GetService('EUIService'):IsInSceneUICanvasEditMode()"
```

`SwitchCanvas(canvas)` 接收 **`EUINode` 普通画布对象**，内部提取 ID；`SwitchCanvasByName(name)` 按名称切换，同名取 `FindFirstChild` 返回的第一个节点，首个节点不是普通画布时返回 `false`。需处于普通画布编辑模式，目标画布在当前关卡可见；成功或重复切换当前画布返回 `true`，空节点、失效节点或无效目标返回 `false`。仅切换编辑状态并清空选中，不进入撤销栈。`SwitchToNormalCanvasEditMode()` 只退出场景界面画布模式，选择具体普通画布仍需上述接口。详见 [切换普通画布](references/editor-eui-api.md#切换普通画布)。

## 6. 截图验证与视觉调整

> **核心原则**：EUI 界面搭建完成后，**必须通过截图进行视觉检查**，根据截图内容分析各控件的实际显示效果，对大小、位置、间距、对齐等进行调整，直到界面符合预期。

截图必须在**编辑状态**且 **UI 编辑器已打开**时进行，并确认 `EUIService:IsInEUIEditMode()` 返回 `true`。否则截取的是关卡内容，而不是 UI 画布内容。验收截图应显示本次修改的目标画布；沿用已确认的画布上下文，无需每批重新查询或切换，预览与修改结果不符时再检查画布。

### 6.1 截图验证流程

```
搭建界面完成 → 截图 → 读取截图图片 → 分析布局问题 → 调整控件属性 → 再次截图验证 → 确认通过
```

### 6.2 截图命令

```bash
# 确认编辑器处于编辑状态
$CLI --editor-instance <地图名|pid> --json status

# 打开 UI 编辑器并确认进入 UI 编辑模式
$CLI --editor-instance <地图名|pid> --json exec "return editor:GetService('EUIService'):OpenEUIEditor()"
$CLI --editor-instance <地图名|pid> --json exec "return editor:GetService('EUIService'):IsInEUIEditMode()"

# 截取 UI 画布
$CLI --editor-instance <地图名|pid> --json screenshot game
```

命令成功时会同步返回截图路径和有效帧校验信息：

```json
{
  "path": "C:/.../editor_cli_screenshots/game-<timestamp>.png",
  "width": 924,
  "height": 841,
  "byte_size": 255686,
  "validation": {
    "valid": true,
    "reason_code": "FRAME_VALID",
    "target": "game"
  }
}
```

**成功判定**：以 `validation.valid == true`、`validation.reason_code == "FRAME_VALID"` 为准，再读取 `path` 指向的 PNG。

**失败判定**：若返回顶层 `error`，读取 `error.code`、`error.message` 和 `error.details.reason_code`。例如 `SCREENSHOT_FAILED` + `FRAME_NEAR_BLACK` 表示当前渲染目标是黑帧；确认 UI 画布可见后最多重试 2 次。仍失败则报告原因，跳过基于截图的验收，并将该项标为未验证。

### 6.3 完整操作步骤

```bash
# 1. 搭建界面（假设已完成创建节点的步骤）

# 2. 确认处于编辑状态，打开 UI 编辑器并确认进入 UI 编辑模式
$CLI --editor-instance <地图名|pid> --json status
$CLI --editor-instance <地图名|pid> --json exec "return editor:GetService('EUIService'):OpenEUIEditor()"
$CLI --editor-instance <地图名|pid> --json exec "return editor:GetService('EUIService'):IsInEUIEditMode()"

# 3. 截取 UI 画布；命令返回前已完成保存和有效帧校验
$CLI --editor-instance <地图名|pid> --json screenshot game

# 4. 确认 validation.valid=true，并读取 path 指向的 PNG
# 5. 分析各控件的视觉表现

# 6. 根据截图分析结果，调整控件的位置和大小
# 例：发现按钮偏左，将其右移 50 像素
$CLI --editor-instance <地图名|pid> exec "local node = editor:GetService('EUIService'):FindFirstChild('按钮1'); return node and node:SetProperty('Position', {510.0, 200.0}) or false"

# 例：发现标题文字太小，增大尺寸
$CLI --editor-instance <地图名|pid> exec "local node = editor:GetService('EUIService'):FindFirstChild('标题'); return node and node:SetProperty('Size', {400.0, 60.0}) or false"
$CLI --editor-instance <地图名|pid> exec "local node = editor:GetService('EUIService'):FindFirstChild('标题'); return node and node:SetProperty('FontSize', 32) or false"

# 7. 调整完毕后再次截图验证
$CLI --editor-instance <地图名|pid> --json screenshot game

# 8. 重复步骤 4~7 直到界面符合预期
```

### 6.4 截图分析：发现问题 → 正确行动

> **截图验证的目的是确认规划方案执行正确，不是用来代替规划。** 如果截图暴露的是规划阶段的遗漏（如忘了设对齐、颜色方案不对），应该回到根因修复，而不是反复微调坐标。

| 发现的问题 | ❌ 错误做法 | ✅ 正确做法 |
|-----------|-----------|-----------|
| 文本没有居中 | 反复调 x 坐标试图对齐 | 检查是否设了 `TextHorizontalAlignment=1`，没设就补上 |
| 文字与背景颜色冲突 | 在同色系微调 RGB | 换对比色方案，或在文字下方加半透明深色底板 |
| 按钮间距不均匀 | 逐个微调每个按钮的 y | 重新用公式计算所有按钮的 y 坐标，一次性全部修正 |
| 元素超出屏幕 | 只调这一个元素的位置 | 检查整体布局计算是否有误，可能需要调整分区比例 |
| 控件太小/太大 | 只调 size | 同时考虑字号、间距、整体比例是否协调 |

**关键原则：不要在同一个错误方向上反复微调超过 2 次。如果调了 2 次还不对，说明方案本身有问题，应该换方案。**

### 6.5 截图规则

1. **截图前置条件**：编辑器处于编辑状态，UI 编辑器已打开，且 `EUIService:IsInEUIEditMode()` 返回 `true`；显示本次修改的目标画布，画布上下文未变化时无需重复确认
2. **截图内容**：满足前置条件时，`screenshot game` 截取 UI 画布；否则会截取关卡内容
3. **同步取路径**：直接读取 JSON 的 `path`
4. **必须检查有效帧**：只有 `validation.valid == true` 且 `reason_code == "FRAME_VALID"` 才进入图片分析
5. **多次迭代**：复杂界面可能需要 2~3 轮截图-调整循环才能达到理想效果
6. **结合节点查询**：调整前先用节点对象的 `GetProperty('Position')` 和 `GetProperty('Size')` 查询当前值，便于精确计算调整量

### 6.6 按改动范围触发多分辨率验收

默认适配规则每次应用；多分辨率截图按改动范围触发，同一批布局改动完成后统一验收，不逐节点、逐属性或每轮对话重复切换分辨率。

| 改动范围 | 验收要求 |
|---|---|
| 颜色、音效等不影响几何的属性 | 不新增多分辨率验收；视觉变化按需在当前分辨率检查 |
| 文字、图片、局部尺寸变化 | 当前分辨率检查；存在溢出、拉伸或贴边风险时增加一个差异明显的目标比例 |
| 新建界面，修改主要容器、父级或适配约束 | 本批布局完成后，基准比例 + 至少一个差异明显的目标比例截图验收 |
| 用户明确要求全面适配 | 覆盖约定的全部目标比例，不默认测试未要求的设备范围 |

- 布局及相关内容未变化时，可复用本任务此前的截图验收结果；修复后重验受影响比例，不机械重测所有预设。
- 预设与切换限制见 [EUI 分辨率预设](references/editor-eui-api.md#eui-分辨率预设)。优先选择目标范围内最容易暴露问题的比例：较窄比例看重叠与裁剪，长屏看居中、贴边与过度分散。截图像素尺寸不等于 EUI 分辨率，不通过改变截图尺寸模拟适配。
- 每次切换确认成功，回读实际画布 `Size` 及受影响节点的几何、约束，再获取有效截图并读取图片。检查遮罩覆盖、贴边距离、居中、控件重叠与裁剪、文本溢出、图片变形；HUD 另看中央视野和操作区，不新增第二套截图流程。
- 发现跨比例问题时修复父级布局或适配约束，不只修当前分辨率的坐标。无需固定迭代次数，问题修复后按受影响范围验证。
- **切换失败处理**：`SetResolution` 返回 `false` 时报告失败，跳过后续多分辨率截图验收并标明未验证；若此前已有切换成功，先恢复切换前记录的原分辨率索引，再按下条核验恢复状态。恢复失败也需明确报告。
- **切换不是无副作用预览**：`SetResolution` 可能退出预览、清空选择、重置视口，简化缩放还可能修改节点布局和动画数据。切换前记录原分辨率索引、基准分辨率、目标画布及关键几何和约束；存在动画时同时确认其可恢复状态。恢复依据应是已确认的原分辨率或撤销记录，索引 `0` 只表示当前设备适配，不等于恢复原状。结束后核验基准状态，不能只切回索引就宣称恢复；无法确认恢复方式时先说明阻碍，不盲目轮换全部预设。
- 最终只报告实际截图验证过的比例及未验证项。编辑态截图不能证明运行时、刘海安全区或真机触控体验通过。

## 参考文档

- **API 速查表**：[references/editor-eui-api.md](references/editor-eui-api.md) — EUIService 与 EUINode 方法
- **可用节点类型和属性清单**：[references/eui-node-property.md](references/eui-node-property.md) — `CreateEUINode` 可用类型及 `GetProperty` / `SetProperty` 的 PascalCase 属性

## 创建节点时的参数约定

| 参数 | 类型 | 示例 | 说明 |
|------|------|------|------|
| `unitType` | String | `'EUIImage'` | 控件类型名 |
| `parent` | EUINode | `FindFirstChild('新画布')` | 必填，传节点对象；在 `EUIService` 上查询 |
| `pos` | Vector2 / nil | `Vector2.New(0.0, 0.0)` | 可选；传 `Vector2.New(x, y)`，nil 默认 (0.0, 0.0) |
| `size` | Vector2 / nil | `Vector2.New(100.0, 100.0)` | 可选；传 `Vector2.New(x, y)`，nil 默认 (100.0, 100.0) |
| `name` | String | `'图片'` | 可选节点名称 |

## 常用预设速查

**图片预设（可作为 `official://image/{id}` 的 id）：**

| ID | 名称 | 尺寸 |
|-----|------|------|
| 10011 | 关闭-常态 | 105x85 |
| 11017 | 正方形 | 120x120 |
| 14588 | 渐变半透背景 | 104x174 |
| 16347 | 蛋仔确认弹窗 | 1477x580 |
| 16348 | 蛋仔圆角弹窗遮罩 | 1578x682 |
| 11084 | 纯色圆形底图 | 100x100 |

**按钮外观资源参考：**

| 资源 URI | 名称 | 尺寸 |
|----------|------|------|
| `official://image/10066` | 金色 | 274x122 |
| `official://image/10098` | 常态-金色6 | 200x96 |

> 完整预设列表参见[外放图片资源索引](../game/presets/eui_img_presets/_索引.md)。

## 注意事项

1. **先确认编辑器模式**：`status` 输出 `editor_mode  se` 才能执行本文操作
2. **先打开 UI 编辑器**：所有 EUI 操作前必须确保 UI 编辑器已打开
3. **服务实例通过 `editor:GetService('EUIService')` 获取**：`editor` 为全局对象，无需 require
4. **已有节点使用对象接口**：通过 `FindFirstChild` / `GetDescendants` 获取 `EUINode`
5. **创建参数格式**：位置和尺寸传 `Vector2.New(x, y)`；传 nil 分别使用默认 (0.0, 0.0) / (100.0, 100.0)，不要混用属性数组格式
6. **Property 数值按类型书写**：Float 和向量浮点分量使用小数字面量，Int 使用整数；Vector2/Color 等复合值使用 Lua table
7. **图片节点用 URI**：通过 `SetProperty('Image', uri)` 设置 `custom://` / `official://image/` 资源
8. **返回值靠显式 `return`**：先把节点对象转换成标量或普通表；判定成败按上文「editor-cli 通用约束」
9. **撤销与失败恢复**：节点修改通过编辑器命令系统支持 Undo/Redo；不要据此假设 exec 失败会整段自动回滚
10. **节点数据写操作支持撤销**：编辑器命令系统保证 Undo/Redo；打开/退出编辑器、切换画布等编辑状态操作不进入撤销栈
11. **创建和修改后查验**：重新查询节点，并用 `GetProperty` 回读最终值
