# EUIClippingNode API 参考

> **类型**：`ui.eui.node.EUIClippingNode`
> **继承**：`ui.eui.node.EUINodeBase`
>
> 图片蒙版裁切节点。与 Layout 的矩形裁切不同，ClippingNode 使用**任意图片的 Alpha 通道**作为裁切形状，可实现圆形头像、异形遮罩等效果。

---

## 创建方式

```lua
local clipNode = game:GetService("World"):CreateUnit("EUIClippingNode", {
    Parent = parent,
    -- 其他公开属性……
})
```

### nodeInfo 常用字段

| 字段 | 类型 | 说明 |
|------|------|------|
| Position | Vector2 | 位置 |
| Size | Vector2 | 尺寸 |
| ClippingEnabled | boolean | 是否启用裁切，默认 true |
| ClippingImage | String | 蒙版图片 `"official://image/{ID}"` |
| AlphaThreshold | Float | Alpha 阈值（0~1），低于此值的像素被裁掉 |
| Inverted | boolean | 反转裁切区域（保留透明区域，裁掉不透明区域） |
| Opacity | number | 不透明度（0~1，1=完全不透明） |
| Visible | boolean | 是否可见 |

---

## 特有属性

| 属性 | 类型 | 说明 |
|------|------|------|
| ClippingEnabled | Bool | 是否启用裁切 |
| ClippingImage | String | 蒙版图片 `"official://image/{ID}"` |
| AlphaThreshold | Float | Alpha 阈值（0~1），低于此值的区域被裁切 |
| Inverted | Bool | 是否反转裁切区域 |

> 继承自 EUINodeBase 的通用属性（Position、Size、Opacity、TouchEnabled 等）、事件和动画方法见 `api-cheatsheet.md`「EUINodeBase 通用方法」。

---

## 专属方法

当前官方类型页面没有公开 EUIClippingNode 专属函数；使用 `ClippingEnabled`、`ClippingImage`、`AlphaThreshold`、`Inverted` 属性直接读写。

## 使用示例

### 圆形头像裁切

```lua
local localPlayer = game:GetService("Players").LocalPlayer
local euiManager  = localPlayer.PlayerGui.EuiManager
local rootNode    = euiManager:GetRootNode()

-- 创建圆形裁切节点
local avatarClip = game:GetService("World"):CreateUnit("EUIClippingNode", { Parent = rootNode,
    Position        = Vector2.New(100, 100),
    Size            = Vector2.New(80, 80),
    ClippingEnabled = true,
    ClippingImage   = "official://image/11018",   -- 已验证的圆形图片
    AlphaThreshold  = 0.5,
})

-- 在裁切节点内放置头像图片（会被蒙版裁成圆形）
local avatar = game:GetService("World"):CreateUnit("EUIImage", { Parent = avatarClip,
    Position = Vector2.New(0, 0),
    Size     = Vector2.New(80, 80),
    Image    = avatarImageUri,  -- 调用方提供已验证的头像图片 URI
})
```

### 反转裁切（"挖洞"效果）

```lua
local holeClip = game:GetService("World"):CreateUnit("EUIClippingNode", { Parent = rootNode,
    Position        = Vector2.New(200, 200),
    Size            = Vector2.New(200, 200),
    ClippingImage   = "official://image/11018",  -- 已验证的圆形图片
    Inverted        = true,    -- 反转：圆形内部透明，外部显示
})
```

---

## ⚠️ 注意事项

- `ClippingImage` 使用图片的 **Alpha 通道**决定裁切区域，不透明区域（Alpha > AlphaThreshold）显示，透明区域被裁切。
- `AlphaThreshold` 默认通常为 0，即只要有任何不透明度就显示；提高此值可让边缘更锐利。
- `Inverted = true` 时效果相反，常用于制作"聚光灯"或"高亮引导"遮罩。
