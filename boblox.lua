
-- BOBLOX | TEST BUILD
-- Delta / Roblox
-- Versao de testes autorizados

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local Player = Players.LocalPlayer

-- API SUPABASE
local API_URL = "https://zisdhomfkajbxaapkhkq.supabase.co/functions/v1/roblox-api"
local PUBLIC_KEY = "sb_publishable_uTn_O_RPJ86eu2-z8uOnug_Cs4dAmhk"
local SITE_URL = "https://romuloyanramos.github.io/roblox-key-system/"

local GREEN = Color3.fromRGB(45,255,110)
local DARK = Color3.fromRGB(10,13,11)

local requestFunction = request or http_request

local function create(class, props, parent)
    local obj = Instance.new(class)
    for k,v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local guiParent = CoreGui
pcall(function()
    if gethui then
        guiParent = gethui()
    end
end)

local old = guiParent:FindFirstChild("BOBLOX")
if old then old:Destroy() end

local gui = create("ScreenGui", {
    Name = "BOBLOX",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, guiParent)

local orb = create("TextButton", {
    Size = UDim2.fromOffset(58,58),
    Position = UDim2.new(0,25,0.4,0),
    BackgroundColor3 = DARK,
    Text = "B",
    TextColor3 = GREEN,
    TextSize = 28,
    Font = Enum.Font.GothamBold,
    Active = true,
    Draggable = true
}, gui)

create("UICorner", {CornerRadius = UDim.new(1,0)}, orb)
create("UIStroke", {Color = GREEN, Thickness = 2}, orb)

local window = create("Frame", {
    Size = UDim2.fromOffset(320,350),
    Position = UDim2.new(0.5,-160,0.5,-175),
    BackgroundColor3 = DARK,
    Visible = true
}, gui)

create("UICorner", {CornerRadius = UDim.new(0,12)}, window)
create("UIStroke", {Color = GREEN, Thickness = 1.5}, window)

local title = create("TextLabel", {
    Size = UDim2.new(1,-45,0,42),
    BackgroundTransparency = 1,
    Text = "BOBLOX | TEST",
    TextColor3 = GREEN,
    TextSize = 20,
    Font = Enum.Font.GothamBold
}, window)

local close = create("TextButton", {
    Size = UDim2.fromOffset(35,35),
    Position = UDim2.new(1,-38,0,3),
    BackgroundTransparency = 1,
    Text = "X",
    TextColor3 = GREEN,
    TextSize = 18
}, window)

close.MouseButton1Click:Connect(function()
    window.Visible = false
end)

orb.MouseButton1Click:Connect(function()
    window.Visible = not window.Visible
end)

local content = create("Frame", {
    Size = UDim2.new(1,-20,1,-55),
    Position = UDim2.fromOffset(10,48),
    BackgroundTransparency = 1
}, window)

local function label(text, y)
    return create("TextLabel", {
        Size = UDim2.new(1,0,0,27),
        Position = UDim2.fromOffset(0,y),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = GREEN,
        TextSize = 13,
        Font = Enum.Font.Gotham
    }, content)
end

local function button(text, y, callback)
    local b = create("TextButton", {
        Size = UDim2.new(1,0,0,34),
        Position = UDim2.fromOffset(0,y),
        BackgroundColor3 = Color3.fromRGB(20,35,25),
        Text = text,
        TextColor3 = GREEN,
        TextSize = 13,
        Font = Enum.Font.GothamBold
    }, content)

    create("UICorner", {CornerRadius = UDim.new(0,7)}, b)
    b.MouseButton1Click:Connect(callback)
    return b
end

local status = label("Status: aguardando Key", 0)

local keyBox = create("TextBox", {
    Size = UDim2.new(1,0,0,35),
    Position = UDim2.fromOffset(0,35),
    BackgroundColor3 = Color3.fromRGB(25,30,27),
    PlaceholderText = "Digite sua Key",
    Text = "",
    TextColor3 = Color3.new(1,1,1),
    PlaceholderColor3 = Color3.fromRGB(140,140,140),
    TextSize = 13,
    ClearTextOnFocus = false
}, content)

create("UICorner", {CornerRadius = UDim.new(0,7)}, keyBox)

local authenticated = false

local function apiRequest(data)
    if not requestFunction then
        return false, "Executor sem suporte HTTP"
    end

    local success, response = pcall(function()
        return requestFunction({
            Url = API_URL,
            Method = "POST",
            Headers = {
                ["Content-Type"] = "application/json",
                ["apikey"] = PUBLIC_KEY,
                ["Authorization"] = "Bearer " .. PUBLIC_KEY
            },
            Body = HttpService:JSONEncode(data)
        })
    end)

    if not success then
        return false, tostring(response)
    end

    local decoded
    local ok = pcall(function()
        decoded = HttpService:JSONDecode(response.Body)
    end)

    if not ok then
        return false, "Resposta invalida da API"
    end

    return true, decoded
end

local panelButtons = {}

local function verifyKey()
    status.Text = "Status: verificando..."

    local ok, result = apiRequest({
        action = "verify",
        player_id = Player.Name,
        key = keyBox.Text
    })

    if not ok then
        status.Text = "Erro: " .. tostring(result)
        return
    end

    if result and result.valid then
        authenticated = true
        status.Text = "Acesso autorizado!"
        keyBox.Visible = false

        for _,v in ipairs(panelButtons) do
            v.Visible = true
        end
    else
        status.Text = "Key invalida ou expirada"
    end
end

button("VERIFICAR KEY", 80, verifyKey)

button("GET KEY", 120, function()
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

    status.Text = "Link copiado, obtenha sua Key"
end)

local function makeESP()
    local espObjects = {}

    local function removeESP(player)
        if espObjects[player] then
            espObjects[player]:Destroy()
            espObjects[player] = nil
        end
    end

    local function addESP(player)
        if player == Player then return end

        local function characterAdded(character)
            removeESP(player)

            local head = character:WaitForChild("Head", 5)
            if not head then return end

            local billboard = create("BillboardGui", {
                Name = "BOBLOX_ESP",
                Size = UDim2.fromOffset(180,45),
                StudsOffset = Vector3.new(0,2.5,0),
                AlwaysOnTop = true,
                Adornee = head
            }, gui)

            local txt = create("TextLabel", {
                Size = UDim2.fromScale(1,1),
                BackgroundTransparency = 1,
                TextColor3 = GREEN,
                TextStrokeTransparency = 0,
                TextSize = 13,
                Font = Enum.Font.GothamBold,
                Text = player.Name
            }, billboard)

            espObjects[player] = billboard

            local connection
            connection = RunService.RenderStepped:Connect(function()
                if not authenticated or not billboard.Parent then
                    connection:Disconnect()
                    return
                end

                local myChar = Player.Character
                local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
                local targetRoot = character:FindFirstChild("HumanoidRootPart")

                if myRoot and targetRoot then
                    local distance = (myRoot.Position-targetRoot.Position).Magnitude
                    txt.Text = player.Name .. " | " .. math.floor(distance) .. "m"
                end
            end)
        end

        if player.Character then
            task.spawn(characterAdded, player.Character)
        end

        player.CharacterAdded:Connect(characterAdded)
    end

    for _,p in ipairs(Players:GetPlayers()) do
        addESP(p)
    end

    Players.PlayerAdded:Connect(addESP)
    Players.PlayerRemoving:Connect(removeESP)
end

local espEnabled = false
local speedEnabled = false
local jumpEnabled = false
local noclipEnabled = false

local function makeToggle(name, y, callback)
    local active = false

    local b = button(name .. ": OFF", y, function()
        active = not active
        b.Text = name .. (active and ": ON" or ": OFF")
        callback(active)
    end)

    table.insert(panelButtons, b)
    b.Visible = false
end

makeToggle("ESP", 165, function(value)
    espEnabled = value
    if value then
        makeESP()
    end
end)

makeToggle("Velocidade", 205, function(value)
    speedEnabled = value
    local char = Player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = value and 28 or 16
    end
end)

makeToggle("Pulo aumentado", 245, function(value)
    jumpEnabled = value
    local char = Player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.UseJumpPower = true
        hum.JumpPower = value and 70 or 50
    end
end)

makeToggle("Noclip", 285, function(value)
    noclipEnabled = value
end)

RunService.Stepped:Connect(function()
    if not authenticated or not noclipEnabled then return end

    local char = Player.Character
    if not char then return end

    for _,part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = false
        end
    end
end)

Player.CharacterAdded:Connect(function(char)
    task.wait(1)

    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        if speedEnabled then hum.WalkSpeed = 28 end
        if jumpEnabled then
            hum.UseJumpPower = true
            hum.JumpPower = 70
        end
    end
end)

print("[BOBLOX] Interface carregada.")
