# EUIEffect API 参考

> **类型**：`ui.eui.node.EUIEffect`
> **继承**：`ui.eui.node.EUINodeBase`
>
> UI 特效节点，播放官方 UI 动效（csb 时间线动画）。支持循环播放与单次播放。
>
> **可用 EffectId 见 [`ui-effect-presets.md`](../presets/ui-effect-presets.md)**，只用其中列出的 ID，禁止臆造。

**目录**

- 创建方式
- 特有属性
- 特有方法
- 播放行为
- 使用示例
- ⚠️ 注意事项

---

## 创建方式

```lua
local world = game:GetService("World")
local effect = world:CreateUnit("EUIEffect", {
	Parent   = parentNode,
	Position = Vector2.New(x, y),
	Size     = Vector2.New(w, h),
	EffectId = 18,
	LoopPlay = false,
})
```

### nodeInfo 常用字段

| 字段 | 类型 | 说明 |
|------|------|------|
| Position | Vector2 | 位置 |
| Size | Vector2 | 尺寸，同时决定特效画面缩放（见下） |
| EffectId | Int | 动效 ID（整数） |
| LoopPlay | boolean | 是否循环播放 |
| Opacity | number | 不透明度（0~1，1=完全不透明） |
| Visible | boolean | 是否可见 |

---

## 特有属性

| 属性 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| EffectId | Int | 1 | 动效 ID；赋值后立即加载并**自动从头播放** |
| LoopPlay | Bool | true | 是否循环播放；修改后**立即从头重播** |
| Size | Vector2 | (164, 164) | 尺寸；特效画面按 `Size / 164` 缩放并居中，164×164 为原始大小 |

> 特有属性一律**直读直写**：写用 `effect.EffectId = 5`、`effect.LoopPlay = false`；读用 `local id = effect.EffectId`。
>
> 继承自 EUINodeBase 的通用属性（Position、Opacity、TouchEnabled 等）、事件和动画方法见 `api-cheatsheet.md`「EUINodeBase 通用方法」。

---

## 特有方法

| 方法 | 参数 | 返回值 | 说明 |
|------|------|--------|------|
| PlayAnimation() | — | — | 显示特效画面并从头播放：`LoopPlay = true` 循环，否则播一次 |
| StopAnimation() | — | — | **只隐藏特效画面**，不重置时间线；再次显示需调用 `PlayAnimation()` |

---

## 播放行为

| 行为 | 说明 |
|------|------|
| 创建即播放 | 客户端创建节点时按 `EffectId` 加载并自动 `PlayAnimation()`；节点 `Visible = false` 时也会在隐藏状态下播放 |
| 改 `EffectId` | 重新加载动效并自动从头播放，**无需**再调用 `PlayAnimation()` |
| 改 `LoopPlay` | 停止当前播放并从头重播（以实现为准，源码注释的"不会中断当前播放"与实现不符） |
| `StopAnimation()` | 只把特效画面设为不可见 |
| 无结束回调 | `LoopPlay = false` 播完不会通知；按 `ui-effect-presets.md` 的「时长」列用计时器隐藏或回收 |
| 缩放 | 特效画面按 `Size / 164` 缩放；等比效果使用正方形 `Size`，画面实际范围由动效资源本身决定 |

---

## 使用示例

### 循环特效（常驻光效）

```lua
local localPlayer = game:GetService("Players").LocalPlayer
local world       = game:GetService("World")
local rootNode    = localPlayer.PlayerGui.EuiManager:GetRootNode()
local res         = localPlayer.PlayerGui.EuiManager:GetDeviceResolution()

-- 黄色星星循环闪烁：创建即开始循环播放
local glow = world:CreateUnit("EUIEffect", {
	Parent   = rootNode,
	Name     = "fx_高亮",
	Position = Vector2.New(res.x / 2, res.y / 2),
	Size     = Vector2.New(200, 200),
	EffectId = 11,
	LoopPlay = true,
})
```

### 单次特效：复用节点，按时长隐藏

```lua
local timerService = game:GetService("TimerService")

-- world 与 rootNode 按上一例获取；创建时会在隐藏状态下自动播一次
local coinFx = world:CreateUnit("EUIEffect", {
	Parent   = rootNode,
	Name     = "fx_获得金币",
	Size     = Vector2.New(160, 160),
	EffectId = 18,          -- 获得资源，时长约 0.50s
	LoopPlay = false,
	Visible  = false,
})

local function playCoinFx(pos)
	coinFx.Position = pos
	coinFx.Visible = true
	coinFx:PlayAnimation()  -- 显示后必须重新播放
	-- 时长 + 余量后隐藏；参数：重复 1 次、间隔 0.6 秒、不立即执行
	timerService:CreateTimer(1, 0.6, false, function()
		coinFx.Visible = false
	end)
end
```

### 切换特效

```lua
-- 接上一例的 coinFx
coinFx.EffectId = 9      -- 卡通风格爆开；赋值后自动从头播放
coinFx:StopAnimation()   -- 只隐藏画面
```

> 播放控制只有 `PlayAnimation()` / `StopAnimation()`，每次播放整份特效资源；没有按名称播放单个片段的接口。

---

## ⚠️ 注意事项

- `EffectId` 只用 `ui-effect-presets.md` 中列出的 ID。
- `PlayAnimation()` 每次调用都从头播放；`LoopPlay = false` 播完没有结束回调。
- 初始 `Visible = false` 的单次特效，显示时要调用 `PlayAnimation()`，否则创建时那次播放早已结束。
- 频繁播放的单次特效，预建几个节点轮流复用，不要每次新建。
- 以上示例展示播放行为；集成时按会话/节点代次守卫隐藏回调，退出取消定时器，避免旧回调隐藏新一轮特效或操作已销毁节点。
- 播放时序等行为说明来自补丁，未重新实测。
