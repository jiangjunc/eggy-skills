# EUILoadingBar API 参考

> **类型**：`ui.eui.node.EUILoadingBar`
> **继承**：`ui.eui.node.EUINodeBase`
>
> 线性进度条节点，通过填充图片实现从一端到另一端的进度显示。常用于**血条、加载条、经验条**等线性进度场景。

**目录**

- 创建方式
- 特有属性
- 填充方向枚举（EUIProgressDirection）
- 使用示例
- ⚠️ 注意事项

---

## 创建方式

```lua
local world = game:GetService("World")
local bar = world:CreateUnit("EUILoadingBar", {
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
| Image | String | 进度条填充图片 `"official://image/{ID}"` |
| Percent | Float | 初始进度百分比（0~100） |
| Direction | EUIProgressDirection | 填充方向（取值表见下方「填充方向枚举」） |
| Color | Color | 图片颜色叠加 |
| Opacity | number | 不透明度（0~1，1=完全不透明） |
| Visible | boolean | 是否可见 |

---

## 特有属性

| 属性 | 类型 | 说明 |
|------|------|------|
| Image | String | 进度条填充图片 `"official://image/{ID}"` |
| Percent | Float | 当前进度百分比（0~100） |
| Direction | EUIProgressDirection | 填充方向 |
| Color | Color | 颜色叠加 |

> 特有属性一律**直读直写**：写用 `bar.Percent = 75`、`bar.Image = "official://image/{ID}"`、`bar.Direction = Enums.EUIProgressDirection.Reverse`、`bar.Color = Color.New(255,255,255,255)`；读用 `local p = bar.Percent`。
>
> 继承自 EUINodeBase 的通用属性（Position、Size、Opacity、TouchEnabled 等）、事件和动画方法见 `api-cheatsheet.md`「EUINodeBase 通用方法」。

---

## 填充方向枚举（EUIProgressDirection）

> `Direction` 的取值，全 SDK 共用一处成表（`EUIProgressTimer` 的 `Direction` 同为此类型，回查此处）。赋值用 `Enums.EUIProgressDirection.<名称>`，不写裸数值。

| 值 | 名称 | 描述 |
|----|------|------|
| 0 | Normal | 正向（默认） |
| 1 | Reverse | 反向 |

> 在 `EUILoadingBar` 上：`Normal` = 从左到右，`Reverse` = 从右到左。在 `EUIProgressTimer` 上：`Normal` = 顺时针，`Reverse` = 逆时针。

---

## 使用示例

### 基础血条（带背景）

```lua
local localPlayer = game:GetService("Players").LocalPlayer
local world       = game:GetService("World")
local rootNode    = localPlayer.PlayerGui.EuiManager:GetRootNode()

local BAR_W, BAR_H = 400, 32

-- 1) 背景层
local hpBg = world:CreateUnit("EUIImage", {
    Parent   = rootNode,
    Image    = "official://image/30008",
    Position = Vector2.New(760, 600),
    Size     = Vector2.New(BAR_W, BAR_H),
})

-- 2) 填充层（作为背景的子节点，Anchor=(0,0) 左下角对齐）
local hpBar = world:CreateUnit("EUILoadingBar", {
    Parent    = hpBg,
    Image     = "official://image/30007",
    Anchor    = Vector2.New(0, 0),
    Position  = Vector2.New(0, 0),
    Size      = Vector2.New(BAR_W, BAR_H),
    Percent   = 100,
    Direction = Enums.EUIProgressDirection.Normal,
})

-- 更新血量（HP 为当前值，MaxHP 为最大值）
local function UpdateHP(hp, maxHP)
    hpBar.Percent = hp / maxHP * 100
end

UpdateHP(75, 100)  -- 设为 75%
```

### 经验条（带颜色）

```lua
local expBar = world:CreateUnit("EUILoadingBar", {
    Parent    = rootNode,
    Position  = Vector2.New(50, 100),
    Size      = Vector2.New(400, 20),
    Image     = "official://image/30001",
    Percent   = 60,
    Color     = Color.New(100, 200, 255, 255),
})
```

### 倒计时加载条（从右到左）

```lua
local timerBar = world:CreateUnit("EUILoadingBar", {
    Parent    = rootNode,
    Position  = Vector2.New(100, 200),
    Size      = Vector2.New(200, 25),
    Image     = "official://image/30003",
    Percent   = 100,
    Direction = Enums.EUIProgressDirection.Reverse,
})
```

---

## ⚠️ 注意事项

- `Percent` 范围是 **0~100**，不是 0~1。
- LoadingBar 只有**填充图**，没有背景图层，如需背景请额外创建 `EUIImage` 叠在下方。
- 颜色叠加（`Color`）与图片原色相乘，设为白色 `(255,255,255,255)` 时不改变原色。
