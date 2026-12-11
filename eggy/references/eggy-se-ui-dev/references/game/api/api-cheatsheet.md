# EggyUI API 速查表

> 基于 `EUIManager` 的客户端 UI 接口速查。图片/声音属性用**资产协议 URI**（如 `"official://image/14588"`），见下方「资源 ID 规范」。

**目录**

- 创建节点
- descriptor 常用字段
- 坐标系与定位
- 自适应（Adapt 属性）
- 资源 ID 规范（图片 & 声音）
- EUINodeBase 通用方法（所有控件继承）
- 提示（ShowTips）
- EUIManager 查询方法
- 节点类型字符串常量

---

> 获取 EUIManager、StarterGui 等服务的完整写法见 `api-services-managers.md`。

## 创建节点

> 统一使用 `game:GetService("World"):CreateUnit("TypeName", descriptor)`，所有属性（含 Parent、Position、Size）放在 descriptor 表内。

```lua
local world = game:GetService("World")
local rootNode = game:GetService("Players").LocalPlayer.PlayerGui.EuiManager:GetRootNode()

-- 所有节点类型统一写法：
world:CreateUnit("TypeName", {
    Parent   = rootNode,
    Position = Vector2.New(x, y),
    Size     = Vector2.New(w, h),
    -- ... 专属属性
})
```

| TypeName | 对应类 | 用途 |
|----------|--------|------|
| `"EUILayout"` | EUILayout | 通用容器 / 裁切容器 |
| `"EUIButton"` | EUIButton | 可点击按钮 |
| `"EUIImage"` | EUIImage | 静态图片 / 色块 |
| `"EUITextLabel"` | EUITextLabel | 单行/多行文本 |
| `"EUIRichTextLabel"` | EUIRichTextLabel | 富文本 / 跑马灯 |
| `"EUIInputField"` | EUIInputField | 文本输入框 |
| `"EUIListView"` | EUIListView | 滚动列表 |
| `"EUILoadingBar"` | EUILoadingBar | 线性进度条 |
| `"EUIProgressTimer"` | EUIProgressTimer | 环形进度条 |
| `"EUIClippingNode"` | EUIClippingNode | 蒙版裁切 |
| `"EUIEffect"` | EUIEffect | 粒子动效 |
| `"EUISceneNode"` | EUISceneNode | 3D 世界空间 UI（见 api-scene-node.md） |
| `"EUIListLayout"` | EUIListLayout | 自动列表布局（见 api-list-layout.md） |
| `"EUIGridLayout"` | EUIGridLayout | 自动网格布局（见 api-grid-layout.md） |
| `"EUITableLayout"` | EUITableLayout | 两级表格布局（见 api-table-layout.md） |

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
   │     给现有按钮图染色则用 EUIButton 三态字段 ButtonNormalColor/ButtonPressColor/ButtonDisableColor
   │
   └─ 想要"圆形/特殊形状的小图标按钮"(关闭、加号、刷新等)
         ↓
       ✅ 用 EUIButton + 图按钮(从 ui-button-presets.md "功能图标按钮"选型)
         或同样可以走 EUIImage + 文字符号(× / + / ↻)实现
```

完整代码模式见 [`eui-fact-check.md` § fact-3](./eui-fact-check.md#fact-3-_createcolorbtn-工具函数推荐复用) 的 `_createColorBtn` 工具函数。

## descriptor 常用字段

```lua
{
    Parent = parentNode,                -- 父节点（必填）
    Name = "节点名",                    -- String
    Position = Vector2.New(x, y),     -- 位置
    Size = Vector2.New(w, h),         -- 尺寸
    -- Anchor 默认 (0.5, 0.5)，一般无需设置
    Visible = true,                     -- Bool
    Opacity = 1,                        -- Float (0~1)，1=完全不透明
    TouchEnabled = true,                -- Bool
    SwallowTouchEnabled = true,         -- Bool
    LocalZOrder = 1,                    -- Int
    LayoutOrder = 1,                    -- Int（ListLayout/GridLayout 排序用）
}
```

## 坐标系与定位

**坐标原点在屏幕左下角**，x 右为正，y 上为正。

| 规则 | 说明 |
|------|------|
| Anchor 默认 `(0.5, 0.5)` | Position 指向节点**中心点**坐标，一般无需修改 |
| 屏幕居中 | `Position = Vector2.New(sw/2, sh/2)` |
| 全屏铺满 | `Position = Vector2.New(sw/2, sh/2)`, `Size = Vector2.New(sw, sh)` |
| ❌ `Position=(0,0)` | **不是居中！** 节点中心在左下角，只有右上 1/4 可见 |
| 子节点定位 | Position 相对**父节点左下角原点**（不是父中心！） |
| 子节点居中 | `Position = Vector2.New(parentW/2, parentH/2)` |
| 子节点与父重叠 | `Anchor=(0,0)` + `Position=(0,0)` + `Size=(parentW, parentH)` |
| 动态分辨率 | 用 `euiManager:GetDeviceResolution()`，❌ 禁止硬编码 1920/1080 |

```lua
local res = euiManager:GetDeviceResolution()
local sw, sh = res.x, res.y
-- 屏幕居中：Position = Vector2.New(sw/2, sh/2)
-- 子节点在父节点居中：Position = Vector2.New(parentW/2, parentH/2)
```

---

## 自适应（Adapt 属性）

> `EUINodeBase` 继承的 **声明式多分辨率适配**属性。与上方 `GetDeviceResolution()` 命令式手算**互补**：不想每帧手算坐标时，用 Adapt 让节点按父节点比例自动偏移。

### 边缘自适应（Top/Bottom/Left/Right）

| 属性 | 类型 | 说明 |
|------|------|------|
| `TopAdaptMode` / `BottomAdaptMode` / `LeftAdaptMode` / `RightAdaptMode` | EUIAdaptMode | 边缘自适应模式（见下方枚举） |
| `TopAdaption` / `BottomAdaption` / `LeftAdaption` / `RightAdaption` | Float | 配合 Mode 的偏移量（像素或百分比） |

**边缘 AdaptMode 枚举（EUIAdaptMode）** —— 赋值用 `Enums.EUIAdaptMode.<名称>`，不写裸数值：

| 值 | 名称 | 描述 |
|----|------|------|
| 0 | None | 不自适应，用经典 Position 定位 |
| 1 | Absolute | 按像素偏移 |
| 2 | Percent | 按父节点百分比偏移 |

### 锚点自适应（AnchorX/AnchorY）

| 属性 | 类型 | 说明 |
|------|------|------|
| `AnchorXAdaptMode` / `AnchorYAdaptMode` | EUIAnchorAdaptMode | 锚点自适应模式（见下方枚举） |
| `AnchorXAdaption` / `AnchorYAdaption` | Float | 配合 Mode 的锚点偏移量 |

**锚点 AdaptMode 枚举（EUIAnchorAdaptMode）** —— 赋值用 `Enums.EUIAnchorAdaptMode.<名称>`，不写裸数值：

| 值 | 名称 | 描述 |
|----|------|------|
| 0 | None | 经典对齐，用 Anchor 字段 |
| 1 | Percent | 按父节点百分比定位锚点 |

> 选型：固定布局用 `GetDeviceResolution()` 手算；想让节点「贴顶/贴底/贴边且随分辨率伸缩」用 Adapt。两者不冲突，可混用。

---

### 可复制模板：全屏遮罩 + 居中弹窗

```lua
local localPlayer = game:GetService("Players").LocalPlayer
local world       = game:GetService("World")
local rootNode    = localPlayer.PlayerGui.EuiManager:GetRootNode()
local resolution  = localPlayer.PlayerGui.EuiManager:GetDeviceResolution()
local sw, sh      = resolution.x, resolution.y
local PANEL_W, PANEL_H = 720, 580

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

> **核心规则：图片、声音使用目标接口支持的有效资产引用。官方预设格式为 `official://{类型}/{ID}`；自定义资源使用平台实际返回或查询取得、已核验支持的引用（如合法 `custom://`），不自行拼造。**
> 自定义素材加工、上传、映射与排障按需读 [游戏自定义资产经验](../mini-game/custom-assets.md)；不能从图片属性推断所有音频、模型或特效接口的协议支持。
> 预设表里的数字 ID 仍然有效——它就是 URI 末尾的 `{ID}`。原来 `14588` 现在写成 `"official://image/14588"`。

| 资源类型 | 协议格式 | 示例 |
|---------|---------|------|
| 图片 | `official://image/{ID}` | `"official://image/14588"` |
| 声音 | `official://audio/{ID}` | `"official://audio/12345"` |

### 图片：用 `official://image/{ID}` 字符串

图片属性（`NormalImage`/`Image`/`PressImage`/`DisableImage`/`BackgroundImage`/`ClippingImage`）填**资产协议 URI**。
- ✅ `NormalImage = "official://image/14588"`
- ❌ `NormalImage = "btn"` / `"path/to/img.png"`（裸名/路径）
- ❌ `NormalImage = nil`

### 声音：用 `official://audio/{ID}` 字符串

UI 音效经 `SoundService` 播放。

```lua
local soundService = game:GetService("SoundService")
-- 一次性 UI 音效（点击/反馈，性能最优，播完即丢）
soundService:PlayLocalSound("official://audio/12345", 100, 1)   -- volume 0~100；speed 0~1
-- ✅ "official://audio/12345"
-- ❌ "click"（裸名无效）

-- 需要后续控制（Stop/改音量）时用 Play2D，返回 SoundUnit
local sound = soundService:Play2D("official://audio/12345", 100, 1, false, false, -1)
```

> 节点 `TouchClickAudio` / `TouchBeginAudio` / `TouchEndAudio` 属性同样填 `official://audio/{ID}`，触摸时引擎自动播放。
> 进阶：UGC 自传资产用 `custom://{contentId}` URI，同样被支持。详见 `eggyui-pitfalls-summary.md`。

## EUINodeBase 通用方法（所有控件继承）

> `EUIButton`、`EUIImage`、`EUITextLabel`、`EUIRichTextLabel`、`EUIInputField`、`EUIListView`、`EUILoadingBar`、`EUIProgressTimer` 均继承自 `EUINodeBase`，以下方法对所有控件通用。

### 节点树操作

```lua
child.Parent = node                 -- 挂载子节点
child.Parent = nil                  -- 摘除子节点
node:RemoveFromParent()             -- 从父节点移除
node:FindFirstChild(name, Recursive) -- 按名称查找子节点（Recursive=true 递归搜索）
node.Parent                   -- 获取父节点
node:GetFullPath()                  -- 从 UI 根节点到自身的 '.' 分隔路径（不含根节点），如 "A.B"
```

### 读写属性（Property 直读直写）

> EUI 采用**属性直读直写**模式：所有状态**直接访问/赋值属性字段**，无需 Getter/Setter 方法。显隐用 `node.Visible = true/false`，位置用 `node.Position = Vector2.New(...)`，文本用 `label.Text = "..."`。

```lua
-- ✅ 正确：直接访问属性
local pos     = node.Position          -- Vector2.New
local sz      = node.Size              -- Vector2.New
local visible = node.Visible           -- bool
local opacity = node.Opacity           -- Float (0~1)
local rot     = node.Rotation          -- Float (角度)
local anchor  = node.Anchor            -- Vector2.New
local zorder  = node.LocalZOrder       -- Int
local scale   = node.Scale             -- Vector2
local worldP  = node:GetWorldPosition()-- Vector2（世界坐标）
local parent  = node.Parent       -- EUINodeBase | nil

-- 读取分量示例
local w = node.Size.x
local h = node.Size.y
local x = node.Position.x
local y = node.Position.y

-- 💡 读状态一律直接读属性字段：node.Visible / node.Position / node.Size /
--    node.Opacity / node.Rotation / node.Scale / node.LocalZOrder / node.LayoutOrder
```

### 显隐与变换

```lua
node.Visible = bool                 -- 显隐
node.Position = Vector2.New(x,y)
node.Size = Vector2.New(w,h)
node.Rotation = degrees             -- 旋转角度
node.Scale = Vector2.New(sx,sy)     -- 缩放（读取用 node.Scale）
node.Opacity = value                -- 不透明度（0~1）
node.LocalZOrder = zOrder           -- ZOrder（读取用 node.LocalZOrder）
node.LayoutOrder = order            -- 布局排序值（读取用 node.LayoutOrder；仅在父为 EUIListLayout/EUIGridLayout 且 SortOrder = Enums.EUISortOrderType.LayoutOrder 时生效，越小越前）
node.FlippedX = bool                -- 水平翻转（读取用 node.FlippedX）
node.FlippedY = bool                -- 垂直翻转（读取用 node.FlippedY）
```

### 交互与碰撞

```lua
node.TouchEnabled = bool            -- 读取用 node.TouchEnabled
node.SwallowTouchEnabled = bool     -- 阻止触摸穿透（读取用 node.SwallowTouchEnabled）
node.TouchDragEnabled = bool        -- 是否可拖动（默认 false，读取用 node.TouchDragEnabled）
node:HitTest(pos)                   -- 碰撞检测（世界坐标，仅客户端）
```

### 坐标转换

> ⚠️ 三者均**仅客户端可调用**，服务端调用直接报错。

```lua
node:GetWorldPosition()             -- 获取世界坐标（无父节点时返回 (0,0)）
node:ConvertToLocalPosition(worldPos)
node:ConvertToWorldPosition(localPos)
```

### 生命周期与引用计数

```lua
node:Retain()                       -- 保留对象，不随 Remove 自动销毁
node:Release()                      -- 释放引用
```

### 克隆节点

```lua
-- 克隆当前节点
-- deep:   是否深拷贝子节点（默认 true）
-- parent: 克隆体挂载的父节点（默认为原节点的父节点）
local cloned = node:Clone(deep, parent)

-- 示例：浅拷贝（只克隆本节点，不克隆子节点）
local copy = node:Clone(false)

-- 示例：深拷贝并挂到新父节点
local copy2 = node:Clone(true, newParent)
```

### 事件绑定

```lua
-- 点击事件
node.OnClicked:Connect(function(player)
    print("clicked!")
end)

-- 触摸事件：第一个参数是 EUITouchInfo，第二个是 Player（可能为 nil）
node.OnTouchBegan:Connect(function(euiTouchInfo, player) end)
node.OnTouchEnded:Connect(function(euiTouchInfo, player) end)
node.OnTouchMoved:Connect(function(euiTouchInfo, player) end)
```

#### 触摸参数 `EUITouchInfo`

三个触摸事件的首参均为 `EUITouchInfo`，字段如下（**不是独立控件类型，只是事件回调的参数结构**）：

| 字段 | 类型 | 说明 |
|------|------|------|
| BeganPosition | Vector2 | 触摸开始位置 |
| MovedPosition | Vector2 | 触摸移动位置 |
| EndedPosition | Vector2 | 触摸结束位置 |
| TouchID | Int | 触摸 ID（多点触摸时区分手指） |

```lua
node.TouchEnabled = true
node.OnTouchMoved:Connect(function(euiTouchInfo, player)
    local from = euiTouchInfo.BeganPosition
    local now  = euiTouchInfo.MovedPosition
    print(now.x - from.x, now.y - from.y)   -- 拖拽位移
end)
```

### 自定义事件（ECA）

```lua
node.ClickEvent = "event_name"       -- 绑定点击事件名
node.TouchbeginEvent = "event_name"  -- 绑定触摸开始事件名
node.TouchendEvent = "event_name"    -- 绑定触摸结束事件名
node.LongtouchEvent = "event_name"   -- 绑定长按事件名
node.ShowEvent = "event_name"        -- 绑定显示事件名
node.HideEvent = "event_name"        -- 绑定隐藏事件名
```

### 动画（Tween）

客户端通过 `game:GetService("TweenService")` 取得服务。用 `TweenInfo.New` 配置动画，调用 `Create` 创建 `Tween`，再调用 `Play` 开始播放。

#### 公开接口

| 接口 | 说明 |
|---|---|
| `TweenInfo.New(duration, easingStyle, easingDirection, repeatCount, reverses, delayTime)` → `TweenInfo` | 构造播放配置，参数见下文。 |
| `TweenService:Create(instance: Unit, tweenInfo: TweenInfo, goalTable: Table)` → `Tween?` | 为目标对象创建动画，失败时可返回 `nil`。目标表的键是属性名，值是各属性的终值。 |
| `Tween:Play()` / `Tween:Pause()` / `Tween:Cancel()` | 播放（含暂停后继续）、暂停、取消。 |
| `Tween.PlaybackState` / `Tween.Instance` | 只读属性，分别返回播放状态（`TweenPlayState`）和目标对象（`Unit`）。 |
| `Tween.Completed:Connect(callback)` | 播放前订阅。回调收到播放状态，值为 `Enums.TweenPlayState.Completed` 时表示自然完成。 |

#### 示例

Tween 从属性当前值开始。需要指定起点时，先给节点属性赋值。

**位移和淡入**

```lua
-- node 是已挂载的 2D UI 节点，endPosition 是父节点局部坐标（Vector2）
local function playEntrance(node, endPosition)
    local tweenService = game:GetService("TweenService")
    node.Opacity = 0.0
    node.Visible = true

    local info = TweenInfo.New(0.3, Enums.EasingStyle.Quad, Enums.EasingDirection.Out)
    local tween = tweenService:Create(node, info, {
        Position = endPosition,
        Opacity = 1.0,
    })
    if tween then
        tween:Play()
    else
        node.Position = endPosition
        node.Opacity = 1.0
    end
    return tween
end
```

**颜色、尺寸和不透明度**

```lua
-- image 是已挂载的 EUIImage，使用纯白底图时可直接看到染色变化
image.Color = Color.New(255.0, 150.0, 72.0, 255.0)
local tweenService = game:GetService("TweenService")
local info = TweenInfo.New(0.5, Enums.EasingStyle.Quad, Enums.EasingDirection.Out)
local tween = tweenService:Create(image, info, {
    Color = Color.New(74.0, 174.0, 255.0, 255.0),
    Opacity = 0.65,
    Size = Vector2.New(200.0, 120.0),
})
if tween then
    tween:Play()
end
```

#### TweenInfo 参数

| 参数 | 类型 | 默认值 | 含义 |
|---|---|---|---|
| `duration` | Float | `1.0` | 动画时长，单位秒。 |
| `easingStyle` | EasingStyle | `Enums.EasingStyle.Linear` | 缓动曲线。 |
| `easingDirection` | EasingDirection | `Enums.EasingDirection.In` | 缓动方向。需要缓出时显式传 `Enums.EasingDirection.Out`。 |
| `repeatCount` | Int | `0` | 额外重复次数。`0` 播放一次，`-1` 无限重复。 |
| `reverses` | Bool | `false` | 正向播放后沿相反方向回到起点。 |
| `delayTime` | Float | `0.0` | 播放前的延迟，单位秒。 |

按参数类型传值。Float 显式写小数，如 `1.0`，Int 写整数，Bool 传布尔值。缓动枚举使用下面的命名成员。

**缓动类型 `Enums.EasingStyle`**

| 成员 | 曲线含义 |
|---|---|
| `Linear` | 线性，匀速变化，四种方向效果相同。 |
| `Quad` | 二次幂曲线，加减速较平缓。 |
| `Cubic` | 三次幂曲线，速度变化比 `Quad` 更明显。 |
| `Quart` | 四次幂曲线，速度变化比 `Cubic` 更集中。 |
| `Quint` | 五次幂曲线，速度变化比 `Quart` 更集中。 |
| `Sine` | 正弦曲线，速度平滑变化。 |
| `Exponential` | 指数曲线，慢速与快速阶段反差较大。 |
| `Circular` | 圆弧曲线，速度在靠近一端时急剧变化。 |
| `Back` | 带过冲，缓入时向起点外回拉，缓出时越过终点再回落。 |
| `Bounce` | 分段弹跳，缓出时反弹幅度逐渐减小。 |
| `Elastic` | 弹簧式振荡，缓出时逐渐收敛到终点。 |

**缓动方向 `Enums.EasingDirection`**

| 成员 | 曲线分布 | `Quad` 的速度变化 |
|---|---|---|
| `In` | 缓入 | 先慢后快 |
| `Out` | 缓出 | 先快后慢 |
| `InOut` | 前半段缓入，后半段缓出 | 两端慢，中段快 |
| `OutIn` | 前半段缓出，后半段缓入 | 两端快，中段慢 |

往返播放由 `reverses` 控制。

#### 目标属性

一个 `goalTable` 可包含多个属性。属性名区分大小写，终值须匹配属性类型。下表只列常用属性，其他支持补间的属性也可作为目标，例如 `Anchor = Vector2.New(0.25, 0.75)`。

| 属性 | 类型 | 目标值写法 |
|---|---|---|
| `Opacity` | Float | 用 `0.0~1.0`，50% 不透明写 `0.5`。 |
| `Rotation` | Float | 单位是度（°）。从 `0.0` 开始，`90.0` 顺时针转 90°，`-90.0` 逆时针转 90°。弧度值先用 `math.deg` 转换。 |
| 2D UI 的 `Position`、`Size`、`Scale` | Vector2 | 用 `Vector2.New(x, y)`，分量写小数。均匀缩放写 `Vector2.New(1.5, 1.5)`。 |
| `EUISceneNode.Position` | Vector3 | 用 `Vector3.New(x, y, z)`，分量写小数。 |
| `EUIImage.Color`、`EUITextLabel.TextColor` | Color | 用 `Color.New(r, g, b, a)`，四个分量显式传 `0.0~255.0` 的 Float。这两个控件使用 RGB 染色，淡入淡出用 `Opacity`。 |
| `LocalZOrder` | Int | 写整数，如 `1011`。 |
| `Visible` | Bool | 传布尔值，播放结束时切换。 |

**旋转和淡出**

```lua
-- node 是已显示的 UI 节点
local tweenService = game:GetService("TweenService")
local info = TweenInfo.New(0.5, Enums.EasingStyle.Quad, Enums.EasingDirection.Out, 0, false, 0.0)
node.Rotation = 0.0
node.Opacity = 1.0
local tween = tweenService:Create(node, info, { Rotation = 90.0, Opacity = 0.5 })
if tween then
    tween:Play()
end
```

#### 常见错误与排查

| 错误写法 | 现象 |
|---|---|
| `Color.New(r, g, b)` 省略 Alpha | 日志报 `Cannot convert a nil value to number`，返回的颜色 Alpha 为 `0`。 |
| 2D `Position` 误传 `Vector3`、`Color` 误传 `Color3` / `Vector4` | 可能直接写入错误类型的终值并触发 `Completed`，中间没有补间。 |
| 属性名误写成 `opacity` | 可能触发 `Completed`，属性值保持原样。 |
| 50% 不透明写成 `Opacity = 50.0` | 可能直接把 `50.0` 写入属性。 |

检查 `Create` 的返回值、各属性的中间值和终值，以及客户端日志。`Completed` 表示播放结束，仍需核对属性是否生效。这里的参数行为适用于客户端运行时。编辑时 API 按各自签名传参。

替换动画、移除节点前，先调用当前 Tween 的 `Cancel()`，并直接处理取消后的清理。若要复位，显式写回起始属性。完成回调需要隐藏、移除节点时，先确认它来自当前 Tween 且状态为自然完成。见 [弹窗示例](api-layout.md#动画弹出效果tween)。

从旧 `node:Tween*` 方法迁移时，把终值写入 `goalTable`，用 `Tween.Completed` 处理结束状态，用 `Tween:Cancel()` 替换旧的 `override` 参数。

### 标识属性

| 属性 | 类型 | 说明 |
|------|------|------|
| Name | String | 节点名称 |

> 💡 标识节点用 `Name` + `FindFirstChild(name, true)`，或自己在 Lua 侧维护节点表。

---

## 提示（ShowTips）

> 通过 `localPlayer.PlayerGui.ScreenGui` 调用。
> **适用场景：** 需要显示临时提示文字（操作反馈、状态提示等）时，优先使用此 API。

```lua
local screenGui = localPlayer.PlayerGui.ScreenGui
screenGui:ShowTips("消息内容", 2)   -- 参数：msg(string), duration(number 秒)
```

---

## EUIManager 查询方法

```lua
euiManager:GetRootNode()             → EUIRootNode (继承 EUINodeBase；屏幕根节点，❌ 永远不要对它调 RemoveFromParent)
euiManager:GetNodesByType(type)      → table
euiManager:GetDeviceResolution()     → Vector2.New
```

## 节点类型字符串常量

| NodeType | 对应类 |
|----------|--------|
| `"EUILayout"` | EUILayout |
| `"EUIButton"` | EUIButton |
| `"EUIImage"` | EUIImage |
| `"EUITextLabel"` | EUITextLabel |
| `"EUIRichTextLabel"` | EUIRichTextLabel |
| `"EUIProgressTimer"` | EUIProgressTimer |
| `"EUILoadingBar"` | EUILoadingBar |
| `"EUIListView"` | EUIListView |
| `"EUIListLayout"` | EUIListLayout（自动堆叠布局） |
| `"EUIGridLayout"` | EUIGridLayout（自动网格布局） |
| `"EUITableLayout"` | EUITableLayout（两级表格布局） |
| `"EUIInputField"` | EUIInputField |
| `"EUIClippingNode"` | EUIClippingNode |
| `"EUIEffect"` | EUIEffect |
| `"EUISceneNode"` | EUISceneNode（场景专属创建方法） |

> 📖 **`EUISceneNode`（场景/世界空间 UI）**：经 `game:GetService("SceneGui").EuiManager` / `SceneGui` 服务创建，不用 `PlayerGui.EuiManager`。本质是**屏幕空间 2D UI + 跟随 3D 锚点**——天然永远正对相机（**不要写 LookAt/朝向**）、Size 为屏幕像素（`AutoScaleEnabled` 默认 `true` 近大远小，设 `false` 后远近一致）、子节点用 `Vector2`。支持绑定 Unit socket、`Position`（Vector3 直写）、`MaxVisibleDistance` 距离剔除、无可视模型宿主降级、z<0 镜头背后自动隐藏。完整规范见 `api-scene-node.md`。

> ⚠️ **`EUIListView` ≠ `EUIListLayout`**：ListView 是带滚动/回弹的滚动列表控件；ListLayout 是给容器子节点自动排版的布局组件（对标 Roblox UIListLayout）。自动布局（ListLayout/GridLayout）详见 `api-layout.md`「自动布局容器」。

> 完整文档索引见 SKILL.md「参考文档索引」。
