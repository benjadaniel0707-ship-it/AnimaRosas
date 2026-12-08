--============================================================
--  NERDEN GUI - Weather Machine  (Delta X / client-side)
--  Desastres · Black Hole · Fly · TP · Loopgoto
--============================================================
if not game:IsLoaded() then game.Loaded:Wait() end

-- limpiar ejecución anterior
if getgenv and getgenv().NerdenGUI then
	pcall(function() getgenv().NerdenGUI() end)
end

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local plr = Players.LocalPlayer
local playerGui = plr:WaitForChild("PlayerGui")

local ACCENT = Color3.fromRGB(90, 200, 255)
local BG = Color3.fromRGB(18, 20, 26)
local OPEN_KEY = Enum.KeyCode.G
local MAX_PARTS = 200

local state = { power = 60, orbit = 6, fly = false, blackhole = false, loop = false, saved = nil, parts = {}, set = {} }
local conns = {}
local function track(c) table.insert(conns, c) return c end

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

local function getRoot()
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

local function spawnLocalPart(size, color, material, cframe, anchored)
	local p = Instance.new("Part")
	p.Size = size
	p.Color = color
	p.Material = material
	p.Anchored = anchored ~= false
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CFrame = cframe
	p.Parent = workspace
	return p
end

----------------------------------------------------------------
-- GUI
----------------------------------------------------------------
local gui = new("ScreenGui", {
	Name = "NerdenGUI",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 9999,
}, playerGui)

-- botón flotante
local toggle = new("TextButton", {
	Size = UDim2.fromOffset(96, 30),
	Position = UDim2.new(0, 14, 0, 90),
	BackgroundColor3 = BG,
	Text = "NERDEN GUI",
	TextColor3 = ACCENT,
	TextSize = 13,
	Font = Enum.Font.GothamBlack,
	BorderSizePixel = 0,
	AutoButtonColor = true,
}, gui)
corner(toggle, 8)
new("UIStroke", { Color = ACCENT, Thickness = 1.2, Transparency = 0.3 }, toggle)

local main = new("Frame", {
	Size = UDim2.fromOffset(330, 490),
	Position = UDim2.new(0.5, -165, 0.5, -245),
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
	Size = UDim2.new(1, -44, 1, 0),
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
	TextColor3 = Color3.new(1, 1, 1),
	TextSize = 14,
	Font = Enum.Font.GothamBold,
	BorderSizePixel = 0,
}, bar)
corner(closeBtn, 6)
closeBtn.MouseButton1Click:Connect(function() main.Visible = false end)
toggle.MouseButton1Click:Connect(function()
	main.Visible = not main.Visible
	panel.Visible = false
end)

-- arrastre
local dragWin = false
bar.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		dragWin = true
	end
end)
track(UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		dragWin = false
	end
end))
track(UIS.InputChanged:Connect(function(i)
	if dragWin and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		main.Position = UDim2.new(
			main.Position.X.Scale, main.Position.X.Offset + i.Delta.X,
			main.Position.Y.Scale, main.Position.Y.Offset + i.Delta.Y
		)
	end
end))

local content = new("ScrollingFrame", {
	Size = UDim2.new(1, -20, 1, -46),
	Position = UDim2.fromOffset(10, 40),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = ACCENT,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(0, 0, 0, 0),
}, main)
new("UIListLayout", { Padding = UDim.new(0, 6) }, content)

local function makeButton(parent, text, h)
	local b = new("TextButton", {
		Size = UDim2.new(1, 0, 0, h or 32),
		BackgroundColor3 = Color3.fromRGB(30, 34, 44),
		Text = text,
		TextColor3 = Color3.fromRGB(235, 240, 250),
		TextSize = 14,
		Font = Enum.Font.GothamBold,
		BorderSizePixel = 0,
		AutoButtonColor = true,
	}, parent)
	corner(b, 6)
	new("UIStroke", { Color = ACCENT, Transparency = 0.75, Thickness = 1 }, b)
	return b
end

local function makeSlider(parent, label, min, max, default, onChange)
	local holder = new("Frame", { Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1 }, parent)

	local lbl = new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		Text = label .. ": " .. tostring(default),
		TextColor3 = Color3.fromRGB(190, 200, 215),
		TextSize = 12,
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, holder)

	local trackF = new("Frame", {
		Size = UDim2.new(1, -8, 0, 8),
		Position = UDim2.new(0, 4, 0, 30),
		BackgroundColor3 = Color3.fromRGB(45, 50, 62),
		BorderSizePixel = 0,
	}, holder)
	corner(trackF, 4)

	local fill = new("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = ACCENT, BorderSizePixel = 0 }, trackF)
	corner(fill, 4)

	local knob = new("Frame", {
		Size = UDim2.fromOffset(14, 14),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		BackgroundColor3 = Color3.fromRGB(240, 250, 255),
		BorderSizePixel = 0,
	}, trackF)
	corner(knob, 7)

	local dragging = false

	local function apply(v, fire)
		v = math.clamp(math.floor(v + 0.5), min, max)
		local a = (v - min) / (max - min)
		fill.Size = UDim2.new(a, 0, 1, 0)
		knob.Position = UDim2.new(a, 0, 0.5, 0)
		lbl.Text = label .. ": " .. tostring(v)
		if fire then onChange(v) end
	end

	local function fromX(x)
		local rel = (x - trackF.AbsolutePosition.X) / math.max(1, trackF.AbsoluteSize.X)
		apply(min + (max - min) * math.clamp(rel, 0, 1), true)
	end

	trackF.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			fromX(i.Position.X)
		end
	end)
	track(UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			fromX(i.Position.X)
		end
	end))
	track(UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))

	apply(default, false)
	return holder
end

makeSlider(content, "POTENCIA", 1, 200, state.power, function(v) state.power = v end)
makeSlider(content, "DISTANCIA DE ÓRBITA", 1, 100, state.orbit, function(v) state.orbit = v end)

local btnDisasters = makeButton(content, "DESASTRES NATURALES", 34)
local btnFly = makeButton(content, "FLY: OFF")
local btnBlackHole = makeButton(content, "BLACK HOLE: OFF")
local btnTp = makeButton(content, "TP A JUGADOR")
local btnSave = makeButton(content, "GUARDAR OBJETIVO")
local btnLoop = makeButton(content, "LOOPGOTO: OFF")

local function refresh()
	btnFly.Text = "FLY: " .. (state.fly and "ON" or "OFF")
	btnBlackHole.Text = "BLACK HOLE: " .. (state.blackhole and "ON" or "OFF")
	btnLoop.Text = "LOOPGOTO: " .. (state.loop and "ON" or "OFF") .. (state.saved and ("  →  " .. state.saved) or "")
end

----------------------------------------------------------------
-- PANEL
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

----------------------------------------------------------------
-- DESASTRES
----------------------------------------------------------------
local function lightning(pos)
	local p = spawnLocalPart(Vector3.new(1.2, 70, 1.2), Color3.fromRGB(200, 230, 255), Enum.Material.Neon, CFrame.new(pos + Vector3.new(0, 35, 0)))
	local s = new("Sound", { SoundId = "rbxassetid://1308580891", Volume = 1.2 }, p)
	s:Play()
	task.delay(0.22, function() p:Destroy() end)
end

local function meteor(pos, size)
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Ball
	p.Size = Vector3.new(size, size, size)
	p.Material = Enum.Material.Neon
	p.Color = Color3.fromRGB(255, 120, 40)
	p.CanCollide = false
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

local function tornado(power)
	local root = getRoot()
	if not root then return end
	local center = root.Position
	local radius = 11 + power / 10
	local dur = 6 + power / 40

	local visual = spawnLocalPart(Vector3.new(80, radius * 2, radius * 2), Color3.fromRGB(140, 150, 170), Enum.Material.ForceField,
		CFrame.new(center + Vector3.new(0, 40, 0)) * CFrame.Angles(0, 0, math.rad(90)))
	visual.Shape = Enum.PartType.Cylinder
	visual.Transparency = 0.6

	local emitter = new("ParticleEmitter", {
		Texture = "rbxassetid://241876428",
		Rate = 200,
		Lifetime = NumberRange.new(1, 2),
		Speed = NumberRange.new(20, 45),
		SpreadAngle = Vector2.new(0, 360),
		Size = NumberSequence.new(2, 5),
	}, visual)

	task.spawn(function()
		local t = 0
		while t < dur do
			local dt = task.wait(0.05)
			t += dt
			local r = getRoot()
			if r then center = r.Position end
			visual.CFrame = CFrame.new(center + Vector3.new(0, 40, 0)) * CFrame.Angles(0, 0, math.rad(90))
			for _, part in ipairs(workspace:GetPartBoundsInRadius(center, radius, OverlapParams.new())) do
				if not isCharPart(part) and part.Anchored == false and part.Parent then
					local off = part.Position - center
					local flat = Vector3.new(off.X, 0, off.Z)
					if flat.Magnitude > 0.1 then
						part.AssemblyLinearVelocity = Vector3.new(-flat.Z, 0, flat.X).Unit * 40 + Vector3.new(0, 45, 0)
					end
				end
			end
			local r2 = getRoot()
			if r2 and (r2.Position - center).Magnitude < radius + 6 then
				local off = r2.Position - center
				local flat = Vector3.new(off.X, 0, off.Z)
				if flat.Magnitude > 0.1 then
					r2.AssemblyLinearVelocity = Vector3.new(-flat.Z, 0, flat.X).Unit * 35 + Vector3.new(0, 40, 0)
				end
			end
		end
		visual:Destroy()
	end)
end

local function tsunami(power)
	local root = getRoot()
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
				local p = spawnLocalPart(Vector3.new(4, 14, 4), Color3.fromRGB(60, 140, 255), Enum.Material.Glass, CFrame.new(base + perp * w + Vector3.new(0, 5, 0)))
				p.Transparency = 0.45
				task.delay(3.5, function()
					TweenService:Create(p, TweenInfo.new(0.6), { Transparency = 1 }):Play()
					task.delay(0.7, function() p:Destroy() end)
				end)
			end
		end)
	end
end

local function earthquake(power)
	local root = getRoot()
	if not root then return end
	local center = root.Position
	task.spawn(function()
		local t = 0
		while t < 4 + power / 40 do
			t += task.wait(0.15)
			for _ = 1, 3 do
				local pos = randOffset(center, 18 + power / 8)
				local p = spawnLocalPart(Vector3.new(1, 1, 1), Color3.fromRGB(120, 110, 100), Enum.Material.Slate, CFrame.new(pos + Vector3.new(0, 0.5, 0)))
				task.delay(0.6, function() p:Destroy() end)
			end
		end
	end)
end

local function blizzard(power)
	local root = getRoot()
	if not root then return end
	local center = root.Position
	local radius = 20 + power / 4
	local _, hum = getRoot()
	if hum then
		local old = hum.WalkSpeed
		hum.WalkSpeed = math.max(6, old * 0.45)
		task.delay(6, function() if hum.Parent then hum.WalkSpeed = old end end)
	end
	task.spawn(function()
		for _ = 1, 60 do
			local pos = randOffset(center, radius) + Vector3.new(0, 12, 0)
			local p = spawnLocalPart(Vector3.new(0.4, 0.4, 0.4), Color3.fromRGB(230, 245, 255), Enum.Material.SmoothPlastic, CFrame.new(pos))
			TweenService:Create(p, TweenInfo.new(1.6), { CFrame = CFrame.new(pos - Vector3.new(18, 14, 0)) }):Play()
			task.delay(1.7, function() p:Destroy() end)
			task.wait(0.04)
		end
	end)
end

local function gravity(power)
	local root = getRoot()
	if not root then return end
	local center = root.Position
	local radius = 16 + power / 3
	for _, other in ipairs(Players:GetPlayers()) do
		local r = other.Character and other.Character:FindFirstChild("HumanoidRootPart")
		if r and (r.Position - center).Magnitude < radius then
			r.AssemblyLinearVelocity = Vector3.new(0, 55, 0)
		end
	end
	task.spawn(function()
		for _ = 1, 30 do
			local pos = randOffset(center, radius)
			local p = spawnLocalPart(Vector3.new(0.6, 0.6, 0.6), Color3.fromRGB(190, 120, 255), Enum.Material.Neon, CFrame.new(pos))
			TweenService:Create(p, TweenInfo.new(1.4), { CFrame = CFrame.new(pos + Vector3.new(0, 30, 0)) }):Play()
			task.delay(1.5, function() p:Destroy() end)
			task.wait(0.05)
		end
	end)
end

local function volcano(power)
	local root = getRoot()
	if not root then return end
	local center = root.Position
	for i = 1, 4 + math.floor(power / 14) do
		task.delay(i * 0.35, function()
			local pos = randOffset(center, 8 + power / 8)
			local e = Instance.new("Explosion")
			e.Position = pos
			e.BlastRadius = 8
			e.BlastPressure = 60000
			e.Parent = workspace
			spawnLocalPart(Vector3.new(6, 0.4, 6), Color3.fromRGB(255, 90, 20), Enum.Material.Neon, CFrame.new(pos - Vector3.new(0, 0.5, 0)))
		end)
	end
end

local DISASTERS = {
	{ "rayos", "TORMENTA DE RAYOS", function(power)
		local root = getRoot()
		if not root then return end
		for i = 1, 5 + math.floor(power / 8) do
			task.delay(i * 0.12, function()
				local r = getRoot()
				if r then lightning(randOffset(r.Position, 6 + power / 5)) end
			end)
		end
	end },
	{ "meteoros", "LLUVIA DE METEOROS", function(power)
		local root = getRoot()
		if not root then return end
		for i = 1, 7 + math.floor(power / 6) do
			task.delay(i * 0.18, function()
				local r = getRoot()
				if r then meteor(randOffset(r.Position, 12 + power / 4), math.random(2, 4) + power / 60) end
			end)
		end
	end },
	{ "tornado", "TORNADO", tornado },
	{ "terremoto", "TERREMOTO", earthquake },
	{ "tsunami", "TSUNAMI", tsunami },
	{ "ventisca", "VENTISCA", blizzard },
	{ "gravedad", "INVERSIÓN DE GRAVEDAD", gravity },
	{ "volcan", "ERUPCIÓN VOLCÁNICA", volcano },
	{ "apocalipsis", "APOCALIPSIS", function(power)
		local rayos, meteoros, volcan = DISASTERS[1][3], DISASTERS[2][3], DISASTERS[8][3]
		rayos(power)
		task.delay(1.5, function() meteoros(power) end)
		task.delay(4, function() tornado(power) end)
		task.delay(9, function() volcan(power) end)
		task.delay(13, function() gravity(power) end)
	end },
}

btnDisasters.MouseButton1Click:Connect(function()
	clearPanel()
	panelTitle.Text = "DESASTRES  (potencia " .. state.power .. ")"
	for _, d in ipairs(DISASTERS) do
		local b = makeButton(panelList, d[2], 32)
		b.MouseButton1Click:Connect(function()
			d[3](state.power)
		end)
	end
	panel.Visible = true
end)

----------------------------------------------------------------
-- TP / GUARDAR / LOOPGOTO
----------------------------------------------------------------
local function openPlayerPanel(title, onPick)
	clearPanel()
	panelTitle.Text = title
	local any = false
	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= plr then
			any = true
			local b = makeButton(panelList, other.Name, 30)
			b.MouseButton1Click:Connect(function()
				onPick(other.Name)
				panel.Visible = false
			end)
		end
	end
	if not any then
		new("TextLabel", {
			Size = UDim2.new(1, 0, 0, 30),
			BackgroundTransparency = 1,
			Text = "No hay otros jugadores",
			TextColor3 = Color3.fromRGB(200, 90, 90),
			TextSize = 13,
			Font = Enum.Font.Gotham,
		}, panelList)
	end
	panel.Visible = true
end

btnTp.MouseButton1Click:Connect(function()
	openPlayerPanel("TELEPORT", function(name)
		local target = Players:FindFirstChild(name)
		local char = plr.Character
		local tr = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
		if char and tr then char:PivotTo(tr.CFrame * CFrame.new(0, 0, 4)) end
	end)
end)

btnSave.MouseButton1Click:Connect(function()
	openPlayerPanel("GUARDAR OBJETIVO", function(name)
		state.saved = name
		refresh()
	end)
end)

btnFly.MouseButton1Click:Connect(function()
	state.fly = not state.fly
	refresh()
end)

btnBlackHole.MouseButton1Click:Connect(function()
	state.blackhole = not state.blackhole
	if not state.blackhole then
		for _, e in ipairs(state.parts) do
			if e.part and e.part.Parent then e.part.CanCollide = e.collide end
		end
		state.parts = {}
		state.set = {}
	end
	refresh()
end)

btnLoop.MouseButton1Click:Connect(function()
	if not state.saved then
		openPlayerPanel("PRIMERO GUARDÁ UN OBJETIVO", function(name)
			state.saved = name
			state.loop = true
			refresh()
		end)
		return
	end
	state.loop = not state.loop
	refresh()
end)

task.spawn(function()
	while gui.Parent do
		task.wait(0.5)
		if state.loop and state.saved then
			local target = Players:FindFirstChild(state.saved)
			local char = plr.Character
			local tr = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
			if char and tr then char:PivotTo(tr.CFrame * CFrame.new(0, 0, 4)) end
		end
	end
end)

----------------------------------------------------------------
-- FLY
----------------------------------------------------------------
local flying, bv, bg, flyConn = false, nil, nil, nil

local function stopFly()
	flying = false
	if flyConn then flyConn:Disconnect() flyConn = nil end
	if bv then bv:Destroy() bv = nil end
	if bg then bg:Destroy() bg = nil end
	local _, hum = getRoot()
	if hum then hum.PlatformStand = false end
end

local function startFly()
	local hrp, hum = getRoot()
	if not hrp or not hum then return end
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

track(RunService.Heartbeat:Connect(function()
	if state.fly and not flying then startFly() end
	if not state.fly and flying then stopFly() end
end))

plr.CharacterAdded:Connect(function()
	if flying then stopFly() end
end)

----------------------------------------------------------------
-- BLACK HOLE
----------------------------------------------------------------
track(RunService.Heartbeat:Connect(function(dt)
	if not state.blackhole then return end
	local root = getRoot()
	if not root then return end
	local center = root.Position
	local radius = 8 + state.power * 0.28
	local budget = 1 + math.floor(state.power / 25)
	local spin = 1.2 + state.power / 28

	if #state.parts < MAX_PARTS then
		local grabbed = 0
		for _, part in ipairs(workspace:GetPartBoundsInRadius(center, radius, OverlapParams.new())) do
			if grabbed >= budget or #state.parts >= MAX_PARTS then break end
			if part.Anchored == false and part.Parent and not isCharPart(part) and not state.set[part] then
				state.set[part] = true
				local off = part.Position - center
				table.insert(state.parts, {
					part = part,
					angle = math.atan2(off.Z, off.X),
					r = Vector2.new(off.X, off.Z).Magnitude,
					h = off.Y,
					collide = part.CanCollide,
				})
				part.CanCollide = false
				grabbed += 1
			end
		end
	end

	local i = 1
	while i <= #state.parts do
		local e = state.parts[i]
		if not e.part or not e.part.Parent then
			table.remove(state.parts, i)
		else
			e.angle += spin * dt
			e.r += (state.orbit - e.r) * 0.12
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
end))

----------------------------------------------------------------
-- ANIMACIONES GRACIOSAS
----------------------------------------------------------------
local EMOTES = {
	"rbxassetid://507770239",
	"rbxassetid://507770453",
	"rbxassetid://507771019",
	"rbxassetid://507770818",
	"rbxassetid://507770677",
	"rbxassetid://507770924",
}

task.spawn(function()
	while gui.Parent do
		task.wait(1.6)
		if state.fly or state.blackhole then
			local _, hum = getRoot()
			local animator = hum and hum:FindFirstChildOfClass("Animator")
			if animator then
				local a = Instance.new("Animation")
				a.AnimationId = EMOTES[math.random(1, #EMOTES)]
				local ok, tr = pcall(function() return animator:LoadAnimation(a) end)
				if ok and tr then
					tr:Play()
					task.delay(2, function() if tr.IsPlaying then tr:Stop() end end)
				end
			end
		end
	end
end)

----------------------------------------------------------------
-- TECLA
----------------------------------------------------------------
track(UIS.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == OPEN_KEY then
		main.Visible = not main.Visible
		panel.Visible = false
	end
end))

----------------------------------------------------------------
-- CLEANUP
----------------------------------------------------------------
getgenv().NerdenGUI = function()
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	stopFly()
	for _, e in ipairs(state.parts) do
		if e.part and e.part.Parent then e.part.CanCollide = e.collide end
	end
	gui:Destroy()
	getgenv().NerdenGUI = nil
end

refresh()
print("[Nerden GUI] cargado - tecla G o botón flotante")
