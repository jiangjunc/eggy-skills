# EUIImage API 参考

> `ui.eui.node.EUIImage` 继承自 `EUINodeBase`。通过 `game:GetService("World"):CreateUnit("EUIImage", {Parent=..., ...})` 创建。

## ✅ 已验证可用模式(必读)

> 📌 `EUIImage` 拥有 `Color` 叠色属性（另有 `EUILoadingBar` / `EUIProgressTimer` 也有 `Color`；`EUIButton` 没有通用 `Color`）。结合 `TouchEnabled + OnClicked`,可作为"色块按钮"的天然载体。
>
> ⭐ **暗色面板 / 调试面板 / 自定义风格按钮的标准做法** = `EUIImage` + `Color = Color.New(...)` + `TouchEnabled = true` + `OnClicked`。`EUIButton` 的通用 `Color` 无效（见 [`api-button.md` § 按钮染色用法](./api-button.md#按钮染色用法必读)），但需注意 `EUIButton` **另有三态染色字段** `ButtonNormalColor`/`ButtonPressColor`/`ButtonDisableColor` 可用——给现有按钮图染色用三态字段，纯色色块当按钮才用 `EUIImage`。
>
> 详细见 [`eui-fact-check.md` § fact-1](./eui-fact-check.md#fact-1-euiimagecolor-属性生效) 与 [§ fact-2](./eui-fact-check.md#fact-2-euiimage-当作色块按钮可点击);可复用工具函数见 [`eui-fact-check.md` § fact-3](./eui-fact-check.md#fact-3-_createcolorbtn-工具函数推荐复用)。

## ⚠️ 关键约束

- `Image` 用**资产协议 URI** `"official://image/{ID}"`（预设表的数字 ID 即末尾 `{ID}`）。裸名/路径字符串无效
- 图片 ID 来源：先查 `presets/ui-*-presets.md` 精选表，无命中再查全量索引 [`../presets/eui_img_presets/_索引.md`](../presets/eui_img_presets/_索引.md)（按 Class 分类）
- **`Image = 0` 会渲染默认占位纹理**，通常不是期望效果。应优先从预设文档查找合适资源 ID；纯色色块用 `Image = "official://image/11017"`（正方形 120×120）+ `Color` 叠色 + 九宫格拉伸实现；遮罩层推荐用 `"official://image/14588"`（渐变半透背景）。若确实需要临时占位，可用 `0` 但**必须**加 `-- TODO: 替换为实际资源ID` 注释提醒开发者
- 当 Image 作为背景并需要自适应尺寸时，使用 `StretchArea`（九宫格）

## 专属属性

| 属性 | 类型 | 说明 |
|------|------|------|
| Image | String | 图片资产 URI `"official://image/{ID}"`（**必填**） |
| Color | Color | 叠加颜色 |
| StretchArea | Vector4 | 九宫格拉伸区域 `Vector4.New(top, bottom, left, right)`（上、下、左、右） |
| StretchAreaPercentEnabled | Bool | 拉伸区域是否按百分比计算 |

> 专属属性一律**直读直写**：写用 `img.Image = "official://image/15056"`、`img.Color = Color.New(255,0,0,255)`；读用 `local c = img.Color`、`local url = img.Image`。
>
> 继承自 EUINodeBase 的通用属性（Position、Size、Opacity、TouchEnabled 等）、事件和动画方法见 `api-cheatsheet.md`「EUINodeBase 通用方法」。色块按钮用的 `OnClicked` 即来自这里。

## 使用示例

```lua
local localPlayer = game:GetService("Players").LocalPlayer
local world       = game:GetService("World")
local rootNode    = localPlayer.PlayerGui.EuiManager:GetRootNode()

-- 普通图片
local icon = world:CreateUnit("EUIImage", {
    Parent   = rootNode,
    Image    = "official://image/11084",
    Position = Vector2.New(100, 100),
    Size     = Vector2.New(100, 100),
})

-- 九宫格弹窗背景（自适应尺寸不变形）
local popupBg = world:CreateUnit("EUIImage", {
    Parent      = rootNode,
    Image       = "official://image/16347",
    Position    = Vector2.New(480, 270),
    Size        = Vector2.New(800, 400),
    StretchArea = Vector4.New(40, 40, 40, 40),
})

-- 遮罩层（吞噬触摸防穿透）
local mask = world:CreateUnit("EUIImage", {
    Parent              = rootNode,
    Image               = "official://image/14588",
    Position            = Vector2.New(480, 270),
    Size                = Vector2.New(960, 540),
    Opacity             = 0.7,
    TouchEnabled        = true,
    SwallowTouchEnabled = true,
})

-- 动态换图
icon.Image = "official://image/15056"  -- 切换为乐园币图标

-- 叠加颜色
icon.Color = Color.New(255, 0, 0, 255)  -- 红色叠加
```