-- BOBLOX | v1.0 (Parte 1/2)
-- Painel para [FPS] Um Toque
-- Compatível com Delta Executor

local Players          = game:GetService("Players")
local HttpService      = game:GetService("HttpService")
local CoreGui          = game:GetService("CoreGui")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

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

local gui, orb, win

-- ============================================================
-- PARENT ROBUSTO
-- ============================================================
local function pickParent()
    if gethui then
        local ok, hui = pcall(gethui)
        if ok and hui then return hui end
    end
    local ok2, cg = pcall(function() return CoreGui end)
    if ok2 and cg then return cg end
    return Player:WaitForChild("PlayerGui")
end

-- ============================================================
-- CONSTRUÇÃO DA GUI
-- ============================================================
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
    -- BOTÃO FLUTUANTE "B"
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
    corner(orb, 10)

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
            orb.Position = UDim2.new(0, orbStartPos.X + delta.X, 0, orbStartPos.Y + delta.Y)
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
    win.Size = UDim2.fromOffset(300, 380)
    win.Position = UDim2.new(0.5, -150, 0.5, -190)
    win.BackgroundColor3 = Color3.fromRGB(10, 13, 11)
    win.Active = true
    win.ClipsDescendants = true
    win.ZIndex = 40
    win.Parent = gui
    corner(win, 12)

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(45, 255, 110)
    stroke.Thickness = 2
    stroke.Parent = win

    local titleBar = Instance.new("Frame")
    titleBar.Size = UDim2.new(1, 0, 0, 42)
    titleBar.BackgroundTransparency = 1
    titleBar.Active = true
    titleBar.ZIndex = 41
    titleBar.Parent = win

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -45, 1, 0)
    title.Position = UDim2.fromOffset(14, 0)
    title.BackgroundTransparency = 1
    title.Text = "BOBLOX"
    title.TextColor3 = Color3.fromRGB(45, 255, 110)
    title.TextSize = 20
    title.Font = Enum.Font.GothamBold
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.ZIndex = 42
    title.Parent = titleBar

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.fromOffset(32, 32)
    closeBtn.Position = UDim2.new(1, -40, 0, 5)
    closeBtn.BackgroundColor3 = Color3.fromRGB(35, 20, 20)
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
    closeBtn.TextSize = 16
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.Active = true
    closeBtn.ZIndex = 43
    closeBtn.Parent = win
    corner(closeBtn, 6)

    closeBtn.MouseButton1Click:Connect(function() win.Visible = false end)
    orb.MouseButton1Click:Connect(function() win.Visible = not win.Visible end)

    -- Arrasto da janela (pelo título)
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
    -- CONTEÚDO (Frame com lista vertical + rolagem manual)
    -- ========================================================
    local viewport = Instance.new("Frame")
    viewport.Name = "Viewport"
    viewport.Size = UDim2.new(1, -20, 1, -54)
    viewport.Position = UDim2.fromOffset(10, 46)
    viewport.BackgroundTransparency = 1
    viewport.ClipsDescendants = true
    viewport.ZIndex = 41
    viewport.Parent = win

    local content = Instance.new("Frame")
    content.Name = "Content"
    content.Size = UDim2.new(1, 0, 0, 0)
    content.AutomaticSize = Enum.AutomaticSize.Y
    content.Position = UDim2.new(0, 0, 0, 0)
    content.BackgroundTransparency = 1
    content.ZIndex = 41
    content.Parent = viewport

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.FillDirection = Enum.FillDirection.Vertical
    layout.Parent = content

    -- Rolagem por arrasto dentro do viewport (toque/mouse)
    local scrollY = 0
    local scrollingTouch = false
    local scrollStartY, scrollStartOffset

    local function updateContentSize()
        content.Size = UDim2.new(1, 0, 0, content.AbsoluteSize.Y)
    end

    local function clampScroll()
        local contentH = content.AbsoluteSize.Y
        local viewH = viewport.AbsoluteSize.Y
        local minY = math.min(0, viewH - contentH)
        scrollY = math.clamp(scrollY, minY, 0)
        content.Position = UDim2.new(0, 0, 0, scrollY)
    end

    viewport.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            scrollingTouch = true
            scrollStartY = input.Position.Y
            scrollStartOffset = scrollY
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if not scrollingTouch then return end
        if input.UserInputType ~= Enum.UserInputType.Touch
            and input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
        local deltaY = input.Position.Y - scrollStartY
        scrollY = scrollStartOffset + deltaY
        clampScroll()
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            scrollingTouch = false
        end
    end)

    -- ========================================================
    -- BLOCO DE AUTENTICAÇÃO
    -- ========================================================
    local authFrame = Instance.new("Frame")
    authFrame.Name = "AuthFrame"
    authFrame.Size = UDim2.new(1, 0, 0, 170)
    authFrame.BackgroundTransparency = 1
    authFrame.LayoutOrder = 1
    authFrame.Parent = content

    local authLayout = Instance.new("UIListLayout")
    authLayout.Padding = UDim.new(0, 8)
    authLayout.SortOrder = Enum.SortOrder.LayoutOrder
    authLayout.Parent = authFrame

    local statusLabel = Instance.new("TextLabel")
    statusLabel.Size = UDim2.new(1, 0, 0, 28)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Text = "Aguardando Key..."
    statusLabel.TextColor3 = Color3.fromRGB(45, 255, 110)
    statusLabel.TextSize = 14
    statusLabel.Font = Enum.Font.Gotham
    statusLabel.LayoutOrder = 1
    statusLabel.Parent = authFrame

    local keyBox = Instance.new("TextBox")
    keyBox.Size = UDim2.new(1, 0, 0, 38)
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
    corner(keyBox, 8)

    local verifyBtn = Instance.new("TextButton")
    verifyBtn.Size = UDim2.new(1, 0, 0, 40)
    verifyBtn.BackgroundColor3 = Color3.fromRGB(20, 45, 28)
    verifyBtn.Text = "VERIFICAR KEY"
    verifyBtn.TextColor3 = Color3.fromRGB(45, 255, 110)
    verifyBtn.TextSize = 14
    verifyBtn.Font = Enum.Font.GothamBold
    verifyBtn.Active = true
    verifyBtn.LayoutOrder = 3
    verifyBtn.Parent = authFrame
    corner(verifyBtn, 8)

    local getBtn = Instance.new("TextButton")
    getBtn.Size = UDim2.new(1, 0, 0, 40)
    getBtn.BackgroundColor3 = Color3.fromRGB(20, 45, 28)
    getBtn.Text = "GET KEY"
    getBtn.TextColor3 = Color3.fromRGB(45, 255, 110)
    getBtn.TextSize = 14
    getBtn.Font = Enum.Font.GothamBold
    getBtn.Active = true
    getBtn.LayoutOrder = 4
    getBtn.Parent = authFrame
    corner(getBtn, 8)

    local function getHumanoid()
        local c = Player.Character
        return c and c:FindFirstChildOfClass("Humanoid")
    end    -- ========================================================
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
    end

    -- ========================================================
    -- PAINEL PRINCIPAL (após autenticação)
    -- ========================================================
    local mainFrame

    local function makeMainBtn(text, callback)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, 0, 0, 42)
        b.BackgroundColor3 = Color3.fromRGB(20, 45, 28)
        b.Text = text
        b.TextColor3 = Color3.fromRGB(45, 255, 110)
        b.TextSize = 14
        b.Font = Enum.Font.GothamBold
        b.Active = true
        b.AutoButtonColor = true
        b.Parent = mainFrame
        corner(b, 8)
        if callback then
            b.MouseButton1Click:Connect(callback)
        end
        return b
    end

    local function buildMainPanel()
        if mainFrame then return end

        mainFrame = Instance.new("Frame")
        mainFrame.Name = "MainFrame"
        mainFrame.Size = UDim2.new(1, 0, 0, 320)
        mainFrame.BackgroundTransparency = 1
        mainFrame.LayoutOrder = 2
        mainFrame.Parent = content

        local ml = Instance.new("UIListLayout")
        ml.Padding = UDim.new(0, 8)
        ml.SortOrder = Enum.SortOrder.LayoutOrder
        ml.Parent = mainFrame

        local authLabel = Instance.new("TextLabel")
        authLabel.Size = UDim2.new(1, 0, 0, 24)
        authLabel.BackgroundTransparency = 1
        authLabel.Text = "ACESSO AUTORIZADO"
        authLabel.TextColor3 = Color3.fromRGB(45, 255, 110)
        authLabel.TextSize = 15
        authLabel.Font = Enum.Font.GothamBold
        authLabel.LayoutOrder = 1
        authLabel.Parent = mainFrame

        local playerLabel = Instance.new("TextLabel")
        playerLabel.Size = UDim2.new(1, 0, 0, 24)
        playerLabel.BackgroundTransparency = 1
        playerLabel.Text = "Jogador: " .. Player.Name
        playerLabel.TextColor3 = Color3.fromRGB(45, 255, 110)
        playerLabel.TextSize = 13
        playerLabel.Font = Enum.Font.Gotham
        playerLabel.LayoutOrder = 2
        playerLabel.Parent = mainFrame

        local espBtn = makeMainBtn("ESP: OFF", function()
            espEnabled = not espEnabled
            if espEnabled then
                refreshESP()
            else
                for p in pairs(espObjects) do removeESP(p) end
            end
            espBtn.Text = "ESP: " .. (espEnabled and "ON" or "OFF")
        end)
        espBtn.LayoutOrder = 3

        local speedBtn = makeMainBtn("VELOCIDADE: OFF", function()
            speedEnabled = not speedEnabled
            local h = getHumanoid()
            if h then h.WalkSpeed = speedEnabled and 28 or 16 end
            speedBtn.Text = "VELOCIDADE: " .. (speedEnabled and "ON" or "OFF")
        end)
        speedBtn.LayoutOrder = 4

        local jumpBtn = makeMainBtn("PULO: OFF", function()
            jumpEnabled = not jumpEnabled
            local h = getHumanoid()
            if h then
                h.UseJumpPower = true
                h.JumpPower = jumpEnabled and 70 or 50
            end
            jumpBtn.Text = "PULO: " .. (jumpEnabled and "ON" or "OFF")
        end)
        jumpBtn.LayoutOrder = 5

        local noclipBtn = makeMainBtn("NOCLIP: OFF", function()
            noclipEnabled = not noclipEnabled
            if noclipEnabled then enableNoclip() else disableNoclip() end
            noclipBtn.Text = "NOCLIP: " .. (noclipEnabled and "ON" or "OFF")
        end)
        noclipBtn.LayoutOrder = 6

        local aimBtn = makeMainBtn("AIMBOT: OFF", function()
            aimbotEnabled = not aimbotEnabled
            if aimbotEnabled then startAimbot() else stopAimbot() end
            aimBtn.Text = "AIMBOT: " .. (aimbotEnabled and "ON" or "OFF")
        end)
        aimBtn.LayoutOrder = 7

        local autoBtn = makeMainBtn("AUTO-TIRO: EM DESENVOLVIMENTO", nil)
        autoBtn.LayoutOrder = 8
        autoBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
        autoBtn.TextColor3 = Color3.fromRGB(120, 140, 125)
        autoBtn.AutoButtonColor = false

        local countLabel = Instance.new("TextLabel")
        countLabel.Size = UDim2.new(1, 0, 0, 24)
        countLabel.BackgroundTransparency = 1
        countLabel.Text = "Jogadores: " .. #Players:GetPlayers()
        countLabel.TextColor3 = Color3.fromRGB(45, 255, 110)
        countLabel.TextSize = 13
        countLabel.Font = Enum.Font.Gotham
        countLabel.LayoutOrder = 9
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
            -- Esconde completamente o bloco de autenticação
            authFrame.Visible = false
            authFrame.Size = UDim2.new(1, 0, 0, 0)
            -- Constrói painel principal
            buildMainPanel()
        else
            statusLabel.Text = result.message or "Key inválida"
        end
    end

    verifyBtn.MouseButton1Click:Connect(verifyKey)

    getBtn.MouseButton1Click:Connect(function()
        pcall(function()
            if setclipboard then setclipboard(SITE_URL) end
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
-- INICIALIZAÇÃO + WATCHDOG
-- ============================================================
buildGUI()

task.spawn(function()
    while true do
        task.wait(1)
        if not gui or not gui.Parent then
            pcall(buildGUI)
        end
    end
end)

print("[BOBLOX] v1.0 carregado")