# EUISceneNode API 参考

> `EUISceneNode` 是世界空间 UI 容器。当前官方公开入口是 `game:GetService("SceneGui")`；不要把 `SceneGui.EuiManager` 当作普通 EUI 快捷构造器使用。

## 创建方式

### 固定世界坐标

```lua
local sceneGui = game:GetService("SceneGui")
local sceneNode = sceneGui:CreateSceneNodeAtPosition(
    Vector3.New(0, 2, 0),
    {
        Size = Vector2.New(200, 50),
        MaxVisibleDistance = 30,
    }
)
```

### 附着单位

```lua
local sceneGui = game:GetService("SceneGui")
local sceneNode = sceneGui:CreateSceneNodeAttachUnit(
    targetUnit,
    "Head",
    Vector3.New(0, 0.5, 0),
    true,
    {
        Size = Vector2.New(200, 30),
        MaxVisibleDistance = 30,
    }
)
```

参数含义：

- `targetUnit`：被附着的单位。
- `BindSocket`：挂点名称；以目标单位实际公开挂点为准。
- `Offset`：相对挂点偏移。
- `InheritVisible`：是否继承目标单位可见性。
- `nodeInfo`：场景节点公开属性配置。

## 公开专属属性与函数

| 成员 | 类型 | 说明 |
|------|------|------|
| `Position` | Vector3 | 世界坐标位置 |
| `BindSocket` | String | 当前绑定挂点 |
| `InheritVisible` | Bool | 是否继承绑定单位可见性 |
| `MaxVisibleDistance` | Float | 最大可见距离 |
| `AttachUnit(unit, socket, offset, inheritVisible)` | Function | 运行时重新附着单位 |

尺寸、可见性等通用能力来自 `EUINodeBase`，通过属性直接读写，例如 `sceneNode.Size = ...`、`sceneNode.Visible = false`。不要臆造 `SetSize`、`SetPosition`、`Hide` 等方法。

## 子节点创建

场景容器创建后，图片、文本、进度条等普通子节点仍统一使用 `World:CreateUnit`，并把 `Parent` 指向 `sceneNode`：

```lua
local world = game:GetService("World")

local hpBg = world:CreateUnit("EUIImage", {
    Parent = sceneNode,
    Image = "official://image/30008",
    Position = Vector2.New(0, 0),
    Size = Vector2.New(200, 30),
})

local hpBar = world:CreateUnit("EUILoadingBar", {
    Parent = hpBg,
    Image = "official://image/30007",
    Position = Vector2.New(0, 0),
    Size = Vector2.New(200, 30),
    Percent = 100,
})

local function updateHp(hp, maxHp)
    hpBar.Percent = math.max(0, math.min(100, hp / maxHp * 100))
end
```

## 约束

- `SceneGui` 当前只公开 `CreateSceneNodeAtPosition` 与 `CreateSceneNodeAttachUnit` 两个函数；不要使用未公开的 `ForPlayer` 或管理器同名构造接口。
- `SceneGui.EuiManager` 是只读属性，不代表它公开了 `CreateImage`、`CreateLoadingBar` 等旧快捷方法。
- 资源、挂点和单位都必须来自项目或资产文档中的已验证值，不得编造 ID。
- 场景节点不用时调用继承的 `Destroy()` 或 `RemoveFromParent()` 清理；不要清理 `SceneGui` 或屏幕根节点本身。
