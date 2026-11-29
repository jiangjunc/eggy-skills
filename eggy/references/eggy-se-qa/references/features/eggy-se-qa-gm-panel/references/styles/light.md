# Light 风格常量表(蛋仔金蓝默认)

> 阶段 ④ Style 使用。拼装 `GmPanel.lua` 时,将本表作为 `STYLE` 常量表的值。
> 图片字段一律为 `"official://image/{ID}"` URI 字符串;颜色用 `Color.New(r,g,b,a)`(0~255);向量用 `Vector2.New`。
> 素材 ID 权威来源:`eggy-se-lua-coding-eui/references/presets/ui-button-presets.md` 与 `ui-framework-presets.md`。

---

## STYLE 常量表(完整)

```lua
local STYLE = {
    ------------------------------------------------------------
    -- 面板 & 遮罩
    ------------------------------------------------------------
    PANEL_IMAGE   = "official://image/31003",   -- 弹窗(浅白,1449x906,Light 用现成弹窗图)
    PANEL_COLOR   = nil,                        -- Light 不叠色(用弹窗图本色)
    PANEL_SA      = nil,                        -- 弹窗图自带圆角,无需九宫格
    PANEL_W       = 1200,
    PANEL_H       = 780,
    MASK_IMAGE    = "official://image/14588",   -- 全屏遮罩(渐变半透,统一约定)
    MASK_OPACITY  = 0.5,

    ------------------------------------------------------------
    -- 按钮模式:image = EUIButton 图按钮(金蓝体系)
    ------------------------------------------------------------
    BTN_MODE           = "image",
    MAIN_BTN_IMAGE     = "official://image/10066",  -- 主按钮(金,274x122,确认/执行)
    MAIN_BTN_PRESS     = "official://image/10066",  -- 按下(复用常态)
    MAIN_BTN_W         = 260,
    MAIN_BTN_H         = 90,
    TAB_BTN_IMAGE      = "official://image/10067",  -- Tab 未激活(蓝)
    TAB_BTN_ACTIVE     = "official://image/10066",  -- Tab 激活(金)
    TAB_BTN_W          = 180,
    TAB_BTN_H          = 72,
    CLOSE_BTN_IMAGE    = "official://image/10107",  -- 关闭按钮(默认,100x100,outlined 圆形)
    CLOSE_BTN_SIZE     = 72,
    TOGGLE_ICON_IMAGE  = "official://image/10041",  -- 问号图标(齿轮占位,50x50)
    TOGGLE_ICON_SIZE   = 72,
    EXEC_BTN_W         = 140,                       -- List 行内执行按钮宽
    EXEC_BTN_H         = 60,
    SEARCH_BTN_SIZE    = 60,                        -- 搜索图标按钮尺寸(10008,76x76)

    ------------------------------------------------------------
    -- 背景色块(用于 Tab 内容区、List 行底、输入区等)
    ------------------------------------------------------------
    BG_BLOCK_IMAGE   = "official://image/11017",  -- 正方形色块(九宫格拉伸)
    BG_BLOCK_COLOR   = Color.New(255, 250, 235, 255),  -- 奶白(弹窗内容区)
    ROW_BG_COLOR     = Color.New(248, 244, 230, 255),  -- 列表行底(微黄白)
    ROW_BG_ALT_COLOR = Color.New(255, 250, 235, 255),  -- 列表行底交替色
    INPUT_BG_COLOR   = Color.New(255, 255, 255, 255),  -- 输入框底白

    ------------------------------------------------------------
    -- 文字颜色(浅色背景上必须用深色)
    ------------------------------------------------------------
    TITLE_COLOR        = Color.New(50, 50, 60, 255),     -- 主标题(深灰)
    ITEM_LABEL_COLOR   = Color.New(50, 50, 60, 255),     -- 列表文字/正文
    HINT_COLOR         = Color.New(100, 100, 115, 255),  -- 次要说明
    BTN_TEXT_COLOR     = Color.New(255, 255, 255, 255),  -- 图按钮文字(白,金/蓝底对比度最高)
    -- 语义文字色在 image 模式下不使用(图按钮一律白字),仅 color 模式生效
    BTN_TEXT_NORMAL    = Color.New(50, 50, 60, 255),
    BTN_TEXT_POS       = Color.New(80, 200, 120, 255),   -- 正向 (+N)
    BTN_TEXT_NEG       = Color.New(220, 60, 60, 255),    -- 负向 (-N)
    BTN_TEXT_TOGGLE    = Color.New(80, 160, 255, 255),   -- 切换/状态
    TAB_ACTIVE_COLOR   = Color.New(50, 50, 60, 255),     -- 激活 Tab 文字(金底上深色)
    TAB_INACTIVE_COLOR = Color.New(255, 255, 255, 255),  -- 未激活 Tab 文字(蓝底白)
    CLOSE_TEXT_COLOR   = Color.New(220, 60, 60, 255),    -- 关闭符号色(color 模式备用)
    ACCENT_COLOR       = Color.New(255, 200, 80, 255),   -- 强调色(金)
    WARN_COLOR         = Color.New(220, 60, 60, 255),    -- 警告色(红)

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
    SHOW_TOGGLE_ICON = true,   -- 是否创建屏幕角落的齿轮唤起图标
}
```

---

## 素材来源追溯

| 常量 | 来源文档 | 说明 |
|:---|:---|:---|
| `PANEL_IMAGE = "official://image/31003"` | `ui-framework-presets.md` 弹窗框架表 | "弹窗(浅白),1449x906" |
| `MASK_IMAGE = "official://image/14588"` | `ui-framework-presets.md` 背景表 + `ui-aesthetics-guide.md` 执行原则 2 | ⭐ "全屏遮罩统一用 14588" |
| `MAIN_BTN_IMAGE = "official://image/10066"` | `ui-button-presets.md` 样式1(274x122) + `ui-aesthetics-guide.md` 执行原则 1 | ⭐ "确认用金色:10066" |
| `TAB_BTN_IMAGE = "official://image/10067"` | `ui-button-presets.md` 样式1 + `ui-aesthetics-guide.md` | 蓝色辅助按钮 |
| `CLOSE_BTN_IMAGE = "official://image/10107"` | `ui-button-presets.md` 风格主题功能按钮表 | "关闭(默认,100x100)" |
| `TOGGLE_ICON_IMAGE = "official://image/10041"` | `ui-button-presets.md` 功能图标按钮表 | "问号,50x50"——作齿轮占位 |
| `BG_BLOCK_IMAGE = "official://image/11017"` | `ui-framework-presets.md` 几何图形表 | ⭐ "正方形色块首选(配合 Color 叠色 + 九宫格拉伸)" |
| `BG_BLOCK_COLOR` 奶白 | `ui-aesthetics-guide.md` 色彩速查表 | "奶白(背景暖色):255,250,235" |
| `TITLE_COLOR` / `ITEM_LABEL_COLOR` 深灰 | `ui-aesthetics-guide.md` 色彩速查表 | ⭐ "深灰(弹窗正文):50,50,60——浅色背景对比度最高" |
| `HINT_COLOR` 中灰 | `ui-aesthetics-guide.md` 色彩速查表 | "中灰(次要文字):100,100,115" |
| `ACCENT_COLOR` 金 | `ui-aesthetics-guide.md` 色彩速查表 | "金色主色:255,200,80" |
| `WARN_COLOR` 红 | `ui-aesthetics-guide.md` 色彩速查表 | "红色(警示):220,60,60" |

---

## 使用注意

1. **所有图片字段必须是 URI 字符串**——`"official://image/{ID}"`,严禁裸数字/裸名。
2. **按钮尺寸需与素材原始尺寸保持近似比例**,如 `10066` 原始 274×122,建议 W/H ∈ [2.0, 2.5] 区间保持美观。
3. **Tab 激活态用金色(`10066`)**,未激活用蓝色(`10067`),符合"确认/主操作用金色"的执行原则。
4. **浅色背景上严禁用白色文字**,本表文字色均为深灰/中灰;按钮文字白色仅用在金/蓝按钮之上(深色按钮底)。
5. **image 模式下按钮文字一律白色**(`BTN_TEXT_COLOR`),语义色字段(`BTN_TEXT_POS/NEG/TOGGLE`)仅在切换到 `BTN_MODE = "color"` 时生效——不要在白字按钮上叠语义色,对比度不足。
