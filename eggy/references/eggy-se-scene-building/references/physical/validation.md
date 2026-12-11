# 物理验收

只检查碰撞、支承、净空、阻挡、落地和角色通行。截图通过、属性回读正确或构建成功，都不能代替实际试玩。

物理批次同样按单批闭环推进：当前批次没有通过碰撞回读和试玩通行时，不开始依赖它的批次，也不组装整体。

## 1. 前置检查

通过 CLI 核对目标地图并确认处于空闲编辑态；需要通行验收时，确认可以启动试玩并读取运行状态。

## 2. 层级与物理归属

```powershell
& $CLI editor-unit list --parent root --limit 200 --json
& $CLI editor-unit search "<prefix>" --limit 100 --json
```

检查物理根、碰撞代理和碰撞承担者的归属、数量和多余临时组件。需要独立代理时，物理根应与视觉根名称对应；确认哪些组件承担承载、阻挡和查询，不能只看视觉模型是否存在。

## 3. 坐标、承载面与净空

```powershell
& $CLI editor-unit get <unit_id> --json
& $CLI editor-unit get-property <unit_id> Position --json
& $CLI editor-unit get-property <unit_id> Rotation --json
& $CLI editor-unit get-property <unit_id> Scale --json
```

检查承载面顶面标高、连接锚点、桥头/台阶/坡道两端位置、支承范围和关键净空。整体移动 `ModelUnit` 后，回读物理根和代表子组件，确认没有重复偏移或漂移。

## 4. 物理字段与碰撞体积

```powershell
& $CLI editor-unit get-property <unit_id> BodyType --json
& $CLI editor-unit get-property <unit_id> CanCollide --json
& $CLI editor-unit get-property <unit_id> PhysicsActive --json
& $CLI editor-unit get-property <unit_id> CanQuery --json
& $CLI editor-unit get-property <unit_id> PhysicsMeshId --json
```

检查 `BodyType` 是否符合静态或可移动用途，需要碰撞的组件 `GetUnitCollisionVolume(u) > 0`，并确认 `CanCollide`、`PhysicsActive`、`CanQuery` 和 `PhysicsMeshId` 与用途一致。开关说明见 [物理开关](../common/editor-operations.md#物理开关)，碰撞网格设置见 [PhysicsMeshId](collision-and-traversal.md#physicsmeshid)。

需要核对碰撞体实际尺寸时，用 `DebugService:GetUnitCollisionExtent(unit)` 回读；它返回碰撞体包围盒尺寸，不等于可见模型的 `Size`。

## 5. 脚本化物理构建状态

脚本创建物理代理时，检查构建根状态、组件数量、位置、旋转、物理字段和碰撞体积。构建根唯一且归属正确；运行中或超时后先核实原任务，不重复重放。提交方式见 [脚本化搭建的一次提交](../common/editor-operations.md#脚本化搭建的一次提交)。

当前批次没有通过物理字段、碰撞体积和试玩通行时，不进入下一批。

## 6. 侧面与净空检查

- 支撑柱、平台和桥面是否有有效支承；
- 台阶最后一级是否落地，踏步方向和高差是否正确；
- 门洞、桥下、廊道和台阶上方是否保留净空；
- 可达承重面是否连续，独立碰撞层是否堵住通路；
- 纯装饰是否误加碰撞，水面是否被误当成承重面。

用侧视或正交视角检查支撑、平台底面、悬空和净空，必要时让目标与批次级标定基准或 `1×1×1` 参考块同框；俯视只检查轮廓。

## 7. 试玩验收

实际试玩并确认：

- 角色能在地面、台阶、坡道、桥面和平台上站立、行走和上下；
- 门洞、桥下和廊道可以按设计通过；
- 不应通过的区域有有效阻挡；
- 接地、落脚和阻挡与视觉位置一致。

没有实际试玩，不报告通行通过。

当前批次没有走通、没有正确阻挡或净空不足时，先修正本批，不进入依赖批次，也不靠整体试玩掩盖单批问题。

## 8. 保存与常见误判

按 [保存、试玩和日志](../common/editor-operations.md#保存试玩和日志) 操作。保存后确认实际目标地图和构建根能独立回读。

- 截图、属性回读或构建状态正确，都不能代替角色通行。
- 运行时代码移动父组件不保证子组件碰撞跟随；涉及动效时单独验证。
- `ModelAlpha = 0` 不会自动关闭碰撞；透明、无碰撞和可通行是不同概念。
- 水面可见、池底连续或包围盒交叠，都不能代替实际承载和通行验证。

## 9. 联验示例：既有水池两岸与小亭

以既有水池两岸与小亭为例，物理验收关注新增件与原有组件的接口，不重做池底或检查游泳。

1. 回读原有步道两端的锚点和标高，以及新增跨水段的承载面和净空。
2. 从一侧步道走到另一侧，确认桥头两端都能通行，台阶或桥面接缝没有阻断。
3. 若桥头悬空，按实测锚点修正新增跨水段，不抬高原有道路或加遮挡物；修复后重新试玩受影响通路。
