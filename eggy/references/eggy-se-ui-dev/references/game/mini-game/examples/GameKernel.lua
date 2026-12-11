local GameKernel = {}
GameKernel.__index = GameKernel

local function copyMap(source)
	local result = {}
	for key, value in pairs(source) do
		result[key] = value
	end
	return result
end

local function blockSource(self, action, source)
	local blocked = self.blocked[action]
	if not blocked then
		blocked = {}
		self.blocked[action] = blocked
	end
	blocked[source] = true
end

function GameKernel.New(step, frameCap, maxSteps)
	assert(step > 0 and frameCap > 0)
	assert(maxSteps >= 1 and maxSteps == math.floor(maxSteps))
	return setmetatable({
		step = step,
		frameCap = frameCap,
		maxSteps = maxSteps,
		accumulator = 0,
		time = 0,
		timeScale = 1,
		hitStopRemaining = 0,
		clampedWallTime = 0,
		droppedGameTime = 0,
		running = true,
		revision = 0,
		sources = {},
		held = {},
		pressed = {},
		released = {},
		blocked = {},
	}, GameKernel)
end

function GameKernel:SetButton(action, source, down)
	local blocked = self.blocked[action]
	if blocked and blocked[source] then
		if not down then
			blocked[source] = nil
			if not next(blocked) then
				self.blocked[action] = nil
			end
		end
		return
	end
	if not self.running then
		if down then
			blockSource(self, action, source)
		end
		return
	end
	local sources = self.sources[action]
	if not sources then
		if not down then
			return
		end
		sources = {}
		self.sources[action] = sources
	end
	sources[source] = down and true or nil
	local wasHeld = self.held[action] == true
	local isHeld = next(sources) ~= nil
	self.held[action] = isHeld and true or nil
	if isHeld ~= wasHeld then
		if isHeld then
			self.pressed[action] = true
		else
			self.released[action] = true
			self.sources[action] = nil
		end
	end
end

function GameKernel:Pulse(action)
	if self.running then
		self.pressed[action] = true
	end
end

function GameKernel:ConsumeInput()
	local snapshot = {
		held = copyMap(self.held),
		pressed = self.pressed,
		released = self.released,
	}
	self.pressed = {}
	self.released = {}
	return snapshot
end

function GameKernel:ClearInput()
	for action, sources in pairs(self.sources) do
		for source in pairs(sources) do
			blockSource(self, action, source)
		end
	end
	self.sources = {}
	self.held = {}
	self.pressed = {}
	self.released = {}
end

function GameKernel:SetRunning(running)
	if self.running == running then
		return
	end
	self.running = running
	self.accumulator = 0
	self.hitStopRemaining = 0
	self.revision = self.revision + 1
	self:ClearInput()
end

function GameKernel:SetTimeScale(scale)
	assert(scale >= 0)
	self.timeScale = scale
	if scale == 0 then
		self.accumulator = 0
	end
end

function GameKernel:AddHitStop(duration)
	assert(duration >= 0)
	self.hitStopRemaining = math.max(self.hitStopRemaining, duration)
end

function GameKernel:Reset()
	self.accumulator = 0
	self.time = 0
	self.timeScale = 1
	self.hitStopRemaining = 0
	self.clampedWallTime = 0
	self.droppedGameTime = 0
	self.revision = self.revision + 1
	self:ClearInput()
	self.blocked = {}
end

function GameKernel:Advance(rawDt, fixedUpdate, render)
	assert(rawDt >= 0)
	local uiDt = math.min(rawDt, self.frameCap)
	self.clampedWallTime = self.clampedWallTime + rawDt - uiDt
	if not self.running or self.timeScale == 0 or self.hitStopRemaining > 0 then
		self.hitStopRemaining = math.max(0, self.hitStopRemaining - uiDt)
		self.accumulator = 0
		render(0, uiDt)
		return 0
	end
	self.accumulator = self.accumulator + uiDt * self.timeScale
	local steps = 0
	while self.accumulator >= self.step and steps < self.maxSteps do
		self.accumulator = self.accumulator - self.step
		self.time = self.time + self.step
		local revision = self.revision
		fixedUpdate(self.step, self:ConsumeInput())
		steps = steps + 1
		if self.revision ~= revision or not self.running or self.timeScale == 0
			or self.hitStopRemaining > 0 then
			self.accumulator = 0
			break
		end
	end
	if self.accumulator >= self.step then
		local remainder = self.accumulator % self.step
		self.droppedGameTime = self.droppedGameTime + self.accumulator - remainder
		self.accumulator = remainder
	end
	render(self.accumulator / self.step, uiDt)
	return steps
end

return GameKernel
