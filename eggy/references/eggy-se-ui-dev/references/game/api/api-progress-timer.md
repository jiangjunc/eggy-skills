# EUIProgressTimer API 参考

> **类型**：`ui.eui.node.EUIProgressTimer`
> **继承**：`ui.eui.node.EUINodeBase`
>
> 环形/扇形进度节点，通过旋转填充图片来表示进度。常用于**技能 CD 冷却倒计时、圆形进度展示、时钟效果**等场景。与 `EUILoadingBar`（线性）互补。

**目录**

- 创建方式
- 特有属性
- 使用示例
- ⚠️ 注意事项

---

## 创建方式

```lua
local world = game:GetService("World")
local timer = world:CreateUnit("EUIProgressTimer", {
    Parent   = parentNode,
    Position = Vector2.New(x, y),
    Size     = Vector2.New(w, h),
    -- 专属属性见下方
})
```

### descriptor 常用字段

| 字段 | 类型 | 说明 |
|------|------|------|
| Parent | EUINodeBase | 父节点（必填） |
| Position | Vector2 | 位置 |
| Size | Vector2 | 尺寸 |
| Image | String | 进度图片 `"official://image/{ID}"` |
| Percent | Float | 初始进度百分比（0~100） |
| Direction | EUIProgressDirection | 填充方向（顺时针/逆时针，取值表见 `api-loading-bar.md`「填充方向枚举」） |
| Color | Color | 图片颜色叠加 |
| Opacity | number | 不透明度（0~1，1=完全不透明） |
| Visible | boolean | 是否可见 |

---

## 特有属性

| 属性 | 类型 | 说明 |
|------|------|------|
| Image | String | 进度图片 `"official://image/{ID}"` |
| Percent | Float | 当前进度百分比（0~100） |
| Direction | EUIProgressDirection | 填充方向（顺时针 / 逆时针） |
| Color | Color | 颜色叠加 |

> 特有属性一律**直读直写**：写用 `ring.Percent = 75`、`ring.Image = "official://image/{ID}"`、`ring.Direction = Enums.EUIProgressDirection.Reverse`、`ring.Color = Color.New(255,255,255,255)`；读用 `local p = ring.Percent`。
>
> 继承自 EUINodeBase 的通用属性（Position、Size、Opacity、TouchEnabled 等）、事件和动画方法见 `api-cheatsheet.md`「EUINodeBase 通用方法」。
>
> **枚举取值**：`Direction` 的类型 `EUIProgressDirection` 见 `api-loading-bar.md`「填充方向枚举」一处成表。本节点上 `Enums.EUIProgressDirection.Normal` = 顺时针，`Enums.EUIProgressDirection.Reverse` = 逆时针。

---

## 使用示例

### 环形进度条（带背景）

```lua
local localPlayer = game:GetService("Players").LocalPlayer
local world       = game:GetService("World")
local rootNode    = localPlayer.PlayerGui.EuiManager:GetRootNode()

local RING_SIZE = 100

-- 1) 背景层
local ringBg = world:CreateUnit("EUIImage", {
    Parent   = rootNode,
    Image    = "official://image/30014",
    Position = Vector2.New(200, 200),
    Size     = Vector2.New(RING_SIZE, RING_SIZE),
})

-- 2) 填充层（作为背景的子节点，Anchor=(0,0) 左下角对齐）
local cdRing = world:CreateUnit("EUIProgressTimer", {
    Parent    = ringBg,
    Image     = "official://image/30013",
    Anchor    = Vector2.New(0, 0),
    Position  = Vector2.New(0, 0),
    Size      = Vector2.New(RING_SIZE, RING_SIZE),
    Percent   = 0,
    Direction = Enums.EUIProgressDirection.Normal,
})

-- 更新进度
cdRing.Percent = 75  -- 75%
```

### 技能 CD 遮罩（顺时针扫描）

```lua
-- 技能图标底图
local skillIcon = world:CreateUnit("EUIImage", {
    Parent   = rootNode,
    Position = Vector2.New(50, 50),
    Size     = Vector2.New(60, 60),
    Image    = "official://image/16351",
})

-- CD 遮罩（黑色扇形覆盖，Anchor=(0,0) 对齐技能图标）
local cdMask = world:CreateUnit("EUIProgressTimer", {
    Parent    = skillIcon,
    Anchor    = Vector2.New(0, 0),
    Position  = Vector2.New(0, 0),
    Size      = Vector2.New(60, 60),
    Image     = "official://image/30013",
    Percent   = 0,
    Direction = Enums.EUIProgressDirection.Normal,
    Color     = Color.New(0, 0, 0, 180),
})

-- 开始 CD（5 秒）
local cdTotal = 5
local elapsed = 0
-- 每帧更新（示意）：
-- elapsed = elapsed + deltaTime
-- cdMask.Percent = (1 - elapsed / cdTotal) * 100
```

### 圆形进度展示（蓝色经验环，带背景）

```lua
local EXP_SIZE = 100

-- 背景环
local expBg = world:CreateUnit("EUIImage", {
    Parent   = rootNode,
    Image    = "official://image/30014",
    Position = Vector2.New(200, 200),
    Size     = Vector2.New(EXP_SIZE, EXP_SIZE),
})

-- 经验环填充
local expRing = world:CreateUnit("EUIProgressTimer", {
    Parent    = expBg,
    Anchor    = Vector2.New(0, 0),
    Position  = Vector2.New(0, 0),
    Size      = Vector2.New(EXP_SIZE, EXP_SIZE),
    Image     = "official://image/30013",
    Percent   = 75,
    Direction = Enums.EUIProgressDirection.Normal,
    Color     = Color.New(100, 180, 255, 255),
})

expRing.Percent = 80
```

---

## ⚠️ 注意事项

- `Percent` 范围是 **0~100**，不是 0~1。
- `Percent = 0` 时图片完全消失，`Percent = 100` 时图片完整显示。
- 技能 CD 常见写法：CD 开始时 `ring.Percent = 100`，随时间递减到 `0` 表示 CD 结束。
- ProgressTimer 同样只有**填充图**，无背景，如需背景请叠加 `EUIImage`。
