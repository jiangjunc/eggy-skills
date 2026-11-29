# EUILoadingBar API 参考

> **类型**：`ui.eui.node.EUILoadingBar`
> **继承**：`ui.eui.node.EUINodeBase`
>
> 线性进度条节点，通过填充图片实现从一端到另一端的进度显示。常用于**血条、加载条、经验条**等线性进度场景。

---

## 创建方式

```lua
local bar = game:GetService("World"):CreateUnit("EUILoadingBar", {
    Parent = parent,
    -- 其他公开属性……
})
```

### nodeInfo 常用字段

| 字段 | 类型 | 说明 |
|------|------|------|
| Position | Vector2 | 位置 |
| Size | Vector2 | 尺寸 |
| Image | String | 进度条填充图片 `"official://image/{ID}"` |
| Percent | Float | 初始进度百分比（0~100） |
| Direction | Int | 填充方向（见下方说明） |
| Color | Color | 图片颜色叠加 |
| Opacity | number | 不透明度（0~1，1=完全不透明） |
| Visible | boolean | 是否可见 |

---

## 特有属性

| 属性 | 类型 | 说明 |
|------|------|------|
| Image | String | 进度条填充图片 `"official://image/{ID}"` |
| Percent | Float | 当前进度百分比（0~100） |
| Direction | Int | 填充方向 |
| Color | Color | 颜色叠加 |

> 继承自 EUINodeBase 的通用属性（Position、Size、Opacity、TouchEnabled 等）、事件和动画方法见 `api-cheatsheet.md`「EUINodeBase 通用方法」。

---

## 专属方法

当前官方类型页面没有公开 EUILoadingBar 专属函数；使用 `Percent`、`Image`、`Direction`、`Color` 属性直接读写。

## Direction 填充方向

当前公开类型页只说明 `Direction` 是 `Int`，默认 `0 (Normal)`，没有完整枚举整数映射。不要把它当作 `Enums.EasingDirection`，也不要凭旧本地表猜值；非默认方向应先在目标编辑器版本做最小探针。

---

## 使用示例

### 基础血条（带背景）

```lua
local localPlayer = game:GetService("Players").LocalPlayer
local euiManager  = localPlayer.PlayerGui.EuiManager
local rootNode    = euiManager:GetRootNode()

local BAR_W, BAR_H = 400, 32

-- 1) 背景层
local hpBg = game:GetService("World"):CreateUnit("EUIImage", { Parent = rootNode,
    Image    = "official://image/30008",          -- HP 进度条背景 (506x40)
    Position = Vector2.New(760, 600),
    Size     = Vector2.New(BAR_W, BAR_H),
})

-- 2) 填充层（作为背景的子节点，Anchor=(0,0) 左下角对齐）
local hpBar = game:GetService("World"):CreateUnit("EUILoadingBar", { Parent = hpBg,
    Image     = "official://image/30007",         -- HP 进度条填充 (506x40)
    Anchor    = Vector2.New(0, 0),
    Position  = Vector2.New(0, 0),
    Size      = Vector2.New(BAR_W, BAR_H),
    Percent   = 100,                              -- 初始满血
    Direction = 0,                                -- 从左到右
})

-- 更新血量（HP 为当前值，MaxHP 为最大值）
local function UpdateHP(hp, maxHP)
    hpBar.Percent = hp / maxHP * 100
end

UpdateHP(75, 100)  -- 设为 75%
```

### 经验条（带颜色）

```lua
local expBar = game:GetService("World"):CreateUnit("EUILoadingBar", { Parent = rootNode,
    Position  = Vector2.New(50, 100),
    Size      = Vector2.New(400, 20),
    Image     = "official://image/30007",
    Percent   = 60,
    Color     = Color.New(100, 200, 255, 255),  -- 蓝色经验条
})
```

### 倒计时加载条

```lua
local timerBar = game:GetService("World"):CreateUnit("EUILoadingBar", { Parent = rootNode,
    Position  = Vector2.New(100, 200),
    Size      = Vector2.New(200, 25),
    Image     = "official://image/30007",
    Percent   = 100,
    Direction = 0,    -- 官方默认 Normal；其他方向先在目标版本验证
})
```

---

## ⚠️ 注意事项

- `Percent` 范围是 **0~100**，不是 0~1。
- LoadingBar 只有**填充图**，没有背景图层，如需背景请额外创建 `EUIImage` 叠在下方。
- 颜色叠加（`Color`）与图片原色相乘，设为白色 `(255,255,255,255)` 时不改变原色。
