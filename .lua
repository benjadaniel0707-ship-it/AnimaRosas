-- AnimaRosas | emotes de pelea + packs para R15 + correr al moverse + resize + velocidad
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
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

-- ====== CORRER (botones verdes - solo al moverse) {nombre, id de animación} ======
local RUN_ANIMS = {
    {"Correr", 110208399858856},
    {"Correr 2", 90807462092697},
    {"Correr 3", 77006192486785},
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
local GREEN, GREEN_DARK = Color3.fromRGB(46, 204, 113), Color3.fromRGB(30, 145, 80)
local WHITE = Color3.new(1,1,1)

local MIN_W, MIN_H = 340, 440
local DEF_W, DEF_H = 420, 620

local function corner(o, r)
    local c = Instance.new("UICorner", o)
    c.CornerRadius = UDim.new(0, r or 12)
    return c
end

local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0, DEF_W, 0, DEF_H)
main.Position = UDim2.new(0.5, -DEF_W/2, 0.5, -DEF_H/2)
main.BackgroundColor3 = PINK
main.BorderSizePixel = 0
main.Active = true
corner(main, 18)

local title = Instance.new("TextLabel", main)
title.Size = UDim2.new(1, -90, 0, 50)
title.Position = UDim2.new(0, 15, 0, 5)
title.BackgroundTransparency = 1
title.Text = "AnimaRosas"
title.Font = Enum.Font.GothamBold
title.TextSize = 30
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
status.Size = UDim2.new(1, -30, 0, 22)
status.Position = UDim2.new(0, 15, 0, 0)
status.BackgroundTransparency = 1
status.Text = "Elegí un emote, correr o un pack"
status.Font = Enum.Font.Gotham
status.TextSize = 15
status.TextColor3 = WHITE
status.TextXAlignment = Enum.TextXAlignment.Left
status.TextTruncate = Enum.TextTruncate.AtEnd

local function button(txt, x, y, w, h, bg)
    local b = Instance.new("TextButton", body)
    b.Size = UDim2.new(0, w, 0, h)
    b.Position = UDim2.new(0, x, 0, y)
    b.BackgroundColor3 = bg or DARK
    b.Text = txt
    b.Font = Enum.Font.GothamBold
    b.TextSize = 15
    b.TextColor3 = WHITE
    corner(b, 12)
    return b
end

local randBtn  = button("🎲 Aleatoria", 15, 28, 125, 36)
local pauseBtn = button("⏸ Parar", 150, 28, 125, 36)
local backBtn  = button("↩ Volver", 285, 28, 120, 36)
local stopBtn  = button("⏹ Detener", 15, 70, 125, 34)
local autoBtn  = button("Auto: OFF", 150, 70, 125, 34)
local loopBtn  = button("Loop: ON", 285, 70, 120, 34)

-- ====== Barra de velocidad (emotes + correr) ======
local animSpeed = 1.0
local MIN_SPEED, MAX_SPEED = 0.2, 2.5

local speedBarBg = Instance.new("Frame", body)
speedBarBg.Size = UDim2.new(1, -30, 0, 30)
speedBarBg.Position = UDim2.new(0, 15, 0, 110)
speedBarBg.BackgroundColor3 = LIGHT
speedBarBg.BorderSizePixel = 0
corner(speedBarBg, 10)

local speedLabel = Instance.new("TextLabel", speedBarBg)
speedLabel.Size = UDim2.new(0, 118, 1, 0)
speedLabel.Position = UDim2.new(0, 8, 0, 0)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "Velocidad: 1.0x"
speedLabel.Font = Enum.Font.GothamBold
speedLabel.TextSize = 13
speedLabel.TextColor3 = DARK
speedLabel.TextXAlignment = Enum.TextXAlignment.Left

local sliderTrack = Instance.new("TextButton", speedBarBg)
sliderTrack.Size = UDim2.new(1, -134, 0, 12)
sliderTrack.Position = UDim2.new(0, 126, 0.5, -6)
sliderTrack.BackgroundColor3 = DARK
sliderTrack.Text = ""
sliderTrack.AutoButtonColor = false
corner(sliderTrack, 6)

local sliderFill = Instance.new("Frame", sliderTrack)
sliderFill.Size = UDim2.new((animSpeed - MIN_SPEED) / (MAX_SPEED - MIN_SPEED), 0, 1, 0)
sliderFill.BackgroundColor3 = PINK
sliderFill.BorderSizePixel = 0
corner(sliderFill, 6)

local sliderKnob = Instance.new("Frame", sliderTrack)
sliderKnob.Size = UDim2.new(0, 18, 0, 18)
sliderKnob.AnchorPoint = Vector2.new(0.5, 0.5)
sliderKnob.Position = UDim2.new((animSpeed - MIN_SPEED) / (MAX_SPEED - MIN_SPEED), 0, 0.5, 0)
sliderKnob.BackgroundColor3 = WHITE
sliderKnob.BorderSizePixel = 0
corner(sliderKnob, 9)

-- Caja de ID manual
local idBox = Instance.new("TextBox", body)
idBox.Size = UDim2.new(1, -92, 0, 34)
idBox.Position = UDim2.new(0, 15, 0, 146)
idBox.BackgroundColor3 = LIGHT
idBox.PlaceholderText = "Pegá un ID de emote acá"
idBox.Text = ""
idBox.Font = Enum.Font.Gotham
idBox.TextSize = 15
idBox.TextColor3 = DARK
idBox.ClearTextOnFocus = false
corner(idBox, 10)

local idPlay = button("▶", 0, 146, 57, 34)
idPlay.Position = UDim2.new(1, -72, 0, 146)

-- Lista principal
local list = Instance.new("ScrollingFrame", body)
list.Size = UDim2.new(1, -30, 1, -206)
list.Position = UDim2.new(0, 15, 0, 186)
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

-- ====== Helpers de personaje y animaciones ======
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
    if current then
        pcall(function() current:Stop() end)
        current = nil
    end
    paused = false
end

local function startTrack(track, name)
    track.Priority = Enum.AnimationPriority.Action4
    track.Looped = looping
    track:Play()
    track:AdjustSpeed(paused and 0 or animSpeed)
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

-- ====== Sistema Correr al moverse (Botones verdes) ======
local activeRunName = nil
local activeRunTrack = nil
local activeRunAnimId = nil
local runButtons = {}
local isMovingNow = false

local function stopRunTrackOnly()
    if activeRunTrack then
        pcall(function() activeRunTrack:Stop(0.1) end)
        activeRunTrack = nil
    end
end

local function refreshRunButtons()
    for name, b in pairs(runButtons) do
        local on = (activeRunName == name)
        b.BackgroundColor3 = on and GREEN_DARK or GREEN
        b.TextColor3 = WHITE
    end
end

local function disableRunMode(quiet)
    activeRunName = nil
    activeRunAnimId = nil
    isMovingNow = false
    stopRunTrackOnly()
    refreshRunButtons()
    if not quiet then
        status.Text = "Modo correr desactivado"
    end
end

local function ensureRunTrackPlaying()
    local animator = getAnimator()
    if not animator or not activeRunAnimId then return end
    if activeRunTrack and activeRunTrack.IsPlaying then
        activeRunTrack:AdjustSpeed(animSpeed)
        return
    end
    stopRunTrackOnly()
    local anim = Instance.new("Animation")
    anim.AnimationId = "rbxassetid://" .. tostring(activeRunAnimId)
    local ok, tr = pcall(function() return animator:LoadAnimation(anim) end)
    if ok and tr then
        tr.Priority = Enum.AnimationPriority.Movement
        tr.Looped = true
        tr:Play(0.12)
        tr:AdjustSpeed(animSpeed)
        activeRunTrack = tr
    end
end

local function toggleRunMode(entry)
    local name, animId = entry[1], entry[2]
    if activeRunName == name then
        disableRunMode(false)
        return
    end
    local animator = getAnimator()
    if not animator then return end

    activeRunName = name
    activeRunAnimId = animId
    stopRunTrackOnly()
    refreshRunButtons()

    local _, hum = getHum()
    local moving = hum and hum.MoveDirection.Magnitude > 0.05
    isMovingNow = moving
    if moving then
        ensureRunTrackPlaying()
        status.Text = "🏃 " .. name .. " (moviéndote)"
    else
        status.Text = "🏃 " .. name .. " listo (movete para activar)"
    end
end

RunService.Heartbeat:Connect(function()
    if not activeRunName or not activeRunAnimId then return end
    local _, hum = getHum()
    if not hum or hum.Health <= 0 then
        stopRunTrackOnly()
        return
    end
    local moving = hum.MoveDirection.Magnitude > 0.05
    if moving then
        if not isMovingNow or not activeRunTrack then
            isMovingNow = true
            ensureRunTrackPlaying()
            status.Text = "🏃 " .. activeRunName .. " (corriendo)"
        elseif activeRunTrack then
            activeRunTrack:AdjustSpeed(animSpeed)
        end
    else
        if isMovingNow then
            isMovingNow = false
            stopRunTrackOnly()
            status.Text = "🏃 " .. activeRunName .. " (quieto)"
        end
    end
end)

-- ====== Actualizar velocidad general ======
local function setSpeed(newSpeed)
    newSpeed = math.clamp(newSpeed, MIN_SPEED, MAX_SPEED)
    animSpeed = math.floor(newSpeed * 10 + 0.5) / 10
    local ratio = (animSpeed - MIN_SPEED) / (MAX_SPEED - MIN_SPEED)
    sliderFill.Size = UDim2.new(ratio, 0, 1, 0)
    sliderKnob.Position = UDim2.new(ratio, 0, 0.5, 0)
    speedLabel.Text = string.format("Velocidad: %.1fx", animSpeed)

    if current and not paused then
        pcall(function() current:AdjustSpeed(animSpeed) end)
    end
    if activeRunTrack and isMovingNow then
        pcall(function() activeRunTrack:AdjustSpeed(animSpeed) end)
    end
end

local draggingSlider = false
local function updateSliderFromX(xPos)
    local absPos = sliderTrack.AbsolutePosition.X
    local absSize = sliderTrack.AbsoluteSize.X
    if absSize <= 0 then return end
    local alpha = math.clamp((xPos - absPos) / absSize, 0, 1)
    setSpeed(MIN_SPEED + alpha * (MAX_SPEED - MIN_SPEED))
end

sliderTrack.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        draggingSlider = true
        updateSliderFromX(i.Position.X)
    end
end)

sliderKnob.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType.Touch then
        draggingSlider = true
        updateSliderFromX(i.Position.X)
    end
end)

-- ====== Secciones en lista: EMOTES / CORRER / PACKS ======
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

header("CORRER (solo al moverse)")
for _, r in ipairs(RUN_ANIMS) do
    local b = Instance.new("TextButton", list)
    b.LayoutOrder = nextOrder()
    b.Size = UDim2.new(1, 0, 0, 38)
    b.BackgroundColor3 = GREEN
    b.Text = r[1]
    b.Font = Enum.Font.GothamBold
    b.TextSize = 16
    b.TextColor3 = WHITE
    corner(b, 10)
    runButtons[r[1]] = b
    b.MouseButton1Click:Connect(function() toggleRunMode(r) end)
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
        for k, inst in pairs(slots) do
            if inst then originals[char][k] = inst.AnimationId end
        end
    end
    A.Disabled = true
    for _, t in ipairs(hum:GetPlayingAnimationTracks()) do t:Stop() end
    for k, inst in pairs(slots) do
        if inst then
            local id = map and map[k]
            inst.AnimationId = id and ("rbxassetid://" .. id) or originals[char][k]
        end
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
    stopRunTrackOnly()
    isMovingNow = false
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
        current:AdjustSpeed(animSpeed)
        paused = false
        status.Text = "▶ " .. tostring(lastName)
    elseif not current and lastId then
        play(lastId, lastName)
    end
end)

stopBtn.MouseButton1Click:Connect(function()
    stopAnim()
    disableRunMode(true)
    status.Text = "Detenida"
end)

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

-- ====== Minimizar / cerrar / arrastrar / redimensionar bordes ======
local minimized = false
local normalSize = UDim2.new(0, DEF_W, 0, DEF_H)

local resizeGrip = Instance.new("TextButton", main)
resizeGrip.Size = UDim2.new(0, 24, 0, 24)
resizeGrip.Position = UDim2.new(1, -24, 1, -24)
resizeGrip.BackgroundColor3 = DARK
resizeGrip.Text = "↘"
resizeGrip.Font = Enum.Font.GothamBold
resizeGrip.TextSize = 14
resizeGrip.TextColor3 = WHITE
resizeGrip.ZIndex = 10
corner(resizeGrip, 8)

-- Bordes invisibles/sutiles para redimensionar desde borde derecho o inferior
local rightEdge = Instance.new("TextButton", main)
rightEdge.Size = UDim2.new(0, 8, 1, -28)
rightEdge.Position = UDim2.new(1, -4, 0, 12)
rightEdge.BackgroundTransparency = 1
rightEdge.Text = ""
rightEdge.AutoButtonColor = false
rightEdge.ZIndex = 9

local bottomEdge = Instance.new("TextButton", main)
bottomEdge.Size = UDim2.new(1, -28, 0, 8)
bottomEdge.Position = UDim2.new(0, 12, 1, -4)
bottomEdge.BackgroundTransparency = 1
bottomEdge.Text = ""
bottomEdge.AutoButtonColor = false
bottomEdge.ZIndex = 9

minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    body.Visible = not minimized
    resizeGrip.Visible = not minimized
    rightEdge.Visible = not minimized
    bottomEdge.Visible = not minimized
    if minimized then
        normalSize = main.Size
        main.Size = UDim2.new(0, main.Size.X.Offset, 0, 60)
        minBtn.Text = "+"
    else
        main.Size = normalSize
        minBtn.Text = "-"
    end
end)

closeBtn.MouseButton1Click:Connect(function()
    stopAnim()
    disableRunMode(true)
    if activePack then setAnimateIds(nil) end
    gui:Destroy()
end)

local dragging, dragStart, startPos = false, nil, nil
local resizingMode = nil -- "both", "right", "bottom"
local resizeStart, startSize = nil, nil

local function beginResize(mode, input)
    if minimized then return end
    resizingMode = mode
    resizeStart = input.Position
    startSize = main.Size
end

resizeGrip.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        beginResize("both", i)
    end
end)

rightEdge.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType.Touch then
        beginResize("right", i)
    end
end)

bottomEdge.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType.Touch then
        beginResize("bottom", i)
    end
end)

main.InputBegan:Connect(function(i)
    if resizingMode or draggingSlider then return end
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging, dragStart, startPos = true, i.Position, main.Position
    end
end)

UIS.InputChanged:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
        if draggingSlider then
            updateSliderFromX(i.Position.X)
        elseif resizingMode then
            local delta = i.Position - resizeStart
            local newW = startSize.X.Offset
            local newH = startSize.Y.Offset
            if resizingMode == "both" or resizingMode == "right" then
                newW = math.max(MIN_W, startSize.X.Offset + delta.X)
            end
            if resizingMode == "both" or resizingMode == "bottom" then
                newH = math.max(MIN_H, startSize.Y.Offset + delta.Y)
            end
            main.Size = UDim2.new(0, newW, 0, newH)
            normalSize = main.Size
        elseif dragging then
            local d = i.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end
end)

UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = false
        resizingMode = nil
        draggingSlider = false
    end
end)
