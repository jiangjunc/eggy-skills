-- 编辑器皮肤挂载示例，适用于 editor-cli eval 或编辑器插件控制台。
-- 只依赖公开编辑器接口；<...> 为占位符。按步骤取用，不要未替换占位符就整体执行。

local world = editor:GetService("World")
local unit = assert(world:FindFirstChild("<单位名>", true))

-- 1) 单皮挂载
unit:SetProperty("SkinId", "custom://<aid>")
local appliedSkinId = unit:GetProperty("SkinId")

-- 2) 多槽位：先让编辑器补齐槽位，再整表写回皮肤和颜色
unit:SetProperty("UseSkinList", true)
local currentSlots = unit:GetProperty("SkinSlots")
local slotCount = currentSlots and currentSlots.__count or 0
local slots = {}
for index = 1, slotCount do
    slots[index] = {
        SkinId = "official://skin/<id>",
        ModelColor1 = 0xFFFFFF,
        ModelColor2 = 0xFFFFFF,
        ModelColor3 = 0xFFFFFF,
        ModelColor4 = 0xFFFFFF,
    }
end
unit:SetProperty("SkinSlots", slots)
local appliedSlots = unit:GetProperty("SkinSlots")

-- 3) 生效验证：同状态连拍两帧得到噪声基线，换肤后跨帧再截图并比较差异
local baselineFrame = world:CaptureScreenshot()
