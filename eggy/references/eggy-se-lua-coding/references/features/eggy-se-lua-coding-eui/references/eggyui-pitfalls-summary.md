# EggyUI 易错点与纠正总结

> 本文件汇总自 `rules.md`、`api-cheatsheet.md` 等参考文档，集中整理所有易错点、禁止写法、正确做法和自查清单，便于快速查阅。

---

## 一、高频错误陷阱（NEVER → MUST）

来源：`api-cheatsheet.md` 高频错误陷阱表

| # | 错误写法（NEVER） | 正确写法（MUST） | 后果 |
|---|------------------|-----------------|------|
| T1 | `Position=(0,0)` 来"居中" | `Position=(sw/2, sh/2)`（默认 Anchor=(0.5,0.5)） | UI 对齐到左下角原点，不是居中 |
| T2 | `Image = "path/to/img"` 或裸数字 | `Image = "official://image/11017"`（String URI） | 图片资源无法按公开协议解析 |
| T3 | `game:GetService("EUIManager")` | `localPlayer.PlayerGui.EuiManager` | 服务不存在，报错 |
| T4 | 客户端通过 `StarterGui.EuiManager` 获取管理器 | `localPlayer.PlayerGui.EuiManager` | StarterGui 不能获取 EuiManager |
| T5 | `World:CreateUnit("RichTextLabel", ...)` 缩写类名 | `World:CreateUnit("EUIRichTextLabel", config)` | NodeType 必须使用完整类名 |
| T6 | `EUIManager:CreateInputField(...)` | `World:CreateUnit("EUIInputField", config)` | EUIManager 快捷构造器未公开 |
| T7 | `BackgroundColor = Color.New(...)` 在 Layout 上 | Layout 没有背景属性。用 **EUIImage 代替 Layout** 做带背景容器 | 属性不生效，无背景色 |
| T8 | 子元素布局只看 Position，忽略 Anchor 和 Size 的影响 | 计算实际边界：左边缘 = Position.x - Size.x/2，右边缘 = Position.x + Size.x/2 | 元素互相重叠 |
| T9 | 只需父容器时用 `EUIImage` + 设置可见图片/颜色 | 只做布局容器时用 `EUILayout`；需要背景色时才用 `EUIImage`，且图片用 `11017`+`Color` 明确指定 | 意外渲染出带颜色的圆形/方形底图，视觉突兀 |

---

## 二、坐标系与定位易错点

来源：`api-cheatsheet.md` 坐标系章节 + `rules.md`「6. 坐标系核心规则」

### 2.1 坐标原点
- **原点在屏幕左下角**，x 轴向右，y 轴向上（与 Web/移动端左上角原点不同）
- 子节点 Position 相对于**父节点左下角原点**（不是父节点中心）

### 2.2 Anchor 默认 (0.5, 0.5)
- Position 指向节点自身**中心点**的坐标
- 一般无需手动修改 Anchor

### 2.3 居中定位
| 场景 | 正确写法 | 错误写法 |
|------|---------|---------|
| 屏幕居中 | `Position = Vector2.New(sw/2, sh/2)` | ❌ `Position = Vector2.New(0, 0)` |
| 子节点在父节点居中 | `Position = Vector2.New(parentW/2, parentH/2)` | ❌ `Position = Vector2.New(0, 0)` |

### 2.4 子节点与父节点完全重叠
推荐写法：`Anchor=(0,0)` + `Position=(0,0)` + `Size=(parentW,parentH)`，让左下角对齐。

### 2.5 常见错误
- ❌ `Position=(0,0)` 不是居中，它把节点中心放在左下角 → 只有右上 1/4 可见
- ❌ 误以为子节点 `Position=(0,0)` 在父节点正中

### 2.6 高频场景：子节点居中速查

以下是最容易写错的三种场景，**每次生成代码前对照检查**：

| 场景 | 父节点尺寸 | 子节点正确 Position | 错误写法 |
|------|-----------|-------------------|---------|
| 弹窗标题文字 (Size = titleW x titleH) | panelW x panelH | `(panelW/2, panelH - titleH/2 - padding)` | ❌ `(0, panelH - 60)` 硬编码偏移，换字号即跑偏 |
| 按钮内文字标签 (Size = textW x textH) | btnW x btnH | `(btnW/2, btnH/2)` | ❌ `(0, 0)` → 文字在按钮左下角外面 |
| 面板内单个图标 (Size = iconW x iconH) | W x H | `(W/2, H/2)` | ❌ `(0, 0)` → 图标在面板左下角 |

**定位公式**（Anchor 默认 0.5,0.5）：
- **水平居中**：`x = parentW / 2`
- **顶部对齐留边**：`y = parentH - selfH / 2 - padding`（padding 为与顶边的距离）
- **底部对齐留边**：`y = selfH / 2 + padding`（padding 为与底边的距离）
- **垂直居中**：`y = parentH / 2`

**禁止写法**：
- ❌ `y = parentH - 60` — 硬编码像素偏移，自身尺寸变化后立即错位
- ❌ `x = 0` — 节点中心在左边缘，内容溢出到父节点外面

---

## 三、图片资源易错点

来源：`api-cheatsheet.md` 资源 ID 规范 + 自查清单 #9

### 3.1 图片属性必须为 String URI
涉及属性：`NormalImage`、`Image`、`PressImage`、`DisableImage`、`BackgroundImage`、`ClippingImage`
- ✅ `NormalImage = "official://image/14588"`
- ❌ `NormalImage = "btn"`（字符串）
- ❌ `Image = nil`

### 3.2 不要使用 Image = 0
当前公开类型是 `String`，数字 `0` 不符合契约：
- **纯色色块**：用 `11017`（正方形 120x120）+ `Color` 叠色 + 九宫格拉伸
- **透明背景**：`BackgroundImage = "official://image/11017"` + `BackgroundOpacity = 0`
- **临时占位**：使用预设表中已验证的占位图片 URI，不要违反公开类型传数字 `0`

### 3.3 图片尺寸与控件比例匹配
- 控件 Size 宽高比应与图片原始比例一致，避免变形
- 九宫格拉伸场景例外（必须设置 `StretchArea`）
- 图标类图片设正方形 Size（如 `80x80`）

### 3.4 资源 ID 禁止臆造
必须从预设文档查找实际 ID，禁止凭记忆写死。

---

## 四、向量与颜色构造

来源：`rules.md`「3. 向量与颜色必须用专用构造」+ 自查清单 #7

| 用途 | 正确构造 | 错误写法 |
|------|---------|---------|
| 位置、尺寸 | `Vector2.New(x, y)` / `Vector3.New(x, y, z)` | ❌ `{x, y}` table |
| 九宫格拉伸 | `Vector4.New(left, right, top, bottom)` | ❌ table |
| 颜色 | `Color.New(r, g, b, a)` | ❌ table |

---

## 五、运行端获取方式易错点

来源：`rules.md` 服务获取 + `api-services-managers.md`

| 场景 | 正确获取方式 | 注意事项 |
|------|------------|---------|
| 客户端创建 UI | `localPlayer.PlayerGui.EuiManager` | ⚠️ 大小写 `EuiManager`；**不要**通过 `StarterGui.EuiManager` 获取 |
| 服务端驱动玩家自定义 UI | 项目 RemoteEvent 通知客户端 | 客户端负责创建和更新 EUI；当前 StarterGui 无代理节点接口 |
| 场景 3D UI | `game:GetService("SceneGui")` | 使用两个公开的 SceneNode 构造函数 |
| CoreGui 显隐控制 | `game:GetService("StarterGui")` | realm 与枚举以当前官方类型页为准 |

---

## 六、Opacity（不透明度）易错点

来源：自查清单 #7、#13

### 6.1 Opacity 是不透明度，不是透明度
- **范围 0~1**：`1 = 完全不透明`，`0 = 完全透明`
- `Opacity` 属性 / `TweenOpacity(endOpacity, ...)` 同样使用 **0~1**
- ⚠️ 不要与 `Color.New(r, g, b, a)` 的 alpha（0~255）混淆，两者单位不同

### 6.2 隐藏节点不要只令 Opacity = 0
- ✅ `node.Visible = false` — 直接控制可见性
- ❌ `node.Opacity = 0` — 只是视觉透明，不能替代可见性状态

---

## 七、节点创建易错点

来源：`api-cheatsheet.md` 创建节点章节

### 7.1 统一使用 World:CreateUnit
- `World:CreateUnit(NodeType, config)`：`Parent`、`Position`、`Size` 与专属属性都放在 `config` 中。

### 7.2 不使用未公开快捷方法
- ❌ `EUIManager:CreateInputField` / `CreateRichTextLabel` / `CreateEUINode`
- ✅ `World:CreateUnit("EUIInputField", config)` / `World:CreateUnit("EUIRichTextLabel", config)`

### 7.3 NodeType 必须使用完整类名
- ✅ `"EUIRichTextLabel"`、`"EUIInputField"`
- ❌ `"RichTextLabel"`、`"InputField"`（缩写报错）

---

## 八、交互与触摸易错点

来源：自查清单 #1

- **TouchEnabled 必须显式设置**：交互节点必须设为 `true`，否则无法响应点击
- **SwallowTouchEnabled**：全屏遮罩等需要阻止触摸穿透的节点必须设置

---

## 九、Layout 无背景属性

来源：`api-cheatsheet.md` T7

- **Layout 没有 BackgroundColor 等背景属性**
- 需要带背景的容器时，**直接用 EUIImage 代替 Layout**
- EUIImage 同样支持 `AddChild`、`TouchEnabled`、`SwallowTouchEnabled` 等容器能力（唯一缺少 `ClippingEnabled`）

---

## 十、容器选型易错点

### 10.0 只需父容器时，不要用带可见图片的 EUIImage

**核心原则**：容器的选型由"是否需要可见背景"决定，不是由"能不能挂子节点"决定。

| 需求 | 正确选型 | 错误选型 |
|------|---------|---------|
| 仅作布局容器（无背景） | `EUILayout` | ❌ `EUIImage`（会渲染出意外的底图） |
| 带纯色/渐变背景的容器 | `EUIImage`，`Image = "official://image/11017"` + `Color` 明确指定 | ❌ `EUIImage` + 随意填 `Image = "official://image/11018"`（圆形）等预设图 |
| 带裁剪的容器 | `EUIClippingNode` | — |

**典型错误示例**：

```lua
-- ❌ 错误：用 EUIImage 做按钮父容器，却给它加了圆形底图和深色
local btnBg = game:GetService("World"):CreateUnit("EUIImage", { Parent = rootNode,
    Image = "official://image/11018",                          -- 圆形，会渲染出来！
    Color = Color.New(60, 60, 80, 200),    -- 深色半透明，视觉突兀
    ...
})
local btn = game:GetService("World"):CreateUnit("EUIButton", { Parent = btnBg, ... })

-- ✅ 正确：只需父容器，用 EUILayout
local btnContainer = game:GetService("World"):CreateUnit("EUILayout", { Parent = rootNode,
    Position = Vector2.New(x, y),
    Size     = Vector2.New(BTN_SIZE, BTN_SIZE),
})
local btn = game:GetService("World"):CreateUnit("EUIButton", { Parent = btnContainer, ... })

-- ✅ 正确：确实需要圆形背景，明确指定颜色和图片
local btnBg = game:GetService("World"):CreateUnit("EUIImage", { Parent = rootNode,
    Image = "official://image/11018",
    Color = Color.New(0, 0, 0, 120),  -- 明确的轻微暗底，符合设计意图
    ...
})
```

> ⚠️ 按钮预设图片（如 `10104`）本身已包含完整视觉，底下叠一个有颜色的圆形底图会在按钮边缘透出暗边，造成视觉突兀。

### 10.1 进度条/血条预设本身是完整视觉单元，不需要额外套底板

进度条预设（背景条 + 填充条）已经是完整的视觉设计，**不要再在外面套一个纯色方块作为"背景面板"**，否则会出现风格割裂（游戏风格条 + 纯黑方块）。

```lua
-- ❌ 错误：用黑色方块套住进度条，风格割裂
local panel = game:GetService("World"):CreateUnit("EUIImage", { Parent = rootNode,
    Image = "official://image/11017",
    Color = Color.New(20, 20, 40, 180),  -- 纯黑方块，与进度条风格不搭
    ...
})
local barBg = game:GetService("World"):CreateUnit("EUIImage", { Parent = panel, Image = "official://image/30004", ... })
local bar   = game:GetService("World"):CreateUnit("EUILoadingBar", { Parent = barBg, Image = "official://image/30003", ... })

-- ✅ 正确：进度条直接放到屏幕/父容器上，背景条本身就是背景
local barBg = game:GetService("World"):CreateUnit("EUIImage", { Parent = rootNode,
    Position = Vector2.New(sw / 2, sh * 0.35),
    Size     = Vector2.New(CHARGE_W, CHARGE_H),
    Image    = "official://image/30004",   -- 进度条背景，本身已有视觉
})
local bar = game:GetService("World"):CreateUnit("EUILoadingBar", { Parent = barBg,
    Anchor = Vector2.New(0, 0),
    Position = Vector2.New(0, 0),
    Size   = Vector2.New(CHARGE_W, CHARGE_H),
    Image  = "official://image/30003",
    ...
})
```

> 如果确实需要在进度条外增加提示文字区域，用 `EUILayout` 作为无背景父容器，而不是带颜色的 `EUIImage`。

---

## 十一、节点生命周期易错点

来源：自查清单 #2、#14、#15

### 10.1 临时 UI 必须及时销毁
Toast 等临时节点用完后调 `RemoveFromParent()` 清理。

### 10.2 节点销毁后防止动画操作
`RemoveFromParent` 后定时器回调仍会触发，操作已释放的 C++ 对象会报 `'underlying c++ object is already released'`。

**解决方案**：
1. 使用 `destroyed` 标志位守卫
2. 确保销毁等待时间 > 动画时长
3. 用 `Visible = false` 复用代替销毁

### 10.3 高频 UI 考虑复用
频繁创建/销毁的 UI（飘字、伤害数字、拾取提示等），应复用节点（`Visible` 控制显隐 + 公开属性重置参数），避免反复 `CreateUnit` + `RemoveFromParent`。

### 10.4 根节点禁止销毁
`euiManager:GetRootNode()` 返回的屏幕根节点，**永远不要**对它调 `RemoveFromParent()`。

---

## 十一、按钮文字处理易错点

来源：自查清单 #10

| 按钮类型 | 正确做法 | 错误做法 |
|---------|---------|---------|
| 图标按钮（关闭/加号等） | 直接用图标图片，不加文字 | ❌ 在图标上叠文字 |
| 纯色/简洁底图按钮 | 可在按钮上叠加 TextLabel 子节点 | — |
| 复杂图案/纹理按钮 | 文字作为**独立 TextLabel** 放在按钮上方或下方 | ❌ 在复杂图案上叠加文字 |

---

## 十二、分辨率适配易错点

来源：`api-cheatsheet.md`「动态分辨率」+ `rules.md` + 自查清单 #11

- 位置计算必须基于 `euiManager:GetDeviceResolution()` 的动态值
- ❌ 禁止硬编码屏幕尺寸（如 `1920`、`1080`）
- 面板尺寸可固定（如 `720x580`），但**位置必须动态居中**
- 核心交互元素最小触控面积建议 `80x80`

---

## 十三、颜色值范围

来源：`rules.md` 颜色范围 + 自查清单 #4

- 颜色值统一使用 **0~255**

---

## 十四、Package UI 扩展组件

来源：`api-services-managers.md` `CreatePackageUIModuleNode` + 自查清单 #3

- `EUIProgressBar` 等扩展组件通过 `CreatePackageUIModuleNode` 创建
- EggyUI 无原生 Slider 控件，用 `EUIProgressBar` 替代

---

## 十五、自查清单速查（生成代码前必查）

| # | 检查项 | 核心要点 |
|---|--------|---------|
| 1 | TouchEnabled | 交互节点必须显式设为 `true` |
| 2 | 临时 UI 销毁 | 用完调 `RemoveFromParent` |
| 3 | Package UI | 扩展组件用 `CreatePackageUIModuleNode` 创建 |
| 4 | 颜色范围 | 颜色值统一使用 0~255 |
| 5 | 完整类名 | `"EUIRichTextLabel"` 不可缩写 |
| 6 | 子节点坐标系 | Position 相对父节点左下角，居中用 `(parentW/2, parentH/2)` |
| 7 | Opacity 是不透明度 | 1=不透明，0=透明（范围 0~1，属性/TweenOpacity 同理） |
| 8 | Image 使用 URI | 不用数字 0；纯色可用 `official://image/11017` + Color |
| 9 | 图片比例匹配 | 控件 Size 宽高比与图片原始比例一致 |
| 10 | 按钮文字 | 复杂图案按钮不叠字，纯色按钮可叠字 |
| 11 | 动态分辨率 | 不硬编码屏幕尺寸，用 `GetDeviceResolution()` |
| 12 | Anchor 默认值 | (0.5,0.5)，重叠时用 Anchor=(0,0)+Position=(0,0) |
| 13 | 隐藏用 Visible | 不用 `Opacity = 0` 冒充隐藏 |
| 14 | 销毁后防操作 | 标志位守卫或确保等待 > 动画时长 |
| 15 | 高频 UI 复用 | 用 `Visible` 控制显隐，避免反复创建销毁 |

---

## 16. 视觉风险类需求请先走 HTML 预览先行流程

> 📌 当用户的 UI 需求**含视觉风险信号**(暗色/亮色主题、调试面板、复刻参考截图、3+ 元素的复合面板等)时,**不要直接出 Lua**,先走 HTML 预览流程与用户对齐视觉。

**为什么**:文字描述风格("暗色科技""参考某截图")信息折损严重,GM 面板暗色书签风的实证显示直接出 Lua 平均要 3+ 轮试错才能视觉达标;通过 HTML 中介稿,1~2 轮即可拍板。

**触发条件**:见 [`workflows/html-preview-flow.md`](./workflows/html-preview-flow.md) 顶部的"何时触发"矩阵(关键词清单 + 复杂度阈值)。

**附带的 EUI 陷阱警示**:写 HTML→Lua 翻译阶段的"色块按钮"代码前,**MUST** 先查 [`api/eui-fact-check.md`](./api/eui-fact-check.md) —— `EUIButton` 通用 `SetColor`/`Color` 静默失败：纯色色块按钮用 `EUIImage + TouchEnabled + OnClicked` 模式；给现有按钮图染色则用三态字段 `ButtonNormalColor`/`ButtonPressColor`/`ButtonDisableColor`（见 [`api-button.md`](./api/api-button.md)）。

