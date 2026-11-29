-- ============================================================================
-- skeleton: console
-- 形态  : 控制台风格——上方可滚动输出区 + 底部输入行,配 Enter / 执行按钮
-- 插入  : module-shell 的 {{SKELETON_INSERT}} 标记位置
-- 触发  : 用户明确说"控制台/命令行/cmdline/console/REPL"
--
-- 【实现说明】
--   - 输出区背景用底层 EUIImage 色块 + ListView 透明背景(ListView 无 Color 属性)
--   - 文本读写用属性直读 field.Text
--
-- 【依赖的外部变量】
--   _world, _euiManager, _panelContent, STYLE, COMMAND_GROUPS
--   _onCommand(key, player)   来自 binding
--   _createActionBtn          来自 module-shell
--
-- 【导出的私有变量】
--   _consoleOutputList   EUIListView         上方输出列表(每行一条输出)
--   _consoleInput        EUIInputField       底部输入框
--   _consoleExecBtn      table               底部执行按钮(_createActionBtn 返回值)
--   GmPanel.AppendConsoleLine(text)          ← 额外挂载:追加输出行(供业务方打印日志)
--   GmPanel.ClearConsole()                    ← 额外挂载:清空输出
--   GmPanel.GetInputText() / SetInputText(..) ← 必须挂载
--
-- 【区域划分】
--   INPUT_AREA_H    = 80       (底部输入区高)
--   INPUT_AREA_GAP  = 12       (输入区与输出区间隔)
--   OUTPUT_AREA_H   = parentH - INPUT_AREA_H - INPUT_AREA_GAP
--
-- 【输出区实现】
--   用 EUIListView + 自动滚动到底部:
--     - 每次 AppendConsoleLine:
--       1. 创建一个 TextLabel 作为新行
--       2. Parent 设为 ListView(ListView 自动排列)
--
-- 【预置命令】
--   COMMAND_GROUPS 中的指令作为"快捷命令"展示在输入区上方一排(可选),
--   或者在输入框中键入 cmd key 触发。简化版:
--     - 若 COMMAND_GROUPS 为空/少于 1 条:不显示快捷按钮,纯命令行
--     - 否则:在输出区顶部放一排快捷按钮(最多 4 个,超出用 ListView)
--
-- 【Name 命名】
--   输出背景板:    img_console_output_bg
--   输出 ListView: list_console_output
--   输出行:        row_console_line  (重复性可接受,或加索引)
--   输入框:        input_console
--   执行按钮:      btn_console_exec
--   清空按钮:      btn_console_clear
-- ============================================================================

-- ============ CONSOLE 插入段 =================================================
local _consoleOutputList, _consoleInput, _consoleExecBtn
local _consoleLineCount = 0

do
    local parent  = _panelContent
    local parentW = parent.Size.x
    local parentH = parent.Size.y

    local INPUT_AREA_H    = 80
    local INPUT_AREA_GAP  = 12
    local OUTPUT_AREA_H   = parentH - INPUT_AREA_H - INPUT_AREA_GAP
    local outputY         = INPUT_AREA_H + INPUT_AREA_GAP + OUTPUT_AREA_H / 2

    -- ============ 输出区(顶部) ============
    -- ListView 无 Color 属性,先叠一层深色背景板(EUIImage),ListView 透明覆盖其上
    local _outputBg = _world:CreateUnit("EUIImage", {
        Parent       = parent,
        Image        = "official://image/11017",
        Color        = STYLE.INPUT_BG_COLOR or Color.New(30, 34, 42, 255),
        Position     = Vector2.New(parentW / 2, outputY),
        Size         = Vector2.New(parentW - 20, OUTPUT_AREA_H),
        Name         = "img_console_output_bg",
        TouchEnabled = false,
    })

    _consoleOutputList = _world:CreateUnit("EUIListView", {
        Parent              = parent,
        Position            = Vector2.New(parentW / 2, outputY),
        Size                = Vector2.New(parentW - 20, OUTPUT_AREA_H),
        ScrollDirection     = 1,
        ListviewGravity     = 0,    -- 左对齐
        ItemsMargin         = 6,
        BounceEnabled       = true,
        ClippingEnabled     = true,
        BackgroundImage     = "official://image/11017",   -- ⚠️ 必设(透明)
        BackgroundOpacity   = 0,
        Name                = "list_console_output",
        TouchEnabled        = true,
        SwallowTouchEnabled = true,
    })

    -- ============ 输入区(底部) ============
    local INPUT_W  = parentW - 40 - (STYLE.EXEC_BTN_W or 140) - 20 - 80 - 10  -- 预留清空按钮 80 + 间隔 10
    local CLEAR_W  = 80
    local EXEC_W   = STYLE.EXEC_BTN_W or 140
    local EXEC_H   = STYLE.EXEC_BTN_H or 60
    local inputY   = INPUT_AREA_H / 2

    -- 输入框背景板
    local _inputBg = _world:CreateUnit("EUIImage", {
        Parent       = parent,
        Image        = "official://image/11017",
        Color        = STYLE.INPUT_BG_COLOR or Color.New(30, 34, 42, 255),
        Position     = Vector2.New(20 + INPUT_W / 2, inputY),
        Size         = Vector2.New(INPUT_W, INPUT_AREA_H - 16),
        Name         = "img_console_input_bg",
        TouchEnabled = false,
    })

    -- 输入框(World:CreateUnit,无快捷方法)
    _consoleInput = _world:CreateUnit("EUIInputField", {
        Parent                  = parent,
        Position                = Vector2.New(20 + INPUT_W / 2, inputY),
        Size                    = Vector2.New(INPUT_W - 20, INPUT_AREA_H - 24),
        Text                    = "",
        PlaceHolderText         = "> 输入指令 key 后点击执行…",
        PlaceHolderTextColor    = STYLE.HINT_COLOR,
        TextColor               = STYLE.ITEM_LABEL_COLOR,
        FontSize                = STYLE.FONT_LABEL or 24,
        TextHorizontalAlignment = 0,
        TextVerticalAlignment   = 1,
        Name                    = "input_console",
    })

    -- 辅助函数:追加一行输出(⚠️ 必须先声明,后续按钮闭包引用)
    local function _appendLine(text)
        _consoleLineCount = _consoleLineCount + 1
        local row = _world:CreateUnit("EUITextLabel", {
            Parent                  = _consoleOutputList,
            Text                    = tostring(text or ""),
            Position                = Vector2.New(0, 0),     -- ListView 自动排列
            Size                    = Vector2.New(parentW - 60, 32),
            FontSize                = STYLE.FONT_LABEL or 24,
            TextColor               = STYLE.ITEM_LABEL_COLOR,
            TextHorizontalAlignment = 0,
            TextVerticalAlignment   = 1,
            Name                    = "row_console_line",
            TouchEnabled            = false,
        })
        return row
    end

    -- 清空按钮
    local clearX = 20 + INPUT_W + 10 + CLEAR_W / 2
    local _btnClear = _createActionBtn(parent,
        Vector2.New(clearX, inputY),
        Vector2.New(CLEAR_W, EXEC_H),
        "清空",
        function()
            -- 移除所有输出行
            local children = _consoleOutputList:GetChildren()
            for _, child in ipairs(children) do
                child:RemoveFromParent()
            end
            _consoleLineCount = 0
        end,
        { name = "btn_console_clear" }
    )

    -- 执行按钮(最右)
    local execX = parentW - 20 - EXEC_W / 2
    _consoleExecBtn = _createActionBtn(parent,
        Vector2.New(execX, inputY),
        Vector2.New(EXEC_W, EXEC_H),
        "执行",
        function(player)
            local cmdKey = _consoleInput.Text
            if cmdKey == nil or cmdKey == "" then return end
            _appendLine("> " .. cmdKey)
            _onCommand(cmdKey, player)
            _consoleInput.Text = ""
        end,
        { name = "btn_console_exec" }
    )

    -- 挂载到 GmPanel 供业务方追加日志
    function GmPanel.AppendConsoleLine(text)
        _appendLine(text)
    end

    function GmPanel.ClearConsole()
        local children = _consoleOutputList:GetChildren()
        for _, child in ipairs(children) do child:RemoveFromParent() end
        _consoleLineCount = 0
    end
end

-- 挂载输入 API(与 input-row 相同接口)
function GmPanel.GetInputText()
    if _consoleInput then return _consoleInput.Text end
    return ""
end

function GmPanel.SetInputText(text)
    if _consoleInput then _consoleInput.Text = tostring(text or "") end
end
-- ============ CONSOLE 插入段 END =============================================
