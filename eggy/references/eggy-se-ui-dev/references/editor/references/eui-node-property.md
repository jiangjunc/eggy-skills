# 编辑器 EUI 节点类型和属性清单

属性名使用 PascalCase，通过 `EUINode:GetProperty(name)` / `EUINode:SetProperty(name, value)` 读写。

## 目录

- [值格式](#值格式)
- [可创建节点类型](#可创建节点类型)
- [公共属性](#公共属性)
- [各类型专属属性](#各类型专属属性)
- [用法](#用法)

## 值格式

| 值类型 | Lua 写法 | 示例 |
|---|---|---|
| `Bool` | `true` / `false` | `true` |
| `Int` | 整数 | `42` |
| `Float` | 小数 | `0.8` |
| `String` / `TextFontType` | 字符串 | `"文本"` |
| `Vector2` | 两个小数组成的 table | `{100.0, 200.0}` |
| `Vector4` | 四个小数组成的 table | `{0.0, 0.0, 0.0, 0.0}` |
| `Color` | RGBA 整数组成的 table | `{255, 255, 255, 255}` |

`GetProperty('Position')` / `GetProperty('Size')` / `GetProperty('Anchor')` 成功返回时用 `v[1]` / `v[2]` 读取，Color 用 `[1]` 至 `[4]` 读取 RGBA；不要用 `.x` / `.X`。节点或属性不可用时可能返回 nil，先判空再取分量。`CreateEUINode` 的位置和尺寸参数使用 `Vector2.New(x, y)` 对象，与属性数组格式不同；传 nil 分别使用默认 (0, 0) / (100, 100)。

## 可创建节点类型

以下类型可传给 `EUIService:CreateEUINode(unitType, parent, pos, size, name)`：

| unitType | 节点类型 |
|---|---|
| `EUILayout` | 布局容器 |
| `EUIButton` | 按钮 |
| `EUIImage` | 图片 |
| `EUIEffect` | 特效 |
| `EUIClippingNode` | 裁剪节点 |
| `EUIListView` | 列表视图 |
| `EUITextLabel` | 文本 |
| `EUIRichTextLabel` | 富文本 |
| `EUIInputField` | 输入框 |
| `EUITableLayout` | 表格布局 |
| `EUIListLayout` | 列表布局 |
| `EUIGridLayout` | 网格布局 |
| `EUISimpleRichTextLabel` | 简易富文本 |

`EUIRootNode` 与 `EUISceneNode` 不能通过 `CreateEUINode` 直接创建。

## 公共属性

以下属性定义在公共基类中。`EUIClippingNode` 当前不支持 `FlippedX`、`FlippedY`，其余类型均支持下表属性。

### 基础属性

| 名称 | 类型 | 示例值 | 说明 |
|---|---|---|---|
| `Name` | String | `"按钮1"` | 节点名称；与 `GetName()` 一致 |
| `Visible` | Bool | `true` | 是否显示 |
| `Position` | Vector2 | `{100.0, 200.0}` | 锚点在父节点局部坐标中的位置，左下原点、Y 向上 |
| `Anchor` | Vector2 | `{0.5, 0.5}` | 此值表示中心锚点；已有节点/预设应读回，不假定全部相同 |
| `FlippedX` | Bool | `false` | 水平翻转；`EUIClippingNode` 不支持 |
| `FlippedY` | Bool | `false` | 垂直翻转；`EUIClippingNode` 不支持 |
| `Size` | Vector2 | `{300.0, 100.0}` | 尺寸 |
| `Rotation` | Float | `12.0` | 旋转角度 |
| `Opacity` | Float | `0.8` | 透明度，范围 0.0～1.0；读回值按 8 位量化，不与写入值做精确相等比较 |
| `LocalZOrder` | Int | `10` | 同级显示层级 |

### 交互与事件属性

| 名称 | 类型 | 示例值 | 说明 |
|---|---|---|---|
| `TouchEnabled` | Bool | `true` | 是否响应触摸 |
| `TouchDragEnabled` | Bool | `false` | 是否允许拖动 |
| `TouchBeginAudio` | String | `""` | 按下音效资源 |
| `TouchEndAudio` | String | `""` | 抬起音效资源 |
| `TouchClickAudio` | String | `""` | 点击音效资源 |
| `TouchbeginEvent` | String | `"OnTouchBegin"` | 按下事件 |
| `ClickEvent` | String | `"OnClick"` | 点击事件 |
| `TouchendEvent` | String | `"OnTouchEnd"` | 抬起事件 |
| `LongtouchEvent` | String | `"OnLongTouch"` | 长按事件 |
| `ShowEvent` | String | `"OnShow"` | 显示事件 |
| `HideEvent` | String | `"OnHide"` | 隐藏事件 |

### 响应式布局属性

以下属性用于设置节点相对父节点的布局约束：

- 单侧约束：父节点变化时调整节点位置，节点尺寸不变。
- 同轴两侧约束：节点在该轴上随父节点拉伸。
- 普通节点默认约束左侧和底部，用于跟随父节点左下方定位。
- 画布默认约束四侧，因此宽高都会随父节点拉伸。且不可以被手动设置修改。
- 场景界面画布没有该属性。不可修改。

| 名称 | 类型 | 示例值 | 说明 |
|---|---|---|---|
| `TopAdaptMode` | EUIAdaptMode | `1` | 顶部约束模式：`0=None`、`1=Absolute`、`2=Percent` |
| `BottomAdaptMode` | EUIAdaptMode | `1` | 底部约束模式：`0=None`、`1=Absolute`、`2=Percent` |
| `LeftAdaptMode` | EUIAdaptMode | `1` | 左侧约束模式：`0=None`、`1=Absolute`、`2=Percent` |
| `RightAdaptMode` | EUIAdaptMode | `1` | 右侧约束模式：`0=None`、`1=Absolute`、`2=Percent` |
| `AnchorXAdaptMode` | EUIAnchorAdaptMode | `1` | 水平位置约束模式：`0=None`、`1=Percent`；启用时不能同时使用左侧或右侧约束 |
| `AnchorYAdaptMode` | EUIAnchorAdaptMode | `1` | 垂直位置约束模式：`0=None`、`1=Percent`；启用时不能同时使用顶部或底部约束 |

设置约束模式后应立即回读确认。例如让节点在水平方向随父节点拉伸：

```lua
local node = editor:GetService("EUIService"):FindFirstChild("面板")
if not node then return false end

if not node:SetProperty("LeftAdaptMode", 1) then return false end
if not node:SetProperty("RightAdaptMode", 1) then return false end
return {
    left = node:GetProperty("LeftAdaptMode"),
    right = node:GetProperty("RightAdaptMode"),
    leftMargin = node:GetProperty("LeftAdaption"),
    rightMargin = node:GetProperty("RightAdaption"),
    size = node:GetProperty("Size"),
}
```

约束模式的使用规则：

- `Top/Bottom/Left/RightAdaptMode = 1`：使用绝对距离约束。
- `Top/Bottom/Left/RightAdaptMode = 2`：使用相对父节点尺寸的比例约束。
- 同一轴只启用一个边缘时，节点尺寸保持不变；同时启用两个相对边缘时，节点尺寸随父节点变化，以同时保持两个边距。
- `AnchorX/AnchorYAdaptMode = 1`：使用节点当前水平或垂直位置建立比例约束。
- 同一轴上边缘约束优先。使用 `AnchorXAdaptMode` 前，应将 `LeftAdaptMode`、`RightAdaptMode` 设为 `0`；使用 `AnchorYAdaptMode` 前，应将 `TopAdaptMode`、`BottomAdaptMode` 设为 `0`。

### 常见布局选型

约束相对直接父节点，不一定相对屏幕。`Anchor` 是节点自身锚点，`AnchorX/YAdaptMode` 是相对父级的位置约束，两者不能混淆。以下是普通节点的布局建议，不用于手动修改画布约束。

| 场景 | 水平方向 | 垂直方向 | 尺寸策略 |
|---|---|---|---|
| 全屏遮罩、可拉伸底板 | 左右约束 | 上下约束 | 随父级覆盖，保持目标边距 |
| 居中弹窗 | 比例定位，关闭左右约束 | 比例定位，关闭上下约束 | 默认保持设计尺寸，较窄比例检查可用空间 |
| 右上关闭按钮 | 右侧绝对约束 | 顶部绝对约束 | 保持尺寸 |
| 顶栏、底栏 | 左右约束 | 仅约束顶部或底部 | 宽度拉伸，高度保持 |
| 内容列表 | 按内容区选择单侧或双侧约束 | 按内容区选择单侧或双侧约束 | 容器适配，子项通过布局或滚动承载 |

同轴比例定位与边缘约束不要混配；单侧约束保尺寸，双侧约束拉伸，比例定位不等于比例缩放。模式可能根据当前几何推导适配参数，设置后一起回读；未核实 `Adaption` 参数的单位、范围与可写性前，不凭名称猜测数值。

### HUD 适配经验

HUD 经验在通用默认适配规则之上按场景应用，不增加独立的操作或截图流程。用户明确需求、已有自定义布局优先于下表建议；API 限制与同轴约束冲突规则始终必须遵守。

| HUD 类型 | 推荐策略 | 重点避免 |
|---|---|---|
| 左上头像、血条、队伍信息 | 整组贴左上，头像保持尺寸，血条长度按设计控制 | 血条无限拉长，组内元素独立适配后散开 |
| 顶部比分、倒计时 | 整组水平比例居中，顶部固定边距 | 用固定左侧坐标凑居中，长屏偏移 |
| 右上小地图、菜单 | 整组贴右上，小地图保持宽高比 | 地图拉伸变形，地图与菜单挤占空间 |
| 左下摇杆、右下技能按钮 | 按操作区分组，贴对应下角，组内尺寸与间距稳定 | 长屏操作区过度分散，较窄屏左右区域重叠 |
| 底部快捷栏、道具栏 | 整组水平居中、贴底，内部用列表或网格布局 | 槽位逐个按屏幕比例定位，数量增加后溢出 |
| 中央准星 | 双轴比例居中，自身锚点居中，尺寸固定 | 准星拉伸或因自身锚点偏移 |
| 击杀提示、任务提示 | 锚定对应区域，限制内容宽度，按文本类型选择换行或截断 | 长文本遮挡准星、小地图或核心操作区 |
| 受击边框、全屏提示底图 | 四侧覆盖，关键图案与可拉伸底图分离 | 装饰变形，画面边缘留空 |

- **区域适配、组内稳定**：同组 HUD 优先挂到容器，由容器定位，组内保持局部关系；不要求每个子节点设置 Adapt。
- **视觉贴边不等于操作舒适**：信息 HUD 可贴边；摇杆、技能按钮保留操作空间，已有操作位置与用户自定义布局优先保留。
- **较窄比例看碰撞，长屏看分散**：检查左右区域是否侵入中央视野，操作区距离与提示阅读跨度是否过大；必要时调整区域布局，不逐个补坐标。
- **尺寸与位置分开适配**：分辨率变化不要求字号、图标、按钮同比变化；超宽屏不默认扩大血条、小地图和按钮。
- **安全区不靠猜测**：有已确认的安全区容器时依托该容器布局；否则保留设计边距，明确未验证刘海、圆角与真机操作体验。边距不能冒充安全区适配。

跨比例截图重点检查中央视野遮挡、边缘信息裁剪、操作区重叠；截图不能证明触控舒适性。验收触发与批次规则统一遵循主技能的“按改动范围触发多分辨率验收”。

## 各类型专属属性

### EUILayout

当前没有可用的派生 Property。

### EUIButton

| 名称 | 类型 | 示例值 | 说明 |
|---|---|---|---|
| `NormalImage` | String | `"official://image/10066"` | 常态图片 |
| `PressImage` | String | `"official://image/10066"` | 按下图片 |
| `DisableImage` | String | `"official://image/10066"` | 禁用图片 |
| `ButtonText` | String | `"确认"` | 按钮文字 |
| `ButtonTextFont` | TextFontType | `"hkxzyt_w9_gb.ttf"` | 按钮字体 |
| `ButtonTextFontSize` | Int | `42` | 按钮字号 |
| `ButtonTextColor` | Color | `{255, 255, 255, 255}` | 按钮文字颜色 |
| `ButtonNormalColor` | Color | `{255, 255, 255, 255}` | 常态颜色 |
| `ButtonPressColor` | Color | `{255, 255, 255, 255}` | 按下颜色 |
| `ButtonDisableColor` | Color | `{255, 255, 255, 255}` | 禁用颜色 |
| `StretchArea` | Vector4 | `{0.0, 0.0, 0.0, 0.0}` | 九宫格拉伸区域，分量顺序为上、下、左、右 |

### EUIImage

| 名称 | 类型 | 示例值 | 说明 |
|---|---|---|---|
| `Image` | String | `"official://image/10011"` | 图片资源 |
| `Color` | Color | `{255, 255, 255, 255}` | 图片颜色 |
| `StretchArea` | Vector4 | `{0.0, 0.0, 0.0, 0.0}` | 九宫格拉伸区域，分量顺序为上、下、左、右 |

### EUIEffect

| 名称 | 类型 | 示例值 | 说明 |
|---|---|---|---|
| `LoopPlay` | Bool | `true` | 是否循环播放 |
| `EffectId` | Int | `1` | 动效 ID |

### EUIClippingNode

| 名称 | 类型 | 示例值 | 说明 |
|---|---|---|---|
| `Inverted` | Bool | `false` | 是否反转裁剪 |
| `AlphaThreshold` | Float | `0.05` | Alpha 阈值，范围 0.0～1.0 |
| `ClippingImage` | String | `"official://image/11017"` | 蒙版图片 |
| `ClippingEnabled` | Bool | `true` | 是否开启裁剪 |

### EUIListView

| 名称 | 类型 | 示例值 | 说明 |
|---|---|---|---|
| `BackgroundOpacity` | Float | `1.0` | 背景透明度，范围 0.0～1.0 |
| `BackgroundImage` | String | `"official://image/11017"` | 背景图片；方形纯色图，适合叠色 |
| `ClippingEnabled` | Bool | `true` | 是否开启裁剪 |
| `BounceEnabled` | Bool | `true` | 是否开启反弹 |
| `ItemsMargin` | Int | `8` | 子项间距 |
| `ScrollDirection` | Int | `1` | 滚动方向：`1=Vertical`、`2=Horizontal` |
| `ListviewGravity` | Int | `0` | 对齐重心：`0=Left`、`1=Right`、`2=HorizontalCenter`、`3=Top`、`4=Bottom`、`5=VerticalCenter` |
| `ScrollEnabled` | Bool | `true` | 是否允许滚动 |

### 文本类共有属性

以下属性适用于 `EUITextLabel`、`EUIRichTextLabel`、`EUIInputField`、`EUISimpleRichTextLabel`：

| 名称 | 类型 | 示例值 | 说明 |
|---|---|---|---|
| `Text` | String | `"新文本"` | 文本内容 |
| `TextColor` | Color | `{255, 255, 255, 255}` | 文本颜色 |
| `FontSize` | Int | `42` | 字号 |
| `Font` | TextFontType | `"hkxzyt_w9_gb.ttf"` | 字体 |
| `OutlineEnabled` | Bool | `true` | 是否开启描边 |
| `OutlineColor` | Color | `{0, 0, 0, 255}` | 描边颜色 |
| `OutlineWidth` | Int | `2` | 描边宽度 |
| `OutlineOpacity` | Float | `1.0` | 描边透明度，范围 0.0～1.0 |
| `ShadowEnabled` | Bool | `true` | 是否开启阴影 |
| `ShadowColor` | Color | `{0, 0, 0, 255}` | 阴影颜色 |
| `ShadowOffset` | Vector2 | `{1.0, 1.0}` | 阴影偏移 |
| `ItalicEnabled` | Bool | `false` | 是否开启斜体 |
| `TextHorizontalAlignment` | Int | `1` | 水平对齐：`0=Left`、`1=Center`、`2=Right` |
| `TextVerticalAlignment` | Int | `1` | 垂直对齐：`0=Top`、`1=Center`、`2=Bottom` |

### EUITextLabel

当前没有额外的派生 Property。

### EUIRichTextLabel

| 名称 | 类型 | 示例值 | 说明 |
|---|---|---|---|
| `WrapWidth` | Int | `600` | 换行宽度 |
| `SingleLineMinWidth` | Int | `100` | 单行最小宽度 |
| `SingleLineMaxWidth` | Int | `600` | 单行最大宽度 |
| `WrapMaxHeight` | Int | `400` | 换行最大高度 |
| `WrapMinHeight` | Int | `40` | 换行最小高度 |
| `AutoSizeEnabled` | Bool | `true` | 是否自动缩小字号 |
| `MinFontSize` | Int | `12` | 最小字号 |
| `TextSpacing` | Int | `0` | 字间距 |
| `LineSpacing` | Int | `0` | 行间距 |
| `EnableMaxHeight` | Bool | `true` | 是否启用最大高度限制 |
| `ShrinkFontSizeStep` | Float | `1.0` | 字号缩小步长 |
| `OverflowPolicy` | Int | `2` | 溢出策略：`1=Culling`、`2=Ellipsis`、`3=AutoScroll` |
| `AutoScrollSpeed` | Float | `100.0` | 自动滚动速度 |
| `AutoScrollProgress` | Float | `0.0` | 自动滚动循环间距 |
| `ArrangeMode` | Int | `2` | 排列模式：`1=SingleLine`、`2=AutoWrap` |
| `EnableMaxWidth` | Bool | `true` | 是否启用最大宽度限制 |

### EUIInputField

| 名称 | 类型 | 示例值 | 说明 |
|---|---|---|---|
| `PlaceHolderText` | String | `"请输入内容"` | 占位文本 |

### EUITableLayout

| 名称 | 类型 | 示例值 | 说明 |
|---|---|---|---|
| `MajorAxis` | Int | `0` | 主轴模式：`0=RowMajor`、`1=ColumnMajor` |
| `AutoLayout` | Bool | `true` | 是否自动布局 |
| `FillEmptySpaceColumns` | Bool | `false` | 是否均分列空间 |
| `FillEmptySpaceRows` | Bool | `false` | 是否均分行空间 |
| `Padding` | Vector2 | `{10.0, 10.0}` | 横向、纵向间距 |
| `AutomaticSize` | Bool | `false` | 是否自动扩容 |

### EUIListLayout

| 名称 | 类型 | 示例值 | 说明 |
|---|---|---|---|
| `FillDirection` | Int | `1` | 填充方向：`0=Horizontal`、`1=Vertical` |
| `AutoLayout` | Bool | `true` | 是否自动布局 |
| `Padding` | Vector2 | `{10.0, 10.0}` | 横向、纵向间距 |
| `HorizontalAlignment` | Int | `1` | 水平对齐：`0=Left`、`1=Center`、`2=Right` |
| `VerticalAlignment` | Int | `1` | 垂直对齐：`0=Top`、`1=Center`、`2=Bottom` |
| `SortOrder` | Int | `0` | 排序依据：`0=LayoutOrder`、`1=Name` |
| `Wraps` | Bool | `false` | 是否允许换行 |
| `AutomaticSize` | Bool | `false` | 是否自动扩容 |

### EUIGridLayout

| 名称 | 类型 | 示例值 | 说明 |
|---|---|---|---|
| `FillDirection` | Int | `0` | 填充方向：`0=Horizontal`、`1=Vertical` |
| `AutoLayout` | Bool | `true` | 是否自动布局 |
| `CellSize` | Vector2 | `{100.0, 100.0}` | 单元尺寸 |
| `CellPadding` | Vector2 | `{10.0, 10.0}` | 单元间距 |
| `FillDirectionMaxCells` | Int | `4` | 主轴最大单元数；`0` 表示不限制 |
| `StartCorner` | Int | `0` | 起始角：`0=TopLeft`、`1=TopRight`、`2=BottomLeft`、`3=BottomRight` |
| `SortOrder` | Int | `0` | 排序依据：`0=LayoutOrder`、`1=Name` |
| `HorizontalAlignment` | Int | `1` | 水平对齐：`0=Left`、`1=Center`、`2=Right` |
| `VerticalAlignment` | Int | `1` | 垂直对齐：`0=Top`、`1=Center`、`2=Bottom` |
| `AutomaticSize` | Bool | `false` | 是否自动扩容 |

### EUISimpleRichTextLabel

| 名称 | 类型 | 示例值 | 说明 |
|---|---|---|---|
| `TextSpacing` | Int | `0` | 字间距 |
| `LineSpacing` | Int | `0` | 行间距 |
| `AutoSizeEnabled` | Bool | `true` | 是否自动缩小字号 |
| `MinFontSize` | Int | `12` | 最小字号 |
| `OverflowStrategy` | Int | `2` | 超框策略：`0=None`、`1=AutoWrap`、`2=Ellipsis`、`3=AutoScroll`、`4=HorizontalScroll` |
| `ResetSizePolicy` | Int | `1` | 尺寸重置策略：`0=AutoScroll`、`1=FitWidth`、`2=FitHeight` |

## 用法

```lua
local node = editor:GetService("EUIService"):FindFirstChild("按钮1")
if not node then return nil end

local ok = node:SetProperty("ButtonText", "确认")
return {
    ok = ok,
    value = node:GetProperty("ButtonText"),
}
```
