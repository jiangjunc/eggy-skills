# EUIGridLayout API 参考

> **类型**：`ui.eui.node.EUIGridLayout`
> **继承**：`ui.eui.node.EUILayout` → `ui.eui.node.EUINodeBase`
> **NODE_TYPE**：`100008`
>
> 严格对齐 Roblox `UIGridLayout` 语义。**唯一破例修改子节点 Size 的布局**：算法同时设置直接子节点的 Position 和 Size（CellSize 强制覆盖）。沿 FillDirection 方向依次摆放，等大单元格网格。

---

## 创建方式

```lua
local grid = game:GetService("World"):CreateUnit("EUIGridLayout", {
    Parent   = parentNode,
    Position = Vector2.New(x, y),
    Size     = Vector2.New(w, h),
    -- nodeInfo 属性见下方
})
```

---

## 属性

### 核心属性

| 属性 | 类型 | 默认 | 说明 |
|------|------|------|------|
| `FillDirection` | Int | `0`（Horizontal） | `Horizontal=0`：先填行（左→右），写满后到下一行。`Vertical=1`：先填列（上→下），写满后到下一列 |
| `AutoLayout` | Bool | true | `false` 时不自动重排，需手动调用 `ApplyLayout()` |
| `AutomaticSize` | Bool | false | 沿换行方向回写自身 Size。Horizontal 模式扩 Height，Vertical 模式扩 Width。开启后百分比分量失效 |

### 单元尺寸（CellSize）— ⚠️ 强制覆盖子节点 Size

| 属性 | 类型 | 默认 | 说明 |
|------|------|------|------|
| `CellSize` | Vector2 | (100, 100) | 单元尺寸（像素）。**所有直接子节点的 Size 被强制设为这个值** |
| `CellSizeXPercent` | Float | 0 | 单元宽度百分比（0~1，相对容器宽）。`AutomaticSize` 开启后失效 |
| `CellSizeYPercent` | Float | 0 | 单元高度百分比（0~1，相对容器高）。`AutomaticSize` 开启后失效 |

> 有效 CellSize = 像素值 + 百分比 × 容器尺寸。`AutomaticSize` 开启后百分比分量失效。

### 单元间距（CellPadding）

| 属性 | 类型 | 默认 | 说明 |
|------|------|------|------|
| `CellPadding` | Vector2 | (0, 0) | 单元间距（像素） |
| `CellPaddingXPercent` | Float | 0 | 水平间距百分比（0~1） |
| `CellPaddingYPercent` | Float | 0 | 垂直间距百分比（0~1） |

> 有效 CellPadding = 像素值 + 百分比 × 容器尺寸。

### 主轴与排列

| 属性 | 类型 | 默认 | 说明 |
|------|------|------|------|
| `FillDirectionMaxCells` | Int | 0 | 主轴每行/列最大单元数。0 = 按容器尺寸自动推断（`floor((容器主轴 + Padding) / (CellSize主轴 + Padding))`，至少为 1） |
| `StartCorner` | Int | `0`（TopLeft） | `TopLeft=0` / `TopRight=1` / `BottomLeft=2` / `BottomRight=3`。仅影响子节点在网格中的格子位置，不改变像素坐标系 |
| `SortOrder` | Int | `0`（LayoutOrder） | `LayoutOrder=0`：按子节点 `LayoutOrder` 升序。`Name=1`：按 Name 字典序。相同值按插入顺序稳定排序 |
| `HorizontalAlignment` | Int | `0`（Left） | 整体在容器内水平对齐。`Left=0` / `Center=1` / `Right=2` |
| `VerticalAlignment` | Int | `0`（Top） | 整体在容器内垂直对齐。`Top=0` / `Center=1` / `Bottom=2` |

---

## 方法

### 布局方法

| 方法 | 参数 | 返回值 | 说明 |
|------|------|--------|------|
| `ApplyLayout()` | — | — | 手动触发一次完整布局计算 |

> ⚠️ 当前官方未公开 `Set*` / `Get*` 专属方法，属性一律**直读直写**：写用 `grid.CellSize = ...`、`grid.StartCorner = ...`，读用 `local cs = grid.CellSize`。不要臆造 `SetCellSize` / `GetCellSize` 等调用。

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
StartCorner.TopLeft (0)     StartCorner.TopRight (1)
┌──────────────────┐        ┌──────────────────┐
│ [1] [2] [3]      │        │ [3] [2] [1]      │
│ [4] [5]          │        │ [5] [4]          │
└──────────────────┘        └──────────────────┘

StartCorner.BottomLeft (2)   StartCorner.BottomRight (3)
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
    StartCorner           = 0, -- TopLeft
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
    FillDirection         = 1, -- Vertical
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

### 百分比单元尺寸

```lua
local pctGrid = world:CreateUnit("EUIGridLayout", {
    Parent                = rootNode,
    Position              = Vector2.New(res.x / 2, res.y / 2),
    Size                  = Vector2.New(400, 400),
    Name                  = "panel_宫格",
    CellSizeXPercent      = 0.48,
    CellSizeYPercent      = 0.48,
    CellPaddingXPercent   = 0.04,
    CellPaddingYPercent   = 0.04,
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
-- @api-type world World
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
-- @api-type world World
local chatGrid = world:CreateUnit("EUIGridLayout", {
    Parent                = rootNode,
    Position              = Vector2.New(200, res.y - 20),
    Size                  = Vector2.New(360, 300),
    Name                  = "panel_聊天",
    FillDirectionMaxCells = 1,
    CellSize              = Vector2.New(360, 30),
    CellPadding           = Vector2.New(0, 4),
    StartCorner           = 2, -- BottomLeft
    VerticalAlignment     = 2, -- Bottom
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
- **百分比与 AutomaticSize 互斥**：`AutomaticSize=true` 时 `CellSizeXPercent` / `CellSizeYPercent` / `CellPaddingXPercent` / `CellPaddingYPercent` 均失效，仅像素值生效
- **自动重排**：13 个布局参数 + 自身 Size 变化 + 子节点增删 / LayoutOrder / Name / Visible 变化均自动触发
- **初始化补偿**：创建后约 3 帧补跑一次布局
- **Anchor 感知**：子节点位置的 Anchor 偏移由布局算法自动处理（`_set_child_topleft` 方法内部读取 child.Anchor 计算偏移）
