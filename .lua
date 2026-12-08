--[[==========================================================
  GUI draw v2  •  spray paint de imágenes
  ------------------------------------------------------------
  Acepta CUALQUIER link: directo (.png/.jpg/.webp), páginas
  (Imgur, Pinterest, Twitter/X, Google Imágenes, Discord...),
  links sin extensión, rbxassetid:// y links de la librería.
  Resuelve la imagen real y reintenta vía proxy si el host
  bloquea la descarga directa.

  Mira una pared y pulsa DIBUJAR.
==========================================================]]

local Players = game:GetService("Players")
local AssetService = game:GetService("AssetService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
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
	Size = UDim2.fromOffset(330, 520),
	Position = UDim2.new(0.5, -165, 0.5, -260),
	BackgroundColor3 = Color3.fromRGB(22, 22, 28),
	BorderSizePixel = 0,
}, gui)
make("UICorner", { CornerRadius = UDim.new(0, 10) }, main)
make("UIStroke", { Color = Color3.fromRGB(62, 62, 78), Thickness = 1 }, main)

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
		Size = UDim2.new(1, -28, 0, 14),
		Position = UDim2.fromOffset(14, y),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = Color3.fromRGB(150, 150, 168),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = text,
	}, main)
end

label("LINK DE LA IMAGEN (cualquiera)", 44)

local urlBox = make("TextBox", {
	Size = UDim2.new(1, -28, 0, 30),
	Position = UDim2.fromOffset(14, 60),
	BackgroundColor3 = Color3.fromRGB(30, 30, 40),
	BorderSizePixel = 0,
	Font = Enum.Font.Code,
	TextSize = 12,
	TextColor3 = Color3.fromRGB(235, 235, 245),
	PlaceholderText = "https://imgur.com/...  /  pinterest  /  rbxassetid://123",
	PlaceholderColor3 = Color3.fromRGB(100, 100, 118),
	Text = "",
	ClearTextOnFocus = false,
	TextXAlignment = Enum.TextXAlignment.Left,
}, main)
make("UICorner", { CornerRadius = UDim.new(0, 6) }, urlBox)
urlBox:GetPropertyChangedSignal("Text"):Connect(function()
	urlBox.Text = urlBox.Text:gsub("\n", "")
end)

local loadBtn = make("TextButton", {
	Size = UDim2.new(1, -28, 0, 26),
	Position = UDim2.fromOffset(14, 94),
	BackgroundColor3 = Color3.fromRGB(44, 44, 58),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	TextSize = 12,
	TextColor3 = Color3.fromRGB(225, 225, 240),
	Text = "CARGAR Y VER",
}, main)
make("UICorner", { CornerRadius = UDim.new(0, 6) }, loadBtn)

local previewFrame = make("Frame", {
	Size = UDim2.new(1, -28, 0, 118),
	Position = UDim2.fromOffset(14, 124),
	BackgroundColor3 = Color3.fromRGB(16, 16, 21),
	BorderSizePixel = 0,
	ClipsDescendants = true,
}, main)
make("UICorner", { CornerRadius = UDim.new(0, 6) }, previewFrame)

local preview = make("ImageLabel", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	ScaleType = Enum.ScaleType.Fit,
	Image = "",
}, previewFrame)

label("ANCHO (píxeles)", 248)
label("TAMAÑO PÍXEL (studs)", 248)

local widthBox = make("TextBox", {
	Size = UDim2.new(0.5, -20, 0, 26),
	Position = UDim2.fromOffset(14, 262),
	BackgroundColor3 = Color3.fromRGB(30, 30, 40),
	BorderSizePixel = 0,
	Font = Enum.Font.Code,
	TextSize = 12,
	TextColor3 = Color3.fromRGB(235, 235, 245),
	Text = "80",
}, main)
make("UICorner", { CornerRadius = UDim.new(0, 6) }, widthBox)

local pixelBox = make("TextBox", {
	Size = UDim2.new(0.5, -20, 0, 26),
	Position = UDim2.new(0.5, 6, 0, 262),
	BackgroundColor3 = Color3.fromRGB(30, 30, 40),
	BorderSizePixel = 0,
	Font = Enum.Font.Code,
	TextSize = 12,
	TextColor3 = Color3.fromRGB(235, 235, 245),
	Text = "0.28",
}, main)
make("UICorner", { CornerRadius = UDim.new(0, 6) }, pixelBox)

local function toggle(text, y, on, onClick)
	local btn = make("TextButton", {
		Size = UDim2.new(1, -28, 0, 24),
		Position = UDim2.fromOffset(14, y),
		BackgroundColor3 = Color3.fromRGB(30, 30, 40),
		BorderSizePixel = 0,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = text .. (on and "  SÍ" or "  NO"),
		TextColor3 = on and Color3.fromRGB(120, 220, 150) or Color3.fromRGB(200, 200, 215),
	}, main)
	make("UICorner", { CornerRadius = UDim.new(0, 6) }, btn)

	local state = on
	btn.MouseButton1Click:Connect(function()
		state = not state
		btn.Text = text .. (state and "  SÍ" or "  NO")
		btn.TextColor3 = state and Color3.fromRGB(120, 220, 150) or Color3.fromRGB(200, 200, 215)
		onClick(state)
	end)
	return btn
end

local stick, enhance, neon, decalMode = true, true, true, false

toggle("  Resaltar (contraste + borde + marco)", 292, true, function(v) enhance = v end)
toggle("  Brillo neón en zonas claras", 318, true, function(v) neon = v end)
toggle("  Pegar a la superficie mirada", 344, true, function(v) stick = v end)
toggle("  Modo decal (1 sola parte)", 370, false, function(v) decalMode = v end)

local drawBtn = make("TextButton", {
	Size = UDim2.new(0.6, -20, 0, 32),
	Position = UDim2.fromOffset(14, 400),
	BackgroundColor3 = Color3.fromRGB(70, 130, 255),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	TextColor3 = Color3.fromRGB(255, 255, 255),
	Text = "DIBUJAR",
}, main)
make("UICorner", { CornerRadius = UDim.new(0, 8) }, drawBtn)

local clearBtn = make("TextButton", {
	Size = UDim2.new(0.4, -20, 0, 32),
	Position = UDim2.new(0.6, 6, 0, 400),
	BackgroundColor3 = Color3.fromRGB(52, 52, 66),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	TextSize = 12,
	TextColor3 = Color3.fromRGB(230, 230, 240),
	Text = "BORRAR",
}, main)
make("UICorner", { CornerRadius = UDim.new(0, 8) }, clearBtn)

local status = make("TextLabel", {
	Size = UDim2.new(1, -28, 0, 60),
	Position = UDim2.fromOffset(14, 440),
	BackgroundTransparency = 1,
	Font = Enum.Font.Gotham,
	TextSize = 11,
	TextWrapped = true,
	TextColor3 = Color3.fromRGB(140, 140, 158),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Text = "Pega cualquier link, pulsa CARGAR para verlo y luego DIBUJAR mirando una pared.",
}, main)

local function setStatus(text, color)
	status.Text = text
	status.TextColor3 = color or Color3.fromRGB(140, 140, 158)
end

close.MouseButton1Click:Connect(function() gui:Destroy() end)

--------------------------------------------------------------------------------
-- RESOLUCIÓN DE LINKS
--------------------------------------------------------------------------------

local EXT = { png = true, jpg = true, jpeg = true, webp = true, gif = true, bmp = true }
local IMG_HOSTS = {
	"i.imgur.com", "i.gyazo.com", "cdn.discordapp.com", "media.discordapp.net",
	"pbs.twimg.com", "i.pinimg.com", "media.tenor.com", "c.tenor.com",
	"images.unsplash.com", "raw.githubusercontent.com", "i.redd.it",
	"preview.redd.it", "i.ibb.co", "files.catbox.moe", "pixabay.com",
	"images.pexels.com", "scontent", "lookaside", "gstatic.com",
}

local reqFn = (typeof(request) == "function" and request)
	or (syn and syn.request)
	or (http and http.request)
	or (fluxus and fluxus.request)

local function httpGet(url)
	if reqFn then
		local ok, res = pcall(reqFn, { Url = url, Method = "GET" })
		if ok and type(res) == "table" and res.Body then
			local h = res.Headers or {}
			return res.Body, (h["content-type"] or h["Content-Type"] or "")
		end
	elseif HttpService.HttpEnabled then
		local ok, res = pcall(function()
			return HttpService:RequestAsync({ Url = url, Method = "GET" })
		end)
		if ok and res and res.Success then
			local h = res.Headers or {}
			return res.Body, (h["content-type"] or h["Content-Type"] or "")
		end
	end
	return nil, nil
end

local function decodePct(s)
	return (s:gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end))
end

local function encodeUrl(u)
	return (u:gsub("[^%w%-%._~:/]", function(c) return string.format("%%%02X", c:byte()) end))
end

local PROXIES = {
	function(u) return "https://wsrv.nl/?url=" .. encodeUrl(u) .. "&output=png" end,
	function(u) return "https://images.weserv.nl/?url=" .. encodeUrl(u) end,
	function(u) return "https://api.allorigins.win/raw?url=" .. encodeUrl(u) end,
}

local function extractImages(html)
	local found = {}
	local function add(u)
		if not u or #u < 8 then return end
		u = decodePct(u:gsub("&amp;", "&"):gsub("\\/", "/"):gsub("\\u002F", "/"))
		if u:sub(1, 2) == "//" then u = "https:" .. u end
		if u:match("^https?://") then table.insert(found, u) end
	end
	add(html:match('property="og:image" content="([^"]+)"'))
	add(html:match('content="([^"]+)" property="og:image"'))
	add(html:match('property="og:image:secure_url" content="([^"]+)"'))
	add(html:match('name="twitter:image" content="([^"]+)"'))
	add(html:match('"contentUrl":"(.-)"'))
	add(html:match("[%?&]imgurl=([^&\"']+)"))
	add(html:match("[%?&]mediaurl=([^&\"']+)"))
	for src in html:gmatch('<img[^>]-src="(https?://[^"]-)"') do
		local low = src:lower()
		if low:match("%.png") or low:match("%.jpe?g") or low:match("%.webp") then add(src) end
		if #found >= 6 then break end
	end
	return found
end

local function resolve(raw)
	local list, seen = {}, {}
	local function push(x)
		if x and not seen[x] and #list < 14 then
			seen[x] = true
			table.insert(list, x)
		end
	end

	local u = raw:gsub("%s+", "")
	if u == "" then return list end

	local id = u:match("rbxassetid://(%d+)")
		or u:match("roblox%.com/library/(%d+)")
		or u:match("roblox%.com/catalog/(%d+)")
		or u:match("[%?&]id=(%d+)")
		or u:match("^%d+$")
	if id then return { "rbxassetid://" .. id } end

	if not u:match("^https?://") then u = "https://" .. u end

	local ext = u:match("%.(%a+)[%?#]*$")
	local direct = ext and EXT[ext:lower()]
	for _, h in ipairs(IMG_HOSTS) do
		if u:find(h, 1, true) then direct = true break end
	end
	if direct then push(u) end

	local imgur = u:match("^https?://(?:www%.)?imgur%.com/([%w]+)")
	if imgur and #imgur > 2 then push("https://i.imgur.com/" .. imgur .. ".png") end

	local gyazo = u:match("gyazo%.com/(%w+)")
	if gyazo then push("https://i.gyazo.com/" .. gyazo .. ".png") end

	if not direct then
		setStatus("Abriendo la página para sacar la imagen...")
		local body, ctype = httpGet(u)
		if body then
			if ctype and ctype:lower():find("image") then
				push(u)
			else
				for _, c in ipairs(extractImages(body)) do push(c) end
			end
		end
		push(u)
		push(u .. ".png")
		push(u .. ".jpg")
	end

	local base = {}
	for i = 1, math.min(#list, 5) do base[i] = list[i] end
	for _, b in ipairs(base) do
		if not b:match("^rbxassetid") then
			for _, p in ipairs(PROXIES) do push(p(b)) end
		end
	end

	return list
end

--------------------------------------------------------------------------------
-- ESTADO
--------------------------------------------------------------------------------

local model
local busy = false
local currentUrl

local function toContent(u)
	if Content and Content.fromUri then
		return Content.fromUri(u)
	end
	return u
end

local function loadImage(raw)
	local cands = resolve(raw)
	if #cands == 0 then return nil end
	for i, cand in ipairs(cands) do
		setStatus("Probando fuente " .. i .. "/" .. #cands .. "...")
		local ok, ed = pcall(function()
			return AssetService:CreateEditableImageAsync(toContent(cand))
		end)
		if ok and ed then
			return ed, cand
		end
		task.wait(0.1)
	end
	return nil
end

local function doPreview()
	if busy then return end
	local raw = urlBox.Text
	if raw:gsub("%s+", "") == "" then
		setStatus("Pega un link primero.", Color3.fromRGB(255, 150, 120))
		return
	end
	busy = true
	setStatus("Cargando...")
	local ed, used = loadImage(raw)
	busy = false
	if not ed then
		currentUrl = nil
		preview.Image = ""
		setStatus("No se pudo obtener la imagen. Probá abrirla en el navegador y copiar el link directo.", Color3.fromRGB(255, 150, 120))
		return
	end
	currentUrl = used
	preview.Image = used
	local s = ed.Size
	setStatus("Vista previa lista (" .. s.X .. "x" .. s.Y .. "). Ajustá y pulsá DIBUJAR.")
end

local function clear()
	if model then model:Destroy() model = nil end
	setStatus("Lienzo borrado.")
end

--------------------------------------------------------------------------------
-- DIBUJO
--------------------------------------------------------------------------------

local function makePart(color, size, cf, material)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CastShadow = false
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Color = color
	p.Size = size
	p.CFrame = cf
	p.Parent = model
	return p
end

local function draw()
	if busy then return end
	if urlBox.Text:gsub("%s+", "") == "" then
		setStatus("Pega un link primero.", Color3.fromRGB(255, 150, 120))
		return
	end

	busy = true
	drawBtn.Text = "..."

	local url = currentUrl
	local ed
	if url then
		local ok, res = pcall(function()
			return AssetService:CreateEditableImageAsync(toContent(url))
		end)
		if ok then ed = res end
	end
	if not ed then
		setStatus("Cargando imagen...")
		ed, url = loadImage(urlBox.Text)
		currentUrl = url
		preview.Image = url or ""
	end

	if not ed then
		busy = false
		drawBtn.Text = "DIBUJAR"
		setStatus("No se pudo obtener la imagen.", Color3.fromRGB(255, 150, 120))
		return
	end

	local src = ed.Size
	local w = math.clamp(math.floor(tonumber(widthBox.Text) or 80), 8, 320)
	local px = math.clamp(tonumber(pixelBox.Text) or 0.28, 0.04, 5)
	local h = math.max(1, math.floor(w * src.Y / src.X + 0.5))

	if h > 420 then
		w = math.max(4, math.floor(w * 420 / h))
		h = 420
	end
	if w * px > 170 then px = 170 / w end
	while w * h > 60000 do
		w = math.floor(w * 0.85)
		h = math.max(1, math.floor(h * 0.85))
	end

	local okPix, pixels = pcall(function()
		return ed:ReadPixels(Vector2.zero, src)
	end)
	if not okPix or not pixels then
		busy = false
		drawBtn.Text = "DIBUJAR"
		setStatus("No se pudieron leer los píxeles.", Color3.fromRGB(255, 150, 120))
		return
	end

	-- Lienzo: pared mirada o aire delante de la cámara
	local origin, look
	local mouse = player:GetMouse()
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { player.Character, model }

	local hit
	if stick then
		hit = Workspace:Raycast(mouse.UnitRay.Origin, mouse.UnitRay.Direction * 700, params)
	end

	if hit then
		look = hit.Normal
		origin = hit.Position + look * (px * 0.6 + 0.04)
	else
		look = camera.CFrame.LookVector
		origin = camera.CFrame.Position + look * 14
	end

	local up = math.abs(look.Y) > 0.98 and Vector3.new(0, 0, 1) or Vector3.new(0, 1, 0)
	local plane = CFrame.lookAt(origin, origin + look, up)

	model = Instance.new("Model")
	model.Name = "SprayPaint"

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

	-- Marco de fondo para que resalte sobre cualquier pared
	if enhance then
		makePart(
			Color3.fromRGB(18, 18, 22),
			Vector3.new(w * px + 0.55, h * px + 0.55, 0.05),
			plane * CFrame.new(0, 0, 0.055)
		)
	end

	-- Muestreo con promedio de área
	local sx, sy = src.X / w, src.Y / h
	local bx, by = math.max(1, sx), math.max(1, sy)
	local stepX = math.max(1, math.floor(bx / 4))
	local stepY = math.max(1, math.floor(by / 4))

	local cols, alphas = {}, {}
	local maxX, maxY = src.X - 1, src.Y - 1

	for y = 0, h - 1 do
		local y0 = math.floor(y * sy)
		for x = 0, w - 1 do
			local x0 = math.floor(x * sx)
			local rs, gs, bs, as, n = 0, 0, 0, 0, 0
			for yy = y0, math.min(math.floor(y0 + by) - 1, maxY), stepY do
				for xx = x0, math.min(math.floor(x0 + bx) - 1, maxX), stepX do
					local i = (yy * src.X + xx) * 4
					local a = buffer.readu8(pixels, i + 3)
					if a > 0 then
						rs += buffer.readu8(pixels, i) * a
						gs += buffer.readu8(pixels, i + 1) * a
						bs += buffer.readu8(pixels, i + 2) * a
						as += a
						n += 1
					end
				end
			end
			local idx = y * w + x + 1
			if as > 0 then
				cols[idx] = Color3.new(rs / as / 255, gs / as / 255, bs / as / 255)
				alphas[idx] = math.clamp(as / n, 0, 255)
			else
				alphas[idx] = 0
			end
		end
		if y % 12 == 0 then
			setStatus("Muestreando... " .. math.floor(y / h * 100) .. "%")
			task.wait()
		end
	end

	-- Realce: contraste, saturación y borde oscuro
	if enhance then
		for idx, c in pairs(cols) do
			local hue, sat, val = Color3.toHSV(c)
			sat = math.min(1, sat * 1.45)
			val = math.clamp((val - 0.5) * 1.22 + 0.5, 0, 1)
			cols[idx] = Color3.fromHSV(hue, sat, val)
		end
		local edge = {}
		for y = 0, h - 1 do
			for x = 0, w - 1 do
				local idx = y * w + x + 1
				if alphas[idx] and alphas[idx] > 40 then
					local l = x > 0 and alphas[idx - 1] or 0
					local r = x < w - 1 and alphas[idx + 1] or 0
					local u2 = y > 0 and alphas[idx - w] or 0
					local d = y < h - 1 and alphas[idx + w] or 0
					if (l or 0) < 40 or (r or 0) < 40 or (u2 or 0) < 40 or (d or 0) < 40 then
						edge[idx] = true
					end
				end
			end
		end
		for idx in pairs(edge) do
			cols[idx] = cols[idx]:Lerp(Color3.new(0.05, 0.05, 0.06), 0.55)
		end
	end

	-- Pintado por tramos horizontales
	local function sameColor(a, b)
		return math.abs(a.R - b.R) < 0.04
			and math.abs(a.G - b.G) < 0.04
			and math.abs(a.B - b.B) < 0.04
	end

	local parts = 0
	local maxParts = 9000

	for y = 0, h - 1 do
		local runStart, runColor, runLen = 0, nil, 0

		local function flush()
			if runColor and runLen > 0 then
				local ox = (runStart + runLen / 2 - w / 2) * px
				local oy = (h / 2 - y - 0.5) * px
				local _, s, v = Color3.toHSV(runColor)
				local mat = (neon and v > 0.88 and s > 0.12) and Enum.Material.Neon or nil
				makePart(runColor, Vector3.new(runLen * px, px, 0.06), plane * CFrame.new(ox, oy, 0), mat)
				parts += 1
			end
		end

		for x = 0, w - 1 do
			local idx = y * w + x + 1
			local col = cols[idx]
			if not col or (alphas[idx] or 0) < 40 then
				flush()
				runColor, runLen = nil, 0
				runStart = x + 1
			elseif runColor and sameColor(col, runColor) then
				runLen += 1
			else
				flush()
				runStart, runColor, runLen = x, col, 1
			end
		end
		flush()

		if parts > maxParts then
			setStatus("Tope de partes. Bajá el ancho o subí el px.", Color3.fromRGB(255, 190, 120))
			break
		end

		if y % 3 == 0 then
			setStatus("Pintando... " .. math.floor(y / h * 100) .. "%  (" .. parts .. " partes)")
			task.wait()
		end
	end

	busy = false
	drawBtn.Text = "DIBUJAR"
	setStatus("Listo: " .. parts .. " partes, " .. w .. "x" .. h .. " px.")
end

loadBtn.MouseButton1Click:Connect(doPreview)
urlBox.FocusLost:Connect(function()
	if urlBox.Text:gsub("%s+", "") ~= "" and not busy then
		task.spawn(doPreview)
	end
end)
drawBtn.MouseButton1Click:Connect(draw)
clearBtn.MouseButton1Click:Connect(clear)
