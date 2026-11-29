-- ============================================================================
-- snippet: module-shell
-- 用途  : GmPanel 模块外壳(骨架中的骨架,第一块积木,必须最先放入)
-- 适用  : 所有 GM 面板产物的顶层结构
--
-- 【API 约定】EUI 节点统一 World:CreateUnit 创建;图片属性用 "official://image/{ID}" URI;
--   向量/颜色用 Vector2.New/Color.New;规范源见 eggy-se-lua-coding-eui/references/
--
-- 【导出的私有变量名】(其他 snippet/skeleton 不得重名)
--   _world        World         节点创建入口(Init 内获取)
--   _root         EUINodeBase   屏幕根节点
--   _euiManager   EUIManager    UI 管理器
--   _resolution   Vector2       屏幕分辨率
--   _mask         EUIImage      全屏遮罩(半透)
--   _panel        EUIImage      面板容器
--   _panelContent EUILayout     面板内容区(header 下方、按钮底上方的可用区域)
--   _isShown      boolean       当前显隐状态(不走 Visible 属性,用本变量追踪)
--   _options      table         Init 传入的 options,供后续 snippet 引用
--   _handlers     table<key,fn> 由 binding snippet 追加
--   _fallback     fun(key,p)    由 binding snippet 追加
--
-- 【导出的工具函数】(其他 skeleton 一律通过它们创建节点/按钮)
--   _createActionBtn(parent, position, size, text, onClick, opts)
--       文字动作按钮(按 STYLE.BTN_MODE 分派 image 图按钮 / color 色块自造)
--       返回 { node, label, mode } —— node 为实际可点击节点
--   _createIconBtn(parent, position, size, spec, onClick, opts)
--       图标按钮(关闭/唤起;image 模式用图,color 模式用色块+符号)
--       返回 { node, mode }
--   _setBtnActive(btn, active)             Tab 激活态切换(两种模式通用)
--   _inferBtnTextColor(text, explicitType) 按钮文字色启发式(color 模式用)
--
-- 【位置协议】
--   _panel 居中于屏幕,尺寸 = STYLE.PANEL_W × STYLE.PANEL_H
--   header 高度固定 96,顶部 y = PANEL_H - 96/2 (= PANEL_H - 48)
--   content_y_start  = PANEL_H - 96 - 30(header 底 + 30 内边距)
--   content_y_bottom = 40(底部内边距)
--   content 区有效高度 = PANEL_H - 96 - 30 - 40 = PANEL_H - 166
--
-- 【拼装顺序】
--   ① 本文件 → ② header → ③ binding → ④ 形态 skeleton → ⑤ toggle-icon
--
-- ⚠️ 拼装前务必确认 STYLE 常量表已就位(从 styles/light.md 或 dark.md 注入)
-- ============================================================================

-- <<< GENERATED HEADER (拼装时直接沿用) >>>
local GmPanel = {}

-- STYLE 常量表(占位,拼装时替换为 styles/{light|dark}.md 中的完整表)
local STYLE = {
    -- {{STYLE_TABLE}}  ← 拼装时粘贴 styles 文件中的 STYLE 内容
}

-- COMMAND_GROUPS 配置表(占位,拼装时替换为玩家提供的指令)
-- 两种合法结构:
--   ① 分组型:  {{ group="玩家", commands={{key="heal",name="回血"},...} }, ...}
--   ② 平铺型(无分组):  { commands = {{key="heal",name="回血"}, ...} }
local COMMAND_GROUPS = {
    -- {{COMMAND_GROUPS_CONTENT}}
}

-- 私有变量声明(Init 前全部为 nil)
local _world, _root, _euiManager, _resolution
local _mask, _panel, _panelContent
local _isShown      = false
local _options      = {}
local _handlers     = {}   -- binding snippet 使用
local _fallback     = nil  -- binding snippet 使用

-- ============================================================================
-- 私有工具函数(供各 skeleton 调用;运行时 _world/_euiManager 已在 Init 中赋值)
-- ============================================================================

---@param text string
---@param explicitType string?  'pos'|'neg'|'toggle'|'normal'|nil
---@return Color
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

---@param parent EUINodeBase
---@param position Vector2 按钮中心点(相对 parent 左下角)
---@param size Vector2
---@param text string 按钮文字
---@param onClick fun(player)? 点击回调(可选)
---@param opts table?  { name=string?, btnType='pos'|'neg'|'toggle'|'normal'|nil, textColor=Color? }
---@return table { node=EUINodeBase, label=EUITextLabel|nil, mode='image'|'color' }
local function _createActionBtn(parent, position, size, text, onClick, opts)
    opts = opts or {}
    local w, h = size.x, size.y

    if STYLE.BTN_MODE == "color" then
        -- ⭐ 色块自造按钮(EUIImage 模式):纯色块 + 语义文字色,
        --   用于暗色面板(图按钮素材均为亮色系,暗色面板视觉违和)
        local bg = _world:CreateUnit("EUIImage", {
            Parent              = parent,
            Position            = position,
            Size                = size,
            Image               = "official://image/11017",
            Color               = STYLE.BTN_BG_COLOR,
            StretchArea         = STYLE.BTN_SA or Vector4.New(4, 4, 4, 4),
            Name                = opts.name,
            TouchEnabled        = true,
            SwallowTouchEnabled = true,
        })
        local label = _world:CreateUnit("EUITextLabel", {
            Parent                  = bg,
            Text                    = text,
            Position                = Vector2.New(w / 2, h / 2),
            Size                    = size,
            FontSize                = STYLE.FONT_BTN or 28,
            TextColor               = opts.textColor or _inferBtnTextColor(text, opts.btnType),
            TextHorizontalAlignment = 1,
            TextVerticalAlignment   = 1,
            TouchEnabled            = false,
        })
        if onClick then
            bg.OnClicked:Connect(function(player)
                onClick(player)
            end)
        end
        return { node = bg, label = label, mode = "color" }
    end

    -- image 模式:EUIButton 图按钮(按钮文字固定白色,见 style-guide 对比度规则)
    local btn = _world:CreateUnit("EUIButton", {
        Parent              = parent,
        Position            = position,
        Size                = size,
        NormalImage         = STYLE.MAIN_BTN_IMAGE,
        PressImage          = STYLE.MAIN_BTN_PRESS or STYLE.MAIN_BTN_IMAGE,
        ButtonText          = text,
        ButtonTextFontSize  = STYLE.FONT_BTN or 28,
        ButtonTextColor     = opts.textColor or STYLE.BTN_TEXT_COLOR,
        Name                = opts.name,
        TouchEnabled        = true,
    })
    if onClick then
        btn.OnClicked:Connect(function(player)
            onClick(player)
        end)
    end
    return { node = btn, label = nil, mode = "image" }
end

---@param parent EUINodeBase
---@param position Vector2
---@param size Vector2
---@param spec table  { image=string?, symbol=string? }  image=图按钮 URI;symbol=色块模式下的文字符号
---@param onClick fun(player)? 点击回调(可选)
---@param opts table?  { name=string?, symbolColor=Color?, bgColor=Color? }
---@return table { node=EUINodeBase, mode='image'|'color' }
local function _createIconBtn(parent, position, size, spec, onClick, opts)
    opts = opts or {}
    local w, h = size.x, size.y

    if STYLE.BTN_MODE == "color" then
        -- 色块 + 文字符号(如 "×" / "?"),与整体色块体系一致
        local bg = _world:CreateUnit("EUIImage", {
            Parent              = parent,
            Position            = position,
            Size                = size,
            Image               = "official://image/11017",
            Color               = opts.bgColor or STYLE.BTN_BG_COLOR,
            StretchArea         = STYLE.BTN_SA or Vector4.New(4, 4, 4, 4),
            Name                = opts.name,
            TouchEnabled        = true,
            SwallowTouchEnabled = true,
        })
        _world:CreateUnit("EUITextLabel", {
            Parent                  = bg,
            Text                    = spec.symbol or "?",
            Position                = Vector2.New(w / 2, h / 2),
            Size                    = size,
            FontSize                = STYLE.FONT_BTN or 28,
            TextColor               = opts.symbolColor or STYLE.ITEM_LABEL_COLOR,
            TextHorizontalAlignment = 1,
            TextVerticalAlignment   = 1,
            TouchEnabled            = false,
        })
        if onClick then
            bg.OnClicked:Connect(function(player)
                onClick(player)
            end)
        end
        return { node = bg, mode = "color" }
    end

    -- image 模式:EUIButton 图按钮
    local btn = _world:CreateUnit("EUIButton", {
        Parent       = parent,
        Position     = position,
        Size         = size,
        NormalImage  = spec.image,
        PressImage   = spec.image,
        Name         = opts.name,
        TouchEnabled = true,
    })
    if onClick then
        btn.OnClicked:Connect(function(player)
            onClick(player)
        end)
    end
    return { node = btn, mode = "image" }
end

---@param btn table  _createActionBtn 的返回值
---@param active boolean
local function _setBtnActive(btn, active)
    if btn.mode == "color" then
        btn.node.Color = active and (STYLE.TAB_BG_RISE_COLOR or STYLE.BTN_BG_COLOR)
                              or (STYLE.TAB_BG_DEEP_COLOR or STYLE.BTN_BG_COLOR)
        if btn.label then
            btn.label.TextColor = active and (STYLE.TAB_ACTIVE_COLOR or STYLE.ITEM_LABEL_COLOR)
                                      or (STYLE.TAB_INACTIVE_COLOR or STYLE.ITEM_LABEL_COLOR)
        end
    else
        btn.node.NormalImage = active and STYLE.TAB_BTN_ACTIVE or STYLE.TAB_BTN_IMAGE
        btn.node.PressImage  = btn.node.NormalImage
        btn.node.ButtonTextColor = active and (STYLE.TAB_ACTIVE_COLOR or STYLE.BTN_TEXT_COLOR)
                                      or (STYLE.TAB_INACTIVE_COLOR or STYLE.BTN_TEXT_COLOR)
    end
end

-- ============================================================================
-- 公开 API
-- ============================================================================

---@param options table?   { showToggleIcon: boolean = true }
function GmPanel.Init(options)
    _options = options or {}

    local localPlayer = game:GetService("Players").LocalPlayer
    _world      = game:GetService("World")
    _euiManager = localPlayer.PlayerGui.EuiManager  -- ⚠️ 大小写:EuiManager
    _root       = _euiManager:GetRootNode()
    _resolution = _euiManager:GetDeviceResolution()
    local sw, sh = _resolution.x, _resolution.y

    -- 全屏遮罩(统一用 14588 渐变半透,见 eui 审美规范执行原则 2)
    _mask = _world:CreateUnit("EUIImage", {
        Parent              = _root,
        Image               = STYLE.MASK_IMAGE,
        Opacity             = STYLE.MASK_OPACITY or 0.5,
        Position            = Vector2.New(sw / 2, sh / 2),
        Size                = Vector2.New(sw, sh),
        Name                = "mask_gm_bg",
        TouchEnabled        = true,
        SwallowTouchEnabled = true,
    })

    -- 面板容器(Dark 风格用 11017 色块叠深色,Light 风格用弹窗图,都是 EUIImage)
    _panel = _world:CreateUnit("EUIImage", {
        Parent              = _mask,
        Image               = STYLE.PANEL_IMAGE,
        Color               = STYLE.PANEL_COLOR,  -- Light 风格此字段可为 nil
        StretchArea         = STYLE.PANEL_SA,
        Position            = Vector2.New(sw / 2, sh / 2),
        Size                = Vector2.New(STYLE.PANEL_W, STYLE.PANEL_H),
        Name                = "panel_gm",
        TouchEnabled        = true,
        SwallowTouchEnabled = true,
    })

    -- content 容器(header 下方的可用区域,后续 skeleton 向其添加子节点)
    local contentH = STYLE.PANEL_H - 96 - 30 - 40  -- header 96 + 顶内边距 30 + 底内边距 40
    _panelContent = _world:CreateUnit("EUILayout", {
        Parent      = _panel,
        Position    = Vector2.New(STYLE.PANEL_W / 2, 40 + contentH / 2),  -- 底内边距 40 起
        Size        = Vector2.New(STYLE.PANEL_W - 60, contentH),           -- 左右各 30 内边距
        Name        = "panel_gm_content",
        TouchEnabled = false,
    })

    -- {{HEADER_INSERT}}        ← header.lua.tpl 内容插入此处
    -- {{SKELETON_INSERT}}      ← skeleton 内容插入此处(Grid/List/Tab/Input/Console)
    -- {{TOGGLE_ICON_INSERT}}   ← toggle-icon.lua.tpl 内容插入此处(在 _mask 之外,挂 _root)

    -- 默认隐藏
    _mask.Visible = false
    _isShown = false
end

function GmPanel.Destroy()
    if _mask then _mask:Destroy(); _mask = nil end
    -- toggle-icon 不在 mask 下,独立销毁
    -- {{TOGGLE_ICON_DESTROY}}  ← toggle-icon.lua.tpl 的清理代码
    _panel        = nil
    _panelContent = nil
    _handlers     = {}
    _fallback     = nil
    _isShown      = false
end

function GmPanel.Show()
    if _mask then _mask.Visible = true end
    _isShown = true
end

function GmPanel.Hide()
    if _mask then _mask.Visible = false end
    _isShown = false
end

function GmPanel.Toggle()
    if _isShown then GmPanel.Hide() else GmPanel.Show() end
end

---@return boolean
function GmPanel.IsShown()
    return _isShown == true
end

-- {{BINDING_INSERT}}    ← binding.lua.tpl 的 BindCommand/SetFallback/AddCommand 插入此处
-- {{INPUT_API_INSERT}}  ← 如使用 Input/Console 形态,GetInputText/SetInputText 插入此处

return GmPanel
