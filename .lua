-- POWERS NATURAL FISICS
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer

-- Quitar GUI anterior si existe
local guiParent = (gethui and gethui()) or player:WaitForChild("PlayerGui")
local old = guiParent:FindFirstChild("PowersNaturalFisics")
if old then old:Destroy() end

-- Intentar ampliar el radio de simulación (para controlar más bloques)
pcall(function()
	if sethiddenproperty then
		sethiddenproperty(player, "SimulationRadius", math.huge)
		sethiddenproperty(player, "MaxSimulationRadius", math.huge)
	end
end)

----------------------------------------------------------------
-- ESTADO
----------------------------------------------------------------
local active = false
local power = 50 -- 0 a 100
local controlled = {} -- [part] = {att = Attachment, ao = AlignPosition, offset, speed, angle}
local connection

----------------------------------------------------------------
-- GUI
----------------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "PowersNaturalFisics"
gui.ResetOnSpawn = false
gui.Parent = guiParent

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 280, 0, 190)
frame.Position = UDim2.new(0.5, -140, 0.4, 0)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke", frame)
stroke.Color = Color3.fromRGB(0, 200, 255)
stroke.Thickness = 2

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 0, 36)
title.Position = UDim2.new(0, 10, 0, 4)
title.BackgroundTransparency = 1
title.Text = "POWERS NATURAL FISICS"
title.TextColor3 = Color3.fromRGB(0, 220, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 17
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -34, 0, 8)
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.Parent = frame
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)

local attractBtn = Instance.new("TextButton")
attractBtn.Size = UDim2.new(1, -30, 0, 46)
attractBtn.Position = UDim2.new(0, 15, 0, 48)
attractBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 220)
attractBtn.Text = "Atraer bloques"
attractBtn.TextColor3 = Color3.new(1, 1, 1)
attractBtn.Font = Enum.Font.GothamBold
attractBtn.TextSize = 18
attractBtn.Parent = frame
Instance.new("UICorner", attractBtn).CornerRadius = UDim.new(0, 10)

local powerLabel = Instance.new("TextLabel")
powerLabel.Size = UDim2.new(1, -30, 0, 24)
powerLabel.Position = UDim2.new(0, 15, 0, 108)
powerLabel.BackgroundTransparency = 1
powerLabel.Text = "Potencia: 50%"
powerLabel.TextColor3 = Color3.new(1, 1, 1)
powerLabel.Font = Enum.Font.GothamBold
powerLabel.TextSize = 15
powerLabel.TextXAlignment = Enum.TextXAlignment.Left
powerLabel.Parent = frame

local bar = Instance.new("Frame")
bar.Size = UDim2.new(1, -30, 0, 14)
bar.Position = UDim2.new(0, 15, 0, 140)
bar.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
bar.BorderSizePixel = 0
bar.Parent = frame
Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

local fill = Instance.new("Frame")
fill.Size = UDim2.new(0.5, 0, 1, 0)
fill.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
fill.BorderSizePixel = 0
fill.Parent = bar
Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

local knob = Instance.new("Frame")
knob.Size = UDim2.new(0, 22, 0, 22)
knob.AnchorPoint = Vector2.new(0.5, 0.5)
knob.Position = UDim2.new(0.5, 0, 0.5, 0)
knob.BackgroundColor3 = Color3.new(1, 1, 1)
knob.BorderSizePixel = 0
knob.Parent = bar
Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

local hint = Instance.new("TextLabel")
hint.Size = UDim2.new(1, -30, 0, 16)
hint.Position = UDim2.new(0, 15, 0, 164)
hint.BackgroundTransparency = 1
hint.Text = "Arrastra la barra para subir o bajar"
hint.TextColor3 = Color3.fromRGB(150, 150, 170)
hint.Font = Enum.Font.Gotham
hint.TextSize = 11
hint.Parent = frame

----------------------------------------------------------------
-- LÓGICA DE BLOQUES
----------------------------------------------------------------
local function getRoot()
	local char = player.Character
	return char and char:FindFirstChild("HumanoidRootPart")
end

local function isValidPart(part)
	if not part:IsA("BasePart") then return false end
	if part.Anchored then return false end
	if part.Name == "HumanoidRootPart" then return false end
	if player.Character and part:IsDescendantOf(player.Character) then return false end
	-- ignorar partes de otros jugadores
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character and part:IsDescendantOf(plr.Character) then return false end
	end
	if part.Size.Magnitude > 60 then return false end
	return true
end

local function releasePart(part, data)
	pcall(function()
		if data.ao then data.ao:Destroy() end
		if data.att then data.att:Destroy() end
		if data.att0 then data.att0:Destroy() end
		part.CanCollide = data.cc
	end)
end

local function capturePart(part, index, total)
	if controlled[part] then return end
	local data = {}
	data.cc = part.CanCollide
	part.CanCollide = false

	local att = Instance.new("Attachment")
	att.Parent = part
	local ao = Instance.new("AlignPosition")
	ao.Attachment0 = att
	ao.Mode = Enum.PositionAlignmentMode.OneAttachment
	ao.ApplyAtCenterOfMass = true
	ao.RigidityEnabled = false
	ao.MaxForce = math.huge
	ao.MaxVelocity = math.huge
	ao.Responsiveness = 200
	ao.Parent = part

	data.att = att
	data.ao = ao
	data.angle = math.random() * math.pi * 2
	data.radius = math.random(40, 100) / 10 -- 4 a 10 studs
	data.height = math.random(-30, 50) / 10
	data.speed = math.random(8, 16) / 10
	controlled[part] = data
end

local function startAura()
	active = true
	attractBtn.Text = "Soltar bloques"
	attractBtn.BackgroundColor3 = Color3.fromRGB(200, 70, 70)

	local count = 0
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if isValidPart(obj) then
			count += 1
			capturePart(obj, count, 0)
		end
	end

	connection = RunService.Heartbeat:Connect(function(dt)
		local root = getRoot()
		if not root then return end
		local p = power / 100
		for part, data in pairs(controlled) do
			if part.Parent then
				-- la potencia controla velocidad de giro, fuerza y radio
				data.angle += dt * data.speed * (1 + p * 6)
				local radius = data.radius * (0.6 + p * 0.8)
				local pos = root.Position + Vector3.new(
					math.cos(data.angle) * radius,
					data.height + math.sin(data.angle * 2) * 0.8,
					math.sin(data.angle) * radius
				)
				data.ao.Position = pos
				data.ao.MaxVelocity = 20 + p * 180
				data.ao.Responsiveness = 20 + p * 180
				part.AssemblyAngularVelocity = Vector3.new(0, 5 + p * 25, 0)
			else
				controlled[part] = nil
			end
		end
	end)
end

local function stopAura()
	active = false
	attractBtn.Text = "Atraer bloques"
	attractBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 220)
	if connection then connection:Disconnect() connection = nil end
	for part, data in pairs(controlled) do
		releasePart(part, data)
	end
	controlled = {}
end

attractBtn.MouseButton1Click:Connect(function()
	if active then stopAura() else startAura() end
end)

closeBtn.MouseButton1Click:Connect(function()
	stopAura()
	gui:Destroy()
end)

----------------------------------------------------------------
-- BARRA DE POTENCIA
----------------------------------------------------------------
local dragging = false

local function updatePower(inputX)
	local rel = math.clamp((inputX - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
	power = math.floor(rel * 100)
	fill.Size = UDim2.new(rel, 0, 1, 0)
	knob.Position = UDim2.new(rel, 0, 0.5, 0)
	powerLabel.Text = "Potencia: " .. power .. "%"
end

local function beginDrag(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		frame.Draggable = false
		updatePower(input.Position.X)
	end
end

bar.InputBegan:Connect(beginDrag)
knob.InputBegan:Connect(beginDrag)

UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch) then
		updatePower(input.Position.X)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
		frame.Draggable = true
	end
end)
