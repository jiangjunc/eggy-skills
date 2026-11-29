# Testspec 格式规范

> **用途：** dev skill 在生成 UI 代码时同步生成「testspec（测试规格）」，传递给 test skill。  
> test skill 凭借 testspec 可**跳过代码分析阶段**，直接进入测试场景设计与代码编写，大幅提升效率。

---

## 存放位置

```
test/testspec_{模块名}.md
```

示例：`test/testspec_attack_buttons.md`

文件名中的模块名应与 Lua 文件名一致（如 `attack_buttons.lua` → `testspec_attack_buttons.md`）。

---

## 结构总览

每份 testspec **必须包含且仅包含**以下五个章节，顺序固定：

| 章节 | 标题 | 作用 |
|------|------|------|
| 一 | 模块信息 | 定位被测文件、确定加载方式 |
| 二 | 节点清单 | UI 层级树 + 节点属性表，供测试定位 |
| 三 | 交互逻辑 | 描述所有可测试的用户操作与效果 |
| 四 | 关键常量 | 列出影响等待时间和断言的数值 |
| 五 | 设计意图 | 自然语言描述模块目标，辅助修复判断 |

---

## 章节格式模板

### 一、模块信息

```markdown
## 一、模块信息

| 字段 | 值 |
|------|-----|
| 模块路径 | `{require 路径}` |
| 入口方法 | `{入口描述}` |
| 挂载根节点 | `{根节点获取方式}` |
```

**字段说明：**

| 字段 | 必填 | 说明 |
|------|------|------|
| 模块路径 | ✅ | Lua require 路径，如 `client.AttackButtons` |
| 入口方法 | ✅ | 如 `M.Init()` — 需显式调用初始化 |
| 挂载根节点 | ✅ | UI 节点挂载的父节点，帧同步下从 `require("Data.UINodes")` 获取画布，如 `UINodes["画布0"]` |

---

### 二、节点清单

第二章包含两个子节：**UI 层级树**（可视化结构概览）和**节点属性表**（精确属性查询）。

#### UI 层级树

用 ASCII 树形图展示所有 UI 节点的父子嵌套关系。每行格式：

```
节点名 [类型]  布局语义 ◇
```

| 组成部分 | 必填 | 说明 |
|---------|------|------|
| 节点名 | ✅ | 带前缀的 Name（如 `btn_lightAttack`） |
| `[类型]` | ✅ | 方括号包裹的控件类型（如 `[Button]`、`[Layout]`） |
| 布局语义 | 可选 | 简短描述节点相对于父节点的位置关系 |
| `◇` | 条件 | **仅**初始隐藏的节点标注，可见节点不标 |

> ⚠️ **帧同步无属性直读**：帧同步模式下 ENode 是 string 标识符，不支持 `.Visible`/`.Position` 等属性直读。「初始可见性」需从代码中创建节点时的逻辑推断，运行时无法读取验证。

**模板示例：**

```markdown
## 二、节点清单

### UI 层级树

(root)
└── panel_attackGroup [Layout]  右下角区域
    ├── btn_lightAttack [Button]
    │   ├── ring_lightCD [ProgressTimer]  居中覆盖 ◇
    │   └── label_lightCD [TextLabel]  居中 ◇
    └── btn_heavyAttack [Button]
        ├── bar_charge [LoadingBar]  底部 ◇
        └── label_chargeHint [TextLabel]  上方 ◇

> ◇ = 初始隐藏（从代码逻辑推断，运行时无法读取验证）
```

**推荐布局语义词汇：**

| 分类 | 词汇 |
|------|------|
| 位置 | 居中 / 左上角 / 右上角 / 左下角 / 右下角 |
| 吸边 | 贴顶 / 贴底 / 贴左 / 贴右 |
| 组合 | 水平居中 / 垂直居中 / 贴顶水平居中 |
| 覆盖 | 居中覆盖 / 全屏 |
| 相对 | 靠上 / 靠下 / 左侧 / 右侧 |
| 特殊 | 同位置互斥 / 3x3网格排列 |

> 优先选用上述词汇以保持风格统一，遇到未涵盖的情况可自由描述。

**动态节点折叠写法：**

循环创建的重复节点用 `{i}` 表示循环变量，末尾用折叠行标注总数：

```
├── hole_bg_{i} [Image]
│   └── mole_{i} [Image]  居中
└── ... 共9个, 3x3网格排列
```

#### 节点属性表

```markdown
### 节点属性表

| Name | 类型 | 父节点 Name | 初始可见性 | 说明 |
|------|------|-------------|-----------|------|
| `{name}` | {Button/Image/...} | `{parent_name}` | {true/false} | {功能说明} |
```

**节点 Name 前缀规范（dev skill 与 test skill 共用）：**

| 节点类型 | 前缀 | 示例 |
|---------|------|------|
| Button | `btn_` | `btn_lightAttack` |
| Image | `img_` | `img_background` |
| TextLabel | `label_` | `label_title` |
| Layout（容器） | `panel_` | `panel_main` |
| Layout（全屏遮罩） | `mask_` | `mask_popup` |
| LoadingBar | `bar_` | `bar_hp` |
| ProgressTimer | `ring_` | `ring_cd` |
| InputField | `input_` | `input_search` |
| ListView | `list_` | `list_items` |
| ClippingNode | `clip_` | `clip_avatar` |
| RichTextLabel | `rtxt_` | `rtxt_description` |
| Effect | `fx_` | `fx_hit` |

**Layout 前缀判定：** 代码中 `SwallowTouchEnabled = true` 且 Size 接近全屏 → `mask_`，其余 → `panel_`。

**填写要求：**
- 按节点树层级从上到下排列（根节点最先，叶子节点最后）
- 父节点 Name 填 `(root)` 表示挂在画布下
- 初始可见性为创建时推断的值（帧同步运行时无法读取验证），从代码逻辑中 `role.set_node_visible(node, false)` 等调用推断
- 说明列简要写明节点用途

---

### 三、交互逻辑

```markdown
## 三、交互逻辑

### 功能组：{功能组名称}

#### 交互 1：{交互名称}

| 字段 | 内容 |
|------|------|
| 触发方式 | {点击 / 长按 / 滑动 / 自动触发} |
| 触发节点 | `{node_name}` |
| 效果描述 | {自然语言描述} |

**中间态：**

| 节点 | 属性变化 | 持续时间 |
|------|---------|---------|
| `{node_name}` | {属性} = {值} | {N 秒 / 持续到结束} |

**结束态：**

| 节点 | 属性恢复 |
|------|---------|
| `{node_name}` | {属性} = {值} |

**定时器参数：**

| 参数 | 值 |
|------|-----|
| interval | {N} 秒 |
| repeatCount | {N} |
| 总时长 | {interval x repeatCount} 秒 |
```

> ⚠️ **帧同步断言限制**：属性变化（如 Visible、Text）在帧同步运行时无法直接读取验证。中间态/结束态的属性变化主要用于：
> - 指导 test skill 编写截图对比（通过截图视觉验证）
> - 指导 test skill 编写节点存在性断言（`assertChildExists` 验证节点是否在树中）
> - 仅截图验证的属性在说明中注明「仅截图验证」

**填写要求：**
- 按功能分组，有关联的交互（如"打开"与"关闭"）放在同一组
- 触发方式仅限：`点击`、`长按`、`滑动`、`自动触发`
- 属性变化必须写明**具体属性名和具体值**，不要写模糊描述
- 无定时器的交互省略「定时器参数」小节
- 使用帧计数而非定时器时，写明帧数并注明「帧驱动」（帧同步用 `LuaAPI.set_tick_handler`）

---

### 四、关键常量

```markdown
## 四、关键常量

| 常量名 | 值 | 用途 |
|--------|-----|------|
| `{CONSTANT_NAME}` | {数值} | {用途说明} |
```

**填写要求：**
- 列出所有数值型常量（影响帧计数、动画、尺寸等）
- 值必须是具体数字（✅ `CD_LIGHT = 5`  ❌ `CD_LIGHT = BASE_CD * 2`）
- 用途说明应能让 test skill 推断等待时间

---

### 五、设计意图

```markdown
## 五、设计意图

{用 2~5 段自然语言描述：}
- 这个 UI 模块解决什么问题？
- 用户的核心操作流程是什么？
- 各功能组之间的关联和优先级
- 异常/边界情况的设计考量
```

**填写要求：**
- 使用自然语言，重点描述「代码应该做什么」而非「代码怎么做」
- 覆盖正常流程和关键边界情况
- 便于 test skill 在修复阶段判断行为正确性

---

## 完整示例

> 以下是以「攻击按钮 UI」为例的完整 testspec。

---

```markdown
# Testspec：attack_buttons

## 一、模块信息

| 字段 | 值 |
|------|-----|
| 模块路径 | `client.AttackButtons` |
| 入口方法 | `M.Init()` |
| 挂载根节点 | `UINodes["画布0"]`（从 `require("Data.UINodes")` 获取） |

## 二、节点清单

### UI 层级树

(root)
└── panel_attackGroup [Layout]  右下角区域
    ├── btn_lightAttack [Button]
    │   ├── ring_lightCD [ProgressTimer]  居中覆盖 ◇
    │   └── label_lightCD [TextLabel]  居中 ◇
    ├── btn_heavyAttack [Button]
    │   ├── bar_charge [LoadingBar]  底部 ◇
    │   └── label_chargeHint [TextLabel]  上方 ◇
    ├── img_ultimateFrame [Image]
    │   └── btn_ultimate [Button]  居中
    └── fx_ultimateReady [Effect]  居中覆盖 ◇

> ◇ = 初始隐藏（从代码逻辑推断）

### 节点属性表

| Name | 类型 | 父节点 Name | 初始可见性 | 说明 |
|------|------|-------------|-----------|------|
| `panel_attackGroup` | Layout | (root) | true | 攻击按钮容器面板 |
| `btn_lightAttack` | Button | `panel_attackGroup` | true | 轻攻击按钮 |
| `ring_lightCD` | ProgressTimer | `btn_lightAttack` | false | 轻攻击 CD 遮罩环 |
| `label_lightCD` | TextLabel | `btn_lightAttack` | false | 轻攻击 CD 倒计时数字 |
| `btn_heavyAttack` | Button | `panel_attackGroup` | true | 重攻击按钮（长按蓄力） |
| `bar_charge` | LoadingBar | `btn_heavyAttack` | false | 蓄力进度条 |
| `label_chargeHint` | TextLabel | `btn_heavyAttack` | false | "按住蓄力"提示文字 |
| `img_ultimateFrame` | Image | `panel_attackGroup` | true | 大招按钮边框 |
| `btn_ultimate` | Button | `img_ultimateFrame` | true | 大招按钮 |
| `ring_ultimateCD` | ProgressTimer | `btn_ultimate` | false | 大招 CD 遮罩环 |
| `label_ultimateCD` | TextLabel | `btn_ultimate` | false | 大招 CD 倒计时数字 |
| `fx_ultimateReady` | Effect | `btn_ultimate` | false | 大招就绪特效 |

## 三、交互逻辑

### 功能组：轻攻击

#### 交互 1：点击轻攻击按钮触发 CD

| 字段 | 内容 |
|------|------|
| 触发方式 | 点击 |
| 触发节点 | `btn_lightAttack` |
| 效果描述 | 点击后按钮进入 CD 状态，CD 环从 100% 转到 0%，倒计时数字同步递减，CD 结束后按钮恢复可交互 |

**中间态（仅截图验证 — 帧同步无法运行时读取属性）：**

| 节点 | 属性变化 | 持续时间 |
|------|---------|---------|
| `btn_lightAttack` | TouchEnabled = false | CD_LIGHT 秒 |
| `ring_lightCD` | Visible = true，Percentage 从 100 递减到 0 | CD_LIGHT 秒 |
| `label_lightCD` | Visible = true，Text 从 "5" 递减到 "1" | CD_LIGHT 秒 |

**结束态（仅截图验证）：**

| 节点 | 属性恢复 |
|------|---------|
| `btn_lightAttack` | TouchEnabled = true |
| `ring_lightCD` | Visible = false |
| `label_lightCD` | Visible = false |

**帧驱动参数：**

| 参数 | 值 |
|------|-----|
| 帧间隔 | 30 帧（1 秒） |
| 重复次数 | 5 |
| 总时长 | 5 秒 |

### 功能组：重攻击（蓄力）

#### 交互 2：长按重攻击按钮进行蓄力

| 字段 | 内容 |
|------|------|
| 触发方式 | 长按 |
| 触发节点 | `btn_heavyAttack` |
| 效果描述 | 按住按钮开始蓄力，蓄力条从 0% 增长到 100%，提示文字显示；松手或蓄满后触发攻击，蓄力条消失 |

**中间态（仅截图验证）：**

| 节点 | 属性变化 | 持续时间 |
|------|---------|---------|
| `bar_charge` | Visible = true，Percentage 从 0 增长到 100 | 最长 CHARGE_TIME 秒 |
| `label_chargeHint` | Visible = true，Text = "按住蓄力" | 持续到结束 |

**结束态（仅截图验证）：**

| 节点 | 属性恢复 |
|------|---------|
| `bar_charge` | Visible = false，Percentage = 0 |
| `label_chargeHint` | Visible = false |

**帧驱动参数：**

| 参数 | 值 |
|------|-----|
| 帧间隔 | 2 帧（约 0.07 秒） |
| 重复次数 | 45 |
| 总时长 | 3 秒 |

### 功能组：大招

#### 交互 3：点击大招按钮触发 CD

| 字段 | 内容 |
|------|------|
| 触发方式 | 点击 |
| 触发节点 | `btn_ultimate` |
| 效果描述 | 点击后大招进入长 CD，CD 环显示倒计时，就绪特效消失；CD 结束后按钮恢复，就绪特效重新播放 |

**中间态（仅截图验证）：**

| 节点 | 属性变化 | 持续时间 |
|------|---------|---------|
| `btn_ultimate` | TouchEnabled = false | CD_ULTIMATE 秒 |
| `ring_ultimateCD` | Visible = true，Percentage 从 100 递减到 0 | CD_ULTIMATE 秒 |
| `label_ultimateCD` | Visible = true，Text 从 "15" 递减到 "1" | CD_ULTIMATE 秒 |
| `fx_ultimateReady` | Visible = false | CD_ULTIMATE 秒 |

**结束态（仅截图验证）：**

| 节点 | 属性恢复 |
|------|---------|
| `btn_ultimate` | TouchEnabled = true |
| `ring_ultimateCD` | Visible = false |
| `label_ultimateCD` | Visible = false |
| `fx_ultimateReady` | Visible = true |

**帧驱动参数：**

| 参数 | 值 |
|------|-----|
| 帧间隔 | 30 帧（1 秒） |
| 重复次数 | 15 |
| 总时长 | 15 秒 |

## 四、关键常量

| 常量名 | 值 | 用途 |
|--------|-----|------|
| `CD_LIGHT` | 5 | 轻攻击冷却时间（秒） |
| `CHARGE_TIME` | 3 | 重攻击最大蓄力时间（秒） |
| `CHARGE_INTERVAL` | 2 | 蓄力进度条刷新帧间隔（帧） |
| `CD_ULTIMATE` | 15 | 大招冷却时间（秒） |
| `BTN_SIZE` | 120 | 攻击按钮宽高（像素） |
| `PANEL_MARGIN_RIGHT` | 80 | 按钮面板距屏幕右边距（像素） |
| `PANEL_MARGIN_BOTTOM` | 150 | 按钮面板距屏幕底边距（像素） |

## 五、设计意图

本模块实现游戏战斗中的攻击按钮 HUD，固定在屏幕右下角区域。

玩家的核心操作流程：通过点击轻攻击按钮发动快速攻击（短 CD），长按重攻击按钮进行蓄力攻击（蓄满伤害更高），点击大招按钮释放终极技能（长 CD）。三个按钮独立运作，各自维护自己的 CD/蓄力状态，互不干扰。

CD 期间按钮禁用交互，同时用 ProgressTimer 环形遮罩和倒计时数字给予视觉反馈。蓄力通过 LoadingBar 显示进度，松手即触发攻击，无需等蓄满。大招 CD 结束后会播放就绪特效提醒玩家。

边界情况：CD 期间重复点击应无响应；蓄力中如果蓄满应自动触发攻击并重置蓄力条；大招就绪特效仅在 CD 结束后显示，初始加载时也应显示（假设初始就绪）。
```

---

## 填写注意事项

### 1. 节点 Name 必须与代码一致

Testspec 中的 Name 必须与 UI 代码中创建节点时传入的 `name` 参数**完全一致**。test skill 依赖 `TF.findNode(name)` 按名称查找节点，Name 不一致将导致测试失败。

### 2. 前缀规范是两个 skill 的共同契约

dev skill 生成代码时使用本规范的前缀命名节点，test skill 读取 testspec 时依赖前缀判断节点类型。**两边必须使用相同的前缀映射表。** 如需变更前缀规范，必须同步更新本文档和两个 skill 的引用。

### 3. 层级树与属性表必须一致

层级树中出现的每个节点都必须在节点属性表中有对应行，反之亦然。层级树中的 `◇` 标记必须与属性表中的「初始可见性」字段吻合。如有动态节点，层级树用折叠写法、属性表用模板行（`{i}` 表示索引）。

### 4. 布局语义应简洁且语义化

层级树中的布局语义描述节点相对于**父节点**的位置关系，不包含具体坐标或尺寸。优先使用推荐词汇表中的标准词汇。根节点或位置无特殊意义的节点可省略布局语义。

### 5. 中间态与结束态的帧同步适配

- 属性变化必须写明**具体属性名和具体值**（如 `TouchEnabled = false`），不要写模糊描述
- 帧同步运行时**无法读取节点属性**，这些属性变化主要用于：
  - 指导截图对比验证（test skill 通过截图视觉判断）
  - 指导节点存在性断言（验证节点是否在 UI 树中）
  - 纯视觉效果无法断言时，在说明中注明「仅截图验证」

### 6. 帧驱动参数必须精确

- 帧同步模式用 `LuaAPI.set_tick_handler` 基于帧计数驱动，非定时器
- 帧间隔和重复次数必须与代码中实际帧计数逻辑一致
- 总时长 = 帧间隔 / FPS × 重复次数（FPS 默认 30）
- 使用动画而非帧驱动时，写明 `duration` 并注明「动画驱动」

### 7. 初始可见性要准确

- 初始可见性从代码中 `role.set_node_visible(node, false)` 等调用推断
- 帧同步运行时无法读取验证，依赖代码逻辑分析
- 初始隐藏的节点必须在属性表标注 `false`，在层级树标注 `◇`
- test skill 的「初始状态检查」场景依赖此字段（通过截图验证）

### 8. 父子关系决定查找路径

- 父节点 Name 用于 test skill 理解节点树结构
- 帧同步下节点查找通过 `GameAPI.get_eui_child_by_name(parent, name)`（仅直接子节点，递归需框架内置）
- 运行时会被动态移动的节点，在说明列注明

### 9. 设计意图面向修复阶段

- 当测试失败时，test skill 需判断是「代码 bug」还是「测试写错了」
- 设计意图提供「代码应该做什么」的基准
- 描述应覆盖正常流程和关键边界情况

### 10. 生成时机

- dev skill 在完成 UI 代码生成/修改后**立即**生成对应 testspec
- 修改已有代码时应**更新**已有 testspec 而非新建

### 11. 禁止包含的内容

- ❌ Lua 代码片段（testspec 是声明式的，不含代码）
- ❌ 测试代码或测试步骤（那是 test skill 的工作）
- ❌ UI 美术资源 ID（test skill 不关心图片是什么）
- ❌ 坐标/尺寸的具体像素值（除非作为常量影响测试逻辑）
