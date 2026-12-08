-- ============================================================
--  NERDEN SERVER - Weather Machine
--  Poné este Script en ServerScriptService
-- ============================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPack = game:GetService("StarterPack")
local TweenService = game:GetService("TweenService")

local MAX_PARTS = 220
local TOOL_NAME = "Weather Machine"

----------------------------------------------------------------
-- REMOTES
----------------------------------------------------------------
local folder = ReplicatedStorage:FindFirstChild("NerdenRemotes")
if not folder then
	folder = Instance.new("Folder")
	folder.Name = "NerdenRemotes"
	folder.Parent = ReplicatedStorage
end

local function remote(name, class)
	local r = folder:FindFirstChild(name)
	if not r then
		r = Instance.new(class)
		r.Name = name
		r.Parent = folder
	end
	return r
end

local evAction = remote("Action", "RemoteEvent")
local evOpen = remote("Open", "RemoteEvent")
local evState = remote("State", "RemoteEvent")

----------------------------------------------------------------
-- ESTADO
----------------------------------------------------------------
local STATE = {}

local function st(plr)
	local s = STATE[plr]
	if not s then
		s = { power = 60, orbit = 6, fly = false, blackhole = false, loop = false,
			saved = nil, parts = {}, set = {}, emoteTask = nil }
		STATE[plr] = s
	end
	return s
end

local function sync(plr)
	local s = st(plr)
	evState:FireClient(plr, {
		power = s.power,
		orbit = s.orbit,
		fly = s.fly,
		blackhole = s.blackhole,
		loop = s.loop,
		saved = s.saved,
	})
end

----------------------------------------------------------------
-- UTILIDADES
----------------------------------------------------------------
local function getRoot(plr)
	local c = plr.Character
	if not c then return nil, nil end
	return c:FindFirstChild("HumanoidRootPart"), c:FindFirstChildOfClass("Humanoid")
end

local function isCharPart(part)
	local m = part:FindFirstAncestorOfClass("Model")
	return m ~= nil and m:FindFirstChildOfClass("Humanoid") ~= nil
end

local function randOffset(center, r)
	local a = math.random() * math.pi * 2
	local d = math.random() * r
	return center + Vector3.new(math.cos(a) * d, 0, math.sin(a) * d)
end

----------------------------------------------------------------
-- ANIMACIONES GRACIOSAS
----------------------------------------------------------------
local EMOTES = {
	"rbxassetid://507770239", -- saludar
	"rbxassetid://507770453", -- señalar
	"rbxassetid://507771019", -- bailar
	"rbxassetid://507770818", -- reír
	"rbxassetid://507770677", -- festejar
	"rbxassetid://507770924", -- estirarse
}

local function funnyLoop(plr)
	local s = st(plr)
	if s.emoteTask then return end
	s.emoteTask = task.spawn(function()
		while STATE[plr] and (st(plr).fly or st(plr).blackhole) do
			local _, hum = getRoot(plr)
			local animator = hum and hum:FindFirstChildOfClass("Animator")
			if animator then
				local a = Instance.new("Animation")
				a.AnimationId = EMOTES[math.random(1, #EMOTES)]
				local track = animator:LoadAnimation(a)
				track:Play()
				task.delay(2, function() if track.IsPlaying then track:Stop() end end)
			end
			task.wait(1.6)
		end
		st(plr).emoteTask = nil
	end)
end

----------------------------------------------------------------
-- BLACK HOLE
----------------------------------------------------------------
local function releaseParts(s)
	for _, e in ipairs(s.parts) do
		if e.part and e.part.Parent then
			e.part.Anchored = false
			e.part.CanCollide = e.collide
		end
	end
	s.parts = {}
	s.set = {}
end

local function stepBlackHole(plr, s, dt)
	local root = getRoot(plr)
	if not root then return end
	local center = root.Position
	local radius = 8 + s.power * 0.28
	local budget = 1 + math.floor(s.power / 25)
	local spin = 1.2 + s.power / 28

	if #s.parts < MAX_PARTS then
		local list = workspace:GetPartBoundsInRadius(center, radius, OverlapParams.new())
		local grabbed = 0
		for _, part in ipairs(list) do
			if grabbed >= budget or #s.parts >= MAX_PARTS then break end
			if part.Anchored == false and part.Parent and not isCharPart(part) and not s.set[part] then
				s.set[part] = true
				local off = part.Position - center
				table.insert(s.parts, {
					part = part,
					angle = math.atan2(off.Z, off.X),
					r = Vector2.new(off.X, off.Z).Magnitude,
					h = off.Y,
					collide = part.CanCollide,
				})
				part.Anchored = true
				part.CanCollide = false
				grabbed += 1
			end
		end
	end

	local i = 1
	while i <= #s.parts do
		local e = s.parts[i]
		if not e.part or not e.part.Parent then
			s.set[e.part] = nil
			table.remove(s.parts, i)
		else
			e.angle += spin * dt
			e.r += (s.orbit - e.r) * 0.12
			e.h *= 0.94
			local pos = center + Vector3.new(
				math.cos(e.angle) * e.r,
				1.5 + math.sin(e.angle * 1.7) * 1.5 + e.h,
				math.sin(e.angle) * e.r
			)
			e.part.CFrame = CFrame.lookAt(pos, center)
			i += 1
		end
	end
end

----------------------------------------------------------------
-- DESASTRES
----------------------------------------------------------------
local function lightning(pos)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Material = Enum.Material.Neon
	p.Color = Color3.fromRGB(200, 230, 255)
	p.Size = Vector3.new(1.2, 70, 1.2)
	p.CFrame = CFrame.new(pos + Vector3.new(0, 35, 0))
	p.Parent = workspace
	local s = Instance.new("Sound")
	s.SoundId = "rbxassetid://1308580891"
	s.Volume = 1.2
	s.Parent = p
	s:Play()
	task.delay(0.22, function() p:Destroy() end)
end

local function meteor(pos, size)
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Ball
	p.Size = Vector3.new(size, size, size)
	p.Material = Enum.Material.Neon
	p.Color = Color3.fromRGB(255, 120, 40)
	p.CanCollide = true
	p.Position = pos + Vector3.new(0, 70, 0)
	p.Parent = workspace
	p.AssemblyLinearVelocity = Vector3.new(0, -170, 0)
	local done = false
	p.Touched:Connect(function(hit)
		if done or hit:IsDescendantOf(p) then return end
		done = true
		local e = Instance.new("Explosion")
		e.Position = p.Position
		e.BlastRadius = size * 2.5
		e.BlastPressure = 80000
		e.Parent = workspace
		p:Destroy()
	end)
	task.delay(9, function() if p.Parent then p:Destroy() end end)
end

local function tornado(plr, power)
	local root = getRoot(plr)
	if not root then return end
	local center = root.Position
	local radius = 11 + power / 10
	local dur = 6 + power / 40

	local visual = Instance.new("Part")
	visual.Shape = Enum.PartType.Cylinder
	visual.Size = Vector3.new(80, radius * 2, radius * 2)
	visual.CFrame = CFrame.new(center + Vector3.new(0, 40, 0)) * CFrame.Angles(0, 0, math.rad(90))
	visual.Anchored = true
	visual.CanCollide = false
	visual.CanQuery = false
	visual.Transparency = 0.6
	visual.Material = Enum.Material.ForceField
	visual.Color = Color3.fromRGB(140, 150, 170)
	visual.Parent = workspace

	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = "rbxassetid://241876428"
	emitter.Rate = 200
	emitter.Lifetime = NumberRange.new(1, 2)
	emitter.Speed = NumberRange.new(20, 45)
	emitter.SpreadAngle = Vector2.new(0, 360)
	emitter.Size = NumberSequence.new(2, 5)
	emitter.Parent = visual

	task.spawn(function()
		local t = 0
		while t < dur do
			local dt = task.wait(0.05)
			t += dt
			local c = getRoot(plr)
			if c then center = c.Position end
			visual.CFrame = CFrame.new(center + Vector3.new(0, 40, 0)) * CFrame.Angles(0, 0, math.rad(90))
			for _, part in ipairs(workspace:GetPartBoundsInRadius(center, radius, OverlapParams.new())) do
				if not isCharPart(part) and part.Anchored == false and part.Parent then
					local off = part.Position - center
					local flat = Vector3.new(off.X, 0, off.Z)
					local tangent = Vector3.new(-flat.Z, 0, flat.X).Unit
					part.AssemblyLinearVelocity = tangent * 40 + Vector3.new(0, 45, 0)
				end
			end
			for _, other in ipairs(Players:GetPlayers()) do
				local r = getRoot(other)
				if r and (r.Position - center).Magnitude < radius + 6 then
					local off = r.Position - center
					local flat = Vector3.new(off.X, 0, off.Z)
					r.AssemblyLinearVelocity = Vector3.new(-flat.Z, 0, flat.X).Unit * 35 + Vector3.new(0, 40, 0)
				end
			end
		end
		visual:Destroy()
	end)
end

local function tsunami(plr, power)
	local root = getRoot(plr)
	if not root then return end
	local dir = root.CFrame.LookVector
	dir = Vector3.new(dir.X, 0, dir.Z).Unit
	local perp = Vector3.new(-dir.Z, 0, dir.X)
	local center = root.Position
	local width = math.min(60, 12 + power / 3)
	local steps = 22 + math.floor(power / 8)

	for i = 0, steps do
		task.delay(i * 0.09, function()
			local base = center + dir * (i * 4)
			for w = -width, width, 4 do
				local p = Instance.new("Part")
				p.Size = Vector3.new(4, 14, 4)
				p.Anchored = true
				p.CanCollide = false
				p.Material = Enum.Material.Glass
				p.Color = Color3.fromRGB(60, 140, 255)
				p.Transparency = 0.45
				p.CFrame = CFrame.new(base + perp * w + Vector3.new(0, 5, 0))
				p.Parent = workspace
				task.delay(3.5, function()
					TweenService:Create(p, TweenInfo.new(0.6), { Transparency = 1 }):Play()
					task.delay(0.7, function() p:Destroy() end)
				end)
			end
		end)
	end
end

local function earthquake(plr, power)
	evState:FireClient(plr, { shake = true, duration = 4 + power / 40 })
	local root = getRoot(plr)
	if not root then return end
	local center = root.Position
	task.spawn(function()
		local t = 0
		while t < 4 + power / 40 do
			t += task.wait(0.15)
			for _ = 1, 3 do
				local pos = randOffset(center, 18 + power / 8)
				local p = Instance.new("Part")
				p.Size = Vector3.new(1, 1, 1)
				p.Anchored = true
				p.CanCollide = false
				p.CanQuery = false
				p.Material = Enum.Material.Slate
				p.Color = Color3.fromRGB(120, 110, 100)
				p.CFrame = CFrame.new(pos + Vector3.new(0, 0.5, 0))
				p.Parent = workspace
				task.delay(0.6, function() p:Destroy() end)
			end
		end
	end)
end

local function blizzard(plr, power)
	local root = getRoot(plr)
	if not root then return end
	local center = root.Position
	local radius = 20 + power / 4
	for _, other in ipairs(Players:GetPlayers()) do
		local r, hum = getRoot(other)
		if r and (r.Position - center).Magnitude < radius and hum then
			local old = hum.WalkSpeed
			hum.WalkSpeed = math.max(6, old * 0.45)
			task.delay(6, function() if hum.Parent then hum.WalkSpeed = old end end)
		end
	end
	task.spawn(function()
		for _ = 1, 60 do
			local pos = randOffset(center, radius) + Vector3.new(0, 12, 0)
			local p = Instance.new("Part")
			p.Size = Vector3.new(0.4, 0.4, 0.4)
			p.Anchored = true
			p.CanCollide = false
			p.CanQuery = false
			p.Material = Enum.Material.SmoothPlastic
			p.Color = Color3.fromRGB(230, 245, 255)
			p.CFrame = CFrame.new(pos)
			p.Parent = workspace
			TweenService:Create(p, TweenInfo.new(1.6), {
				CFrame = CFrame.new(pos - Vector3.new(18, 14, 0))
			}):Play()
			task.delay(1.7, function() p:Destroy() end)
			task.wait(0.04)
		end
	end)
end

local function gravity(plr, power)
	local root = getRoot(plr)
	if not root then return end
	local center = root.Position
	local radius = 16 + power / 3
	for _, other in ipairs(Players:GetPlayers()) do
		local r = getRoot(other)
		if r and (r.Position - center).Magnitude < radius then
			r.AssemblyLinearVelocity = Vector3.new(0, 55, 0)
		end
	end
	task.spawn(function()
		for _ = 1, 30 do
			local pos = randOffset(center, radius)
			local p = Instance.new("Part")
			p.Size = Vector3.new(0.6, 0.6, 0.6)
			p.Anchored = true
			p.CanCollide = false
			p.CanQuery = false
			p.Material = Enum.Material.Neon
			p.Color = Color3.fromRGB(190, 120, 255)
			p.CFrame = CFrame.new(pos)
			p.Parent = workspace
			TweenService:Create(p, TweenInfo.new(1.4), {
				CFrame = CFrame.new(pos + Vector3.new(0, 30, 0))
			}):Play()
			task.delay(1.5, function() p:Destroy() end)
			task.wait(0.05)
		end
	end)
end

local function volcano(plr, power)
	local root = getRoot(plr)
	if not root then return end
	local center = root.Position
	local n = 4 + math.floor(power / 14)
	for i = 1, n do
		task.delay(i * 0.35, function()
			local pos = randOffset(center, 8 + power / 8)
			local e = Instance.new("Explosion")
			e.Position = pos
			e.BlastRadius = 8
			e.BlastPressure = 60000
			e.Parent = workspace
			local lava = Instance.new("Part")
			lava.Size = Vector3.new(6, 0.4, 6)
			lava.Anchored = true
			lava.CanCollide = true
			lava.Material = Enum.Material.Neon
			lava.Color = Color3.fromRGB(255, 90, 20)
			lava.CFrame = CFrame.new(pos - Vector3.new(0, 0.5, 0))
			lava.Parent = workspace
		end)
	end
end

local DISASTERS = {
	rayos = function(plr, power)
		local root = getRoot(plr)
		if not root then return end
		local n = 5 + math.floor(power / 8)
		for i = 1, n do
			task.delay(i * 0.12, function()
				local r = getRoot(plr)
				if r then lightning(randOffset(r.Position, 6 + power / 5)) end
			end)
		end
	end,

	meteoros = function(plr, power)
		local root = getRoot(plr)
		if not root then return end
		local n = 7 + math.floor(power / 6)
		for i = 1, n do
			task.delay(i * 0.18, function()
				local r = getRoot(plr)
				if r then meteor(randOffset(r.Position, 12 + power / 4), math.random(2, 4) + power / 60) end
			end)
		end
	end,

	tornado = tornado,
	terremoto = earthquake,
	tsunami = tsunami,
	ventisca = blizzard,
	gravedad = gravity,
	volcan = volcano,

	apocalipsis = function(plr, power)
		DISASTERS.rayos(plr, power)
		task.delay(1.5, function() DISASTERS.meteoros(plr, power) end)
		task.delay(4, function() DISASTERS.tornado(plr, power) end)
		task.delay(9, function() DISASTERS.volcan(plr, power) end)
		task.delay(13, function() DISASTERS.gravedad(plr, power) end)
	end,
}

----------------------------------------------------------------
-- TP / LOOPGOTO
----------------------------------------------------------------
local function tpTo(plr, name)
	local target = Players:FindFirstChild(name)
	if not target then return end
	local myChar = plr.Character
	local tr = getRoot(target)
	if myChar and tr then
		myChar:PivotTo(tr.CFrame * CFrame.new(0, 0, 4))
	end
end

----------------------------------------------------------------
-- LOOP PRINCIPAL
----------------------------------------------------------------
RunService.Heartbeat:Connect(function(dt)
	for plr, s in pairs(STATE) do
		if s.blackhole then stepBlackHole(plr, s, dt) end
	end
end)

task.spawn(function()
	while true do
		task.wait(0.5)
		for plr, s in pairs(STATE) do
			if s.loop and s.saved then
				local target = Players:FindFirstChild(s.saved)
				if target and target.Character and plr.Character then
					local tr = getRoot(target)
					if tr then plr.Character:PivotTo(tr.CFrame * CFrame.new(0, 0, 4)) end
				end
			end
		end
	end
end)

----------------------------------------------------------------
-- ACCIONES
----------------------------------------------------------------
evAction.OnServerEvent:Connect(function(plr, action, a)
	local s = st(plr)

	if action == "disaster" then
		local d = DISASTERS[a]
		if d then d(plr, s.power) end

	elseif action == "setPower" then
		s.power = math.clamp(tonumber(a) or 60, 1, 200)
		sync(plr)

	elseif action == "setOrbit" then
		s.orbit = math.clamp(tonumber(a) or 6, 1, 100)
		sync(plr)

	elseif action == "fly" then
		s.fly = not s.fly
		if s.fly then funnyLoop(plr) end
		sync(plr)

	elseif action == "blackhole" then
		s.blackhole = not s.blackhole
		if s.blackhole then
			funnyLoop(plr)
		else
			releaseParts(s)
		end
		sync(plr)

	elseif action == "tp" then
		tpTo(plr, a)

	elseif action == "save" then
		if Players:FindFirstChild(a) then s.saved = a end
		sync(plr)

	elseif action == "loop" then
		s.loop = not s.loop
		sync(plr)
	end
end)

----------------------------------------------------------------
-- TOOL WEATHER MACHINE
----------------------------------------------------------------
local tool = Instance.new("Tool")
tool.Name = TOOL_NAME
tool.RequiresHandle = true
tool.CanBeDropped = false

local handle = Instance.new("Part")
handle.Name = "Handle"
handle.Size = Vector3.new(1, 1, 1)
handle.Material = Enum.Material.Neon
handle.Color = Color3.fromRGB(90, 200, 255)
handle.Parent = tool

tool.Parent = StarterPack

Players.PlayerAdded:Connect(function(plr)
	st(plr)
	sync(plr)

	local function hook(t)
		if t.Name == TOOL_NAME then
			t.Activated:Connect(function() evOpen:FireClient(plr) end)
		end
	end

	plr.Backpack.ChildAdded:Connect(hook)
	plr.CharacterAdded:Connect(function(char)
		char.ChildAdded:Connect(hook)
		local _, hum = getRoot(plr)
		if hum then
			task.delay(0.4, function() if STATE[plr] then sync(plr) end end)
		end
	end)
end)

for _, plr in ipairs(Players:GetPlayers()) do
	st(plr)
	sync(plr)
	plr.Backpack.ChildAdded:Connect(function(t)
		if t.Name == TOOL_NAME then
			t.Activated:Connect(function() evOpen:FireClient(plr) end)
		end
	end)
end

Players.PlayerRemoving:Connect(function(plr)
	local s = STATE[plr]
	if s then
		releaseParts(s)
		STATE[plr] = nil
	end
end)
-- ============================================================
--  NERDEN CLIENT - GUI + Fly
--  Poné este LocalScript en StarterPlayerScripts
-- ============================================================
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local plr = Players.LocalPlayer
local remotes = RS:WaitForChild("NerdenRemotes")
local evAction = remotes:WaitForChild("Action")
local evOpen = remotes:WaitForChild("Open")
local evState = remotes:WaitForChild("State")

local ACCENT = Color3.fromRGB(90, 200, 255)
local BG = Color3.fromRGB(18, 20, 26)
local OPEN_KEY = Enum.KeyCode.G

local state = { power = 60, orbit = 6, fly = false, blackhole = false, loop = false, saved = nil }

----------------------------------------------------------------
-- HELPERS
----------------------------------------------------------------
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end

local function corner(o, r)
	new("UICorner", { CornerRadius = UDim.new(0, r) }, o)
	return o
end

local function makeButton(parent, text, height)
	local b = new("TextButton", {
		Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = Color3.fromRGB(30, 34, 44),
		Text = text,
		TextColor3 = Color3.fromRGB(235, 240, 250),
		TextSize = 14,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = true,
		BorderSizePixel = 0,
	}, parent)
	corner(b, 6)
	new("UIStroke", { Color = ACCENT, Transparency = 0.75, Thickness = 1 }, b)
	return b
end

local function makeSlider(parent, labelText, min, max, default, onChange)
	local holder = new("Frame", {
		Size = UDim2.new(1, 0, 0, 46),
		BackgroundTransparency = 1,
	}, parent)

	new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		Text = labelText .. ": " .. tostring(default),
		TextColor3 = Color3.fromRGB(190, 200, 215),
		TextSize = 12,
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, holder).Name = "Label"

	local track = new("Frame", {
		Size = UDim2.new(1, -8, 0, 8),
		Position = UDim2.new(0, 4, 0, 30),
		BackgroundColor3 = Color3.fromRGB(45, 50, 62),
		BorderSizePixel = 0,
	}, holder)
	corner(track, 4)

	local fill = new("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = ACCENT,
		BorderSizePixel = 0,
	}, track)
	corner(fill, 4)

	local knob = new("Frame", {
		Size = UDim2.fromOffset(14, 14),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		BackgroundColor3 = Color3.fromRGB(240, 250, 255),
		BorderSizePixel = 0,
	}, track)
	corner(knob, 7)

	local value = default
	local dragging = false

	local function apply(v, fire)
		value = math.clamp(math.floor(v + 0.5), min, max)
		local alpha = (value - min) / (max - min)
		fill.Size = UDim2.new(alpha, 0, 1, 0)
		knob.Position = UDim2.new(alpha, 0, 0.5, 0)
		holder.Label.Text = labelText .. ": " .. tostring(value)
		if fire then onChange(value) end
	end

	local function fromX(x)
		local rel = (x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X)
		apply(min + (max - min) * math.clamp(rel, 0, 1), true)
	end

	track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			fromX(input.Position.X)
		end
	end)

	UIS.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			fromX(input.Position.X)
		end
	end)

	UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	apply(default, false)
	return holder, function(v) apply(v, false) end
end

----------------------------------------------------------------
-- GUI
----------------------------------------------------------------
local gui = new("ScreenGui", {
	Name = "NerdenGUI",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 999,
}, plr:WaitForChild("PlayerGui"))

local main = new("Frame", {
	Size = UDim2.fromOffset(330, 480),
	Position = UDim2.new(0.5, -165, 0.5, -240),
	BackgroundColor3 = BG,
	BorderSizePixel = 0,
	Visible = false,
}, gui)
corner(main, 10)
new("UIStroke", { Color = ACCENT, Thickness = 1.5, Transparency = 0.4 }, main)

local bar = new("Frame", {
	Size = UDim2.new(1, 0, 0, 34),
	BackgroundColor3 = Color3.fromRGB(28, 32, 42),
	BorderSizePixel = 0,
}, main)
corner(bar, 10)

new("TextLabel", {
	Size = UDim2.new(1, -40, 1, 0),
	Position = UDim2.fromOffset(12, 0),
	BackgroundTransparency = 1,
	Text = "NERDEN GUI",
	TextColor3 = ACCENT,
	TextSize = 16,
	Font = Enum.Font.GothamBlack,
	TextXAlignment = Enum.TextXAlignment.Left,
}, bar)

local closeBtn = new("TextButton", {
	Size = UDim2.fromOffset(28, 28),
	Position = UDim2.new(1, -32, 0, 3),
	BackgroundColor3 = Color3.fromRGB(200, 60, 60),
	Text = "X",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 14,
	Font = Enum.Font.GothamBold,
	BorderSizePixel = 0,
}, bar)
corner(closeBtn, 6)
closeBtn.MouseButton1Click:Connect(function() main.Visible = false end)

-- arrastre de la ventana
local draggingWin = false
bar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		draggingWin = true
	end
end)
UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		draggingWin = false
	end
end)
UIS.InputChanged:Connect(function(input)
	if draggingWin and (input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Delta
		main.Position = UDim2.new(
			main.Position.X.Scale, main.Position.X.Offset + delta.X,
			main.Position.Y.Scale, main.Position.Y.Offset + delta.Y
		)
	end
end)

local content = new("ScrollingFrame", {
	Size = UDim2.new(1, -20, 1, -46),
	Position = UDim2.fromOffset(10, 40),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = ACCENT,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, main)
new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, content)

local function addButton(text, height)
	return makeButton(content, text, height or 32)
end

local btnDisasters = addButton("DESASTRES NATURALES", 34)

local powerHolder = new("Frame", { Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1 }, content)
local orbitHolder = new("Frame", { Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1 }, content)

local powerHolderReal = makeSlider(powerHolder, "POTENCIA", 1, 200, state.power, function(v)
	state.power = v
	evAction:FireServer("setPower", v)
end)
powerHolderReal.Parent = powerHolder

local orbitHolderReal = makeSlider(orbitHolder, "DISTANCIA DE ÓRBITA", 1, 100, state.orbit, function(v)
	state.orbit = v
	evAction:FireServer("setOrbit", v)
end)
orbitHolderReal.Parent = orbitHolder

local btnFly = addButton("FLY: OFF")
local btnBlackHole = addButton("BLACK HOLE: OFF")
local btnTp = addButton("TP A JUGADOR")
local btnSave = addButton("GUARDAR OBJETIVO")
local btnLoop = addButton("LOOPGOTO: OFF")

local function refresh()
	btnFly.Text = "FLY: " .. (state.fly and "ON" or "OFF")
	btnBlackHole.Text = "BLACK HOLE: " .. (state.blackhole and "ON" or "OFF")
	btnLoop.Text = "LOOPGOTO: " .. (state.loop and "ON" or "OFF") ..
		(state.saved and ("  →  " .. state.saved) or "")
end

----------------------------------------------------------------
-- PANELES
----------------------------------------------------------------
local panel = new("Frame", {
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundColor3 = BG,
	BorderSizePixel = 0,
	Visible = false,
}, main)
corner(panel, 10)

local panelTitle = new("TextLabel", {
	Size = UDim2.new(1, -20, 0, 30),
	Position = UDim2.fromOffset(10, 6),
	BackgroundTransparency = 1,
	Text = "",
	TextColor3 = ACCENT,
	TextSize = 15,
	Font = Enum.Font.GothamBlack,
	TextXAlignment = Enum.TextXAlignment.Left,
}, panel)

local panelList = new("ScrollingFrame", {
	Size = UDim2.new(1, -20, 1, -80),
	Position = UDim2.fromOffset(10, 40),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = ACCENT,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(0, 0, 0, 0),
}, panel)
new("UIListLayout", { Padding = UDim.new(0, 6) }, panelList)

local backBtn = new("TextButton", {
	Size = UDim2.new(1, -20, 0, 30),
	Position = UDim2.new(0, 10, 1, -38),
	BackgroundColor3 = Color3.fromRGB(40, 44, 55),
	Text = "VOLVER",
	TextColor3 = Color3.fromRGB(220, 230, 240),
	TextSize = 13,
	Font = Enum.Font.GothamBold,
	BorderSizePixel = 0,
}, panel)
corner(backBtn, 6)
backBtn.MouseButton1Click:Connect(function() panel.Visible = false end)

local function clearPanel()
	for _, c in ipairs(panelList:GetChildren()) do
		if c:IsA("TextButton") then c:Destroy() end
	end
end

local DISASTERS = {
	{ "rayos", "TORMENTA DE RAYOS" },
	{ "meteoros", "LLUVIA DE METEOROS" },
	{ "tornado", "TORNADO" },
	{ "terremoto", "TERREMOTO" },
	{ "tsunami", "TSUNAMI" },
	{ "ventisca", "VENTISCA" },
	{ "gravedad", "INVERSIÓN DE GRAVEDAD" },
	{ "volcan", "ERUPCIÓN VOLCÁNICA" },
	{ "apocalipsis", "APOCALIPSIS" },
}

btnDisasters.MouseButton1Click:Connect(function()
	clearPanel()
	panelTitle.Text = "DESASTRES  (potencia " .. state.power .. ")"
	for _, d in ipairs(DISASTERS) do
		local b = makeButton(panelList, d[2], 32)
		b.MouseButton1Click:Connect(function()
			evAction:FireServer("disaster", d[1])
		end)
	end
	panel.Visible = true
end)

local function openPlayerPanel(title, onPick)
	clearPanel()
	panelTitle.Text = title
	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= plr then
			local b = makeButton(panelList, other.Name, 30)
			b.MouseButton1Click:Connect(function()
				onPick(other.Name)
				panel.Visible = false
			end)
		end
	end
	if #panelList:GetChildren() <= 1 then
		local l = new("TextLabel", {
			Size = UDim2.new(1, 0, 0, 30),
			BackgroundTransparency = 1,
			Text = "No hay otros jugadores",
			TextColor3 = Color3.fromRGB(200, 90, 90),
			TextSize = 13,
			Font = Enum.Font.Gotham,
		}, panelList)
		l.Name = "Aviso"
	end
	panel.Visible = true
end

btnTp.MouseButton1Click:Connect(function()
	openPlayerPanel("TELEPORT", function(name)
		evAction:FireServer("tp", name)
	end)
end)

btnSave.MouseButton1Click:Connect(function()
	openPlayerPanel("GUARDAR OBJETIVO", function(name)
		state.saved = name
		evAction:FireServer("save", name)
		refresh()
	end)
end)

----------------------------------------------------------------
-- BOTONES DE ESTADO
----------------------------------------------------------------
btnFly.MouseButton1Click:Connect(function()
	state.fly = not state.fly
	evAction:FireServer("fly")
	refresh()
end)

btnBlackHole.MouseButton1Click:Connect(function()
	state.blackhole = not state.blackhole
	evAction:FireServer("blackhole")
	refresh()
end)

btnLoop.MouseButton1Click:Connect(function()
	state.loop = not state.loop
	evAction:FireServer("loop")
	refresh()
end)

----------------------------------------------------------------
-- SYNC DESDE EL SERVER
----------------------------------------------------------------
evState.OnClientEvent:Connect(function(data)
	if data.shake then return end
	for k, v in pairs(data) do
		if state[k] ~= nil then state[k] = v end
	end
	refresh()
end)

----------------------------------------------------------------
-- FLY
----------------------------------------------------------------
local flying = false
local bv, bg, flyConn

local function stopFly()
	flying = false
	if flyConn then flyConn:Disconnect() flyConn = nil end
	if bv then bv:Destroy() bv = nil end
	if bg then bg:Destroy() bg = nil end
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then hum.PlatformStand = false end
end

local function startFly()
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not hrp then return end

	flying = true
	hum.PlatformStand = true

	bv = new("BodyVelocity", { MaxForce = Vector3.new(1e5, 1e5, 1e5), Velocity = Vector3.zero, Parent = hrp })
	bg = new("BodyGyro", { MaxTorque = Vector3.new(1e5, 1e5, 1e5), P = 4000, D = 400, Parent = hrp })

	flyConn = RunService.RenderStepped:Connect(function()
		local cam = workspace.CurrentCamera
		if not cam or not hrp.Parent then return end
		local dir = Vector3.zero
		if UIS:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
		if UIS:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
		if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
		if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then dir -= Vector3.yAxis end
		if dir.Magnitude > 0 then dir = dir.Unit end
		bv.Velocity = dir * (30 + state.power * 0.6)
		bg.CFrame = cam.CFrame
	end)
end

task.spawn(function()
	while true do
		task.wait(0.2)
		if state.fly and not flying then startFly() end
		if not state.fly and flying then stopFly() end
	end
end)

plr.CharacterAdded:Connect(function()
	if flying then stopFly() end
end)

----------------------------------------------------------------
-- ABRIR / CERRAR
----------------------------------------------------------------
local function toggleGui()
	main.Visible = not main.Visible
	panel.Visible = false
end

evOpen.OnClientEvent:Connect(function()
	main.Visible = true
	panel.Visible = false
end)

UIS.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == OPEN_KEY then toggleGui() end
end)

refresh()
