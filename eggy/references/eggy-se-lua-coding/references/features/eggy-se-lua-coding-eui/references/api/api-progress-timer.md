# EUIProgressTimer API 参考

> **类型**：`ui.eui.node.EUIProgressTimer`
> **继承**：`ui.eui.node.EUINodeBase`
>
> 环形/扇形进度节点，通过旋转填充图片来表示进度。常用于**技能 CD 冷却倒计时、圆形进度展示、时钟效果**等场景。与 `EUILoadingBar`（线性）互补。

---

## 创建方式

```lua
local timer = game:GetService("World"):CreateUnit("EUIProgressTimer", {
    Parent = parent,
    -- 其他公开属性……
})
```

### nodeInfo 常用字段

| 字段 | 类型 | 说明 |
|------|------|------|
| Position | Vector2 | 位置 |
| Size | Vector2 | 尺寸 |
| Image | String | 进度图片 `"official://image/{ID}"` |
| Percent | Float | 初始进度百分比（0~100） |
| Direction | Int | 填充方向标识 |
| Color | Color | 图片颜色叠加 |
| Opacity | number | 不透明度（0~1，1=完全不透明） |
| Visible | boolean | 是否可见 |

---

## 特有属性

| 属性 | 类型 | 说明 |
|------|------|------|
| Image | String | 进度图片 `"official://image/{ID}"` |
| Percent | Float | 当前进度百分比（0~100） |
| Direction | Int | 填充方向标识 |
| Color | Color | 颜色叠加 |

> 继承自 EUINodeBase 的通用属性（Position、Size、Opacity、TouchEnabled 等）、事件和动画方法见 `api-cheatsheet.md`「EUINodeBase 通用方法」。

---

## 专属方法

当前官方类型页面没有公开 EUIProgressTimer 专属函数；使用 `Percent`、`Image`、`Direction`、`Color` 属性直接读写。

## Direction 填充方向

当前公开类型页只说明 `Direction` 是 `Int`，默认 `0 (Normal)`，没有完整枚举整数映射。不要把它当作 `Enums.EasingDirection`；非默认方向应先在目标编辑器版本做最小探针。

---

## 使用示例

### 环形进度条（带背景）

```lua
local localPlayer = game:GetService("Players").LocalPlayer
local euiManager  = localPlayer.PlayerGui.EuiManager
local rootNode    = euiManager:GetRootNode()

local RING_SIZE = 100

-- 1) 背景层
local ringBg = game:GetService("World"):CreateUnit("EUIImage", { Parent = rootNode,
    Image    = "official://image/30014",               -- 环形背景 (128x128)
    Position = Vector2.New(200, 200),
    Size     = Vector2.New(RING_SIZE, RING_SIZE),
})

-- 2) 填充层（作为背景的子节点，Anchor=(0,0) 左下角对齐）
local cdRing = game:GetService("World"):CreateUnit("EUIProgressTimer", { Parent = ringBg,
    Image     = "official://image/30013",              -- 环形填充 (128x128)
    Anchor    = Vector2.New(0, 0),
    Position  = Vector2.New(0, 0),
    Size      = Vector2.New(RING_SIZE, RING_SIZE),
    Percent   = 0,                                     -- 初始空
    Direction = 0,                                     -- 官方默认 Normal
})

-- 更新进度
cdRing.Percent = 75  -- 75%
```

### 技能 CD 遮罩

```lua
-- 技能图标底图
local skillIcon = game:GetService("World"):CreateUnit("EUIImage", { Parent = rootNode,
    Position = Vector2.New(50, 50),
    Size     = Vector2.New(60, 60),
    Image    = "official://image/11084",
})

-- CD 遮罩（黑色扇形覆盖，Anchor=(0,0) 对齐技能图标）
local cdMask = game:GetService("World"):CreateUnit("EUIProgressTimer", { Parent = skillIcon,
    Anchor    = Vector2.New(0, 0),
    Position  = Vector2.New(0, 0),
    Size      = Vector2.New(60, 60),
    Image     = "official://image/30013",    -- 环形填充图
    Percent   = 0,        -- 0 = 无遮罩（CD 结束）
    Direction = 0,        -- 官方默认 Normal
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
local expBg = game:GetService("World"):CreateUnit("EUIImage", { Parent = rootNode,
    Image    = "official://image/30014",
    Position = Vector2.New(200, 200),
    Size     = Vector2.New(EXP_SIZE, EXP_SIZE),
})

-- 经验环填充
local expRing = game:GetService("World"):CreateUnit("EUIProgressTimer", { Parent = expBg,
    Anchor    = Vector2.New(0, 0),
    Position  = Vector2.New(0, 0),
    Size      = Vector2.New(EXP_SIZE, EXP_SIZE),
    Image     = "official://image/30013",
    Percent   = 75,         -- 75% 进度
    Direction = 0,
    Color     = Color.New(100, 180, 255, 255),
})

-- 更新进度
expRing.Percent = 80
```

---

## ⚠️ 注意事项

- `Percent` 范围是 **0~100**，不是 0~1。
- `Percent = 0` 时图片完全消失，`Percent = 100` 时图片完整显示。
- 技能 CD 常见写法：CD 开始时令 `Percent = 100`，随时间递减到 `0` 表示 CD 结束。
- ProgressTimer 同样只有**填充图**，无背景，如需背景请叠加 `EUIImage`。
