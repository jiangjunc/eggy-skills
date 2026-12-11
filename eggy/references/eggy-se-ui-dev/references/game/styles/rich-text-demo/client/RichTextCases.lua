-- Canonical case data. No engine calls, UI creation or event binding on require.
local M = {}
local pages = {
    { title = "颜色与字号", cases = {
        { id = "reference_color", title = "截图例 1 · c 设置文字颜色", text = "#f(c:00ff00)文字#l 默认颜色" },
        { id = "reference_color_size", title = "截图例 2 · 用 | 组合 c 与 s", text = "#f(c:00ff00|s:20)内容#l 默认样式" },
        { id = "size_only", title = "s · 20 号字与节点默认字号对照", text = "默认 #f(s:20)小号 Small#l 默认" },
        { id = "restore_default", title = "#l · 恢复默认颜色与字号", text = "#f(c:ff7621|s:20)橙色 Orange#l 恢复 Default" },
        { id = "baseline", title = "基线 · 中英文混排，无修饰符", text = "默认样式 Default · 中文与 English" },
    } },
    { title = "文字装饰", cases = {
        { id = "outline", title = "o / O · 描边颜色与粗细", text = "#f(o:ff7621|O:1)橙色描边 Outline#l 默认" },
        { id = "glow", title = "g / G · 发光颜色与大小", text = "#f(g:00aaff|G:0.5)蓝色发光 Glow#l 默认" },
        { id = "shadow", title = "y / Y · 投影颜色与偏移", text = "#f(y:ff7621|Y:2,-2)橙色投影 Shadow#l 默认" },
        { id = "strike", title = "h · 中划线颜色", text = "#f(h:ff7621)中划线 Strike#l 默认" },
        { id = "underline", title = "u · 下划线颜色", text = "#f(u:00aaff)下划线 Underline#l 默认" },
    } },
    { title = "组合与换行", cases = {
        { id = "combined", title = "| · 同一片段组合多个修饰词", text = "普通 #f(c:00ff00|s:20|u:00ff00)绿色小字 Green#l 默认" },
        { id = "adjacent", title = "连续片段 · 各段完整声明样式", text = "#f(c:ff7621)橙色 Orange#l#f(c:00aaff|s:20)蓝色 Blue#l 默认" },
        { id = "newline", title = "LF · Lua 字符串中的真实换行", text = "第一行 Line 1\n第二行 Line 2" },
        { id = "paragraph", title = "#r · 原生段落分隔", text = "第一段 Paragraph 1#r第二段 Paragraph 2" },
        { id = "mixed_breaks", title = "#l + LF + #r · 恢复后换行换段", text = "#f(c:00ff00)绿色 Green#l\n默认新行 Default#r默认新段 Paragraph" },
    } },
}

-- Independently authored from api-rich-text-label.md: native extensions,
-- component layout/style recipes, public boundaries, and lifecycle guidance.
-- This table is the only runtime case source. No engine calls on require.
local categories = {
    {id="color_size",title="颜色字号",cases=pages[1].cases},
    {id="decoration",title="文字装饰",cases=pages[2].cases},
    {id="composition",title="组合换行",cases=pages[3].cases},
    {id="long_text",title="长文本",cases={}},
    {id="layout",title="排版",cases={}},
    {id="font_style",title="字体与默认",cases={}},
    {id="inline_image",title="图文混排",cases={}},
}
local function copy(value)
    if type(value) ~= "table" then return value end
    local result = {}
    for key,item in pairs(value) do result[key] = copy(item) end
    return result
end
local function variant(id,title,properties,text,width,height,background)
    return {id=id,title=title,properties=properties or {},text=text,width=width or 360,height=height or 112,background=background}
end
local function add(group,id,title,hint,text,variants,note,options)
    local item = {id=id,title=title,menuTitle=title,hint=hint,text=text,variants=variants,note=note,support="demo",properties={}}
    for key,value in pairs(options or {}) do item[key] = value end
    categories[group].cases[#categories[group].cases+1] = item
    return item
end
local function cycle(item,label,states)
    item.action = {label=label,states=states}
    return item
end
local function props(base,patch)
    local result=copy(base)
    for key,value in pairs(patch or {}) do result[key]=copy(value) end
    return result
end
local originalTitles = {
    reference_color="文字颜色",reference_color_size="颜色与字号",size_only="只改变字号",restore_default="恢复默认样式",baseline="中英文基线",
    outline="描边颜色与粗细",glow="发光颜色与大小",shadow="投影颜色与偏移",strike="中划线",underline="下划线",
    combined="同一片段组合",adjacent="连续独立片段",newline="真实换行",paragraph="原生段落分隔",mixed_breaks="恢复后换行换段",
}
for _,category in ipairs(categories) do
    for _,item in ipairs(category.cases) do
        item.menuTitle=originalTitles[item.id]
        item.hint=item.title:match("^(.-) ·") or "默认样式对照"
        item.support="demo"
        item.properties={}
        item.note="修饰段与默认文字在同一原生节点；#l 后恢复节点默认样式。"
    end
end
categories[3].cases[3].note="[LF] 仅为源码区的换行标记；真实 Text 包含 Lua 换行字符。"
categories[3].cases[4].note="#r 使用原生段落布局，不能假定与普通换行的间距相同。"
categories[3].cases[5].note="三行应完整可见；绿色只作用于第一段，后两行恢复默认样式。"

local presetA="#f(c:R)红#l  #f(c:G)绿#l  #f(c:B)蓝#l  #f(c:Y)黄#l  #f(c:W)白#l"
local presetB="#f(c:K)黑#l  #f(c:U)紫#l  #f(c:O)橙#l  #f(c:P)粉#l  #f(c:D)金#l"
local grey={132,140,152,255}
add(1,"preset_colors","十种预设颜色","R/G/B/Y/W · K/U/O/P/D",presetA .. "\n" .. presetB,
    {variant("A","R / G / B / Y / W",{},presetA,600,80,grey),variant("B","K / U / O / P / D",{},presetB,600,80,grey)},
    "中灰背景同时区分黑白；预设名称不代表固定 RGB，精确色值以目标版本为准。")
add(1,"color_shortcuts","快捷颜色写法","#R 与 #c 六位色","默认 #R红色#l 恢复默认 / #c00ff00绿色#l 恢复默认",nil,
    "#R 是颜色快捷标记，#r 是换段；#c 后直接跟六位色码。")

local long="这是一段超过展示宽度的文字 Long text for overflow comparison"
local wrap="按宽度自动折行。这段文字需要占据多行，用来比较固定高度下的裁剪、省略和滚动。Auto wrap keeps the same width."
local shrink="这段文字需要缩小字号才能完整显示。Auto size fits this text."
local single={ArrangeMode="SingleLine",EnableMaxWidth=true,EnableMaxHeight=false,AutoSizeEnabled=false}
local wrapped={ArrangeMode="AutoWrap",EnableMaxWidth=false,EnableMaxHeight=true,AutoSizeEnabled=false}
local function singlePair(policyA,policyB)
    return {variant("A",policyA,props(single,{OverflowPolicy=policyA}),nil,360,56),variant("B",policyB,props(single,{OverflowPolicy=policyB}),nil,360,56)}
end
local function wrapPair(property,valueA,valueB,text)
    return {variant("A",property .. "=" .. tostring(valueA),props(wrapped,{[property]=valueA}),text),variant("B",property .. "=" .. tostring(valueB),props(wrapped,{[property]=valueB}),text)}
end
add(4,"auto_shrink","自动缩小字号","固定字号 / 自动缩小",shrink,
    {variant("A","AutoSizeEnabled=false",props(wrapped,{FontSize=40,AutoSizeEnabled=false})),variant("B","AutoSizeEnabled=true",props(wrapped,{FontSize=40,AutoSizeEnabled=true,MinFontSize=18,ShrinkFontSizeStep=2}))},
    "同文同宽高，只打开缩字。FontSize 回读仍为配置值，真实字形须看效果。",{sourceKeys={"AutoSizeEnabled","FontSize","MinFontSize","ShrinkFontSizeStep"}})
add(4,"minimum_font","最小字号下限","MinFontSize 18 / 28",shrink .. " Extra text.",
    {variant("A","MinFontSize=18",props(wrapped,{FontSize=40,AutoSizeEnabled=true,MinFontSize=18})),variant("B","MinFontSize=28",props(wrapped,{FontSize=40,AutoSizeEnabled=true,MinFontSize=28}))},
    "两例都开缩字；最小字号更大时，长文仍可能被裁剪。",{sourceKeys={"AutoSizeEnabled","FontSize","MinFontSize","ShrinkFontSizeStep"}})
add(4,"culling","单行裁剪","限宽 / 关闭限宽",long,
    {variant("A","限宽 360 · Culling",props(single,{OverflowPolicy="Culling"}),nil,360,56),variant("B","关闭限宽",props(single,{EnableMaxWidth=false,OverflowPolicy="Culling"}),nil,360,56)},
    "A 有意裁剪超宽内容；B 关闭原生限宽作对照，外层展示区仍会限制可见区域。",{sourceKeys={"ArrangeMode","EnableMaxWidth","EnableMaxHeight","OverflowPolicy"}})
add(4,"ellipsis","单行省略","Culling / Ellipsis",long,singlePair("Culling","Ellipsis"),
    "两例同文同宽、关闭缩字，比较末尾裁剪与省略。",{sourceKeys={"ArrangeMode","EnableMaxWidth","EnableMaxHeight","OverflowPolicy"}})
local scrollSlow=props(single,{OverflowPolicy="AutoScroll",AutoScrollSpeed=30,AutoScrollProgress=80})
local scrollFast=props(single,{OverflowPolicy="AutoScroll",AutoScrollSpeed=80,AutoScrollProgress=80})
local speed=add(4,"marquee_speed","横向跑马灯速度","AutoScrollSpeed 30 / 80",long,
    {variant("A","速度 30",scrollSlow,nil,360,56),variant("B","速度 80",scrollFast,nil,360,56)},
    "需要两个时间点截图；文字确实超宽才会滚动，不能只用属性回读证明运动。",{sourceKeys={"ArrangeMode","OverflowPolicy","AutoScrollSpeed","AutoScrollProgress"}})
cycle(speed,"交换滚动速度",{{variants={variant("A","速度 80",scrollFast,nil,360,56),variant("B","速度 30",scrollSlow,nil,360,56)}},{variants=copy(speed.variants)}})
local gap=add(4,"marquee_gap","AutoScrollProgress 参数探针","20 / 120 · 未见差异",long,
    {variant("A","Progress=20",props(scrollSlow,{AutoScrollSpeed=50,AutoScrollProgress=20}),nil,360,56),variant("B","Progress=120",props(scrollSlow,{AutoScrollSpeed=50,AutoScrollProgress=120}),nil,360,56)},
    "本地 0–40 秒跨两轮截图，20/120 未见位置差异；不作为循环间距推荐。",{sourceKeys={"ArrangeMode","OverflowPolicy","AutoScrollSpeed","AutoScrollProgress"}})
gap.menuTitle="滚动参数探针"
cycle(gap,"交换参数值",{{variants={copy(gap.variants[2]),copy(gap.variants[1])}},{variants=copy(gap.variants)}})
gap.action.states[1].variants[1].id="A";gap.action.states[1].variants[2].id="B"
add(4,"vertical_scroll","换行限高滚动","固定区域 / AutoScroll",wrap,
    {variant("A","AutoWrap · Culling",props(wrapped,{OverflowPolicy="Culling"})),variant("B","AutoWrap · AutoScroll",props(wrapped,{OverflowPolicy="AutoScroll",AutoScrollSpeed=40,AutoScrollProgress=80}))},
    "B 在限高区域中滚动；它与 SingleLine 横向跑马灯是不同排版模式。",{sourceKeys={"ArrangeMode","EnableMaxHeight","OverflowPolicy","AutoScrollSpeed"}})

add(5,"wrap_width","按宽度自动折行","WrapWidth 240 / 480","宽度改变换行位置。Width changes the wrapping position.",
    {variant("A","宽 240",wrapped,nil,240,112),variant("B","宽 480",wrapped,nil,480,112)},
    "两例高度相同，Size.x 与 WrapWidth 一起配置；不靠单行属性控制折行。",{sourceKeys={"ArrangeMode","WrapWidth","EnableMaxWidth","EnableMaxHeight"}})
add(5,"single_line","单行与自动换行","SingleLine / AutoWrap","单行模式与自动换行模式对照 Single line versus auto wrap",
    {variant("A","SingleLine",single,nil,360,112),variant("B","AutoWrap",wrapped,nil,360,112)},
    "同文同宽高；A 按宽度约束，B 按换行后的高度约束。",{sourceKeys={"ArrangeMode","EnableMaxWidth","EnableMaxHeight"}})
add(5,"height_limit","换行高度约束","WrapMaxHeight 56 / 112",wrap,
    {variant("A","高度 56",wrapped,nil,360,56),variant("B","高度 112",wrapped,nil,360,112)},
    "同宽同文，比较固定高度边界；切换时创建新节点，不动态写 Size 覆盖约束。",{sourceKeys={"ArrangeMode","WrapMinHeight","WrapMaxHeight","EnableMaxHeight"}})
add(5,"line_spacing","行间距","LineSpacing 0 / 12","第一行 Spacing\n第二行 Spacing",wrapPair("LineSpacing",0,12),
    "只改变行距；普通换行与原生 #r 段落仍是不同语义。",{sourceKeys={"LineSpacing"}})
add(5,"text_spacing","字间距","TextSpacing 0 / 4","字距 Spacing",wrapPair("TextSpacing",0,4),
    "只改变附加字间距，保持同文、同字体、同字号。",{sourceKeys={"TextSpacing"}})
local horizontal=add(5,"horizontal_align","水平对齐","Left / Center / Right","水平对齐 Align",
    {variant("A","Left",{TextHorizontalAlignment="Left"}),variant("B","Center",{TextHorizontalAlignment="Center"})},
    "背景显示固定展示区；运行按钮在 B 中切换 Center 与 Right。",{sourceKeys={"TextHorizontalAlignment"}})
cycle(horizontal,"切换水平对齐",{{variants={copy(horizontal.variants[1]),variant("B","Right",{TextHorizontalAlignment="Right"})}},{variants=copy(horizontal.variants)}})
local vertical=add(5,"vertical_align","垂直对齐","Top / Center / Bottom","垂直对齐 Align",
    {variant("A","Top",{TextVerticalAlignment="Top"}),variant("B","Center",{TextVerticalAlignment="Center"})},
    "固定高度 112；运行按钮在 B 中切换 Center 与 Bottom。",{sourceKeys={"TextVerticalAlignment"}})
cycle(vertical,"切换垂直对齐",{{variants={copy(vertical.variants[1]),variant("B","Bottom",{TextVerticalAlignment="Bottom"})}},{variants=copy(vertical.variants)}})

local font=add(6,"node_font","节点字体枚举","Font · 七种公开枚举","字体对照 Font 123",
    {variant("A","综艺体",{Font="HKXZYT_W9_GB"}),variant("B","细圆体",{Font="YUANTI_REGULAR"})},
    "A 保持综艺体，B 切换其他字体；首次资源准备可能延迟，魏碑实测需等约 10 秒。",{sourceKeys={"Font"}})
local fontNames={"YUANTI_BOLD","BIAOTISONG_W9","WEIBEI_W7","FZLONGKSXSJW","SHANGSHOUZHUIGUANG","YUANTI_REGULAR"}
local fontStates={}
for _,name in ipairs(fontNames) do fontStates[#fontStates+1]={variants={copy(font.variants[1]),variant("B",name,{Font=name})}} end
cycle(font,"切换节点字体",fontStates)
add(6,"italic","节点斜体","ItalicEnabled false / true","倾斜文字 Italic",
    {variant("A","ItalicEnabled=false",{ItalicEnabled=false}),variant("B","ItalicEnabled=true",{ItalicEnabled=true})},
    "只开斜体，不使用 Rotation 伪造，也不臆造内联斜体标签。",{sourceKeys={"ItalicEnabled"}})
local outline={OutlineEnabled=true,OutlineColor={255,118,33,255},OutlineWidth=2,OutlineOpacity=1}
add(6,"default_outline","节点描边透明度","OutlineOpacity 1 / 0.35","描边对照 Outline",
    {variant("A","不透明描边",outline),variant("B","描边不透明度 0.35",props(outline,{OutlineOpacity=0.35}))},
    "OutlineOpacity 只影响描边；颜色 alpha 不作为透明度入口。",{sourceKeys={"OutlineEnabled","OutlineColor","OutlineWidth","OutlineOpacity"}})
local outlineText="默认橙边 #f(o:00aaff|O:1)蓝边#l 恢复默认橙边"
add(6,"outline_restore","结束后恢复默认描边","默认橙边 / 内联蓝边",outlineText,
    {variant("A","默认描边关闭",{OutlineEnabled=false},nil,600,112),variant("B","默认橙色描边开启",outline,nil,600,112)},
    "#l 后恢复各节点自己的默认描边；观察 B 末尾是否回到橙边。",{sourceKeys={"OutlineEnabled","OutlineColor","OutlineWidth"}})
local shadow={ShadowEnabled=true,ShadowColor={0,170,255,255},ShadowOffset={3,3}}
add(6,"default_shadow","节点默认阴影","ShadowEnabled false / true","阴影对照 Shadow",
    {variant("A","无默认阴影",{ShadowEnabled=false}),variant("B","蓝影偏移 3,3",shadow)},
    "阴影颜色 alpha 不控制透明度；没有公开 ShadowOpacity。",{sourceKeys={"ShadowEnabled","ShadowColor","ShadowOffset"}})
local shadowText="默认蓝影 #f(y:ff7621|Y:2,-2)橙影#l 恢复默认蓝影"
add(6,"shadow_restore","结束后恢复默认阴影","默认蓝影 / 内联橙影",shadowText,
    {variant("A","默认阴影关闭",{ShadowEnabled=false},nil,600,112),variant("B","默认蓝色阴影开启",shadow,nil,600,112)},
    "#l 后恢复各节点自己的默认阴影；观察 B 末尾是否回到蓝影。",{sourceKeys={"ShadowEnabled","ShadowColor","ShadowOffset"}})
add(6,"inline_font","片段字体路径","f · 内置毛笔字体","默认字体 / #f(f:font/u5_font_brush.ttf|s:32)毛笔字体#l / 默认字体",nil,
    "f 使用原生字体路径，Font 使用枚举。内置资源依赖目标客户端版本。")
add(6,"node_opacity","整个节点不透明度","Opacity 1 / 0.4","整体淡化 Opacity",
    {variant("A","Opacity=1",{Opacity=1}),variant("B","Opacity=0.4",{Opacity=0.4})},
    "整体淡化与描边透明度分开；界面隐藏仍用 Visible。",{sourceKeys={"Opacity"}})

local imagePath="activity/activity_custom/ai_music_gift/icon/img_idea.png"
local imageText="获得 #p(f:" .. imagePath .. "|s:36,36) 灵感"
add(7,"image_inline","一张原生行内图","#p · 已核验内置资源",imageText,nil,
    "图片是同一个富文本节点的行内元素；内置路径需要在目标发行版本复核。")
local image80="获得 #p(f:" .. imagePath .. "|s:80,80) 灵感"
local image36="获得 #p(f:" .. imagePath .. "|s:36,36) 灵感"
add(7,"image_size","行内图片尺寸","80×80 / 36×36",image80,
    {variant("A","行内尺寸 80×80",{},image80,600,112),variant("B","行内尺寸 36×36",{},image36,600,112)},
    "图片 s 的两项是宽、高，不是文字字号；使用相同内置资源比较。",
    {sourceNote="同一图片路径：A s:80,80；B s:36,36"})
-- Every ordinary case has a real Text assignment action. Property-specific cycles
-- above replace the complete A/B profile; dynamic Text actions retain live nodes.
for _,category in ipairs(categories) do
    for _,item in ipairs(category.cases) do
        item.categoryId=category.id
        item.support=item.support or "demo"
    end
end
function M.GetCategories() return copy(categories) end
-- Compatibility read alias; menu users should use GetCategories().
function M.GetPages() return M.GetCategories() end
function M.GetCase(caseId)
    for categoryIndex,category in ipairs(categories) do
        for index,item in ipairs(category.cases) do
            if item.id==caseId then return copy(item),categoryIndex,index end
        end
    end
    return nil
end
function M.FormatSource(text,wrapCells)
    local maxCells=wrapCells or 64
    local source=text:gsub("\r","[CR]"):gsub("\n","[LF]")
    local result,cells,index={},0,1
    while index<=#source do
        local byte=source:byte(index)
        local count=byte<128 and 1 or (byte<224 and 2 or (byte<240 and 3 or 4))
        local width=byte<128 and 1 or 2
        if cells+width>maxCells then result[#result+1]="\n";cells=0 end
        result[#result+1]=source:sub(index,index+count-1)
        cells,index=cells+width,index+count
    end
    return table.concat(result)
end
return M