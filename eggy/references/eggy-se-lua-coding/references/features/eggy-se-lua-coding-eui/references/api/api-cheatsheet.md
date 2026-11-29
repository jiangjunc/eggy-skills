# EggyUI API 速查表

> 客户端 EUI 速查。普通节点通过 `World:CreateUnit` 创建；图片属性使用 `official://image/{ID}` 字符串。

---

> 获取 EUIManager、StarterGui 等服务的完整写法见 `api-services-managers.md`。

## 创建节点：统一使用 `World:CreateUnit`

```lua
local world = game:GetService("World")
local node = world:CreateUnit(NodeType, {
    Parent = parent,
    Name = "节点名",
    Position = Vector2.New(x, y),
    Size = Vector2.New(w, h),
})
```

`NodeType` 必须使用官网完整类型名，例如 `EUILayout`、`EUIButton`、`EUIImage`、`EUITextLabel`、`EUIInputField`。`EUIManager:CreateXxx` / `CreateEUINode` 不在当前官方公开 API 中。

### 🎯 按钮选型决策树(必读)

> 📌 **不是所有"按钮需求"都该用 `EUIButton`。**

```
需求:做一个按钮
   │
   ├─ 用现有图素材(NormalImage 是确定的图 ID,如 10049、10059)
   │     ↓
   │   ✅ 用 EUIButton + NormalImage / PressImage
   │     (适合:常规弹窗确认、商城主 CTA、与游戏主美风格一致的按钮)
   │
   ├─ 想要"染色按钮"(自定义颜色,跟随暗色/亮色主题切换)
   │     ↓
   │   ✅ 用 EUIImage(色块自造) + TouchEnabled + OnClicked
   │     (适合:暗色调试面板、GM 工具、自定义风格 UI)
   │   ⛔ 不要用 EUIButton + Color = ...,该字段被静默忽略!
   │     详见 `eui-fact-check.md` § fact-1
   │
   └─ 想要"圆形/特殊形状的小图标按钮"(关闭、加号、刷新等)
         ↓
       ✅ 用 EUIButton + 图按钮(从 ui-button-presets.md "功能图标按钮"选型)
         或同样可以走 EUIImage + 文字符号(× / + / ↻)实现
```

完整代码模式见 [`eui-fact-check.md` § fact-4](./eui-fact-check.md#fact-4--按钮染色与自定义色块按钮)。

## config 常用字段

```lua
{
    Name = "节点名",                    -- String
    Parent = parent,                  -- UI 根节点或另一个 EUI 节点
    Position = Vector2.New(x, y),     -- 位置
    Size = Vector2.New(w, h),         -- 尺寸
    -- Anchor 默认 (0.5, 0.5)，一般无需设置
    Visible = true,                     -- Bool
    Opacity = 1,                        -- Float (0~1)，1=完全不透明
    TouchEnabled = true,                -- Bool
    SwallowTouchEnabled = true,         -- Bool
    LocalZOrder = 1,                    -- Int
}
```

## 坐标系与定位

**坐标原点在屏幕左下角**，x 右为正，y 上为正。

> 反例：`Position=(0,0)` 不是居中，节点中心在左下角，只有右上 1/4 可见。
> 分辨率不要硬编码固定数值，应动态获取。

| 规则 | 说明 |
|------|------|
| Anchor 默认 `(0.5, 0.5)` | Position 指向节点**中心点**坐标，一般无需修改 |
| 屏幕居中 | `Position = Vector2.New(sw/2, sh/2)` |
| 全屏铺满 | `Position = Vector2.New(sw/2, sh/2)`, `Size = Vector2.New(sw, sh)` |
| 子节点定位 | Position 相对**父节点左下角原点**（不是父中心） |
| 子节点居中 | `Position = Vector2.New(parentW/2, parentH/2)` |
| 子节点与父重叠 | `Anchor=(0,0)` + `Position=(0,0)` + `Size=(parentW, parentH)` |
| 动态分辨率 | 用 `EUIManager:GetDeviceResolution()` 获取 |

```lua
-- @api-type euiManager EUIManager
local res = euiManager:GetDeviceResolution()
local sw, sh = res.x, res.y
-- 屏幕居中：Position = Vector2.New(sw/2, sh/2)
-- 子节点在父节点居中：Position = Vector2.New(parentW/2, parentH/2)
```

---

## 屏幕自适应（Adapt 属性）

> `EUINodeBase` 继承的 **声明式多分辨率适配**属性。与上方 `GetDeviceResolution()` 命令式手算**互补**：不想每帧手算坐标时，用 Adapt 让节点按屏幕比例自动偏移。

### 边缘自适应（Top/Bottom/Left/Right）

| 属性 | 类型 | 说明 |
|------|------|------|
| `TopAdaptMode` / `BottomAdaptMode` / `LeftAdaptMode` / `RightAdaptMode` | Int | 边缘自适应模式（见下方枚举） |
| `TopAdaption` / `BottomAdaption` / `LeftAdaption` / `RightAdaption` | Float | 配合 Mode 的偏移量（像素或百分比） |

**边缘 AdaptMode 枚举：**

| 值 | 含义 |
|----|------|
| 0 | None（不自适应，用经典 Position 定位） |
| 1 | Absolute（按像素偏移） |
| 2 | Percent（按父级尺寸百分比偏移） |

### 锚点自适应（AnchorX/AnchorY）

| 属性 | 类型 | 说明 |
|------|------|------|
| `AnchorXAdaptMode` / `AnchorYAdaptMode` | Int | 锚点自适应模式（见下方枚举） |
| `AnchorXAdaption` / `AnchorYAdaption` | Float | 配合 Mode 的锚点偏移量 |

**锚点 AdaptMode 枚举：**

| 值 | 含义 |
|----|------|
| 0 | None（经典对齐，用 Anchor 字段） |
| 1 | Percent（按父级尺寸百分比定位锚点） |

> 选型：固定布局用 `GetDeviceResolution()` 手算；想让节点「贴顶/贴底/贴边且随分辨率伸缩」用 Adapt。两者不冲突，可混用。

---

### 可复制模板：全屏遮罩 + 居中弹窗

```lua
-- @api-type euiManager EUIManager
local resolution = euiManager:GetDeviceResolution()
local sw, sh     = resolution.x, resolution.y
local PANEL_W, PANEL_H = 720, 580
local world = game:GetService("World")

-- 全屏遮罩（Layout 无背景色，需背景色请用 EUIImage 代替）
local mask = world:CreateUnit("EUILayout", {
    Parent              = rootNode,
    Position            = Vector2.New(sw / 2, sh / 2),
    Size                = Vector2.New(sw, sh),
    TouchEnabled        = true,
    SwallowTouchEnabled = true,
})

-- 居中弹窗（⚠️ 子节点 Position 相对父节点左下角，不是 0,0！）
local panel = world:CreateUnit("EUILayout", {
    Parent   = mask,
    Position = Vector2.New(sw / 2, sh / 2),
    Size     = Vector2.New(PANEL_W, PANEL_H),
})

-- 面板内按钮（Position 相对 panel 左下角）
local BTN_W, BTN_H = 260, 80
local btn = world:CreateUnit("EUIButton", {
    Parent      = panel,
    Position    = Vector2.New(PANEL_W / 2, BTN_H / 2 + 20),
    Size        = Vector2.New(BTN_W, BTN_H),
    NormalImage = "official://image/11001",
    TouchEnabled = true,
})
```

---

## 资源 ID 规范（图片 & 声音）

> ⚠️ **核心规则：图片、声音用「资产协议 URI」引用，格式 `official://{类型}/{ID}`。**
> 预设表里的数字 ID 仍然有效——它就是 URI 末尾的 `{ID}`。原来 `14588` 现在写成 `"official://image/14588"`。

| 资源类型 | 协议格式 | 示例 |
|---------|---------|------|
| 图片 | `official://image/{ID}` | `"official://image/14588"` |
| 声音 | `official://audio/{ID}` | ID 必须来自官方资产查询结果 |

### 图片：用 `official://image/{ID}` 字符串

图片属性（`NormalImage`/`Image`/`PressImage`/`DisableImage`/`BackgroundImage`/`ClippingImage`）填**资产协议 URI**。
- ✅ `NormalImage = "official://image/14588"`
- ❌ `NormalImage = "btn"` / `"path/to/img.png"`（裸名/路径）
- ❌ `NormalImage = nil`

### 声音：用 `official://audio/{ID}` 字符串

UI 音效经 `SoundService` 播放。

```lua
local soundService = game:GetService("SoundService")
-- audioUri 来自编辑器资源选择器或已验证配置
-- 一次性 UI 音效（点击/反馈，性能最优，播完即丢）
soundService:PlayLocalSound(audioUri, 100, 1)   -- volume 0~100；speed 0~1
-- ✅ "official://audio/{已查询到的 ID}"
-- ❌ "click"（裸名无效）

-- 需要后续控制（Stop/改音量）时用 Play2D，返回 SoundUnit
local sound = soundService:Play2D(audioUri, 100, 1, false, false, duration)
```

> 节点 `TouchClickAudio` / `TouchBeginAudio` / `TouchEndAudio` 属性同样填 `official://audio/{ID}`，触摸时引擎自动播放。
> 进阶：UGC 自传资产用 `custom://{contentId}` URI，同样被支持。详见 `eggyui-pitfalls-summary.md`。

## EUINodeBase 公开成员（所有控件继承）

> `EUIButton`、`EUIImage`、`EUITextLabel`、`EUIRichTextLabel`、`EUIInputField`、`EUIListView`、`EUILoadingBar`、`EUIProgressTimer` 均继承自 `EUINodeBase`，以下方法对所有控件通用。

### 节点树与生命周期

```lua
-- @api-type node EUINodeBase
child.Parent = node                 -- 挂到父节点
node.Parent = newParent             -- 修改父级
node:RemoveFromParent()             -- 从父节点移除
node:FindFirstChild(name, true)      -- 按名称递归查找
node:GetChildren()                  -- 直接子节点
node:GetDescendants()               -- 全部后代
node:Destroy()                      -- 销毁节点
```

### 读取属性（Property 直读）

> EUI 采用**属性直读**模式：大多数状态**直接访问属性字段**，无需显式 Getter 方法。

```lua
-- @api-type node EUINodeBase
-- ✅ 正确：直接访问属性
local pos     = node.Position          -- Vector2
local sz      = node.Size              -- Vector2
local visible = node.Visible           -- bool
local opacity = node.Opacity           -- Float (0~1)
local rot     = node.Rotation          -- Float (角度)
local anchor  = node.Anchor            -- Vector2
local zorder  = node.LocalZOrder       -- Int
local scale   = node.Scale             -- Vector2
local parent  = node.Parent            -- Unit | nil

-- 读取分量示例
local w = node.Size.x
local h = node.Size.y
local x = node.Position.x
local y = node.Position.y

-- ❌ 禁止：以下 Getter 方法不存在，不要臆造！
-- node:GetVisible()    -- 不存在，直接用 node.Visible
-- node:GetPosition()   -- 不存在，直接用 node.Position
-- node:GetSize()       -- 不存在，直接用 node.Size
-- node:GetOpacity()    -- 不存在，直接用 node.Opacity
-- node:GetRotation()   -- 不存在，直接用 node.Rotation
-- node:GetScale()      -- 不存在，直接用 node.Scale
-- node:GetParent()     -- 不存在，直接用 node.Parent
```

### 显隐与变换（公开属性赋值）

```lua
node.Visible = true
node.Position = Vector2.New(x, y)
node.Size = Vector2.New(w, h)
node.Rotation = degrees
node.Scale = Vector2.New(sx, sy)
node.Opacity = value               -- 0~1
node.LocalZOrder = zOrder
node.FlippedX = true
node.FlippedY = false
```

### 交互属性与事件

```lua
node.TouchEnabled = true
node.SwallowTouchEnabled = true
node.OnClicked:Connect(function() end)
node.OnTouchBegan:Connect(function() end)
node.OnTouchMoved:Connect(function() end)
node.OnTouchEnded:Connect(function() end)
```

### 生命周期与引用计数

```lua
-- @api-type node EUINodeBase
node:Retain()                       -- 保留对象，不随 Remove 自动销毁
node:Release()                      -- 释放引用
```

### 事件绑定

```lua
-- 点击事件
node.OnClicked:Connect(function(player)
    print("clicked!")
end)

-- 触摸事件
node.OnTouchBegan:Connect(function(touchDetails, player) end)
node.OnTouchEnded:Connect(function(touchEvent, player) end)
node.OnTouchMoved:Connect(function(touchDetails, player) end)
```

### 自定义事件名属性（ECA）

```lua
node.ClickEvent = "event_name"
node.TouchbeginEvent = "event_name"
node.TouchendEvent = "event_name"
node.LongtouchEvent = "event_name"
node.ShowEvent = "event_name"
node.HideEvent = "event_name"
```

### 动画（Tween）

> 对标 Roblox `GuiObject:Tween*`。起始值自动取当前属性快照（无需提前 `Set*`），缓动到目标值。仅客户端有效，服务端调用直接返回 `false`。

```lua
-- @api-type node EUINodeBase
-- 签名（公共参数顺序一致）：
-- (endValue, easingDirection?, easingStyle?, time?, override?, callback?) → bool
node:TweenPosition(endPos, easingDir, easingStyle, time, override, callback)            -- endPos: Vector2
node:TweenSize(endSize, easingDir, easingStyle, time, override, callback)               -- endSize: Vector2
node:TweenSizeAndPosition(endSize, endPos, easingDir, easingStyle, time, override, callback)
node:TweenOpacity(endOpacity, easingDir, easingStyle, time, override, callback)         -- endOpacity: 0~1
```

| 参数 | 类型 | 默认 | 说明 |
|------|------|------|------|
| `easingDirection` | `Enums.EasingDirection` | `Out` | 缓动方向 |
| `easingStyle` | `Enums.EasingStyle` | `Quad` | 缓动曲线 |
| `time` | number(秒) | `1` | `<=0` 时立即设值并立即 `Completed` |
| `override` | bool | `false` | `false` 且同通道被占 → 不启动返回 `false`；`true` 抢占旧 Tween，旧的以 `Canceled` 触发 callback |
| `callback` | `fun(status: Enums.TweenStatus)` | nil | 完成/被抢占时单次触发 |

```lua
-- @api-type node EUINodeBase
-- 枚举通过全局 Enums 惰性访问（无需 require）：
--   Enums.EasingStyle.Quad / Cubic / Back / Bounce / ...   （对标 Roblox EasingStyle）
--   Enums.EasingDirection.In / Out / InOut
--   Enums.TweenStatus.Completed(0) / Canceled(1)

-- 返回值：是否成功启动新 Tween（override=false 且通道被占 / 服务端调用 → false）
node:TweenPosition(Vector2.New(sw/2, sh/2), Enums.EasingDirection.Out, Enums.EasingStyle.Back, 0.3, true, function(status)
    if status == Enums.TweenStatus.Completed then
        -- 自然完成（被 override 抢占时为 Canceled）
    end
end)
```

**通道独立**：`Pos` / `Size` / `Opacity` 三通道互不干扰，可同时运行；`TweenSizeAndPosition` 同占 `Pos`+`Size`。

> ⚠️ **没有** TweenScale / TweenRotation。缩放/旋转只能直接给 `node.Scale` / `node.Rotation` 赋值，或自行逐帧实现。
> ⚠️ Tween 期间走渲染层直写，**不更新逻辑属性**（如 `self.Opacity` 仍为起始值）；如需逻辑值跳到目标，在 callback 内显式赋值。

### 标识属性

| 属性 | 类型 | 说明 |
|------|------|------|
| Name | String | 节点名称 |
| Parent | Unit\|nil | 父节点 |
| AssetId | String | 资产标识（继承自 Unit） |

---

## 提示（ShowTips）

> 通过 `localPlayer.PlayerGui.ScreenGui` 调用。
> **适用场景：** 需要显示临时提示文字（操作反馈、状态提示等）时，优先使用此 API。

```lua
-- @runtime client
-- @api-type screenGui ScreenGui
local screenGui = localPlayer.PlayerGui.ScreenGui
screenGui:ShowTips("消息内容", 2)   -- 参数：msg(string), duration(number 秒)
```

---

## EUIManager 查询方法

```lua
-- @api-type euiManager EUIManager
local rootNode = euiManager:GetRootNode()                  -- EUINodeBase
local nodes = euiManager:GetNodesByType(type)              -- EUINodeBase[]
local resolution = euiManager:GetDeviceResolution()        -- Vector2
local found = rootNode:FindFirstChild(name, true)           -- Unit|nil
```

屏幕根节点由引擎管理，不对 `rootNode` 调用 `RemoveFromParent()`。

## 节点类型字符串常量

| NodeType | 对应类 | 创建入口 |
|----------|--------|----------|
| `"EUILayout"` | EUILayout | `World:CreateUnit` |
| `"EUIButton"` | EUIButton | `World:CreateUnit` |
| `"EUIImage"` | EUIImage | `World:CreateUnit` |
| `"EUITextLabel"` | EUITextLabel | `World:CreateUnit` |
| `"EUIRichTextLabel"` | EUIRichTextLabel | `World:CreateUnit` |
| `"EUIProgressTimer"` | EUIProgressTimer | `World:CreateUnit` |
| `"EUILoadingBar"` | EUILoadingBar | `World:CreateUnit` |
| `"EUIListView"` | EUIListView | `World:CreateUnit` |
| `"EUIListLayout"` | EUIListLayout（自动堆叠布局） | `World:CreateUnit` |
| `"EUIGridLayout"` | EUIGridLayout（自动网格布局） | `World:CreateUnit` |
| `"EUITableLayout"` | EUITableLayout（两级表格布局） | `World:CreateUnit` |
| `"EUIInputField"` | EUIInputField | `World:CreateUnit` |
| `"EUIClippingNode"` | EUIClippingNode | `World:CreateUnit` |
| `"EUIEffect"` | EUIEffect | `World:CreateUnit` |
| `"EUISceneNode"` | EUISceneNode | `SceneGui` 的场景专属方法 |

> 📖 **`EUISceneNode`（场景/世界空间 UI）**：只用 `SceneGui:CreateSceneNodeAtPosition` / `CreateSceneNodeAttachUnit` 创建容器；可见子控件仍由 `World:CreateUnit` 创建并将 `Parent` 设为该 SceneNode。完整规范见 `api-scene-node.md`。

> ⚠️ **`EUIListView` ≠ `EUIListLayout`**：ListView 是带滚动/回弹的滚动列表控件；ListLayout 是给容器子节点自动排版的布局组件（对标 Roblox UIListLayout）。自动布局（ListLayout/GridLayout）详见 `api-layout.md`「自动布局容器」。

> 完整文档索引见 SKILL.md「参考文档索引」。
