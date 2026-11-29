-- examples/gm-panel-dark-bookmark/STYLE-table.lua
--
-- 暗色书签风的最小可复用骨架(摘自 GmPanel.lua,带行号引用以便回溯)
-- ===========================================================================
-- 使用本骨架的前提:
--   1. 先看同目录的 mock.html(双击即可在浏览器打开),它定义了视觉源
--   2. STYLE 表中每个键与 mock.html `:root` 中的 CSS 变量 1:1 对应
--      映射对照见 notes.md 末尾的"复用此样例"段
--   3. EUIButton 不支持 SetColor,所以本骨架的所有"染色按钮"都走 EUIImage
--      详见 references/api/eui-fact-check.md 的 EUIButton.SetColor 条目
--
-- 直接复制本文件中的三个工具函数(_createColorBtn/_inferBtnTextColor/_createActionBtn)
-- 配合下方 STYLE 表,即可在任意 EggyUI 页面里搭出"暗色卡片 + 语义色按钮"风格
-- ===========================================================================

local GmPanel = {}

-- ============================================================
-- 风格常量表(暗色书签风 v3 — 接受版)
-- 与 mock.html `:root` CSS 变量 1:1 对应
-- 唯一图片资源:11017(纯色块,publish_visible=true,任意 StretchArea 不变形)
-- ============================================================
local STYLE = {
    -- 唯一图片资源:纯色块
    PANEL_IMAGE        = 11017,

    -- ---- 背景层(从外到内,逐层提亮) ----
    PANEL_COLOR        = Color.New(14, 18, 28, 245),    -- #0e121c 主面板(与游戏黑底融合)
    TITLE_BG_COLOR     = Color.New(8, 11, 20, 255),     -- #080b14 顶部飘带(几乎纯黑)
    TITLE_PILL_COLOR   = Color.New(28, 36, 54, 255),    -- #1c2436 标题胶囊
    TAB_BG_DEEP_COLOR  = Color.New(12, 16, 26, 255),    -- #0c101a 未选中 Tab(凹陷)
    TAB_BG_RISE_COLOR  = Color.New(34, 44, 66, 255),    -- #222c42 选中 Tab + 内容区(凸出)
    CONTENT_BG_COLOR   = Color.New(34, 44, 66, 255),    -- #222c42 与选中 Tab 同色,形成"咬合"
    LOG_BG_COLOR       = Color.New(8, 11, 20, 255),     -- #080b14 日志区底
    LOG_LIST_COLOR     = Color.New(4, 6, 12, 255),      -- #04060c 日志列表内底

    -- ---- 卡片(每行属性) ----
    CARD_BG_COLOR      = Color.New(20, 26, 42, 255),    -- #141a2a 卡片底(比内容区暗 2 档)
    CARD_BORDER_COLOR  = Color.New(48, 60, 90, 255),    -- #303c5a 卡片描边(留备用)

    -- ---- 按钮(深底 + 文字色语义) ----
    BTN_BG_COLOR       = Color.New(28, 36, 54, 255),    -- #1c2436 按钮底(与标题胶囊同色)
    BTN_BG_HOVER_COLOR = Color.New(40, 52, 78, 255),    -- #28344e 按下/悬停态

    -- Tab 选中态左侧 3px 高亮条
    TAB_ACCENT_BAR_COLOR = Color.New(96, 175, 255, 255),-- #60afff 提亮蓝

    -- ---- 文字色 ----
    TITLE_COLOR        = Color.New(240, 245, 255, 255), -- #f0f5ff 主文字
    ITEM_LABEL_COLOR   = Color.New(160, 172, 196, 255), -- #a0acc4 属性名
    ITEM_VALUE_COLOR   = Color.New(232, 238, 248, 255), -- #e8eef8 属性值
    HINT_COLOR         = Color.New(160, 172, 196, 255), -- #a0acc4 辅助
    FAINT_COLOR        = Color.New(98, 110, 132, 255),  -- #626e84 极弱

    -- 按钮文字 — 语义色(在更暗的按钮底上更清晰)
    BTN_TEXT_NORMAL    = Color.New(220, 228, 244, 255), -- #dce4f4 中性
    BTN_TEXT_POS       = Color.New(110, 240, 160, 255), -- #6ef0a0 正向 (+N)
    BTN_TEXT_NEG       = Color.New(255, 140, 140, 255), -- #ff8c8c 负向 (-N)
    BTN_TEXT_TOGGLE    = Color.New(120, 190, 255, 255), -- #78beff 切换/状态

    -- Tab 文字
    TAB_ACTIVE_COLOR   = Color.New(240, 245, 255, 255), -- #f0f5ff
    TAB_INACTIVE_COLOR = Color.New(120, 130, 150, 255), -- #788296

    -- 关闭按钮文字色
    CLOSE_TEXT_COLOR   = Color.New(255, 140, 140, 255),

    -- 通用语义色
    OK_COLOR           = Color.New(110, 240, 160, 255),
    INFO_COLOR         = Color.New(120, 190, 255, 255),
    WARN_COLOR         = Color.New(255, 210, 100, 255),
    ACCENT_COLOR       = Color.New(96, 175, 255, 255),

    -- 齿轮唤起图标(原图描色)
    TOGGLE_ICON_IMAGE  = 10041,

    -- ---- 字号 ----
    FONT_TITLE         = 24,
    FONT_TITLE_PILL    = 20,
    FONT_TAB           = 20,
    FONT_LABEL         = 18,
    FONT_VALUE         = 20,
    FONT_BTN           = 18,
    FONT_HINT          = 16,
    FONT_LOG           = 14,

    -- ---- 圆角 StretchArea(11017 是纯色块,任何 StretchArea 都不变形) ----
    SA_PANEL           = Vector4.New(8, 8, 8, 8),
    SA_CARD            = Vector4.New(6, 6, 6, 6),
    SA_BTN             = Vector4.New(4, 4, 4, 4),
}

-- ============================================================
-- 工具函数 1:文字色启发式推断(支持显式 type 覆盖)
--   参数:text 为按钮文字,explicitType ∈ {'pos','neg','toggle','normal',nil}
--   返回:从 STYLE.BTN_TEXT_* 中选一,文字以 +N/-N/「切换/开启/关闭/启用/禁用」启发
-- ============================================================
local function _inferBtnTextColor(text, explicitType)
    if explicitType == "pos"    then return STYLE.BTN_TEXT_POS    end
    if explicitType == "neg"    then return STYLE.BTN_TEXT_NEG    end
    if explicitType == "toggle" then return STYLE.BTN_TEXT_TOGGLE end
    if explicitType == "normal" then return STYLE.BTN_TEXT_NORMAL end
    local t = tostring(text or "")
    if t:sub(1, 1) == "+" then return STYLE.BTN_TEXT_POS end
    if t:sub(1, 1) == "-" then return STYLE.BTN_TEXT_NEG end
    if t:find("切换") or t:find("开启") or t:find("关闭") or t:find("启用") or t:find("禁用") then
        return STYLE.BTN_TEXT_TOGGLE
    end
    return STYLE.BTN_TEXT_NORMAL
end

-- ============================================================
-- 工具函数 2:染色按钮(EUIImage 模式,代替 EUIButton)
--
-- ⚠️ 重要约定:EUIButton 不支持 SetColor(已通过 EggyAPI.lua 验证)
-- 因此所有"需要染色"的按钮一律走 _createColorBtn:EUIImage(色块染色)+ TouchEnabled,
-- 而不是 _euiManager:CreateButton(...)。
--
-- opts: { name, x, y, w, h, color, stretchArea, onClick }
-- ============================================================
local function _createColorBtn(parent, opts)
    local img = game:GetService("World"):CreateUnit("EUIImage", { Parent = parent,
        Name = opts.name or "color_btn",
        Image = STYLE.PANEL_IMAGE,
        Color = opts.color,
        StretchArea = opts.stretchArea or STYLE.SA_BTN,
        Position = Vector2.New(opts.x, opts.y),
        Size = Vector2.New(opts.w, opts.h),
        TouchEnabled = true,
        SwallowTouchEnabled = true,
    })
    if opts.onClick and img.OnClicked then
        img.OnClicked:Connect(function(player)
            pcall(opts.onClick, player)
        end)
    end
    return img
end

-- ============================================================
-- 工具函数 3:行内动作按钮(色块 + 内嵌文字,语义色自动推断)
--
-- 参数:
--   parent : 父节点
--   x, y   : 中心点坐标(EUI Position 是 Anchor=(0.5,0.5) 默认锚点)
--   w, h   : 按钮尺寸
--   text   : 按钮文字
--   onClick: 点击回调(可选)
--   btnType: 'pos' / 'neg' / 'toggle' / 'normal' / nil(nil 时按 text 启发式)
--
-- 返回:btn(EUIImage 而非 EUIButton)
-- ============================================================
local function _createActionBtn(parent, x, y, w, h, text, onClick, btnType)
    local btn = _createColorBtn(parent, {
        name = "btn_" .. text,
        x = x + w / 2, y = y,
        w = w, h = h,
        color = STYLE.BTN_BG_COLOR,
        onClick = onClick,
    })
    game:GetService("World"):CreateUnit("EUITextLabel", { Parent = btn,
        Text = text,
        Position = Vector2.New(w / 2, h / 2),
        Size = Vector2.New(w, h),
        FontSize = STYLE.FONT_BTN,
        TextColor = _inferBtnTextColor(text, btnType),
        TextHorizontalAlignment = 1,
        TextVerticalAlignment = 1,
        TouchEnabled = false,
    })
    return btn
end

-- ============================================================
-- 备注:本文件只提供"骨架"。完整的 GmPanel 实现包含:
--   - _createRow(卡片底 + 左侧 label + 右侧若干按钮,见原 GmPanel.lua:215)
--   - _createDisplayRow(纯展示行,见原 GmPanel.lua:264)
--   - Tab 切换 / 日志区 / 齿轮唤起图标 / 定时刷新 等业务逻辑
-- 复用本骨架时,按需求自由组合 _createColorBtn 与 _createActionBtn
-- ============================================================

return GmPanel
