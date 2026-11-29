-- ============================================================================
-- skeleton: input-row
-- 形态  : 单行输入框 + 旁边的查询/执行按钮(作为附加层叠加于 Grid/List 之上)
-- 插入  : module-shell 的 {{SKELETON_INSERT}} 内,放在 Grid/List 之前
-- 触发  : 任一指令带 params;或用户提"玩家 ID/输入/数值/指定"
--         也可作为 List > 20 时的"搜索框"使用
--
-- 【关键约束】
--   InputField 用 World:CreateUnit("EUIInputField", config) 创建,字段全部在 config 内
--   文本读写用属性直读 field.Text
--
-- 【依赖的外部变量】
--   _world, _euiManager, _panelContent, STYLE
--   _onCommand(key, player)   (可选,搜索框场景可不用)
--   _createActionBtn          来自 module-shell
--
-- 【导出的私有变量】
--   _inputField     EUIInputField       输入框(World:CreateUnit 创建)
--   _inputLabel     EUITextLabel        输入框左侧提示文字(可选)
--   _inputBtn       table               输入行右侧按钮(查询/搜索/执行,_createActionBtn 返回值)
--   GmPanel.GetInputText()              ← 必须挂载,供业务方读输入值
--   GmPanel.SetInputText(text)          ← 必须挂载,供业务方设初值
--
-- 【位置协议】
--   INPUT_ROW_H       = 80                (整行高)
--   占用 _panelContent 顶部:content 顶部下移 INPUT_ROW_H + 20 间距
--   本 skeleton 会重设 _panelContent 的"可用子区域"——
--   实际做法是创建一个子容器 _inputBelowArea,后续 Grid/List 应以此为父节点
--
-- 【InputField 关键约束】
--   ⚠️ InputField 用 World:CreateUnit("EUIInputField", config) 创建,
--      Position/Size 等字段都在 config 内
--   输入框若需可见背景,下方叠一个 EUIImage 作背景板
--
-- 【Name 命名】
--   背景板:    img_input_bg
--   输入框:    input_gm_main   (搜索框场景:input_gm_search)
--   按钮:      btn_input_submit(搜索框场景:btn_input_search)
--   输入行容器:panel_input_row
--   下方区域:  panel_input_below  ← 这是后续 Grid/List 的新父节点
-- ============================================================================

-- ============ INPUT-ROW 插入段 ===============================================
local _inputField, _inputLabel, _inputBtn
local _inputBelowArea   -- 输入行下方的可用区域,Grid/List skeleton 以此为父节点
do
    local parent  = _panelContent
    local parentW = parent.Size.x
    local parentH = parent.Size.y

    local INPUT_ROW_H  = 80
    local INPUT_GAP    = 20
    local LABEL_W      = 140
    local BTN_W        = STYLE.EXEC_BTN_W or 140
    local BTN_H        = STYLE.EXEC_BTN_H or 60
    local INPUT_W      = parentW - LABEL_W - BTN_W - 80    -- 两侧 + 间隔各 20

    -- 整行容器(便于整体定位)
    local rowCenterY = parentH - INPUT_ROW_H / 2 - 10       -- 顶部偏下 10
    local _rowContainer = _world:CreateUnit("EUILayout", {
        Parent       = parent,
        Position     = Vector2.New(parentW / 2, rowCenterY),
        Size         = Vector2.New(parentW - 20, INPUT_ROW_H),
        Name         = "panel_input_row",
        TouchEnabled = false,
    })

    -- 左侧提示 Label
    _inputLabel = _world:CreateUnit("EUITextLabel", {
        Parent                  = _rowContainer,
        Text                    = "{{INPUT_LABEL_TEXT}}",  -- 拼装时替换,如 "玩家 ID:"
        Position                = Vector2.New(LABEL_W / 2 + 10, INPUT_ROW_H / 2),
        Size                    = Vector2.New(LABEL_W, INPUT_ROW_H),
        FontSize                = STYLE.FONT_LABEL or 24,
        TextColor               = STYLE.ITEM_LABEL_COLOR,
        TextHorizontalAlignment = 0,
        TextVerticalAlignment   = 1,
        Name                    = "label_input",
        TouchEnabled            = false,
    })

    -- 输入框背景板(可见边框感)
    local inputCx = LABEL_W + 10 + 20 + INPUT_W / 2
    local _inputBg = _world:CreateUnit("EUIImage", {
        Parent       = _rowContainer,
        Image        = "official://image/11017",
        Color        = STYLE.INPUT_BG_COLOR or Color.New(255, 255, 255, 255),
        Position     = Vector2.New(inputCx, INPUT_ROW_H / 2),
        Size         = Vector2.New(INPUT_W, INPUT_ROW_H - 16),
        Name         = "img_input_bg",
        TouchEnabled = false,
    })

    -- ⚠️ 关键:InputField 用 World:CreateUnit,所有字段都在 config 内
    _inputField = _world:CreateUnit("EUIInputField", {
        Parent                  = _rowContainer,
        Position                = Vector2.New(inputCx, INPUT_ROW_H / 2),
        Size                    = Vector2.New(INPUT_W - 20, INPUT_ROW_H - 24),
        Text                    = "",
        PlaceHolderText         = "{{INPUT_PLACEHOLDER}}",  -- 拼装时替换,如 "请输入玩家 ID…"
        PlaceHolderTextColor    = STYLE.HINT_COLOR,
        TextColor               = STYLE.ITEM_LABEL_COLOR,
        FontSize                = STYLE.FONT_LABEL or 24,
        TextHorizontalAlignment = 0,
        TextVerticalAlignment   = 1,
        Name                    = "input_gm_main",
    })

    -- 右侧按钮(查询/搜索/执行,key 由拼装时决定)
    local btnCx = parentW - 20 - BTN_W / 2
    _inputBtn = _createActionBtn(_rowContainer,
        Vector2.New(btnCx, INPUT_ROW_H / 2),
        Vector2.New(BTN_W, BTN_H),
        "{{INPUT_BTN_TEXT}}",     -- 拼装时替换,如 "查询" / "搜索" / "执行"
        function(player)
            -- 【拼装决策】
            --   搜索框场景:调 _filterList(GmPanel.GetInputText())
            --   参数执行场景:调 _onCommand("{{INPUT_SUBMIT_KEY}}", player)
            -- {{INPUT_BTN_HANDLER}}
        end,
        { name = "btn_input_submit" }
    )

    -- 下方可用区域(后续 Grid/List 用这个做父节点,而不是 _panelContent)
    local belowH = parentH - INPUT_ROW_H - INPUT_GAP
    _inputBelowArea = _world:CreateUnit("EUILayout", {
        Parent       = parent,
        Position     = Vector2.New(parentW / 2, belowH / 2),
        Size         = Vector2.New(parentW - 20, belowH),
        Name         = "panel_input_below",
        TouchEnabled = false,
    })
end

-- ============ 挂载到 GmPanel 的输入 API ============

---@return string
function GmPanel.GetInputText()
    if _inputField then return _inputField.Text end
    return ""
end

---@param text string
function GmPanel.SetInputText(text)
    if _inputField then _inputField.Text = tostring(text or "") end
end
-- ============ INPUT-ROW 插入段 END ===========================================
