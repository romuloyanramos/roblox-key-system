-- BOBLOX | v0.5 - [FPS] Um Toque 专用修复版
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local API_URL = "https://zisdhomfkajbxaapkhkq.supabase.co/functions/v1/roblox-api"
local PUBLIC_KEY = "sb_publishable_uTn_O_RPJ86eu2-z8uOnug_Cs4dAmhk"

local requestFunction = request or http_request
local mouse1click = mouse1click or (syn and syn.mouse1click)

-- 状态
local authenticated = false
local espEnabled = false
local speedEnabled = false
local jumpEnabled = false
local noclipEnabled = false
local aimbotEnabled = false
local autoShootEnabled = false

local espObjects = {}
local noclipConn = nil
local aimbotConn = nil
local autoShootConn = nil
local originalCollides = {}

-- UI 引用
local statusLabel, keyBox
local espBtn, speedBtn, jumpBtn, noclipBtn, aimBtn, autoBtn

-- ============================================================
-- GUI
-- ============================================================
local parent = CoreGui
pcall(function() if gethui then parent = gethui() end end)

local old = parent:FindFirstChild("BOBLOX")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "BOBLOX"
gui.ResetOnSpawn = false
gui.Parent = parent

local function corner(obj)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = obj
end

-- 浮动按钮
local orb = Instance.new("TextButton")
orb.Size = UDim2.fromOffset(55, 55)
orb.Position = UDim2.new(0, 20, 0.4, 0)
orb.BackgroundColor3 = Color3.fromRGB(10, 13, 11)
orb.Text = "B"
orb.TextColor3 = Color3.fromRGB(45, 255, 110)
orb.TextSize = 27
orb.Font = Enum.Font.GothamBold
orb.Draggable = true
orb.Parent = gui
corner(orb)

-- 主窗口
local win = Instance.new("Frame")
win.Size = UDim2.fromOffset(320, 420)
win.Position = UDim2.new(0.5, -160, 0.5, -210)
win.BackgroundColor3 = Color3.fromRGB(10, 13, 11)
win.Parent = gui
corner(win)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(45, 255, 110)
stroke.Thickness = 1.5
stroke.Parent = win

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -45, 0, 42)
title.BackgroundTransparency = 1
title.Text = "BOBLOX | Um Toque"
title.TextColor3 = Color3.fromRGB(45, 255, 110)
title.TextSize = 18
title.Font = Enum.Font.GothamBold
title.Parent = win

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(35, 35)
closeBtn.Position = UDim2.new(1, -38, 0, 3)
closeBtn.BackgroundTransparency = 1
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(45, 255, 110)
closeBtn.TextSize = 18
closeBtn.Parent = win
closeBtn.MouseButton1Click:Connect(function() win.Visible = false end)
orb.MouseButton1Click:Connect(function() win.Visible = not win.Visible end)

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -20, 1, -52)
content.Position = UDim2.fromOffset(10, 47)
content.BackgroundTransparency = 1
content.Parent = win

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.Parent = content

-- ============================================================
-- 认证区
-- ============================================================
local authFrame = Instance.new("Frame")
authFrame.Size = UDim2.new(1, 0, 0, 150)
authFrame.BackgroundTransparency = 1
authFrame.Parent = content

local authLayout = Instance.new("UIListLayout")
authLayout.Padding = UDim.new(0, 7)
authLayout.Parent = authFrame

statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, 0, 0, 28)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Aguardando Key..."
statusLabel.TextColor3 = Color3.fromRGB(45, 255, 110)
statusLabel.TextSize = 13
statusLabel.Font = Enum.Font.Gotham
statusLabel.Parent = authFrame

keyBox = Instance.new("TextBox")
keyBox.Size = UDim2.new(1, 0, 0, 35)
keyBox.BackgroundColor3 = Color3.fromRGB(25, 30, 27)
keyBox.PlaceholderText = "Digite sua Key"
keyBox.TextColor3 = Color3.new(1, 1, 1)
keyBox.ClearTextOnFocus = false
keyBox.Parent = authFrame
corner(keyBox)

-- ============================================================
-- 主面板（隐藏）
-- ============================================================
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(1, 0, 0, 330)
mainFrame.BackgroundTransparency = 1
mainFrame.Visible = false
mainFrame.Parent = content

local mainLayout = Instance.new("UIListLayout")
mainLayout.Padding = UDim.new(0, 6)
mainLayout.Parent = mainFrame

local function makeMainBtn(text, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 32)
    b.BackgroundColor3 = Color3.fromRGB(20, 35, 25)
    b.Text = text
    b.TextColor3 = Color3.fromRGB(45, 255, 110)
    b.TextSize = 13
    b.Font = Enum.Font.GothamBold
    b.Parent = mainFrame
    corner(b)
    b.MouseButton1Click:Connect(callback)
    return b
end

-- ============================================================
-- 功能实现
-- ============================================================
local function getHumanoid()
    local c = Player.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

-- ESP：用 Highlight（比 BillboardGui 更稳定）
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
    if espBtn then espBtn.Text = "ESP: " .. (espEnabled and "ON" or "OFF") end
end

-- Aimbot：带 FOV 限制 + 平滑
local AIM_FOV = 150
local AIM_SMOOTH = 0.15

local function getClosestTarget()
    local mousePos = UserInputService:GetMouseLocation()
    local closest, minDist = nil, AIM_FOV
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= Player and p.Character then
            local head = p.Character:FindFirstChild("Head")
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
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

-- 自动开火：修复开关逻辑
local function startAutoShoot()
    if autoShootConn then return end
    autoShootConn = RunService.RenderStepped:Connect(function()
        if not autoShootEnabled then
            return
        end
        if not authenticated then
            return
        end
        -- 只有按住鼠标左键时才连发
        if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
            if mouse1click then
                mouse1click()
            end
        end
    end)
end

local function stopAutoShoot()
    if autoShootConn then
        autoShootConn:Disconnect()
        autoShootConn = nil
    end
end

-- Noclip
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

-- ============================================================
-- 构建主面板
-- ============================================================
local function buildMainPanel()
    espBtn = makeMainBtn("ESP: OFF", toggleESP)

    speedBtn = makeMainBtn("VELOCIDADE: OFF", function()
        speedEnabled = not speedEnabled
        local h = getHumanoid()
        if h then h.WalkSpeed = speedEnabled and 28 or 16 end
        speedBtn.Text = "VELOCIDADE: " .. (speedEnabled and "ON" or "OFF")
    end)

    jumpBtn = makeMainBtn("PULO: OFF", function()
        jumpEnabled = not jumpEnabled
        local h = getHumanoid()
        if h then
            h.UseJumpPower = true
            h.JumpPower = jumpEnabled and 70 or 50
        end
        jumpBtn.Text = "PULO: " .. (jumpEnabled and "ON" or "OFF")
    end)

    noclipBtn = makeMainBtn("NOCLIP: OFF", function()
        noclipEnabled = not noclipEnabled
        if noclipEnabled then enableNoclip() else disableNoclip() end
        noclipBtn.Text = "NOCLIP: " .. (noclipEnabled and "ON" or "OFF")
    end)

    aimBtn = makeMainBtn("AIMBOT: OFF", function()
        aimbotEnabled = not aimbotEnabled
        if aimbotEnabled then startAimbot() else stopAimbot() end
        aimBtn.Text = "AIMBOT: " .. (aimbotEnabled and "ON" or "OFF")
    end)

    autoBtn = makeMainBtn("AUTO-TIRO: OFF", function()
        autoShootEnabled = not autoShootEnabled
        if autoShootEnabled then
            startAutoShoot()
        else
            stopAutoShoot()
        end
        autoBtn.Text = "AUTO-TIRO: " .. (autoShootEnabled and "ON" or "OFF")
    end)

    local countLabel = Instance.new("TextLabel")
    countLabel.Size = UDim2.new(1, 0, 0, 28)
    countLabel.BackgroundTransparency = 1
    countLabel.Text = "Jogadores: " .. #Players:GetPlayers()
    countLabel.TextColor3 = Color3.fromRGB(45, 255, 110)
    countLabel.TextSize = 13
    countLabel.Font = Enum.Font.Gotham
    countLabel.Parent = mainFrame
end

-- ============================================================
-- 认证
-- ============================================================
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

-- 认证按钮
local verifyBtn = Instance.new("TextButton")
verifyBtn.Size = UDim2.new(1, 0, 0, 34)
verifyBtn.BackgroundColor3 = Color3.fromRGB(20, 35, 25)
verifyBtn.Text = "VERIFICAR KEY"
verifyBtn.TextColor3 = Color3.fromRGB(45, 255, 110)
verifyBtn.TextSize = 13
verifyBtn.Font = Enum.Font.GothamBold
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
getBtn.Parent = authFrame
corner(getBtn)
getBtn.MouseButton1Click:Connect(function()
    pcall(function() if setclipboard then setclipboard("https://romuloyanramos.github.io/roblox-key-system/") end end)
    statusLabel.Text = "Link copiado"
end)

-- ============================================================
-- 事件
-- ============================================================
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
        if h then h.UseJumpPower = true; h.JumpPower = 70 end
    end
    if noclipEnabled then
        disableNoclip()
        enableNoclip()
    end
    if espEnabled and authenticated then refreshESP() end
end)

print("[BOBLOX] v0.5")