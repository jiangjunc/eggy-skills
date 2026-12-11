---
name: eggy-se-lua-coding-unit
description: 编写 Lua 代码使用单位（ Unit ）体系
---

## 基础概念

单位是单个逻辑单元。单位有不同的类型，最基础类是 `Unit` 类，通过扩展定义出各类具备高级特性的特殊单位类（例如：SpaceUnit / WorldUnit / HumanUnit等）。

## 扩展

单位的扩展方式有两种：

    1. 继承：
        - 不同类型的单位本身具有该类型专属的属性、函数、事件，子类型单位会继承其父类型单位的所有属性、函数、事件。
        - 所有被继承的属性可以直接进行属性访问（ `unit.<property>` ）。
    2. 组合：
        - 单位本身也可作为其他单位的属性，可以通过将单位实例赋值到其他单位的某个属性上来扩展这个被赋值的单位
        - 以组合形式扩展的单位上的属性，需要先通过 `unit:FindFirstChildOfClass(<type>)` 获取扩展的单位，再进行属性访问（ `unit:FindFirstChildOfClass(<type>).<property>` ）。

## 创建

单位的创建方式——单个 `CreateUnit` 两入口区别、从资产整体创建（`LoadUnitAsset`）、`Parent` 与 3D 场景挂载（活跃状态）、官方 / 自定义资源差异、异步接口、`EffectId` 用法等，统一见 → [创建单位指引](../../create-unit-and-asset.md)。本子技能只负责单位体系概念与各类型的属性参考。

## 常用类型

### WorldUnit

内置的同时具有物理模拟和模型渲染能力的单位，比使用组合创建的同种单位效率要高。

#### 继承链

`Unit` -> `SpaceUnit` -> `BasePart` -> `WorldUnit`

#### 属性

| 名称 | 类型 | 默认值 | 说明 | 继承自 |
|---|---|---|---|---|
| `AssetId` | `String` | `""` | 单位的预设资源标识符。 | `Unit` |
| `Desc` | `String` | `描述1` | 单位的描述文本。 | `Unit` |
| `Name` | `String` | `名称1` | 单位的名称。 | `Unit` |
| `Parent` | `Unit` | `nil` | 单位的父节点。 | `Unit` |
| `Service` | `Int` | `0` | 单位所属的服务标识。 | `Unit` |
| `EcaPath` | `String` | `""` | 空间单位关联的触发器路径。 | `SpaceUnit` |
| `Owner` | `Int` | `-3` | 公开属性，应按当前声明类型读取或设置。 | `SpaceUnit` |
| `Tags` | `Array` | `[]` | 空间单位拥有的标签列表。 | `SpaceUnit` |
| `ApplyMaterial` | `Bool` | `false` | 控制是否对模型应用材质效果。启用后，模型将使用指定的材质渲染。 | `BasePart` |
| `AssemblyAngularVelocity` | `Vector3` | `Vector3.New(0, 0, 0)` | 获取装配体的角速度，表示整个装配体绕质心旋转的速度。 | `BasePart` |
| `AssemblyCenterOfMass` | `Vector3` | `Vector3.New(0, 0, 0)` | 获取装配体的质心位置，在世界坐标系中表示。 | `BasePart` |
| `AssemblyLinearVelocity` | `Vector3` | `Vector3.New(0, 0, 0)` | 获取装配体的线速度，表示整个装配体质心的移动速度。 | `BasePart` |
| `AssemblyMass` | `Float` | `0` | 获取装配体的总质量，单位为千克。 | `BasePart` |
| `AssemblyRootPriority` | `Int` | `0` | 设置或获取装配根节点的优先级，用于决定哪个部件作为装配体的根。 | `BasePart` |
| `CFrame` | `CFrame` | `[0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0]` | 表示部件在世界空间中的位置和旋转。 | `BasePart` |
| `CastShadow` | `Bool` | `true` | 控制部件是否投射阴影。 | `BasePart` |
| `CustomAppearanceId` | `String` | `""` | 设置或获取自定义外观的资源 ID。 | `BasePart` |
| `ModelAlpha` | `Float` | `1` | 控制模型的透明度，取值范围为 0 到 1。 | `BasePart` |
| `ModelColor1` | `Int` | `16777215` | 设置模型染色区域1的颜色。 | `BasePart` |
| `ModelColor2` | `Int` | `16777215` | 设置模型染色区域2的颜色。 | `BasePart` |
| `ModelColor3` | `Int` | `16777215` | 设置模型染色区域3的颜色。 | `BasePart` |
| `ModelColor4` | `Int` | `16777215` | 设置模型染色区域4的颜色。 | `BasePart` |
| `ModelVisible` | `Bool` | `true` | 控制模型是否可见。 | `BasePart` |
| `OcclusionType` | `Int` | `玩家虚影` | 设置当部件遮挡玩家视角时的处理方式。 | `BasePart` |
| `PivotOffset` | `CFrame` | `[0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0]` | 设置或获取部件的轴心偏移量，相对于部件自身的坐标系。 | `BasePart` |
| `Scale` | `Vector3` | `Vector3.New(1.0, 1.0, 1.0)` | 设置或获取部件的缩放比例。 | `BasePart` |
| `SkinId` | `String` | `""` | 设置或获取部件的皮肤 ID。 | `BasePart` |
| `UseCustomAppearance` | `Bool` | `false` | 控制是否使用自定义外观。 | `BasePart` |
| `AngularDamping` | `Float` | `0` | 角速度阻尼系数，用于减缓物体的角速度。 |  |
| `AngularVelocity` | `Vector3` | `Vector3.New(0, 0, 0)` | 物体的当前角速度，以向量形式表示。 |  |
| `BodyType` | `Int` | ？ | 物体的物理类型，决定其物理行为。 |  |
| `CanCollide` | `Bool` | `true` | 指示物体是否能够与其他物体发生碰撞。 |  |
| `CanQuery` | `Bool` | `true` | 指示物体是否能够被射线检测等查询操作命中。 |  |
| `CanTouch` | `Bool` | `true` | 指示物体是否能够被其他物体触发碰撞事件。 |  |
| `CanTrigger` | `Bool` | `true` | 指示物体是否能够触发其他物体的碰撞事件。 |  |
| `CenterOfMass` | `Vector3` | `Vector3.New(0, 0, 0)` | 物体的质心位置，相对于物体的局部坐标系。 |  |
| `Climbable` | `Bool` | `false` | 指示物体是否可以被角色攀爬。 |  |
| `CollisionGroup` | `String` | `""` | 物体所属的碰撞组名称。 |  |
| `CustomPhysicalProperties` | `PhysicalProperties` |  | 自定义物理材质属性，覆盖默认物理材质。 |  |
| `CustomThrownAngle` | `Float` | `45.0` | 自定义投掷角度，当 UseCustomThrownAngle 启用时生效。 |  |
| `CustomThrownForce` | `Float` | `150.0` | 自定义投掷力大小，当 UseCustomThrownForce 启用时生效。 |  |
| `GravityEnabled` | `Bool` | `true` | 指示物体是否受重力影响。 |  |
| `IndividualGravityValue` | `Vector3` | `Vector3.New(0, -9.8, 0)` | 自定义重力值，当 UseIndividualGravity 启用时生效。 |  |
| `Liftable` | `Bool` | `false` | 指示物体是否可以被角色抓举。 |  |
| `LinearDamping` | `Float` | `0` | 线速度阻尼系数，用于减缓物体的线速度。 |  |
| `LinearVelocity` | `Vector3` | `Vector3.New(0, 0, 0)` | 物体的当前线速度，以向量形式表示。 |  |
| `LocalTransparencyModifier` | `Float` | `1` | 本地透明度乘数，用于调整物体的透明度。 |  |
| `Mass` | `Float` | `10` | 物体的质量。 |  |
| `Massless` | `Bool` | `false` | 指示物体是否无质量。 |  |
| `PhysicsActive` | `Bool` | `true` | 指示物体是否启用物理模拟。 |  |
| `PhysicsMeshId` | `String` | `official://mesh/250084` | 物理资源ID，指定用于物理碰撞的网格。 |  |
| `RenderMeshId` | `String` | `official://mesh/250084` | 模型资源ID，指定用于渲染的网格。 |  |
| `UseCustomThrownAngle` | `Bool` | `false` | 指示是否使用自定义投掷角度。 |  |
| `UseCustomThrownForce` | `Bool` | `false` | 指示是否使用自定义投掷力。 |  |
| `UseIndividualGravity` | `Bool` | `false` | 指示是否使用自定义重力值。 |  |

### RenderUnit

不具有物理模拟但有模型渲染能力的单位。

#### 继承链

`Unit` -> `SpaceUnit` -> `BasePart` -> `RenderUnit`

#### 属性

| 名称 | 类型 | 默认值 | 说明 | 继承自 |
|---|---|---|---|---|
| `AssetId` | `String` | `""` | 单位的预设资源标识符。 | `Unit` |
| `Desc` | `String` | `描述1` | 单位的描述文本。 | `Unit` |
| `Name` | `String` | `名称1` | 单位的名称。 | `Unit` |
| `Parent` | `Unit` | `nil` | 单位的父节点。 | `Unit` |
| `Service` | `Int` | `0` | 单位所属的服务标识。 | `Unit` |
| `EcaPath` | `String` | `""` | 空间单位关联的触发器路径。 | `SpaceUnit` |
| `Owner` | `Int` | `-3` | 公开属性，应按当前声明类型读取或设置。 | `SpaceUnit` |
| `Tags` | `Array` | `[]` | 空间单位拥有的标签列表。 | `SpaceUnit` |
| `ApplyMaterial` | `Bool` | `false` | 控制是否对模型应用材质效果。启用后，模型将使用指定的材质渲染。 | `BasePart` |
| `AssemblyAngularVelocity` | `Vector3` | `Vector3.New(0, 0, 0)` | 获取装配体的角速度，表示整个装配体绕质心旋转的速度。 | `BasePart` |
| `AssemblyCenterOfMass` | `Vector3` | `Vector3.New(0, 0, 0)` | 获取装配体的质心位置，在世界坐标系中表示。 | `BasePart` |
| `AssemblyLinearVelocity` | `Vector3` | `Vector3.New(0, 0, 0)` | 获取装配体的线速度，表示整个装配体质心的移动速度。 | `BasePart` |
| `AssemblyMass` | `Float` | `0` | 获取装配体的总质量，单位为千克。 | `BasePart` |
| `AssemblyRootPriority` | `Int` | `0` | 设置或获取装配根节点的优先级，用于决定哪个部件作为装配体的根。 | `BasePart` |
| `CFrame` | `CFrame` | `[0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0]` | 表示部件在世界空间中的位置和旋转。 | `BasePart` |
| `CastShadow` | `Bool` | `true` | 控制部件是否投射阴影。 | `BasePart` |
| `CustomAppearanceId` | `String` | `""` | 设置或获取自定义外观的资源 ID。 | `BasePart` |
| `ModelAlpha` | `Float` | `1` | 控制模型的透明度，取值范围为 0 到 1。 | `BasePart` |
| `ModelColor1` | `Int` | `16777215` | 设置模型染色区域1的颜色。 | `BasePart` |
| `ModelColor2` | `Int` | `16777215` | 设置模型染色区域2的颜色。 | `BasePart` |
| `ModelColor3` | `Int` | `16777215` | 设置模型染色区域3的颜色。 | `BasePart` |
| `ModelColor4` | `Int` | `16777215` | 设置模型染色区域4的颜色。 | `BasePart` |
| `ModelVisible` | `Bool` | `true` | 控制模型是否可见。 | `BasePart` |
| `OcclusionType` | `Int` | `玩家虚影` | 设置当部件遮挡玩家视角时的处理方式。 | `BasePart` |
| `PivotOffset` | `CFrame` | `[0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0]` | 设置或获取部件的轴心偏移量，相对于部件自身的坐标系。 | `BasePart` |
| `Scale` | `Vector3` | `Vector3.New(1.0, 1.0, 1.0)` | 设置或获取部件的缩放比例。 | `BasePart` |
| `SkinId` | `String` | `""` | 设置或获取部件的皮肤 ID。 | `BasePart` |
| `UseCustomAppearance` | `Bool` | `false` | 控制是否使用自定义外观。 | `BasePart` |
| `LocalTransparencyModifier` | `Float` | `1` | 公开属性，应按当前声明类型读取或设置。 |  |
| `ModelBindParent` | `Bool` | `false` | 控制模型是否跟随父节点的变换。启用后，模型的变换（位置、旋转、缩放）将随父节点变化。 |  |
| `RenderMeshId` | `String` | `official://mesh/250084` | 模型的网格资源 ID，用于指定模型的几何形状。 |  |

### EffectUnit

不具有物理模拟但有特效渲染能力的单位。

#### 继承链

`Unit` -> `EffectUnit`

#### 属性

| 名称 | 类型 | 默认值 | 说明 | 继承自 |
|---|---|---|---|---|
| `AssetId` | `String` | `""` | 单位的预设资源标识符。 | `Unit` |
| `Desc` | `String` | `描述1` | 单位的描述文本。 | `Unit` |
| `Name` | `String` | `名称1` | 单位的名称。 | `Unit` |
| `Parent` | `Unit` | `nil` | 单位的父节点。 | `Unit` |
| `Service` | `Int` | `0` | 单位所属的服务标识。 | `Unit` |
| `AttachEndPos` | `Vector3` |  | 特效连线终点的本地位置偏移。 |  |
| `BlendFactor` | `Float` | `1.0` | 特效颜色混合的融合系数。 |  |
| `ColorStrength` | `Int` | `100` | 特效颜色的强度值。 |  |
| `DiffuseColor` | `Int` | `16777215` | 特效的基础漫反射颜色。 |  |
| `Duration` | `Float` | `-1` | 特效的持续时间（秒）。 |  |
| `EffectBindData` | `EffectBindData` | `{}` | 特效的绑定数据，包含绑定单位、套接字、偏移和绑定类型。 |  |
| `EffectEndBindData` | `EffectBindData` | `{}` | 特效连线终点的绑定数据，包含绑定单位、套接字和偏移。 |  |
| `EnableColor` | `Bool` | `false` | 是否启用自定义颜色。 |  |
| `EnemyEffectEnable` | `Bool` | `false` | 是否启用敌我特效区分。 |  |
| `EnemyEffectId` | `Int` | `-1` | 敌方单位显示的特效 ID。 |  |
| `IsMute` | `Bool` | `false` | 特效是否处于静音状态。 |  |
| `PlayRate` | `Float` | `1.0` | 应按当前声明类型读取或设置。 |  |
| `Visible` | `Bool` |  | 特效是否可见。 |  |
| `Volume` | `Float` |  | 特效的音量。 |  |

### PhysicsUnit

具有物理模拟但没有渲染能力的单位。

#### 继承链

`Unit` -> `SpaceUnit` -> `BasePart` -> `PhysicsUnit`

#### 属性

| 名称 | 类型 | 默认值 | 说明 | 继承自 |
|---|---|---|---|---|
| `AssetId` | `String` | `""` | 单位的预设资源标识符。 | `Unit` |
| `Desc` | `String` | `描述1` | 单位的描述文本。 | `Unit` |
| `Name` | `String` | `名称1` | 单位的名称。 | `Unit` |
| `Parent` | `Unit` | `nil` | 单位的父节点。 | `Unit` |
| `Service` | `Int` | `0` | 单位所属的服务标识。 | `Unit` |
| `EcaPath` | `String` | `""` | 空间单位关联的触发器路径。 | `SpaceUnit` |
| `Owner` | `Int` | `-3` | 公开属性，应按当前声明类型读取或设置。 | `SpaceUnit` |
| `Tags` | `Array` | `[]` | 空间单位拥有的标签列表。 | `SpaceUnit` |
| `AngularDamping` | `Float` | `0` | 角速度阻尼系数，用于控制物体旋转运动的衰减速度。值越大，角速度衰减越快。 |  |
| `AngularVelocity` | `Vector3` | `Vector3.New(0, 0, 0)` | 物体的当前角速度，以 `Vector3` 表示，单位为弧度/秒。 |  |
| `BodyType` | `Int` | `Dynamic` | 物体的物理类型，决定其物理行为。 |  |
| `CanCollide` | `Bool` | `true` | 是否允许该物体与其他物体发生物理碰撞。 |  |
| `CanQuery` | `Bool` | `true` | 是否允许该物体被射线检测（如 Raycast）命中。 |  |
| `CanTouch` | `Bool` | `true` | 是否允许该物体触发其他物体的碰撞事件（如 OnCollisionEnter）。 |  |
| `CanTrigger` | `Bool` | `true` | 是否允许该物体被其他物体的碰撞事件触发。 |  |
| `CenterOfMass` | `Vector3` | `Vector3.New(0, 0, 0)` | 物体的质心位置，相对于物体的局部坐标系。 |  |
| `Climbable` | `Bool` | `false` | 是否允许玩家攀爬该物体。 |  |
| `CollisionGroup` | `String` | `""` | 物体所属的碰撞组名称，用于碰撞分组过滤。 |  |
| `CustomPhysicalProperties` | `PhysicalProperties` |  | 自定义物理材质属性，包括密度、摩擦力和弹性等。 |  |
| `CustomThrownAngle` | `Float` | `45.0` | 自定义投掷角度，当 UseCustomThrownAngle 为 true 时生效。 |  |
| `CustomThrownForce` | `Float` | `150.0` | 自定义投掷力大小，当 UseCustomThrownForce 为 true 时生效。 |  |
| `GravityEnabled` | `Bool` | `true` | 是否对该物体启用重力影响。 |  |
| `IndividualGravityValue` | `Vector3` | `Vector3.New(0, -9.8, 0)` | 自定义重力值，当 UseIndividualGravity 为 true 时生效。 |
| `Liftable` | `Bool` | `false` | 是否允许该物体被玩家抓举。 |  |
| `LinearDamping` | `Float` | `0` | 线速度阻尼系数，用于控制物体平移运动的衰减速度。 |  |
| `LinearVelocity` | `Vector3` | `Vector3.New(0, 0, 0)` | 物体的当前线速度，以 `Vector3` 表示，单位为编辑器单位/秒。 |  |
| `Mass` | `Float` | `10` | 物体的质量，单位为千克。 |  |
| `Massless` | `Bool` | `false` | 是否将物体设置为无质量。 |  |
| `PhysicsActive` | `Bool` | `true` | 是否启用物理模拟。 |  |
| `PhysicsMeshId` | `String` | `official://mesh/250084` | 物理网格的资源 ID，用于碰撞形状。 |  |
| `UseCustomThrownAngle` | `Bool` | `false` | 是否使用自定义投掷角度。 |  |
| `UseCustomThrownForce` | `Bool` | `false` | 是否使用自定义投掷力。 |  |
| `UseIndividualGravity` | `Bool` | `false` | 是否使用自定义重力值。 |  |
