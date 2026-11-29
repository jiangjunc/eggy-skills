# HTML 预览先行流程(Visually-Risky UI 必走)

> 📌 当用户提出**视觉风险高的 UI 需求**时,本流程**取代**"AI 直接出 Lua"的默认路径,改走 `html 草稿 → 用户拍板视觉 → 翻译为 STYLE 表`三段式。
>
> 📌 本流程的产物:**单文件 HTML(用户直接双击就能在浏览器看)** + **Lua STYLE 表(从 HTML 机械翻译而来)**。

---

## Why

文字描述 UI 风格("暗色科技""参考某截图""调试面板风格")信息折损严重 —— 用户脑中的视觉很难通过自然语言准确传到 AI 再到 Lua。GM 面板暗色书签风的实证显示,通过文字描述选样要试错 3 轮以上;通过 HTML 预览中介稿,可以**1 次就拍板大方向 + 1~2 次微调**完成。

同时，EUI 节点必须通过公开构造入口创建并直接读写公开属性；`EUIButton` 也没有通用 `Color` 属性（见 [`eui-fact-check.md` § fact-4](../api/eui-fact-check.md#fact-4--按钮染色与自定义色块按钮)）。本流程在翻译阶段强制查 fact-check，把这类陷阱挡在生成前。

---

## 何时触发(关键词清单 + 复杂度阈值)

> ⚙️ 任一条件命中,**MUST** 进入本流程,不能直接出 Lua。AI 自己不要凭感觉判断"是否需要 html 预览"。

### 触发条件矩阵

| 维度 | 触发条件 |
|---|---|
| **主题/风格关键词** | 风格 / 样式 / 主题 / theme / dark / 暗色 / 亮色 / 复刻 / 参考 / 风一样 / 类似…的 / 模仿 |
| **场景类型关键词** | 调试面板 / GM 面板 / debug / 工具面板 / 设置面板 / 控制面板 / 配置面板 / dev 面板 |
| **复杂度阈值** | 同一 UI 含 **3+ 种元素类型**(Tab + 卡片 + 按钮 / 列表 + 输入 + 操作 / 进度条 + 动画 + 计数 等) |
| **用户提供视觉参考** | 用户消息含图片附件(游戏 UI 截图、网页设计稿、其他 app 截图) |

### 不触发的情况(可直接出 Lua)

- 用户只要一个简单元素(单按钮、单文本、单图标、单进度条)
- 用户明确说"出 Lua,不要 html"或"跳过预览"或"直接落地"
- 用户在已有 UI 基础上做小补丁(改个颜色、加个事件、移动个位置)

### 用户的逃生口

即便 AI 判断触发,**用户始终可说**"直接出 Lua,跳过 html"以强制走默认路径。AI 此时应明确告知失去的保障(可能要试错 N 轮)再按用户意愿执行。

---

## 生成 HTML 预览(强制规范)

### 规范 1:单文件、可双击打开

- 文件名:`<panel-name>-mock.html`,放在最终 Lua 文件同目录(便于对照)
- 单文件:**所有 CSS 内联在 `<style>`,所有 SVG 内联**;**不允许**外部 `.css`、`.js`、远程字体、CDN 资源
- 验证标准:用户在 Windows 资源管理器双击文件,Chrome/Edge 打开后无任何"missing asset""CORS error"

### 规范 2:`:root` 设计变量块在文件顶部

```html
<style>
  /* ===== 设计变量(改这里就能整体调色) ===== */
  :root {
    --bg-page:        #04060c;   /* 页面底 */
    --bg-panel:       #0e121c;   /* 主面板 */
    --bg-card:        #141a2a;   /* 卡片底 */
    --txt-strong:     #f0f5ff;   /* 主文字 */
    --txt-normal:     #dce4f4;   /* 按钮文字 */
    --accent-info:    #78beff;
    --accent-pos:     #6ef0a0;   /* 正向 +N */
    --accent-neg:     #ff8c8c;   /* 负向 -N */
    /* ... */
  }
  /* 下方所有样式必须用 var(--name),不允许散落 #xxxxxx */
</style>
```

**强制**:所有色号必须命名在 `:root`,**不允许**散落在选择器中。这是后续翻译为 STYLE 表的"单一真相源"。

### 规范 3:并排候选区(对不确定元素)

预览右侧 / 下方应有"候选元素并排"区域,对**风险最高的 2~3 类元素**(按钮形状、Tab 形状、卡片样式)各给 2~4 个变体,每个变体附 1 行 trade-off 说明。例:

```
按钮候选:
  A · 深底浅描边(中性)  → 当前推荐,语义靠文字色区分
  B · 实色填充           → 视觉重,密集排列时拥挤
  C · 药丸               → 放松感强,但与"调试"语义不符
  D · 强调色描边(主操作) → 仅用于主 CTA
```

让用户**指点选择**("我要 A 的按钮 + B 的 Tab"),而非用文字描述。

### 规范 4:小白友好的输出消息(强制 4 项)

> ⚠️ **不能假设用户懂 HTML 是什么、怎么打开 .html 文件**。Skill 输出消息**必须**包含以下 4 项,缺一不可:

```markdown
📄 **文件已生成**:`<本项目输出目录>\client\ui\xxx-mock.html`
                  ↑ 这里必须替换为实际生成的绝对路径

💡 **打开方式**:直接在 Windows 资源管理器**双击**这个 .html 文件,
                会自动用你电脑默认浏览器打开;不需要懂 HTML 是什么。

👀 **看到什么**:左半屏是 GM 面板的暗色书签风模拟稿(标题+左 Tab+右卡片+日志);
                右半屏是 4 种按钮 / 2 种 Tab 的候选并排,你可以挑一种。

🎤 **怎么反馈**:看完后告诉我:
                - 整体接受 → 我开始翻译为 Lua
                - 调整哪些 → 列具体差距(色调/按钮形状/Tab 风格…)
                - 想要哪个变体 → 说"按钮 A + Tab 1"
```

> 📌 这 4 项是**输出模板的固定片段**,不是"AI 自由发挥的提示语"。AI 每次产出 HTML 都要原样附上(允许微调措辞,不允许遗漏任何一项)。

---

## 迭代规则(防无限循环)

- **第 1~3 轮**:按用户具体意见迭代,只改 `:root` 变量或局部细节,不全文重写
- **第 4 轮起 MUST 主动询问**:"目前的版本是否够用?如果继续迭代,具体差距是什么?(色调/形状/密度/语义...)" —— 把用户的"还差点感觉"翻译为可执行差距
- **逃生口**:任何时候用户都可说"接受当前版,后续在 Lua 的 STYLE 表里直接调色值";因为 STYLE 表也是可调的,不必在 HTML 里追求完美

---

## HTML→Lua 翻译规则

### 规则 1:`:root` 变量名 → STYLE 键的 1:1 映射

> 📌 命名规则统一,翻译可机械执行。

| html 变量(kebab) | Lua STYLE 键(SCREAMING) | 转换规则 |
|---|---|---|
| `--bg-panel` | `STYLE.PANEL_COLOR` | `--<scope>` → `<SCOPE>_COLOR` |
| `--bg-card` | `STYLE.CARD_BG_COLOR` | `bg-X` 中插入 `BG_` 中缀 |
| `--bg-page` | `STYLE.PAGE_COLOR` (一般不用,可不映射) | 同上 |
| `--tab-bg-deep` | `STYLE.TAB_BG_DEEP_COLOR` | 直接映射 |
| `--tab-bg-rise` | `STYLE.TAB_BG_RISE_COLOR` | 同上 |
| `--txt-strong` | `STYLE.TITLE_COLOR` | 见语义对照 |
| `--txt-normal` | `STYLE.BTN_TEXT_NORMAL` | 同上 |
| `--accent-pos` | `STYLE.BTN_TEXT_POS` | 同上 |
| `--accent-neg` | `STYLE.BTN_TEXT_NEG` | 同上 |
| `--accent-info` | `STYLE.ACCENT_COLOR` 或 `STYLE.BTN_TEXT_TOGGLE`(双向引用)| 同上 |

色值转换:`#rrggbb` → `Color.New(r_dec, g_dec, b_dec, 255)`,例 `#141a2a` → `Color.New(20, 26, 42, 255)`。

### 规则 2:STYLE 表头注释源 HTML 文件

```lua
-- ============================================================
-- 风格常量表
-- 翻译自:client/ui/gmpanel-mock.html (v3, 2026-05-13)
-- 设计参照:暗色书签风,详见 mock html 的 :root 变量块
-- ============================================================
local STYLE = { ... }
```

后续若要重新调色,直接回到 mock.html 调 `:root` 变量,然后再翻译一遍 → STYLE 与 HTML 始终对齐。

### 规则 3:不可复刻特性 `⚠️ approximation` 注解

EUI 不支持的 CSS 特性(`clip-path` / `gradient` / `box-shadow` / `:hover` 等)**必须**在 Lua 对应位置加注释说明替代方案。例:

```lua
-- ⚠️ approximation: HTML 中 Tab 用 clip-path 做斜尾"书签咬合",
--    EUI 不支持 clip-path → 改用色差(deep/rise 两色)模拟"凸出/凹陷",
--    并叠 3px 蓝色高亮条强化选中态
```

生成前还需按 [`eui-fact-check.md`](../api/eui-fact-check.md) 复核构造入口、属性写法和图片 URI。

### 规则 4:写色相关代码前必查 fact-check

> ⚠️ 写任何涉及"按钮染色 / SetColor / Color = ..."的 EUI 代码前,**MUST** 先查 [`eui-fact-check.md`](../api/eui-fact-check.md):

- 染色按钮 → 使用 [`EUIImage 色块按钮模式`](../api/eui-fact-check.md#fact-4--按钮染色与自定义色块按钮)，**不要** `EUIButton + Color = ...`
- 用色块 → `Image = "official://image/11017"` 配 `Color = Color.New(...)` 染色(见 fact-2)
- 任何 fact-check 未覆盖的 API → 查当前工作区提供的 `EggyAPI.lua`（通常在项目 `Lua/` 目录下）核对方法签名

---

## 完整工作流(从需求到代码)

```
1. 用户提需求
   "做一个暗色 GM 调试面板"
   ↓ AI 检测关键词:暗色 + GM 调试面板 → 触发 html-preview-flow

2. AI 生成 HTML 预览
   - 写 .html 文件(单文件 + :root 变量 + 并排候选)
   - 输出消息含强制 4 项(路径 / 双击 / 看到 / 反馈)
   ↓ 用户双击打开,看视觉

3. 用户反馈
   - 接受 → 跳到 4
   - 调整 → AI 改 :root 变量,回到 2(最多 3 轮)
   - 第 4 轮起 AI 询问"具体差距是什么"

4. 用户确认接受
   "可以接受,翻译为 Lua"

5. AI 翻译为 Lua
   - 表头注释源 HTML
   - :root → STYLE 1:1 映射
   - 不可复刻特性加 ⚠️ approximation 注释
   - 写色相关代码前查 eui-fact-check.md(_createColorBtn 模式)
   ↓ 写 Lua 代码

6. 用户试玩验证
   - 视觉与预期不符 → 回到 2 微调 mock,或在 STYLE 直接改
   - 按钮失效等 EUI 陷阱 → 用 fact-check 排查,补充新条目

7. 验收完成
   ↓ 收到"看着行,可以了"

8. (可选)归档为 example
   把 mock.html + STYLE 表 + iteration notes 收录到 examples/
```

---

## 参考样例

- 完整三件套(mock.html + STYLE-table.lua + notes.md):[`examples/gm-panel-dark-bookmark/`](../../examples/gm-panel-dark-bookmark/)
- API 事实核验:[`references/api/eui-fact-check.md`](../api/eui-fact-check.md)
- 关键词词表:[`references/presets/ui-button-presets.md`](../presets/ui-button-presets.md) 顶部 `## Keyword Vocabulary`
