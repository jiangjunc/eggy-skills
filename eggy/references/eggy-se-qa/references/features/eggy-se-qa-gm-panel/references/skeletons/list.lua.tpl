-- ============================================================================
-- skeleton: list
-- 形态  : 垂直滚动列表(每行:文字 + 执行按钮),支持大量指令
-- 插入  : module-shell 的 {{SKELETON_INSERT}} 标记位置
-- 触发  : 指令 > 8 且无分组;或作为 Tab 内容;或 > 20 时叠加搜索框
--
-- 【依赖的外部变量】
--   _world, _euiManager, _panel, _panelContent, STYLE, COMMAND_GROUPS
--   _onCommand(key, player)   来自 binding snippet
--   _createActionBtn          来自 module-shell
--
-- 【行尺寸与间距】
--   ROW_H     = 72                 (单行容器高)
--   ROW_GAP   = 12                 (行间距,由 ListView.ItemsMargin 提供)
--   ROW_W     = parentW - 40       (行宽,两侧留 20)
--   EXEC_W/H  = STYLE.EXEC_BTN_W / STYLE.EXEC_BTN_H  (行内执行按钮)
--
-- 【⚠️ ListView 关键坑】
--   1. BackgroundImage 必设(不设会显示引擎默认占位纹理)
--      透明背景写法:BackgroundImage = "official://image/11017", BackgroundOpacity = 0
--   2. ClippingEnabled 必设 true,否则超出列表区域可见
--   3. 行容器内的装饰子节点(文字、图标)必须 TouchEnabled = false,
--      否则拦截滚动手势导致 ListView 只能在空白处滚动
--   4. 行内可点击元素(执行按钮)保留 TouchEnabled = true
--   5. 行容器 Position = (0, 0),由 ListView 自动排列
--
-- 【Name 命名】
--   ListView 本身:          Name = "list_commands"
--   每行容器(EUIImage):    Name = "row_" .. cmd.key
--   每行的执行按钮:         Name = "btn_" .. cmd.key
--   每行的标签:             Name = "label_" .. cmd.key
--
-- 【作为 Tab 内容时】
--   - 父节点替换为 tab 的内容容器
--   - commands 取自 group.commands
--
-- 【> 20 时加搜索框】
--   在 ListView 顶部上方(y = listTop + 30)放一个 InputField,
--   输入时过滤 ListView 的行(_filterList)。
--   简化实现:本骨架暂不内置过滤,仅留 _filterList(keyword) 私有函数占位,
--   拼装时若需搜索框,额外引入 input-row.lua.tpl 并绑定其事件。
-- ============================================================================

-- ============ LIST 插入段 =====================================================
local _listView
local _listRows  = {}     -- key -> row container,供过滤使用
do
    local parent   = _panelContent
    local parentW  = parent.Size.x
    local parentH  = parent.Size.y

    -- 取用指令
    local commands = COMMAND_GROUPS.commands or (COMMAND_GROUPS[1] and COMMAND_GROUPS[1].commands) or {}

    local ROW_H    = 72
    local ROW_GAP  = 12
    local ROW_W    = parentW - 40

    _listView = _world:CreateUnit("EUIListView", {
        Parent              = parent,
        Position            = Vector2.New(parentW / 2, parentH / 2),
        Size                = Vector2.New(parentW - 20, parentH - 20),
        ScrollDirection     = 1,                       -- 垂直
        ListviewGravity     = 2,                       -- 居中对齐
        ItemsMargin         = ROW_GAP,
        BounceEnabled       = true,
        ClippingEnabled     = true,                    -- ⚠️ 必须 true
        BackgroundImage     = "official://image/11017",   -- ⚠️ 必设(透明,见上)
        BackgroundOpacity   = 0,                       -- 0 = 透明(不遮住面板底)
        Name                = "list_commands",
        TouchEnabled        = true,
        SwallowTouchEnabled = true,
    })

    -- 填充行
    for i, cmd in ipairs(commands) do
        local key = cmd.key or ("cmd_" .. tostring(i))

        -- 行容器(EUIImage 方便设背景色 + 九宫格拉伸)
        local row = _world:CreateUnit("EUIImage", {
            Parent              = _listView,
            Image               = "official://image/11017",
            Color               = (i % 2 == 1) and STYLE.ROW_BG_COLOR or (STYLE.ROW_BG_ALT_COLOR or STYLE.ROW_BG_COLOR),
            StretchArea         = STYLE.ROW_SA,
            Position            = Vector2.New(0, 0),          -- ListView 自动排列
            Size                = Vector2.New(ROW_W, ROW_H),
            Name                = "row_" .. key,
            TouchEnabled        = false,                       -- ⭐ 行容器不拦截,让 ListView 接管滚动
        })

        -- 左侧标签(相对 row 左下角原点,居左)
        local _lbl = _world:CreateUnit("EUITextLabel", {
            Parent                  = row,
            Text                    = cmd.name or key,
            Position                = Vector2.New(24 + (ROW_W - 200) / 2, ROW_H / 2),
            Size                    = Vector2.New(ROW_W - 200, ROW_H),
            FontSize                = STYLE.FONT_LABEL or 24,
            TextColor               = STYLE.ITEM_LABEL_COLOR,
            TextHorizontalAlignment = 0,                 -- 左对齐
            TextVerticalAlignment   = 1,
            Name                    = "label_" .. key,
            TouchEnabled            = false,             -- ⭐ 装饰子节点不拦截
        })

        -- 右侧执行按钮
        local execW = STYLE.EXEC_BTN_W or 140
        local execH = STYLE.EXEC_BTN_H or 60
        local btn = _createActionBtn(row,
            Vector2.New(ROW_W - execW / 2 - 16, ROW_H / 2),
            Vector2.New(execW, execH),
            "执行",
            function(player)
                _onCommand(key, player)
            end,
            { name = "btn_" .. key }
        )

        _listRows[key] = row
    end
end

-- 私有过滤函数(搜索框场景调用)
local function _filterList(keyword)
    keyword = tostring(keyword or ""):lower()
    for key, row in pairs(_listRows) do
        if keyword == "" or key:lower():find(keyword, 1, true) then
            row.Visible = true
        else
            row.Visible = false
        end
    end
end
-- ============ LIST 插入段 END =================================================
