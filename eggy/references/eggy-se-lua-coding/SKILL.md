---
name: eggy-se-lua-coding
description: |
  蛋仔派对状态同步编辑器 Lua 代码编写技能。提供开发流程、API 探索、核心代码模式、编码规则等参考。

  使用场景：编写蛋仔派对相关 Lua 代码时。
---

# Lua 开发指南

## 专业的开发流程

1. 需求分析
2. 代码实现设计
3. 实现计划指定
4. 按计划实现
5. 测试验证

## 项目代码结构

```
LuaSource_<project_name>/
├─ data/                     # 当前项目数据文件
│   ├─ CustomAsset.lua          # 当前项目使用的外部内容（需通过 Eggitor 插件手动导出、更新）
│   ├─ OfficialAsset.lua        # 当前项目使用的官方内容（需通过 Eggitor 插件手动导出、更新）
│   ├─ Prefab.lua               # 当前项目的预设资源（需通过 Eggitor 插件手动导出、更新）
│   └─ UINodes.lua              # 当前项目的 UI 节点（需通过 Eggitor 插件手动导出、更新）
├─ common/                   # 客户端、服务端同时使用的 Lua 脚本
├─ client/                   # 只有客户端使用的 Lua 脚本
│   └─ main.lua                 # 客户端逻辑入口文件
└─ server/                   # 只有服务端使用的 Lua 脚本
    └─ main.lua                 # 服务端逻辑入口文件
```

- 除非有特殊要求，所有代码**必须**放在 `data` 、`client` 、`common` 、`server` 文件夹内。
  - `data`：客户端、服务端都可 `require` ，用于存放数据类脚本，例如配置文件等。内部脚本**不可使用** `common` 、`client` 、`server` 下的其他脚本。
  - `common`：客户端、服务端都可 `require`，用于存放双端通用的脚本，例如通用的数据结构、算法、以及定义等。内部脚本**不可使用** `client` 、`server` 下的其他脚本。
  - `client`：只客户端可 `require`，客户端逻辑脚本。内部脚本**不可使用** `server` 下的其他脚本。
  - `server`：只服务端可 `require`，服务端逻辑脚本。内部脚本**不可使用** `client` 下的其他脚本。
- `require` 时需要带上文件夹的名字，例如：`require("common.xxx")`。
- 请保证两个 `main.lua` 文件的逻辑干净、整洁，以免影响地图加载和初始化。
- 除了以上提到的点以外，写代码时仍需要先了解项目结构，不要引用不存在的文件夹和文件，确保代码会被正常执行。

## API 探索

1. 先查询当前官方知识库：当前环境提供检索工具时用它；否则用 `$CLI docs search "<原始问题>" --docset game-api --limit 3`
2. 本地参考或旧 SDK 只能帮助定位关键词；类型、签名、realm 与废弃状态以当前官方 Game API 为准

## 代码编辑

- **必须**使用提供的文件写入工具来确保写入的代码是 UTF-8 编码的，**禁止**使用其他任何方式（例如依赖命令行）尝试修改代码。
- 修改统一使用严格匹配并替换的形式：

    ```
    ------- SEARCH
    <exact-content-to-replace>
    =======
    <content-to-replace-with>
    +++++++ REPLACE
    ```

- 如果单一文件有多处修改，不要包含不修改的部分整体替换，已保留的代码为分界线逐块替换修改。
- 如果需要新建文件，则在 `<exact-content-to-replace>` 留空并要求创建新的文件。
- 若本地磁盘编辑的 Lua 不会自动进入编辑器（终端 / CI / 纯 CLI 环境），试玩运行的是编辑器内存中的代码，编辑完成后必须 `$CLI code push` 才生效（同步约定见根技能 `SKILL.md`《通用约定》）；由编辑器插件自动同步时无需 push。

## 核心代码模式

### 逻辑帧时序

```
              帧开始 / 新的一帧 Δt
                  │
                  ▼
   【物理仿真】固定步长，单帧 0~N 次
        ┌────────────────────┐
   ┌───▶│ PreSimulation      │  写入力/速度、碰撞预处理
   │    └─────────┬──────────┘
   │              ▼
   │    ┌────────────────────┐
   │    │ 物理更新           │  引擎物理步进
   │    └─────────┬──────────┘
   │              ▼
   │    ┌────────────────────┐
   │    │ PostSimulation     │  读取碰撞、修正
   │    └─────────┬──────────┘
   │              │
   └──────────────┤  累积时间 ≥ 步长 → 回到 PreSimulation（单帧 0~N 次）
                  │  累积时间 < 步长 ↓ 退出循环
                  ▼
   【帧逻辑】每帧一次
        ┌────────────────────┐
        │ Heartbeat          │  仿真结束心跳，物理已定稿
        └─────────┬──────────┘
                  ▼
        ┌────────────────────┐
        │ FrameUpdate        │  游戏主逻辑
        └─────────┬──────────┘
                  ▼
        ┌────────────────────┐
        │ 内置逻辑更新       │  状态机 / 动画 等
        └─────────┬──────────┘
                  ▼
        ┌────────────────────┐
        │ PostFrameUpdate    │  相机跟随、收尾
        └─────────┬──────────┘
                  ▼
   【渲染】
        ┌────────────────────┐
        │ 渲染               │  提交绘制
        └─────────┬──────────┘
                  ▼
              帧结束 → 下一帧
```

监听帧事件：
```
game:GetService("RunService").{PreSimulation|\PostSimulation|\Heartbeat|\FrameUpdate|\PostFrameUpdate}:Connect(function() ... end)
```

### 单位（ Unit ）

单个逻辑物件单元。单位有不同的类型，最基础类是 `Unit` 类，通过扩展定义出各类具备高级特性的特殊单位类（例如：SpaceUnit / WorldUnit / HumanUnit等）。

单位的扩展方式有两种：

    1. 继承：
        - 不同类型的单位本身具有该类型专属的属性、函数、事件，子类型单位会继承其父类型单位的所有属性、函数、事件。
        - 所有被继承的属性可以直接进行属性访问（ `unit.<property>` ）。
    2. 组合：
        - 单位本身也可作为其他单位的属性，可以通过将单位实例赋值到其他单位的某个属性上来扩展这个被赋值的单位
        - 以组合形式扩展的单位上的属性，需要先通过 `unit:FindFirstChildOfClass(<type>)` 获取扩展的单位，再进行属性访问（ `unit:FindFirstChildOfClass(<type>).<property>` ）。

创建单个 Unit、从资产整体创建 Unit、`game` 与 `World` 两入口的区别、`Parent` 与 3D 场景挂载（活跃状态）、官方资源与自定义资源差异（自定义资源须走异步接口）、`EffectId` 用法等**所有 Unit 创建相关教学**，统一见 → [创建单位指引](references/create-unit-and-asset.md)。

### 资产（ Asset ）

由一个或多个单位构成的集合。从资产整体创建 Unit 的方式见上方 [创建单位指引](references/create-unit-and-asset.md)。

### ID （ Uri ）系统：

1. 官方制作的内容一定都以 `official://` 开头，所有内容都已经在游戏本体内内置，具体可以查询云端知识库：当前环境提供检索工具时用它，否则用 `$CLI docs search "<问题>" --docset asset`
    - 资源：`official://<resource_type>/<id>`
    - 资产：`official://preset/<id>`
    - 查到候选 ID 后先到技能包内 `official-assets/` 对应 CSV 打开 `预览` 图确认外观，再写进代码；清单与流程见 [官方资产目录 official-assets](../_shared/asset-catalog.md)。
2. 用户生产的内容统一使用 `custom://<id>` 格式，所有内容统一通过编辑器自带的资源商店获取，获取时会自动获取内容对应的类型

### 创建定时器
---@param repeatCount Int 重复次数
---@param interval Float 时间间隔
---@param execute Bool 是否立即执行
---@param func Callable 回调函数
---@return Timer 计时器对象 
function TimerService:CreateTimer(repeatCount, interval, execute, func) end

local timerService = game:GetService("TimerService")
local timer = timerService:CreateTimer(1, 0.3, true, function()
    --do
end)

`CreateTimer` 创建后会自动启动，不要重复调用 `timer:Start()`；计时器暂停后如需从暂停位置继续，应调用 `timer:Resume()`，而 `Start()` 会按完整计数重新开始。`repeatCount = -1` 表示无限循环。持久定时器使用完后，设置为 `nil` **不会**关闭定时器，需要调用 `timer:Cancel()`。

## 编码规则（请遵守）

### 基础规则

1. 坐标：左手坐标系，Y 轴向上
2. 逻辑帧：30 帧/秒
3. 沙盒限制：无 `io` / `os` / `package` / `debug` 库（完整白名单见 [Lua 运行环境](references/lua-env.md)）
4. 性能：优先事件而非 Tick 轮询
5. 所有 Lua 文件必须使用 UTF-8 编码

### 已默认注入的全局对象禁止 require

| 对象 | 用途 |
|---|---|
| `math` | 数学库 |
| `Enums` | 枚举常量 |
| `game` | 游戏运行时服务总入口 |
| `editor` | 编辑器编辑时服务总入口 |
| 所有 Data 类 | 数据类 |

### Enums 枚举使用

使用必须从 `Enums.` 开始，不可省略：`Enums.<enum_type>.<enum_name>`

### Vector3 分量直接访问

```lua
-- 仅对当前类型 API 明确公开 GetPosition 的对象调用，例如 HumanUnit / EggyUnit。
local pos = humanUnit:GetPosition()
local x = pos.x  -- 正确
```

不要把类型专属方法写成所有 `Unit` 都具备的通用方法；其他单位优先读取该类型公开的 `Position` 属性。

### Quaternion 构造单位要与接口匹配

```lua
local identity = Quaternion.New(0, 0, 0, 1)                 -- x, y, z, w 分量
local yaw180 = Quaternion.FromEulerAngles(0, 180, 0)         -- 欧拉角接口使用度
local yaw180ByAxis = Quaternion.FromAxisAngle(Vector3.New(0, 1, 0), math.pi) -- 轴角使用弧度
```

`Quaternion.New` 必须传四个四元数分量，不能把三个欧拉角传进去。

### 随机数

底层框架已设置随机数种子，不需要重新设置

### 定时器内禁止浮点累加判断结束

`TimerService:CreateTimer(repeatCount, interval, immediate, callback)` 的 `repeatCount` 是固定的，回调次数确定。在回调内用整数 `tickCount` 计数，禁止用 `elapsed = elapsed + interval` 浮点累加后与目标时间比较——浮点累加可能永远达不到阈值，导致结束逻辑不触发。

```lua
local timerService = game:GetService("TimerService")

-- 错误：浮点累加 + 条件判断，repeatCount 耗尽时 elapsed 可能 < duration
local elapsed = 0
local totalTicks = math.ceil(duration / interval)
timer = timerService:CreateTimer(totalTicks, interval, false, function()
    elapsed = elapsed + interval
    if elapsed >= duration then  -- 可能永远为 false
        -- 结束逻辑
    end
end)

-- 正确：整数计数，用 tickCount 计算进度和判断结束
local tickCount = 0
local totalTicks = math.ceil(duration / interval)
timer = timerService:CreateTimer(totalTicks, interval, false, function()
    tickCount = tickCount + 1
    if tickCount >= totalTicks then
        -- 结束逻辑
    end
end)
```

## 参考文档

- [Lua 运行环境、沙盒约束](references/lua-env.md)

## 具体功能请参考

- [创建单位（单个 CreateUnit / 从资产整体 LoadUnitAsset）](references/create-unit-and-asset.md)
- [UI 界面（ EUI ）](references/features/eggy-se-lua-coding-eui/SKILL.md)（改造前先用 [EUI 离线导出](../_shared/eui-export.md) 取快照）
- [单位](references/features/eggy-se-lua-coding-unit/SKILL.md)
- [客户端、服务端通信](references/features/eggy-se-lua-coding-server-client-msg/SKILL.md)
- [入门示例/碰撞检测/倒计时/RemoteEvent通信](references/demos/guide-minigame-demo.md)
- [钓鱼系统/商店/DataStore存档/触发器区域/Tween动画](references/demos/fishing-demo.md)
- [PVP匹配/多战场管理/Controller事件/物理击退/头顶血条](references/demos/1v1-arena-demo.md)
- [飞行物自动对战/装备系统/子弹轨迹/贝塞尔曲线/核心特效](references/demos/combat-demo.md)
