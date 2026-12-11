# EUIListView API 参考

> `ui.eui.node.EUIListView` 继承自 `EUINodeBase`。
> ```lua
> world:CreateUnit("EUIListView", {Parent=..., ...})
> ```

**目录**

- 专属属性
- 对齐方式枚举（EUIListviewGravity）
- 滚动方向枚举（EUIScrollDirection）
- 专属方法（滚动控制）
- 使用示例
- ⚠️ 注意事项

## 专属属性

| 属性 | 类型 | 说明 |
|------|------|------|
| BackgroundImage | String | 背景图资产 URI `"official://image/{ID}"` |
| BackgroundOpacity | Float | 背景透明度 |
| ScrollDirection | EUIScrollDirection | 滚动方向（取值见下方「滚动方向枚举」） |
| ListviewGravity | EUIListviewGravity | 对齐方式（取值见下方「对齐方式枚举」） |
| ItemsMargin | Int | 列表项之间的间距 |
| BounceEnabled | Bool | 开启回弹效果 |
| ClippingEnabled | Bool | 开启裁切（超出区域不可见） |
| ScrollEnabled | Bool | 是否允许玩家拖拽滚动（默认 true，设 false 禁用滚动手势但保留编程滚动） |

## 对齐方式枚举（EUIListviewGravity）

> `ListviewGravity` 的取值。赋值用 `Enums.EUIListviewGravity.<名称>`，不写裸数值。

| 值 | 名称 | 描述 |
|----|------|------|
| 0 | Left | 左对齐 |
| 1 | Right | 右对齐 |
| 2 | HorizontalCenter | 水平居中 |
| 3 | Top | 上对齐 |
| 4 | Bottom | 下对齐 |
| 5 | VerticalCenter | 垂直居中 |

## 滚动方向枚举（EUIScrollDirection）

> `ScrollDirection` 的取值。赋值用 `Enums.EUIScrollDirection.<名称>`，不写裸数值。

| 值 | 名称 | 描述 |
|----|------|------|
| 1 | Vertical | 垂直滚动 |
| 2 | Horizontal | 水平滚动 |

> 专属属性一律**直读直写**：写用 `list.BackgroundImage = "official://image/{ID}"`、`list.ScrollEnabled = false`、`list.ItemsMargin = 10`；读用 `local m = list.ItemsMargin`、`local dir = list.ScrollDirection`。
>
> 继承自 EUINodeBase 的通用属性（Position、Size、Opacity、TouchEnabled 等）、事件和动画方法见 `api-cheatsheet.md`「EUINodeBase 通用方法」；列表项自身的点击由各 item 节点的 `OnClicked` 处理。

## 专属方法（滚动控制）

| 方法 | 参数 | 返回值 | 说明 |
|------|------|--------|------|
| ScrollToPercent(percent, time, attenuated) | Float, Float, Bool | — | 编程滚动到百分比位置（**percent 取 0~100**，源码内部 clamp 到该区间；time 滚动时长秒，`<=0` 立即跳转；attenuated 是否衰减减速。三个参数都要显式传） |
| ScrollToItem(itemIndex, time) | Int, Float | — | 编程滚动使指定序号的列表项可见（itemIndex 从 0 起，time 滚动时长秒） |
| GetScrollPercent() | — | Float | 读取当前滚动百分比（**0~100**，按当前 `ScrollDirection` 方向计算） |

## 使用示例

### 垂直滚动列表

```lua
local localPlayer = game:GetService("Players").LocalPlayer
local world       = game:GetService("World")
local rootNode    = localPlayer.PlayerGui.EuiManager:GetRootNode()

-- 创建垂直滚动列表
local listView = world:CreateUnit("EUIListView", {
    Parent            = rootNode,
    Position          = Vector2.New(100, 100),
    Size              = Vector2.New(400, 500),
    ScrollDirection   = Enums.EUIScrollDirection.Vertical,
    ListviewGravity   = Enums.EUIListviewGravity.Left,
    ItemsMargin       = 10,
    BounceEnabled     = true,
    ClippingEnabled   = true,
    BackgroundImage   = "official://image/30001",
    BackgroundOpacity = 0.8,
})

-- 往列表中添加项
for i = 1, 20 do
    local item = world:CreateUnit("EUIImage", {
        Parent   = listView,
        Image    = "official://image/30002",
        Position = Vector2.New(0, 0),
        Size     = Vector2.New(380, 80),
    })

    local label = world:CreateUnit("EUITextLabel", {
        Parent                   = item,
        Text                     = "Item #" .. tostring(i),
        Position                 = Vector2.New(190, 40),
        Size                     = Vector2.New(340, 40),
        FontSize                 = 22,
        TextColor                = Color.New(255, 255, 255, 255),
        TextHorizontalAlignment  = Enums.EUITextHorizontalAlignment.Left,
    })
end
```

### 水平滚动列表

```lua
local hList = world:CreateUnit("EUIListView", {
    Parent          = rootNode,
    Position        = Vector2.New(50, 600),
    Size            = Vector2.New(620, 120),
    ScrollDirection = Enums.EUIScrollDirection.Horizontal,
    ListviewGravity = Enums.EUIListviewGravity.VerticalCenter,
    ItemsMargin     = 15,
    BounceEnabled   = true,
    ClippingEnabled = true,
})

for i = 1, 10 do
    local card = world:CreateUnit("EUIImage", {
        Parent   = hList,
        Image    = "official://image/30003",
        Position = Vector2.New(0, 0),
        Size     = Vector2.New(100, 100),
    })
end
```

### 编程滚动到指定位置 / 指定项

```lua
-- 滚动到列表中段（50% 位置，0.3 秒带衰减）—— 百分比取 0~100，不是 0~1
listView:ScrollToPercent(50, 0.3, true)

-- 读取当前滚动百分比（0~100）
local pct = listView:GetScrollPercent()

-- 滚动使第 5 项可见（itemIndex 从 0 起，0.2 秒）
listView:ScrollToItem(5, 0.2)

-- 禁用玩家拖拽滚动（仅允许编程滚动）
listView.ScrollEnabled = false
```

## ⚠️ 注意事项

1. 通过 `game:GetService("World"):CreateUnit("EUIListView", {Parent=..., ...})` 创建。
2. 子节点的 Position 在 ListView 内由布局自动管理，设置 `(0,0)` 即可。
3. `BackgroundImage` 用资产协议 URI `"official://image/{ID}"`。
4. 开启 `ClippingEnabled` 以确保超出列表区域的内容被裁切隐藏。
5. `SwallowTouchEnabled` 建议设为 `true` 以避免滚动手势穿透到下方 UI。
6. **列表项推荐写法**：每个列表项应先创建一个 `EUILayout` 或 `EUIImage` 容器（指定固定高度），再在容器内创建 `EUITextLabel` 等子节点显示内容。**禁止直接把 `EUIRichTextLabel` 作为 ListView 的直接子项**，可能无法被 ListView 正确排列和显示。标准模式：`Layout(容器) → TextLabel(文字)`。
7. **必须设置 BackgroundImage**：ListView 不设 `BackgroundImage` 时会显示引擎默认占位纹理。需要透明背景时，正确写法：`BackgroundImage = "official://image/11017", BackgroundOpacity = 0`。
8. **列表项内非交互子元素必须设置 `TouchEnabled = false`**：列表项容器内的装饰性子元素（图标 Image、文字 TextLabel、价格标签等）如果不显式设置 `TouchEnabled = false`，会拦截触摸事件，导致 ListView 只有在子元素覆盖不到的空白区域才能响应滑动手势。正确做法：只有按钮等交互元素保留 `TouchEnabled = true`，其余所有装饰元素统一设置 `TouchEnabled = false`。
