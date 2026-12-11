# 脚本化场景搭建

用作者整理的造型配方和一份编辑态 Lua，在编辑器内批量摆放当前批次的组件并完成回读，这一流程称为脚本化搭建。适合组件多、重复结构多、旋转多或需要稳定随机分布的新场景；局部修改优先使用直接编辑或预设。

本文属于视觉层的脚本化搭建，主要处理可见几何、基础几何数据和摆放记录。`physical` 字段只负责把物理/碰撞开关传给组件；物理代理、碰撞测量和通行验收见 [物理层入口](../physical/README.md)。

## 数据链路

```text
设计输入
  → 立即分治与切批（粒度随构造细化）
  → 批次级标定基准就位
  → 当前批资产校准 → 基础几何数据固化（复用或实测）
  → 整体摆放：摆放记录（base 引用、feature、target、目标尺寸、四元数、物理策略）
  → 模板解析：scale = size / nativeSize
                position = target - rotate(featureOffset × scale, q)
  → 单批构建：先整体摆放
  → 外观细化：皮肤 → 材质 → 颜色（颜色字段来自摆放记录）
  → 单批验收：方块尺 + 三视图、位置、近景和接缝截图
  → 下一批重复
  → 集成：接线、融合、接缝、整体构图
  → 清理非最终产物
```

基础几何数据是组件本身的尺寸、放置基准和按需记录的 features；摆放记录描述本次实例的哪个点偏移特性落到哪里、多大、朝向；颜色等实例外观字段在单批外观阶段处理。模板把两者换算成可直接写入场景的姿态。基础几何数据只维护一次，摆放记录通过 `base` 字段引用它。

每批只校准本批实际使用的资产；校准结果固化为基础几何数据后，后续批次直接按 `base` 键引用，不重复测量。

## 基础几何数据与摆放记录

**基础几何数据**来自 [geometry-calibration.md](geometry-calibration.md) 的测量结果，或直接取 [official_primitives_data.lua](../../assets/official_primitives_data.lua) 里的官方记录。官方记录中的 `assetId`、`meshId`、`nativeSize` 和已有 features 视为已校准，不重复测量；只补当前资产缺失且本次要用的 features。该文件需要放在目标项目的 `data/` 目录下（与 `CustomAsset.lua`、`OfficialAsset.lua` 同级），再由构建脚本按项目实际加载方式引用；不能加载时，把当前批次用到的记录复制进 `c.bases`。

基础几何数据只写换算需要的字段，不写本次摆放的位置、颜色、物理策略或名称：

```lua
local geometryData = {
    assetId = "official://preset/106301",
    meshId = "official://mesh/59268",
    nativeSize = { 1, 1, 1 },
    features = {
        bottomCenterPointOffset = { 0, 0, 0 },
        centerPointOffset = { 0, 0.5, 0 },
        topCenterPointOffset = { 0, 1, 0 },
    },
}
```

`features` 是组件特性集合，不是固定格式，按实际描述和摆放需要记录。所有值均为 `Scale = 1` 时的局部值，不带缩放。点偏移特性的键名以 `PointOffset` 结尾，值为相对组件放置基准的局部坐标偏移；例如 `bottomCenterPointOffset`、`centerPointOffset`、`topCenterPointOffset`，也可以按结构需要记录 `leftFootPointOffset`、`openingCenterPointOffset` 等。方向特性以 `Direction` 结尾，半径、截面尺寸、圆弧角度和数量直接使用数值，空心、内凹和仅碰撞使用布尔值。通用点偏移特性可由 `nativeSize` 和放置基准换算；未确认的 `features` 项不写入；模板选择不存在的点偏移特性时会直接失败，不能退回中心或使用估算值。

官方预设的通用点偏移特性已写入 [official_primitives_data.lua](../../assets/official_primitives_data.lua)。以 `1×1×1` 方块为例，放置基准在底面中心，所以 `bottomCenterPointOffset = {0, 0, 0}`、`centerPointOffset = {0, 0.5, 0}`、`topCenterPointOffset = {0, 1, 0}`。

**摆放记录**只写本次实例的差异，并引用基础几何数据的键：

```lua
local partSpec = {
    base = "official.preset.106301",
    feature = "centerPointOffset",
    name = "site_path_edge",
    group = "site_base",
    target = { -7.8, 1.0, 0 },
    size = { 0.5, 0.4, 16 },
    q = { 0, 0, 0, 1 },
    color = 0xEADBB4,
    physical = true,
    alpha = 1,
    shadow = true,
}
```

- `base` 是基础几何数据表的键，官方记录使用 `official.preset.*`，例如 `official.preset.106301`。
- `feature` 是基础几何数据中已记录的三维点偏移特性名称，必须存在且值为 `{x, y, z}`。
- `target` 是所选点偏移特性在本次实例中的世界落点，不是组件放置基准的坐标。
- `size` 是本次实例沿组件原生轴的目标实际尺寸；`scale` 由模板按 `size / nativeSize` 计算。
- `q` 按 `{x, y, z, w}` 顺序读取；只写旋转，不写欧拉角字符串。
- `name` 在当前构建根内稳定且唯一；`group` 用于编辑层级，不是运行时物理分组。
- `color` 是必填的整数颜色值，例如 `0xEADBB4`；`alpha`、`shadow` 和 `physical` 按需填写。
- `physical` 控制物理/碰撞开关；`motion` 是运动根分组键，不是动画数据。

模板内部会把每条摆放记录解析成包含 `preset`、`mesh`、`position`、`scale` 等字段的构建记录。这个解析结果是模板私有的，不手写，也不要把 `position`、`scale` 直接写进 `c.parts`。

官方基础几何数据使用示例：

```lua
-- 模块名按项目实际的 data 加载方式调整。
local officialPrimitives = require("data.official_primitives_data")

local c = {
    root = "Build_Site_A",
    bases = {
        ["official.preset.106301"] = officialPrimitives["official.preset.106301"],
    },
    parts = {
        {
            base = "official.preset.106301",
            feature = "bottomCenterPointOffset",
            name = "site_path_edge",
            group = "site_base",
            target = { -7.8, 0.8, 0 },
            size = { 0.5, 0.4, 16 },
            q = { 0, 0, 0, 1 },
            color = 0xEADBB4,
            physical = true,
        },
    },
}
```

`c.bases` 只放当前批次实际用到的记录，不要求把整份官方数据全部加载进构建脚本。每批只读取本批使用的资产，避免上下文过载和无关数据干扰。

## 造型函数示例

以下函数是组织摆放记录的示例，不是模板内置函数，也不是固定接口。它们返回摆放记录，不直接创建组件；`base` 键必须存在于当前批次使用的基础几何数据中。

```lua
local function box(name, target, size, color, options)
    options = options or {}
    return {
        base = options.base,
        feature = options.feature or "centerPointOffset",
        name = name,
        group = options.group,
        target = target,
        size = size,
        q = options.q or { 0, 0, 0, 1 },
        color = color,
        physical = options.physical,
        alpha = options.alpha,
        shadow = options.shadow,
        motion = options.motion,
    }
end

local function cylinder(name, target, radius, height, color, options)
    local size = { 2 * radius, height, 2 * radius }
    return box(name, target, size, color, options)
end

local function quaternionFromYAxis(direction)
    local x, y, z = direction[1], direction[2], direction[3]
    local length = math.sqrt(x * x + y * y + z * z)
    x, y, z = x / length, y / length, z / length
    local horizontal = math.sqrt(x * x + z * z)
    if horizontal < 0.000001 then
        if y >= 0 then
            return { 0, 0, 0, 1 }
        end
        return { 1, 0, 0, 0 }
    end
    local s = math.sqrt(math.max(0, (1 - y) / 2))
    local c = math.sqrt(math.max(0, (1 + y) / 2))
    return { z / horizontal * s, 0, -x / horizontal * s, c }
end

local function bar(name, from, to, radius, color, options)
    assert(options and options.base, "bar 需要基础几何数据键")
    local target = {
        (from[1] + to[1]) / 2,
        (from[2] + to[2]) / 2,
        (from[3] + to[3]) / 2,
    }
    local dx = to[1] - from[1]
    local dy = to[2] - from[2]
    local dz = to[3] - from[3]
    local length = math.sqrt(dx * dx + dy * dy + dz * dz)
    local q = options.q or quaternionFromYAxis({ dx / length, dy / length, dz / length })
    local size = { 2 * radius, length, 2 * radius }
    return box(name, target, size, color, {
        base = options.base,
        feature = options.feature or "centerPointOffset",
        group = options.group,
        q = q,
        physical = options.physical,
        alpha = options.alpha,
        shadow = options.shadow,
        motion = options.motion,
    })
end
```

`cylinder` 的目标尺寸使用 `(2 × radius, height, 2 × radius)`，不要混用半径、直径和缩放值。`bar` 的方向和四元数由端点决定；编辑器 Lua 数值类型不兼容时，先把结果算成常量再传入。

常见结构组合示例：

| 构造 | 实现方向 | 必须检查 |
| --- | --- | --- |
| 石拱 | 两侧墩柱 + 沿半圆采样的旋转石块 | 门洞净空、拱顶连续，不能用整块实体填满 |
| 桥面 | 等间距木板 + 下方纵梁，承重板和装饰分开 | 两岸衔接、板缝、有效碰撞厚度 |
| 栏杆 | 起止点生成立柱、横杆或斜杆 | 与台阶、水岸、桥头接合 |
| 齿轮 | 中心圆柱 + 环向排列齿块 | 轮轴、支架和旋转平面 |
| 花池 | 石质底座、压边、土面、树、灌木和花簇 | 土不穿石、树根贴地、道路净空 |
| 屋顶 | 先搭 [连续坡面](construction-patterns.md#屋面)，按需加屋脊、山墙和檐口 | 坡向、脊檐接合和纹样尺度 |
| 树冠 | 树干/分枝 + 多个错位叶簇，控制内暗外亮和轮廓 | 避免单个球体、重复同规格和遮挡主体 |

函数参数表达跨度、宽度、台阶数和坡度，避免散落大量魔法坐标。固定随机种子，保证刷新和重跑结果稳定。

## 尺寸和放置基准计算

所用预设的校准值见 [geometry-calibration.md](geometry-calibration.md)。对选中的 feature、它的世界落点 `target`、实际尺寸 `size`、四元数 `q`，以及原生尺寸 `nativeSize`：

```lua
local function rotateByQuaternion(v, q)
    local qx, qy, qz, qw = q[1], q[2], q[3], q[4]
    local tx = 2 * (qy * v[3] - qz * v[2])
    local ty = 2 * (qz * v[1] - qx * v[3])
    local tz = 2 * (qx * v[2] - qy * v[1])
    return {
        v[1] + qw * tx + (qy * tz - qz * ty),
        v[2] + qw * ty + (qz * tx - qx * tz),
        v[3] + qw * tz + (qx * ty - qy * tx),
    }
end

local scale = {
    size[1] / nativeSize[1],
    size[2] / nativeSize[2],
    size[3] / nativeSize[3],
}

local featureOffset = features[feature]
local localOffset = {
    featureOffset[1] * scale[1],
    featureOffset[2] * scale[2],
    featureOffset[3] * scale[3],
}

local offset = rotateByQuaternion(localOffset, q)
local position = {
    target[1] - offset[1],
    target[2] - offset[2],
    target[3] - offset[3],
}
```

模板会自动完成这段换算，构建脚本只提供 `base`、`feature`、`target`、`size` 和 `q`。以上例数据计算：`scale = {0.5, 0.4, 16}`，`target = {-7.8, 1.0, 0}`，`position = {-7.8, 0.8, 0}`。

`size` 会在三个轴上直接改写组件缩放，皮肤纹样也会按同一比例拉伸。道路、长墙、栏杆和大幅砖纹不要用一个组件覆盖整段，应拆成纹理密度一致的重复段；必须非均匀缩放时，按 [材质与外观](materials.md#缩放与纹理密度) 检查近景清晰度。

`feature` 只能选择该基础几何数据 `features` 中的三维点偏移特性；键名不以 `PointOffset` 结尾或值不是 `{x, y, z}` 时模板直接失败。`q` 按 `{x, y, z, w}` 读取，模板会先归一化。旋转后的偏移是三维向量，不能只在世界坐标的 Y 轴上减去某个高度。输入先检查有限值、正尺寸和四元数归一化。

模板创建组件并写入 `Scale` 后，会用 `unit:GetProperty("Size")` 回读实际渲染尺寸，并与摆放记录的 `size` 逐轴比较。`Size` 是当前版本可用的渲染层尺寸，等于 `Scale × ModelBaseSize`；只比较 `Scale` 不能发现基础几何数据写错。若某个单位读不到 `Size`，模板不会报告 `complete`，而是标记为 `needs_visual_validation`。这一检查只是结构自检，不是视觉校准；无论状态是否为 `complete`，单批仍需按 [视觉验收](validation.md#三视图是视觉校准的强制门禁) 完成方块尺和三视图。

## 一次提交与批次

“一次提交”指一次编辑态 Lua 调用，不是每个组件一次 CLI。

使用 [scripted-build.lua.template](../../assets/scripted-build.lua.template) 作为起点，把 `__CONFIG__` 替换为 Lua 表字面量，不能直接塞 JSON。每一份脚本只处理一个批次，使用一个独立构建根；不要用同一构建根重复提交。

模板字段：

| 字段 | 含义 |
| --- | --- |
| `root` | 构建根的唯一名称；存在时模板拒绝重放 |
| `bases` | 当前批次使用的基础几何数据表，由数据文件或实测记录填充 |
| `parts` | 摆放记录数组；每条只写 `base`、`feature`、`target`、`size`、`q` 等，不写 `position` / `scale` |
| `spawn` | 可选；需要移出出生点时传入编辑器世界坐标 |
| `parentRoot` | 可选；把构建根挂到现有容器下 |
| `skinId` | 可选；显式传入时对整个批次使用同一 `SkinId`，省略时不写皮肤、使用组件默认皮肤；多槽位和皮肤挂载见 [皮肤挂载与场景应用](skins.md) |
| `staticOptimization` | 可选；写入 `IsStaticOptimization` |

模板会清空选择集、创建构建根 `Folder`、解析 `bases` 和 `parts`，在 `Task:Defer` 中批量创建、显式设置姿态、逐件回读并写入状态属性。它不会自动保存地图，也没有取消、断点恢复或通用差异更新能力。

批次外观按 [批次外观顺序](materials.md#批次外观顺序) 规划：先完成整体摆放，再处理皮肤、材质和颜色。模板中的 `skinId` 只覆盖单皮批次；多槽位和 `MaterialParamList` 需要在本批次内单独处理。

构建状态：

```text
SceneBuildState: queued → building → verifying → complete / needs_visual_validation / failed
SceneBuildDone / SceneBuildTotal / SceneBuildVerified
SceneBuildBaseCount / SceneBuildGeometryChecked / SceneBuildGeometrySkipped
SceneBuildColliders / SceneBuildError
```

每个批次提交后，先按 [视觉验收](validation.md) 完成单批检查，再进入下一批。当前批次未通过方块尺、三视图、位置、材质和近景验收时，不开始依赖它的批次，也不组装整体。全部批次通过后，才处理跨批接线、融合、接缝和整体构图。

重复模块在当前批次验收通过后，可以保存为预设供后续批次使用；预设不是必需项，一次性或需要逐组件调整的内容继续使用摆放记录。

## 预设是可选的复用方式

脚本化搭建不要求把所有内容展开成摆放记录。预设适合把场景中可复用的一段内容（例如房屋、摊位、灯柱、栏杆段）连同模块层级、局部原点、皮肤和物理设置打包成一个可直接实例化的整体；配方只负责“放哪个模块、放在哪里、朝向如何”，不重复搭建模块内容。

**推荐使用预设**

- 同一模块在场景中重复出现，结构稳定；
- 模块内组件较多，逐个写摆放记录只是重复；
- 实例差异主要是位置、水平旋转、名称或所属分组；
- 希望先把局部原点、正面、碰撞和外观在源模块中定好，再批量放置。

**不必使用预设**

- 模块只出现一次，或每个实例都需要不同模块结构；
- 每个实例都要改子组件颜色、透明度、碰撞或组件数量；
- 需要使用尚未验证的非均匀缩放；
- 模块仍在频繁修改，且当前版本的实例同步行为未确认。

预设记录示例：

```lua
local prefabRecord = {
    prefabId = nil,
    name = "house_module_01",
    group = "buildings",
    position = { 0, 0, 0 },
    q = { 0, 0, 0, 1 },
    expectedRootType = "ModelUnit",
    expectedChildCount = nil,
}
```

预设标识 `prefabId` 属于当前地图，不要跨图复用。实例差异尽量只保留位置、旋转、名称和分组；需要不同尺寸或模块配置时，优先做预设变体，不要默认依赖实例缩放或逐个改子组件。

当前模板只处理由基础几何数据解析出的部件，不要把预设记录直接混入 `c.parts`。组合模块走 [独立的预设实例化流程](../common/editor-operations.md#预设)，实例化后核对根类型、根坐标/旋转、直接子组件数量和名称/分组。

已验证的最小预设做法是：源 `ModelUnit` → 组件标识白名单清理 → `CreatePrefabFromUnit` → `CreateAsset` 实例化 → 根旋转/移动回读。它和直接摆放可以混用；不使用预设仍然成立。

## 性能与生命周期

- 一次构建只运行一个构建任务。同名根已存在、提交超时或观察失联时先核实原任务，不盲目重放。
- 长循环使用 `Task` 的 `Defer(...)`，并周期性调用 `Wait(...)` 让出执行；不从 CLI 重发同一批次。
- 同形状、同预设、同网格、同物理策略和同皮肤的种子可以缓存为单件预设，减少重复配置；最终叶子数量和渲染成本仍然存在。
- 大图按语义模块保存检查点，不逐件调用 CLI。
- 默认不改运行时代码。需要动效时单独编写、同步并验证；移动父组件不代表子组件碰撞体一定跟随。
- 静态优化、物理和运行时可达性按任务选择，不照搬某个场景的统一开关。

## 增量更新

- 使用稳定标识和确定性名称，不依赖序号名称做长期身份。
- 增量前确认同名组件、归属和旧任务状态；只改可明确对应的自有组件。
- 保留用户后续添加的内容，不按全局同名组件批量认领。
- 跨阶段查询时重新获取场景上下文，核对归属和唯一性。

## 完成标准

一次提交成功不等于场景完成。按 [视觉验收](validation.md) 核对构建状态、位置、材质、近景和保存结果，并用方块尺和三视图完成视觉校准；有通行要求时另做试玩，未跑过的检查项保留待验证。单批未通过时不得进入下一批，也不得用整体全景或属性回读替代单批三视图。
