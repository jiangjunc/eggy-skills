# EUILayout API 参考

> **类型**：`ui.eui.node.EUILayout`
> **继承**：`ui.eui.node.EUINodeBase`
>
> Layout 是最常用的**容器节点**，用于组织和排列其他 UI 元素。可作为弹窗背景、面板容器、分组容器使用。支持触摸拦截、裁切、动画等能力。

---

## 创建方式

```lua
local layout = game:GetService("World"):CreateUnit("EUILayout", { Parent = parent })
```

---

## 专属属性

| 属性 | 类型 | 说明 |
|------|------|------|
| ClippingEnabled | boolean | 是否裁切超出边界的子节点 |

> 继承自 EUINodeBase 的通用属性（Position、Size、Opacity、TouchEnabled 等）及完整方法/动画列表见 `api-cheatsheet.md`「EUINodeBase 通用方法」。

## 专属方法

当前官方类型页面没有公开 EUILayout 专属函数；使用 `layout.ClippingEnabled` 属性读写裁切状态。

## 使用示例

### 基础弹窗容器（居中）

```lua
local localPlayer = game:GetService("Players").LocalPlayer
local euiManager  = localPlayer.PlayerGui.EuiManager
local rootNode    = euiManager:GetRootNode()
local res         = euiManager:GetDeviceResolution()

-- ⭐ 居中弹窗：Anchor 默认 (0.5, 0.5)，Position 给屏幕中心即可
local panel = game:GetService("World"):CreateUnit("EUILayout", { Parent = rootNode,
    Position            = Vector2.New(res.x / 2, res.y / 2),
    Size                = Vector2.New(600, 400),
    TouchEnabled        = true,
    SwallowTouchEnabled = true,  -- 防止点击穿透到下层
})
-- 💡 如需带背景色/背景图的容器，推荐直接用 EUIImage 代替 Layout（Image 同样支持 AddChild、TouchEnabled 等容器能力）
```

### 裁切容器（内容超出自动裁切）

```lua
local scrollArea = game:GetService("World"):CreateUnit("EUILayout", { Parent = rootNode,
    Position        = Vector2.New(100, 100),
    Size            = Vector2.New(400, 300),
    ClippingEnabled = true,
})
```

### 动画弹出效果（Tween）

```lua
-- 弹出 + 淡入（起始值自动取当前快照，无需 Set*）
-- 先把面板设为初始小尺寸 + 全透明，再 Tween 到目标
panel.Size = Vector2.New(targetW * 0.5, targetH * 0.5)
panel.Opacity = 0
panel:TweenSize(Vector2.New(targetW, targetH), nil, nil, 0.3)
panel:TweenOpacity(1, nil, nil, 0.3)

-- 关闭时缩小 + 淡出，淡出完成后销毁
panel:TweenSize(Vector2.New(targetW * 0.5, targetH * 0.5), nil, nil, 0.2)
panel:TweenOpacity(0, nil, nil, 0.2, false, function()
    panel:RemoveFromParent()
end)
```

> ⚠️ 无 `TweenScale`，缩放感弹出用 `TweenSize` 模拟。瞬时缩放直接写 `panel.Scale`。

### 嵌套布局（父子层级）

```lua
-- 外层容器
local outer = game:GetService("World"):CreateUnit("EUILayout", { Parent = rootNode,
    Position = Vector2.New(200, 200),
    Size     = Vector2.New(500, 400),
})

-- 内层子面板（Position 相对于 outer 左下角原点）
-- ⚠️ Position=(0,0) 表示内层中心在 outer 左下角，不是居中！
-- 居中应使用 Position=(250, 200) 即 outer 尺寸的一半
local inner = game:GetService("World"):CreateUnit("EUILayout", { Parent = outer,
    Position     = Vector2.New(250, 200),  -- 居中于 outer (500/2, 400/2)
    Size         = Vector2.New(480, 380),
    LocalZOrder  = 1,
})

-- 移除内层
inner:RemoveFromParent()
```

---

## 自动布局容器（Auto-Layout）

> 严格对齐 Roblox `UIListLayout` / `UIGridLayout` / `UITableLayout` 语义。挂上去后，**子节点的 Position（Grid 还含 Size）由容器自动计算**，无需手动摆位。
> 这几类统一用 `World:CreateUnit`：
> ```lua
> World:CreateUnit("EUIListLayout", { Parent = parent, Position = position, Size = size })
> World:CreateUnit("EUIGridLayout", { Parent = parent, Position = position, Size = size })
> World:CreateUnit("EUITableLayout", { Parent = parent, Position = position, Size = size })
> ```
> 排列从容器**左上角**原点开始（内部已处理 Y-up 翻转），与子节点手动定位的左下角原点不同。
> 完整 API 参考：`api-list-layout.md` / `api-grid-layout.md` / `api-table-layout.md`。

### 四种容器对比

| 容器 | 行为 | 改 Size？ | 适用 |
|------|------|:---:|------|
| `EUILayout` | **纯容器，不做任何布局**，子节点全靠手动给 Position | 否 | 弹窗背景、分组、裁切区 |
| `EUIListLayout` | 沿主轴顺序堆叠**直接子节点** | 否 | 竖直/水平列表、菜单项、标签栏 |
| `EUIGridLayout` | 网格摆放，等大单元格 | **是**（CellSize 强制覆盖子节点） | 背包格子、技能栏、九宫格 |
| `EUITableLayout` | **两级表格**：直接子=行/列容器，孙=单元格，按列/行对齐 | 否 | 属性表、排行榜、不规则表格 |

### 共用属性（List + Grid）

| 属性 | 类型 | 默认 | 枚举 |
|------|------|------|------|
| `AutoLayout` | Bool | true | 关闭则不自动重排 |
| `FillDirection` | Int | — | 公开 API 使用整数：`Horizontal=0` / `Vertical=1`（List 默认 Vertical，Grid 默认 Horizontal） |
| `SortOrder` | Int | LayoutOrder | `Enums.SortOrder`：`LayoutOrder=0`（按子节点 `LayoutOrder` 升序）/ `Name=1`（按 Name 字典序）；相同值按插入顺序稳定排序 |
| `HorizontalAlignment` | Int | Left(0) | `Left=0` / `Center=1` / `Right=2` |
| `VerticalAlignment` | Int | Top(0) | `Top=0` / `Center=1` / `Bottom=2` |
| `AutomaticSize` | Int | — | 自动尺寸策略；枚举值以当前官方 API 为准 |

> 子项排序通过 `child.LayoutOrder = n` 控制（`SortOrder=LayoutOrder` 时，n 越小越靠前）。

### EUIListLayout 专属属性

| 属性 | 类型 | 默认 | 说明 |
|------|------|------|------|
| `Padding` | Vector2 | (0,0) | 子项像素间距（主轴 / 交叉轴） |
| `Wraps` | Bool | false | 主轴排不下时自动换行/列 |

### EUIGridLayout 专属属性

| 属性 | 类型 | 默认 | 说明 |
|------|------|------|------|
| `CellSize` | Vector2 | (100,100) | 单元尺寸（像素，**强制覆盖**子节点 Size） |
| `CellPadding` | Vector2 | (0,0) | 单元间距（像素） |
| `FillDirectionMaxCells` | Int | 0 | 主轴每行/列最大单元数（0=按容器尺寸自动推断） |
| `StartCorner` | Int | TopLeft(0) | 公开 API 使用整数：`TopLeft=0` / `TopRight=1` / `BottomLeft=2` / `BottomRight=3` |

> 属性直接读写，例如 `list.Padding = ...`、`grid.CellSize = ...`、`grid.StartCorner = ...`。

### EUITableLayout 专属属性

> **两级层级**：TableLayout（表）→ 直接子（行 or 列容器）→ 孙节点（单元格）。
> 表只负责把行/列容器堆叠、把单元格按列对齐；行/列容器和单元格都要你**自己创建并设好 Size**（表只改 Position，**永不改任何节点 Size**）。

| 属性 | 类型 | 默认 | 说明 |
|------|------|------|------|
| `MajorAxis` | Int | RowMajor(0) | `Enums.TableMajorAxis`：`RowMajor=0`（直接子=行，行内子=单元格）/ `ColumnMajor=1`（直接子=列，列内子=单元格） |
| `AutoLayout` | Bool | true | 关闭则不自动重排 |
| `FillEmptySpaceColumns` | Bool | false | 列均分容器剩余宽度 |
| `FillEmptySpaceRows` | Bool | false | 行均分容器剩余高度 |
| `Padding` | Vector2 | (0,0) | 单元间距（像素） |
| `AutomaticSize` | Int | — | 自动尺寸策略；枚举值以当前官方 API 为准 |

> `table:ApplyLayout()` 是当前官方公开的唯一专属函数，可手动同步触发一次完整布局（运行期增删/改属性已自动重排，一般无需手动调）。
> ⚠️ **无 SortOrder / Alignment**：行列顺序就是子节点的**插入顺序**，没有按 LayoutOrder/Name 排序的能力。


### 示例：竖直列表

```lua
-- @api-type euiManager EUIManager
local res = euiManager:GetDeviceResolution()
local list = game:GetService("World"):CreateUnit("EUIListLayout", {
        Parent        = rootNode,
        Position      = Vector2.New(res.x / 2, res.y / 2),
        Size          = Vector2.New(300, 600),
        Name          = "panel_菜单",
        FillDirection = 1, -- Vertical
        Padding       = Vector2.New(0, 12),     -- 项间垂直留 12px
        HorizontalAlignment = 1,                  -- Center
})

-- 子项自动从上往下堆叠；用 LayoutOrder 控制顺序
for i = 1, 5 do
    local item = game:GetService("World"):CreateUnit("EUIButton", { Parent = list,
        Name        = "btn_菜单项" .. i,
        Size        = Vector2.New(280, 80),
        NormalImage = "official://image/11001",
    })
    item.LayoutOrder = i   -- 越小越靠前
end
```

### 示例：背包网格

```lua
local grid = game:GetService("World"):CreateUnit("EUIGridLayout", {
        Parent                = rootNode,
        Position              = Vector2.New(res.x / 2, res.y / 2),
        Size                  = Vector2.New(520, 520),
        Name                  = "panel_背包",
        CellSize              = Vector2.New(100, 100),  -- 每格 100x100（覆盖子节点 Size）
        CellPadding           = Vector2.New(20, 20),
        FillDirectionMaxCells = 4,                        -- 每行 4 格
        StartCorner           = 0, -- TopLeft
})

for i = 1, 12 do
    -- 子节点 Size 会被 CellSize 强制改写，无需自己算位置
    game:GetService("World"):CreateUnit("EUIImage", { Parent = grid, Name = "img_格子" .. i, Image = "official://image/11017" })
end
```

### 示例：属性表（TableLayout，行主序）

```lua
-- 表本身：直接子是「行」，每行内再放「单元格」
local tbl = game:GetService("World"):CreateUnit("EUITableLayout", {
        Parent    = rootNode,
        Position  = Vector2.New(res.x / 2, res.y / 2),
        Size      = Vector2.New(400, 300),
        Name      = "panel_属性表",
        MajorAxis = Enums.TableMajorAxis.RowMajor,  -- 直接子=行
        Padding   = Vector2.New(8, 8),
})

local data = { { "攻击", "120" }, { "防御", "85" }, { "速度", "200" } }
for _, rowData in ipairs(data) do
    -- 行容器（自己创建、自己给 Size；表不会改它的 Size）
    local row = game:GetService("World"):CreateUnit("EUILayout", { Parent = tbl, Size = Vector2.New(400, 60) })
    for _, text in ipairs(rowData) do
        -- 单元格（孙节点，自己给 Size）
        game:GetService("World"):CreateUnit("EUITextLabel", { Parent = row, Size = Vector2.New(180, 60), Text = text })
    end
end
-- 列对齐由表自动完成；如需立即生效可手动 tbl:ApplyLayout()
```

> ⚠️ **重排是延迟的**：容器创建后约 3 帧才补跑一次布局；动态增删子节点会触发重排，但不要在同一帧读取子节点的最终 Position。
> ⚠️ Grid 会**改写子节点 Size**，给 Grid 子节点设 Size 无效；List / Table **不改 Size**，子节点（Table 还含行/列容器）需自带 Size。
> ⚠️ Table 是**两级结构**：直接挂单元格到表上会被当成"行/列容器"，必须 表→行/列→单元格 三层。

---

## ⚠️ 常见注意事项

- **弹窗容器务必开启 `SwallowTouchEnabled = true`**，否则点击弹窗内部会穿透触发下层节点。
- **`ClippingEnabled`** 用于实现滚动区域、遮罩等效果，裁切超出 Layout 边界的子节点内容。
- Layout 本身没有背景图，如需背景请在其内部添加 `EUIImage` 节点作为背景。**Layout 没有 `BackgroundColor` 属性**，不要使用。
- 动画方法（`AddXxxAnim`）会**立即播放**，调用时机需配合显示逻辑（如 `Show()` 后再调用）。
