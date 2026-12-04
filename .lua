-- AnimaRosas | emotes de pelea + packs para R15
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local lp = Players.LocalPlayer

-- ====== EMOTES (casillas rosas) {nombre, id del catálogo} ======
local EMOTES = {
    {"Golpe", 136699203665480},
    {"Golpe 1", 105872229257735},
    {"Patada", 111434734435321},
    {"Patada giratoria", 129800542165697},
    {"Patada MMA", 88347541858075},
    {"Salto de tigre", 122990265693059},
    {"Puñetazo", 91107792756845},
}

-- ====== PACKS (casillas blancas) {nombre, id del bundle, esR6} ======
local PACKS = {
    {"R6 Fighting Nonchalant Boy", 104893672426976, true},
    {"Fighting Style", 251294933500283, false},
    {"Rock Lee Pack (Naruto)", 45920297545040, false},
}

-- ====== GUI ======
local parent
pcall(function() parent = gethui() end)
parent = parent or game:GetService("CoreGui")
local old = parent:FindFirstChild("AnimaRosas")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "AnimaRosas"
gui.ResetOnSpawn = false
gui.Parent = parent

local PINK, DARK, LIGHT = Color3.fromRGB(255,105,180), Color3.fromRGB(219,60,140), Color3.fromRGB(255,214,232)
local WHITE = Color3.new(1,1,1)

local function corner(o, r) local c = Instance.new("UICorner", o) c.CornerRadius = UDim.new(0, r or 12) end

local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0, 420, 0, 580)
main.Position = UDim2.new(0.5, -210, 0.5, -290)
main.BackgroundColor3 = PINK
main.BorderSizePixel = 0
corner(main, 18)

local title = Instance.new("TextLabel", main)
title.Size = UDim2.new(1, -90, 0, 50)
title.Position = UDim2.new(0, 15, 0, 5)
title.BackgroundTransparency = 1
title.Text = "AnimaRosas"
title.Font = Enum.Font.GothamBold
title.TextSize = 32
title.TextColor3 = WHITE
title.TextXAlignment = Enum.TextXAlignment.Left

local function topBtn(txt, x)
    local b = Instance.new("TextButton", main)
    b.Size = UDim2.new(0, 34, 0, 34)
    b.Position = UDim2.new(1, x, 0, 12)
    b.BackgroundColor3 = DARK
    b.Text = txt
    b.Font = Enum.Font.GothamBold
    b.TextSize = 20
    b.TextColor3 = WHITE
    corner(b, 10)
    return b
end
local minBtn = topBtn("-", -80)
local closeBtn = topBtn("X", -42)

local body = Instance.new("Frame", main)
body.Size = UDim2.new(1, 0, 1, -60)
body.Position = UDim2.new(0, 0, 0, 60)
body.BackgroundTransparency = 1

local status = Instance.new("TextLabel", body)
status.Size = UDim2.new(1, -30, 0, 24)
status.Position = UDim2.new(0, 15, 0, 0)
status.BackgroundTransparency = 1
status.Text = "Elegí un emote o un pack"
status.Font = Enum.Font.Gotham
status.TextSize = 16
status.TextColor3 = WHITE
status.TextXAlignment = Enum.TextXAlignment.Left

local function button(txt, x, y, w, h)
    local b = Instance.new("TextButton", body)
    b.Size = UDim2.new(0, w, 0, h)
    b.Position = UDim2.new(0, x, 0, y)
    b.BackgroundColor3 = DARK
    b.Text = txt
    b.Font = Enum.Font.GothamBold
    b.TextSize = 16
    b.TextColor3 = WHITE
    corner(b, 12)
    return b
end

local randBtn  = button("🎲 Aleatoria", 15, 32, 125, 40)
local pauseBtn = button("⏸ Parar", 150, 32, 125, 40)
local backBtn  = button("↩ Volver", 285, 32, 120, 40)
local stopBtn  = button("⏹ Detener", 15, 80, 125, 36)
local autoBtn  = button("Auto: OFF", 150, 80, 125, 36)
local loopBtn  = button("Loop: ON", 285, 80, 120, 36)

local idBox = Instance.new("TextBox", body)
idBox.Size = UDim2.new(0, 325, 0, 34)
idBox.Position = UDim2.new(0, 15, 0, 124)
idBox.BackgroundColor3 = LIGHT
idBox.PlaceholderText = "Pegá un ID de emote acá"
idBox.Text = ""
idBox.Font = Enum.Font.Gotham
idBox.TextSize = 15
idBox.TextColor3 = DARK
idBox.ClearTextOnFocus = false
corner(idBox, 10)
local idPlay = button("▶", 348, 124, 57, 34)

local list = Instance.new("ScrollingFrame", body)
list.Size = UDim2.new(1, -30, 1, -180)
list.Position = UDim2.new(0, 15, 0, 166)
list.BackgroundColor3 = LIGHT
list.BorderSizePixel = 0
list.ScrollBarThickness = 6
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.CanvasSize = UDim2.new(0,0,0,0)
corner(list, 12)
local layout = Instance.new("UIListLayout", list)
layout.Padding = UDim.new(0, 6)
layout.SortOrder = Enum.SortOrder.LayoutOrder
local pad = Instance.new("UIPadding", list)
pad.PaddingTop, pad.PaddingLeft, pad.PaddingRight, pad.PaddingBottom = UDim.new(0,6), UDim.new(0,6), UDim.new(0,6), UDim.new(0,6)

local order = 0
local function nextOrder() order += 1 return order end

local function header(txt)
    local l = Instance.new("TextLabel", list)
    l.LayoutOrder = nextOrder()
    l.Size = UDim2.new(1, 0, 0, 24)
    l.BackgroundTransparency = 1
    l.Text = txt
    l.Font = Enum.Font.GothamBold
    l.TextSize = 15
    l.TextColor3 = DARK
    l.TextXAlignment = Enum.TextXAlignment.Left
end

-- ====== Emotes ======
local current, lastId, lastName
local paused = false
local looping, auto = true, false

local function getHum()
    local char = lp.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    return char, hum
end

local function getAnimator()
    local _, hum = getHum()
    if not hum then return nil end
    if hum.RigType ~= Enum.HumanoidRigType.R15 then
        status.Text = "⚠ Tu personaje no es R15"
        return nil
    end
    return hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
end

local function stopAnim()
    if current then current:Stop() current = nil end
    paused = false
end

local function startTrack(track, name)
    track.Priority = Enum.AnimationPriority.Action4
    track.Looped = looping
    track:Play()
    current = track
    paused = false
    status.Text = "▶ " .. tostring(name)
end

-- plan B: si el ID directo no carga, se baja el asset y se registra localmente
local function fallback(animator, id, name, myTrack)
    local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. id) end)
    if not ok or not objs or not objs[1] then status.Text = "❌ No carga: " .. tostring(name) return end
    local obj = objs[1]
    local a = Instance.new("Animation")
    local ks = obj:IsA("KeyframeSequence") and obj or obj:FindFirstChildWhichIsA("KeyframeSequence", true)
    if ks then
        local ok2, content = pcall(function()
            return game:GetService("KeyframeSequenceProvider"):RegisterKeyframeSequence(ks)
        end)
        if not ok2 then status.Text = "❌ No carga: " .. tostring(name) return end
        a.AnimationId = content
    else
        local an = obj:IsA("Animation") and obj or obj:FindFirstChildWhichIsA("Animation", true)
        if not an then status.Text = "❌ No carga: " .. tostring(name) return end
        a.AnimationId = an.AnimationId
    end
    local ok3, tr = pcall(function() return animator:LoadAnimation(a) end)
    if ok3 and tr and current == myTrack then
        stopAnim()
        startTrack(tr, name)
    else
        status.Text = "❌ No carga: " .. tostring(name)
    end
end

local function play(id, name)
    local animator = getAnimator()
    if not animator then return end
    stopAnim()
    lastId, lastName = id, name
    local a = Instance.new("Animation")
    a.AnimationId = "rbxassetid://" .. tostring(id)
    local ok, track = pcall(function() return animator:LoadAnimation(a) end)
    if not ok or not track then status.Text = "❌ No se pudo cargar" return end
    startTrack(track, name)
    task.delay(0.7, function()
        if current == track and track.Length == 0 then
            fallback(animator, id, name, track)
        end
    end)
end

header("EMOTES")
for _, d in ipairs(EMOTES) do
    local b = Instance.new("TextButton", list)
    b.LayoutOrder = nextOrder()
    b.Size = UDim2.new(1, 0, 0, 38)
    b.BackgroundColor3 = PINK
    b.Text = d[1]
    b.Font = Enum.Font.GothamBold
    b.TextSize = 16
    b.TextColor3 = WHITE
    corner(b, 10)
    b.MouseButton1Click:Connect(function() play(d[2], d[1]) end)
end

-- ====== Packs (casillas blancas) ======
local httpReq = (syn and syn.request) or http_request or request
local originals = {}   -- originals[char] = {instancia = idOriginal}
local activePack
local packButtons = {}

local function fetchBundle(id)
    if not httpReq then return nil end
    local urls = {
        "https://catalog.roblox.com/v1/bundles/" .. id .. "/details",
        "https://catalog.roproxy.com/v1/bundles/" .. id .. "/details",
    }
    for _, u in ipairs(urls) do
        local ok, res = pcall(function() return httpReq({Url = u, Method = "GET"}) end)
        if ok and res and res.Body then
            local ok2, data = pcall(function() return HttpService:JSONDecode(res.Body) end)
            if ok2 and data and data.items then return data.items end
        end
    end
end

local function classify(items)
    local m = {idle = {}}
    for _, it in ipairs(items) do
        if it.type == "Asset" then
            local n = string.lower(it.name or "")
            if n:find("swim") and n:find("idle") then m.swimidle = m.swimidle or it.id
            elseif n:find("swim") then m.swim = m.swim or it.id
            elseif n:find("idle") then table.insert(m.idle, it.id)
            elseif n:find("walk") then m.walk = m.walk or it.id
            elseif n:find("run") then m.run = m.run or it.id
            elseif n:find("jump") then m.jump = m.jump or it.id
            elseif n:find("fall") then m.fall = m.fall or it.id
            elseif n:find("climb") then m.climb = m.climb or it.id
            end
        end
    end
    return m
end

local function slot(A, folder, name)
    local f = A:FindFirstChild(folder)
    return f and f:FindFirstChild(name)
end

local function setAnimateIds(map)
    local char, hum = getHum()
    local A = char and char:FindFirstChild("Animate")
    if not A or not hum then return false end
    local slots = {
        idle1 = slot(A, "idle", "Animation1"), idle2 = slot(A, "idle", "Animation2"),
        walk = slot(A, "walk", "WalkAnim"), run = slot(A, "run", "RunAnim"),
        jump = slot(A, "jump", "JumpAnim"), fall = slot(A, "fall", "FallAnim"),
        climb = slot(A, "climb", "ClimbAnim"), swim = slot(A, "swim", "Swim"),
        swimidle = slot(A, "swimidle", "SwimIdle"),
    }
    if not originals[char] then
        originals[char] = {}
        for k, inst in pairs(slots) do originals[char][k] = inst.AnimationId end
    end
    A.Disabled = true
    for _, t in ipairs(hum:GetPlayingAnimationTracks()) do t:Stop() end
    for k, inst in pairs(slots) do
        local id = map and map[k]
        inst.AnimationId = id and ("rbxassetid://" .. id) or originals[char][k]
    end
    A.Disabled = false
    return true
end

local function refreshPackColors()
    for name, b in pairs(packButtons) do
        local on = (activePack == name)
        b.BackgroundColor3 = on and DARK or WHITE
        b.TextColor3 = on and WHITE or DARK
    end
end

local function togglePack(p)
    local name, bundleId, isR6 = p[1], p[2], p[3]
    if activePack == name then
        setAnimateIds(nil)
        activePack = nil
        refreshPackColors()
        status.Text = "Pack quitado, animaciones normales"
        return
    end
    status.Text = "Cargando pack..."
    local items = fetchBundle(bundleId)
    if not items then status.Text = "❌ No se pudo leer el pack (¿sin internet en el executor?)" return end
    local m = classify(items)
    local map = {
        idle1 = m.idle[1], idle2 = m.idle[2] or m.idle[1],
        walk = m.walk, run = m.run, jump = m.jump, fall = m.fall,
        climb = m.climb, swim = m.swim, swimidle = m.swimidle,
    }
    if setAnimateIds(map) then
        activePack = name
        refreshPackColors()
        status.Text = "✔ Pack: " .. name .. (isR6 and " (es R6, puede no verse en R15)" or "")
    else
        status.Text = "❌ No encontré el script Animate"
    end
end

header("PACKS (tocá de nuevo para quitar)")
for _, p in ipairs(PACKS) do
    local b = Instance.new("TextButton", list)
    b.LayoutOrder = nextOrder()
    b.Size = UDim2.new(1, 0, 0, 38)
    b.BackgroundColor3 = WHITE
    b.Text = p[1]
    b.Font = Enum.Font.GothamBold
    b.TextSize = 16
    b.TextColor3 = DARK
    corner(b, 10)
    packButtons[p[1]] = b
    b.MouseButton1Click:Connect(function() togglePack(p) end)
end

lp.CharacterAdded:Connect(function()
    activePack = nil
    refreshPackColors()
end)

-- ====== Controles ======
local function playRandom()
    local d = EMOTES[math.random(#EMOTES)]
    play(d[2], d[1])
end

randBtn.MouseButton1Click:Connect(playRandom)

pauseBtn.MouseButton1Click:Connect(function()
    if current and not paused then
        current:AdjustSpeed(0)
        paused = true
        status.Text = "⏸ Pausada: " .. tostring(lastName)
    end
end)

backBtn.MouseButton1Click:Connect(function()
    if current and paused then
        current:AdjustSpeed(1)
        paused = false
        status.Text = "▶ " .. tostring(lastName)
    elseif not current and lastId then
        play(lastId, lastName)
    end
end)

stopBtn.MouseButton1Click:Connect(function() stopAnim() status.Text = "Detenida" end)
loopBtn.MouseButton1Click:Connect(function()
    looping = not looping
    loopBtn.Text = "Loop: " .. (looping and "ON" or "OFF")
    if current then current.Looped = looping end
end)
autoBtn.MouseButton1Click:Connect(function()
    auto = not auto
    autoBtn.Text = "Auto: " .. (auto and "ON" or "OFF")
end)
idPlay.MouseButton1Click:Connect(function()
    local n = tonumber(idBox.Text)
    if n then play(n, "ID " .. n) else status.Text = "ID inválido" end
end)

task.spawn(function()
    while gui.Parent do
        task.wait(3)
        if auto and not paused then playRandom() end
    end
end)

-- ====== Minimizar / cerrar / arrastrar ======
local minimized = false
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    body.Visible = not minimized
    main.Size = minimized and UDim2.new(0, 420, 0, 60) or UDim2.new(0, 420, 0, 580)
    minBtn.Text = minimized and "+" or "-"
end)
closeBtn.MouseButton1Click:Connect(function()
    stopAnim()
    if activePack then setAnimateIds(nil) end
    gui:Destroy()
end)

local dragging, dragStart, startPos
main.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging, dragStart, startPos = true, i.Position, main.Position
        i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dragging = false end end)
    end
end)
UIS.InputChanged:Connect(function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)
