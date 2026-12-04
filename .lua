-- AnimaRosas | animaciones de pelea para R15
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local lp = Players.LocalPlayer

-- {nombre, id de animación}  (agregá más acá abajo)
local ANIMS = {
    {"Tajo de espada", 522635514},
    {"Estocada de espada", 522638767},
    {"Postura de herramienta", 507768375},
    {"Punch (tu emote)", 86556958399307},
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

local function corner(o, r) local c = Instance.new("UICorner", o) c.CornerRadius = UDim.new(0, r or 12) end

local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0, 420, 0, 560)
main.Position = UDim2.new(0.5, -210, 0.5, -280)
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
title.TextColor3 = Color3.new(1,1,1)
title.TextXAlignment = Enum.TextXAlignment.Left

local function topBtn(txt, x)
    local b = Instance.new("TextButton", main)
    b.Size = UDim2.new(0, 34, 0, 34)
    b.Position = UDim2.new(1, x, 0, 12)
    b.BackgroundColor3 = DARK
    b.Text = txt
    b.Font = Enum.Font.GothamBold
    b.TextSize = 20
    b.TextColor3 = Color3.new(1,1,1)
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
status.Text = "Elegí una animación"
status.Font = Enum.Font.Gotham
status.TextSize = 16
status.TextColor3 = Color3.new(1,1,1)
status.TextXAlignment = Enum.TextXAlignment.Left

local function button(txt, x, y, w, h)
    local b = Instance.new("TextButton", body)
    b.Size = UDim2.new(0, w, 0, h)
    b.Position = UDim2.new(0, x, 0, y)
    b.BackgroundColor3 = DARK
    b.Text = txt
    b.Font = Enum.Font.GothamBold
    b.TextSize = 16
    b.TextColor3 = Color3.new(1,1,1)
    corner(b, 12)
    return b
end

-- Fila 1
local randBtn  = button("🎲 Aleatoria", 15, 32, 125, 40)
local pauseBtn = button("⏸ Parar", 150, 32, 125, 40)
local backBtn  = button("↩ Volver", 285, 32, 120, 40)
-- Fila 2
local stopBtn  = button("⏹ Detener", 15, 80, 125, 36)
local autoBtn  = button("Auto: OFF", 150, 80, 125, 36)
local loopBtn  = button("Loop: ON", 285, 80, 120, 36)

local idBox = Instance.new("TextBox", body)
idBox.Size = UDim2.new(0, 325, 0, 34)
idBox.Position = UDim2.new(0, 15, 0, 124)
idBox.BackgroundColor3 = LIGHT
idBox.PlaceholderText = "Pegá un ID de animación acá"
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
local pad = Instance.new("UIPadding", list)
pad.PaddingTop, pad.PaddingLeft, pad.PaddingRight = UDim.new(0,6), UDim.new(0,6), UDim.new(0,6)

-- ====== Lógica de animaciones ======
local current, lastId, lastName
local paused = false
local looping, auto = true, false

local function getAnimator()
    local char = lp.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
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

local function play(id, name)
    local animator = getAnimator()
    if not animator then return end
    stopAnim()
    lastId, lastName = id, name
    local a = Instance.new("Animation")
    a.AnimationId = "rbxassetid://" .. tostring(id)
    local ok, track = pcall(function() return animator:LoadAnimation(a) end)
    if not ok or not track then status.Text = "❌ No se pudo cargar" return end
    track.Priority = Enum.AnimationPriority.Action4
    track.Looped = looping
    track:Play()
    current = track
    status.Text = "▶ " .. (name or tostring(id))
    task.delay(0.6, function()
        if current == track and track.Length == 0 then
            status.Text = "❌ Esa animación no carga: " .. (name or id)
        end
    end)
end

for _, d in ipairs(ANIMS) do
    local b = Instance.new("TextButton", list)
    b.Size = UDim2.new(1, 0, 0, 38)
    b.BackgroundColor3 = PINK
    b.Text = d[1]
    b.Font = Enum.Font.GothamBold
    b.TextSize = 16
    b.TextColor3 = Color3.new(1,1,1)
    corner(b, 10)
    b.MouseButton1Click:Connect(function() play(d[2], d[1]) end)
end

local function playRandom()
    local d = ANIMS[math.random(#ANIMS)]
    play(d[2], d[1])
end

randBtn.MouseButton1Click:Connect(playRandom)

-- Parar: congela la animación donde está
pauseBtn.MouseButton1Click:Connect(function()
    if current and not paused then
        current:AdjustSpeed(0)
        paused = true
        status.Text = "⏸ Pausada: " .. tostring(lastName)
    end
end)

-- Volver: retoma la pausa, o repite la última si estaba detenida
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
    main.Size = minimized and UDim2.new(0, 420, 0, 60) or UDim2.new(0, 420, 0, 560)
    minBtn.Text = minimized and "+" or "-"
end)
closeBtn.MouseButton1Click:Connect(function() stopAnim() gui:Destroy() end)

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
