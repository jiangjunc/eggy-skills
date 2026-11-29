# Dark 风格常量表(融合型科技暗)

> 阶段 ④ Style 使用。拼装 `GmPanel.lua` 时,将本表作为 `STYLE` 常量表的值。
> 图片字段一律为 `"official://image/{ID}"` URI 字符串;颜色用 `Color.New(r,g,b,a)`(0~255)。
> 暗色面板统一使用 **色块自造按钮**(`EUIImage` + `Color` + `TouchEnabled`,`BTN_MODE = "color"`)——
> 现有图按钮素材均为亮色系,在暗色面板上视觉违和。
> 规范源:`eggy-se-lua-coding-eui/references/ui-aesthetics-guide.md` + `presets/`;
> 参考样例:`eggy-se-lua-coding-eui/examples/gm-panel-dark-bookmark/`。

---

## STYLE 常量表(完整)

```lua
local STYLE = {
    ------------------------------------------------------------
    -- 面板 & 遮罩
    ------------------------------------------------------------
    -- 暗色面板不用现成弹窗(均为浅色),用 11017 纯色块 + 深灰叠色构造背景
    PANEL_IMAGE   = "official://image/11017",      -- 正方形色块(120x120,九宫格拉伸)
    PANEL_COLOR   = Color.New(40, 45, 55, 255),    -- 深灰底(融合型暗色主色)
    PANEL_SA      = Vector4.New(8, 8, 8, 8),       -- 面板圆角感(11017 纯色块任意拉伸不变形)
    PANEL_W       = 1200,
    PANEL_H       = 780,
    MASK_IMAGE    = "official://image/14588",      -- 全屏遮罩(统一约定)
    MASK_OPACITY  = 0.7,                           -- Dark 风格遮罩更重

    ------------------------------------------------------------
    -- 按钮模式:color = EUIImage 色块自造(暗色面板无原生图按钮素材,见上)
    ------------------------------------------------------------
    BTN_MODE           = "color",
    BTN_BG_COLOR       = Color.New(28, 36, 54, 255),   -- 按钮底(深,与面板底拉开明度差)
    BTN_SA             = Vector4.New(4, 4, 4, 4),      -- 按钮圆角感
    MAIN_BTN_W         = 260,
    MAIN_BTN_H         = 90,
    TAB_BG_DEEP_COLOR  = Color.New(12, 16, 26, 255),   -- 未选中 Tab(凹陷)
    TAB_BG_RISE_COLOR  = Color.New(34, 44, 66, 255),   -- 选中 Tab + 内容区(凸出,与 BG_BLOCK_COLOR 咬合)
    TAB_BTN_W          = 180,
    TAB_BTN_H          = 72,
    CLOSE_BTN_SIZE     = 72,
    TOGGLE_ICON_SYMBOL = "?",                          -- 唤起图标:色块 + "?" 符号(无齿轮图素材)
    TOGGLE_ICON_SIZE   = 72,
    EXEC_BTN_W         = 140,
    EXEC_BTN_H         = 60,
    SEARCH_BTN_SIZE    = 60,

    ------------------------------------------------------------
    -- 背景色块(用于 Tab 内容区、List 行底、输入区等)
    ------------------------------------------------------------
    BG_BLOCK_IMAGE   = "official://image/11017",
    BG_BLOCK_COLOR   = Color.New(50, 55, 65, 255),     -- 内容区底(比面板底稍亮)
    ROW_BG_COLOR     = Color.New(55, 60, 72, 255),     -- 列表行底
    ROW_BG_ALT_COLOR = Color.New(48, 53, 63, 255),     -- 列表行底交替色
    ROW_SA           = Vector4.New(4, 4, 4, 4),
    INPUT_BG_COLOR   = Color.New(30, 34, 42, 255),     -- 输入框底(比面板更深)

    ------------------------------------------------------------
    -- 文字颜色(深色背景上用白色/科技青)
    ------------------------------------------------------------
    TITLE_COLOR        = Color.New(60, 200, 220, 255),   -- 主标题(科技青,突出)
    ITEM_LABEL_COLOR   = Color.New(230, 235, 245, 255),  -- 列表/正文(近白)
    HINT_COLOR         = Color.New(160, 170, 185, 255),  -- 次要说明(灰白)
    BTN_TEXT_COLOR     = Color.New(230, 235, 245, 255),  -- 按钮文字(近白)
    BTN_TEXT_NORMAL    = Color.New(220, 228, 244, 255),  -- 中性按钮文字
    BTN_TEXT_POS       = Color.New(110, 240, 160, 255),  -- 正向 (+N,绿)
    BTN_TEXT_NEG       = Color.New(255, 140, 140, 255),  -- 负向 (-N,红)
    BTN_TEXT_TOGGLE    = Color.New(120, 190, 255, 255),  -- 切换/状态(亮蓝)
    TAB_ACTIVE_COLOR   = Color.New(240, 245, 255, 255),  -- 激活 Tab 文字(近白)
    TAB_INACTIVE_COLOR = Color.New(120, 130, 150, 255),  -- 未激活 Tab 文字(灰)
    CLOSE_TEXT_COLOR   = Color.New(255, 140, 140, 255),  -- 关闭符号色(红)
    ACCENT_COLOR       = Color.New(60, 200, 220, 255),   -- 强调色(科技青)
    WARN_COLOR         = Color.New(220, 80, 80, 255),    -- 警告色(红,比 Light 略亮)

    ------------------------------------------------------------
    -- 字号
    ------------------------------------------------------------
    FONT_TITLE = 40,
    FONT_BTN   = 28,
    FONT_TAB   = 26,
    FONT_LABEL = 24,
    FONT_HINT  = 20,

    ------------------------------------------------------------
    -- 开关
    ------------------------------------------------------------
    SHOW_TOGGLE_ICON = true,   -- 是否创建屏幕角落的唤起图标
}
```

---

## 素材来源追溯

| 常量 | 来源文档 | 说明 |
|:---|:---|:---|
| `PANEL_IMAGE = "official://image/11017"` | `ui-framework-presets.md` 几何图形表 | ⭐ "正方形色块(纯色叠色首选)" |
| `PANEL_COLOR` 深灰 `(40,45,55)` | `ui-aesthetics-guide.md` 色彩速查表推导 | 比科技青稍深,作面板底色 |
| `MASK_IMAGE = "official://image/14588"` | `ui-framework-presets.md` + `ui-aesthetics-guide.md` 执行原则 2 | 全屏遮罩统一(与 Light 相同) |
| `BTN_MODE = "color"` 色块自造按钮 | `ui-button-presets.md` "暗色面板/调试面板的特殊指引" | ⭐ 暗色面板不选图按钮(图按钮素材均为亮色系),用 `EUIImage` 色块自造 |
| `TAB_BG_DEEP/RISE_COLOR` | `examples/gm-panel-dark-bookmark/STYLE-table.lua` | 未选中凹陷/选中凸出,与内容区"咬合" |
| `BTN_TEXT_POS/NEG/TOGGLE` 语义色 | `examples/gm-panel-dark-bookmark/STYLE-table.lua` | `_inferBtnTextColor` 启发式(+N 绿 / -N 红 / 切换蓝) |
| `TITLE_COLOR` / `ACCENT_COLOR` 科技青 `(60,200,220)` | `ui-aesthetics-guide.md` 色彩速查表 | ⭐ "科技青蓝:60,200,220" |
| `WARN_COLOR` 红 `(220,80,80)` | `ui-aesthetics-guide.md` 色彩速查表推导 | 比 Light 的 `(220,60,60)` 略亮,适配深色背景 |

---

## 使用注意(Dark 专属红线)

1. **禁止使用悬疑紫红系**(文字色 `Color.New(160,60,120,255)`)——GM 面板语义为调试工具,与悬疑主题(剧本/推理/密室)冲突。
2. **禁止使用图按钮素材作主按钮**——现有图按钮素材均为亮色系(金/蓝/金属胶囊),在暗色面板上视觉违和,统一用色块自造。
3. **关闭按钮用色块自造 "×" 符号**——与整体色块体系一致。
4. **面板底用色块叠色而非弹窗**:现有弹窗均为浅色,深文字/白文字都不合理。正确做法是 `11017` 色块 + 深色 `PANEL_COLOR`。
5. **按钮文字用语义色启发式**:`+N` 绿、`-N` 红、切换蓝、其余近白——由 `_inferBtnTextColor` 自动推断,业务方可在 `spec.type` 显式覆盖(`pos/neg/toggle/normal`)。
6. **强调色统一用科技青**(`Color.New(60,200,220,255)`),应用场景:主标题、唤起图标符号、Tab 激活态文字。

---

## 与 Light 风格的对照速查

| 维度 | Light | Dark | 差异意图 |
|:---|:---|:---|:---|
| 面板底 | `31003` 弹窗图 | `11017` 色块 + `Color(40,45,55)` | Light 用现成弹窗,Dark 用色块叠色 |
| 按钮模式 | `BTN_MODE="image"` 金蓝图按钮 | `BTN_MODE="color"` 色块自造 | 暗色面板无原生图按钮素材 |
| 主按钮 | `10066` 金 | 色块 `Color(28,36,54)` | 气质:温暖 vs 克制 |
| Tab 激活 | 金色 `10066` | 色块 `Color(34,44,66)` 凸出 | 与主按钮同体系 |
| 按钮文字 | 白(图按钮底) | 语义色(+N 绿/-N 红/切换蓝) | Dark 靠文字色区分动作 |
| 标题强调 | 金 `(255,200,80)` | 科技青 `(60,200,220)` | 蛋仔暖调 vs 科技冷调 |
| 遮罩透明度 | 0.5 | 0.7 | Dark 更重,突出面板 |
