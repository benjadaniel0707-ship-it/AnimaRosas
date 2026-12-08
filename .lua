--[[==========================================================
  GUI draw  •  spray paint de imágenes
  ------------------------------------------------------------
  Pega un link DIRECTO de imagen (.png/.jpg/.webp),
  un rbxassetid://123 o un link de la librería de Roblox.
  Mira una pared y pulsa DIBUJAR.
  El tamaño del píxel se controla con el campo "px".
==========================================================]]

local Players = game:GetService("Players")
local AssetService = game:GetService("AssetService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera

local parent = (typeof(gethui) == "function" and gethui()) or player:WaitForChild("PlayerGui")

local gui = Instance.new("ScreenGui")
gui.Name = "GUIDraw"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 9999
gui.Parent = parent

local function make(class, props, parentObj)
	local inst = Instance.new(class)
	for k, v in pairs(props) do inst[k] = v end
	inst.Parent = parentObj
	return inst
end

local main = make("Frame", {
	Size = UDim2.fromOffset(320, 352),
	Position = UDim2.new(0.5, -160, 0.5, -176),
	BackgroundColor3 = Color3.fromRGB(22, 22, 28),
	BorderSizePixel = 0,
}, gui)
make("UICorner", { CornerRadius = UDim.new(0, 10) }, main)
make("UIStroke", { Color = Color3.fromRGB(62, 62, 78), Thickness = 1 }, main)

-- Barra de título (arrastrable)
local bar = make("Frame", {
	Size = UDim2.new(1, 0, 0, 36),
	BackgroundColor3 = Color3.fromRGB(34, 34, 44),
	BorderSizePixel = 0,
}, main)
make("UICorner", { CornerRadius = UDim.new(0, 10) }, bar)

make("TextLabel", {
	Size = UDim2.new(1, -44, 1, 0),
	Position = UDim2.fromOffset(14, 0),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBold,
	TextSize = 16,
	TextColor3 = Color3.fromRGB(240, 240, 250),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "GUI draw",
}, bar)

local close = make("TextButton", {
	Size = UDim2.fromOffset(30, 26),
	Position = UDim2.new(1, -36, 0, 5),
	BackgroundColor3 = Color3.fromRGB(52, 52, 66),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	TextColor3 = Color3.fromRGB(240, 240, 250),
	Text = "X",
}, bar)
make("UICorner", { CornerRadius = UDim.new(0, 6) }, close)

local dragging, dragStart, startPos
bar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging, dragStart, startPos = true, input.Position, main.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then dragging = false end
		end)
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local d = input.Position - dragStart
		main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
	end
end)

local function label(text, y)
	return make("TextLabel", {
		Size = UDim2.new(1, -28, 0, 16),
		Position = UDim2.fromOffset(14, y),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextColor3 = Color3.fromRGB(150, 150, 168),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = text,
	}, main)
end

label("LINK DE LA IMAGEN", 46)

local urlBox = make("TextBox", {
	Size = UDim2.new(1, -28, 0, 32),
	Position = UDim2.fromOffset(14, 64),
	BackgroundColor3 = Color3.fromRGB(30, 30, 40),
	BorderSizePixel = 0,
	Font = Enum.Font.Code,
	TextSize = 13,
	TextColor3 = Color3.fromRGB(235, 235, 245),
	PlaceholderText = "https://... .png  /  rbxassetid://123",
	PlaceholderColor3 = Color3.fromRGB(100, 100, 118),
	Text = "",
	ClearTextOnFocus = false,
	TextXAlignment = Enum.TextXAlignment.Left,
}, main)
make("UICorner", { CornerRadius = UDim.new(0, 6) }, urlBox)
urlBox:GetPropertyChangedSignal("Text"):Connect(function()
	urlBox.Text = urlBox.Text:gsub("\n", "")
end)

label("ANCHO (píxeles)", 104)
label("TAMAÑO PÍXEL (studs)", 104)

local widthBox = make("TextBox", {
	Size = UDim2.new(0.5, -20, 0, 28),
	Position = UDim2.fromOffset(14, 120),
	BackgroundColor3 = Color3.fromRGB(30, 30, 40),
	BorderSizePixel = 0,
	Font = Enum.Font.Code,
	TextSize = 13,
	TextColor3 = Color3.fromRGB(235, 235, 245),
	Text = "64",
}, main)
make("UICorner", { CornerRadius = UDim.new(0, 6) }, widthBox)

local pixelBox = make("TextBox", {
	Size = UDim2.new(0.5, -20, 0, 28),
	Position = UDim2.new(0.5, 6, 0, 120),
	BackgroundColor3 = Color3.fromRGB(30, 30, 40),
	BorderSizePixel = 0,
	Font = Enum.Font.Code,
	TextSize = 13,
	TextColor3 = Color3.fromRGB(235, 235, 245),
	Text = "0.35",
}, main)
make("UICorner", { CornerRadius = UDim.new(0, 6) }, pixelBox)

-- Toggles
local stick = true
local decalMode = false

local function toggle(text, y, onClick)
	local btn = make("TextButton", {
		Size = UDim2.new(1, -28, 0, 28),
		Position = UDim2.fromOffset(14, y),
		BackgroundColor3 = Color3.fromRGB(30, 30, 40),
		BorderSizePixel = 0,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextColor3 = Color3.fromRGB(200, 200, 215),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = text,
	}, main)
	make("UICorner", { CornerRadius = UDim.new(0, 6) }, btn)
	btn.MouseButton1Click:Connect(onClick)
	return btn
end

local stickBtn = toggle("  Pegar a la superficie mirada:  SÍ", 156, function()
	stick = not stick
	stickBtn.Text = "  Pegar a la superficie mirada:  " .. (stick and "SÍ" or "NO")
	stickBtn.TextColor3 = stick and Color3.fromRGB(120, 220, 150) or Color3.fromRGB(200, 200, 215)
end)
stickBtn.TextColor3 = Color3.fromRGB(120, 220, 150)

local decalBtn = toggle("  Modo decal (1 sola parte):  NO", 188, function()
	decalMode = not decalMode
	decalBtn.Text = "  Modo decal (1 sola parte):  " .. (decalMode and "SÍ" or "NO")
	decalBtn.TextColor3 = decalMode and Color3.fromRGB(120, 220, 150) or Color3.fromRGB(200, 200, 215)
end)

-- Botones principales
local drawBtn = make("TextButton", {
	Size = UDim2.new(0.6, -20, 0, 34),
	Position = UDim2.fromOffset(14, 224),
	BackgroundColor3 = Color3.fromRGB(70, 130, 255),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	TextColor3 = Color3.fromRGB(255, 255, 255),
	Text = "DIBUJAR",
}, main)
make("UICorner", { CornerRadius = UDim.new(0, 8) }, drawBtn)

local clearBtn = make("TextButton", {
	Size = UDim2.new(0.4, -20, 0, 34),
	Position = UDim2.new(0.6, 6, 0, 224),
	BackgroundColor3 = Color3.fromRGB(52, 52, 66),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	TextColor3 = Color3.fromRGB(230, 230, 240),
	Text = "BORRAR",
}, main)
make("UICorner", { CornerRadius = UDim.new(0, 8) }, clearBtn)

local status = make("TextLabel", {
	Size = UDim2.new(1, -28, 0, 40),
	Position = UDim2.fromOffset(14, 266),
	BackgroundTransparency = 1,
	Font = Enum.Font.Gotham,
	TextSize = 11,
	TextWrapped = true,
	TextColor3 = Color3.fromRGB(140, 140, 158),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Text = "Listo. Pega un link y apunta a una pared.",
}, main)

local function setStatus(text, color)
	status.Text = text
	status.TextColor3 = color or Color3.fromRGB(140, 140, 158)
end

close.MouseButton1Click:Connect(function() gui:Destroy() end)

--------------------------------------------------------------------------------

local model
local busy = false

local function normalizeUrl(raw)
	local url = raw:gsub("%s+", "")
	if url == "" then return nil end
	local id = url:match("rbxassetid://(%d+)")
		or url:match("roblox%.com/library/(%d+)")
		or url:match("[?&]id=(%d+)")
		or url:match("^%d+$")
	if id then return "rbxassetid://" .. id end
	return url
end

local function sameColor(a, b)
	return math.abs(a.R - b.R) < 0.05
		and math.abs(a.G - b.G) < 0.05
		and math.abs(a.B - b.B) < 0.05
end

local function makePart(color, size, cf)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CastShadow = false
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Color = color
	p.Size = size
	p.CFrame = cf
	p.Parent = model
	return p
end

local function clear()
	if model then model:Destroy() model = nil end
	setStatus("Lienzo borrado.")
end

local function draw()
	if busy then return end

	local url = normalizeUrl(urlBox.Text)
	if not url then setStatus("Pega un link primero.", Color3.fromRGB(255, 150, 120)) return end

	busy = true
	drawBtn.Text = "..."
	setStatus("Descargando imagen...")

	local ok, editable = pcall(function()
		local content = (Content and Content.fromUri) and Content.fromUri(url) or url
		return AssetService:CreateEditableImageAsync(content)
	end)

	if not ok or not editable then
		busy = false
		drawBtn.Text = "DIBUJAR"
		setStatus("No se pudo cargar. Usa un link directo a .png/.jpg o un asset público.", Color3.fromRGB(255, 150, 120))
		return
	end

	local src = editable.Size
	local w = math.clamp(math.floor(tonumber(widthBox.Text) or 64), 8, 256)
	local px = math.clamp(tonumber(pixelBox.Text) or 0.35, 0.05, 4)
	local h = math.max(1, math.floor(w * src.Y / src.X + 0.5))

	if h > 400 then
		w = math.max(4, math.floor(w * 400 / h))
		h = 400
	end
	if w * px > 150 then px = 150 / w end

	local okPix, pixels = pcall(function()
		return editable:ReadPixels(Vector2.zero, src)
	end)
	if not okPix or not pixels then
		busy = false
		drawBtn.Text = "DIBUJAR"
		setStatus("No se pudieron leer los píxeles de esa imagen.", Color3.fromRGB(255, 150, 120))
		return
	end

	-- Punto y orientación del lienzo
	local origin, look
	local mouse = player:GetMouse()
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { player.Character, model }

	local result
	if stick then
		result = Workspace:Raycast(mouse.UnitRay.Origin, mouse.UnitRay.Direction * 700, params)
	end

	if result then
		look = result.Normal
		origin = result.Position + look * (px * 0.6 + 0.03)
	else
		look = camera.CFrame.LookVector
		origin = camera.CFrame.Position + look * 14
	end

	local up = math.abs(look.Y) > 0.98 and Vector3.new(0, 0, 1) or Vector3.new(0, 1, 0)
	local plane = CFrame.lookAt(origin, origin + look, up)

	model = Instance.new("Model")
	model.Name = "SprayPaint"

	-- Modo decal: una sola parte con la imagen
	if decalMode then
		local p = makePart(Color3.new(1, 1, 1), Vector3.new(w * px, h * px, 0.06), plane)
		local d = Instance.new("Decal")
		d.Face = Enum.NormalId.Front
		d.Texture = url
		d.Parent = p
		model.Parent = Workspace
		busy = false
		drawBtn.Text = "DIBUJAR"
		setStatus("Decal colocado (" .. w .. "x" .. h .. ").")
		return
	end

	model.Parent = Workspace

	local parts = 0
	local maxParts = 7000
	local sx = src.X / w
	local sy = src.Y / h

	for y = 0, h - 1 do
		local runStart, runColor, runLen = 0, nil, 0

		local function flush()
			if runColor and runLen > 0 then
				local ox = (runStart + runLen / 2 - w / 2) * px
				local oy = (h / 2 - y - 0.5) * px
				makePart(runColor, Vector3.new(runLen * px, px, 0.06), plane * CFrame.new(ox, oy, 0))
				parts += 1
			end
		end

		for x = 0, w - 1 do
			local sxPos = math.floor((x + 0.5) * sx)
			local syPos = math.floor((y + 0.5) * sy)
			local i = (syPos * src.X + sxPos) * 4

			local r = buffer.readu8(pixels, i) / 255
			local g = buffer.readu8(pixels, i + 1) / 255
			local b = buffer.readu8(pixels, i + 2) / 255
			local a = buffer.readu8(pixels, i + 3)

			if a < 40 then
				flush()
				runColor, runLen = nil, 0
				runStart = x + 1
			else
				local col = Color3.new(r, g, b)
				if runColor and sameColor(col, runColor) then
					runLen += 1
				else
					flush()
					runStart, runColor, runLen = x, col, 1
				end
			end
		end
		flush()

		if parts > maxParts then
			setStatus("Límite de partes alcanzado. Baja el ancho o sube el px.", Color3.fromRGB(255, 190, 120))
			break
		end

		if y % 3 == 0 then
			setStatus("Dibujando... " .. math.floor(y / h * 100) .. "%")
			task.wait()
		end
	end

	busy = false
	drawBtn.Text = "DIBUJAR"
	setStatus("Listo: " .. parts .. " partes (" .. w .. "x" .. h .. ").")
end

drawBtn.MouseButton1Click:Connect(draw)
clearBtn.MouseButton1Click:Connect(clear)
