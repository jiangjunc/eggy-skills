# EUIListLayout API 参考

> **类型**：`ui.eui.node.EUIListLayout`
> **继承**：`ui.eui.node.EUILayout` → `ui.eui.node.EUINodeBase`
> **NODE_TYPE**：`100007`
>
> 严格对齐 Roblox `UIListLayout` 语义。沿主轴方向顺序堆叠子节点，只设置子节点的 Position，**不修改任何节点的 Size**。

---

## 创建方式

```lua
local list = game:GetService("World"):CreateUnit("EUIListLayout", {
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
| `FillDirection` | Int | `1`（Vertical） | `Horizontal=0`：水平排列。`Vertical=1`：垂直排列 |
| `AutoLayout` | Bool | true | `false` 时不自动重排，需手动调用 `ApplyLayout()` |
| `AutomaticSize` | Bool | false | 沿内容增长轴回写自身 Size。不换行：扩主轴（竖向扩 Height，横向扩 Width）。换行：扩交叉轴（竖向扩 Width，横向扩 Height）。开启后 Padding 百分比分量失效 |

### 排序与对齐

| 属性 | 类型 | 默认 | 说明 |
|------|------|------|------|
| `SortOrder` | Int | `0`（LayoutOrder） | `LayoutOrder=0`：按子节点 `LayoutOrder` 升序。`Name=1`：按 Name 字典序。相同值按插入顺序稳定排序 |
| `HorizontalAlignment` | Int | `0`（Left） | `Left=0` / `Center=1` / `Right=2` |
| `VerticalAlignment` | Int | `0`（Top） | `Top=0` / `Center=1` / `Bottom=2` |

### 间距

| 属性 | 类型 | 默认 | 说明 |
|------|------|------|------|
| `Padding` | Vector2 | (0, 0) | 像素间距。主轴方向：项间间距。交叉轴方向：换行时列/行间间距 |
| `PaddingXPercent` | Float | 0 | 水平间距百分比（0~1，相对容器宽） |
| `PaddingYPercent` | Float | 0 | 垂直间距百分比（0~1，相对容器高） |

> 有效间距 = 像素值 + 百分比 × 容器尺寸。`AutomaticSize` 开启后百分比分量失效。

### 换行

| 属性 | 类型 | 默认 | 说明 |
|------|------|------|------|
| `Wraps` | Bool | false | 主轴排不下时自动换行（Horizontal 模式下换到下一行，Vertical 模式下换到下一列） |

---

## 方法

### 布局方法

| 方法 | 参数 | 返回值 | 说明 |
|------|------|--------|------|
| `ApplyLayout()` | — | — | 手动触发一次完整布局计算 |

> ⚠️ 当前官方未公开 `Set*` / `Get*` 专属方法，属性一律**直读直写**：写用 `list.Padding = ...`、`list.FillDirection = ...`，读用 `local dir = list.FillDirection`。不要臆造 `SetPadding` / `GetFillDirection` 等调用。

---

## 布局算法细节

### 不换行模式（Wraps = false）

```
FillDirection=Vertical         FillDirection=Horizontal
┌─────────────────┐            ┌──────────────────────┐
│ [Item 1]        │            │ [Item 1] [Item 2] ...│
│ [Item 2]        │            └──────────────────────┘
│ [Item 3]        │             子节点从左到右一行排列
│ ...             │
└─────────────────┘
子节点从上到下堆叠
```

- 主轴：堆叠方向（Vertical=Y，Horizontal=X）
- 交叉轴：垂直于主轴的方向
- 自动监听子节点 Size / LayoutOrder / Name / Visible 变化并重排

### 换行模式（Wraps = true）

```
FillDirection=Vertical + Wraps    FillDirection=Horizontal + Wraps
┌──────────────────────────┐      ┌──────────────────────────┐
│ [1]  [4]  [7]            │      │ [1] [2] [3] [4]         │
│ [2]  [5]                 │      │ [5] [6] [7]             │
│ [3]  [6]                 │      └──────────────────────────┘
└──────────────────────────┘
竖向排列，超容器高后换列       横向排列，超容器宽后换行
```

- 换行条件：当前行/列加入下一个子节点后主轴总尺寸超过容器主轴尺寸
- 换行后各行的交叉轴对齐：换行模式下列/行间间距用 `Padding` 的交叉轴分量

### Alignment 对齐

- **HorizontalAlignment**：
  - Vertical 模式：在交叉轴（X）上对齐整列。`Left`=左边，`Center`=居中，`Right`=右边
  - Horizontal 模式：在主轴（X）上对齐整行（仅在不换行单行有效，Wraps 时每行独立主轴对齐）
- **VerticalAlignment**：
  - Vertical 模式：在主轴（Y）上对齐整体内容（仅在不换行单列有效）
  - Horizontal 模式：在交叉轴（Y）上对齐各行

---

## 使用示例

### 竖直菜单列表

```lua
local localPlayer = game:GetService("Players").LocalPlayer
local world       = game:GetService("World")
local rootNode    = localPlayer.PlayerGui.EuiManager:GetRootNode()
local res         = localPlayer.PlayerGui.EuiManager:GetDeviceResolution()

local list = world:CreateUnit("EUIListLayout", {
    Parent              = rootNode,
    Position            = Vector2.New(res.x / 2, res.y / 2),
    Size                = Vector2.New(300, 600),
    Name                = "panel_菜单",
    FillDirection       = 1, -- Vertical
    Padding             = Vector2.New(0, 12),
    HorizontalAlignment = 1, -- Center
})

for i = 1, 5 do
    world:CreateUnit("EUIButton", {
        Parent      = list,
        Name        = "btn_菜单项" .. i,
        Size        = Vector2.New(280, 80),
        LayoutOrder = i,
        NormalImage = "official://image/11001",
    })
end
```

### 水平按钮栏

```lua
local toolbar = world:CreateUnit("EUIListLayout", {
    Parent              = rootNode,
    Position            = Vector2.New(res.x / 2, 50),
    Size                = Vector2.New(600, 60),
    Name                = "panel_工具栏",
    FillDirection       = 0, -- Horizontal
    Padding             = Vector2.New(16, 0),
    HorizontalAlignment = 1, -- Center
})

for i = 1, 4 do
    world:CreateUnit("EUIButton", {
        Parent      = toolbar,
        Name        = "btn_工具" .. i,
        Size        = Vector2.New(100, 50),
        NormalImage = "official://image/11003",
    })
end
```

### 换行标签云

```lua
local tags = world:CreateUnit("EUIListLayout", {
    Parent        = rootNode,
    Position      = Vector2.New(100, res.y / 2),
    Size          = Vector2.New(400, 300),
    Name          = "panel_标签云",
    FillDirection = 0, -- Horizontal
    Padding       = Vector2.New(8, 8),
    Wraps         = true,
})

local tagNames = { "动作", "冒险", "解谜", "竞速", "生存", "RPG", "射击", "休闲" }
for i, name in ipairs(tagNames) do
    world:CreateUnit("EUIButton", {
        Parent      = tags,
        Name        = "btn_标签" .. i,
        Size        = Vector2.New(80, 36),
        NormalImage = "official://image/11002",
    })
end
```

### AutomaticSize：列表容器自动扩高

```lua
-- @api-type world World
local autoList = world:CreateUnit("EUIListLayout", {
    Parent        = rootNode,
    Position      = Vector2.New(res.x / 2, res.y / 2),
    Size          = Vector2.New(300, 0),       -- Height=0，由 AutomaticSize 自动撑开
    Name          = "panel_自适应列表",
    FillDirection = 1, -- Vertical
    Padding       = Vector2.New(0, 8),
    AutomaticSize = true,
})

for i = 1, 10 do
    world:CreateUnit("EUITextLabel", {
        Parent = autoList,
        Name   = "label_条目" .. i,
        Size   = Vector2.New(280, 40),
        Text   = "第 " .. i .. " 项",
    })
end
-- autoList.Size.y 现在 = 10 × 40 + 9 × 8 = 472
```

---

## ⚠️ 常见注意事项

- **不改 Size**：与 GridLayout 不同，ListLayout 只改子节点 Position。子节点必须自己设 Size
- **仅直接子节点参与布局**：孙子节点不受 ListLayout 影响
- **排列原点**：从容器左上角开始（内部已处理 Y-up 坐标系翻转）
- **自动重排**：子节点 Size / LayoutOrder / Name / Visible 变化时自动触发。`AutoLayout=false` 时需手动 `ApplyLayout()`
- **初始化补偿**：创建后约 3 帧补跑一次布局，覆盖初始化期间外部系统对 Position 的回写
- `Padding` 的交叉轴分量仅在 Wraps 换行模式下列/行间间距生效。不换行模式下交叉轴无间距
