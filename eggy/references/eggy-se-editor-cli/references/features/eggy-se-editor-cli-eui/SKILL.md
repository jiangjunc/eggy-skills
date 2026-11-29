---
name: eggy-se-editor-cli-eui
description: |
  蛋仔编辑器 EUI 编辑时操作技能。通过 editor-cli.exe 执行 Lua，调用 editor_sdk 的 EUIService 接口，在 SE（状态同步）编辑器中直接创建、修改、管理 UI 节点。

  使用场景：
  - 在编辑器中创建/删除/修改 EUI 节点时
  - 查询编辑器 EUI 节点树结构、属性时
  - 调整编辑器 EUI 节点层级、位置、尺寸时
  - 打开/切换 UI 编辑模式时
  - 用户提到"编辑器里加个UI"、"在编辑器创建按钮"、"编辑时操作EUI"、"EUIService"等关键词时
---

# 编辑器 EUI 操作指南（SE 编辑器）

## 概述

通过 `editor-cli.exe exec` 执行 Lua 表达式，调用 `editor_sdk` 中 `EUIService` 的接口，在 **SE（状态同步）编辑器** 的编辑模式下直接操控 EUI 节点。
与运行时 EUI 开发（在 Lua 脚本中调用 Game API）不同，本技能用于**编辑器内**直接操作场景中的 UI 节点。

- **CLI 路径**: 用户目录 `~/.eggitor/cli/`（Windows `editor-cli.exe`、macOS `editor-cli`）。定位脚本见 [公共工具与环境](../../../../_shared/tooling.md)，本文不再重复。

- **命令格式**: `$CLI exec --platform editor "<Lua表达式>"`
- **先读现状（离线）**: 改已有界面、或要一次看清整棵树时，先用技能包 `bin/eui.exe export` 导出一份只读快照（`UITree.md` 看层级、`UIData.json` 查字段），再回到本文的在线 API 动手。命令与坑见 [EUI 离线导出](../../../../_shared/eui-export.md)。
- **实例定位**: 多实例并行时用 `--editor-instance <地图名|map_id|pid|端口>` 显式指定目标实例；省略时只有恰好一个编辑器实例存活才会自动用它，多个实例会明确报错（不再回落到已保存/最近实例）
- **服务获取方式**: `editor:GetService('EUIService')`（`editor` 为全局对象，SE 模式下返回 SE 专属 EUIService 实例）

**推荐写法**：先取服务实例到局部变量，再链式调用，命令更简洁：

```lua
local eui = editor:GetService('EUIService')
local nodes = eui:GetDescendants()
return #nodes
```

数值按属性类型书写：`Float` 以及 Vector2/Vector4 中的浮点分量统一使用小数字面量（如 `100.0`、`0.5`）；`Int` 属性使用整数。

## ⚠️ 前置条件

1. **编辑器已连接且处于编辑模式**：用 `status --json` 检查 `running=true`、`edit_mode=true`（不在试玩中）
2. **UI 编辑器已打开**：需先调用 `EUIService:OpenEUIEditor()` 或手动打开
3. **确认处于 UI 编辑模式**：`EUIService:IsInEUIEditMode()` 返回 true

```bash
# 检查连接与编辑模式（running 应为 true，edit_mode 应为 true）
$CLI status --json

# 打开 UI 编辑器
$CLI exec --platform editor "return editor:GetService('EUIService'):OpenEUIEditor()"

# 确认处于 UI 编辑模式
$CLI exec --platform editor "return editor:GetService('EUIService'):IsInEUIEditMode()"
```

## ⚠️ 重要：用显式 `return` 获取结果

`editor` platform 下可同步返回结果（`sync_eval`），Lua 必须显式写 `return <表达式>`。需要判断 `success`、读取 `result` 或交给程序解析时加 `--json`。`print` 只写入编辑器日志，不会作为当前 `exec` 的控制台返回值；除确有必要的情况外，不要再通过日志回捞结果。

```bash
# 人工查看：控制台直接输出节点数量
$CLI exec --platform editor "local nodes = editor:GetService('EUIService'):GetDescendants(); return #nodes"

# 机器解析：加 --json，节点数量位于 result 字段
$CLI --json exec --platform editor "local nodes = editor:GetService('EUIService'):GetDescendants(); return #nodes"

# 查询单个节点时返回名称和类型，不直接 return EUINode
$CLI exec --platform editor "local node = editor:GetService('EUIService'):FindFirstChild('按钮1'); if not node then return nil end; return {name=node:GetName(), unitType=node:GetUnitType()}"
```

> ⚠️ **`success: true` 不等于业务结果符合预期**：`success: true` 且 `result` 为期望值才算成功；`result` 为 `null` 表示 Lua 返回了 `nil` 或没有 `return`，查询/写入接口可能失败，需检查节点是否存在、接口返回值与参数。

## ⚠️ 重要：图片节点资源参数（URI 用法）

图片节点通过 `EUINode:SetProperty('Image', uri)` 设置资源：

| 传值形式 | 说明 |
|---------|------|
| `custom://{uuid}` | 自定义资产 URI（SE 模式推荐，经 AssetService 异步解析） |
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

> **核心原则**：像游戏 UI 设计师一样先规划，再像程序员一样执行。禁止跳过规划直接调用创建 API。

在执行任何创建/修改操作之前，必须先完成以下规划并输出方案：

#### 0.1 分析需求，确定界面结构

- 这个界面的功能是什么？（主界面、弹窗、HUD、设置面板……）
- 屏幕如何分区？（标题区占上方多少、内容区占中间多少、按钮区占下方多少）
- 节点层级怎么组织？（背景 → 面板/遮罩 → 子元素，哪些是父子关系）

**改造既有界面时**：先跑 `bin/eui.exe export` 导出快照，把 `UITree.md` 里的节点名、类型、层级、id 作为规划输入。要新建的节点名不得与已有节点重名，要删改的节点先确认 id，避免误伤同名兄弟节点。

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

#### 0.3 输出完整创建计划

在动手前，列出所有要创建的节点清单，格式如下：

```
| # | 节点名 | 类型 | 资源(URI/预设) | 父节点 | x | y | w | h | 关键属性 |
|---|--------|------|----------------|--------|---|---|---|---|----------|
| 1 | bg | Image | official://image/32007 | canvas | 960 | 540 | 1920 | 1080 | — |
| 2 | title | Label | — | canvas | 960 | 720 | 600 | 80 | 居中对齐, 字号60, 白色+黑描边 |
| 3 | btn1 | Button | official://image/10066 | canvas | 960 | 520 | 300 | 90 | 文字"开始" |
```

**确认计划完整无遗漏后，再进入下面的执行步骤。**

---

### 1. 查询节点

以下示例中的 `按钮1`、`面板` 等名称需替换为当前地图中的实际节点名；节点不存在时查询返回 `nil` 或空表，写操作返回 `false`。

```bash
# 获取所有 EUI 节点的名称和类型
$CLI exec --platform editor "local nodes = editor:GetService('EUIService'):GetDescendants(); local result = {}; for i, node in ipairs(nodes) do result[i] = {name=node:GetName(), unitType=node:GetUnitType()} end; return result"

# 按名称查找节点
$CLI exec --platform editor "local node = editor:GetService('EUIService'):FindFirstChild('按钮1'); if not node then return nil end; return {name=node:GetName(), unitType=node:GetUnitType()}"

# 获取节点类型
$CLI exec --platform editor "local node = editor:GetService('EUIService'):FindFirstChild('按钮1'); return node and node:GetUnitType() or nil"

# 获取节点子节点
$CLI exec --platform editor "local node = editor:GetService('EUIService'):FindFirstChild('面板'); if not node then return {} end; local result = {}; for i, child in ipairs(node:GetChildren()) do result[i] = child:GetName() end; return result"

# 获取节点父节点
$CLI exec --platform editor "local node = editor:GetService('EUIService'):FindFirstChild('按钮1'); if not node then return nil end; local parent = node:GetParent(); return parent and parent:GetName() or nil"
```

### 2. 创建节点

`CreateEUINode` 的 `parent` 传 `EUINode` 对象。位置和尺寸显式传 `{X=..., Y=...}`，其中数值使用小数。
完整的 `unitType` 列表见 [可用节点类型和属性清单](references/eui-node-property.md#可创建节点类型)。

```bash
# 创建普通画布层
$CLI exec --platform editor "local node = editor:GetService('EUIService'):CreateEUICanvasLayer('新画布'); return node and {name=node:GetName(), unitType=node:GetUnitType()} or nil"

# 创建图片节点
$CLI exec --platform editor "local eui = editor:GetService('EUIService'); local parent = eui:FindFirstChild('新画布'); if not parent then return nil end; local node = eui:CreateEUINode('EUIImage', parent, {X=0.0,Y=0.0}, {X=100.0,Y=100.0}, '关闭图标'); if not node then return nil end; node:SetProperty('Image', 'official://image/10011'); return {name=node:GetName(), unitType=node:GetUnitType()}"

# 创建文本节点
$CLI exec --platform editor "local eui = editor:GetService('EUIService'); local parent = eui:FindFirstChild('新画布'); if not parent then return nil end; local node = eui:CreateEUINode('EUITextLabel', parent, {X=0.0,Y=0.0}, {X=200.0,Y=40.0}, '标题'); if not node then return nil end; node:SetProperty('Text', '你好世界'); return {name=node:GetName(), unitType=node:GetUnitType()}"

# 创建按钮节点
$CLI exec --platform editor "local eui = editor:GetService('EUIService'); local parent = eui:FindFirstChild('新画布'); if not parent then return nil end; local node = eui:CreateEUINode('EUIButton', parent, {X=0.0,Y=0.0}, {X=274.0,Y=122.0}, '确认按钮'); if not node then return nil end; node:SetProperty('ButtonText', '确认'); return {name=node:GetName(), unitType=node:GetUnitType()}"

# 创建场景界面画布层
$CLI exec --platform editor "local node = editor:GetService('EUIService'):CreateEUISceneCanvasLayer(); return node and {name=node:GetName(), unitType=node:GetUnitType()} or nil"
```

### 3. 获取/修改节点属性

```bash
# 获取当前属性值
$CLI exec --platform editor "local node = editor:GetService('EUIService'):FindFirstChild('按钮1'); if not node then return nil end; return node:GetProperty('Position')"

# 使用 PascalCase 属性名修改属性，完整清单见 eui-node-property.md
$CLI exec --platform editor "local node = editor:GetService('EUIService'):FindFirstChild('按钮1'); return node and node:SetProperty('Position', {100.0, 200.0}) or false"
$CLI exec --platform editor "local node = editor:GetService('EUIService'):FindFirstChild('按钮1'); return node and node:SetProperty('Visible', true) or false"
$CLI exec --platform editor "local node = editor:GetService('EUIService'):FindFirstChild('标题'); return node and node:SetProperty('Text', '新文本') or false"

# 写入后回读最终值
$CLI exec --platform editor "local node = editor:GetService('EUIService'):FindFirstChild('标题'); if not node then return nil end; return node:GetProperty('Text')"
```

### 4. 层级管理

```bash
# 移动节点到新父节点下
$CLI exec --platform editor "local eui = editor:GetService('EUIService'); local node = eui:FindFirstChild('按钮1'); local parent = eui:FindFirstChild('面板'); return node and parent and node:SetParent(parent) or false"

# 调整显示层级
$CLI exec --platform editor "local node = editor:GetService('EUIService'):FindFirstChild('按钮1'); return node and node:SetProperty('LocalZOrder', 10) or false"

# 删除节点
$CLI exec --platform editor "local node = editor:GetService('EUIService'):FindFirstChild('临时节点'); return node and node:Destroy() or false"
```

### 5. 编辑模式切换

```bash
# 打开 UI 编辑器
$CLI exec --platform editor "return editor:GetService('EUIService'):OpenEUIEditor()"

# 检查是否在 UI 编辑模式
$CLI exec --platform editor "return editor:GetService('EUIService'):IsInEUIEditMode()"

# 切换到场景界面画布编辑模式
$CLI exec --platform editor "local eui = editor:GetService('EUIService'); if not eui:OpenEUIEditor() then return false end; local layer = nil; for _, node in ipairs(eui:GetDescendants()) do if node:GetUnitType() == 'EUISceneNode' then layer = node; break end end; return layer and eui:SwitchToSceneUICanvasEditMode(layer) or false"

# 切换回普通画布编辑模式
$CLI exec --platform editor "return editor:GetService('EUIService'):SwitchToNormalCanvasEditMode()"

# 检查是否在场景界面画布编辑模式
$CLI exec --platform editor "return editor:GetService('EUIService'):IsInSceneUICanvasEditMode()"
```

## 6. 截图验证与视觉调整

> **核心原则**：EUI 界面搭建完成后，**必须通过截图进行视觉检查**，根据截图内容分析各控件的实际显示效果，对大小、位置、间距、对齐等进行调整，直到界面符合预期。

### 6.1 截图验证流程

```text
搭建界面完成 → 截图 → 读取截图图片 → 分析布局问题 → 调整控件属性 → 再次截图验证 → 确认通过
```

### 6.2 截图命令

```bash
# 统一使用游戏窗口截图（game 模式）：EUI 显示在游戏屏幕内，视觉检查只截游戏画面
$CLI screenshot game
```

> `game` 目标需要试玩运行中：EUI 视觉检查在试玩时截图，与运行时表现一致。

**默认保存位置**：`<doc_dir>/editor_cli_screenshots/<target>-<ts>.png`
**推荐自动化用法**：需要稳定文件名时直接传 `-o <path>`；如需把 PNG 字节流交给后续命令，可用 `--stdout`；担心覆盖已有文件时加 `--no-clobber`。

> 通道选择、画面里不该有的东西（网格、坐标轴、选中描边）、只截指定内容、机位与尺寸格式，统一见 [截屏规范](../../capture.md)。

### 6.3 完整操作步骤

```bash
# 1. 搭建界面（假设已完成创建节点的步骤）

# 2. 截取当前游戏画面（EUI 视觉检查统一用 game）
$CLI screenshot game -o "./tmp/ui-check.png"

# 3. 读取 ./tmp/ui-check.png，分析各控件的视觉表现

# 4. 根据截图分析结果，调整控件的位置和大小
# 例：发现按钮偏左，将其右移 50 像素
$CLI exec --platform editor "local node = editor:GetService('EUIService'):FindFirstChild('按钮1'); return node and node:SetProperty('Position', {510.0, 200.0}) or false"

# 例：发现标题文字太小，增大尺寸
$CLI exec --platform editor "local node = editor:GetService('EUIService'):FindFirstChild('标题'); return node and node:SetProperty('Size', {400.0, 60.0}) or false"
$CLI exec --platform editor "local node = editor:GetService('EUIService'):FindFirstChild('标题'); return node and node:SetProperty('FontSize', 32) or false"

# 5. 调整完毕后再次截图验证
$CLI screenshot game -o "./tmp/ui-check.png"

# 6. 重复步骤 3~5 直到界面符合预期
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

### 6.5 注意事项

1. **优先显式传 `-o`**：自动化场景下直接把输出写到固定路径，省去猜默认文件名
2. **需要流式字节时用 `--stdout`**：适合直接重定向到文件或管道给下游工具
3. **截图统一用 `screenshot game`**：EUI 显示在游戏屏幕内，视觉检查只截游戏画面本身；需在试玩运行中进行截图
4. **`--no-clobber` 会自动改名**：默认路径或自定义路径可能重名时，用它避免覆盖已有截图
5. **多次迭代**：复杂界面可能需要 2~3 轮截图-调整循环才能达到理想效果
6. **结合节点查询**：调整前先用 `GetProperty('Position')` 和 `GetProperty('Size')` 查询当前值，便于精确计算调整量

## 参考文档

- **API 速查表**：[references/editor-eui-api.md](references/editor-eui-api.md) — EUIService 与 EUINode 方法
- **可用节点类型和属性清单**：[references/eui-node-property.md](references/eui-node-property.md) — `CreateEUINode` 可用类型及 `GetProperty` / `SetProperty` 的 PascalCase 属性

## 创建节点时的参数约定（SE 编辑器）

| 参数 | 类型 | 示例 | 说明 |
|------|------|------|------|
| `unitType` | String | `'EUIImage'` | 控件类型名 |
| `parent` | EUINode | `eui:FindFirstChild('新画布')` | 必填，传节点对象 |
| `pos` | Vector2 | `{X=0.0,Y=0.0}` | 必填，X/Y 使用小数 |
| `size` | Vector2 | `{X=100.0,Y=100.0}` | 必填，X/Y 使用小数 |
| `name` | String | `'图片'` | 可选节点名称 |

## 常用预设速查

**图片预设（可作为 `official://image/{id}` 的 id）：**

| ID | 名称 | 尺寸 |
|-----|------|------|
| 10011 | 关闭-常态 | 105x85 |
| 11017 | 纯色正方形 | 120x120 |
| 14588 | 渐变半透背景 | 104x174 |
| 16347 | 蛋仔确认弹窗 | 1477x580 |
| 16348 | 蛋仔圆角弹窗遮罩 | 1578x682 |
| 11084 | 纯色圆形底图 | 100x100 |

> **选图前先看预览**：上表只是常用子集。要用表外编号时，先到技能包内 `official-assets/image.csv` 按编号打开 `预览` 列，确认外观、配色与比例适合当前界面，再写进 `Image` 属性；预览为空说明官方无图，不要凭名称猜。清单与流程见 [官方资产目录 official-assets](../../../../_shared/asset-catalog.md)。

**按钮外观资源参考：**

| 资源 URI | 名称 | 尺寸 |
|----------|------|------|
| `official://image/10066` | 金色条纹按钮 | 274x122 |
| `official://image/10098` | 金色按钮 | 200x96 |

> 更多运行时 UI 预设参见 `../../../../eggy-se-lua-coding/references/features/eggy-se-lua-coding-eui/references/presets/` 目录。

## 注意事项

1. **先确认编辑器状态**：`status --json` 确认 `running=true`、`edit_mode=true`（不在试玩中）
2. **先打开 UI 编辑器**：所有 EUI 操作前必须确保 UI 编辑器已打开
3. **服务实例通过 `editor:GetService('EUIService')` 获取**：`editor` 为全局对象，无需 require
4. **已有节点使用对象接口**：通过 `FindFirstChild` / `GetDescendants` 获取 `EUINode` 后，用 `GetProperty` / `SetProperty` 等对象方法操作
5. **创建参数显式传位置和尺寸**：使用 `{X=0.0,Y=0.0}` 形式，小数值满足创建接口的 Float 参数要求
6. **Property 数值按类型书写**：Float 和向量浮点分量使用小数字面量，Int 使用整数；Vector2/Color 等复合值使用 Lua table
7. **图片节点用 URI**：通过 `SetProperty('Image', uri)` 设置 `custom://` / `official://image/` 资源
8. **返回值靠显式 `return`**：先把节点对象转换成标量或普通表；需要读取 `success` / `result` / `error` 时加 `--json`
9. **所有写操作支持撤销**：编辑器命令系统保证 Undo/Redo
10. **字符串参数用单引号**：CLI exec 外层双引号，内层单引号
11. **创建和修改后查验**：重新查询节点，并用 `GetProperty` 回读最终值
12. **改完回导对比**：一版界面改完，重新 `bin/eui.exe export` 到同一目录覆盖旧快照，对比 `UITree.md` 的节点增减与层级变化，确认没有误删、重名或父子关系跑偏；细节字段用 `UIData.json` 的 `node_index` 按 id 定位（见 [EUI 离线导出](../../../../_shared/eui-export.md)）
