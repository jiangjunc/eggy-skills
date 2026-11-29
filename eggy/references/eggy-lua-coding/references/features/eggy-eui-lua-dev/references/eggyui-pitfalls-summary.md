# 帧同步 EUI 易错点与纠正总结

> 本文件汇总帧同步（FS）EUI 开发中的高频陷阱、禁止写法、正确做法和自查清单，便于快速查阅。
> API 相关内容以 [`api-cheatsheet.md`](api-cheatsheet.md) 和 [`rules.md`](rules.md) 为唯一事实源。

---

## 一、帧同步类型系统陷阱（最高频）

来源：`rules.md` 第 1 节

| # | 错误写法（NEVER） | 正确写法（MUST） | 后果 |
|---|------------------|-----------------|------|
| T1 | 坐标/尺寸直接传整数 `create_eui_image_at_position(id, p, 100, 200, 300, 400, name)` | 用 `math.tofixed` 包裹：`... tf(100), tf(200), tf(300), tf(400) ...` | `type mismatch, expected Fix32, got int` |
| T2 | 预设ID 用 `tf()` 包裹 `create_eui_image_at_position(tf(10000), ...)` | 预设ID 是 Integer，直接传整数：`10000` | 类型错误 |
| T3 | 不透明度用浮点 0-1 `role.set_ui_opacity(node, 0.5)` | 不透明度是 Integer 0-255：`role.set_ui_opacity(node, 128)` | 类型错误或行为异常 |
| T4 | Fix32 运算结果直接传给 Integer 参数 `role.set_progressbar_current(bar, progress * 100)` | 用 `math.tointeger` 转换：`math.tointeger(progress * 100)` | 类型错误 |

**类型速查表：**

| EggyAPI.lua 类型 | Lua 传参方式 | 示例 |
|---|---|---|
| `Fixed`（坐标、尺寸、角度、比例） | `math.tofixed()` 转换 | `tf(100)` |
| `Int`/`Integer`（预设ID、不透明度、索引、数量） | 直接传整数 | `100` |
| `Str`/`String` | 直接传字符串 | `"node_name"` |
| `Bool`/`Boolean` | 直接传布尔值 | `true` |

---

## 二、全局对象与 Role 陷阱

来源：`rules.md` 第 2、7.2 节

| # | 错误写法（NEVER） | 正确写法（MUST） | 后果 |
|---|------------------|-----------------|------|
| T5 | `require("GameAPI")` / `require("LuaAPI")` | 全局对象禁止 require，直接使用 | 报错或重复加载 |
| T6 | `Role.set_node_visible(node, false)` 直接用 Role | 从事件回调 `data.role` 获取：`local role = data.role; role.set_node_visible(node, false)` | `Role` 未定义，nil 报错 |
| T7 | 臆断不存在的 API `GameAPI.get_eui_node_by_id(id)` / `GameAPI.find_eui_node(...)` | 从 `require("Data.UINodes")` 获取画布；用 `get_eui_child_by_name` 查子节点 | `attempt to call a nil value` |

> ⚠️ **Role 不是全局变量**。必须在事件回调中通过 `data.role` 获取实例后才能调用 `role.set_*` 方法。

---

## 三、坐标系与定位陷阱

来源：`rules.md` 第 4 节

### 3.1 屏幕中心不是 (0,0)

| 场景 | 正确写法 | 错误写法 |
|------|---------|---------|
| 屏幕居中 | `tf(960), tf(540)` | ❌ `tf(0), tf(0)` |
| 弹窗居中 | `centerX, centerY = tf(960), tf(540)` | ❌ 硬编码 `tf(0), tf(0)` |

### 3.2 坐标是相对于父节点的局部坐标

- 原点在父节点锚点位置（通常为左下角或中心）
- x 向右为正，y 向上为正
- 子节点坐标需基于父节点尺寸计算，不能直接用屏幕绝对坐标

### 3.3 常见定位错误

- ❌ `tf(0), tf(0)` 把节点放在左下角原点，不是居中
- ❌ 硬编码像素偏移 `tf(parentH - 60)` — 自身尺寸变化后立即错位，应用 `tf(parentH/2 - selfH/2 - padding)`

---

## 四、预设 ID 陷阱

来源：`rules.md` 第 5 节

| # | 错误写法（NEVER） | 正确写法（MUST） | 后果 |
|---|------------------|-----------------|------|
| T8 | 编造预设ID `99999` | 从预设文档查阅真实ID（如 `16347` 蛋仔确认弹窗） | UI 不显示或报错 |
| T9 | 凭记忆写ID | 查 [`presets/`](presets/) 目录文档确认 | 风格不符或ID失效 |

> **预设ID 查阅路径**：`references/presets/image-presets.md`（图片总览）、`button-presets.md`（按钮）、`progress-presets.md`（进度条）、`preset-key-values.md`（全部 Key 类型）

---

## 五、画布获取陷阱

来源：`rules.md` 第 3 节

```lua
-- ✅ 正确：从 UINodes 获取画布
local UINodes = require("Data.UINodes")
local canvas = UINodes["画布0"]  -- 直接是 ECanvas 对象

-- ❌ 错误：以下 API 均不存在
GameAPI.get_eui_node_by_id(canvasId)   -- 不存在!
GameAPI.find_eui_node(root, "Canvas")  -- 不存在!
GameAPI.get_canvas_by_name("画布0")     -- 不存在!
```

---

## 六、事件注册陷阱

来源：`rules.md` 第 7.2 节、`api-cheatsheet.md` 事件注册

### 6.1 触摸事件类型常量

```lua
local TOUCH_CLICK = 1  -- 点击
local TOUCH_DOWN = 2   -- 按下
local TOUCH_UP = 3     -- 抬起
```

### 6.2 事件回调签名

```lua
-- ✅ 正确：从 data 获取 role 和 eui_node_id
LuaAPI.global_register_trigger_event(
    {EVENT.EUI_NODE_TOUCH_EVENT, btn, TOUCH_CLICK},
    function(event_name, actor, data)
        local role = data.role
        local node_id = data.eui_node_id
        if role then
            role.set_node_visible(someNode, false)
        end
    end
)

-- ❌ 错误：Role 不是全局变量
function(event_name, actor, data)
    Role.set_node_visible(someNode, false)  -- nil 报错
end
```

> **回调参数定义**：必须查阅 `EggyAPI.lua` 中事件定义的注释确认参数，不要臆断。

---

## 七、节点创建陷阱

来源：`api-cheatsheet.md` 创建节点章节

### 7.1 create_*_at_position 的参数顺序

```lua
-- 通用模式：(preset_id, parent, x, y, w, h, name, ...)
GameAPI.create_eui_image_at_position(preset_id, parent, x, y, w, h, name)
GameAPI.create_eui_button_at_position(preset_id, parent, x, y, w, h, name)
GameAPI.create_eui_label_at_position(parent, x, y, w, h, name, text)  -- 文本无 preset_id
```

> ⚠️ 文本节点 `create_eui_label_at_position` **没有 preset_id 参数**，第一个参数是 parent。与其他创建方法参数顺序不同。

### 7.2 节点查找只搜直接子节点

```lua
-- get_eui_child_by_name 只搜直接子节点，不递归
local child = GameAPI.get_eui_child_by_name(parent, "name")

-- 递归查找需自行实现（测试框架已内置 recursiveFindNode）
```

---

## 八、不透明度与可见性陷阱

来源：`rules.md` 第 1.2 节、`api-cheatsheet.md`

### 8.1 透明度范围是 0-255（Integer），不是 0-1（浮点）

```lua
-- ✅ 正确：Integer 0-255
role.set_ui_opacity(node, 128)  -- 半透明

-- ❌ 错误：浮点 0-1
role.set_ui_opacity(node, 0.5)  -- 类型/范围错误
```

### 8.2 隐藏节点用 set_node_visible，不要用透明度

```lua
-- ✅ 正确
role.set_node_visible(node, false)

-- ❌ 错误：透明度 0 仍参与渲染计算
role.set_ui_opacity(node, 0)
```

---

## 九、API 调用风格陷阱

来源：`rules.md` 第 10 节

### 9.1 用点号 `.` 不用冒号 `:`

```lua
-- ✅ 正确：帧同步用点号
GameAPI.create_eui_image_at_position(...)
role.set_node_visible(node, true)
LuaAPI.global_register_trigger_event(...)

-- ❌ 错误：冒号是 SE 风格
GameAPI:create_eui_image_at_position(...)
role:set_node_visible(node, true)
```

### 9.2 随机数用官方 API

```lua
-- ✅ 正确
GameAPI.random_int(min, max)

-- ❌ 错误：不要自己实现随机数生成器
math.random()  -- 帧同步下不同步
```

---

## 十、通用 UI 设计陷阱（与 API 风格无关）

### 10.1 容器选型：是否需要可见背景决定选型

| 需求 | 正确选型 | 错误选型 |
|------|---------|---------|
| 仅作布局容器（无背景） | 用普通节点做容器 | ❌ 给容器节点设图片预设（会渲染出意外底图） |
| 带背景的容器 | 创建图片节点做容器 + 明确指定预设 | ❌ 随意填预设ID |

### 10.2 进度条/血条预设本身是完整视觉单元

进度条预设（背景条 + 填充条）已是完整视觉，**不要再套纯色方块做背景面板**，否则风格割裂。

### 10.3 按钮文字处理

| 按钮类型 | 正确做法 | 错误做法 |
|---------|---------|---------|
| 图标按钮（关闭/加号等） | 直接用图标预设，不加文字 | ❌ 在图标上叠文字 |
| 复杂图案/纹理按钮 | 文字作为独立标签节点放在按钮上方或下方 | ❌ 在复杂图案上叠加文字 |
| 纯色/简洁底图按钮 | 可叠文字标签 | — |

### 10.4 分辨率适配

- 位置计算基于屏幕中心 `tf(960), tf(540)`（1920x1080 设计基准）
- ❌ 禁止硬编码屏幕尺寸常量做绝对定位
- 面板尺寸可固定，但**位置应动态居中**
- 核心交互元素最小触控面积建议 80x80

### 10.5 临时 UI 生命周期

- 临时 UI（Toast 等）用完后需清理（帧同步下从父节点移除的 API 查阅 api-cheatsheet）
- 高频创建/销毁的 UI（飘字、伤害数字）应复用节点（`set_node_visible` 控制显隐），避免反复创建销毁

---

## 十一、自查清单速查（生成代码前必查）

| # | 检查项 | 核心要点 |
|---|--------|---------|
| 1 | Fixed 类型参数 | 坐标/尺寸用 `math.tofixed()`，不传裸整数 |
| 2 | Integer 类型参数 | 预设ID/不透明度/索引用整数，不包 `tf()` |
| 3 | Fix32→Integer 转换 | 数学运算结果传 Integer 参数前用 `math.tointeger()` |
| 4 | 全局对象禁止 require | GameAPI/LuaAPI/EVENT/math 直接用 |
| 5 | Role 从 data.role 获取 | 不是全局变量，事件回调中获取 |
| 6 | 画布从 UINodes 获取 | `require("Data.UINodes")["画布0"]` |
| 7 | 不臆断 API | 用 `grep_search` 在 EggyAPI.lua 验证存在性 |
| 8 | 预设ID 查文档 | 不凭记忆编造 |
| 9 | 点号调用 | 用 `.` 不用 `:` |
| 10 | 屏幕中心 (960,540) | 不用 (0,0) 当居中 |
| 11 | 隐藏用 set_node_visible | 不用透明度 0 |
| 12 | 透明度 0-255 Integer | 不是 0-1 浮点 |
| 13 | 随机数用 GameAPI.random_int | 不用 math.random |
| 14 | 节点查找不递归 | get_eui_child_by_name 只搜直接子节点 |

---

## 十二、视觉风险需求走 HTML 预览先行

> 📌 当用户的 UI 需求**含视觉风险信号**（暗色/亮色主题、调试面板、复刻参考截图、3+ 元素的复合面板等）时，**不要直接出 Lua**，先走 HTML 预览流程与用户对齐视觉。

详见 [`workflows/html-preview-flow.md`](workflows/html-preview-flow.md) 的"何时触发"矩阵。
