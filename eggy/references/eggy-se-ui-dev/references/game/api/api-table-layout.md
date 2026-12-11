# EUITableLayout API 参考

> **类型**：`ui.eui.node.EUITableLayout`
> **继承**：`ui.eui.node.EUINodeBase`。不继承 `EUILayout`，没有 `ClippingEnabled`；需要裁切时放进开启裁切的 `EUILayout` 内
> **NODE_TYPE**：`100006`
>
> 严格对齐 Roblox `UITableLayout` 语义的**两级表格布局**。算法只设置子/孙节点的 Position，**永远不修改任何节点的 Size**。

**目录**

- 两级结构：表 → 行/列 → 单元格
- 创建方式
- 属性
- 方法
- 布局算法细节
- 使用示例
- ⚠️ 常见注意事项

---

## 两级结构：表 → 行/列 → 单元格

```
EUITableLayout (表)
  ├── Row1 / Col1 (直接子 — 行容器或列容器)
  │     ├── Cell1  (孙节点 — 单元格)
  │     └── Cell2
  ├── Row2 / Col2
  │     ├── Cell1
  │     └── Cell2
  ...
```

- **直接子** = 行容器（RowMajor）或列容器（ColumnMajor）
- **孙子节点** = 单元格（Cell）
- 行/列容器和单元格都**必须自己创建并设好 Size**，表只改 Position
- **禁止**将单元格直接挂到 TableLayout 上（会被当成行/列容器导致布局混乱）

---

## 创建方式

```lua
local world = game:GetService("World")
local tbl = world:CreateUnit("EUITableLayout", {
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
| `MajorAxis` | EUITableMajorAxis | `Enums.EUITableMajorAxis.RowMajor` | `RowMajor`：直接子=行，子节点=单元格。`ColumnMajor`：直接子=列，子节点=单元格 |
| `AutoLayout` | Bool | true | `false` 时不自动重排，需手动调用 `ApplyLayout()` |
| `FillEmptySpaceColumns` | Bool | false | 列均分容器剩余宽度 |
| `FillEmptySpaceRows` | Bool | false | 行均分容器剩余高度 |
| `Padding` | Vector2 | (0, 0) | 像素间距 `(水平, 垂直)` |
| `AutomaticSize` | Bool | false | 沿堆叠方向自动扩容回写自身 Size（RowMajor 扩 Height，ColumnMajor 扩 Width） |

> 间距只有像素一种表达方式。要按容器比例给间距，请自行换算后赋给 `Padding`。
> ⚠️ **无 `SortOrder` / `Alignment`**：行列顺序 = 子节点插入顺序，无法按 `LayoutOrder` 或 `Name` 排序。
>
> 布局属性一律**直读直写**：写用 `tbl.MajorAxis = Enums.EUITableMajorAxis.ColumnMajor`、`tbl.Padding = Vector2.New(8, 8)`、`tbl.FillEmptySpaceColumns = true`；读用 `local axis = tbl.MajorAxis`。
>
> 通用属性、事件与通用方法继承自 `EUINodeBase`，见 `api-cheatsheet.md`。

### 主序枚举（EUITableMajorAxis）

> `MajorAxis` 的取值。赋值用 `Enums.EUITableMajorAxis.<名称>`，不写裸数值。

| 值 | 名称 | 描述 |
|----|------|------|
| 0 | RowMajor | 行主序 |
| 1 | ColumnMajor | 列主序 |

---

## 方法

### 布局方法

| 方法 | 参数 | 返回值 | 说明 |
|------|------|--------|------|
| `ApplyLayout()` | — | — | 手动触发一次完整布局。运行期增删子节点 / 改属性已自动重排，一般无需手动调用 |

---

## 布局算法细节

### RowMajor（默认）

- 直接子 = 行容器，从上到下堆叠
- 每列宽度 = 该列所有单元格中 `Size.x` 的最大值
- 每行高度 = 该行所有单元格中 `Size.y` 的最大值（无单元格时取行容器自身高度）
- 从 (0, 0) 左上角开始排列

### ColumnMajor

- 直接子 = 列容器，从左到右堆叠
- 每行高度 = 该行所有单元格中 `Size.y` 的最大值
- 每列宽度 = 该列所有单元格中 `Size.x` 的最大值（无单元格时取列容器自身宽度）

### 排序

- **无 SortOrder 属性**。行列顺序 = 子节点插入顺序，单元格顺序 = 加入行/列容器的顺序
- 所有不会被 `LayoutOrder` 或 `Name` 影响

---

## 使用示例

### RowMajor：属性表

```lua
local localPlayer = game:GetService("Players").LocalPlayer
local world       = game:GetService("World")
local rootNode    = localPlayer.PlayerGui.EuiManager:GetRootNode()
local res         = localPlayer.PlayerGui.EuiManager:GetDeviceResolution()

local tbl = world:CreateUnit("EUITableLayout", {
    Parent    = rootNode,
    Position  = Vector2.New(res.x / 2, res.y / 2),
    Size      = Vector2.New(400, 300),
    Name      = "panel_属性表",
    MajorAxis = Enums.EUITableMajorAxis.RowMajor,
    Padding   = Vector2.New(8, 8),
})

local data = {
    { label = "攻击", value = "120" },
    { label = "防御", value = "85"  },
    { label = "速度", value = "200" },
}

for _, rowData in ipairs(data) do
    local row = world:CreateUnit("EUILayout", {
        Parent = tbl,
        Size   = Vector2.New(400, 50),
    })
    world:CreateUnit("EUITextLabel", {
        Parent = row,
        Name   = "label_属性名",
        Size   = Vector2.New(180, 50),
        Text   = rowData.label,
    })
    world:CreateUnit("EUITextLabel", {
        Parent = row,
        Name   = "label_属性值",
        Size   = Vector2.New(180, 50),
        Text   = rowData.value,
    })
end
```

### ColumnMajor：竖向卡片列表

```lua
local tbl = world:CreateUnit("EUITableLayout", {
    Parent    = rootNode,
    Position  = Vector2.New(200, res.y / 2),
    Size      = Vector2.New(600, 500),
    Name      = "panel_卡片列表",
    MajorAxis = Enums.EUITableMajorAxis.ColumnMajor,
    Padding   = Vector2.New(16, 12),
})

for i = 1, 4 do
    local col = world:CreateUnit("EUILayout", {
        Parent = tbl,
        Size   = Vector2.New(130, 500),
    })
    for j = 1, 3 do
        world:CreateUnit("EUIImage", {
            Parent = col,
            Name   = "img_卡片" .. i .. "_" .. j,
            Size   = Vector2.New(130, 80),
            Image  = "official://image/11017",
        })
    end
end
```

### 均分列宽

```lua
local tbl = world:CreateUnit("EUITableLayout", {
    Parent                   = rootNode,
    Position                 = Vector2.New(res.x / 2, res.y / 2),
    Size                     = Vector2.New(600, 300),
    Name                     = "panel_均分",
    MajorAxis                = Enums.EUITableMajorAxis.RowMajor,
    FillEmptySpaceColumns    = true,
    Padding                  = Vector2.New(12, 8),
})
```

---

## ⚠️ 常见注意事项

- **结构约束**：Table + Row/Col + Cell 三层，不可跳过中间层直接将 Cell 挂到 Table 上
- **不改 Size**：与 GridLayout 不同，TableLayout 只改 Position。行/列容器和单元格的 Size 必须自己设定
- **无 SortOrder**：子节点插入顺序 = 布局顺序，无法通过 LayoutOrder 或 Name 排序
- **初始化补偿**：创建后约 3 帧补跑一次布局，动态增删子节点自动重排
- **父坐标系转换**：单元格的 Position 计算涉及从 TableLayout 坐标系到行/列容器本地坐标系的转换，布局算法自动处理
