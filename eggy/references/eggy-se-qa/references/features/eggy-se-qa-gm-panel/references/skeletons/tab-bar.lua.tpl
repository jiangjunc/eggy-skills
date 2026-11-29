-- ============================================================================
-- skeleton: tab-bar
-- 形态  : 顶部 Tab 按钮条 + 下方多个可切换的内容区(每个 Tab 内套 Grid/List)
-- 插入  : module-shell 的 {{SKELETON_INSERT}} 标记位置
-- 触发  : COMMAND_GROUPS 是分组型(≥ 2 组,每组含 commands)
--
-- 【依赖的外部变量】
--   _world, _euiManager, _panel, _panelContent, STYLE, COMMAND_GROUPS
--   _onCommand(key, player)   来自 binding(每个 Tab 内的按钮都会调)
--   _createActionBtn / _setBtnActive   来自 module-shell
--
-- 【导出的私有变量】(供 Grid/List 作为 Tab 内容时引用)
--   _tabContents   table<groupName, EUILayout>   每个分组对应的内容容器
--   _tabButtons    table<groupName, table>       每个分组对应的 Tab 按钮(_createActionBtn 返回值)
--   _activeTab     string                         当前激活的分组名
--
-- 【位置协议】
--   TAB_BAR_H    = 80                 (Tab 条总高)
--   TAB_W / TAB_H = STYLE.TAB_BTN_W / STYLE.TAB_BTN_H
--   Tab 条位置  = content 顶部,content 区内部再切出 Tab 条高度
--   Tab 条下方 = 分隔线 2px + 8 间距 + 子内容区
--   子内容区尺寸 = (parentW - 20) × (parentH - TAB_BAR_H - 10)
--
-- 【拼装约定】
--   本 skeleton 创建 Tab 按钮 + 空的内容容器,
--   之后对每个分组,按其内部指令数量选择 Grid/List skeleton 的简化版填充:
--     - 指令 ≤ 8:用 Grid 填充规则(但 parent = _tabContents[groupName])
--     - 指令 > 8:用 List 填充规则
--   拼装时 AI 需要为每个 Tab 复制 Grid/List 的"填充指令"代码段,
--   并将 commands 替换为 group.commands,parent 替换为 _tabContents[group.group]
--
-- 【Name 命名】
--   Tab 按钮: btn_tab_{groupName}  (如 btn_tab_玩家 / btn_tab_player)
--   内容容器: panel_tab_{groupName}
--   容器内按钮:若与其他 Tab 有 key 冲突,改用 btn_{groupName}_{key}
-- ============================================================================

-- ============ TAB-BAR 插入段 =================================================
local _tabButtons  = {}
local _tabContents = {}
local _activeTab   = nil

local function _setActiveTab(groupName)
    for name, btn in pairs(_tabButtons) do
        _setBtnActive(btn, name == groupName)
    end
    for name, container in pairs(_tabContents) do
        if name == groupName then container.Visible = true else container.Visible = false end
    end
    _activeTab = groupName
end

do
    local parent  = _panelContent
    local parentW = parent.Size.x
    local parentH = parent.Size.y

    local TAB_BAR_H = 80
    local TAB_W     = STYLE.TAB_BTN_W or 180
    local TAB_H     = STYLE.TAB_BTN_H or 72
    local TAB_GAP   = 16

    -- 收集分组(兼容两种结构)
    local groups = {}
    if COMMAND_GROUPS.commands and not COMMAND_GROUPS[1] then
        groups = { { group = "default", commands = COMMAND_GROUPS.commands } }
    else
        for _, g in ipairs(COMMAND_GROUPS) do
            table.insert(groups, g)
        end
    end
    local groupCount = #groups

    -- Tab 按钮条:顶部居中排列
    local barW = groupCount * TAB_W + (groupCount - 1) * TAB_GAP
    local barXLeft = (parentW - barW) / 2
    local barY     = parentH - TAB_BAR_H / 2      -- Tab 条中心 y(content 顶部)

    for i, g in ipairs(groups) do
        local name = g.group or ("group_" .. tostring(i))
        local cx = barXLeft + TAB_W / 2 + (i - 1) * (TAB_W + TAB_GAP)
        local tabBtn = _createActionBtn(parent,
            Vector2.New(cx, barY),
            Vector2.New(TAB_W, TAB_H),
            name,
            function(_player)
                _setActiveTab(name)
            end,
            { name = "btn_tab_" .. name, btnType = "toggle" }
        )
        _tabButtons[name] = tabBtn
    end

    -- 分隔线
    local _divider = _world:CreateUnit("EUIImage", {
        Parent       = parent,
        Image        = "official://image/11017",
        Color        = STYLE.HINT_COLOR or Color.New(200, 200, 200, 128),
        Position     = Vector2.New(parentW / 2, parentH - TAB_BAR_H),
        Size         = Vector2.New(parentW - 20, 2),
        Name         = "img_tab_divider",
        TouchEnabled = false,
    })

    -- 内容区(每组一个容器,位于 Tab 条下方)
    local contentH = parentH - TAB_BAR_H - 10
    for _, g in ipairs(groups) do
        local name = g.group or "default"
        local container = _world:CreateUnit("EUILayout", {
            Parent       = parent,
            Position     = Vector2.New(parentW / 2, (parentH - TAB_BAR_H - 10) / 2 - 5),
            Size         = Vector2.New(parentW - 20, contentH - 10),
            Name         = "panel_tab_" .. name,
            TouchEnabled = false,
        })
        _tabContents[name] = container

        -- {{TAB_CONTENT_FILL::name}}
        --   拼装时对每个 name,在此处插入 Grid 或 List skeleton 的"填充指令"代码段
        --   (即移除外部 do/end 块后的内部循环部分),
        --   将 parent 改为 container,commands 改为 g.commands,
        --   按钮 Name 改为 "btn_" .. name .. "_" .. cmd.key 以避免跨 Tab 冲突
    end

    -- 默认激活第一个 Tab
    if groups[1] then
        _setActiveTab(groups[1].group or "default")
    end
end
-- ============ TAB-BAR 插入段 END =============================================
