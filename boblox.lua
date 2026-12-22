-- BOBLOX | v2.2
-- Painel Universal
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
local DrawingAPI = Drawing

local authenticated    = false
local espEnabled       = false
local espLineEnabled   = false
local noclipEnabled    = false
local flyEnabled       = false
local multiJumpEnabled = false
local invisEnabled     = false
local godModeEnabled   = false
local autoRespawnEnabled = false
local antiAfkEnabled   = false
local aimbotEnabled    = false

local espObjects           = {}
local espLines             = {}
local espLineConn          = nil
local noclipConn           = nil
local flyConn              = nil
local flyBV                = nil
local flyBG                = nil
local originalCollides     = {}
local otherPlayersCollide  = {}
local originalTransparency = {}
local invisConn            = nil
local godConn              = nil
local autoRespawnConn      = nil
local antiAfkConn          = nil
local aimbotConn           = nil

local savedCFrames    = { [1] = nil, [2] = nil, [3] = nil }
local savedCFrame     = nil
local FLY_SPEED       = 55
local AIM_FOV         = 150
local AIM_SMOOTH      = 0.15

local currentSpeed    = 16
local currentJump     = 50
local multiJumpCount  = 0
local MAX_MULTI_JUMPS = 5
local multiJumpConn   = nil

local gui, orb, win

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

local function saveKeyToDisk(key)
    pcall(function()
        if writefile then
            writefile("boblox_key.txt", key)
        end
    end)
end

local function loadKeyFromDisk()
    local key = nil
    pcall(function()
        if readfile and isfile and isfile("boblox_key.txt") then
            key = readfile("boblox_key.txt")
        end
    end)
    return key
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
    local function clampOrb()
        local vp = Camera.ViewportSize
        local x = math.clamp(orb.Position.X.Offset, 0, vp.X - 55)
        local y = math.clamp(orb.Position.Y.Offset, 0, vp.Y - 55)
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

    win = Instance.new("Frame")
    win.Name = "BOBLOX_WIN"
    win.Size = UDim2.fromOffset(300, 420)
    win.Position = UDim2.new(0.5, -150, 0.5, -210)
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
    titleBar.Position = UDim2.new(0, 0, 0, 0)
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

    local subtitle = Instance.new("TextLabel")
    subtitle.Size = UDim2.new(1, -45, 0, 16)
    subtitle.Position = UDim2.fromOffset(14, 26)
    subtitle.BackgroundTransparency = 1
    subtitle.Text = "Universal"
    subtitle.TextColor3 = Color3.fromRGB(120, 180, 140)
    subtitle.TextSize = 11
    subtitle.Font = Enum.Font.Gotham
    subtitle.TextXAlignment = Enum.TextXAlignment.Left
    subtitle.ZIndex = 42
    subtitle.Parent = titleBar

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
        win.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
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
            b.MouseButton1Click:Connect(function()
                callback(b)
            end)
        end
        return b
    end

    local function makeSlider(labelText, minVal, maxVal, startVal, onChange)
        local h = 64
        local y = nextPosition(h)
        local container = Instance.new("Frame")
        container.Size = UDim2.new(1, 0, 0, h)
        container.Position = UDim2.fromOffset(0, y)
        container.BackgroundColor3 = Color3.fromRGB(20, 45, 28)
        container.ZIndex = 41
        container.Parent = content
        corner(container, 8)

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -70, 0, 22)
        label.Position = UDim2.fromOffset(8, 4)
        label.BackgroundTransparency = 1
        label.Text = labelText .. " " .. tostring(startVal)
        label.TextColor3 = Color3.fromRGB(45, 255, 110)
        label.TextSize = 13
        label.Font = Enum.Font.GothamBold
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.ZIndex = 42
        label.Parent = container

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
        minusBtn.Parent = container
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
        plusBtn.Parent = container
        corner(plusBtn, 4)

        local track = Instance.new("Frame")
        track.Size = UDim2.new(1, -16, 0, 14)
        track.Position = UDim2.new(0, 8, 0, 36)
        track.BackgroundColor3 = Color3.fromRGB(35, 45, 40)
        track.Active = true
        track.ZIndex = 42
        track.Parent = container
        corner(track, 7)

        local fill = Instance.new("Frame")
        fill.Size = UDim2.new(0, 0, 1, 0)
        fill.BackgroundColor3 = Color3.fromRGB(45, 255, 110)
        fill.Active = false
        fill.ZIndex = 43
        fill.Parent = track
        corner(fill, 7)

        local current = startVal
        local function apply(v)
            v = math.clamp(math.floor(v + 0.5), minVal, maxVal)
            current = v
            local t = (v - minVal) / (maxVal - minVal)
            fill.Size = UDim2.new(t, 0, 1, 0)
            label.Text = labelText .. " " .. tostring(v)
            if onChange then onChange(v) end
        end

        local dragging = false
        track.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch
                or input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = true
                local t = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
                apply(minVal + (maxVal - minVal) * t)
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if not dragging then return end
            if input.UserInputType ~= Enum.UserInputType.Touch
                and input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
            local t = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
            apply(minVal + (maxVal - minVal) * t)
        end)
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch
                or input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = false
            end
        end)

        minusBtn.MouseButton1Click:Connect(function() apply(current - 2) end)
        plusBtn.MouseButton1Click:Connect(function() apply(current + 2) end)
        apply(startVal)
        return container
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
        if minY < 0 then
            barY = (viewH - barH) * (scrollY / minY)
        end
        scrollThumb.Size = UDim2.new(1, 0, 0, barH)
        scrollThumb.Position = UDim2.new(0, 0, 0, barY)
    end

    local scrollingTouch, scrollStartY, scrollStartOffset
    viewport.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            scrollingTouch = true
            scrollStartY = input.Position.Y
            scrollStartOffset = scrollY
        end
    end)

    local thumbDragging, thumbStartY, thumbStartScroll
    scrollThumb.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            thumbDragging = true
            thumbStartY = input.Position.Y
            thumbStartScroll = scrollY
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.Touch
            and input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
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
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            scrollingTouch = false
            thumbDragging = false
        end
    end)

    -- ESP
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

    local espBtn
    local function toggleESP(b)
        espEnabled = not espEnabled
        if espEnabled then refreshESP()
        else for p in pairs(espObjects) do removeESP(p) end end
                if b then b.Text = "ESP: " .. (espEnabled and "ON" or "OFF") end
    end

    -- ESP LINHA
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

    local espLineBtn
    local function toggleEspLine(b)
        espLineEnabled = not espLineEnabled
        if espLineEnabled then
            if not DrawingAPI then
                espLineEnabled = false
                if b then b.Text = "ESP LINHA: SEM SUPORTE" end
                return
            end
            if not espLineConn then
                espLineConn = RunService.RenderStepped:Connect(renderEspLines)
            end
        else
            clearEspLines()
        end
        if b then b.Text = "ESP LINHA: " .. (espLineEnabled and "ON" or "OFF") end
    end

    -- NOCLIP
    local function applyNoclipToCharacter(char)
        if not char then return end
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                if originalCollides[part] == nil then
                    originalCollides[part] = part.CanCollide
                end
                part.CanCollide = false
            end
        end
    end

    local function applyNoclipToOthers()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= Player and p.Character then
                for _, part in ipairs(p.Character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        if otherPlayersCollide[part] == nil then
                            otherPlayersCollide[part] = part.CanCollide
                        end
                        part.CanCollide = false
                    end
                end
            end
        end
    end

    local function restoreOthers()
        for part, val in pairs(otherPlayersCollide) do
            if part and part.Parent then
                pcall(function() part.CanCollide = val end)
            end
        end
        otherPlayersCollide = {}
    end

    local function disableNoclip()
        if noclipConn then noclipConn:Disconnect() noclipConn = nil end
        local c = Player.Character
        if c then
            for part, val in pairs(originalCollides) do
                if part and part.Parent then
                    pcall(function() part.CanCollide = val end)
                end
            end
        end
        originalCollides = {}
        restoreOthers()
    end

    local function enableNoclip()
        if noclipConn then return end
        local char = Player.Character
        if not char then return end
        applyNoclipToCharacter(char)
        applyNoclipToOthers()
        noclipConn = RunService.Heartbeat:Connect(function()
            local c = Player.Character
            if c then
                for _, part in ipairs(c:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then
                        part.CanCollide = false
                    end
                end
            end
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= Player and p.Character then
                    for _, part in ipairs(p.Character:GetDescendants()) do
                        if part:IsA("BasePart") and part.CanCollide then
                            if otherPlayersCollide[part] == nil then
                                otherPlayersCollide[part] = true
                            end
                            part.CanCollide = false
                        end
                    end
                end
            end
        end)
    end

    -- INVISÍVEL
    local function disableInvis()
        if invisConn then invisConn:Disconnect() invisConn = nil end
        local c = Player.Character
        if c then
            for part, val in pairs(originalTransparency) do
                if part and part.Parent then
                    pcall(function()
                        if part:IsA("BasePart") then
                            part.LocalTransparencyModifier = val
                        elseif part:IsA("Decal") then
                            part.Transparency = val
                        end
                    end)
                end
            end
        end
        originalTransparency = {}
    end

    local function enableInvis()
        if invisConn then return end
        local char = Player.Character
        if not char then return end
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") or part:IsA("Decal") then
                if originalTransparency[part] == nil then
                    if part:IsA("BasePart") then
                        originalTransparency[part] = part.LocalTransparencyModifier
                    else
                        originalTransparency[part] = part.Transparency
                    end
                end
                if part:IsA("BasePart") then
                    part.LocalTransparencyModifier = 1
                else
                    part.Transparency = 1
                end
            end
        end
        invisConn = RunService.Heartbeat:Connect(function()
            local c = Player.Character
            if not c then return end
            for _, part in ipairs(c:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.LocalTransparencyModifier = 1
                elseif part:IsA("Decal") then
                    part.Transparency = 1
                end
            end
        end)
    end

    -- GOD MODE
    local function disableGodMode()
        if godConn then godConn:Disconnect() godConn = nil end
        local h = getHumanoid()
        if h then
            pcall(function() h.MaxHealth = 100 h.Health = 100 end)
        end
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
        godConn = RunService.Heartbeat:Connect(function()
            if not godModeEnabled then return end
            local char = Player.Character
            if not char then return end
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                pcall(function()
                    if hum.MaxHealth < 1e9 then hum.MaxHealth = 1e9 end
                    if hum.Health < 1e9 then hum.Health = 1e9 end
                end)
            end
        end)
    end

    -- AUTO-RESPAWN
    local function disableAutoRespawn()
        if autoRespawnConn then autoRespawnConn:Disconnect() autoRespawnConn = nil end
    end

    local function enableAutoRespawn()
        if autoRespawnConn then return end
        autoRespawnConn = RunService.Heartbeat:Connect(function()
            if not autoRespawnEnabled then return end
            local h = getHumanoid()
            if h and h.Health <= 0 then
                pcall(function()
                    if h.Parent and h.Parent:FindFirstChildOfClass("Humanoid") then
                        Player:LoadCharacter()
                    end
                end)
            end
        end)
    end

    -- ANTI-AFK
    local function disableAntiAfk()
        if antiAfkConn then antiAfkConn:Disconnect() antiAfkConn = nil end
    end

    local function enableAntiAfk()
        if antiAfkConn then return end
        antiAfkConn = Player.Idled:Connect(function()
            if not antiAfkEnabled then return end
            local VirtualUser = game:GetService("VirtualUser")
            VirtualUser:Button2Down(Vector2.new(0, 0), Camera.CFrame)
            task.wait(0.1)
            VirtualUser:Button2Up(Vector2.new(0, 0), Camera.CFrame)
        end)
    end

    -- FLY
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
    end

    local function startFly()
        local char = Player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum  = char and char:FindFirstChildOfClass("Humanoid")
        if not root or not hum then return end
        stopFly()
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

    -- AIMBOT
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
        if aimbotConn then aimbotConn:Disconnect() aimbotConn = nil end
    end

    -- MULTI JUMP
    local function resetMultiJump() multiJumpCount = 0 end

    local function startMultiJump()
        if multiJumpConn then return end
        resetMultiJump()
        multiJumpConn = RunService.Heartbeat:Connect(function()
            if not multiJumpEnabled then return end
            local char = Player.Character
            if not char then return end
            local hum = char:FindFirstChildOfClass("Humanoid")
            if not hum then return end
            local state = hum:GetState()
            local inAir = (state == Enum.HumanoidStateType.Freefall
                        or state == Enum.HumanoidStateType.Jumping)
            if not inAir and multiJumpCount > 0 then multiJumpCount = 0 end
        end)
        UserInputService.InputBegan:Connect(function(input, gp)
            if gp or not multiJumpEnabled then return end
            if input.KeyCode ~= Enum.KeyCode.Space then return end
            local char = Player.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local hum  = char and char:FindFirstChildOfClass("Humanoid")
            if not root or not hum then return end
            local state = hum:GetState()
            local inAir = (state == Enum.HumanoidStateType.Freefall
                        or state == Enum.HumanoidStateType.Jumping)
            if inAir and multiJumpCount < MAX_MULTI_JUMPS then
                multiJumpCount = multiJumpCount + 1
                local oldVel = root.AssemblyLinearVelocity
                root.AssemblyLinearVelocity = Vector3.new(oldVel.X, currentJump, oldVel.Z)
            end
        end)
    end

    local function stopMultiJump()
        if multiJumpConn then multiJumpConn:Disconnect() multiJumpConn = nil end
        resetMultiJump()
    end

    -- TELEPORT PLAYER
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

    -- Painel principal
    makeLabel("BOBLOX | v2.2 — Universal", Color3.fromRGB(45, 255, 110), 15)

    espBtn = makeButton("ESP: OFF", toggleESP)
    espLineBtn = makeButton("ESP LINHA: OFF", toggleEspLine)

    makeSlider("VELOCIDADE:", 16, 200, currentSpeed, function(v)
        currentSpeed = v
        local h = getHumanoid()
        if h then h.WalkSpeed = v end
    end)

    makeSlider("PULO:", 50, 300, currentJump, function(v)
        currentJump = v
        local h = getHumanoid()
        if h then
            h.UseJumpPower = true
            h.JumpPower = v
        end
    end)

    makeSlider("VELOCIDADE VOAR:", 20, 200, FLY_SPEED, function(v)
        FLY_SPEED = v
    end)

    makeSlider("FOV AIMBOT:", 20, 800, AIM_FOV, function(v)
        AIM_FOV = v
    end)

    makeSlider("SUAVIZAÇÃO AIMBOT:", 1, 100, math.floor(AIM_SMOOTH * 100), function(v)
        AIM_SMOOTH = v / 100
    end)

    makeButton("PULO MÚLTIPLO: OFF", function(b)
        multiJumpEnabled = not multiJumpEnabled
        if multiJumpEnabled then startMultiJump() else stopMultiJump() end
        b.Text = "PULO MÚLTIPLO: " .. (multiJumpEnabled and "ON" or "OFF")
    end)

    makeButton("NOCLIP: OFF", function(b)
        noclipEnabled = not noclipEnabled
        if noclipEnabled then enableNoclip() else disableNoclip() end
        b.Text = "NOCLIP: " .. (noclipEnabled and "ON" or "OFF")
    end)

    makeButton("VOAR: OFF", function(b)
        flyEnabled = not flyEnabled
        if flyEnabled then startFly() else stopFly() end
        b.Text = "VOAR: " .. (flyEnabled and "ON" or "OFF")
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
        if     makeButton("ANTI-AFK: OFF", function(b)
        antiAfkEnabled = not antiAfkEnabled
        if antiAfkEnabled then enableAntiAfk() else disableAntiAfk() end
        b.Text = "ANTI-AFK: " .. (antiAfkEnabled and "ON" or "OFF")
    end)

    makeButton("AIMBOT: OFF", function(b)
        aimbotEnabled = not aimbotEnabled
        if aimbotEnabled then startAimbot() else stopAimbot() end
        b.Text = "AIMBOT: " .. (aimbotEnabled and "ON" or "OFF")
    end)

    makeButton("AUTO-TIRO: EM DESENVOLVIMENTO", function() end)

    makeLabel("SALVAR LOCAL / TELEPORTAR:", Color3.fromRGB(200, 200, 120), 12)

    makeButton("SALVAR LOCAL", function(b)
        local root = getRoot()
        if root then
            savedCFrame = root.CFrame
            b.Text = "LOCAL SALVO ✓"
        else
            b.Text = "SALVAR LOCAL (sem personagem)"
        end
    end)

    makeButton("TELEPORTAR", function(b)
        if not savedCFrame then
            b.Text = "TELEPORTAR (nada salvo)"
            return
        end
        local char = Player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root then
            char:PivotTo(savedCFrame)
            b.Text = "TELEPORTADO ✓"
        else
            b.Text = "TELEPORTAR (sem personagem)"
        end
    end)

    makeButton("RESET", function(b)
        currentSpeed = 16
        currentJump = 50
        local h = getHumanoid()
        if h then
            h.WalkSpeed = 16
            h.UseJumpPower = true
            h.JumpPower = 50
        end
        b.Text = "RESET APLICADO ✓"
    end)

    makeLabel("TELEPORTAR ATÉ JOGADOR:", Color3.fromRGB(200, 200, 120), 12)

    local playerList = Instance.new("TextBox")
    local py = nextPosition(36)
    playerList.Size = UDim2.new(1, 0, 0, 36)
    playerList.Position = UDim2.fromOffset(0, py)
    playerList.BackgroundColor3 = Color3.fromRGB(25, 30, 27)
    playerList.PlaceholderText = "Nome do jogador"
    playerList.Text = ""
    playerList.TextColor3 = Color3.new(1, 1, 1)
    playerList.PlaceholderColor3 = Color3.fromRGB(120, 140, 125)
    playerList.ClearTextOnFocus = false
    playerList.TextSize = 14
    playerList.Font = Enum.Font.Gotham
    playerList.ZIndex = 41
    playerList.Parent = content
    corner(playerList, 8)

    makeButton("TELEPORTAR ATÉ", function(b)
        local nome = playerList.Text
        if nome == "" then
            b.Text = "DIGITE UM NOME"
            return
        end
        if teleportToPlayer(nome) then
            b.Text = "TP ✓"
        else
            b.Text = "JOGADOR NÃO ENCONTRADO"
        end
    end)
end

buildGUI()

task.spawn(function()
    while true do
        task.wait(1)
        if not gui or not gui.Parent then
            pcall(buildGUI)
        end
    end
end)

print("[BOBLOX] v2.2 Universal carregado | Desenvolvedor Tom")