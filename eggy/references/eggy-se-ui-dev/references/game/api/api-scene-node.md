# EUISceneNode API 参考

> **类型**：`ui.eui.node.EUISceneNode`
> **继承**：`ui.eui.node.EUINodeBase`
>
> 场景 UI 节点，用于将 UI 元素**绑定到游戏世界中的单位（Unit）**或放置在**3D 世界坐标**上。与普通 HUD 节点不同，SceneNode 的位置跟随 3D 单位移动，可用于制作血条、角色名牌、技能指示器等"世界空间 UI"。

**目录**

- 🧠 核心心智模型（务必先读）
- 创建方式
- 属性
- EUISceneNode 方法
- SceneGui 服务方法
- 使用示例
- ⚠️ 注意事项

---

## 🧠 核心心智模型（务必先读）

**SceneNode 不是 3D 世界里的一块面片，而是「屏幕空间 2D UI + 跟随 3D 锚点」。**

```
3D 世界锚点(unit socket / 世界坐标)
        │  每帧投影到屏幕 (_refresh_position)
        ▼
   屏幕 2D 坐标 (x, y)  ──▶ 节点按屏幕坐标绘制
```

由此推出 4 条**必须遵守**的结论，违反就是错的：

| 结论 | 含义 | ❌ 常见误区 |
|------|------|------------|
| **永远正对相机** | 屏幕空间绘制，天然 billboard，永不需要旋转/朝向处理 | 写每帧 `LookAt(camera)` / 设 `Rotation` 朝相机 |
| **Size 是屏幕像素** | `Size` 单位是像素；`AutoScaleEnabled` 默认 `true` 时按相机距离近大远小，设为 `false` 后远近一样大 | 用世界单位设 Size，或手动按距离缩放 |
| **子节点用 Vector2** | SceneNode 下的 Image/TextLabel/LoadingBar 用屏幕坐标 `Vector2` | 给子节点传 `Vector3` |
| **Position 是 3D 锚点偏移** | SceneNode 自身 `Position` 是 `Vector3`（相对锚点的世界偏移；创建函数的 `Offset` 参数同义，SceneNode 没有 `Offset` 属性） | 把它当屏幕坐标用 |

> ✅ 做"方块上的数字""头顶血条""名牌"——直接用 SceneNode，**不写任何朝向/LookAt 代码**，它自动正对相机；需要远近大小恒定时设 `AutoScaleEnabled = false`。

---

## 创建方式

`EUISceneNode` 通过 `SceneGui` 服务的管理器实例来创建，**不能用 PlayerGui 那个 `EUIManager` 实例**。

> 📌 `sceneGui.EuiManager` 的类型就是 `EUIManager`，成员面与 `PlayerGui.EuiManager` 完全一致，不存在场景专用管理器类型或独有 API，**别去找**。差别只在「用哪个实例」，不在「用哪个类型」。

### 获取管理器实例

```lua
-- 客户端获取场景 UI 管理器
local sceneGui    = game:GetService("SceneGui")
local sceneGuiMgr = sceneGui.EuiManager              -- ⚠️ 通过字段访问
local sceneRoot   = sceneGuiMgr:GetRootNode()         -- 场景 UI 根节点
```

### 创建方式一：在世界坐标位置创建

```lua
---@param position Vector3  3D 世界坐标位置
---@param nodeInfo table?        可选的节点配置信息
---@return EUISceneNode|nil
sceneGuiMgr:CreateSceneNodeAtPosition(position, nodeInfo)
```

```lua
-- 示例：在世界坐标 (100, 50, 200) 创建场景 UI
local sceneNode = sceneGuiMgr:CreateSceneNodeAtPosition(
    Vector3.New(100, 50, 200)
)
sceneNode.Size = Vector2.New(200, 50)
```

### 创建方式二：绑定到单位

```lua
-- 骨骼 socket 枚举
local SocketType = {
	Head = "ugc_head",		-- 头部
	Spine = "ugc_spine01",	-- 身体
	Origin = "origin",		-- 底面中心
	LWeapon = "l_weapon",	-- 左手武器
	RWeapon = "r_weapon",	-- 右手武器
	LFoot = "ugc_foot_l",	-- 左脚
	RFoot = "ugc_foot_r",	-- 右脚
	LHand = "ugc_hand_l",	-- 左手
	RHand = "ugc_hand_r",	-- 右手
	LForearm = "ugc_forearm_l",	-- 左臂
	RForearm = "ugc_forearm_r",	-- 右臂
}

---@param Unit          Unit          要绑定的游戏单位
---@param Socket        string        骨骼 socket 名称
---@param Offset        Vector3  相对于 socket 的偏移量
---@param InheritVisible boolean      是否跟随单位显隐
---@param nodeInfo      table?        可选的节点配置信息
---@return EUISceneNode|nil
sceneGuiMgr:CreateSceneNodeAttachUnit(Unit, Socket, Offset, InheritVisible, nodeInfo)
```

```lua
-- 示例：绑定到单位头部，上方偏移 1 单位
local sceneNode = sceneGuiMgr:CreateSceneNodeAttachUnit(
    unit, "ugc_head",
    Vector3.New(0, 1, 0),    -- 向上偏移
    true                       -- 跟随单位显隐
)
sceneNode.Size = Vector2.New(200, 30)
```

### 创建方式三：根据预设 Key 创建

```lua
-- 按预设在世界坐标创建
---@param prefabKey integer       预设 ID
---@param position  Vector3  3D 世界坐标位置
---@return EUISceneNode|nil
sceneGuiMgr:CreateSceneUIByPrefabKeyAtPosition(prefabKey, position)

-- 按预设绑定到单位
---@param prefabKey      integer       预设 ID
---@param Unit           Unit          要绑定的游戏单位
---@param Socket         string        骨骼 socket 名称
---@param Offset         Vector3  偏移量
---@param InheritVisible boolean       是否跟随单位显隐
---@return EUISceneNode|nil
sceneGuiMgr:CreateSceneUIByPrefabKeyAttachUnit(prefabKey, Unit, Socket, Offset, InheritVisible)
```

> ⚠️ 按预设 Key 创建只用 `sceneGuiMgr`（`sceneGui.EuiManager`）上的这两个方法；`SceneGui` 服务本身只提供下方「SceneGui 服务方法」列出的两个创建方法。

---

## 属性

| 属性 | 类型 | 说明 |
|------|------|------|
| AutoScaleEnabled | Bool | 开启自动缩放（近大远小），默认 `true`；关闭后节点尺寸不随摄像机距离变化 |
| BindSocket | String | 绑定到单位的哪个 socket（骨骼插槽） |
| InheritVisible | Bool | 是否跟随绑定单位的显隐（单位隐藏时 UI 也隐藏） |
| MaxVisibleDistance | Float | 距离可见阈值：`> 0` 时，摄像机到节点世界位置距离超过该值则强制隐藏；`<= 0`（默认 `-1`）不启用距离判定 |
| Position | Vector3 | 世界空间偏移位置：未绑定 Unit 或 Socket 时基于世界空间偏移；绑定时基于对应的相对空间偏移 |

> ⚠️ `Position` 是本节点**自声明覆写**的成员，类型为 **Vector3**（基类 `EUINodeBase` 为 Vector2）。给它传 Vector2 或把它交给收 Vector2 的动画方法会报 `object has no attribute 'z'`。
>
> 其余通用属性（`Size` / `Scale` / `Rotation` / `Opacity` / `Visible` / `LocalZOrder` / `FlippedX` / `FlippedY` / `TouchEnabled` / `SwallowTouchEnabled` 等）以及事件（`OnClicked` / `OnTouchBegan` / `OnTouchMoved` / `OnTouchEnded`，用 `:Connect(fn)` 订阅，**是事件不是属性，不能赋值**）均继承自 `EUINodeBase`，类型与语义以 `api-cheatsheet.md`「EUINodeBase 通用方法」为准，此处不重复列举。

---

## EUISceneNode 方法

### 特有方法

> 设置位置直接赋值 `sceneNode.Position = Vector3.New(...)`（绑定单位时为相对 socket 的偏移；未绑定时为世界坐标）。

| 方法签名 | 说明 |
|----------|------|
| `AttachUnit(unit, socket)` | 将节点绑定到指定单位的 socket 位置上 |
| `ConvertToLocalPosition(worldPos)` | 将世界坐标转换为该节点的局部坐标 |
| `ConvertToWorldPosition(localPos)` | 将该节点的局部坐标转换为世界坐标 |

#### 设置位置（Position 直写）
```lua
---@param pos Vector3 位置（绑定单位时为相对 socket 的 3D 偏移；未绑定时为世界坐标）
sceneNode.Position = Vector3.New(0, 1.5, 0)   -- 抬高 1.5 单位
```

#### `AttachUnit(unit, socket)`
```lua
---@param unit Unit    要绑定的游戏单位
---@param socket String 骨骼 socket 名称
sceneNode:AttachUnit(unit, "ugc_head")
```

#### `ConvertToLocalPosition(worldPos)`
```lua
---@param worldPos Vector2 世界坐标
---@return Vector2 localPos 局部坐标
local local_pos = sceneNode:ConvertToLocalPosition(worldPos)
```

#### `ConvertToWorldPosition(localPos)`
```lua
---@param localPos Vector2 局部坐标
---@return Vector2 worldPos 世界坐标
local world_pos = sceneNode:ConvertToWorldPosition(localPos)
```

> 完整的动画方法列表见 `api-cheatsheet.md`「EUINodeBase 通用方法 > 动画」。
> 继承自 EUINodeBase 的完整方法列表见 `api-cheatsheet.md`「EUINodeBase 通用方法」。

---

## SceneGui 服务方法

> `SceneGui` 服务本身（`game:GetService("SceneGui")`，继承 `Unit`）除了提供 `EuiManager` 字段外，也直接提供下列两个场景 UI 创建方法，与 `sceneGuiMgr` 上的同名方法等价。按预设 Key 创建、按节点 ID 查询都不走服务：前者用 `sceneGuiMgr` 上的方法，后者保存创建时返回的节点引用。

### 属性

| 属性 | 类型 | 说明 |
|------|------|------|
| EuiManager | EUIManager | 场景 UI 管理器实例（成员面与 `PlayerGui.EuiManager` 一致） |

### 方法

| 方法签名 | 返回类型 | 说明 |
|----------|----------|------|
| `CreateSceneNodeAtPosition(position, nodeInfo)` | EUISceneNode\|nil | 在世界坐标创建场景 UI |
| `CreateSceneNodeAttachUnit(Unit, Socket, Offset, InheritVisible, nodeInfo)` | EUISceneNode\|nil | 绑定到单位创建场景 UI |

> `GetAttribute` / `SetAttribute` / `GetPropertyChangedSignal` / `Destroying` 等成员继承自 `Unit`，不是场景 UI 专用能力，此处不展开。

---

## 使用示例

### 示例 1：为单位创建头顶血条（绑定到单位）

```lua
-- 客户端脚本
local sceneGui    = game:GetService("SceneGui")
local sceneGuiMgr = sceneGui.EuiManager                -- ✅ 通过字段访问
local world       = game:GetService("World")

-- 获取目标单位
local unit = -- 获取目标单位

-- 创建 SceneNode 并绑定到目标单位头部，上方偏移 1 单位
local sceneNode = sceneGuiMgr:CreateSceneNodeAttachUnit(
    unit, "ugc_head",
    Vector3.New(0, 1, 0),   -- 向上偏移
    true                       -- 随单位隐藏
)
sceneNode.Size = Vector2.New(200, 30)

-- 血条背景（Image 节点）
local hpBg = world:CreateUnit("EUIImage", {
    Parent   = sceneNode,
    Image    = "official://image/30008",         -- 血条背景预设 (506x40)
    Anchor   = Vector2.New(0, 0),
    Position = Vector2.New(0, 0),
    Size     = Vector2.New(180, 20),
})

-- 血条填充（LoadingBar 节点，父节点为背景层）
local hpBar = world:CreateUnit("EUILoadingBar", {
    Parent    = hpBg,
    Image     = "official://image/30007",        -- 血条填充预设 (506x40)
    Anchor    = Vector2.New(0, 0),
    Position  = Vector2.New(0, 0),
    Size      = Vector2.New(180, 20),
    Percent   = 100,                             -- 0~100，初始满血
    Direction = Enums.EUIProgressDirection.Normal,  -- 从左到右填充
})

-- 更新血量
local function UpdateHP(hp, maxHP)
    local percent = math.max(0, math.min(100, hp / maxHP * 100))
    hpBar.Percent = percent
end
```

### 示例 2：在世界坐标创建场景 UI

```lua
-- 客户端脚本
local sceneGui    = game:GetService("SceneGui")
local sceneGuiMgr = sceneGui.EuiManager

-- 在世界坐标 (100, 50, 200) 创建场景 UI
local sceneNode = sceneGuiMgr:CreateSceneNodeAtPosition(
    Vector3.New(100, 50, 200)
)
sceneNode.Size = Vector2.New(200, 50)

-- 也可以后续再绑定到单位
sceneNode:AttachUnit(unit, "ugc_spine01")   -- 绑定到身体 socket
```

### 示例 3：坐标转换

```lua
-- 将鼠标的世界坐标转为该节点的局部坐标
local mouseWorldPos = Vector2.New(100, 200)
local localPos = sceneNode:ConvertToLocalPosition(mouseWorldPos)
print("局部坐标：", localPos.x, localPos.y)
```

### 示例 4：通过 SceneGui 服务直接创建（等价写法）

```lua
-- SceneGui 服务本身也有 CreateSceneNodeAtPosition / CreateSceneNodeAttachUnit，与 sceneGuiMgr 上的同名方法等价
local sceneGui = game:GetService("SceneGui")

local sceneNode = sceneGui:CreateSceneNodeAttachUnit(
    unit, "ugc_head",
    Vector3.New(0, 1, 0),
    true
)
sceneNode.Size = Vector2.New(200, 30)
```

---

## ⚠️ 注意事项

1. **创建方式**：`EUISceneNode` 必须通过 **`sceneGui.EuiManager`** 或 **`SceneGui`** 服务上「SceneGui 服务方法」列出的创建方法创建；按预设 Key 创建只用 `sceneGui.EuiManager`。

2. **获取场景 UI 管理器**：`sceneGui.EuiManager`（字段访问）。

3. **创建子节点**：在 SceneNode 下创建子节点（如血条、文本）时，用 `world:CreateUnit("EUIImage", { Parent = sceneNode, ... })`，`Parent` 传 SceneNode，其余属性放在 descriptor 表内。

4. **Position 是 3D 位置/偏移量**：SceneNode 的 `Position` 是 **`Vector3`**（非屏幕坐标）。未绑定 Unit/Socket 时为世界坐标；绑定后为相对锚点（socket/模型原点）的 3D 偏移量，调整它可以微调 UI 悬浮位置（如上移血条让其出现在头顶上方）。

5. **跟随单位显隐**：设置 `InheritVisible = true` 后，当绑定单位隐藏时 UI 会自动隐藏，避免出现"单位消失但 UI 还在"的问题。

6. **手动销毁**：若单位死亡/销毁，需手动 `RemoveFromParent` 销毁 SceneNode，防止内存泄漏。

7. **Socket 名称必须使用有效值**，不要臆造 socket 名称，否则创建会返回 `nil`。有效 Socket 名称参见上方 `SocketType` 表：

   | Socket 名称 | 说明 |
   |-------------|------|
   | `"ugc_head"` | 头部 |
   | `"ugc_spine01"` | 身体 |
   | `"origin"` | 底面中心 |
   | `"l_weapon"` / `"r_weapon"` | 左/右手武器 |
   | `"ugc_foot_l"` / `"ugc_foot_r"` | 左/右脚 |
   | `"ugc_hand_l"` / `"ugc_hand_r"` | 左/右手 |
   | `"ugc_forearm_l"` / `"ugc_forearm_r"` | 左/右臂 |

   > ❌ `"chest"` 是无效的，应使用 `"ugc_spine01"`

8. **事件信号**：SceneNode 支持 `OnClicked`、`OnTouchBegan`、`OnTouchEnded`、`OnTouchMoved` 事件信号，需先设置 `TouchEnabled = true` 才能触发。

9. **位移动画类型**：TweenService 目标表中的 `Position` 类型要与节点一致。SceneNode 用 `Vector3.New(...)`，普通 2D 子节点用 `Vector2.New(...)`。

10. **距离剔除（MaxVisibleDistance）**：设置 `MaxVisibleDistance > 0` 后，当摄像机到节点世界位置的距离超过该阈值时，UI 自动隐藏（优先级高于 z<0 判定，且省一次 Python 调用）。适合做"靠近才显示"的交互提示，避免远处一片名牌挤成糊。`<= 0`（默认）不启用。摄像机为 nil 时跳过该判定。

    ```lua
    sceneNode.MaxVisibleDistance = 15   -- 摄像机距离 > 15 时隐藏
    ```

11. **镜头背后自动隐藏（z<0）**：当节点世界位置投影到屏幕的 `z < 0`（即位于摄像机背后）时，节点自动隐藏，无需手动处理"绕到背后还显示"的问题。

12. **无可视模型宿主降级（_no_model_mode）**：绑定到 **没有可视模型的纯逻辑 Unit**（如 `TriggerUnit`）时，socket 精确定位不可用，框架自动降级——以 `Unit.Position` 为世界锚点，此时 SceneNode 的 `Position` 被当作 **3D 偏移量（UIOffset）** 叠加。行为对齐 Roblox "ProximityPrompt 挂不可见 Part"。有可视模型的宿主仍走 socket 精确定位，无需关心此细节。

