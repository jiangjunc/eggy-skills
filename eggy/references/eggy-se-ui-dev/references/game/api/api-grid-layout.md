# EUIGridLayout API 参考

> **类型**：`ui.eui.node.EUIGridLayout`
> **继承**：`ui.eui.node.EUINodeBase`。不继承 `EUILayout`，没有 `ClippingEnabled`；需要裁切时放进开启裁切的 `EUILayout` 内
> **NODE_TYPE**：`100008`
>
> 严格对齐 Roblox `UIGridLayout` 语义。**唯一破例修改子节点 Size 的布局**：算法同时设置直接子节点的 Position 和 Size（CellSize 强制覆盖）。沿 FillDirection 方向依次摆放，等大单元格网格。

**目录**

- 创建方式
- 属性
- 方法
- 布局算法细节
- 与其它 Layout 的关键差异
- 使用示例
- ⚠️ 常见注意事项

---

## 创建方式

```lua
local world = game:GetService("World")
local grid = world:CreateUnit("EUIGridLayout", {
    Parent   = parentNode,
    Position = Vector2.New(x, y),
    Size     = Vector2.New(w, h),
    -- nodeInfo 属性见下方
})
```

---

## 属性

| 属性 | 类型 | 默认 | 说明 |
|------|------|------|------|
| `FillDirection` | EUIFillDirection | `Enums.EUIFillDirection.Horizontal` | `Horizontal`：先填行（左→右），写满后到下一行。`Vertical`：先填列（上→下），写满后到下一列 |
| `AutoLayout` | Bool | true | `false` 时不自动重排，需手动调用 `ApplyLayout()` |
| `CellSize` | Vector2 | (100, 100) | 单元尺寸（像素）。**所有直接子节点的 Size 被强制设为这个值** |
| `CellPadding` | Vector2 | (0, 0) | 单元间距（像素） |
| `FillDirectionMaxCells` | Int | 0 | 主轴每行/列最大单元数。0 = 按容器尺寸自动推断（`floor((容器主轴 + Padding) / (CellSize主轴 + Padding))`，至少为 1） |
| `StartCorner` | EUIGridStartCorner | `Enums.EUIGridStartCorner.TopLeft` | 起始角落，仅影响子节点在网格中的格子位置，不改变像素坐标系（取值见下方枚举表） |
| `SortOrder` | EUISortOrderType | `Enums.EUISortOrderType.LayoutOrder` | `LayoutOrder`：按子节点 `LayoutOrder` 升序。`Name`：按 Name 字典序。相同值按插入顺序稳定排序 |
| `HorizontalAlignment` | EUIHorizontalAlignment | `Enums.EUIHorizontalAlignment.Left` | 整体在容器内水平对齐 |
| `VerticalAlignment` | EUIVerticalAlignment | `Enums.EUIVerticalAlignment.Top` | 整体在容器内垂直对齐 |
| `AutomaticSize` | Bool | false | 沿换行方向回写自身 Size。Horizontal 模式扩 Height，Vertical 模式扩 Width |

> ⚠️ **`CellSize` 强制覆盖子节点 Size** —— GridLayout 是唯一改写子节点 Size 的布局，给子节点设的任何 Size 都会被它覆盖。
> 单元尺寸与间距只有像素一种表达方式，按容器比例取值请自行用 `GetDeviceResolution()` 或父节点 Size 换算后赋给 `CellSize` / `CellPadding`。
>
> 布局属性一律**直读直写**：写用 `grid.CellSize = Vector2.New(120, 120)`、`grid.FillDirectionMaxCells = 4`、`grid.SortOrder = Enums.EUISortOrderType.Name`；读用 `local n = grid.FillDirectionMaxCells`。
>
> **枚举取值**：`FillDirection` / `SortOrder` / `HorizontalAlignment` / `VerticalAlignment` 的取值表见 `api-list-layout.md`（全 SDK 一处成表）。赋值一律用 `Enums.<类型>.<名称>` 常量，不写裸数值。
>
> 通用属性、事件与通用方法继承自 `EUINodeBase`，见 `api-cheatsheet.md`。

### 起始角落枚举（EUIGridStartCorner）

| 值 | 名称 | 描述 |
|----|------|------|
| 0 | TopLeft | 左上 |
| 1 | TopRight | 右上 |
| 2 | BottomLeft | 左下 |
| 3 | BottomRight | 右下 |

---

## 方法

### 布局方法

| 方法 | 参数 | 返回值 | 说明 |
|------|------|--------|------|
| `ApplyLayout()` | — | — | 手动触发一次完整布局计算 |

---

## 布局算法细节

### FillDirection + MaxCells

```
FillDirection=Horizontal (先填行), MaxCells=3
┌──────────────────────┐
│ [1]  [2]  [3]       │  ← 第 0 行
│ [4]  [5]  [6]       │  ← 第 1 行
│ [7]                 │  ← 第 2 行（不满）
└──────────────────────┘
col = idx % maxCols, row = floor(idx / maxCols)

FillDirection=Vertical (先填列), MaxCells=3
┌──────────────────────┐
│ [1]  [4]  [7]       │
│ [2]  [5]            │
│ [3]  [6]            │
└──────────────────────┘
row = idx % maxRows, col = floor(idx / maxRows)
```

### StartCorner 起始角落

```
StartCorner = TopLeft     StartCorner = TopRight
┌──────────────────┐        ┌──────────────────┐
│ [1] [2] [3]      │        │ [3] [2] [1]      │
│ [4] [5]          │        │ [5] [4]          │
└──────────────────┘        └──────────────────┘

StartCorner = BottomLeft   StartCorner = BottomRight
┌──────────────────┐        ┌──────────────────┐
│ [4] [5]          │        │ [5] [4]          │
│ [1] [2] [3]      │        │ [3] [2] [1]      │
└──────────────────┘        └──────────────────┘
```

### MaxCells 自动推断

当 `FillDirectionMaxCells = 0`：

```
maxCells = floor((容器主轴 + CellPadding主轴) / (CellSize主轴 + CellPadding主轴))
min maxCells = 1
```

### Alignment 对齐

整体网格在容器内按 `HorizontalAlignment` / `VerticalAlignment` 对齐偏移。

---

## 与其它 Layout 的关键差异

| 行为 | EUIGridLayout | EUIListLayout | EUITableLayout | EUILayout |
|------|:---:|:---:|:---:|:---:|
| 修改子节点 Size | **是** (CellSize) | 否 | 否 | 否 |
| 修改子节点 Position | 是 | 是 | 是（含孙节点） | 否 |
| 子节点结构 | 单层 | 单层 | 两层（行/列→Cell） | 任意 |
| 等大单元格 | **是**（强制） | 否（保留原始 Size） | 否 | — |
| 支持换行 | 是（MaxCells） | 是（Wraps） | 否 | — |

---

## 使用示例

### 背包格子（5×4 网格）

```lua
local localPlayer = game:GetService("Players").LocalPlayer
local world       = game:GetService("World")
local rootNode    = localPlayer.PlayerGui.EuiManager:GetRootNode()
local res         = localPlayer.PlayerGui.EuiManager:GetDeviceResolution()

local grid = world:CreateUnit("EUIGridLayout", {
    Parent                = rootNode,
    Position              = Vector2.New(res.x / 2, res.y / 2),
    Size                  = Vector2.New(520, 420),
    Name                  = "panel_背包",
    CellSize              = Vector2.New(88, 88),
    CellPadding           = Vector2.New(16, 16),
    FillDirectionMaxCells = 5,
    StartCorner           = Enums.EUIGridStartCorner.TopLeft,
})

-- ⚠️ 子节点 Size 会被 CellSize 强制覆盖为 (88, 88)
for i = 1, 20 do
    world:CreateUnit("EUIImage", {
        Parent = grid,
        Name   = "img_格子" .. i,
        Image  = "official://image/11017",
    })
end
```

### 竖向技能栏（先填列）

```lua
local skillBar = world:CreateUnit("EUIGridLayout", {
    Parent                = rootNode,
    Position              = Vector2.New(60, res.y / 2),
    Size                  = Vector2.New(80, 500),
    Name                  = "panel_技能栏",
    FillDirection         = Enums.EUIFillDirection.Vertical,
    CellSize              = Vector2.New(64, 64),
    CellPadding           = Vector2.New(0, 8),
    FillDirectionMaxCells = 6,
})

for i = 1, 6 do
    world:CreateUnit("EUIImage", {
        Parent = skillBar,
        Name   = "img_技能" .. i,
        Image  = "official://image/15001",
    })
end
```

### 按容器比例换算单元尺寸

```lua
-- 百分比字段不对外开放，按比例布局请自行换算成像素后赋给 CellSize / CellPadding
local GRID_SIZE = 400
local pctGrid = world:CreateUnit("EUIGridLayout", {
    Parent                = rootNode,
    Position              = Vector2.New(res.x / 2, res.y / 2),
    Size                  = Vector2.New(GRID_SIZE, GRID_SIZE),
    Name                  = "panel_宫格",
    CellSize              = Vector2.New(GRID_SIZE * 0.48, GRID_SIZE * 0.48),
    CellPadding           = Vector2.New(GRID_SIZE * 0.04, GRID_SIZE * 0.04),
    FillDirectionMaxCells = 2,
})

for i = 1, 4 do
    world:CreateUnit("EUIImage", {
        Parent = pctGrid,
        Name   = "img_功能" .. i,
        Image  = "official://image/11018",
    })
end
```

### AutomaticSize：网格自动扩高

```lua
local autoGrid = world:CreateUnit("EUIGridLayout", {
    Parent                = rootNode,
    Position              = Vector2.New(res.x / 2, 100),
    Size                  = Vector2.New(400, 0),     -- Height=0，由 AutomaticSize 自动撑开
    Name                  = "panel_自适应网格",
    CellSize              = Vector2.New(80, 80),
    CellPadding           = Vector2.New(10, 10),
    FillDirectionMaxCells = 4,
    AutomaticSize         = true,
})

for i = 1, 10 do
    world:CreateUnit("EUIImage", {
        Parent = autoGrid,
        Name   = "img_道具" .. i,
        Image  = "official://image/11017",
    })
end
-- autoGrid.Size.y 现在 ≈ ceil(10/4) × 80 + (ceil(10/4)-1) × 10 = 3×80 + 2×10 = 260
```

### StartCorner 右下角生长

```lua
local chatGrid = world:CreateUnit("EUIGridLayout", {
    Parent                = rootNode,
    Position              = Vector2.New(200, res.y - 20),
    Size                  = Vector2.New(360, 300),
    Name                  = "panel_聊天",
    FillDirectionMaxCells = 1,
    CellSize              = Vector2.New(360, 30),
    CellPadding           = Vector2.New(0, 4),
    StartCorner           = Enums.EUIGridStartCorner.BottomLeft,
    VerticalAlignment     = Enums.EUIVerticalAlignment.Bottom,
})

for i = 1, 5 do
    world:CreateUnit("EUITextLabel", {
        Parent = chatGrid,
        Name   = "label_消息" .. i,
        Text   = "玩家消息 " .. i,
    })
end
```

---

## ⚠️ 常见注意事项

- **强制覆盖子节点 Size**：GridLayout 是唯一会改写子节点 Size 的布局。给子节点设的任何 Size 值都会被 CellSize 覆盖
- **仅直接子节点参与布局**：孙子节点不受 GridLayout 影响
- **子节点 Size 变化不触发重排**：因为 Size 被强制覆盖，GridLayout 不监听子节点 Size。只监听 LayoutOrder / Name / Visible
- **按比例布局需手算**：单元尺寸/间距只有像素表达，按容器比例取值请换算后赋给 `CellSize` / `CellPadding`
- **自动重排**：布局属性（`FillDirection` / `CellSize` / `CellPadding` / `FillDirectionMaxCells` / `StartCorner` / `SortOrder` / `HorizontalAlignment` / `VerticalAlignment` / `AutomaticSize`）+ 自身 Size 变化 + 子节点增删 / LayoutOrder / Name / Visible 变化均自动触发
- **初始化补偿**：创建后约 3 帧补跑一次布局
- **Anchor 感知**：子节点位置的 Anchor 偏移由布局算法自动处理（`_set_child_topleft` 方法内部读取 child.Anchor 计算偏移）
