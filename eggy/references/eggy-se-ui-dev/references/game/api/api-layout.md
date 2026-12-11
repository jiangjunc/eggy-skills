# EUILayout API 参考

> **类型**：`ui.eui.node.EUILayout`
> **继承**：`ui.eui.node.EUINodeBase`
>
> Layout 是最常用的**容器节点**，用于组织和排列其他 UI 元素。可作为弹窗背景、面板容器、分组容器使用。支持触摸拦截、裁切、动画等能力。

**目录**

- 创建方式
- 专属属性
- 使用示例
- 自动布局容器
- ⚠️ 常见注意事项

---

## 创建方式

```lua
local world = game:GetService("World")

-- 2D HUD
local layout = world:CreateUnit("EUILayout", {
    Parent   = parentNode,
    Position = Vector2.New(x, y),
    Size     = Vector2.New(w, h),
})

-- 3D 场景 UI
local layout = world:CreateUnit("EUILayout", {
    Parent   = sceneNode,
    Position = Vector2.New(x, y),
    Size     = Vector2.New(w, h),
})
```

---

## 专属属性

| 属性 | 类型 | 说明 |
|------|------|------|
| ClippingEnabled | boolean | 是否裁切超出边界的子节点 |

> 专属属性一律**直读直写**：写用 `layout.ClippingEnabled = true`；读用 `local on = layout.ClippingEnabled`。
>
> 继承自 EUINodeBase 的通用属性（Position、Size、Opacity、TouchEnabled 等）、事件及完整方法/动画列表见 `api-cheatsheet.md`「EUINodeBase 通用方法」。

---

## 使用示例

### 基础弹窗容器（居中）

```lua
local localPlayer = game:GetService("Players").LocalPlayer
local world       = game:GetService("World")
local rootNode    = localPlayer.PlayerGui.EuiManager:GetRootNode()
local res         = localPlayer.PlayerGui.EuiManager:GetDeviceResolution()

-- ⭐ 居中弹窗：Anchor 默认 (0.5, 0.5)，Position 给屏幕中心即可
local panel = world:CreateUnit("EUILayout", {
    Parent              = rootNode,
    Position            = Vector2.New(res.x / 2, res.y / 2),
    Size                = Vector2.New(600, 400),
    TouchEnabled        = true,
    SwallowTouchEnabled = true,  -- 防止点击穿透到下层
})
-- 💡 如需带背景色/背景图的容器，推荐直接用 EUIImage 代替 Layout（Image 同样可作父节点、支持 TouchEnabled，子节点创建时传 Parent = img；但没有 ClippingEnabled）
```

### 裁切容器（内容超出自动裁切）

```lua
local scrollArea = world:CreateUnit("EUILayout", {
    Parent          = rootNode,
    Position        = Vector2.New(100, 100),
    Size            = Vector2.New(400, 300),
    ClippingEnabled = true,
})
```

### 动画弹出效果（Tween）

```lua
-- 客户端运行，panel 已挂载
local tweenService = game:GetService("TweenService")
local expandedSize = panel.Size
local collapsedSize = Vector2.New(expandedSize.x * 0.5, expandedSize.y * 0.5)
local activeTween

local function cancelPanelTween()
    local previous = activeTween
    activeTween = nil
    if previous then
        previous:Cancel()
    end
end

local function removePanel()
    cancelPanelTween()
    panel:RemoveFromParent()
end

local function playPanelTween(info, goals, onCompleted)
    local tween = tweenService:Create(panel, info, goals)
    if not tween then
        panel.Size = goals.Size
        panel.Opacity = goals.Opacity
        if onCompleted then
            onCompleted()
        end
        return
    end

    activeTween = tween
    tween.Completed:Connect(function(state)
        if activeTween == tween then
            activeTween = nil
            if state == Enums.TweenPlayState.Completed and onCompleted then
                onCompleted()
            end
        end
    end)
    tween:Play()
end

local function showPanel()
    cancelPanelTween()
    panel.Size = collapsedSize
    panel.Opacity = 0.0
    panel.Visible = true

    local info = TweenInfo.New(0.3, Enums.EasingStyle.Quad, Enums.EasingDirection.Out)
    playPanelTween(info, { Size = expandedSize, Opacity = 1.0 })
end

local function closePanel()
    cancelPanelTween()

    local info = TweenInfo.New(0.2, Enums.EasingStyle.Quad, Enums.EasingDirection.In)
    playPanelTween(info, { Size = collapsedSize, Opacity = 0.0 }, removePanel)
end

-- 打开时调用 showPanel()，关闭按钮回调调用 closePanel()。
-- 销毁模块或提前移除面板时调用 removePanel()。
```

### 嵌套布局（父子层级）

```lua
local outer = world:CreateUnit("EUILayout", {
    Parent   = rootNode,
    Position = Vector2.New(200, 200),
    Size     = Vector2.New(500, 400),
})

-- 内层子面板（Position 相对于 outer 左下角原点）
-- ⚠️ Position=(0,0) 表示内层中心在 outer 左下角，不是居中！
-- 居中应使用 Position=(250, 200) 即 outer 尺寸的一半
local inner = world:CreateUnit("EUILayout", {
    Parent      = outer,
    Position    = Vector2.New(250, 200),  -- 居中于 outer (500/2, 400/2)
    Size        = Vector2.New(480, 380),
    LocalZOrder = 1,
})

-- 移除内层
inner:RemoveFromParent()
```

---

## 自动布局容器

> `EUILayout` 是**纯容器**，不做任何自动布局。如需自动排列子节点，请使用以下三种 Layout：

| 类型 | 文档 | 行为 | 改子节点 Size？ | 适用场景 |
|------|------|------|:---:|------|
| `EUIListLayout` | [api-list-layout.md](./api-list-layout.md) | 沿主轴顺序堆叠直接子节点 | 否 | 竖直/水平列表、菜单项、标签栏、换行标签云 |
| `EUIGridLayout` | [api-grid-layout.md](./api-grid-layout.md) | 网格摆放，等大单元格 | **是**（CellSize 强制覆盖） | 背包格子、技能栏、宫格 |
| `EUITableLayout` | [api-table-layout.md](./api-table-layout.md) | 两级表格：行/列→单元格，按列/行对齐 | 否 | 属性表、排行榜、不规则表格 |

> ⚠️ **关键速记**：Grid 改 Size，List / Table 不改 Size。Table 是两层结构，其他是单层。
> ⚠️ **重排是延迟的**：容器创建后约 3 帧才补跑一次布局；动态增删子节点会触发重排，但不要在同一帧读取子节点的最终 Position。
> ⚠️ 三者的尺寸 / 间距**只有像素表达**，按容器比例布局须自行换算后赋值。

**三者的属性、方法与示例一律见各自文档，本篇不重复列举** —— 同一批属性写两处必然漂移，选型看上表、细节进对应文档。

---

## ⚠️ 常见注意事项
- **弹窗容器务必开启 `SwallowTouchEnabled = true`**，否则点击弹窗内部会穿透触发下层节点。
- **`ClippingEnabled`** 用于实现滚动区域、遮罩等效果，裁切超出 Layout 边界的子节点内容。
- Layout 本身没有背景图，如需背景请在其内部添加 `EUIImage` 节点作为背景。**Layout 没有 `BackgroundColor` 属性**，不要使用。
