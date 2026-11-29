-- test/test_framework.lua
-- FS EUI test framework reference source
local TF = {}

local FPS = 30

local function logWithTag(tag, detail)
    local message = "[TEST:" .. tag .. "]"
    if detail ~= nil and detail ~= "" then
        message = message .. " " .. tostring(detail)
    end
    print(message)
end

local function warn(feature, detail)
    logWithTag("WARN", tostring(feature) .. " | " .. tostring(detail))
end

local function getNodeLabel(node)
    if node == nil then
        return "nil"
    end
    if type(node) == "string" then
        return node
    end
    if type(node) == "table" then
        return node.name or node.Name or node.id or "<table-node>"
    end
    return tostring(node)
end

local function readDataModule()
    local ok, result = pcall(require, "Data.UINodes")
    if not ok then
        warn("framework_init", "require('Data.UINodes') failed: " .. tostring(result))
        return nil
    end
    return result
end

local function getCanvasNode()
    local uiNodes = readDataModule()
    if type(uiNodes) ~= "table" then
        warn("framework_init", "Data.UINodes is not a table")
        return nil
    end
    return uiNodes["画布0"]
end

local function getVector2(source, keys)
    if type(source) ~= "table" then
        return nil
    end
    for _, key in ipairs(keys) do
        local value = source[key]
        if type(value) == "table" then
            local x = value.x or value[1]
            local y = value.y or value[2]
            if type(x) == "number" and type(y) == "number" then
                return { x = x, y = y }
            end
        end
    end
    return nil
end

local function getNumber(source, keys)
    if type(source) ~= "table" then
        return nil
    end
    for _, key in ipairs(keys) do
        local value = source[key]
        if type(value) == "number" then
            return value
        end
    end
    return nil
end

local function getBoolean(source, keys)
    if type(source) ~= "table" then
        return nil
    end
    for _, key in ipairs(keys) do
        local value = source[key]
        if type(value) == "boolean" then
            return value
        end
    end
    return nil
end

local function getString(source, keys)
    if type(source) ~= "table" then
        return nil
    end
    for _, key in ipairs(keys) do
        local value = source[key]
        if type(value) == "string" then
            return value
        end
    end
    return nil
end

local function getReadableNodeState(node)
    if type(node) ~= "table" then
        return nil
    end
    if type(node.state) == "table" then
        return node.state
    end
    if type(node.snapshot) == "table" then
        return node.snapshot
    end
    return node
end

local function getBoundsFromState(state)
    if type(state) ~= "table" then
        return nil
    end

    if type(state.left) == "number"
        and type(state.right) == "number"
        and type(state.bottom) == "number"
        and type(state.top) == "number" then
        return {
            left = state.left,
            right = state.right,
            bottom = state.bottom,
            top = state.top,
        }
    end

    local position = getVector2(state, { "worldPosition", "WorldPosition", "position", "Position" })
    local size = getVector2(state, { "size", "Size" })
    if position == nil or size == nil then
        return nil
    end

    local anchor = getVector2(state, { "anchor", "Anchor" }) or { x = 0, y = 0 }
    local scale = getVector2(state, { "scale", "Scale" }) or { x = 1, y = 1 }
    local rotation = getNumber(state, { "rotation", "Rotation" }) or 0

    local scaledW = size.x * scale.x
    local scaledH = size.y * scale.y

    local corners = {
        { x = -scaledW * anchor.x, y = -scaledH * anchor.y },
        { x = scaledW * (1 - anchor.x), y = -scaledH * anchor.y },
        { x = scaledW * (1 - anchor.x), y = scaledH * (1 - anchor.y) },
        { x = -scaledW * anchor.x, y = scaledH * (1 - anchor.y) },
    }

    if math.abs(rotation) > 0.01 then
        local rad = math.rad(rotation)
        local cosR = math.cos(rad)
        local sinR = math.sin(rad)
        for index, corner in ipairs(corners) do
            corners[index] = {
                x = corner.x * cosR - corner.y * sinR,
                y = corner.x * sinR + corner.y * cosR,
            }
        end
    end

    local minX, maxX = corners[1].x, corners[1].x
    local minY, maxY = corners[1].y, corners[1].y
    for index = 2, 4 do
        if corners[index].x < minX then minX = corners[index].x end
        if corners[index].x > maxX then maxX = corners[index].x end
        if corners[index].y < minY then minY = corners[index].y end
        if corners[index].y > maxY then maxY = corners[index].y end
    end

    return {
        left = position.x + minX,
        right = position.x + maxX,
        bottom = position.y + minY,
        top = position.y + maxY,
    }
end

local function recursiveFindNode(parent, name)
    if parent == nil then
        return nil
    end
    if type(GameAPI) ~= "table" then
        warn("findNode", "GameAPI is unavailable")
        return nil
    end

    local findDirect = GameAPI.get_eui_child_by_name
    local getChildren = GameAPI.get_eui_children
    if type(findDirect) ~= "function" or type(getChildren) ~= "function" then
        warn("findNode", "required GameAPI.get_eui_* helpers are unavailable")
        return nil
    end

    local child = findDirect(parent, name)
    if child ~= nil then
        return child
    end

    local children = getChildren(parent)
    if type(children) ~= "table" then
        return nil
    end

    for _, candidate in ipairs(children) do
        local found = recursiveFindNode(candidate, name)
        if found ~= nil then
            return found
        end
    end

    return nil
end

local function clickOrSwipeUnsupported(feature)
    warn(feature, "TODO: 帧同步模拟触摸API待确认")
    return false
end

TF.canvas = getCanvasNode()

function TF.findNode(name)
    return recursiveFindNode(TF.canvas, name)
end

function TF.findNodeUnder(parent, name)
    return recursiveFindNode(parent, name)
end

function TF.createRunner(suiteName)
    local runner = {
        suiteName = suiteName,
        passed = 0,
        failed = 0,
        shared = {},
    }

    print("[TEST:BEGIN] " .. suiteName)

    function runner:assert(name, condition, detail)
        if condition then
            self.passed = self.passed + 1
            print("[TEST:PASS] " .. name)
        else
            self.failed = self.failed + 1
            local message = "[TEST:FAIL] " .. name
            if detail then
                message = message .. " | " .. tostring(detail)
            end
            print(message)
        end
    end

    function runner:assertNotNil(name, value)
        self:assert(name, value ~= nil, "got nil")
    end

    function runner:assertEqual(name, actual, expected, detail)
        local ok = actual == expected
        local info = detail or ("expected " .. tostring(expected) .. " actual " .. tostring(actual))
        self:assert(name, ok, info)
    end

    function runner:assertChildExists(name, parent, childName)
        if parent == nil then
            self:assert(name, false, "parent is nil")
            return
        end
        if type(GameAPI) ~= "table" or type(GameAPI.get_eui_child_by_name) ~= "function" then
            self:assert(name, false, "GameAPI.get_eui_child_by_name unavailable")
            return
        end
        local child = GameAPI.get_eui_child_by_name(parent, childName)
        self:assert(name, child ~= nil, "child '" .. childName .. "' not found under parent")
    end

    function runner:assertInRange(name, actual, expected, tolerance, detail)
        tolerance = tolerance or 0.01
        local ok = type(actual) == "number"
            and type(expected) == "number"
            and math.abs(actual - expected) <= tolerance
        local info = detail or ("expected " .. tostring(expected) .. " +/-" .. tostring(tolerance) .. " actual " .. tostring(actual))
        self:assert(name, ok, info)
    end

    function runner:assertVisible(name, node)
        local state = getReadableNodeState(node)
        local visible = getBoolean(state, { "visible", "Visible" })
        if visible == nil then
            self:assert(name, false, "Visible unreadable for node '" .. getNodeLabel(node) .. "'")
            return
        end
        self:assert(name, visible == true, "Visible=" .. tostring(visible))
    end

    function runner:assertHidden(name, node)
        local state = getReadableNodeState(node)
        local visible = getBoolean(state, { "visible", "Visible" })
        if visible == nil then
            self:assert(name, false, "Visible unreadable for node '" .. getNodeLabel(node) .. "'")
            return
        end
        self:assert(name, visible == false, "Visible=" .. tostring(visible))
    end

    function runner:assertText(name, node, expected)
        local state = getReadableNodeState(node)
        local actual = getString(state, { "text", "Text", "label", "Label" })
        if actual == nil then
            self:assert(name, false, "Text unreadable for node '" .. getNodeLabel(node) .. "'")
            return
        end
        self:assert(name, actual == expected, "expected '" .. tostring(expected) .. "' actual '" .. tostring(actual) .. "'")
    end

    function runner:assertNodeRemoved(name, nodeName)
        local node = TF.findNode(nodeName)
        self:assert(name, node == nil, "node '" .. tostring(nodeName) .. "' still exists")
    end

    function runner:assertTouchEnabled(name, node, expected)
        local state = getReadableNodeState(node)
        local actual = getBoolean(state, { "touchEnabled", "TouchEnabled" })
        if actual == nil then
            self:assert(name, false, "TouchEnabled unreadable for node '" .. getNodeLabel(node) .. "'")
            return
        end
        self:assert(name, actual == expected,
            "expected TouchEnabled=" .. tostring(expected) .. " actual " .. tostring(actual))
    end

    function runner:assertOpacity(name, node, expected, tolerance)
        local state = getReadableNodeState(node)
        local actual = getNumber(state, { "opacity", "Opacity", "alpha", "Alpha" })
        if actual == nil then
            self:assert(name, false, "Opacity unreadable for node '" .. getNodeLabel(node) .. "'")
            return
        end
        self:assertInRange(name, actual, expected, tolerance or 0.05)
    end

    function runner:finish()
        print("[TEST:END] " .. self.suiteName ..
            " | passed=" .. self.passed ..
            " failed=" .. self.failed)
    end

    return runner
end

function TF.click(x, y)
    print("[TEST:CLICK] x=" .. tostring(x) .. " y=" .. tostring(y))
    return clickOrSwipeUnsupported("click")
end

function TF.clickNode(node)
    if node == nil then
        warn("clickNode", "node is nil, skip")
        return false
    end

    local bounds = TF.getAABB(node)
    if bounds ~= nil then
        local centerX = (bounds.left + bounds.right) / 2
        local centerY = (bounds.bottom + bounds.top) / 2
        return TF.click(centerX, centerY)
    end

    warn("clickNode", "node '" .. getNodeLabel(node) .. "' has no readable bounds; TODO: 帧同步模拟触摸API待确认")
    return false
end

function TF.safeClick(runner, name)
    local node = TF.findNode(name)
    if node == nil then
        runner:assert(name .. "_click_target_exists", false, name .. " not found")
        return false
    end
    local ok = TF.clickNode(node)
    runner:assert(name .. "_click_dispatched", ok, "touch simulation unsupported or unreadable target")
    return ok
end

function TF.swipe(sx, sy, ex, ey, duration)
    duration = duration or 0.6
    print("[TEST:SWIPE] (" .. tostring(sx) .. "," .. tostring(sy) .. ")"
        .. "->(" .. tostring(ex) .. "," .. tostring(ey) .. ")"
        .. " duration=" .. tostring(duration))
    return clickOrSwipeUnsupported("swipe")
end

function TF.swipeNode(node, offsetX, offsetY, duration)
    if node == nil then
        warn("swipeNode", "node is nil, skip")
        return false
    end

    local bounds = TF.getAABB(node)
    if bounds == nil then
        warn("swipeNode", "node '" .. getNodeLabel(node) .. "' has no readable bounds; TODO: 帧同步模拟触摸API待确认")
        return false
    end

    local startX = (bounds.left + bounds.right) / 2
    local startY = (bounds.bottom + bounds.top) / 2
    return TF.swipe(startX, startY, startX + (offsetX or 0), startY + (offsetY or 0), duration)
end

function TF.safeSwipe(runner, name, offsetX, offsetY, duration)
    local node = TF.findNode(name)
    if node == nil then
        runner:assert(name .. "_swipe_target_exists", false, name .. " not found")
        return false
    end
    local ok = TF.swipeNode(node, offsetX, offsetY, duration)
    runner:assert(name .. "_swipe_dispatched", ok, "touch simulation unsupported or unreadable target")
    return ok
end

function TF.scene(name)
    return {
        name = "scene_" .. tostring(name),
        delay = 0,
        fn = function()
            print("[TEST:SCENE] === " .. tostring(name) .. " ===")
        end,
    }
end

function TF.screenshotStep(label)
    local screenshotLabel = label or "unnamed"
    return {
        name = "ss_" .. screenshotLabel,
        delay = 0,
        fn = function()
            warn("screenshotStep", "外部截图请使用 $CLI screenshot game，label=" .. tostring(screenshotLabel))
        end,
    }
end

function TF.getAABB(node)
    local state = getReadableNodeState(node)
    local bounds = getBoundsFromState(state)
    if bounds ~= nil then
        return bounds
    end
    warn("getAABB", "node '" .. getNodeLabel(node) .. "' missing readable transform snapshot")
    return nil
end

function TF.isOverlap(a, b)
    if a == nil or b == nil then
        return false
    end
    return a.left < b.right and a.right > b.left
        and a.bottom < b.top and a.top > b.bottom
end

function TF.findNodeOrFail(runner, name, stepPrefix)
    local node = TF.findNode(name)
    local prefix = stepPrefix or name
    runner:assertNotNil(prefix .. "_exists", node)
    return node
end

function TF.assertTransform(runner, stepName, node, expectations)
    if node == nil then
        runner:assert(stepName .. "_node_exists", false, "node is nil, cannot check transform")
        return
    end

    local state = getReadableNodeState(node)
    if type(state) ~= "table" then
        runner:assert(stepName .. "_transform_readable", false, "transform unreadable for node '" .. getNodeLabel(node) .. "'")
        return
    end

    local position = getVector2(state, { "position", "Position", "worldPosition", "WorldPosition" })
    local anchor = getVector2(state, { "anchor", "Anchor" })
    local scale = getVector2(state, { "scale", "Scale" })
    local rotation = getNumber(state, { "rotation", "Rotation" })

    if expectations.x ~= nil then
        runner:assertInRange(stepName .. "_pos_x", position and position.x, expectations.x, 1,
            "Position.x unreadable or out of range")
    end
    if expectations.y ~= nil then
        runner:assertInRange(stepName .. "_pos_y", position and position.y, expectations.y, 1,
            "Position.y unreadable or out of range")
    end
    if expectations.rotation ~= nil then
        runner:assertInRange(stepName .. "_rotation", rotation, expectations.rotation, 0.1,
            "Rotation unreadable or out of range")
    end
    if expectations.anchorX ~= nil then
        runner:assertInRange(stepName .. "_anchor_x", anchor and anchor.x, expectations.anchorX, 0.01,
            "Anchor.x unreadable or out of range")
    end
    if expectations.anchorY ~= nil then
        runner:assertInRange(stepName .. "_anchor_y", anchor and anchor.y, expectations.anchorY, 0.01,
            "Anchor.y unreadable or out of range")
    end
    if expectations.scaleX ~= nil then
        runner:assertInRange(stepName .. "_scale_x", scale and scale.x, expectations.scaleX, 0.01,
            "Scale.x unreadable or out of range")
    end
    if expectations.scaleY ~= nil then
        runner:assertInRange(stepName .. "_scale_y", scale and scale.y, expectations.scaleY, 0.01,
            "Scale.y unreadable or out of range")
    end
end

function TF.getRootChildCount()
    if TF.canvas == nil then
        return 0
    end
    if type(GameAPI) ~= "table" then
        warn("getRootChildCount", "GameAPI is unavailable")
        return 0
    end
    if type(GameAPI.get_eui_children_count) == "function" then
        return GameAPI.get_eui_children_count(TF.canvas) or 0
    end
    if type(GameAPI.get_eui_children) == "function" then
        local children = GameAPI.get_eui_children(TF.canvas)
        if type(children) == "table" then
            return #children
        end
    end
    warn("getRootChildCount", "required GameAPI child helpers are unavailable")
    return 0
end

function TF.runSteps(runner, steps)
    if type(LuaAPI) ~= "table" or type(LuaAPI.set_tick_handler) ~= "function" then
        warn("runSteps", "LuaAPI.set_tick_handler unavailable, running synchronously")
        for _, step in ipairs(steps) do
            print("[TEST:STEP] " .. tostring(step.name))
            local ok, err = pcall(step.fn, runner)
            if not ok then
                print("[TEST:ERROR] step=" .. tostring(step.name) .. " | " .. tostring(err))
                runner.failed = runner.failed + 1
            end
        end
        runner:finish()
        return
    end

    local frameCount = 0
    local currentStepIndex = 1
    local totalDelayFrames = 0
    local stepTriggerFrames = {}

    for index, step in ipairs(steps) do
        totalDelayFrames = totalDelayFrames + math.floor((step.delay or 0) * FPS)
        stepTriggerFrames[index] = totalDelayFrames
    end

    local totalSteps = #steps

    LuaAPI.set_tick_handler(function()
        frameCount = frameCount + 1

        if currentStepIndex <= totalSteps and frameCount >= stepTriggerFrames[currentStepIndex] then
            local step = steps[currentStepIndex]
            print("[TEST:STEP] " .. tostring(step.name))
            local ok, err = pcall(step.fn, runner)
            if not ok then
                print("[TEST:ERROR] step=" .. tostring(step.name) .. " | " .. tostring(err))
                runner.failed = runner.failed + 1
            end
            currentStepIndex = currentStepIndex + 1

            if currentStepIndex > totalSteps then
                runner:finish()
                LuaAPI.set_tick_handler(nil, nil)
            end
        end
    end, nil)
end

return TF
