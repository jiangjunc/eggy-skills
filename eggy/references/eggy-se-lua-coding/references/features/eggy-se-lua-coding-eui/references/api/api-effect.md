# EUIEffect API 参考

> **类型**：`ui.eui.node.EUIEffect`
> **继承**：`ui.eui.node.EUINodeBase`
>
> UI 特效节点，用于在 UI 层播放特效动画，支持循环或单次播放。

---

## 创建方式

```lua
local effect = game:GetService("World"):CreateUnit("EUIEffect", {
    Parent = parent,
    -- 其他公开属性……
})
```

### nodeInfo 常用字段

| 字段 | 类型 | 说明 |
|------|------|------|
| Position | Vector2 | 位置 |
| Size | Vector2 | 尺寸 |
| EffectId | Int | 特效资源 ID |
| LoopPlay | boolean | 是否循环播放 |
| Opacity | number | 不透明度（0~1，1=完全不透明） |
| Visible | boolean | 是否可见 |

---

## 特有属性

| 属性 | 类型 | 说明 |
|------|------|------|
| EffectId | Int | 特效资源 ID |
| LoopPlay | Bool | 是否循环播放 |
| Size | Vector2 | 节点尺寸 |

> 继承自 EUINodeBase 的通用属性（Position、Size、Opacity、TouchEnabled 等）、事件和动画方法见 `api-cheatsheet.md`「EUINodeBase 通用方法」。

---

## 特有方法

| 方法 | 参数 | 返回值 | 说明 |
|------|------|--------|------|
| PlayAnimation() | — | — | 播放特效动画 |
| StopAnimation() | — | — | 停止特效动画 |


---

## 使用示例

### 基础特效播放

```lua
local localPlayer = game:GetService("Players").LocalPlayer
local euiManager  = localPlayer.PlayerGui.EuiManager
local rootNode    = euiManager:GetRootNode()
local res         = euiManager:GetDeviceResolution()

-- 在屏幕中心创建特效，循环播放
local effectId = 2591  -- 官方资产「彩束环绕」，关联 official://effect/2591
local effect = game:GetService("World"):CreateUnit("EUIEffect", { Parent = rootNode,
    Position = Vector2.New(res.x / 2, res.y / 2),
    Size     = Vector2.New(200, 200),
    EffectId = effectId,
    LoopPlay = true,
})
effect:PlayAnimation()
```

### 单次播放后隐藏

```lua
local oneShotEffectId = 2425  -- 官方资产「穿越」，关联 official://effect/2425
local effect = game:GetService("World"):CreateUnit("EUIEffect", { Parent = rootNode,
    Position = Vector2.New(400, 300),
    Size     = Vector2.New(150, 150),
    EffectId = oneShotEffectId,
    LoopPlay = false,
})
effect:PlayAnimation()

-- 播放完成后手动隐藏（需配合计时器或事件）
-- effect.Visible = false
```

### 切换特效并重新播放

```lua
-- 运行时切换特效资源
effect.EffectId = 1849  -- 官方资产「细雨」，关联 official://effect/1849
effect:PlayAnimation()

-- 停止
effect:StopAnimation()
```

---

## ⚠️ 注意事项

- `PlayAnimation()` 每次调用都会从头开始播放，不会自动在 `LoopPlay = false` 时回调通知结束。
- 修改 `EffectId` 后重新调用 `PlayAnimation()`。
- 特效节点本身有尺寸，但实际特效的视觉范围由特效资源本身决定，`Size` 仅影响节点在布局中的占位。
