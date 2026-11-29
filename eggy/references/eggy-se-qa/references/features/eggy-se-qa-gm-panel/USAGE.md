# eggy-se-qa-gm-panel 使用说明

> 面向已有蛋仔派对 Lua 开发经验的使用者,说明如何通过 CodeMaker 触发本 skill、接入产物,以及产物的可调节项。

---

## 一、skill 做什么

生成一个即用的 GM(调试)面板 Lua 模块。产物是单文件 `client/ui/GmPanel.lua`,包含面板 UI、显隐控制、唤起图标、指令分发机制。使用方 `require` 后通过 `BindCommand(key, handler)` 接入业务逻辑。

不包含:业务回调实现、按键/手势唤起绑定、自动化测试。

---

## 二、如何触发

在 CodeMaker 的对话中描述需求,含以下关键词时会自动激活本 skill:

- `GM 面板` / `调试面板` / `管理员面板`
- `快捷指令面板` / `开发者控制台` / `dev 面板`

关键词未命中时可显式指定:`激活 eggy-se-qa-gm-panel 技能`。

---

## 三、最小使用流程

### 步骤 1:描述需求

示例:

```
做一个 GM 面板,三个按钮:回血、满怒、传送出生点
```

skill 会在 Plan 阶段收集以下信息,部分问题可在需求中一次性说明以跳过询问:

| 信息项 | 说明 | 可以一次性带进需求的写法 |
|:---|:---|:---|
| 指令清单 | 按钮名及用途 | 直接列出 |
| 是否分组 | 多个 Tab | `三组:玩家 / 场景 / 道具` |
| 是否带输入 | 需要 InputField | `按玩家 ID 传送` |
| 风格 | Light / Dark | `暗色风格` / `给策划试玩用` |

### 步骤 2:接入回调

skill 产出 `client/ui/GmPanel.lua` 后,在玩法入口(通常是 `client/main.lua`)引入并绑定业务回调:

```lua
local GmPanel = require("client.ui.GmPanel")
GmPanel.Init()

GmPanel.BindCommand("heal", function(player)
    player.Health = player.MaxHealth
end)

GmPanel.BindCommand("tp_spawn", function(player)
    player.Character:SetPosition(Vector3.New(0, 5, 0))
end)
```

`key` 的取值为 skill 在产物 `COMMAND_GROUPS` 表中声明的 key 字段。若需求中只给了中文名,skill 会自动派生英文 key(拼音 / 英文缩写 / 数字索引)并在方案摘要中呈现。

### 步骤 3:验证

进入编辑器试玩,默认在屏幕右上角生成一个唤起图标(`Name = "btn_gm_toggle"`),点击切换面板显隐。

---

## 四、形态与风格

### 形态自动匹配

根据指令清单的结构与规模选择,使用方无需指定:

| 触发条件 | 采用形态 |
|:---|:---|
| 指令 ≤ 8 且无分组 | Grid(按钮网格) |
| 指令 > 8 且无分组 | List(滚动列表) |
| 指令带 `group` 字段 | Tab 包裹,Tab 内套 Grid 或 List |
| 指令带 `params` 字段或需求含"输入/玩家 ID/数值" | Input + Grid/List |
| 指令 > 20 | List + 顶部搜索框 |
| 需求含"控制台/命令行" | Console |

完整决策规则:`references/form-decision.md`。

### 风格判定优先级

| 级别 | 规则 | 示例命中 |
|:---|:---|:---|
| 1 | 需求明示 Light / Dark / 亮色 / 暗色 | `暗色 GM 面板` |
| 2 | 项目已有 `client/ui/GmPanel.lua` 时沿用(`BTN_MODE` 判断) | — |
| 3 | 强信号词匹配 | 调试 / devtools / 程序员 → Dark;策划 / QA / 运营 → Light |
| 4 | 上述皆不满足时主动询问 | — |

### 风格差异

| 项 | Light | Dark |
|:---|:---|:---|
| 按钮模式 | 金蓝图按钮(`10066`/`10067`) | 色块自造(`EUIImage` + 深色底) |
| 面板底 | `31003` 浅白弹窗 | `11017` 色块 + `Color(40,45,55)` |
| 主按钮 | `10066` 金色 | 色块 `Color(28,36,54)` + 语义文字色 |
| 关闭按钮 | `10107` 默认 | 色块 + "×" 符号(红) |
| 主文字 | `Color(50,50,60)` 深灰 | `Color(230,235,245)` 近白 |
| 强调色 | `Color(255,200,80)` 金 | `Color(60,200,220)` 科技青 |

完整常量表:`references/styles/light.md` 与 `references/styles/dark.md`。

> ⚠️ Dark 风格不使用图按钮素材——现有图按钮素材均为亮色系,在暗色面板上视觉违和,统一使用色块自造按钮。

---

## 五、产物 API

产物模块提供以下公开方法,签名固定:

```lua
-- 生命周期
GmPanel.Init(options)       -- options 可选:{ showToggleIcon = false }
GmPanel.Destroy()

-- 显隐控制(Init 后默认隐藏)
GmPanel.Show()
GmPanel.Hide()
GmPanel.Toggle()
GmPanel.IsShown()

-- 指令回调
GmPanel.BindCommand(key, handler)
GmPanel.SetFallback(handler)                  -- 未绑定指令的兜底
GmPanel.AddCommand(group, spec)               -- 运行时追加;需 Destroy + Init 重建 UI 才生效

-- 输入框(Input / Console 形态可用)
GmPanel.GetInputText()
GmPanel.SetInputText(text)

-- Console 形态专属
GmPanel.AppendConsoleLine(text)
GmPanel.ClearConsole()
```

---

## 六、调参

产物顶部的 `STYLE` 常量表是唯一的皮肤修改入口。常用字段:

```lua
local STYLE = {
    PANEL_W            = 1200,
    PANEL_H            = 780,
    MASK_OPACITY       = 0.5,

    BTN_MODE           = "image",     -- "image" 金蓝图按钮 / "color" 暗色色块自造
    MAIN_BTN_IMAGE     = "official://image/10066",   -- URI 字符串,图片资源 ID

    TITLE_COLOR        = Color.New(50, 50, 60, 255),
    BTN_TEXT_COLOR     = Color.New(255, 255, 255, 255),

    SHOW_TOGGLE_ICON   = true,        -- false 时不创建唤起图标
}
```

修改 STYLE 表外的代码(UI 构建逻辑)需注意:下次触发 skill 重新生成时,非 STYLE 表的手改会被覆盖。建议仅在 STYLE 表内调整,其它差异通过 `Init(options)` 或 `BindCommand` 处理。

---

## 七、典型需求对照

### 最小形态(Grid)

需求:

```
做一个 GM 面板,五个按钮:回血、满怒、无敌、传送出生点、重置地图
```

产物:Grid 形态,风格由询问决定。接入:

```lua
GmPanel.BindCommand("heal",       function(p) p.Health = p.MaxHealth end)
GmPanel.BindCommand("fury",       function(p) p.Energy = 100 end)
GmPanel.BindCommand("invincible", function(p) p.Invincible = true end)
GmPanel.BindCommand("tp_spawn",   function(p) p.Character:SetPosition(Vector3.New(0, 5, 0)) end)
GmPanel.BindCommand("reset_map",  function(p) --[[ 业务逻辑 ]] end)
```

### 分组(Tab + Grid)

需求:

```
暗色 GM 面板,三组:
- 玩家:回血、满怒、无敌、金币+1000、经验+100
- 场景:重置、清怪、召唤 BOSS、传 A 点、传 B 点
- 调试:打印状态、切视角、帧率锁 30、帧率锁 60
```

产物:Tab 形态 + 每个 Tab 内 Grid,暗色风格(关键词强信号命中 → 色块自造按钮)。

### 带参数(Input + Grid)

需求:

```
GM 面板,按玩家 ID 执行:传送、踢人、禁言
```

产物:顶部 Input 行 + 下方 Grid。接入时通过 `GetInputText()` 读取参数:

```lua
GmPanel.BindCommand("tp_player", function(p)
    local targetId = GmPanel.GetInputText()
    -- 业务逻辑
end)
```

### 控制台(Console)

需求:

```
控制台风格的 GM 面板,支持输入指令 key 执行
```

产物:底部输入行 + 上方输出列表。业务侧可向输出区写入日志:

```lua
GmPanel.BindCommand("spawn_boss", function(p)
    spawnBoss()
    GmPanel.AppendConsoleLine("BOSS 已召唤")
end)
```

---

## 八、与相关 skill 的边界

| skill | 职责 |
|:---|:---|
| `eggy-se-lua-coding-eui` | 通用 EggyUI 代码生成(商店 / 排行榜 / 弹窗等业务 UI) |
| `eggy-se-qa-gm-panel` | 仅限 GM / 调试 / 管理类工具面板(编写面板辅助人工调试) |
| `eggy-se-qa-eui` | UI 自动化测试。本 skill 完成后如需测试,需显式激活此 skill |
| `eggy-se-qa-integration-test` | 集成测试(GM 指令 API 无人值守回归)。面板指令 key 可与集成测试的 GM 指令保持一致 |

本 skill 运行时会激活并读取 `eggy-se-lua-coding-eui` 的 API 文档与素材预设,产物遵循其模块约定(显式 `Init()`、Name 前缀规范、`World:CreateUnit`、URI 图片、禁止顶层副作用)。

---

## 九、注意事项

1. **回调未绑定不报错**,走 `SetFallback` 兜底;无 fallback 时 print 一条未实现提示。
2. **唤起图标位置目前固定右上角**。移除:`Init({ showToggleIcon = false })` 或 STYLE 表改 `SHOW_TOGGLE_ICON = false`。调整位置:修改产物中 `btn_gm_toggle` 的 `Position`。
3. **重新生成会覆盖产物文件**,但不会影响 `main.lua` 中的 `BindCommand` 代码。建议手动修改仅限 STYLE 表。
4. **`AddCommand` 是数据层追加**,调用后需 `Destroy()` + `Init()` 重建 UI 才能看到新按钮。
5. **产物内所有图片字段为 URI 字符串**(`"official://image/{ID}"`),修改 STYLE 表时使用完整 URI,不使用裸数字。

---

## 十、资源索引

| 文件 | 用途 |
|:---|:---|
| `SKILL.md` | 工作流规则(AI 执行依据) |
| `references/form-decision.md` | 形态匹配决策表 |
| `references/style-guide.md` | 亮/暗风格对照与禁忌 |
| `references/styles/light.md`,`dark.md` | 两套风格的完整常量表 |
| `references/skeletons/*.lua.tpl` | 五种形态的代码片段 |
| `references/snippets/*.lua.tpl` | 通用片段(模块外壳、绑定机制等) |
