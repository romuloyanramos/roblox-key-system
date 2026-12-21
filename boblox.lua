-- BOBLOX | v2.1 (Parte 1/5)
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
local aimbotEnabled    = false
local flyEnabled       = false
local multiJumpEnabled = false
local invisEnabled     = false

local espObjects           = {}
local espLines             = {}
local espLineConn          = nil
local noclipConn           = nil
local aimbotConn           = nil
local flyConn              = nil
local flyBV                = nil
local flyBG                = nil
local originalCollides     = {}
local otherPlayersCollide  = {}
local originalTransparency = {}
local invisConn            = nil

local savedCFrame     = nil
local FLY_SPEED       = 55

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
    titleBar.Position = UDim2.new(0, 0, 0, 0)
    titleBar.BackgroundTransparency = 1
    titleBar.Active = true
    titleBar.ZIndex = 41
    titleBar.Parent = win

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -45, 1, 0)
    title.Position = UDim2.fromOffset(14, 0)
    title.BackgroundTransparency = 1
    title.Text = "BOBLOX | v2.1"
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

    local draggingWindow = false
    local dragStart, startPos

    titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            draggingWindow = true
            dragStart = Vector2.new(input.Position.X, input.Position.Y)
            startPos  = win.Position
        end
    end)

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

    local footer = Instance.new("TextLabel")
    footer.Name = "Footer"
    footer.Size = UDim2.new(1, 0, 0, 20)
    footer.Position = UDim2.new(0, 0, 1, -22)
    footer.BackgroundTransparency = 1
    footer.Text = "Desenvolvedor Tom"
    footer.TextColor3 = Color3.fromRGB(45, 255, 110)
    footer.TextSize = 11
    footer.Font = Enum.Font.Gotham
    footer.ZIndex = 42
    footer.Parent = win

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

    local function nextPosition(height)
        local y = currentY
        currentY = currentY + height + rowGap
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

    local function makeButton(text, callback, customColor, customTextColor)
        local h = 42
        local y = nextPosition(h)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, 0, 0, h)
        b.Position = UDim2.fromOffset(0, y)
        b.BackgroundColor3 = customColor or Color3.fromRGB(20, 45, 28)
        b.Text = text
        b.TextColor3 = customTextColor or Color3.fromRGB(45, 255, 110)
        b.TextSize = 14
        b.Font = Enum.Font.GothamBold
        b.Active = true
        b.AutoButtonColor = true
        b.ZIndex = 41
        b.Parent = content
        corner(b, 8)
        if callback then
            b.MouseButton1Click:Connect(callback)
        end
        return b
    end

    local function makeTextBox(placeholder)
        local h = 38
        local y = nextPosition(h)
        local t = Instance.new("TextBox")
        t.Size = UDim2.new(1, 0, 0, h)
        t.Position = UDim2.fromOffset(0, y)
        t.BackgroundColor3 = Color3.fromRGB(25, 30, 27)
        t.PlaceholderText = placeholder
        t.Text = ""
        t.TextColor3 = Color3.new(1, 1, 1)
        t.PlaceholderColor3 = Color3.fromRGB(120, 140, 125)
        t.ClearTextOnFocus = false
        t.TextSize = 14
        t.Font = Enum.Font.Gotham
        t.ZIndex = 41
        t.Parent = content
        corner(t, 8)
        return t
    end

    local function makeSlider(labelText, minVal, maxVal, startVal, onChange)
        local h = 64
        local y = nextPosition(h)

        local container = Instance.new("Frame")
        container.Size = UDim2.new(1, 0, 0, h)
        container.Position = UDim2.fromOffset(0, y)
        container.BackgroundColor3 = Color3.fromRGB(20, 45, 28)
        container.BorderSizePixel = 0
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
        track.BorderSizePixel = 0
        track.Active = true
        track.ZIndex = 42
        track.Parent = container
        corner(track, 7)

        local fill = Instance.new("Frame")
        fill.Size = UDim2.new(0, 0, 1, 0)
        fill.Position = UDim2.new(0, 0, 0, 0)
        fill.BackgroundColor3 = Color3.fromRGB(45, 255, 110)
        fill.BorderSizePixel = 0
        fill.Active = false
        fill.ZIndex = 43
        fill.Parent = track
        corner(fill, 7)

        local knob = Instance.new("Frame")
        knob.Size = UDim2.fromOffset(20, 20)
        knob.Position = UDim2.new(0, -10, 0.5, -10)
        knob.BackgroundColor3 = Color3.fromRGB(45, 255, 110)
        knob.BorderSizePixel = 0
        knob.Active = false
        knob.ZIndex = 44
        knob.Parent = track
        local kc = Instance.new("UICorner")
        kc.CornerRadius = UDim.new(1, 0)
        kc.Parent = knob

        local current = startVal

        local function updateVisual(value)
            local t = (value - minVal) / (maxVal - minVal)
            t = math.clamp(t, 0, 1)
            fill.Size = UDim2.new(t, 0, 1, 0)
            knob.Position = UDim2.new(t, -10, 0.5, -10)
            label.Text = labelText .. " " .. tostring(value)
        end

        local function applyValue(value)
            value = math.clamp(math.floor(value + 0.5), minVal, maxVal)
            current = value
            updateVisual(value)
            if onChange then onChange(value) end
        end

        local function setFromX(absX)
            local trackAbsX = track.AbsolutePosition.X
            local trackW = track.AbsoluteSize.X
            if trackW <= 0 then return end
            local t = math.clamp((absX - trackAbsX) / trackW, 0, 1)
            local value = minVal + (maxVal - minVal) * t
            applyValue(value)
        end

        local dragging = false
        track.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch
                or input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = true
                setFromX(input.Position.X)
            end
        end)

        UserInputService.InputChanged:Connect(function(input)
            if not dragging then return end
            if input.UserInputType ~= Enum.UserInputType.Touch
                and input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
            setFromX(input.Position.X)
        end)

        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch
                or input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = false
            end
        end)

        minusBtn.MouseButton1Click:Connect(function()
            applyValue(current - 2)
        end)

        plusBtn.MouseButton1Click:Connect(function()
            applyValue(current + 2)
        end)

        updateVisual(current)
        return container
    end

    local scrollY = 0
    local scrollingTouch = false
    local scrollStartY, scrollStartOffset

    local function clampScroll()
        local contentH = content.AbsoluteSize.Y
        local viewH = viewport.AbsoluteSize.Y
        local minY = math.min(0, viewH - contentH)
        scrollY = math.clamp(scrollY, minY, 0)
        content.Position = UDim2.new(0, 0, 0, scrollY)

        local barH = math.clamp(viewH * (viewH / math.max(contentH, 1)), 24, viewH)
        local barY = 0
        if minY < 0 then
            local ratio = scrollY / minY
            barY = (viewH - barH) * ratio
        end
        scrollThumb.Size = UDim2.new(1, 0, 0, barH)
        scrollThumb.Position = UDim2.new(0, 0, 0, barY)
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

    local thumbDragging = false
    local thumbStartY, thumbStartScroll

    scrollThumb.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            thumbDragging = true
            thumbStartY = input.Position.Y
            thumbStartScroll = scrollY
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if not thumbDragging then return end
        if input.UserInputType ~= Enum.UserInputType.Touch
            and input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
        local viewH = viewport.AbsoluteSize.Y
        local contentH = content.AbsoluteSize.Y
        local minY = math.min(0, viewH - contentH)
        if minY >= 0 then return end
        local totalTravel = viewH - scrollThumb.AbsoluteSize.Y
        if totalTravel <= 0 then return end
        local dy = input.Position.Y - thumbStartY
        local ratio = dy / totalTravel
        scrollY = thumbStartScroll + ratio * minY
        clampScroll()
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            thumbDragging = false
        end
    end)

    local function getHumanoid()
        local c = Player.Character
        return c and c:FindFirstChildOfClass("Humanoid")
    end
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

-- ESP LINHA
local function clearEspLines()
    for _, line in pairs(espLines) do
        pcall(function() line:Remove() end)
    end
    espLines = {}
    if espLineConn then
        espLineConn:Disconnect()
        espLineConn = nil
    end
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
local function toggleEspLine()
    espLineEnabled = not espLineEnabled
    if espLineEnabled then
        if not DrawingAPI then
            espLineEnabled = false
            if espLineBtn then
                espLineBtn.Text = "ESP LINHA: SEM SUPORTE"
            end
            return
        end
        if not espLineConn then
            espLineConn = RunService.RenderStepped:Connect(renderEspLines)
        end
    else
        clearEspLines()
    end
    if espLineBtn then
        espLineBtn.Text = "ESP LINHA: " .. (espLineEnabled and "ON" or "OFF")
    end
end
-- ========================================================
-- NOCLIP
-- ========================================================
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
    if noclipConn then
        noclipConn:Disconnect()
        noclipConn = nil
    end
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

-- ========================================================
-- INVISÍVEL
-- ========================================================
local function disableInvis()
    if invisConn then
        invisConn:Disconnect()
        invisConn = nil
    end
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

local invisBtn
local function toggleInvis()
    invisEnabled = not invisEnabled
    if invisEnabled then
        enableInvis()
    else
        disableInvis()
    end
    if invisBtn then
        invisBtn.Text = "INVISÍVEL: " .. (invisEnabled and "ON" or "OFF")
    end
end
-- ========================================================
-- FLY
-- ========================================================
local function stopFly()
    if flyConn then
        flyConn:Disconnect()
        flyConn = nil
    end
    if flyBV then
        pcall(function() flyBV:Destroy() end)
        flyBV = nil
    end
    if flyBG then
        pcall(function() flyBG:Destroy() end)
        flyBG = nil
    end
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

local flyBtn
local function toggleFly()
    flyEnabled = not flyEnabled
    if flyEnabled then
        startFly()
    else
        stopFly()
    end
    if flyBtn then
        flyBtn.Text = "VOAR: " .. (flyEnabled and "ON" or "OFF")
    end
end

-- ========================================================
-- PULO MÚLTIPLO CORRIGIDO
-- ========================================================
local function resetMultiJump()
    multiJumpCount = 0
end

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

        if not inAir and multiJumpCount > 0 then
            multiJumpCount = 0
        end
    end)

    UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if not multiJumpEnabled then return end
        if input.KeyCode ~= Enum.KeyCode.Space then return end

        local char = Player.Character
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local root = char:FindFirstChild("HumanoidRootPart")
        if not hum or not root then return end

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
    if multiJumpConn then
        multiJumpConn:Disconnect()
        multiJumpConn = nil
    end
    resetMultiJump()
end

local multiJumpBtn
local function toggleMultiJump()
    multiJumpEnabled = not multiJumpEnabled
    if multiJumpEnabled then
        startMultiJump()
    else
        stopMultiJump()
    end
    if multiJumpBtn then
        multiJumpBtn.Text = "PULO MÚLTIPLO: " .. (multiJumpEnabled and "ON" or "OFF")
    end
end

-- ========================================================
-- AIMBOT (em desenvolvimento)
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
-- AUTENTICAÇÃO
-- ========================================================
local statusLabel = makeLabel("Aguardando Key...", Color3.fromRGB(45, 255, 110), 14)
local keyBox      = makeTextBox("Digite sua Key")
local verifyBtn
local getBtn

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

        statusLabel:Destroy()
        keyBox:Destroy()
        verifyBtn:Destroy()
        getBtn:Destroy()

        currentY = 0
        content.Size = UDim2.new(1, 0, 0, 1)

        makeLabel("ACESSO AUTORIZADO", Color3.fromRGB(45, 255, 110), 15)
        makeLabel("Jogador: " .. Player.Name, Color3.fromRGB(45, 255, 110), 13)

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

        multiJumpBtn = makeButton("PULO MÚLTIPLO: OFF", toggleMultiJump)

        local noclipBtn
        noclipBtn = makeButton("NOCLIP: OFF", function()
            noclipEnabled = not noclipEnabled
            if noclipEnabled then enableNoclip() else disableNoclip() end
            noclipBtn.Text = "NOCLIP: " .. (noclipEnabled and "ON" or "OFF")
        end)

        flyBtn = makeButton("VOAR: OFF", toggleFly)

        invisBtn = makeButton("INVISÍVEL: OFF", toggleInvis)

        local aimBtn
        aimBtn = makeButton("AIMBOT: EM DESENVOLVIMENTO", nil,
            Color3.fromRGB(30, 30, 30),
            Color3.fromRGB(120, 140, 125)
        )
        aimBtn.AutoButtonColor = false

        local tpStatus = makeLabel("Local: não salvo", Color3.fromRGB(200, 200, 120), 12)

        makeButton("SALVAR LOCAL", function()
            local char = Player.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if root then
                savedCFrame = root.CFrame
                tpStatus.Text = string.format("Salvo: %.1f, %.1f, %.1f",
                    root.Position.X, root.Position.Y, root.Position.Z)
            else
                tpStatus.Text = "Sem personagem"
            end
        end)

        makeButton("TELEPORTAR", function()
            if not savedCFrame then
                tpStatus.Text = "Nenhum local salvo"
                return
            end
            local char = Player.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if root then
                char:PivotTo(savedCFrame)
                tpStatus.Text = "Teleportado"
            else
                tpStatus.Text = "Sem personagem"
            end
        end)
    verifyBtn = makeButton("VERIFICAR KEY", verifyKey)
    getBtn = makeButton("GET KEY", function()
        pcall(function()
            if setclipboard then setclipboard(SITE_URL) end
        end)
        statusLabel.Text = "Link da Key copiado"
    end)

    Players.PlayerAdded:Connect(function(p)
        if p == Player then return end
        p.CharacterAdded:Connect(function()
            task.wait(1)
            if espEnabled and authenticated then createESP(p) end
        end)
    end)

    Players.PlayerRemoving:Connect(function(p)
        removeESP(p)
        if espLines[p] then
            pcall(function() espLines[p]:Remove() end)
            espLines[p] = nil
        end
    end)

    Player.CharacterAdded:Connect(function()
        task.wait(0.5)
        if authenticated then
            local h = getHumanoid()
            if h then
                h.WalkSpeed = currentSpeed
                h.UseJumpPower = true
                h.JumpPower = currentJump
            end
            resetMultiJump()
        end
        if noclipEnabled then
            disableNoclip()
            enableNoclip()
        end
        if flyEnabled then
            stopFly()
            startFly()
        end
        if invisEnabled then
            disableInvis()
            enableInvis()
        end
        if espEnabled and authenticated then refreshESP() end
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

print("[BOBLOX] v2.1 carregado | Desenvolvedor Tom")

        makeButton(
            "AUTO-TIRO: EM DESENVOLVIMENTO",
            nil,
            Color3.fromRGB(30, 30, 30),
            Color3.fromRGB(120, 140, 125)
        )

        makeLabel("Jogadores: " .. #Players:GetPlayers(), Color3.fromRGB(45, 255, 110), 13)

        scrollY = 0
        clampScroll()
    else
        statusLabel.Text = result.message or "Key inválida"
    end
end