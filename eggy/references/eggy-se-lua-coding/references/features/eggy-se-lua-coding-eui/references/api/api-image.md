# EUIImage API 参考

> `ui.eui.node.EUIImage` 继承自 `EUINodeBase`。使用 `World:CreateUnit("EUIImage", nodeInfo)` 创建，并在 `nodeInfo.Parent` 指定父节点。

## ✅ 已验证可用模式(必读)

> 📌 `EUIImage` 公开 `Color` 属性。结合 `TouchEnabled + OnClicked`,可作为"色块按钮"的天然载体。
>
> ⭐ **暗色面板 / 调试面板 / 自定义风格按钮的标准做法** = `EUIImage` + `Color = Color.New(...)` + `TouchEnabled = true` + `OnClicked` —— **而不是** `EUIButton`(后者不支持染色,见 [`api-button.md` § 已验证陷阱](./api-button.md#-已验证陷阱必读))，但需注意 `EUIButton` **另有三态染色字段** `ButtonNormalColor`/`ButtonPressColor`/`ButtonDisableColor` 可用——给现有按钮图染色用三态字段，纯色色块当按钮才用 `EUIImage`。
>
> 详细见 [`eui-fact-check.md` § fact-2](./eui-fact-check.md#fact-2--公开属性直接读写) 与 [§ fact-4](./eui-fact-check.md#fact-4--按钮染色与自定义色块按钮)。

## ⚠️ 关键约束

- `Image` 用**资产协议 URI** `"official://image/{ID}"`（预设表的数字 ID 即末尾 `{ID}`）。裸名/路径字符串无效
- 不要使用 `Image = 0`；当前公开类型是 `String`。应从预设或资产文档选择已验证 URI。纯色色块可用 `Image = "official://image/11017"` + `Color` 叠色 + 九宫格拉伸实现
- 当 Image 作为背景并需要自适应尺寸时，使用 `StretchArea`（九宫格）

## 专属属性

| 属性 | 类型 | 说明 |
|------|------|------|
| Image | String | 图片资产 URI `"official://image/{ID}"`（**必填**） |
| Color | Color | 叠加颜色 |
| StretchArea | Vector4 | 九宫格拉伸区域 `Vector4.New(left, top, right, bottom)` |
| StretchAreaPercentEnabled | Bool | 拉伸区域是否按百分比计算 |

> 继承自 EUINodeBase 的通用属性（Position、Size、Opacity、TouchEnabled 等）、事件和动画方法见 `api-cheatsheet.md`「EUINodeBase 通用方法」。

## 专属方法

当前官方类型页面没有公开 EUIImage 专属函数；图片、颜色与拉伸区域均通过公开属性直接读写。

## 使用示例

```lua
local localPlayer = game:GetService("Players").LocalPlayer
local playerGui   = localPlayer.PlayerGui
local euiManager  = playerGui.EuiManager
local rootNode    = euiManager:GetRootNode()

-- 普通图片
local icon = game:GetService("World"):CreateUnit("EUIImage", { Parent = rootNode,
    Image    = "official://image/11084",  -- 纯色圆形底图
    Position = Vector2.New(100, 100),
    Size     = Vector2.New(100, 100),
})

-- 九宫格弹窗背景（自适应尺寸不变形）
local popupBg = game:GetService("World"):CreateUnit("EUIImage", { Parent = rootNode,
    Image       = "official://image/16347",  -- 蛋仔确认弹窗
    Position    = Vector2.New(480, 270),
    Size        = Vector2.New(800, 400),
    StretchArea = Vector4.New(40, 40, 40, 40),
})

-- 遮罩层（吞噬触摸防穿透）
local mask = game:GetService("World"):CreateUnit("EUIImage", { Parent = rootNode,
    Image               = "official://image/14588",  -- 渐变半透背景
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
