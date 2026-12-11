# 视觉验收

只使用编辑器接口和真实画面检查视觉结果：`editor-cli`、`editor-unit`、编辑态 Lua 和截图。创建或写入成功，不等于视觉合格；物理通行另按 [物理验收](../physical/validation.md) 检查。

视觉尺寸、位置、比例和标高只认 `1×1×1` 方块尺加三视图截图。禁止用碰撞体、碰撞体积、物理代理、`GetBoundingBox`、`GetExtentsSize` 或其他包围盒数据校准视觉；`Size`、`Position` 等属性回读只用于定位异常，不能替代三视图。

单批验收是后续工作的门禁：当前批次没有通过实际尺寸、位置、材质和近景画面检查时，不开始依赖它的批次，也不组装整体。

## 1. 前置检查

通过 CLI 核对目标地图并确认处于空闲编辑态。确认当前批次有独立构建根和共享坐标契约；需要全局验证时场景级 `ZZ_Calibration_XYZ` 已在场景原点，覆盖本批计划占地的批次级标定基准已按 [布局与共享锚点](layout.md#xyz-标定脚手架) 就位，再构建和验收。

## 2. 批次归属、层级与数量

```powershell
& $CLI editor-unit list --parent root --limit 200 --json
& $CLI editor-unit list --parent <folder_id> --limit 200 --json
& $CLI editor-unit search "<prefix>" --limit 100 --json
```

检查一级目录、模块根类型、直接子组件数量和多余临时组件。容器路径和确定性名称应能对应到当前批次计划；按关键实体逐项标明完成、近似、缺失或待验证，不以总数量掩盖缺失主体。

当前批次根应唯一，且没有混入其他批次的组件。场景级 `ZZ_Calibration_XYZ` 和批次级 `ZZ_Calibration_<批次>` 必须独立于正式模块根；它们参与验收，但不属于最终场景。

## 3. 结构回读（辅助定位，不替代视觉校准）

```powershell
& $CLI editor-unit get <unit_id> --json
& $CLI editor-unit get-property <unit_id> Size --json
& $CLI editor-unit get-property <unit_id> Position --json
& $CLI editor-unit get-property <unit_id> Rotation --json
& $CLI editor-unit get-property <unit_id> Scale --json
```

检查关键组件的属性值、组件放置基准、旋转四元数和归属，用于定位明显异常。`Size` 是当前版本的渲染层尺寸，等于 `Scale × ModelBaseSize`；它不是本次写入的 `Scale`，也不是视觉校准结论。属性回读只能用于发现异常，最终视觉尺寸和位置必须由第 6 节的三视图确认。

结构回读时同时核对三组值：

- 摆放记录中的目标 `size` 与实际回读的 `Size`；
- 所选点偏移特性换算出的组件放置基准位置与实际回读的 `Position`；
- 摆放记录中的 `q` 与实际回读的 `Rotation`（允许 `q` 与 `-q` 等价）。

只比较 `Scale`、只比较配置写入值，或只确认组件数量，都不能证明视觉尺寸和位置正确；最终仍以三视图为准。`ModelUnit` 整体移动后，还要回读代表子组件，确认没有重复偏移或漂移。

当前编辑器编辑态实测 `ModelUnit:GetBoundingBox()` 可能返回 `nil`，不能作为视觉包围盒依据。`GetProperty("Size")` 仅用于异常筛查；单件和组合体的视觉尺寸、中心与位置按 [geometry-calibration.md](geometry-calibration.md) 的三视图流程核对。

## 4. 资源与外观

```powershell
& $CLI editor-unit get-property <unit_id> RenderMeshId --json
& $CLI editor-unit get-property <unit_id> SkinId --json
& $CLI editor-unit get-property <unit_id> UseSkinList --json
& $CLI editor-unit get-property <unit_id> SkinSlots --json
& $CLI editor-unit get-property <unit_id> ModelColor1 --json
& $CLI editor-unit get-property <unit_id> ModelAlpha --json
& $CLI editor-unit get-property <unit_id> CastShadow --json
```

检查网格/皮肤搭配、颜色、透明度、投影和材质角色是否符合用途。单皮至少回读 `SkinId`；使用多槽位时同时核对 `UseSkinList`、每个 `SkinSlots[i].SkinId` 和槽位颜色。材质颜色正确不能排除几何或点偏移特性换算错误；需要局部细节时按 [材质与外观](materials.md) 复核。

皮肤字段写入成功不等于渲染生效。不存在的 id 可能读回脏值并静默回退；换肤后至少跨一个渲染帧再截图，先建立噪声基线再比较变化。多槽位和负向样本的验证按 [皮肤挂载与场景应用](skins.md#验证) 执行。

对大面积或非均匀缩放的组件，检查皮肤纹样的比例、清晰度和重复密度。近景出现纹样拉长或发糊时，按 [缩放与纹理密度](materials.md#缩放与纹理密度) 调整分块与缩放，不把问题归因于截图分辨率。

## 5. 脚本化构建状态

一次提交后检查构建根的状态属性：

```text
SceneBuildState: queued → building → verifying → complete / needs_visual_validation / failed
SceneBuildDone / SceneBuildTotal / SceneBuildVerified
SceneBuildBaseCount / SceneBuildGeometryChecked / SceneBuildGeometrySkipped
SceneBuildColliders / SceneBuildError
```

```lua
local world = editor:GetService("World")
local root = assert(world:FindFirstChild("<build-root>"))

for _, key in ipairs({
    "SceneBuildState",
    "SceneBuildDone",
    "SceneBuildTotal",
    "SceneBuildVerified",
    "SceneBuildBaseCount",
    "SceneBuildGeometryChecked",
    "SceneBuildGeometrySkipped",
    "SceneBuildColliders",
    "SceneBuildError",
}) do
    print("SCENE_BUILD_ATTR", key, tostring(root:GetAttribute(key)))
end
```

同时检查：

- 构建根唯一且归属正确；
- `SceneBuildBaseCount` 大于 0，并与当前批次实际使用的资产种类一致；
- `SceneBuildTotal` 与当前批次的摆放记录数量一致；
- `SceneBuildGeometryChecked` 等于 `SceneBuildTotal` 时才接受 `complete`；
- `SceneBuildGeometrySkipped` 大于 0 时，状态必须是 `needs_visual_validation`，不能报告完成；
- 结构回读中逐件记录位置、`Size`、旋转、颜色、透明度、投影和物理状态，用于定位异常；
- 碰撞体和物理字段只用于确认物理层状态，不参与视觉校准；实际检查见 [物理验收](../physical/validation.md)；
- 预设实例额外检查根类型、直接子组件数量、根放置基准、`PrimaryPart`、根坐标/旋转和名称/分组；实例根通常为源组件数 + 1 个 `Link`；
- 运行中或超时后先核实原任务，不重复重放。

`needs_visual_validation` 表示自动尺寸检查没有覆盖全部组件，不是“基本完成”。必须补足实际尺寸检查和近景截图后，才能进入下一批。

直接编辑或预设实例没有这些构建状态属性时，仍按第 2–4 节和第 6 节完成同等检查。

构建状态、配方和模板见 [脚本化场景搭建](scripted-scene-build.md)。

## 6. 截图与画面验收

### 先选通道

以 `$CLI screenshot --help` 列出的通道与参数为准；多实例环境沿用本次已确认的 `--editor-instance`。

| 需求 | 通道 |
|---|---|
| 编辑态俯视布局、只看场景结构 | 支持离屏时用 `screenshot offscreen`；不支持时使用 `screenshot editor` 并标明包含编辑器绘制内容 |
| 确认编辑器界面、视口材质表现 | `screenshot editor` |
| 运行时外观和试玩验收 | 确认 `in_game_runtime=true` 后使用 `screenshot game`；编辑态嵌入的游戏视口不算试玩证据 |

```powershell
& $CLI --json screenshot editor -o ./tmp/editor-view.png
& $CLI --json screenshot game -o ./tmp/game-view.png
```

默认使用 CLI 的尺寸和格式；只在细节无法判读且当前通道支持相应参数时提高分辨率。`--stdout` 不与 `--json` 同用；用 JSON 返回的实际路径读取图片，不凭文件名猜扩展名。

### 三视图是视觉校准的强制门禁

每个需要校准尺寸、位置或标高的对象/批次，都必须拍以下三张图。三张图都要让目标与批次级标定基准或覆盖该区域的 `1×1×1` 方块同框：

| 视图 | 相机方向 | 主要核对 |
| --- | --- | --- |
| 正视 | 沿 ±Z 看目标 | X / Y 尺寸、左右位置和高度 |
| 侧视 | 沿 ±X 看目标 | Z / Y 尺寸、前后位置和高度 |
| 俯视 | 沿 ±Y 看目标 | X / Z 尺寸、占地和相对位置 |

等尺寸判读优先使用正交视角；不能正交时固定机位、观察距离、光照和曝光。每张图都要记录实际路径、机位和正交参数。缺少任一视图、方块尺不在同框、画面不可判读时，视觉校准未完成，不能进入下一批或组装整体。

### 每批必须有的画面

- **三视图**：按上表完成正视、侧视、俯视，作为尺寸、位置和标高的校准依据；
- **批次整体近景**：能看清当前批次的主体轮廓、主要尺寸和相对位置；
- **接缝或接触面**：跨水段、桥头、台阶、墙顶、屋面、栏杆和岸线等接口单独取景；
- **前后对比**：修改前有既有内容时，固定机位、观察距离、光照和曝光做对比。

目标区域超出批次级标定基准覆盖范围时，在该区域补一个同源的 `1×1×1` 参考块，验收结束后和脚手架一起删除。只有全景、只有属性回读或三视图不完整的批次，不算通过。

### 只截需要判读的内容

- 需要判读整体位置关系时保留一张全景；接缝、材质和支承另取局部图。不让一张图同时承担整体和细节判断。
- 支持按对象取景时，优先精确名称；同名多个会合并取景，应改按 `UnitID` 定位。只关注一个子物体时不框整棵子树。
- 平面布局、占地范围优先俯视，接缝和标高用侧视，构图用常规斜视；需要对比修改前后时固定机位、观察距离、光照和曝光。等尺寸判读优先正交视角。

### 截图后归还相机控制

直接截图沿用当前视口，不主动切换相机模式。确需脚本取景时，先记录原机位和控制模式，临时切到 `Enums.CameraType.Scriptable`，等新视角渲染后再截图。

每张截图结束后立即在同一编辑器实例恢复原机位和控制模式；原来是手动控制时，切回 `Enums.CameraType.Custom`。将恢复放在成功和失败都会执行的清理步骤中，取景或截图失败、超时也要恢复。多机位逐张恢复，不等整批结束；恢复失败时先处理相机状态，再继续取景。

### 先读自述，再判图

- 核对取图通道、实际尺寸、目标范围与文件路径；若输出包含目标包围盒、`camera.applied` 或 `camera.restored`，检查取景是否对准、机位是否还原。
- 网格是空间标尺，不是几何体；坐标轴、选中描边、边界框和面板也不是场景内容。带网格图不用于尺寸与对齐结论。无法解释的元素先标注，不据此下结论。
- 黑屏、旧帧或与改动不符的画面不算验收证据。回到目标实例，必要时恢复并前置窗口后重截；无法取得有效画面就报告未完成。

## 7. 目视检查

- 建筑、道路、水面是否落在同一地面基准；
- 树、灯、花盆是否悬空或埋入地面；
- 圆弧接缝是否连续，圆心是否对齐；
- 屋顶板端点是否落在屋脊或檐口；
- 物体之间是否有明显穿插；
- 大面积缩放表面的纹样是否被拉长、发糊，密度是否与相邻同材质一致；
- 共面叠层是否已明确上下关系并沿法线留出约 `0.1` 的间距，近景斜视是否有闪烁或斑纹；
- 玻璃、水面和多层透明是否正确；
- 主轮廓、比例、材质和构图在代表性机位是否成立。

截图不可靠时，用相机聚焦或正交俯视重试。单批近景没有通过时，不进入下一批。

## 8. 保存与常见误判

按 [保存、试玩和日志](../common/editor-operations.md#保存试玩和日志) 操作。最终保存前清理所有非最终成果的产物：场景级和批次级标定脚手架、临时参考块、标定样本、调试标记、临时容器、未使用的种子/预设、一次性脚本和临时数据文件；保留已固化的基础几何数据和最终资源。保存后确认实际目标地图和构建根能独立回读，再重开地图确认没有残留。保存超时先看状态、日志和目标目录，不连续重发。

- `map save` 回包超时不等于保存失败；先查状态和日志。
- `editor-unit` 超时不等于组件不存在；先确认编辑器是否在加载、保存或试玩。
- 截图 `success=true` 不等于当前帧；看尺寸、亮度和内容变化。
- 属性回读正确、`SceneBuildState=complete` 或全景看起来成立，都不等于单批视觉通过。
- `Size` 回读与配置一致，不等于基础几何数据或视觉结果正确；必须有三视图和方块尺校准。
- 近景纹理发糊不一定来自分辨率；先检查组件缩放是否把皮肤纹样拉长。
- Z-fighting 在静态全景或单一机位可能看不出来；没有近景、斜视和多机位检查时，不判定层叠通过。
- 属性回读、`SceneBuildState=complete` 或全景截图都不能替代三视图；缺少正视、侧视或俯视时，视觉校准未完成。
- `needs_visual_validation` 不能报告为完成；先补足尺寸检查和近景。
- 静态优化后运行时层级可能变化；不要用运行时树反推编辑器层级。

## 9. 联验示例：既有水池两岸与小亭

以既有水池两岸与小亭为例，视觉验收关注新增件与原有组件的接口，不重做池底或检查游泳。

1. 先回读原有步道两端的锚点、标高和新增跨水段的承载面，以及新增件的 `Size`、`Position` 和旋转，用于定位异常。
2. 用正视、侧视、俯视三张图核对坡面与墙顶接缝、脊线和桥头；目标构件必须与 `1×1×1` 方块或 XYZ 脚手架同框，再补近景。
3. 若桥头悬空，按实测锚点修正新增跨水段，不抬高原有道路或加遮挡物；若屋面漏空，先修坡面基底而非加密瓦件。修复后只复查受影响的模块及其连接。
