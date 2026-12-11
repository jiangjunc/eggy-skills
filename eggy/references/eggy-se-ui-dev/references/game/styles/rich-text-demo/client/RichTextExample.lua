local M = {}
local label

function M.Init()
    if label then return label end
    local player = game:GetService("Players").LocalPlayer
    assert(player and player.PlayerGui, "RichTextExample needs a ready local PlayerGui")
    local manager = player.PlayerGui.EuiManager
    local resolution = manager:GetDeviceResolution()
    label = game:GetService("World"):CreateUnit("EUIRichTextLabel", {
        Name = "rtxt_RichTextExample",
        Parent = manager:GetRootNode(),
        Position = Vector2.New(resolution.x / 2, resolution.y / 2),
        Size = Vector2.New(math.min(800, resolution.x - 48), 180),
        Text = "#f(c:00ff00|s:20)内容#l 默认样式 Default",
        FontSize = 30,
        TextColor = Color.New(240, 244, 255, 255),
        AutoSizeEnabled = false,
        OutlineEnabled = false,
        ShadowEnabled = false,
        ArrangeMode = Enums.EUIArrangeMode.AutoWrap,
        TextHorizontalAlignment = Enums.EUITextHorizontalAlignment.Left,
        TextVerticalAlignment = Enums.EUITextVerticalAlignment.Top,
    })
    return label
end

function M.SetText(text)
    assert(label, "Call RichTextExample.Init() first")
    assert(type(text) == "string", "text must be a string")
    label.Text = text  -- 再赋值同样走原生富文本渲染
end

function M.Destroy()
    if not label then return end
    label:Destroy()  -- 继承 Unit 的公开方法；销毁自己创建的节点
    label = nil
end

return M
