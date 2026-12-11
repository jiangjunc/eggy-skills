local EuiView = {}

local root
local actor
local scale
local lastX
local lastY
local lastFacing
local cameraX
local cameraY

function EuiView.Init(parent)
	-- 已初始化时保留原挂载点；更换 parent 需先 Destroy。
	if root then
		return
	end
	local player = game:GetService("Players").LocalPlayer
	local resolution = player.PlayerGui.EuiManager:GetDeviceResolution()
	local resolutionX, resolutionY = resolution.x, resolution.y
	scale = math.min(resolutionX / 16, resolutionY / 9)
	cameraX, cameraY = 0, 0
	local world = game:GetService("World")
	root = world:CreateUnit("EUILayout", {
		Parent = parent,
		Name = "panel_样例视口",
		Anchor = Vector2.New(0, 0),
		Position = Vector2.New((resolutionX - 16 * scale) / 2,
			(resolutionY - 9 * scale) / 2),
		Size = Vector2.New(16 * scale, 9 * scale),
		ClippingEnabled = true,
		TouchEnabled = false,
	})
	actor = world:CreateUnit("EUIImage", {
		Parent = root,
		Name = "img_样例角色",
		Image = "official://image/11017",
		Color = Color.New(255, 200, 80, 255),
		Anchor = Vector2.New(0.5, 0),
		Position = Vector2.New(2 * scale, scale),
		Size = Vector2.New(0.75 * scale, scale),
		TouchEnabled = false,
	})
	lastX, lastY, lastFacing = nil, nil, nil
end

function EuiView.SetCamera(x, y)
	if not root then
		return
	end
	cameraX, cameraY = x, y
end

function EuiView.Render(state)
	if not root or not actor then
		return
	end
	local x = (state.x - cameraX) * scale
	local y = (state.y - cameraY) * scale
	if x ~= lastX or y ~= lastY then
		actor.Position = Vector2.New(x, y)
		lastX, lastY = x, y
	end
	if state.facing ~= lastFacing then
		actor.FlippedX = state.facing < 0
		lastFacing = state.facing
	end
end

function EuiView.Destroy()
	if root then
		root:RemoveFromParent()
	end
	root, actor, scale = nil, nil, nil
	lastX, lastY, lastFacing = nil, nil, nil
	cameraX, cameraY = nil, nil
end

return EuiView
