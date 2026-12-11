-- Source: eggy-se-ui-dev/references/game/SKILL.md and its public references.
-- Basis: api-rich-text-label.md (native syntax, lifecycle, scaling; extended recipes
-- are applied only after that documentation has been read). No private engine API.
local Cases = require("client.RichTextCases")
local M = {}

-- Translated from client/rich-text-demo-mock.html, menu edition, 2026-10-26.
local STYLE = {
    PANEL = {247,249,253,255}, CARD = {255,255,255,255}, PREVIEW = {35,48,71,255},
    SELECTED = {228,239,251,255}, CODE = {237,242,248,255}, BOUNDARY = {255,243,220,255},
    TITLE = {38,51,74,255}, TEXT = {68,82,106,255}, MUTED = {102,116,139,255},
    LIGHT = {240,244,255,255}, ACCENT = {50,134,216,255}, WARNING = {147,102,29,255},
    WHITE = {255,255,255,255},
}
local BASE = {
    Font = "YUANTI_REGULAR", FontSize = 30, TextColor = {240,244,255,255},
    AutoSizeEnabled = false, OutlineEnabled = false, ShadowEnabled = false,
    ItalicEnabled = false, ArrangeMode = "AutoWrap", LineSpacing = 4, TextSpacing = 0,
    TextHorizontalAlignment = "Left", TextVerticalAlignment = "Center", Opacity = 1,
    EnableMaxWidth=false, EnableMaxHeight=true, OverflowPolicy="Culling",
    MinFontSize=18, ShrinkFontSizeStep=2, AutoScrollSpeed=50, AutoScrollProgress=80,
    OutlineColor={0,0,0,255}, OutlineWidth=1, OutlineOpacity=1,
    ShadowColor={0,0,0,255}, ShadowOffset={1,1},
}
local state, world, layout, nodes

local function copy(value)
    if type(value) ~= "table" then return value end
    local result = {}
    for key, item in pairs(value) do result[key] = copy(item) end
    return result
end

local function merge(base, patch)
    local result = copy(base)
    for key, value in pairs(patch or {}) do result[key] = copy(value) end
    return result
end

local function color(value)
    return Color.New(value[1], value[2], value[3], value[4] or 255)
end

local function create(kind, descriptor, scope)
    local node = world:CreateUnit(kind, descriptor)
    assert(node, "RichTextDemo could not create " .. tostring(descriptor.Name))
    if scope then scope[#scope + 1] = node end
    return node
end

local function label(parent, name, text, x, y, width, height, fontSize, rgb, centered, scope, top)
    return create("EUITextLabel", {
        Parent = parent, Name = name, Text = text,
        Position = Vector2.New(x,y), Size = Vector2.New(width,height),
        Font = Enums.TextFontType.YUANTI_REGULAR, FontSize = fontSize,
        TextColor = color(rgb or STYLE.TEXT), OutlineEnabled = false, ShadowEnabled = false,
        TextHorizontalAlignment = centered and Enums.EUITextHorizontalAlignment.Center or Enums.EUITextHorizontalAlignment.Left,
        TextVerticalAlignment = top and Enums.EUITextVerticalAlignment.Top or Enums.EUITextVerticalAlignment.Center,
        TouchEnabled = false,
    }, scope)
end

local function image(parent, name, x, y, width, height, rgb, scope)
    return create("EUIImage", {
        Parent = parent, Name = name, Position = Vector2.New(x,y), Size = Vector2.New(width,height),
        Image = "official://image/11017", StretchArea = Vector4.New(6,6,6,6),
        Color = color(rgb), TouchEnabled = false,
    }, scope)
end

local function container(parent, name, x, y, width, height, visible, scope)
    return create("EUILayout", {
        Parent = parent, Name = name, Position = Vector2.New(x,y), Size = Vector2.New(width,height),
        Visible = visible ~= false, TouchEnabled = false,
    }, scope)
end

local function chooseLayout(resolution)
    local compact = resolution.x / resolution.y < 1.4
    local width = compact and 1080 or 1680
    local menuWidth = compact and 216 or 264
    local contentWidth = width - 72 - menuWidth - 28
    local sampleWidth = compact and contentWidth or (contentWidth - 20) / 2
    return {
        compact = compact, width = width, height = 1100, menuWidth = menuWidth,
        contentLeft = 36 + menuWidth + 28, contentWidth = contentWidth, sampleWidth = sampleWidth,
        sourceWrapCells = compact and 54 or 46, sourceFontSize = compact and 25 or 24,
        scale = math.min((resolution.x - 48) / width, (resolution.y - 48) / 1100),
    }
end

local function colorButton(parent, name, x, y, width, height, callback)
    -- Documented EUIImage color-button pattern; text children never intercept touches.
    local node = image(parent,name,x,y,width,height,STYLE.CARD)
    node.TouchEnabled = true
    node.SwallowTouchEnabled = true
    node.OnClicked:Connect(function() if state then callback() end end)
    return node
end

local function actionButton(parent, name, title, x, width, primary, callback)
    -- approximation: HTML flat blocks map to official gold/blue button presets.
    -- Default center Anchor is retained for reliable hit testing.
    local asset = primary and "official://image/10066" or "official://image/10067"
    local button = create("EUIButton", {
        Parent = parent, Name = name, Position = Vector2.New(x,76), Size = Vector2.New(width,80),
        NormalImage = asset, PressImage = asset, DisableImage = asset,
        ButtonText = title, ButtonTextFont = Enums.TextFontType.YUANTI_REGULAR,
        ButtonTextFontSize = 27, ButtonTextColor = color(STYLE.WHITE),
        TouchEnabled = false, SwallowTouchEnabled = true,
    })
    button.OnClicked:Connect(function()
        if state and state.viewMode == "detail" then callback() end
    end)
    return button
end

local function findCategory(id)
    for index, category in ipairs(state.categories) do
        if category.id == id then return category,index end
    end
end

local function findCase(id)
    for _, category in ipairs(state.categories) do
        for index, case in ipairs(category.cases) do
            if case.id == id then return case,category,index end
        end
    end
end

local function wrapLines(text, width)
    local result = {}
    for line in (text .. "\n"):gmatch("(.-)\n") do result[#result + 1] = Cases.FormatSource(line,width) end
    return table.concat(result,"\n")
end

local function previewGeometry(count)
    if not layout.compact then return {sourceHeight=440,top=844,height=440,observationTop=384,observationHeight=124,buttonY=76,status=true} end
    if count>1 then return {sourceHeight=264,top=572,height=372,observationTop=192,observationHeight=80,buttonY=56,status=false} end
    return {sourceHeight=260,top=564,height=300,observationTop=244,observationHeight=84,buttonY=76,status=true}
end

local function valueText(value)
    if type(value)=="table" then
        local parts={}
        for _,item in ipairs(value) do parts[#parts+1]=tostring(item) end
        return "(" .. table.concat(parts,",") .. ")"
    end
    return tostring(value)
end

local function caseSource(resolved)
    local wrapWidth=resolved.sourceWrapCells or layout.sourceWrapCells
    if resolved.code then return wrapLines(resolved.code,layout.sourceWrapCells) end
    local parts={Cases.FormatSource(resolved.text or "",wrapWidth)}
    if #resolved.variants>1 then
        local sizes={}
        for _,v in ipairs(resolved.variants) do sizes[#sizes+1]=v.id .. "=" .. v.width .. "x" .. v.height end
        parts[#parts+1]="Size " .. table.concat(sizes,"; ")
    end
    if resolved.sourceNote then parts[#parts+1]=Cases.FormatSource(resolved.sourceNote,wrapWidth) end
    local settings={}
    for _,key in ipairs(resolved.sourceKeys or {}) do
        local a=resolved.variants[1] and resolved.variants[1].properties[key]
        local b=resolved.variants[2] and resolved.variants[2].properties[key]
        if a~=nil then
            local same=valueText(a)==valueText(b)
            settings[#settings+1]=key .. "=" .. ((b==nil or same) and valueText(a) or ("A:" .. valueText(a) .. "/B:" .. valueText(b)))
        end
    end
    if #settings>0 then parts[#parts+1]=Cases.FormatSource(table.concat(settings,"; "),wrapWidth) end
    return table.concat(parts,"\n")
end

local function resolveCase(case, category)
    local runtime = state.runtime[case.id] or {actionIndex = 0}
    local resolved = copy(case)
    local action = case.action
    if action and action.states and runtime.actionIndex > 0 then
        local patch = action.states[runtime.actionIndex]
        if patch then resolved = merge(resolved,patch) end
    end
    if runtime.text ~= nil then resolved.text = runtime.text end
    resolved.categoryId = category.id
    resolved.support = resolved.support or "demo"
    resolved.actionIndex = runtime.actionIndex
    resolved.modified = runtime.text ~= nil or runtime.actionIndex ~= 0
    local defaultGeometry=previewGeometry(1)
    local defaultHeight=defaultGeometry.height-76
    local defaultWidth=layout.sampleWidth-88
    local defaultBounds={WrapWidth=defaultWidth,WrapMinHeight=defaultHeight,WrapMaxHeight=defaultHeight,SingleLineMinWidth=defaultWidth,SingleLineMaxWidth=defaultWidth}
    resolved.properties=merge(merge(BASE,defaultBounds),resolved.properties)
    local variants = resolved.variants or {{id = "A", title = "原生效果", text = resolved.text, properties = {}}}
    resolved.variants = {}
    if resolved.support ~= "boundary" or resolved.renderBoundarySample then
        for index, variant in ipairs(variants) do
            local item = copy(variant)
            item.id = item.id or (index == 1 and "A" or "B")
            item.text = runtime.text ~= nil and runtime.text or (item.text or resolved.text or "")
            local geometry=previewGeometry(#variants)
            local slotHeight=(geometry.height-76-(#variants-1)*16)/#variants
            local captionHeight=#variants>1 and 24 or 0
            item.width=item.width or resolved.previewWidth or (layout.sampleWidth-88)
            item.height=item.height or resolved.previewHeight or (slotHeight-captionHeight)
            local bounds={WrapWidth=item.width,WrapMinHeight=item.height,WrapMaxHeight=item.height,SingleLineMinWidth=item.width,SingleLineMaxWidth=item.width}
            item.properties=merge(merge(resolved.properties,bounds),item.properties)
            item.nodeName = "rtxt_RichTextPreview_" .. item.id
            resolved.variants[#resolved.variants + 1] = item
        end
    end
    resolved.actionKind=resolved.support=="boundary" and "boundary" or (case.action and "cycle" or "text_toggle")
    resolved.actionStateCount=resolved.actionKind=="boundary" and 0 or (case.action and #case.action.states or 2)
    resolved.actionEnabled=true
    resolved.sourceWrapCells=layout.compact and #resolved.variants>1 and 64 or layout.sourceWrapCells
    resolved.sourceFontSize=layout.compact and #resolved.variants>1 and 22 or layout.sourceFontSize
    resolved.source=caseSource(resolved)
    local _,newlines=resolved.source:gsub("\n","")
    resolved.sourceLineCount=newlines+1
    return resolved
end

local function refreshMenu()
    for _, category in ipairs(state.categories) do
        local selected = category.id == state.categoryId
        nodes.categoryButtons[category.id].Color = color(selected and STYLE.SELECTED or STYLE.CARD)
        nodes.categoryLabels[category.id].TextColor = color(selected and STYLE.ACCENT or STYLE.TITLE)
        nodes.categoryBars[category.id].Visible = selected
    end
end

local function refreshInteractivity()
    local catalogActive = state.viewMode == "catalog"
    for id, button in pairs(nodes.caseButtons) do
        button.TouchEnabled = catalogActive and nodes.caseCategories[id] == state.categoryId
    end
    local detailActive = state.viewMode == "detail"
    for _, button in ipairs({nodes.back, nodes.run, nodes.reset}) do
        button.TouchEnabled = detailActive
    end
end

local function retirePreview()
    if not nodes.previewRoot then return end
    nodes.previewRoot.Visible = false
    -- Destroy is deferred. Rename the old subtree immediately so public name lookup
    -- can never return a retiring preview while the replacement is already present.
    for index, node in ipairs(nodes.previewNodes) do
        node.Name = "retired_RichText_" .. state.renderRevision .. "_" .. index
        node.TouchEnabled = false
    end
    nodes.previewRoot:Destroy()
    nodes.previewRoot,nodes.previewNodes,nodes.previewRich=nil,{},{}
end

local function enumProperty(name, value)
    if name == "Font" then return Enums.TextFontType[value] end
    if name == "ArrangeMode" then return Enums.EUIArrangeMode[value] end
    if name == "OverflowPolicy" then return Enums.EUIOverflowPolicy[value] end
    if name == "TextHorizontalAlignment" then return Enums.EUITextHorizontalAlignment[value] end
    if name == "TextVerticalAlignment" then return Enums.EUITextVerticalAlignment[value] end
    if name == "TextColor" or name == "OutlineColor" or name == "ShadowColor" then return color(value) end
    if name == "ShadowOffset" then return Vector2.New(value[1],value[2]) end
    return value
end

local function makeRich(parent, variant, x, y, width, height, scope)
    local descriptor = {
        Parent = parent, Name = variant.nodeName, Text = variant.text,
        Position = Vector2.New(x,y), Size = Vector2.New(width,height), TouchEnabled = false,
    }
    for key, value in pairs(variant.properties) do descriptor[key] = enumProperty(key,value) end
    return create("EUIRichTextLabel",descriptor,scope)
end

local function renderDetail()
    retirePreview()
    state.renderRevision = state.renderRevision + 1
    local case, category = findCase(state.selectedCaseId)
    local resolved = resolveCase(case,category)
    refreshMenu()
    nodes.catalog.Visible = false
    nodes.detail.Visible = true
    refreshInteractivity()
    nodes.detailTitle.Text = case.title
    nodes.source.Text = resolved.source
    nodes.source.FontSize=resolved.sourceFontSize
    nodes.observation.Text = wrapLines(resolved.note or "观察修饰段及 #l 后默认样式；源码中的 [LF] 仅标记真实换行。",layout.compact and 59 or 102)
    nodes.run.ButtonText = (case.action and case.action.label) or (resolved.support == "boundary" and "查看能力边界" or "动态示例")
    nodes.status.Text = state.status or ""
    local geometry=previewGeometry(#resolved.variants)
    local w=layout.sampleWidth
    nodes.sourceBackground.Position=Vector2.New(w/2,844-geometry.sourceHeight/2)
    nodes.sourceBackground.Size=Vector2.New(w,geometry.sourceHeight)
    nodes.source.Position=Vector2.New(w/2,844-60-(geometry.sourceHeight-78)/2)
    nodes.source.Size=Vector2.New(w-44,geometry.sourceHeight-78)
    nodes.observationBackground.Position=Vector2.New(layout.contentWidth/2,geometry.observationTop-geometry.observationHeight/2)
    nodes.observationBackground.Size=Vector2.New(layout.contentWidth,geometry.observationHeight)
    nodes.observation.Position=nodes.observationBackground.Position
    nodes.observation.Size=Vector2.New(layout.contentWidth-44,geometry.observationHeight-4)
    nodes.observation.FontSize=22
    for _,button in ipairs({nodes.back,nodes.run,nodes.reset}) do button.Position=Vector2.New(button.Position.x,geometry.buttonY) end
    nodes.status.Visible=geometry.status
    local previewX=layout.compact and w/2 or w+20+w/2
    local top,height=geometry.top,geometry.height
    local scope = {}
    local root = container(nodes.detail,"panel_RichTextPreview",previewX,top-height/2,w,height,true,scope)
    nodes.previewRoot,nodes.previewNodes,nodes.previewRich=root,scope,{}
    image(root,"img_RichTextPreviewCard",w/2,height/2,w,height,STYLE.CARD,scope)
    label(root,"label_RichTextPreviewHeader","原生效果",w/2,height-28,w-44,28,22,STYLE.TEXT,false,scope)
    if resolved.support == "boundary" and not resolved.renderBoundarySample then
        image(root,"img_RichTextBoundary",w/2,(height-58)/2,w-44,height-74,STYLE.BOUNDARY,scope)
        label(root,"label_RichTextBoundary",wrapLines(resolved.boundaryText or resolved.note or "未公开的能力不创建伪实现。",layout.compact and 48 or 42),w/2,(height-58)/2,w-92,height-100,26,STYLE.WARNING,false,scope)
        return
    end
    local count = #resolved.variants
    local available = height-76
    local slotHeight = (available-(count-1)*16)/count
    for index, variant in ipairs(resolved.variants) do
        local slotTop = height-58-(index-1)*(slotHeight+16)
        local captionHeight = count > 1 and 24 or 0
        local richAreaHeight = slotHeight-captionHeight
        if count > 1 then
            label(root,"label_RichTextVariant_" .. variant.id,variant.id .. " · " .. (variant.title or "对照"),w/2,slotTop-12,w-44,24,20,STYLE.MUTED,false,scope)
        end
        local centerY = slotTop-captionHeight-richAreaHeight/2
        image(root,"img_RichTextPreview_" .. variant.id,w/2,centerY,w-44,richAreaHeight,variant.background or resolved.background or STYLE.PREVIEW,scope)
        local previewWidth,previewHeight=variant.width,variant.height
        assert(previewWidth<=w-44 and previewHeight<=richAreaHeight,"Preview exceeds its allocated area: " .. case.id)
        local clip=container(root,"clip_RichTextVariant_" .. variant.id,w/2,centerY,w-44,richAreaHeight,true,scope)
        clip.ClippingEnabled=true
        nodes.previewRich[variant.id]=makeRich(clip,variant,(w-44)/2,richAreaHeight/2,previewWidth,previewHeight,scope)
    end
end

local function buildCatalog(parent,category)
    local pane = container(parent,"panel_catalog_" .. category.id,layout.contentWidth/2,550,layout.contentWidth,1100,false)
    label(pane,"label_catalog_" .. category.id,category.title,layout.contentWidth/2,936,layout.contentWidth,44,34,STYLE.TITLE)
    local columns = layout.compact and 2 or 3
    local width = (layout.contentWidth-(columns-1)*20)/columns
    for index,case in ipairs(category.cases) do
        local c = case
        local col,row = (index-1)%columns,math.floor((index-1)/columns)
        local button = colorButton(pane,"btn_case_" .. case.id,width/2+col*(width+20),874-77-row*174,width,154,function()
            if state.viewMode == "catalog" and state.categoryId == category.id then M.SetCase(c.id) end
        end)
        button.TouchEnabled = false
        nodes.caseButtons[case.id] = button
        nodes.caseCategories[case.id] = category.id
        label(button,"label_case_number_" .. case.id,string.format("%02d",index),width/2,124,width-44,24,19,STYLE.ACCENT)
        label(button,"label_case_title_" .. case.id,wrapLines(case.menuTitle or case.title,layout.compact and 24 or 28),width/2,81,width-44,56,26,STYLE.TITLE)
    end
    if #category.cases == 0 then
        label(pane,"label_catalog_empty_" .. category.id,"案例将在公开文档补齐后加入。",layout.contentWidth/2,670,layout.contentWidth,60,26,STYLE.MUTED)
    end
    nodes.catalogs[category.id] = pane
end

local function buildDetail(parent)
    local w = layout.contentWidth
    local pane = container(parent,"panel_RichTextDetail",w/2,550,w,1100,false)
    nodes.detail = pane
    nodes.detailTitle = label(pane,"label_RichTextCaseTitle","",w/2,936,w,44,32,STYLE.TITLE)
    local sourceHeight = layout.compact and 260 or 440
    local sw = layout.sampleWidth
    nodes.sourceBackground=image(pane,"img_RichTextSource",sw/2,844-sourceHeight/2,sw,sourceHeight,STYLE.CARD)
    label(pane,"label_RichTextSourceHeader","源码 / 关键设置",sw/2,816,sw-44,28,22,STYLE.TEXT)
    nodes.source = label(pane,"label_RichTextSource","",sw/2,844-60-(sourceHeight-78)/2,sw-44,sourceHeight-78,layout.sourceFontSize,STYLE.TITLE,false,nil,true)
    local observationHeight = layout.compact and 84 or 124
    local observationTop = layout.compact and 244 or 384
    nodes.observationBackground=image(pane,"img_RichTextObservation",w/2,observationTop-observationHeight/2,w,observationHeight,STYLE.CODE)
    nodes.observation = label(pane,"label_RichTextObservation","",w/2,observationTop-observationHeight/2,w-44,observationHeight-20,23,STYLE.TEXT)
    nodes.status = label(pane,"label_RichTextActionStatus","",w/2,layout.compact and 139 or 226,w,26,19,STYLE.MUTED)
    local bw = (w-40)/3
    nodes.back = actionButton(pane,"btn_RichTextBack","返回目录",bw/2,bw,false,function() M.ShowCatalog() end)
    nodes.run = actionButton(pane,"btn_RichTextRun","动态示例",bw/2+bw+20,bw,true,function() M.RunCaseAction() end)
    nodes.reset = actionButton(pane,"btn_RichTextReset","重置",bw/2+2*(bw+20),bw,false,function() M.Reset() end)
end

function M.Init()
    if state then return M.GetState() end
    local player = game:GetService("Players").LocalPlayer
    assert(player and player.PlayerGui,"Call RichTextDemo.Init after LocalPlayer.PlayerGui is ready")
    local manager = player.PlayerGui.EuiManager
    local resolution = manager:GetDeviceResolution()
    world,layout = game:GetService("World"),chooseLayout(resolution)
    nodes = {catalogs={},categoryButtons={},categoryLabels={},categoryBars={},caseButtons={},caseCategories={},previewNodes={},previewRich={}}
    state = {categories=Cases.GetCategories(),categoryId="color_size",viewMode="catalog",runtime={},renderRevision=0}
    local ok,failure = pcall(function()
        nodes.root = create("EUIImage",{
            Parent=manager:GetRootNode(),Name="mask_RichTextDemo",Image="official://image/14588",
            Position=Vector2.New(resolution.x/2,resolution.y/2),Size=Vector2.New(resolution.x,resolution.y),
            TouchEnabled=true,SwallowTouchEnabled=true,LocalZOrder=10000,
        })
        local panel = container(nodes.root,"panel_RichTextDemo",resolution.x/2,resolution.y/2,layout.width,1100,true)
        panel.Scale = Vector2.New(layout.scale,layout.scale)
        image(panel,"img_RichTextBackground",layout.width/2,550,layout.width,1100,STYLE.PANEL)
        local inset = layout.compact and 260 or 0
        label(panel,"label_RichTextTitle","原生富文本手册",(layout.width+inset)/2,1045,layout.width-72-inset,56,44,STYLE.TITLE)
        local menu = container(panel,"panel_RichTextCategories",36+layout.menuWidth/2,550,layout.menuWidth,1100,true)
        label(menu,"label_RichTextMenuTitle","分类菜单",layout.menuWidth/2,936,layout.menuWidth,30,22,STYLE.MUTED)
        for index,category in ipairs(state.categories) do
            local c = category
            local button = colorButton(menu,"btn_category_" .. category.id,layout.menuWidth/2,854-(index-1)*100,layout.menuWidth,80,function() M.SelectCategory(c.id) end)
            nodes.categoryButtons[category.id] = button
            nodes.categoryBars[category.id] = image(button,"img_category_selected_" .. category.id,2.5,40,5,80,STYLE.ACCENT)
            nodes.categoryLabels[category.id] = label(button,"label_category_" .. category.id,category.title,layout.menuWidth/2-12,40,layout.menuWidth-56,40,26,STYLE.TITLE)
            label(button,"label_category_count_" .. category.id,tostring(#category.cases),layout.menuWidth-21,40,24,28,20,STYLE.MUTED,true)
        end
        local content = container(panel,"panel_RichTextContent",layout.contentLeft+layout.contentWidth/2,550,layout.contentWidth,1100,true)
        nodes.catalog = container(content,"panel_RichTextCatalog",layout.contentWidth/2,550,layout.contentWidth,1100,true)
        for _,category in ipairs(state.categories) do buildCatalog(nodes.catalog,category) end
        buildDetail(content)
        M.SelectCategory(state.categoryId)
    end)
    if not ok then M.Destroy();error(failure) end
    return M.GetState()
end

function M.SelectCategory(categoryId)
    if not state then return false,"Call Init first" end
    if not findCategory(categoryId) then return false,"Unknown categoryId: " .. tostring(categoryId) end
    retirePreview()
    state.categoryId,state.viewMode,state.selectedCaseId,state.status = categoryId,"catalog",nil,nil
    nodes.detail.Visible,nodes.catalog.Visible = false,true
    for id,pane in pairs(nodes.catalogs) do pane.Visible = id == categoryId end
    refreshInteractivity()
    refreshMenu()
    return true,M.GetState()
end

function M.ShowCatalog()
    if not state then return false,"Call Init first" end
    return M.SelectCategory(state.categoryId)
end

-- Select a case directly; optional text replaces only this case's native Text.
-- All overrides survive navigation; values are validated before state mutation.
function M.SetCase(caseId,text)
    if not state then return false,"Call Init first" end
    local case,category = findCase(caseId)
    if not case then return false,"Unknown caseId: " .. tostring(caseId) end
    if text ~= nil and type(text) ~= "string" then return false,"text must be a string or nil" end
    if text ~= nil and case.support == "boundary" then return false,"Boundary cases are read-only" end
    if text ~= nil then
        local runtime = state.runtime[caseId] or {actionIndex=0}
        runtime.text = text
        state.runtime[caseId] = runtime
    end
    local sameCase=state.viewMode=="detail" and state.selectedCaseId==caseId and nodes.previewRoot~=nil
    state.categoryId,state.selectedCaseId,state.viewMode,state.status=category.id,caseId,"detail",nil
    if sameCase and text~=nil then
        local resolved=resolveCase(case,category)
        for _,variant in ipairs(resolved.variants) do nodes.previewRich[variant.id].Text=variant.text end
        nodes.source.Text=resolved.source
        state.status="已对现有节点直接赋值 Text，节点身份保持不变。"
        nodes.status.Text=state.status
    elseif not sameCase then
        renderDetail()
    end
    return true,M.GetState()
end

function M.RunCaseAction()
    if not state then return false,"Call Init first" end
    if state.viewMode ~= "detail" then return false,"Select a case first" end
    local case = findCase(state.selectedCaseId)
    local runtime = state.runtime[case.id] or {actionIndex=0}
    if case.support == "boundary" then
        state.status = "能力边界：仅展示公开接入范围，不创建私有接口或伪实现。"
    elseif case.action and case.action.states and #case.action.states > 0 then
        runtime.actionIndex = runtime.actionIndex % #case.action.states + 1
        runtime.text = nil
        state.status = "已运行本例 · 状态 " .. runtime.actionIndex
    else
        runtime.actionIndex = runtime.actionIndex == 0 and 1 or 0
        runtime.text = runtime.actionIndex == 1 and "#f(c:ff7621|s:20)动态 Updated#l 默认" or nil
        state.status = runtime.actionIndex == 1 and "当前案例已动态赋值；其他案例保持不变。" or "当前案例已恢复初始文本。"
    end
    state.runtime[case.id]=runtime
    if case.support=="boundary" then
        nodes.status.Text=state.status
    elseif case.action then
        renderDetail()
    else
        local _,category=findCase(case.id)
        local resolved=resolveCase(case,category)
        for _,variant in ipairs(resolved.variants) do nodes.previewRich[variant.id].Text=variant.text end
        nodes.source.Text=resolved.source
        nodes.status.Text=state.status
    end
    return true,M.GetState()
end

-- Global reset retains the original API's global-restore semantics.
function M.Reset()
    if not state then return false,"Call Init first" end
    state.runtime = {}
    return M.SelectCategory("color_size")
end

function M.GetState()
    local snapshot = {initialized=state~=nil,viewMode="none",categoryCount=0,categories={},cases={},renderRevision=0}
    if not state then return snapshot end
    snapshot.viewMode,snapshot.categoryId,snapshot.selectedCaseId = state.viewMode,state.categoryId,state.selectedCaseId
    snapshot.categoryCount,snapshot.renderRevision = #state.categories,state.renderRevision
    snapshot.layoutMode,snapshot.scale = layout.compact and "compact" or "wide",layout.scale
    snapshot.sourceWrapCells,snapshot.baseFontSize = layout.sourceWrapCells,30
    snapshot.actionState = state.status or ""
    for _,category in ipairs(state.categories) do
        local summary = {id=category.id,title=category.title,caseCount=#category.cases,caseIds={}}
        for _,case in ipairs(category.cases) do
            summary.caseIds[#summary.caseIds+1] = case.id
            snapshot.cases[#snapshot.cases+1] = resolveCase(case,category)
        end
        snapshot.categories[#snapshot.categories+1] = summary
    end
    snapshot.caseCount = #snapshot.cases
    return copy(snapshot)
end

function M.Destroy()
    local root = nodes and nodes.root
    state,world,layout,nodes = nil,nil,nil,nil
    if root then
        root.Visible = false
        root.TouchEnabled = false
        root:Destroy()
    end
end

return M
