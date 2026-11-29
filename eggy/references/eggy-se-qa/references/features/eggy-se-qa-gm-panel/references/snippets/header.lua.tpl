-- ============================================================================
-- snippet: header
-- 用途  : 标题栏 + 右上角关闭按钮
-- 插入  : module-shell 的 Init() 内 {{HEADER_INSERT}} 标记位置
--
-- 【依赖的外部变量】(来自 module-shell)
--   _world, _euiManager, _panel, STYLE
--   _createActionBtn / _createIconBtn(双模式按钮)
--
-- 【导出的私有变量】(后续 skeleton 可引用)
--   _header         EUILayout   标题栏容器(可选引用,一般只需 content_y_start 定位)
--   _btnClose       table       _createIconBtn 返回值(关闭按钮)
--
-- 【位置协议】
--   header 高度       = 96(固定)
--   header 中心 y     = PANEL_H - 48  (即顶部 48 像素处为中心)
--   header 标题文字   = 居中,x = PANEL_W / 2, y = PANEL_H - 48
--   关闭按钮         = 右上角,x = PANEL_W - 32, y = PANEL_H - 48
--   与下方 content 间距 = 30(由 module-shell 的 content 区 y 起点保证)
--
-- 【标题文本】
--   占位 {{PANEL_TITLE}} 由拼装时替换为实际标题(如 "GM 面板" / "调试面板")
--   若玩家未指定,默认 "GM 面板"
-- ============================================================================

-- ============ HEADER 插入段 ==================================================
local _header, _btnClose
do
    local HEADER_H = 96
    local y_center = STYLE.PANEL_H - HEADER_H / 2   -- = PANEL_H - 48

    -- 可选:header 底部分隔线(用 11017 色块拉成细条,颜色取 HINT_COLOR)
    -- 注:若想简洁风格,本段可省略
    local _divider = _world:CreateUnit("EUIImage", {
        Parent       = _panel,
        Image        = "official://image/11017",
        Color        = STYLE.HINT_COLOR or Color.New(200, 200, 200, 128),
        Position     = Vector2.New(STYLE.PANEL_W / 2, STYLE.PANEL_H - HEADER_H),
        Size         = Vector2.New(STYLE.PANEL_W - 60, 2),
        Name         = "img_gm_header_divider",
        TouchEnabled = false,
    })

    -- 标题文字(居中)
    local _lblTitle = _world:CreateUnit("EUITextLabel", {
        Parent                  = _panel,
        Text                    = "{{PANEL_TITLE}}",   -- 拼装时替换,默认 "GM 面板"
        Position                = Vector2.New(STYLE.PANEL_W / 2, y_center),
        Size                    = Vector2.New(STYLE.PANEL_W - 200, HEADER_H),
        FontSize                = STYLE.FONT_TITLE or 40,
        TextColor               = STYLE.TITLE_COLOR,
        TextHorizontalAlignment = 1,   -- 居中
        TextVerticalAlignment   = 1,
        Name                    = "label_gm_title",
        TouchEnabled            = false,
    })

    -- 右上角关闭按钮(image 模式用 CLOSE_BTN_IMAGE 图;color 模式用色块 + × 符号)
    local btnSize = STYLE.CLOSE_BTN_SIZE or 72
    _btnClose = _createIconBtn(_panel,
        Vector2.New(STYLE.PANEL_W - btnSize / 2 - 16, y_center),
        Vector2.New(btnSize, btnSize),
        { image = STYLE.CLOSE_BTN_IMAGE, symbol = "×" },
        function(_player)
            GmPanel.Hide()
        end,
        { name = "btn_gm_close", symbolColor = STYLE.CLOSE_TEXT_COLOR }
    )
end
-- ============ HEADER 插入段 END ==============================================
