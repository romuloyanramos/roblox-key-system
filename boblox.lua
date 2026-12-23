-- BOBLOX | v2.2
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

local requestFunction = request or http_request
local DrawingAPI = Drawing

local authenticated = false
local noclipEnabled = false
local invisEnabled = false
local godModeEnabled = false
local autoRespawnEnabled = false
local antiAfkEnabled = false
local flyEnabled = false

local espEnabled = false
local espLineEnabled = false
local espBoxEnabled = false
local espDistEnabled = false

local noclipConn = nil
local invisConn = nil
local godConn = nil
local autoRespawnConn = nil
local antiAfkConn = nil
local flyConn = nil
local flyBV = nil
local flyBG = nil
local FLY_SPEED = 55

local espObjects = {}
local espLines = {}
local espBoxes = {}
local espDists = {}
local espLineConn = nil
local espBoxConn = nil
local espDistConn = nil

local savedCFrame = nil
local currentSpeed = 16
local currentJump = 50
local originalTransparency = {}
local gui, orb, win, espWindow, tpWindow

local KEY_FILE = "boblox_key.txt"

local function saveKeyToDisk(key)
    if not key or key == "" then return end
    pcall(function()
        if writefile then
            writefile(KEY_FILE, key)
        end
    end)
    pcall(function()
        if setclipboard then
            setclipboard(key)
        end
    end)
end

local function loadKeyFromDisk()
    local key = nil
    pcall(function()
        if readfile and isfile and isfile(KEY_FILE) then
            key = readfile(KEY_FILE)
        end
    end)
    if (not key or key == "") and getclipboard then
        pcall(function()
            key = getclipboard()
        end)
    end
    if key then
        key = key:gsub("%s+", "")
    end
    return key
end
local function pickParent()
    if gethui then
        local ok, hui = pcall(gethui)
        if ok and hui then return hui end
    end
    local ok2, cg = pcall(function() return CoreGui end)
    if ok2 and cg then return cg end
    return Player:WaitForChild("PlayerGui")
end

local function getHumanoid()
    local c = Player.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function getRoot()
    local c = Player.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function stopFly()
    if flyConn then flyConn:Disconnect() flyConn = nil end
    if flyBV then pcall(function() flyBV:Destroy() end) flyBV = nil end
    if flyBG then pcall(function() flyBG:Destroy() end) flyBG = nil end
    local h = getHumanoid()
    if h then
        pcall(function()
            h.PlatformStand = false
            if h.Parent then
                local root = h.Parent:FindFirstChild("HumanoidRootPart")
                if root then
                    local old = root:FindFirstChild("BOBLOX_FLY")
                    if old then old:Destroy() end
                    local oldG = root:FindFirstChild("BOBLOX_FLY_GYRO")
                    if oldG then oldG:Destroy() end
                end
            end
        end)
    end
    local char = Player.Character
    if char then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                pcall(function() part.CanCollide = true end)
            end
        end
    end
end

local function startFly()
    local char = Player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum  = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end
    stopFly()
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = false
        end
    end
    hum.PlatformStand = true
    flyBV = Instance.new("BodyVelocity")
    flyBV.Name = "BOBLOX_FLY"
    flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    flyBV.Velocity = Vector3.zero
    flyBV.Parent = root
    flyBG = Instance.new("BodyGyro")
    flyBG.Name = "BOBLOX_FLY_GYRO"
    flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
    flyBG.P = 1e4
    flyBG.D = 100
    flyBG.CFrame = root.CFrame
    flyBG.Parent = root
    flyConn = RunService.RenderStepped:Connect(function()
        if not flyEnabled then return end
        local c = Player.Character
        local r = c and c:FindFirstChild("HumanoidRootPart")
        local h = c and c:FindFirstChildOfClass("Humanoid")
        if not r or not h then return end
        if not flyBV or not flyBV.Parent then
            flyBV = Instance.new("BodyVelocity")
            flyBV.Name = "BOBLOX_FLY"
            flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
            flyBV.Velocity = Vector3.zero
            flyBV.Parent = r
        end
        if not flyBG or not flyBG.Parent then
            flyBG = Instance.new("BodyGyro")
            flyBG.Name = "BOBLOX_FLY_GYRO"
            flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
            flyBG.P = 1e4
            flyBG.D = 100
            flyBG.CFrame = r.CFrame
            flyBG.Parent = r
        end
        for _, part in ipairs(c:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
        if not h.PlatformStand then
            h.PlatformStand = true
        end
        local cam = workspace.CurrentCamera
        local look = cam.CFrame.LookVector
        local right = cam.CFrame.RightVector
        local up = Vector3.new(0, 1, 0)
        local moveDir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir += look end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir -= look end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir += right end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir -= right end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir += up end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
            or UserInputService:IsKeyDown(Enum.KeyCode.C) then moveDir -= up end
        local hd = h.MoveDirection
        if hd and hd.Magnitude > 0.1 then
            moveDir += hd
        end
        for _, input in ipairs(UserInputService:GetKeysPressed()) do
            if input.UserInputType == Enum.UserInputType.Touch then
                local delta = input.Delta
                if delta.Y < -0.5 then moveDir += look end
                if delta.Y > 0.5 then moveDir -= look end
                if delta.X > 0.5 then moveDir += right end
                if delta.X < -0.5 then moveDir -= right end
            end
        end
        if moveDir.Magnitude > 0 then
            moveDir = moveDir.Unit * FLY_SPEED
        end
        flyBV.Velocity = moveDir
        flyBG.CFrame = CFrame.new(r.Position, r.Position + look)
    end)
end

local function teleportToPlayer(nome)
    local alvo = Players:FindFirstChild(nome)
    if not alvo or not alvo.Character then return false end
    local alvoRoot = alvo.Character:FindFirstChild("HumanoidRootPart")
    if not alvoRoot then return false end
    local char = Player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return false end
    char:PivotTo(CFrame.new(alvoRoot.Position + Vector3.new(0, 3, 0)))
    return true
end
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
local orbDragging, orbDragStart, orbStartPos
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
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        orbDragging = false
    end
end)

win = Instance.new("Frame")
win.Name = "BOBLOX_WIN"
win.Size = UDim2.fromOffset(300, 400)
win.Position = UDim2.new(0.5, -150, 0.5, -200)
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
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 42)
titleBar.BackgroundTransparency = 1
titleBar.Active = true
titleBar.ZIndex = 41
titleBar.Parent = win

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -45, 1, 0)
title.Position = UDim2.fromOffset(14, 0)
title.BackgroundTransparency = 1
title.Text = "BOBLOX | v2.2"
title.TextColor3 = Color3.fromRGB(45, 255, 110)
title.TextSize = 19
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
closeBtn.Parent = titleBar
corner(closeBtn, 6)
closeBtn.MouseButton1Click:Connect(function() win.Visible = false end)
orb.MouseButton1Click:Connect(function() win.Visible = not win.Visible end)

local footer = Instance.new("TextLabel")
footer.Name = "Footer"
footer.Size = UDim2.new(1, 0, 0, 20)
footer.Position = UDim2.new(0, 0, 1, -22)
footer.BackgroundTransparency = 1
footer.Text = "Desenvolvedor Tom"
footer.TextColor3 = Color3.fromRGB(45, 255, 110)
footer.TextSize = 11
footer.Font = Enum.Font.Gotham
footer.Active = true
footer.ZIndex = 42
footer.Parent = win
local draggingWindow, dragStart, startPos
local function attachDrag(area)
    area.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            draggingWindow = true
            dragStart = Vector2.new(input.Position.X, input.Position.Y)
            startPos  = win.Position
        end
    end)
end
attachDrag(titleBar)
attachDrag(footer)

UserInputService.InputChanged:Connect(function(input)
    if not draggingWindow then return end
    if input.UserInputType ~= Enum.UserInputType.MouseMovement
        and input.UserInputType ~= Enum.UserInputType.Touch then return end
    local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
    win.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
        startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        draggingWindow = false
    end
end)

local viewport = Instance.new("Frame")
viewport.Name = "Viewport"
viewport.Size = UDim2.new(1, -26, 1, -72)
viewport.Position = UDim2.fromOffset(10, 46)
viewport.BackgroundTransparency = 1
viewport.ClipsDescendants = true
viewport.Active = true
viewport.ZIndex = 41
viewport.Parent = win

local content = Instance.new("Frame")
content.Name = "Content"
content.Size = UDim2.new(1, 0, 0, 0)
content.Position = UDim2.new(0, 0, 0, 0)
content.BackgroundTransparency = 1
content.ZIndex = 41
content.Parent = viewport

local scrollTrack = Instance.new("Frame")
scrollTrack.Name = "ScrollTrack"
scrollTrack.Size = UDim2.new(0, 10, 1, 0)
scrollTrack.Position = UDim2.new(1, -12, 0, 0)
scrollTrack.BackgroundColor3 = Color3.fromRGB(25, 30, 27)
scrollTrack.BorderSizePixel = 0
scrollTrack.Active = true
scrollTrack.ZIndex = 44
scrollTrack.Parent = win
corner(scrollTrack, 5)

local scrollThumb = Instance.new("TextButton")
scrollThumb.Name = "ScrollThumb"
scrollThumb.Size = UDim2.new(1, 0, 0, 40)
scrollThumb.Position = UDim2.new(0, 0, 0, 0)
scrollThumb.BackgroundColor3 = Color3.fromRGB(45, 255, 110)
scrollThumb.Text = ""
scrollThumb.AutoButtonColor = false
scrollThumb.Active = true
scrollThumb.ZIndex = 45
scrollThumb.Parent = scrollTrack
corner(scrollThumb, 5)

local currentY = 0
local rowGap = 8

local function nextPosition(h)
    local y = currentY
    currentY = currentY + h + rowGap
    content.Size = UDim2.new(1, 0, 0, math.max(currentY, 1))
    return y
end
local function makeLabel(text, color, size)
    local h = 28
    local y = nextPosition(h)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, h)
    l.Position = UDim2.fromOffset(0, y)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = color or Color3.fromRGB(45, 255, 110)
    l.TextSize = size or 14
    l.Font = Enum.Font.Gotham
    l.ZIndex = 41
    l.Parent = content
    return l
end

local function makeButton(text, callback)
    local h = 42
    local y = nextPosition(h)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, h)
    b.Position = UDim2.fromOffset(0, y)
    b.BackgroundColor3 = Color3.fromRGB(20, 45, 28)
    b.Text = text
    b.TextColor3 = Color3.fromRGB(45, 255, 110)
    b.TextSize = 14
    b.Font = Enum.Font.GothamBold
    b.Active = true
    b.AutoButtonColor = true
    b.ZIndex = 41
    b.Parent = content
    corner(b, 8)
    if callback then
        b.MouseButton1Click:Connect(function() callback(b) end)
    end
    return b
end

local function makeSlider(labelText, minVal, maxVal, startVal, onChange)
    local h = 64
    local y = nextPosition(h)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(1, 0, 0, h)
    c.Position = UDim2.fromOffset(0, y)
    c.BackgroundColor3 = Color3.fromRGB(20, 45, 28)
    c.ZIndex = 41
    c.Parent = content
    corner(c, 8)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -70, 0, 22)
    l.Position = UDim2.fromOffset(8, 4)
    l.BackgroundTransparency = 1
    l.Text = labelText .. " " .. tostring(startVal)
    l.TextColor3 = Color3.fromRGB(45, 255, 110)
    l.TextSize = 13
    l.Font = Enum.Font.GothamBold
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.ZIndex = 42
    l.Parent = c
    local minusBtn = Instance.new("TextButton")
    minusBtn.Size = UDim2.fromOffset(26, 22)
    minusBtn.Position = UDim2.new(1, -60, 0, 4)
    minusBtn.BackgroundColor3 = Color3.fromRGB(35, 45, 40)
    minusBtn.Text = "-"
    minusBtn.TextColor3 = Color3.fromRGB(45, 255, 110)
    minusBtn.TextSize = 16
    minusBtn.Font = Enum.Font.GothamBold
    minusBtn.Active = true
    minusBtn.ZIndex = 43
    minusBtn.Parent = c
    corner(minusBtn, 4)
    local plusBtn = Instance.new("TextButton")
    plusBtn.Size = UDim2.fromOffset(26, 22)
    plusBtn.Position = UDim2.new(1, -30, 0, 4)
    plusBtn.BackgroundColor3 = Color3.fromRGB(35, 45, 40)
    plusBtn.Text = "+"
    plusBtn.TextColor3 = Color3.fromRGB(45, 255, 110)
    plusBtn.TextSize = 16
    plusBtn.Font = Enum.Font.GothamBold
    plusBtn.Active = true
    plusBtn.ZIndex = 43
    plusBtn.Parent = c
    corner(plusBtn, 4)
    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -16, 0, 14)
    track.Position = UDim2.new(0, 8, 0, 36)
    track.BackgroundColor3 = Color3.fromRGB(35, 45, 40)
    track.Active = true
    track.ZIndex = 42
    track.Parent = c
    corner(track, 7)
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(45, 255, 110)
    fill.Active = false
    fill.ZIndex = 43
    fill.Parent = track
    corner(fill, 7)
    local cur = startVal
    local function apply(v)
        v = math.clamp(math.floor(v + 0.5), minVal, maxVal)
        cur = v
        local t = (v - minVal) / (maxVal - minVal)
        fill.Size = UDim2.new(t, 0, 1, 0)
        l.Text = labelText .. " " .. tostring(v)
        if onChange then onChange(v) end
    end
    local dragging = false
    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            local t = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
            apply(minVal + (maxVal - minVal) * t)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
        local t = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        apply(minVal + (maxVal - minVal) * t)
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    minusBtn.MouseButton1Click:Connect(function() apply(cur - 2) end)
    plusBtn.MouseButton1Click:Connect(function() apply(cur + 2) end)
    apply(startVal)
    return c
end
local scrollY = 0
local function clampScroll()
    local contentH = content.AbsoluteSize.Y
    local viewH = viewport.AbsoluteSize.Y
    local minY = math.min(0, viewH - contentH)
    scrollY = math.clamp(scrollY, minY, 0)
    content.Position = UDim2.new(0, 0, 0, scrollY)
    local barH = math.clamp(viewH * (viewH / math.max(contentH, 1)), 24, viewH)
    local barY = 0
    if minY < 0 then barY = (viewH - barH) * (scrollY / minY) end
    scrollThumb.Size = UDim2.new(1, 0, 0, barH)
    scrollThumb.Position = UDim2.new(0, 0, 0, barY)
end

local scrollingTouch, scrollStartY, scrollStartOffset
viewport.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        scrollingTouch = true
        scrollStartY = input.Position.Y
        scrollStartOffset = scrollY
    end
end)

local thumbDragging, thumbStartY, thumbStartScroll
scrollThumb.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        thumbDragging = true
        thumbStartY = input.Position.Y
        thumbStartScroll = scrollY
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
    if thumbDragging then
        local viewH = viewport.AbsoluteSize.Y
        local contentH = content.AbsoluteSize.Y
        local minY = math.min(0, viewH - contentH)
        if minY >= 0 then return end
        local totalTravel = viewH - scrollThumb.AbsoluteSize.Y
        if totalTravel <= 0 then return end
        local dy = input.Position.Y - thumbStartY
        scrollY = thumbStartScroll + (dy / totalTravel) * minY
        clampScroll()
    elseif scrollingTouch then
        local deltaY = input.Position.Y - scrollStartY
        scrollY = scrollStartOffset + deltaY
        clampScroll()
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        scrollingTouch = false
        thumbDragging = false
    end
end)
local function removeESP(player)
    if espObjects[player] then
        espObjects[player]:Destroy()
        espObjects[player] = nil
    end
end

local function createESP(player)
    if player == Player or not espEnabled then return end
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

local function clearEspLines()
    for _, line in pairs(espLines) do pcall(function() line:Remove() end) end
    espLines = {}
    if espLineConn then espLineConn:Disconnect() espLineConn = nil end
end

local function renderEspLines()
    if not DrawingAPI then return end
    local vp = Camera.ViewportSize
    local center = Vector2.new(vp.X / 2, vp.Y)
    local usedPlayers = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= Player and p.Character then
            local head = p.Character:FindFirstChild("Head")
            local hum  = p.Character:FindFirstChildOfClass("Humanoid")
            if head and hum and hum.Health > 0 then
                usedPlayers[p] = true
                local pos, onScreen = Camera:WorldToViewportPoint(head.Position)
                if onScreen then
                    local targetPos = Vector2.new(pos.X, pos.Y)
                    local line = espLines[p]
                    if not line then
                        line = DrawingAPI.new("Line")
                        line.Color = Color3.fromRGB(45, 255, 110)
                        line.Thickness = 1.5
                        line.Transparency = 1
                        espLines[p] = line
                    end
                    line.From = center
                    line.To = targetPos
                    line.Visible = true
                else
                    local line = espLines[p]
                    if line then line.Visible = false end
                end
            end
        end
    end
    for p, line in pairs(espLines) do
        if not usedPlayers[p] then
            pcall(function() line:Remove() end)
            espLines[p] = nil
        end
    end
end

local function clearEspBoxes()
    for _, box in pairs(espBoxes) do pcall(function() box:Remove() end) end
    espBoxes = {}
    if espBoxConn then espBoxConn:Disconnect() espBoxConn = nil end
end

local function renderEspBoxes()
    if not DrawingAPI then return end
    local usedPlayers = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= Player and p.Character then
            local head = p.Character:FindFirstChild("Head")
            local root = p.Character:FindFirstChild("HumanoidRootPart")
            local hum  = p.Character:FindFirstChildOfClass("Humanoid")
            if head and root and hum and hum.Health > 0 then
                usedPlayers[p] = true
                local headPos, onScreen = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
                local footPos = Camera:WorldToViewportPoint(root.Position + Vector3.new(0, -3, 0))
                if onScreen then
                    local topY = headPos.Y
                    local bottomY = footPos.Y
                    local h = math.abs(bottomY - topY)
                    local w = h * 0.5
                    local leftX = headPos.X - w / 2
                    local rect = espBoxes[p]
                    if not rect then
                        rect = DrawingAPI.new("Square")
                        rect.Color = Color3.fromRGB(45, 255, 110)
                        rect.Thickness = 1.5
                        rect.Filled = false
                        espBoxes[p] = rect
                    end
                    rect.Position = Vector2.new(leftX, topY)
                    rect.Size = Vector2.new(w, h)
                    rect.Visible = true
                else
                    local rect = espBoxes[p]
                    if rect then rect.Visible = false end
                end
            end
        end
    end
    for p, rect in pairs(espBoxes) do
        if not usedPlayers[p] then
            pcall(function() rect:Remove() end)
            espBoxes[p] = nil
        end
    end
end

local function clearEspDists()
    for _, bb in pairs(espDists) do pcall(function() bb:Destroy() end) end
    espDists = {}
    if espDistConn then espDistConn:Disconnect() espDistConn = nil end
end

local function renderEspDists()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= Player and p.Character then
            local head = p.Character:FindFirstChild("Head")
            local hum  = p.Character:FindFirstChildOfClass("Humanoid")
            if head and hum and hum.Health > 0 then
                local bb = espDists[p]
                if not bb then
                    bb = Instance.new("BillboardGui")
                    bb.Name = "BOBLOX_DIST"
                    bb.Size = UDim2.fromOffset(120, 20)
                    bb.StudsOffset = Vector3.new(0, 3, 0)
                    bb.AlwaysOnTop = true
                    bb.Adornee = head
                    bb.Parent = gui
                    local lbl = Instance.new("TextLabel")
                    lbl.Size = UDim2.fromScale(1, 1)
                    lbl.BackgroundTransparency = 1
                    lbl.TextColor3 = Color3.fromRGB(45, 255, 110)
                    lbl.TextStrokeTransparency = 0
                    lbl.TextSize = 12
                    lbl.Font = Enum.Font.GothamBold
                    lbl.Parent = bb
                    espDists[p] = bb
                end
                local lbl = bb:FindFirstChildOfClass("TextLabel")
                if lbl then
                    local root = getRoot()
                    if root then
                        local dist = (root.Position - p.Character.HumanoidRootPart.Position).Magnitude
                        lbl.Text = p.Name .. " | " .. math.floor(dist) .. "m"
                    else
                        lbl.Text = p.Name
                    end
                end
            end
        end
    end
end
local function enableNoclip()
    if noclipConn then return end
    noclipConn = RunService.Heartbeat:Connect(function()
        local c = Player.Character
        if not c then return end
        for _, part in ipairs(c:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end)
end
local function disableNoclip()
    if noclipConn then noclipConn:Disconnect() noclipConn = nil end
    local c = Player.Character
    if c then
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = true end
        end
    end
end

local function enableInvis()
    if invisConn then return end
    local char = Player.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") or part:IsA("Decal") then
            if originalTransparency[part] == nil then
                originalTransparency[part] = part.Transparency
            end
            part.Transparency = 1
        end
    end
    invisConn = RunService.Heartbeat:Connect(function()
        local c = Player.Character
        if not c then return end
        for _, part in ipairs(c:GetDescendants()) do
            if part:IsA("BasePart") or part:IsA("Decal") then
                part.Transparency = 1
            end
        end
    end)
end
local function disableInvis()
    if invisConn then invisConn:Disconnect() invisConn = nil end
    local char = Player.Character
    if char then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") or part:IsA("Decal") then
                local val = originalTransparency[part]
                if val ~= nil then
                    pcall(function() part.Transparency = val end)
                end
            end
        end
    end
    originalTransparency = {}
end

local function enableGodMode()
    if godConn then return end
    local h = getHumanoid()
    if h then
        pcall(function()
            h.MaxHealth = 1e9
            h.Health = 1e9
        end)
    end
    local char = Player.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            if not hum:FindFirstChild("BOBLOX_GOD") then
                local god = Instance.new("BoolValue")
                god.Name = "BOBLOX_GOD"
                god.Value = true
                god.Parent = hum
            end
        end
    end
    godConn = RunService.Heartbeat:Connect(function()
        if not godModeEnabled then return end
        local c = Player.Character
        if not c then return end
        local hum = c:FindFirstChildOfClass("Humanoid")
        if hum then
            pcall(function()
                if hum.MaxHealth < 1e9 then hum.MaxHealth = 1e9 end
                if hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
            end)
        end
    end)
end
local function disableGodMode()
    if godConn then godConn:Disconnect() godConn = nil end
    local char = Player.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            pcall(function()
                local flag = hum:FindFirstChild("BOBLOX_GOD")
                if flag then flag:Destroy() end
                hum.MaxHealth = 100
                hum.Health = 100
            end)
        end
    end
end

local function enableAutoRespawn()
    if autoRespawnConn then return end
    autoRespawnConn = RunService.Heartbeat:Connect(function()
        if not autoRespawnEnabled then return end
        local c = Player.Character
        if not c then
            pcall(function() Player:LoadCharacter() end)
            return
        end
        local hum = c:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health <= 0 then
            pcall(function() Player:LoadCharacter() end)
            task.wait(0.5)
            local c2 = Player.Character
            if c2 then
                local hum2 = c2:FindFirstChildOfClass("Humanoid")
                if hum2 and hum2.Health <= 0 then
                    pcall(function()
                        hum2.Health = hum2.MaxHealth
                    end)
                end
            end
        end
    end)
end
local function disableAutoRespawn()
    if autoRespawnConn then
        autoRespawnConn:Disconnect()
        autoRespawnConn = nil
    end
end

local function enableAntiAfk()
    if antiAfkConn then return end
    antiAfkConn = Player.Idled:Connect(function()
        local VU = game:GetService("VirtualUser")
        VU:Button2Down(Vector2.new(0, 0), Camera.CFrame)
        task.wait(0.1)
        VU:Button2Up(Vector2.new(0, 0), Camera.CFrame)
    end)
end
local function disableAntiAfk()
    if antiAfkConn then antiAfkConn:Disconnect() antiAfkConn = nil end
end
espWindow = Instance.new("Frame")
espWindow.Name = "ESPWindow"
espWindow.Size = UDim2.fromOffset(240, 260)
espWindow.Position = UDim2.new(0.5, -120, 0.5, -130)
espWindow.BackgroundColor3 = Color3.fromRGB(10, 13, 11)
espWindow.Active = true
espWindow.Visible = false
espWindow.ZIndex = 60
espWindow.Parent = gui
corner(espWindow, 12)

local eStroke = Instance.new("UIStroke")
eStroke.Color = Color3.fromRGB(45, 255, 110)
eStroke.Thickness = 2
eStroke.Parent = espWindow

local eTitle = Instance.new("TextLabel")
eTitle.Size = UDim2.new(1, -40, 0, 40)
eTitle.Position = UDim2.fromOffset(12, 0)
eTitle.BackgroundTransparency = 1
eTitle.Text = "ESP"
eTitle.TextColor3 = Color3.fromRGB(45, 255, 110)
eTitle.TextSize = 17
eTitle.Font = Enum.Font.GothamBold
eTitle.TextXAlignment = Enum.TextXAlignment.Left
eTitle.ZIndex = 61
eTitle.Parent = espWindow

local eClose = Instance.new("TextButton")
eClose.Size = UDim2.fromOffset(30, 30)
eClose.Position = UDim2.new(1, -36, 0, 5)
eClose.BackgroundColor3 = Color3.fromRGB(35, 20, 20)
eClose.Text = "X"
eClose.TextColor3 = Color3.fromRGB(255, 100, 100)
eClose.TextSize = 14
eClose.Font = Enum.Font.GothamBold
eClose.Active = true
eClose.ZIndex = 62
eClose.Parent = espWindow
corner(eClose, 6)
eClose.MouseButton1Click:Connect(function() espWindow.Visible = false end)

local function makeEspBtn(text, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 36)
    b.BackgroundColor3 = Color3.fromRGB(20, 45, 28)
    b.Text = text
    b.TextColor3 = Color3.fromRGB(45, 255, 110)
    b.TextSize = 13
    b.Font = Enum.Font.GothamBold
    b.Active = true
    b.ZIndex = 62
    b.Parent = espWindow
    corner(b, 6)
    b.MouseButton1Click:Connect(function() callback(b) end)
    return b
end

local espNormalBtn = makeEspBtn("ESP NORMAL: OFF", function(b)
    espEnabled = not espEnabled
    if espEnabled then refreshESP()
    else for p in pairs(espObjects) do removeESP(p) end end
    b.Text = "ESP NORMAL: " .. (espEnabled and "ON" or "OFF")
end)
espNormalBtn.Position = UDim2.fromOffset(10, 50)

local espLineBtn = makeEspBtn("ESP LINHA: OFF", function(b)
    espLineEnabled = not espLineEnabled
    if espLineEnabled then
        if not DrawingAPI then
            espLineEnabled = false
            b.Text = "ESP LINHA: SEM SUPORTE"
            return
        end
        if not espLineConn then
            espLineConn = RunService.RenderStepped:Connect(renderEspLines)
        end
    else
        clearEspLines()
    end
    b.Text = "ESP LINHA: " .. (espLineEnabled and "ON" or "OFF")
end)
espLineBtn.Position = UDim2.fromOffset(10, 92)

local espBoxBtn = makeEspBtn("ESP BOX: OFF", function(b)
    espBoxEnabled = not espBoxEnabled
    if espBoxEnabled then
        if not DrawingAPI then
            espBoxEnabled = false
            b.Text = "ESP BOX: SEM SUPORTE"
            return
        end
        if not espBoxConn then
            espBoxConn = RunService.RenderStepped:Connect(renderEspBoxes)
        end
    else
        clearEspBoxes()
    end
    b.Text = "ESP BOX: " .. (espBoxEnabled and "ON" or "OFF")
end)
espBoxBtn.Position = UDim2.fromOffset(10, 134)

local espDistBtn = makeEspBtn("ESP DISTÂNCIA: OFF", function(b)
    espDistEnabled = not espDistEnabled
    if espDistEnabled then
        if not espDistConn then
            espDistConn = RunService.RenderStepped:Connect(renderEspDists)
        end
    else
        clearEspDists()
    end
    b.Text = "ESP DISTÂNCIA: " .. (espDistEnabled and "ON" or "OFF")
end)
espDistBtn.Position = UDim2.fromOffset(10, 176)

tpWindow = Instance.new("Frame")
tpWindow.Name = "TeleportWindow"
tpWindow.Size = UDim2.fromOffset(260, 380)
tpWindow.Position = UDim2.new(0.5, -130, 0.5, -190)
tpWindow.BackgroundColor3 = Color3.fromRGB(10, 13, 11)
tpWindow.Active = true
tpWindow.Visible = false
tpWindow.ZIndex = 60
tpWindow.Parent = gui
corner(tpWindow, 12)

local tpStroke = Instance.new("UIStroke")
tpStroke.Color = Color3.fromRGB(45, 255, 110)
tpStroke.Thickness = 2
tpStroke.Parent = tpWindow

local tpTitle = Instance.new("TextLabel")
tpTitle.Size = UDim2.new(1, -40, 0, 40)
tpTitle.Position = UDim2.fromOffset(12, 0)
tpTitle.BackgroundTransparency = 1
tpTitle.Text = "TELEPORTAR ATÉ JOGADOR"
tpTitle.TextColor3 = Color3.fromRGB(45, 255, 110)
tpTitle.TextSize = 14
tpTitle.Font = Enum.Font.GothamBold
tpTitle.TextXAlignment = Enum.TextXAlignment.Left
tpTitle.ZIndex = 61
tpTitle.Parent = tpWindow

local tpClose = Instance.new("TextButton")
tpClose.Size = UDim2.fromOffset(30, 30)
tpClose.Position = UDim2.new(1, -36, 0, 5)
tpClose.BackgroundColor3 = Color3.fromRGB(35, 20, 20)
tpClose.Text = "X"
tpClose.TextColor3 = Color3.fromRGB(255, 100, 100)
tpClose.TextSize = 14
tpClose.Font = Enum.Font.GothamBold
tpClose.Active = true
tpClose.ZIndex = 62
tpClose.Parent = tpWindow
corner(tpClose, 6)
tpClose.MouseButton1Click:Connect(function() tpWindow.Visible = false end)

local tpScroll = Instance.new("ScrollingFrame")
tpScroll.Size = UDim2.new(1, -20, 1, -50)
tpScroll.Position = UDim2.fromOffset(10, 42)
tpScroll.BackgroundTransparency = 1
tpScroll.BorderSizePixel = 0
tpScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
tpScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
tpScroll.ScrollBarThickness = 6
tpScroll.ScrollBarImageColor3 = Color3.fromRGB(45, 255, 110)
tpScroll.ZIndex = 61
tpScroll.Parent = tpWindow

local tpList = Instance.new("UIListLayout")
tpList.Padding = UDim.new(0, 4)
tpList.Parent = tpScroll

local function refreshTpList()
    for _, child in ipairs(tpScroll:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= Player then
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, 0, 0, 36)
            btn.BackgroundColor3 = Color3.fromRGB(20, 45, 28)
            btn.Text = p.Name
            btn.TextColor3 = Color3.fromRGB(45, 255, 110)
            btn.TextSize = 13
            btn.Font = Enum.Font.GothamBold
            btn.Active = true
            btn.ZIndex = 62
            btn.Parent = tpScroll
            corner(btn, 6)
            btn.MouseButton1Click:Connect(function()
                local char = Player.Character
                local root = char and char:FindFirstChild("HumanoidRootPart")
                if root and p.Character then
                    local alvoRoot = p.Character:FindFirstChild("HumanoidRootPart")
                    if alvoRoot then
                        char:PivotTo(CFrame.new(alvoRoot.Position + Vector3.new(0, 3, 0)))
                        tpWindow.Visible = false
                    end
                end
            end)
        end
    end
end
refreshTpList()
Players.PlayerAdded:Connect(function() task.wait(0.2) refreshTpList() end)
Players.PlayerRemoving:Connect(function() task.wait(0.2) refreshTpList() end)
local statusLabel = makeLabel("Aguardando Key...", Color3.fromRGB(45, 255, 110), 14)

local keyBox = Instance.new("TextBox")
local ky = nextPosition(38)
keyBox.Size = UDim2.new(1, 0, 0, 38)
keyBox.Position = UDim2.fromOffset(0, ky)
keyBox.BackgroundColor3 = Color3.fromRGB(25, 30, 27)
keyBox.PlaceholderText = "Digite sua Key"
keyBox.Text = ""
keyBox.TextColor3 = Color3.new(1, 1, 1)
keyBox.PlaceholderColor3 = Color3.fromRGB(120, 140, 125)
keyBox.ClearTextOnFocus = false
keyBox.TextSize = 14
keyBox.Font = Enum.Font.Gotham
keyBox.ZIndex = 41
keyBox.Parent = content
corner(keyBox, 8)

local verifyBtn
local getBtn

local function buildMainPanel()
    makeLabel("ACESSO AUTORIZADO", Color3.fromRGB(45, 255, 110), 15)
    makeLabel("Jogador: " .. Player.Name, Color3.fromRGB(45, 255, 110), 13)

    makeButton("ESP", function()
        espWindow.Visible = true
    end)

    makeSlider("VELOCIDADE:", 16, 200, currentSpeed, function(v)
        currentSpeed = v
        local h = getHumanoid()
        if h then h.WalkSpeed = v end
    end)

    makeSlider("PULO:", 50, 300, currentJump, function(v)
        currentJump = v
        local h = getHumanoid()
        if h then h.UseJumpPower = true h.JumpPower = v end
    end)

    makeSlider("VELOCIDADE VOAR:", 20, 200, FLY_SPEED, function(v) FLY_SPEED = v end)

    makeButton("VOAR: OFF", function(b)
        flyEnabled = not flyEnabled
        if flyEnabled then startFly() else stopFly() end
        b.Text = "VOAR: " .. (flyEnabled and "ON" or "OFF")
    end)

    makeButton("NOCLIP: OFF", function(b)
        noclipEnabled = not noclipEnabled
        if noclipEnabled then enableNoclip() else disableNoclip() end
        b.Text = "NOCLIP: " .. (noclipEnabled and "ON" or "OFF")
    end)

    makeButton("INVISÍVEL: OFF", function(b)
        invisEnabled = not invisEnabled
        if invisEnabled then enableInvis() else disableInvis() end
        b.Text = "INVISÍVEL: " .. (invisEnabled and "ON" or "OFF")
    end)

    makeButton("GOD MODE: OFF", function(b)
        godModeEnabled = not godModeEnabled
        if godModeEnabled then enableGodMode() else disableGodMode() end
        b.Text = "GOD MODE: " .. (godModeEnabled and "ON" or "OFF")
    end)

    makeButton("AUTO-RESPAWN: OFF", function(b)
        autoRespawnEnabled = not autoRespawnEnabled
        if autoRespawnEnabled then enableAutoRespawn() else disableAutoRespawn() end
        b.Text = "AUTO-RESPAWN: " .. (autoRespawnEnabled and "ON" or "OFF")
    end)

    makeButton("ANTI-AFK: OFF", function(b)
        antiAfkEnabled = not antiAfkEnabled
        if antiAfkEnabled then enableAntiAfk() else disableAntiAfk() end
        b.Text = "ANTI-AFK: " .. (antiAfkEnabled and "ON" or "OFF")
    end)

    makeButton("SALVAR LOCAL", function(b)
        local root = getRoot()
        if root then
            savedCFrame = root.CFrame
            local p = root.Position
            b.Text = string.format("SALVO: %.0f, %.0f, %.0f", p.X, p.Y, p.Z)
        else
            b.Text = "SEM PERSONAGEM"
        end
    end)

    makeButton("TELEPORTAR", function(b)
        if not savedCFrame then b.Text = "NADA SALVO" return end
        local char = Player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root then
            char:PivotTo(savedCFrame)
            b.Text = "TELEPORTADO"
        else
            b.Text = "SEM PERSONAGEM"
        end
    end)

    makeButton("TELEPORTAR ATÉ JOGADOR", function()
        refreshTpList()
        tpWindow.Visible = true
    end)

    makeButton("RESET", function(b)
        currentSpeed = 16
        currentJump = 50
        local h = getHumanoid()
        if h then h.WalkSpeed = 16 h.UseJumpPower = true h.JumpPower = 50 end
        b.Text = "RESET APLICADO"
    end)
end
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
                    ["apikey"] = PUBLIC_KEY
                },
                Body = HttpService:JSONEncode({
                    action = "verify",
                    player_id = Player.Name,
                    key = keyBox.Text
                })
            })
        end)
        if not ok then
            statusLabel.Text = "Erro: " .. tostring(resp)
            print("[BOBLOX] request erro:", resp)
            return
        end
        if not resp or not resp.Body then
            statusLabel.Text = "Sem resposta"
            print("[BOBLOX] resp vazia")
            return
        end
        print("[BOBLOX] status:", resp.StatusCode)
        print("[BOBLOX] body:", resp.Body)
        local decoded, result = pcall(function()
            return HttpService:JSONDecode(resp.Body)
        end)
        if not decoded or type(result) ~= "table" then
            statusLabel.Text = "Resp inválida: " .. tostring(resp.Body):sub(1, 60)
            return
        end
        if result.valid == true then
            authenticated = true
            saveKeyToDisk(keyBox.Text)
            statusLabel:Destroy()
            keyBox:Destroy()
            verifyBtn:Destroy()
            getBtn:Destroy()
            currentY = 0
            content.Size = UDim2.new(1, 0, 0, 1)
            buildMainPanel()
            clampScroll()
        else
            local msg = result.message or result.error or "Key inválida"
            statusLabel.Text = tostring(msg)
        end
    end

    verifyBtn = makeButton("VERIFICAR KEY", nil)
    getBtn = makeButton("GET KEY", nil)
    verifyBtn.MouseButton1Click:Connect(verifyKey)
    getBtn.MouseButton1Click:Connect(function()
        pcall(function()
            if setclipboard then setclipboard(SITE_URL) end
        end)
        statusLabel.Text = "Link da Key copiado"
    end)
    clampScroll()
end
local pendingAutoKey = loadKeyFromDisk()

buildGUI()

if pendingAutoKey and pendingAutoKey ~= "" then
    task.spawn(function()
        task.wait(1.5)
        if not authenticated and keyBox and verifyBtn then
            keyBox.Text = pendingAutoKey
            verifyBtn.MouseButton1Click:Fire()
        end
    end)
end

task.spawn(function()
    while true do
        task.wait(1)
        if not gui or not gui.Parent then
            pcall(buildGUI)
        end
    end
end)

print("[BOBLOX] v2.2 Universal carregado | Desenvolvedor Tom")