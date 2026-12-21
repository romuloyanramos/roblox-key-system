-- BOBLOX | v0.7 (Parte 1/2)
-- Painel para [FPS] Um Toque
-- Compatível com Delta Executor

local Players           = game:GetService("Players")
local HttpService       = game:GetService("HttpService")
local CoreGui           = game:GetService("CoreGui")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local API_URL    = "https://zisdhomfkajbxaapkhkq.supabase.co/functions/v1/roblox-api"
local PUBLIC_KEY = "sb_publishable_uTn_O_RPJ86eu2-z8uOnug_Cs4dAmhk"
local SITE_URL   = "https://romuloyanramos.github.io/roblox-key-system/"

local requestFunction = request or http_request

-- ============================================================
-- ESTADO GLOBAL
-- ============================================================
local authenticated   = false
local espEnabled      = false
local speedEnabled    = false
local jumpEnabled     = false
local noclipEnabled   = false
local aimbotEnabled   = false

local espObjects      = {}
local noclipConn      = nil
local aimbotConn      = nil
local originalCollides = {}

local statusLabel, keyBox
local espBtn, speedBtn, jumpBtn, noclipBtn, aimBtn, autoBtn

-- ============================================================
-- ESCOLHA DE PARENT (robusta)
-- ============================================================
local function pickParent()
    if gethui then
        local ok, hui = pcall(gethui)
        if ok and hui then
            return hui
        end
    end
    local ok2, cg = pcall(function() return CoreGui end)
    if ok2 and cg then
        return cg
    end
    return Player:WaitForChild("PlayerGui")
end

-- ============================================================
-- CONSTRUÇÃO DE TODA A GUI (função reutilizável)
-- ============================================================
local gui, orb, win

local function buildGUI()
    local parent = pickParent()
    local old = parent:FindFirstChild("BOBLOX")
    if old then old:Destroy() end

    gui = Instance.new("ScreenGui")
    gui.Name = "BOBLOX"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 999
    gui.Parent = parent

    local function corner(obj, radius)
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, radius or 8)
        c.Parent = obj
    end

    -- ========================================================
    -- BOTÃO FLUTUANTE "B" (arrasto manual + clamp)
    -- ========================================================
    orb = Instance.new("TextButton")
    orb.Name = "BOBLOX_ORB"
    orb.Size = UDim2.fromOffset(55, 55)
    orb.Position = UDim2.new(0, 20, 0.4, 0)
    orb.BackgroundColor3 = Color3.fromRGB(10, 13, 11)
    orb.Text = "B"
    orb.TextColor3 = Color3.fromRGB(45, 255, 110)
    orb.TextSize = 27
    orb.Font = Enum.Font.GothamBold
    orb.Active = true
    orb.Draggable = false
    orb.ZIndex = 50
    orb.Parent = gui
    corner(orb)

    local orbStroke = Instance.new("UIStroke")
    orbStroke.Color = Color3.fromRGB(45, 255, 110)
    orbStroke.Thickness = 2
    orbStroke.Parent = orb

    local orbDragging = false
    local orbDragStart, orbStartPos

    local function clampOrb()
        local vp = Camera.ViewportSize
        local x = orb.Position.X.Offset
        local y = orb.Position.Y.Offset
        local w, h = orb.Size.X.Offset, orb.Size.Y.Offset
        x = math.clamp(x, 0, vp.X - w)
        y = math.clamp(y, 0, vp.Y - h)
        orb.Position = UDim2.new(0, x, 0, y)
    end

    orb.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            orbDragging = true
            orbDragStart = Vector2.new(input.Position.X, input.Position.Y)
            orbStartPos  = Vector2.new(orb.Position.X.Offset, orb.Position.Y.Offset)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if not orbDragging then return end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement
            and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local delta = Vector2.new(input.Position.X, input.Position.Y) - orbDragStart
        if delta.Magnitude > 6 then
            orb.Position = UDim2.new(
                0, orbStartPos.X + delta.X,
                0, orbStartPos.Y + delta.Y
            )
            clampOrb()
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            orbDragging = false
        end
    end)

    -- ========================================================
    -- JANELA PRINCIPAL
    -- ========================================================
    win = Instance.new("Frame")
    win.Name = "BOBLOX_WIN"
    win.Size = UDim2.fromOffset(320, 440)
    win.Position = UDim2.new(0.5, -160, 0.5, -220)
    win.BackgroundColor3 = Color3.fromRGB(10, 13, 11)
    win.Active = true
    win.ClipsDescendants = true
    win.ZIndex = 40
    win.Parent = gui
    corner(win, 10)

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(45, 255, 110)
    stroke.Thickness = 1.5
    stroke.Parent = win

    local titleBar = Instance.new("Frame")
    titleBar.Size = UDim2.new(1, 0, 0, 42)
    titleBar.BackgroundTransparency = 1
    titleBar.Active = true
    titleBar.ZIndex = 41
    titleBar.Parent = win

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -45, 1, 0)
    title.BackgroundTransparency = 1
    title.Text = "BOBLOX | Um Toque"
    title.TextColor3 = Color3.fromRGB(45, 255, 110)
    title.TextSize = 18
    title.Font = Enum.Font.GothamBold
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.ZIndex = 42
    title.Parent = titleBar

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.fromOffset(35, 35)
    closeBtn.Position = UDim2.new(1, -38, 0, 3)
    closeBtn.BackgroundTransparency = 1
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Color3.fromRGB(45, 255, 110)
    closeBtn.TextSize = 18
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.Active = true
    closeBtn.ZIndex = 43
    closeBtn.Parent = win

    closeBtn.MouseButton1Click:Connect(function()
        win.Visible = false
    end)

    orb.MouseButton1Click:Connect(function()
        win.Visible = not win.Visible
    end)

    -- ========================================================
    -- ARRASTO DA JANELA (título)
    -- ========================================================
    local dragging, dragStart, startPos

    titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging  = true
            dragStart = Vector2.new(input.Position.X, input.Position.Y)
            startPos  = win.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement
            and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
        win.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    -- ========================================================
    -- SCROLL
    -- ========================================================
    local scrolling = Instance.new("ScrollingFrame")
    scrolling.Size = UDim2.new(1, -12, 1, -50)
    scrolling.Position = UDim2.fromOffset(6, 44)
    scrolling.BackgroundTransparency = 1
    scrolling.BorderSizePixel = 0
    scrolling.CanvasSize = UDim2.new(0, 0, 0, 0)
    scrolling.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scrolling.ScrollBarThickness = 8
    scrolling.ScrollBarImageColor3 = Color3.fromRGB(45, 255, 110)
    scrolling.ScrollingDirection = Enum.ScrollingDirection.Y
    scrolling.ElasticBehavior = Enum.ElasticBehavior.Never
    scrolling.ZIndex = 41
    scrolling.Parent = win

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = scrolling

    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 4)
    padding.PaddingLeft = UDim.new(0, 4)
    padding.PaddingRight = UDim.new(0, 6)
    padding.PaddingBottom = UDim.new(0, 4)
    padding.Parent = scrolling

    -- ========================================================
    -- AUTENTICAÇÃO
    -- ========================================================
    local authFrame = Instance.new("Frame")
    authFrame.Size = UDim2.new(1, 0, 0, 150)
    authFrame.BackgroundTransparency = 1
    authFrame.LayoutOrder = 1
    authFrame.Parent = scrolling

    local authLayout = Instance.new("UIListLayout")
    authLayout.Padding = UDim.new(0, 7)
    authLayout.SortOrder = Enum.SortOrder.LayoutOrder
    authLayout.Parent = authFrame

    statusLabel = Instance.new("TextLabel")
    statusLabel.Size = UDim2.new(1, 0, 0, 28)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Text = "Aguardando Key..."
    statusLabel.TextColor3 = Color3.fromRGB(45, 255, 110)
    statusLabel.TextSize = 13
    statusLabel.Font = Enum.Font.Gotham
    statusLabel.LayoutOrder = 1
    statusLabel.Parent = authFrame

    keyBox = Instance.new("TextBox")
    keyBox.Size = UDim2.new(1, 0, 0, 35)
    keyBox.BackgroundColor3 = Color3.fromRGB(25, 30, 27)
    keyBox.PlaceholderText = "Digite sua Key"
    keyBox.Text = ""
    keyBox.TextColor3 = Color3.new(1, 1, 1)
    keyBox.PlaceholderColor3 = Color3.fromRGB(120, 140, 125)
    keyBox.ClearTextOnFocus = false
    keyBox.TextSize = 14
    keyBox.Font = Enum.Font.Gotham
    keyBox.LayoutOrder = 2
    keyBox.Parent = authFrame
    corner(keyBox)

    -- ========================================================
    -- PAINEL PRINCIPAL (oculto)
    -- ========================================================
    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(1, 0, 0, 0)
    mainFrame.BackgroundTransparency = 1
    mainFrame.Visible = false
    mainFrame.LayoutOrder = 2
    mainFrame.AutomaticSize = Enum.AutomaticSize.Y
    mainFrame.Parent = scrolling

    local mainLayout = Instance.new("UIListLayout")
    mainLayout.Padding = UDim.new(0, 6)
    mainLayout.SortOrder = Enum.SortOrder.LayoutOrder
    mainLayout.Parent = mainFrame

    local function makeMainBtn(text, callback)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, 0, 0, 34)
        b.BackgroundColor3 = Color3.fromRGB(20, 35, 25)
        b.Text = text
        b.TextColor3 = Color3.fromRGB(45, 255, 110)
        b.TextSize = 13
        b.Font = Enum.Font.GothamBold
        b.Active = true
        b.AutoButtonColor = true
        b.Parent = mainFrame
        corner(b)
        if callback then
            b.MouseButton1Click:Connect(callback)
        end
        return b
    end

    -- ========================================================
    -- FUNÇÕES DE PERSONAGEM
    -- ========================================================
    local function getHumanoid()
        local c = Player.Character
        return c and c:FindFirstChildOfClass("Humanoid")
    end

    -- ========================================================
    -- ESP
    -- ========================================================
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
        removeESP(player)

        local hl = Instance.new("Highlight")
        hl.Name = "BOBLOX_ESP"
        hl.FillColor = Color3.fromRGB(45, 255, 110)
        hl.FillTransparency = 0.6
        hl.OutlineColor = Color3.fromRGB(45, 255, 110)
        hl.OutlineTransparency = 0
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Adornee = char
        hl.Parent = char

        espObjects[player] = hl
    end

    local function refreshESP()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= Player then createESP(p) end
        end
    end

    local function toggleESP()
        espEnabled = not espEnabled
        if espEnabled then
            refreshESP()
        else
            for p in pairs(espObjects) do removeESP(p) end
        end
        if espBtn then
            espBtn.Text = "ESP: " .. (espEnabled and "ON" or "OFF")
        end
    end

    -- ========================================================
    -- AIMBOT
    -- ========================================================
    local AIM_FOV = 150
    local AIM_SMOOTH = 0.15

    local function getClosestTarget()
        local mousePos = UserInputService:GetMouseLocation()
        local closest, minDist = nil, AIM_FOV
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= Player and p.Character then
                local head = p.Character:FindFirstChild("Head")
                local hum  = p.Character:FindFirstChildOfClass("Humanoid")
                if head and hum and hum.Health > 0 then
                    local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position)
                    if onScreen then
                        local dist = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
                        if dist < minDist then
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
        if aimbotConn then return end
        aimbotConn = RunService.RenderStepped:Connect(function()
            if not aimbotEnabled or not authenticated then return end
            local target = getClosestTarget()
            if target then
                local camPos = Camera.CFrame.Position
                Camera.CFrame = Camera.CFrame:Lerp(
                    CFrame.new(camPos, target.Position),
                    AIM_SMOOTH
                )
            end
        end)
    end

    local function stopAimbot()
        if aimbotConn then
            aimbotConn:Disconnect()
            aimbotConn = nil
        end
    end

    -- ========================================================
    -- NOCLIP
    -- ========================================================
    local function enableNoclip()
        if noclipConn then return end
        noclipConn = RunService.Heartbeat:Connect(function()
            local c = Player.Character
            if not c then return end
            for _, part in ipairs(c:GetDescendants()) do
                if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                    part.CanCollide = false
                end
            end
        end)
    end

    local function disableNoclip()
        if noclipConn then
            noclipConn:Disconnect()
            noclipConn = nil
        end
        for part, val in pairs(originalCollides) do
            if part and part.Parent then
                pcall(function() part.CanCollide = val end)
            end
        end
        originalCollides = {}
    end    -- ========================================================
    -- PAINEL PRINCIPAL (construção dos botões)
    -- ========================================================
    local function buildMainPanel()
        if mainFrame:FindFirstChild("BOBLOX_PLAYER_COUNT") then
            return
        end

        espBtn = makeMainBtn("ESP: OFF", toggleESP)
        espBtn.LayoutOrder = 1

        speedBtn = makeMainBtn("VELOCIDADE: OFF", function()
            speedEnabled = not speedEnabled
            local h = getHumanoid()
            if h then
                h.WalkSpeed = speedEnabled and 28 or 16
            end
            speedBtn.Text = "VELOCIDADE: " .. (speedEnabled and "ON" or "OFF")
        end)
        speedBtn.LayoutOrder = 2

        jumpBtn = makeMainBtn("PULO: OFF", function()
            jumpEnabled = not jumpEnabled
            local h = getHumanoid()
            if h then
                h.UseJumpPower = true
                h.JumpPower = jumpEnabled and 70 or 50
            end
            jumpBtn.Text = "PULO: " .. (jumpEnabled and "ON" or "OFF")
        end)
        jumpBtn.LayoutOrder = 3

        noclipBtn = makeMainBtn("NOCLIP: OFF", function()
            noclipEnabled = not noclipEnabled
            if noclipEnabled then enableNoclip() else disableNoclip() end
            noclipBtn.Text = "NOCLIP: " .. (noclipEnabled and "ON" or "OFF")
        end)
        noclipBtn.LayoutOrder = 4

        aimBtn = makeMainBtn("AIMBOT: OFF", function()
            aimbotEnabled = not aimbotEnabled
            if aimbotEnabled then startAimbot() else stopAimbot() end
            aimBtn.Text = "AIMBOT: " .. (aimbotEnabled and "ON" or "OFF")
        end)
        aimBtn.LayoutOrder = 5

        autoBtn = makeMainBtn("AUTO-TIRO: EM DESENVOLVIMENTO", nil)
        autoBtn.LayoutOrder = 6
        autoBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
        autoBtn.TextColor3 = Color3.fromRGB(120, 140, 125)
        autoBtn.AutoButtonColor = false

        local countLabel = Instance.new("TextLabel")
        countLabel.Name = "BOBLOX_PLAYER_COUNT"
        countLabel.Size = UDim2.new(1, 0, 0, 28)
        countLabel.BackgroundTransparency = 1
        countLabel.Text = "Jogadores: " .. #Players:GetPlayers()
        countLabel.TextColor3 = Color3.fromRGB(45, 255, 110)
        countLabel.TextSize = 13
        countLabel.Font = Enum.Font.Gotham
        countLabel.LayoutOrder = 7
        countLabel.Parent = mainFrame
    end

    -- ========================================================
    -- VERIFICAÇÃO DE KEY
    -- ========================================================
    local function verifyKey()
        if authenticated then return end
        if not requestFunction then
            statusLabel.Text = "HTTP indisponível"
            return
        end
        if keyBox.Text == "" then
            statusLabel.Text = "Digite a Key"
            return
        end

        statusLabel.Text = "Verificando..."

        local ok, resp = pcall(function()
            return requestFunction({
                Url = API_URL,
                Method = "POST",
                Headers = {
                    ["Content-Type"]  = "application/json",
                    ["apikey"]        = PUBLIC_KEY,
                    ["Authorization"] = "Bearer " .. PUBLIC_KEY
                },
                Body = HttpService:JSONEncode({
                    action    = "verify",
                    player_id = Player.Name,
                    key       = keyBox.Text
                })
            })
        end)

        if not ok or not resp or not resp.Body then
            statusLabel.Text = "Erro de conexão"
            return
        end

        local decoded, result = pcall(function()
            return HttpService:JSONDecode(resp.Body)
        end)

        if not decoded or type(result) ~= "table" then
            statusLabel.Text = "Resposta inválida"
            return
        end

        if result.valid == true then
            authenticated = true
            statusLabel.Text = "AUTORIZADO"
            task.wait(0.2)
            authFrame.Visible = false
            mainFrame.Visible = true
            buildMainPanel()
        else
            statusLabel.Text = result.message or "Key inválida"
        end
    end

    -- ========================================================
    -- BOTÕES DE AUTH
    -- ========================================================
    local verifyBtn = Instance.new("TextButton")
    verifyBtn.Size = UDim2.new(1, 0, 0, 34)
    verifyBtn.BackgroundColor3 = Color3.fromRGB(20, 35, 25)
    verifyBtn.Text = "VERIFICAR KEY"
    verifyBtn.TextColor3 = Color3.fromRGB(45, 255, 110)
    verifyBtn.TextSize = 13
    verifyBtn.Font = Enum.Font.GothamBold
    verifyBtn.Active = true
    verifyBtn.LayoutOrder = 3
    verifyBtn.Parent = authFrame
    corner(verifyBtn)
    verifyBtn.MouseButton1Click:Connect(verifyKey)

    local getBtn = Instance.new("TextButton")
    getBtn.Size = UDim2.new(1, 0, 0, 34)
    getBtn.BackgroundColor3 = Color3.fromRGB(20, 35, 25)
    getBtn.Text = "GET KEY"
    getBtn.TextColor3 = Color3.fromRGB(45, 255, 110)
    getBtn.TextSize = 13
    getBtn.Font = Enum.Font.GothamBold
    getBtn.Active = true
    getBtn.LayoutOrder = 4
    getBtn.Parent = authFrame
    corner(getBtn)
    getBtn.MouseButton1Click:Connect(function()
        pcall(function()
            if setclipboard then
                setclipboard(SITE_URL)
            end
        end)
        statusLabel.Text = "Link da Key copiado"
    end)

    -- ========================================================
    -- EVENTOS DE JOGADORES
    -- ========================================================
    Players.PlayerAdded:Connect(function(p)
        if p == Player then return end
        p.CharacterAdded:Connect(function()
            task.wait(1)
            if espEnabled and authenticated then createESP(p) end
        end)
    end)

    Players.PlayerRemoving:Connect(function(p)
        removeESP(p)
    end)

    Player.CharacterAdded:Connect(function()
        task.wait(0.5)
        if speedEnabled then
            local h = getHumanoid()
            if h then h.WalkSpeed = 28 end
        end
        if jumpEnabled then
            local h = getHumanoid()
            if h then
                h.UseJumpPower = true
                h.JumpPower = 70
            end
        end
        if noclipEnabled then
            disableNoclip()
            enableNoclip()
        end
        if espEnabled and authenticated then refreshESP() end
    end)
end

-- ============================================================
-- INICIALIZAÇÃO + WATCHDOG DE EXISTÊNCIA
-- ============================================================
buildGUI()

-- Watchdog: se o ScreenGui for destruído (troca de mapa,
-- limpeza de CoreGui pelo anti-cheat), recria automaticamente.
task.spawn(function()
    while true do
        task.wait(1)
        if not gui or not gui.Parent then
            pcall(buildGUI)
        end
    end
end)

print("[BOBLOX] v0.7 carregado")