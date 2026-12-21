-- BOBLOX | v0.3
-- Painel de diagnóstico para FPS UM TOQUE
-- Compatível com Delta Executor

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer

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

local espObjects = {}
local noclipConnection = nil
local originalCollides = {}

local featureButtons = {}
local verifyButton
local getButton
local espButton
local speedButton
local jumpButton
local noclipButton
local playerCount
local status
local keyBox

-- ============================================================
-- GUI (interface original mantida)
-- ============================================================
local parent = CoreGui
pcall(function()
    if gethui then
        parent = gethui()
    end
end)

local old = parent:FindFirstChild("BOBLOX")
if old then
    old:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "BOBLOX"
gui.ResetOnSpawn = false
gui.Parent = parent

local function corner(object)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = object
end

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

local window = Instance.new("Frame")
window.Size = UDim2.fromOffset(320, 380)
window.Position = UDim2.new(0.5, -160, 0.5, -190)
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
title.Text = "BOBLOX | TEST v0.2"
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

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -20, 1, -52)
content.Position = UDim2.fromOffset(10, 47)
content.BackgroundTransparency = 1
content.Parent = window

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 7)
layout.Parent = content

-- ============================================================
-- HELPERS DE UI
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
-- TELA DE AUTENTICAÇÃO
-- ============================================================
status = makeLabel("Status: aguardando Key")

keyBox = Instance.new("TextBox")
keyBox.Size = UDim2.new(1, 0, 0, 35)
keyBox.BackgroundColor3 = Color3.fromRGB(25, 30, 27)
keyBox.PlaceholderText = "Digite sua Key"
keyBox.Text = ""
keyBox.TextColor3 = Color3.new(1, 1, 1)
keyBox.ClearTextOnFocus = false
keyBox.Parent = content
corner(keyBox)

-- ============================================================
-- FUNÇÕES DE MOVIMENTAÇÃO
-- ============================================================
local function getHumanoid()
    local character = Player.Character
    return character and character:FindFirstChildOfClass("Humanoid")
end

local function applySpeed()
    local humanoid = getHumanoid()
    if humanoid then
        humanoid.WalkSpeed = speedEnabled and 28 or 16
    end
end

local function applyJump()
    local humanoid = getHumanoid()
    if humanoid then
        humanoid.UseJumpPower = true
        humanoid.JumpPower = jumpEnabled and 70 or 50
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
            pcall(function()
                part.CanCollide = val
            end)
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
    if player == Player or not espEnabled or not authenticated then
        return
    end

    local character = player.Character
    if not character then return end

    local head = character:FindFirstChild("Head")
    if not head then return end

    removeESP(player)

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "BOBLOX_TEST_ESP"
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
            local myCharacter = Player.Character
            local myRoot = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")
            local targetCharacter = player.Character
            local targetRoot = targetCharacter and targetCharacter:FindFirstChild("HumanoidRootPart")

            if myRoot and targetRoot then
                local distance = (myRoot.Position - targetRoot.Position).Magnitude
                text.Text = player.Name .. " | " .. math.floor(distance) .. "m"
            else
                text.Text = player.Name .. " | --"
            end

            task.wait(0.2)
        end

        removeESP(player)
    end)
end

local function refreshESP()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= Player then
            createESP(player)
        end
    end
end

local function toggleESP()
    espEnabled = not espEnabled

    if espEnabled then
        refreshESP()
    else
        for player in pairs(espObjects) do
            removeESP(player)
        end
    end

    if espButton then
        espButton.Text = "ESP: " .. (espEnabled and "ON" or "OFF")
    end
end

-- ============================================================
-- CONSTRUÇÃO DO PAINEL PRINCIPAL
-- ============================================================
local function buildMainPanel()
    title.Text = "BOBLOX | PAINEL"

    espButton = makeButton("ESP: OFF", toggleESP)
    table.insert(featureButtons, espButton)

    speedButton = makeButton("VELOCIDADE: OFF", function()
        speedEnabled = not speedEnabled
        applySpeed()
        speedButton.Text = "VELOCIDADE: " .. (speedEnabled and "ON" or "OFF")
    end)
    table.insert(featureButtons, speedButton)

    jumpButton = makeButton("PULO: OFF", function()
        jumpEnabled = not jumpEnabled
        applyJump()
        jumpButton.Text = "PULO: " .. (jumpEnabled and "ON" or "OFF")
    end)
    table.insert(featureButtons, jumpButton)

    noclipButton = makeButton("NOCLIP: OFF", function()
        noclipEnabled = not noclipEnabled
        if noclipEnabled then
            enableNoclip()
        else
            disableNoclip()
        end
        noclipButton.Text = "NOCLIP: " .. (noclipEnabled and "ON" or "OFF")
    end)
    table.insert(featureButtons, noclipButton)

    playerCount = makeLabel("Jogadores: " .. #Players:GetPlayers() .. "/16")
end

-- ============================================================
-- VERIFICAÇÃO DE KEY
-- ============================================================
local function verifyKey()
    if authenticated then
        return
    end

    if not requestFunction then
        status.Text = "HTTP indisponível"
        return
    end

    if keyBox.Text == "" then
        status.Text = "Digite sua Key primeiro"
        return
    end

    status.Text = "Verificando Key..."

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
        status.Text = "Erro de conexão"
        return
    end

    local decoded, result = pcall(function()
        return HttpService:JSONDecode(response.Body)
    end)

    if not decoded or type(result) ~= "table" then
        status.Text = "Resposta inválida da API"
        return
    end

    if result.valid == true then
        authenticated = true

        status.Text = "ACESSO AUTORIZADO!"

        -- 修复关键：彻底销毁认证控件，再重建内容
        for _, child in ipairs(content:GetChildren()) do
            if child ~= layout then
                child:Destroy()
            end
        end

        keyBox = nil
        verifyButton = nil
        getButton = nil
        status = nil

        task.wait(0.3)
        buildMainPanel()
    else
        status.Text = result.message or "Key inválida ou expirada"
    end
end

-- ============================================================
-- BOTÕES DE AUTENTICAÇÃO
-- ============================================================
verifyButton = makeButton("VERIFICAR KEY", verifyKey)

getButton = makeButton("GET KEY", function()
    pcall(function()
        if setclipboard then
            setclipboard(SITE_URL)
        end
    end)

    pcall(function()
        if openbrowser then
            openbrowser(SITE_URL)
        end
    end)

    if status then
        status.Text = "Link da Key copiado"
    end
end)

-- ============================================================
-- EVENTOS DE JOGADORES
-- ============================================================
Players.PlayerAdded:Connect(function(player)
    if player == Player then return end

    if playerCount then
        playerCount.Text = "Jogadores: " .. #Players:GetPlayers() .. "/16"
    end

    player.CharacterAdded:Connect(function()
        task.wait(1)
        if espEnabled and authenticated then
            createESP(player)
        end
    end)
end)

Players.PlayerRemoving:Connect(function(player)
    removeESP(player)
    if playerCount then
        playerCount.Text = "Jogadores: " .. #Players:GetPlayers() .. "/16"
    end
end)

-- ============================================================
-- EVENTO DE RENASCIMENTO DO PRÓPRIO JOGADOR
-- ============================================================
Player.CharacterAdded:Connect(function()
    task.wait(0.5)

    if speedEnabled then applySpeed() end
    if jumpEnabled then applyJump() end

    if noclipEnabled then
        disableNoclip()
        enableNoclip()
    end

    if espEnabled and authenticated then
        refreshESP()
    end
end)

-- ============================================================
-- INICIALIZAÇÃO
-- ============================================================
print("[BOBLOX] v0.3 carregada")