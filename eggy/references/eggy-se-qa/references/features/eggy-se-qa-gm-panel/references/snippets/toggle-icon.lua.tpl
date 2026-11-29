-- ============================================================================
-- snippet: toggle-icon
-- 用途  : 屏幕角落的齿轮唤起图标(默认右上角,点击 Toggle 面板)
-- 插入  : module-shell 的 {{TOGGLE_ICON_INSERT}} 标记位置(在 Init() 末尾)
--         以及 Destroy() 的 {{TOGGLE_ICON_DESTROY}} 位置
--
-- 【依赖的外部变量】(来自 module-shell)
--   _world, _euiManager, _root, _resolution, _options, STYLE
--   _createIconBtn(双模式图标按钮)
--
-- 【导出的私有变量】
--   _toggleIcon   table     _createIconBtn 返回值(若未创建则为 nil)
--
-- 【位置协议】
--   图标位置 = 屏幕右上角,距边 32
--     x = sw - STYLE.TOGGLE_ICON_SIZE / 2 - 32
--     y = sh - STYLE.TOGGLE_ICON_SIZE / 2 - 32
--   图标 Name = "btn_gm_toggle"(固定,便于测试 FindFirstChild)
--   父节点   = _root(不挂在 _mask 下,否则隐藏面板时图标也消失)
--
-- 【开关优先级】
--   options.showToggleIcon 若显式传 false → 不创建
--   否则读 STYLE.SHOW_TOGGLE_ICON(默认 true)
-- ============================================================================

-- ============ TOGGLE-ICON 插入段(放在 Init() 末尾) ============
local _toggleIcon
do
    -- 判定是否创建:options 优先,其次 STYLE
    local shouldShow = true
    if _options.showToggleIcon == false then
        shouldShow = false
    elseif STYLE.SHOW_TOGGLE_ICON == false then
        shouldShow = false
    end

    if shouldShow then
        local sw, sh = _resolution.x, _resolution.y
        local size = STYLE.TOGGLE_ICON_SIZE or 72

        -- image 模式:10041 问号图标(Light);color 模式:色块 + "?" 符号(Dark)
        _toggleIcon = _createIconBtn(_root,
            Vector2.New(sw - size / 2 - 32, sh - size / 2 - 32),
            Vector2.New(size, size),
            { image = STYLE.TOGGLE_ICON_IMAGE, symbol = STYLE.TOGGLE_ICON_SYMBOL or "?" },
            function(_player)
                GmPanel.Toggle()
            end,
            { name = "btn_gm_toggle", symbolColor = STYLE.ACCENT_COLOR }
        )
    end
end
-- ============ TOGGLE-ICON 插入段 END ============

-- ============ TOGGLE-ICON 销毁段(放在 Destroy() 对应位置) ============
-- 注:以下代码拼装时插入 Destroy() 的 {{TOGGLE_ICON_DESTROY}} 位置
-- if _toggleIcon then _toggleIcon.node:Destroy(); _toggleIcon = nil end
