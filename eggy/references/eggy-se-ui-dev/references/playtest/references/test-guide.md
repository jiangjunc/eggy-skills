# 自测脚本编写指南

> 准备自测阶段的完整参考。涵盖 testspec 检测、代码分析、Name 注入、testspec 生成、基础检查、功能场景设计、等待时间规则和自测脚本编写。

**目录**

- 一、Testspec 检测与读取
- 二、代码分析（无 testspec 路径）
- 三、自动注入 Name（无 testspec 路径）
- 四、生成 Testspec（无 testspec 路径）
- 五、基础检查
- 六、功能场景设计
- 七、等待时间规则
- 八、自测脚本编写
- 九、提交前自检

---

## 一、Testspec 检测与读取

检查 `client/test/ui/testspec_{模块名}.md` 是否存在：

- **存在** → 读取 5 章（模块信息、节点清单、交互逻辑、关键常量、设计意图），跳过第二~四节，直接进入第五节（基础检查）
- **不存在** → 执行完整流程（代码分析 → Name 注入 → 生成 Testspec → 基础检查 → 编写自测脚本）

---

## 二、代码分析（无 testspec 路径）

读取被测 UI 代码，理解：

- **节点列表**：`World:CreateUnit("EUIXxx", config)` 的变量名、NodeType 与 `config.Parent` 父子层级
- **事件绑定**：OnClicked / OnTouchBegan / OnTouchEnded 回调内的操作
- **定时器**：CreateTimer 的 repeatCount / interval / execute
- **状态变量**：控制 UI 行为的 local 变量
- **常量定义**：数值型常量（如 `local CD_DURATION = 5`）

---

## 三、自动注入 Name（无 testspec 路径）

节点没有 `Name` 属性时，测试无法通过 `FindFirstChild(name)` 定位。扫描所有 `World:CreateUnit("EUIXxx", config)`：有 Name → 记录；无 Name → 自动生成并插入。

### Name 前缀映射

| 节点类型 | 前缀 | 节点类型 | 前缀 |
|---------|------|---------|------|
| EUIButton | `btn_` | EUILoadingBar | `bar_` |
| EUIImage | `img_` | EUIProgressTimer | `ring_` |
| EUITextLabel | `label_` | EUIInputField | `input_` |
| EUILayout | `panel_`/`mask_` | EUIListView | `list_` |
| EUIClippingNode | `clip_` | EUIRichTextLabel | `rtxt_` |
| CreateEffect | `fx_` | | |

> Layout 特殊处理：`SwallowTouchEnabled = true` 且 Size 接近全屏 → `mask_` 前缀；否则 → `panel_`。
> 功能名从变量名推断（去掉类型后缀），冲突时追加 `_2`、`_3`。

### 注入格式

```lua
-- 注入后
local lightBtn = game:GetService("World"):CreateUnit("EUIButton", { Parent = lightGroup,
    Name = "btn_lightAttack",  -- [auto-name]
    NormalImage = "official://image/10098",
})
```

插入位置：`{` 之后、第一个属性之前。已有 Name 不修改。

---

## 四、生成 Testspec（无 testspec 路径）

从已注入 Name 的代码反推生成 `client/test/ui/testspec_{模块名}.md`。**格式完全复用 dev skill 规格**，参见 [testspec-format.md](../../game/testspec-format.md)。

**约束：**
- 不含 Lua 代码片段、测试步骤、UI 资源 ID、像素值
- 属性变化写明具体属性名和值；定时器参数与代码一致；常量为字面量
- 设计意图描述"代码做了什么"（从行为推断），不是"开发者想要什么"

---

## 五、基础检查

对被测代码执行检查，发现问题立即修复。有 testspec 时可跳过"模块结构"两项。

### 语法类

| 检查项 | 修复方式 |
|--------|---------|
| 非 UTF-8 / Emoji | 删除非法字符 |
| 未定义变量引用 | 补充声明或删除 |
| nil 传入数值构造 | 替换为默认值 |
| require 路径前缀错误 | 修正为 `client.`/`server.`/`test.`/`data.` |
| 模块顶层执行 UI 代码 | 包裹进 `Init()` |
| 缺少 `function M.Init()` | 添加 |

### API 合规类

| 检查项 | 修复方式 |
|--------|---------|
| 节点创建路径不统一 | 改为 `game:GetService("World"):CreateUnit("EUIXxx", { Parent = ..., ... })` |
| NodeType 缺 `EUI` 前缀 | 补全 |
| 用方法读取可见性/坐标等属性 | 改为属性直读 |
| 节点 API 与文档不符 | 改为正确 API |
| 顶层未加 Studio 守卫 | 自测脚本入口补 `RunService:IsStudio()` 判断 |

> 自测脚本自身也执行基础检查。

---

## 六、功能场景设计

功能场景 = 用户视角的完整操作流程：场景名 → 前置条件 → 操作 → 等待 → 验证（断言 + 截图）。

**第一个场景永远是"初始状态检查"**：确认节点存在 → 检查初始可见性 → 截图。

> **不需要 `require` 被测模块或调用 `Init()`。** `client/main.lua` 启动时已加载，再次调用会重复创建节点。测试直接通过 `TF.findNodeOrFail` 检查节点存在。

**后续场景从 testspec 交互逻辑推导：**

| testspec 交互 | 功能场景 |
|---|---|
| 点击 → `Visible = true` | 打开弹窗：中间态(可见) → 结束态(关闭) |
| 点击 → `Disabled = true` + Timer | 触发CD：中间态(禁用) → 结束态(恢复) |
| 长按 | 蓄力：中间态(蓄力条) → 结束态(松手消失) |
| Timer → RemoveFromParent | 定时消失：中间态(可见) → 结束态(消失) |

**双面验证**：有时间效果的场景必须验证中间态和结束态。但**每次运行只有一个最终视觉检查点**——多状态截图拆成多次独立运行，每次停在目标状态截图（见 `run-and-review-guide.md`）。

### 核心路径覆盖

测试必须覆盖所有核心路径，不得因实现困难跳过。从结局状态、分支逻辑、界面跳转三个维度反推。优先从 UI 节点属性读取状态，只有节点无法提供信息时才在代码中添加测试钩子（测试结束后删除）。

---

## 七、等待时间规则

> 断言 FAIL 时，**禁止第一时间加大等待**——先确认 UI 代码逻辑无误。

| 规则 | 等待时间 |
|------|---------|
| 即时效果（弹窗出现、状态变化） | 0.5 秒 |
| 定时效果（CD、动画） | 效果时长 + 1 秒（扣除已消耗时间） |
| 短效果（< 1 秒） | 先断言后截图 |
| 不确定时长 | 默认 3 秒 |

```
心算示例: t=0 点击(0.3) → t=0.3 检查(0.5) → t=0.8 截图(0) → t=0.8 等CD结束(CD=5s, delay=6-0.8=5.2)
```

---

## 八、自测脚本编写

### Studio 环境守卫

自测脚本入口必须加：

```lua
local RunService = game:GetService("RunService")
if not RunService:IsStudio() then return end
local TF = require("client.test.ui.ui_playtest_framework")
```

框架模块本身也会在加载时返回空表，并在 `createRunner`、`findNode`、`dispatchClick`、`runSteps` 等入口再次检查。

### 框架 API 速查

```lua
local RunService = game:GetService("RunService")
if not RunService:IsStudio() then return end
local TF = require("client.test.ui.ui_playtest_framework")
local runner = TF.createRunner("模块名")

-- 节点查找
TF.findNode(name)                        -- 按 Name 递归查找
TF.findNodeOrFail(runner, name, prefix)  -- 查找 + 断言非 nil

-- 模拟操作
TF.dispatchClick(node)                   -- 直接触发 OnClicked 信号，不做命中测试
TF.safeClick(runner, name)               -- 查找 + 断言 + 触发 OnClicked
TF.runAction(action, ...)                -- 调用业务层导出的拖拽/滑动动作
TF.safeAction(runner, name, action, ...)

-- 截图
TF.screenshot(label)                     -- 输出 [TEST:SCREENSHOT_REQUEST] 检查点
TF.screenshotStep(label)                 -- 返回检查点 step；实际截图由外部 CLI 完成

-- 断言（基础）
runner:assert(name, condition, detail)
runner:assertNotNil(name, value)
runner:assertEqual(name, actual, expected, detail)
runner:assertInRange(name, actual, expected, tolerance)
runner:assertVisible(name, node)  /  runner:assertHidden(name, node)

-- 断言（增强）
runner:assertText(name, node, expected)
runner:assertNodeRemoved(name, nodeName)
runner:assertTouchEnabled(name, node, expected)
runner:assertOpacity(name, node, expected, tolerance)

-- 变换检查
TF.assertTransform(runner, name, node, {x, y, rotation, scaleX, scaleY})

-- 场景分隔
TF.scene(name)  -- 返回步骤，输出 [TEST:SCENE] 标记
```

### 交互测试边界

当前公开 `UserInputService` 没有 `SimulateTap` / `SimulateSwipe`，`EUITouchInfo` 也只能由真实输入事件产生，不能构造。因此：

- `TF.safeClick` 通过公开 `Signal:Fire` 直接触发节点的 `OnClicked`，只验证事件回调及后续业务状态；它不验证坐标命中、遮挡、层级或设备输入链路。
- 拖拽、滑动、长按逻辑必须把业务动作提取为可调用函数，使用 `TF.safeAction` 传入可构造的领域参数测试。
- 坐标命中、真机手势和多点触控属于运行时人工/设备验收项，不能用日志中的"已派发"冒充通过。

### 截图方法

```lua
-- 方式 1: 独立截图步骤（插入 steps 数组）
TF.screenshotStep("{标签}"),

-- 方式 2: 在步骤 fn 中直接调用（可与断言合并）
{ name = "check_and_ss", delay = 0.5, fn = function(r)
    TF.findNodeOrFail(r, "btn_open", "btn_open")
    TF.screenshot("{标签}")
end},
```

> `TF.screenshot*` 不会在 Lua 内截图。当前 `ScreenGui` 没有公开截图函数。为避免状态继续变化后截错图，每个测试运行只设置一个最终稳定视觉检查点；多场景分别运行并分别调用 `$CLI screenshot game`。

### 结构骨架

```lua
local RunService = game:GetService("RunService")
if not RunService:IsStudio() then return end
local TF = require("client.test.ui.ui_playtest_framework")
local steps = {
    TF.scene("初始状态"),
    { name = "check", delay = 0.5, fn = function(r)
        TF.findNodeOrFail(r, "btn_open", "btn_open")
    end},
    TF.screenshotStep("init"),
}
local runner = TF.createRunner("my_module")
TF.runSteps(runner, steps)
```

### 超时计算

```
超时 = 所有步骤 delay 之和 + 30 秒安全余量
```

将结果作为 AI 轮询的超时上限。

---

## 九、提交前自检

写入 `client/test/ui/{模块名}_playtest.lua` 后，逐项确认：

| 检查项 | 要求 |
|--------|------|
| Studio 守卫 | 首行 `RunService:IsStudio()` 判断，非 Studio 直接 return |
| require 路径 | `require("client.test.ui.ui_playtest_framework")`，无多余前缀 |
| 不重复初始化被测模块 | 无 `require("client....")`、无 `Init()` 调用 |
| 场景完整 | 首个场景为初始状态检查，核心路径全部覆盖 |
| 断言语义 | 优先读节点属性，不靠日志文本推断状态 |
| 截图检查点 | 本次运行只保留一个最终稳定检查点 |
| 超时已知 | 记录 delay 总和 + 30 秒，供轮询使用 |
