-- ============================================================================
-- skeleton: grid
-- 形态  : 按钮网格(N 列自动换行,固定尺寸)
-- 插入  : module-shell 的 {{SKELETON_INSERT}} 标记位置
-- 触发  : 指令 ≤ 8 且无分组无输入(详见 form-decision.md 主决策表 5)
--         也可作为 Tab 内容 / Input 叠加下的子形态
--
-- 【依赖的外部变量】(来自 module-shell / binding / 可能的 tab)
--   _world, _euiManager, _panel, _panelContent, STYLE, COMMAND_GROUPS
--   _onCommand(key, player)   来自 binding snippet
--   _createActionBtn          来自 module-shell
--
-- 【单按钮尺寸与行列推导】
--   BTN_W  = STYLE.MAIN_BTN_W (默认 260)
--   BTN_H  = STYLE.MAIN_BTN_H (默认 90)
--   GAP_X  = 32   (按钮间水平间距)
--   GAP_Y  = 28   (按钮间垂直间距)
--
-- 【N 列推导】
--   按 content 区宽度与 BTN_W 能容纳的列数决定,推荐 3 列:
--     contentW = STYLE.PANEL_W - 60
--     cols     = 3 (默认)
--   拼装时可根据实际指令数调:≤3 条用 1 行,4~6 条用 2~3 列,7~8 条用 3~4 列
--
-- 【行数推导】
--   rows = ceil(commandCount / cols)
--   若 rows × (BTN_H + GAP_Y) 超过 content 区高度 → 应改用 List 形态
--
-- 【Name 命名】
--   每个按钮:Name = "btn_" .. cmd.key
--   在 Tab 场景下,若多 Tab 内有同 key 按钮,改为 "btn_" .. groupName .. "_" .. cmd.key
--
-- 【作为 Tab 内容时】
--   - 父节点应为 Tab 对应的内容容器(来自 tab-bar.lua.tpl 提供的 `_tabContents[groupName]`),
--     而不是 _panelContent 本身。
--   - 取用的 commands 列表来自该组的 `group.commands`。
-- ============================================================================

-- ============ GRID 插入段 =====================================================
local _gridButtons = {}  -- 记录按钮节点,便于调试/测试
do
    -- 【可定制参数】拼装时根据 PanelW 和指令数调整
    local BTN_W = STYLE.MAIN_BTN_W or 260
    local BTN_H = STYLE.MAIN_BTN_H or 90
    local GAP_X = 32
    local GAP_Y = 28
    local COLS  = 3   -- 拼装时可按需调整,建议 3 列

    -- 取用的指令清单(拼装时决定:平铺型 / Tab 内某组)
    -- 平铺型:commands = COMMAND_GROUPS.commands or COMMAND_GROUPS[1].commands
    local commands = COMMAND_GROUPS.commands or (COMMAND_GROUPS[1] and COMMAND_GROUPS[1].commands) or {}

    -- 父容器(平铺时为 _panelContent;Tab 场景替换为 tab 内容容器)
    local parent = _panelContent

    -- 父容器尺寸
    local parentW = parent.Size.x
    local parentH = parent.Size.y

    -- 网格总宽(用于整体居中)
    local gridW = COLS * BTN_W + (COLS - 1) * GAP_X

    -- 从父容器顶部起排(y 从上往下,但 EUI 坐标 y 向上为正,所以实际 y 从高到低)
    -- 网格左上角(相对 parent 左下角):
    --   x_left  = (parentW - gridW) / 2
    --   y_top   = parentH - BTN_H / 2 - 20      (顶部留 20 内边距)
    local xLeft = (parentW - gridW) / 2
    local yTop  = parentH - BTN_H / 2 - 20

    for i, cmd in ipairs(commands) do
        local idx = i - 1
        local row = math.floor(idx / COLS)
        local col = idx % COLS

        local cx = xLeft + BTN_W / 2 + col * (BTN_W + GAP_X)
        local cy = yTop - row * (BTN_H + GAP_Y)

        local key = cmd.key or ("cmd_" .. tostring(i))
        local btn = _createActionBtn(parent,
            Vector2.New(cx, cy),
            Vector2.New(BTN_W, BTN_H),
            cmd.name or key,
            function(player)
                _onCommand(key, player)
            end,
            { name = "btn_" .. key, btnType = cmd.type }
        )
        _gridButtons[key] = btn
    end
end
-- ============ GRID 插入段 END =================================================
