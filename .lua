--============================================================
--  GUI EXECUTORES DETECTERS · Delta Executor
--  Pegar en el editor de Delta y ejecutar
--============================================================

if getgenv and getgenv().GUI_EXECUTORES_DETECTERS then
	pcall(function()
		getgenv().GUI_EXECUTORES_DETECTERS.destroy()
	end)
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TextChatService = game:GetService("TextChatService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local CONFIG = {
	Whitelist = {},          -- UserIds que nunca se marcan
	Tags = {},               -- [UserId] = "ADMIN"
	GroupId = 0,             -- grupo de staff opcional
	GroupMinRank = 250,

	Interval = 0.4,
	WalkSpeedMax = 26,
	JumpPowerMax = 65,
	JumpHeightMax = 9,
	MaxStudsPerSecond = 48,
	TeleportStuds = 60,
	FlyGroundDist = 7,
	NoClipEnabled = true,
	NoClipHoldTime = 0.5,
	NoClipMinSize = 4,
	StrikesToReport = 3,
	StrikeDecay = 0.35,
	ReportCooldown = 4,

	MaxChat = 120,
	MaxDetections = 100,
	ChatCooldown = 0.6,
	File = "ExecutorDetecters_data.json",
}

local C = {
	bg     = Color3.fromRGB(12, 15, 19),
	panel  = Color3.fromRGB(21, 26, 32),
	panel2 = Color3.fromRGB(30, 37, 45),
	accent = Color3.fromRGB(56, 217, 169),
	text   = Color3.fromRGB(230, 237, 243),
	muted  = Color3.fromRGB(139, 152, 165),
	danger = Color3.fromRGB(255, 93, 93),
	warn   = Color3.fromRGB(255, 184, 76),
}
local FONT  = Enum.Font.GothamMedium
local FONTB = Enum.Font.GothamBold

local connections = {}
local running = true

local function track(conn)
	table.insert(connections, conn)
	return conn
end

local function new(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do
		inst[k] = v
	end
	inst.Parent = parent
	return inst
end

local function corner(inst, r)
	new("UICorner", { CornerRadius = UDim.new(0, r or 8) }, inst)
end

local function stroke(inst, color, thick)
	new("UIStroke", {
		Color = color or C.panel2,
		Thickness = thick or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, inst)
end

local function makeDraggable(frame, handle)
	local dragging, dragStart, startPos

	track(handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
			track(input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end))
		end
	end))

	track(UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - dragStart
			frame.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + d.X,
				startPos.Y.Scale, startPos.Y.Offset + d.Y
			)
		end
	end))
end

local function severityColor(sev)
	if sev == "alta" then return C.danger end
	if sev == "media" then return C.warn end
	return C.accent
end

local function tagColor(tag)
	if tag == "ADMIN" then return "#FFB84C" end
	if tag == "MOD" then return "#56D9A9" end
	if tag == "TÚ" then return "#56D9A9" end
	return "#8B98A5"
end

local function clock()
	return os.date("%H:%M:%S")
end

--================ PERSISTENCIA =================
local Data = { history = {}, bans = {} }

local function fsReady()
	return typeof(writefile) == "function" and typeof(readfile) == "function" and typeof(isfile) == "function"
end

local function loadData()
	if not fsReady() then
		return
	end
	pcall(function()
		if isfile(CONFIG.File) then
			local raw = readfile(CONFIG.File)
			local decoded = HttpService:JSONDecode(raw)
			if type(decoded) == "table" then
				Data.history = type(decoded.history) == "table" and decoded.history or {}
				Data.bans = type(decoded.bans) == "table" and decoded.bans or {}
			end
		end
	end)
end

local savePending = false
local function saveData()
	if not fsReady() or savePending then
		return
	end
	savePending = true
	task.delay(2, function()
		savePending = false
		pcall(function()
			writefile(CONFIG.File, HttpService:JSONEncode(Data))
		end)
	end)
end

loadData()

local function historyFor(userId, name)
	local h = Data.history[tostring(userId)]
	if not h then
		h = { name = name or ("User " .. userId), total = 0, kinds = {} }
		Data.history[tostring(userId)] = h
	end
	if name then
		h.name = name
	end
	return h
end

local function registerHistory(userId, name, kind)
	local h = historyFor(userId, name)
	h.total += 1
	h.kinds[kind] = (h.kinds[kind] or 0) + 1
	saveData()
end

--================ TAGS =================
local TagCache = {}

local function tagFor(userId, name)
	if userId == LocalPlayer.UserId then
		return "TÚ"
	end
	if CONFIG.Tags[userId] then
		return CONFIG.Tags[userId]
	end
	if TagCache[userId] ~= nil then
		return TagCache[userId]
	end

	TagCache[userId] = "JUGADOR"

	if CONFIG.GroupId > 0 then
		task.spawn(function()
			local plr = Players:GetPlayerByUserId(userId)
			if not plr then
				return
			end
			local ok, rank = pcall(function()
				return plr:GetRankInGroup(CONFIG.GroupId)
			end)
			if ok and rank >= CONFIG.GroupMinRank then
				TagCache[userId] = "MOD"
			end
		end)
	end

	return "JUGADOR"
end

--================ BURBUJA DE CARGA =================
local gui = new("ScreenGui", {
	Name = "ExecutorDetecters",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 80,
}, PlayerGui)

local uiScale = new("UIScale", {}, gui)

local function updateScale()
	local camera = Workspace.CurrentCamera
	local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
	uiScale.Scale = math.clamp(math.min(viewport.X / 1150, viewport.Y / 820), 0.6, 1)
end

updateScale()
if Workspace.CurrentCamera then
	track(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale))
end

local bubble = new("Frame", {
	Size = UDim2.fromOffset(190, 40),
	Position = UDim2.new(0.5, 0, 0.16, 0),
	AnchorPoint = Vector2.new(0.5, 0),
	BackgroundColor3 = C.panel,
	BorderSizePixel = 0,
}, gui)
corner(bubble, 20)
stroke(bubble, C.accent, 1)

local bubbleDot = new("Frame", {
	Size = UDim2.fromOffset(8, 8),
	Position = UDim2.fromOffset(16, 16),
	BackgroundColor3 = C.accent,
	BorderSizePixel = 0,
}, bubble)
corner(bubbleDot, 4)

local bubbleText = new("TextLabel", {
	Size = UDim2.new(1, -40, 1, 0),
	Position = UDim2.fromOffset(32, 0),
	BackgroundTransparency = 1,
	Font = FONTB,
	TextSize = 12,
	TextColor3 = C.text,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "cargando script",
}, bubble)

task.spawn(function()
	local dots = 0
	while running and bubble.Parent do
		dots = (dots % 3) + 1
		bubbleText.Text = "cargando script" .. string.rep(".", dots)
		task.wait(0.35)
	end
end)

--================ ESTADO =================
local Enabled = true
local DetState = {}
local Detections = {}
local ChatLog = {}
local KnownPlayers = {}
local SeenMessages = {}

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local overlapParams = OverlapParams.new()
overlapParams.FilterType = Enum.RaycastFilterType.Exclude

local function isWhitelisted(plr)
	if plr == LocalPlayer then
		return true
	end
	for _, id in ipairs(CONFIG.Whitelist) do
		if plr.UserId == id then
			return true
		end
	end
	return false
end

local function detState(plr)
	local s = DetState[plr]
	if not s then
		s = { score = 0, lastPos = nil, lastReport = 0, insideSince = nil }
		DetState[plr] = s
	end
	return s
end

--================ DETECCIÓN =================
local function pushDetection(entry)
	table.insert(Detections, 1, entry)
	while #Detections > CONFIG.MaxDetections do
		table.remove(Detections)
	end
	if onDetection then
		onDetection(entry)
	end
end

local function report(plr, kind, detail, severity)
	local s = detState(plr)
	local now = os.clock()
	if now - s.lastReport < CONFIG.ReportCooldown then
		return
	end
	s.lastReport = now

	registerHistory(plr.UserId, plr.Name, kind)

	pushDetection({
		name = plr.Name,
		userId = plr.UserId,
		kind = kind,
		detail = detail,
		severity = severity or "media",
		time = clock(),
	})
end

task.spawn(function()
	while running do
		local dt = task.wait(CONFIG.Interval)

		if Enabled then
			for _, plr in ipairs(Players:GetPlayers()) do
				if not isWhitelisted(plr) then
					local char = plr.Character
					local hum = char and char:FindFirstChildOfClass("Humanoid")
					local root = char and char:FindFirstChild("HumanoidRootPart")

					if hum and root and hum.Health > 0 then
						local s = detState(plr)
						local pos = root.Position
						local now = os.clock()
						local dist = 0

						if s.lastPos then
							dist = (pos - s.lastPos).Magnitude
						end
						s.lastPos = pos

						if dist > CONFIG.TeleportStuds then
							report(plr, "TELEPORT", ("salto de %d studs"):format(dist), "alta")
							s.score = 0
							continue
						end

						if hum.WalkSpeed > CONFIG.WalkSpeedMax + 0.5 then
							s.score += 1
						end

						if hum.UseJumpPower then
							if hum.JumpPower > CONFIG.JumpPowerMax then
								s.score += 1
							end
						elseif hum.JumpHeight > CONFIG.JumpHeightMax then
							s.score += 1
						end

						local studsPerSec = dist / dt
						if studsPerSec > CONFIG.MaxStudsPerSecond then
							s.score += 1.2
						end

						rayParams.FilterDescendantsInstances = { char }
						local ray = Workspace:Raycast(pos, Vector3.new(0, -CONFIG.FlyGroundDist, 0), rayParams)
						local height = ray and ray.Distance or math.huge
						local velY = root.AssemblyLinearVelocity.Y
						local airborne = hum.FloorMaterial == Enum.Material.Air

						local flying = airborne and height > 3 and math.abs(velY) < 2.5 and dist > 0.4
						if flying then
							s.score += 1.5
						end

						if CONFIG.NoClipEnabled and not hum.Sit and not hum.PlatformStand then
							overlapParams.FilterDescendantsInstances = { char }
							local inside = false

							for _, part in ipairs(Workspace:GetPartsInPart(root, overlapParams)) do
								if part.CanCollide
									and not part:IsA("Terrain")
									and not part:IsDescendantOf(char)
									and part.Size.Magnitude > CONFIG.NoClipMinSize then

									local lp = part.CFrame:PointToObjectSpace(pos)
									local half = part.Size * 0.5

									if math.abs(lp.X) < half.X * 0.85
										and math.abs(lp.Y) < half.Y * 0.85
										and math.abs(lp.Z) < half.Z * 0.85 then
										inside = true
										break
									end
								end
							end

							if inside then
								if not s.insideSince then
									s.insideSince = now
								elseif now - s.insideSince > CONFIG.NoClipHoldTime then
									report(plr, "NOCLIP", "dentro de geometría sólida", "alta")
									s.insideSince = nil
								end
							else
								s.insideSince = nil
							end
						end

						if s.score >= CONFIG.StrikesToReport then
							local motivo, detalle
							if hum.WalkSpeed > CONFIG.WalkSpeedMax + 0.5 then
								motivo, detalle = "VELOCIDAD", ("WalkSpeed = %.0f"):format(hum.WalkSpeed)
							elseif flying then
								motivo, detalle = "FLY", ("suspendido a %d studs"):format(height)
							else
								motivo, detalle = "MOVIMIENTO", ("%.0f studs/s"):format(studsPerSec)
							end
							report(plr, motivo, detalle, s.score >= CONFIG.StrikesToReport * 2 and "alta" or "media")
							s.score = 0
						end

						s.score = math.max(0, s.score - CONFIG.StrikeDecay)
					elseif DetState[plr] then
						DetState[plr].lastPos = nil
						DetState[plr].insideSince = nil
					end
				end
			end
		end
	end
end)

--================ CHAT DEL JUEGO =================
local
