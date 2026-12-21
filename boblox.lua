-- BOBLOX | v0.3
-- Painel com autenticação Supabase + ESP + Aimbot + Auto-Shoot
-- Compatível com Delta Executor

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local API_URL = "https://zisdhomfkajbxaapkhkq.supabase.co/functions/v1/roblox-api"
local PUBLIC_KEY = "sb_publishable_uTn_O_RPJ86eu2-z8uOnug_Cs4dAmhk"
local SITE_URL = "https://romuloyanramos.github.io/roblox-key-system/"

local GREEN = Color3.fromRGB(45, 255, 110)
local DARK = Color3.fromRGB(10, 13, 11)

local requestFunction = request or http_request

-- ============================================================
-- ESTADO GLOBAL
-- ============================================================
local authenticated = false
local espEnabled = false
local speedEnabled = false
local jumpEnabled = false
local noclipEnabled = false
local aimbotEnabled = false
local autoShootEnabled = false

local espObjects = {}
local noclipConnection = nil
local originalCollides = {}
local aimbotConnection = nil
local autoShootConnection = nil

local espButton, speedButton, jumpButton, noclipButton
local aimbotButton, autoShootButton
local playerCountLabel
local statusLabel
local keyBox

-- ============================================================
-- GUI
-- ============================================================
local parent = CoreGui
pcall(function()
    if gethui then
        parent = gethui()
    end
end)

local old = parent:FindFirstChild("BOBLOX")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "BOBLOX"
gui.ResetOnSpawn = false
gui.Parent = parent

local function corner(object)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = object
end

-- Botão flutuante
local orb = Instance.new("TextButton")
orb.Size = UDim2.fromOffset(55, 55)
orb.Position = UDim2.new(0, 20, 0.4, 0)
orb.BackgroundColor3 = DARK
orb.Text = "B"
orb.TextColor3 = GREEN
orb.TextSize = 27
orb.Font = Enum.Font.GothamBold
orb.Active = true
orb.Draggable = true
orb.Parent = gui
corner(orb)

local orbStroke = Instance.new("UIStroke")
orbStroke.Color = GREEN
orbStroke.Thickness = 2
orbStroke.Parent = orb

-- Janela principal
local window = Instance.new("Frame")
window.Size = UDim2.fromOffset(320, 420)
window.Position = UDim2.new(0.5, -160, 0.5, -210)
window.BackgroundColor3 = DARK
window.Parent = gui
corner(window)

local stroke = Instance.new("UIStroke")
stroke.Color = GREEN
stroke.Thickness = 1.5
stroke.Parent = window

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -45, 0, 42)
title.BackgroundTransparency = 1
title.Text = "BOBLOX | v0.4"
title.TextColor3 = GREEN
title.TextSize = 19
title.Font = Enum.Font.GothamBold
title.Parent = window

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(35, 35)
close.Position = UDim2.new(1, -38, 0, 3)
close.BackgroundTransparency = 1
close.Text = "X"
close.TextColor3 = GREEN
close.TextSize = 18
close.Parent = window

close.MouseButton1Click:Connect(function()
    window.Visible = false
end)

orb.MouseButton1Click:Connect(function()
    window.Visible = not window.Visible
end)

-- Container de conteúdo
local content = Instance.new("Frame")
content.Size = UDim2.new(1, -20, 1, -52)
content.Position = UDim2.fromOffset(10, 47)
content.BackgroundTransparency = 1
content.Parent = window

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 7)
layout.Parent = content

-- ============================================================
-- HELPERS
-- ============================================================
local function makeLabel(text)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 28)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = GREEN
    l.TextSize = 13
    l.Font = Enum.Font.Gotham
    l.Parent = content
    return l
end

local function makeButton(text, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 34)
    b.BackgroundColor3 = Color3.fromRGB(20, 35, 25)
    b.Text = text
    b.TextColor3 = GREEN
    b.TextSize = 13
    b.Font = Enum.Font.GothamBold
    b.Parent = content
    corner(b)
    b.MouseButton1Click:Connect(callback)
    return b
end

-- ============================================================
-- TELA DE AUTENTICAÇÃO (Frame independente)
-- ============================================================
local authFrame = Instance.new("Frame")
authFrame.Size = UDim2.new(1, 0, 0, 200)
authFrame.BackgroundTransparency = 1
authFrame.Parent = content

local authLayout = Instance.new("UIListLayout")
authLayout.Padding = UDim.new(0, 7)
authLayout.Parent = authFrame

statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, 0, 0, 28)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Status: aguardando Key"
statusLabel.TextColor3 = GREEN
statusLabel.TextSize = 13
statusLabel.Font = Enum.Font.Gotham
statusLabel.Parent = authFrame

keyBox = Instance.new("TextBox")
keyBox.Size = UDim2.new(1, 0, 0, 35)
keyBox.BackgroundColor3 = Color3.fromRGB(25, 30, 27)
keyBox.PlaceholderText = "Digite sua Key"
keyBox.Text = ""
keyBox.TextColor3 = Color3.new(1, 1, 1)
keyBox.ClearTextOnFocus = false
keyBox.Parent = authFrame
corner(keyBox)

-- ============================================================
-- PAINEL PRINCIPAL (Frame independente, oculto inicialmente)
-- ============================================================
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(1, 0, 0, 320)
mainFrame.BackgroundTransparency = 1
mainFrame.Visible = false
mainFrame.Parent = content

local mainLayout = Instance.new("UIListLayout")
mainLayout.Padding = UDim.new(0, 7)
mainLayout.Parent = mainFrame

local function makeMainButton(text, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 34)
    b.BackgroundColor3 = Color3.fromRGB(20, 35, 25)
    b.Text = text
    b.TextColor3 = GREEN
    b.TextSize = 13
    b.Font = Enum.Font.GothamBold
    b.Parent = mainFrame
    corner(b)
    b.MouseButton1Click:Connect(callback)
    return b
end

-- ============================================================
-- MOVIMENTAÇÃO
-- ============================================================
local function getHumanoid()
    local char = Player.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function applySpeed()
    local h = getHumanoid()
    if h then h.WalkSpeed = speedEnabled and 28 or 16 end
end

local function applyJump()
    local h = getHumanoid()
    if h then
        h.UseJumpPower = true
        h.JumpPower = jumpEnabled and 70 or 50
    end
end

-- ============================================================
-- NOCLIP
-- ============================================================
local function enableNoclip()
    if noclipConnection then return end
    local char = Player.Character
    if char then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                originalCollides[part] = part.CanCollide
                part.CanCollide = false
            end
        end
    end
    noclipConnection = RunService.Stepped:Connect(function()
        local c = Player.Character
        if not c then return end
        for _, part in ipairs(c:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end)
end

local function disableNoclip()
    if noclipConnection then
        noclipConnection:Disconnect()
        noclipConnection = nil
    end
    for part, val in pairs(originalCollides) do
        if part and part.Parent and part:IsA("BasePart") then
            pcall(function() part.CanCollide = val end)
        end
    end
    originalCollides = {}
end

-- ============================================================
-- ESP
-- ============================================================
local function removeESP(player)
    if espObjects[player] then
        espObjects[player]:Destroy()
        espObjects[player] = nil
    end
end

local function createESP(player)
    if player == Player or not espEnabled or not authenticated then return end
    local char = player.Character
    if not char then return end
    local head = char:FindFirstChild("Head")
    if not head then return end
    removeESP(player)

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "BOBLOX_ESP"
    billboard.Size = UDim2.fromOffset(180, 35)
    billboard.StudsOffset = Vector3.new(0, 2.5, 0)
    billboard.AlwaysOnTop = true
    billboard.Adornee = head
    billboard.Parent = gui

    local text = Instance.new("TextLabel")
    text.Size = UDim2.fromScale(1, 1)
    text.BackgroundTransparency = 1
    text.TextColor3 = GREEN
    text.TextStrokeTransparency = 0
    text.TextSize = 13
    text.Font = Enum.Font.GothamBold
    text.Parent = billboard

    espObjects[player] = billboard

    task.spawn(function()
        while espEnabled and billboard.Parent do
            local myRoot = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
            local targetRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            if myRoot and targetRoot then
                local dist = (myRoot.Position - targetRoot.Position).Magnitude
                text.Text = player.Name .. " | " .. math.floor(dist) .. "m"
            else
                text.Text = player.Name .. " | --"
            end
            task.wait(0.2)
        end
        removeESP(player)
    end)
end

local function refreshESP()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= Player then createESP(p) end
    end
end

-- ============================================================
-- AIMBOT (câmera)
-- ============================================================
local function getClosestTarget()
    local mousePos = UserInputService:GetMouseLocation()
    local closest, minDist = nil, math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= Player and p.Character then
            local head = p.Character:FindFirstChild("Head")
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            if head and hum and hum.Health > 0 then
                local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position)
                if onScreen then
                    local dist = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
                    if dist < minDist and dist < 150 then -- FOV 150
                        minDist = dist
                        closest = head
                    end
                end
            end
        end
    end
    return closest
end

local function startAimbot()
    if aimbotConnection then return end
    aimbotConnection = RunService.RenderStepped:Connect(function()
        if not aimbotEnabled or not authenticated then return end
        local target = getClosestTarget()
        if target then
            local camPos = Camera.CFrame.Position
            Camera.CFrame = Camera.CFrame:Lerp(
                CFrame.new(camPos, target.Position),
                0.15
            )
        end
    end)
end

local function stopAimbot()
    if aimbotConnection then
        aimbotConnection:Disconnect()
        aimbotConnection = nil
    end
end

-- ============================================================
-- AUTO-SHOOT
-- ============================================================
local function startAutoShoot()
    if autoShootConnection then return end
    autoShootConnection = RunService.RenderStepped:Connect(function()
        if not autoShootEnabled or not authenticated then return end
        if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
            if mouse1click then
                mouse1click()
            end
        end
    end)
end

local function stopAutoShoot()
    if autoShootConnection then
        autoShootConnection:Disconnect()
        autoShootConnection = nil
    end
end

-- ============================================================
-- CONSTRUÇÃO DO PAINEL PRINCIPAL
-- ============================================================
local function buildMainPanel()
    espButton = makeMainButton("ESP: OFF", function()
        espEnabled = not espEnabled
        if espEnabled then refreshESP()
        else for p in pairs(espObjects) do removeESP(p) end end
        espButton.Text = "ESP: " .. (espEnabled and "ON" or "OFF")
    end)

    speedButton = makeMainButton("VELOCIDADE: OFF", function()
        speedEnabled = not speedEnabled
        applySpeed()
        speedButton.Text = "VELOCIDADE: " .. (speedEnabled and "ON" or "OFF")
    end)

    jumpButton = makeMainButton("PULO: OFF", function()
        jumpEnabled = not jumpEnabled
        applyJump()
        jumpButton.Text = "PULO: " .. (jumpEnabled and "ON" or "OFF")
    end)

    noclipButton = makeMainButton("NOCLIP: OFF", function()
        noclipEnabled = not noclipEnabled
        if noclipEnabled then enableNoclip() else disableNoclip() end
        noclipButton.Text = "NOCLIP: " .. (noclipEnabled and "ON" or "OFF")
    end)

    aimbotButton = makeMainButton("AIMBOT: OFF", function()
        aimbotEnabled = not aimbotEnabled
        if aimbotEnabled then startAimbot() else stopAimbot() end
        aimbotButton.Text = "AIMBOT: " .. (aimbotEnabled and "ON" or "OFF")
    end)

    autoShootButton = makeMainButton("AUTO-SHOOT: OFF", function()
        autoShootEnabled = not autoShootEnabled
        if autoShootEnabled then startAutoShoot() else stopAutoShoot() end
        autoShootButton.Text = "AUTO-SHOOT: " .. (autoShootEnabled and "ON" or "OFF")
    end)

    playerCountLabel = Instance.new("TextLabel")
    playerCountLabel.Size = UDim2.new(1, 0, 0, 28)
    playerCountLabel.BackgroundTransparency = 1
    playerCountLabel.Text = "Jogadores: " .. #Players:GetPlayers()
    playerCountLabel.TextColor3 = GREEN
    playerCountLabel.TextSize = 13
    playerCountLabel.Font = Enum.Font.Gotham
    playerCountLabel.Parent = mainFrame
end

-- ============================================================
-- AUTENTICAÇÃO
-- ============================================================
local function verifyKey()
    if authenticated then return end
    if not requestFunction then
        statusLabel.Text = "HTTP indisponível"
        return
    end
    if keyBox.Text == "" then
        statusLabel.Text = "Digite sua Key primeiro"
        return
    end

    statusLabel.Text = "Verificando Key..."

    local success, response = pcall(function()
        return requestFunction({
            Url = API_URL,
            Method = "POST",
            Headers = {
                ["Content-Type"] = "application/json",
                ["apikey"] = PUBLIC_KEY,
                ["Authorization"] = "Bearer " .. PUBLIC_KEY
            },
            Body = HttpService:JSONEncode({
                action = "verify",
                player_id = Player.Name,
                key = keyBox.Text
            })
        })
    end)

    if not success or not response or not response.Body then
        statusLabel.Text = "Erro de conexão"
        return
    end

    local decoded, result = pcall(function()
        return HttpService:JSONDecode(response.Body)
    end)

    if not decoded or type(result) ~= "table" then
        statusLabel.Text = "Resposta inválida"
        return
    end

    if result.valid == true then
        authenticated = true
        statusLabel.Text = "ACESSO AUTORIZADO!"
        task.wait(0.3)
        authFrame.Visible = false
        mainFrame.Visible = true
        buildMainPanel()
    else
        statusLabel.Text = result.message or "Key inválida ou expirada"
    end
end

-- ============================================================
-- BOTÕES DE AUTENTICAÇÃO
-- ============================================================
local verifyButton = Instance.new("TextButton")
verifyButton.Size = UDim2.new(1, 0, 0, 34)
verifyButton.BackgroundColor3 = Color3.fromRGB(20, 35, 25)
verifyButton.Text = "VERIFICAR KEY"
verifyButton.TextColor3 = GREEN
verifyButton.TextSize = 13
verifyButton.Font = Enum.Font.GothamBold
verifyButton.Parent = authFrame
corner(verifyButton)
verifyButton.MouseButton1Click:Connect(verifyKey)

local getButton = Instance.new("TextButton")
getButton.Size = UDim2.new(1, 0, 0, 34)
getButton.BackgroundColor3 = Color3.fromRGB(20, 35, 25)
getButton.Text = "GET KEY"
getButton.TextColor3 = GREEN
getButton.TextSize = 13
getButton.Font = Enum.Font.GothamBold
getButton.Parent = authFrame
corner(getButton)

getButton.MouseButton1Click:Connect(function()
    pcall(function()
        if setclipboard then setclipboard(SITE_URL) end
    end)
    pcall(function()
        if openbrowser then openbrowser(SITE_URL) end
    end)
    statusLabel.Text = "Link da Key copiado"
end)

-- ============================================================
-- EVENTOS DE JOGADORES
-- ============================================================
Players.PlayerAdded:Connect(function(player)
    if player == Player then return end
    if playerCountLabel then
        playerCountLabel.Text = "Jogadores: " .. #Players:GetPlayers()
    end
    player.CharacterAdded:Connect(function()
        task.wait(1)
        if espEnabled and authenticated then createESP(player) end
    end)
end)

Players.PlayerRemoving:Connect(function(player)
    removeESP(player)
    if playerCountLabel then
        playerCountLabel.Text = "Jogadores: " .. #Players:GetPlayers()
    end
end)

Player.CharacterAdded:Connect(function()
    task.wait(0.5)
    if speedEnabled then applySpeed() end
    if jumpEnabled then applyJump() end
    if noclipEnabled then
        disableNoclip()
        enableNoclip()
    end
    if espEnabled and authenticated then refreshESP() end
end)

-- ============================================================
-- INICIALIZAÇÃO
-- ============================================================
print("[BOBLOX] v0.3 carregada")