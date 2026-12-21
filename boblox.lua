
--========================================
-- BOBLOX - DELTA UI / KEY SYSTEM
--========================================

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")

local Player = Players.LocalPlayer

local API_URL = "https://zisdhomfkajbxaapkhkq.supabase.co/functions/v1/roblox-api"
local PUBLIC_KEY = "sb_publishable_uTn_O_RPJ86eu2-z8uOnug_Cs4dAmhk"
local SITE_URL = "https://romuloyanramos.github.io/roblox-key-system/"

local GREEN = Color3.fromRGB(45, 255, 110)
local DARK = Color3.fromRGB(10, 13, 11)

local requestFunction = request or http_request

-- Interface
local gui = Instance.new("ScreenGui")
gui.Name = "BOBLOX"
gui.ResetOnSpawn = false

local parent = CoreGui
pcall(function()
    if gethui then
        parent = gethui()
    end
end)

gui.Parent = parent

local function make(class, props, target)
    local object = Instance.new(class)

    for k, v in pairs(props) do
        object[k] = v
    end

    object.Parent = target
    return object
end

local function round(object)
    make("UICorner", {
        CornerRadius = UDim.new(0, 10)
    }, object)
end

local function outline(object)
    make("UIStroke", {
        Color = GREEN,
        Thickness = 1.5
    }, object)
end

-- Bolinha
local orb = make("TextButton", {
    Size = UDim2.fromOffset(60, 60),
    Position = UDim2.new(1, -75, 0.45, 0),
    BackgroundColor3 = DARK,
    Text = "B",
    TextColor3 = GREEN,
    TextSize = 30,
    Font = Enum.Font.GothamBlack,
    Draggable = true
}, gui)

round(orb)
outline(orb)

-- Janela
local window = make("Frame", {
    Size = UDim2.fromOffset(310, 260),
    Position = UDim2.new(0.5, -155, 0.5, -130),
    BackgroundColor3 = DARK,
    Visible = false
}, gui)

round(window)
outline(window)

make("TextLabel", {
    Size = UDim2.new(1, -50, 0, 45),
    Position = UDim2.fromOffset(15, 5),
    BackgroundTransparency = 1,
    Text = "BOBLOX",
    TextColor3 = GREEN,
    TextSize = 23,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Left
}, window)

local close = make("TextButton", {
    Size = UDim2.fromOffset(35, 35),
    Position = UDim2.new(1, -42, 0, 8),
    BackgroundColor3 = Color3.fromRGB(55, 25, 25),
    Text = "X",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 15
}, window)

round(close)

local content = make("Frame", {
    Size = UDim2.new(1, -24, 1, -60),
    Position = UDim2.fromOffset(12, 52),
    BackgroundTransparency = 1
}, window)

-- Status
local status = make("TextLabel", {
    Size = UDim2.new(1, 0, 0, 35),
    Position = UDim2.fromOffset(0, 0),
    BackgroundTransparency = 1,
    Text = "BOBLOX KEY SYSTEM",
    TextColor3 = GREEN,
    TextSize = 13,
    Font = Enum.Font.GothamBold
}, content)

-- Campo Key
local keyBox = make("TextBox", {
    Size = UDim2.new(1, 0, 0, 42),
    Position = UDim2.fromOffset(0, 42),
    BackgroundColor3 = Color3.fromRGB(25, 32, 27),
    Text = "",
    PlaceholderText = "Cole sua Key...",
    TextColor3 = Color3.new(1, 1, 1),
    PlaceholderColor3 = Color3.fromRGB(150, 150, 150),
    TextSize = 13,
    ClearTextOnFocus = false
}, content)

round(keyBox)

-- GET KEY
local getKey = make("TextButton", {
    Size = UDim2.new(1, 0, 0, 38),
    Position = UDim2.fromOffset(0, 95),
    BackgroundColor3 = Color3.fromRGB(20, 70, 38),
    Text = "GET KEY",
    TextColor3 = GREEN,
    TextSize = 14,
    Font = Enum.Font.GothamBold
}, content)

round(getKey)

-- Verificar
local verify = make("TextButton", {
    Size = UDim2.new(1, 0, 0, 38),
    Position = UDim2.fromOffset(0, 143),
    BackgroundColor3 = GREEN,
    Text = "VERIFICAR KEY",
    TextColor3 = DARK,
    TextSize = 14,
    Font = Enum.Font.GothamBold
}, content)

round(verify)

-- Painel visual
local panel = make("Frame", {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    Visible = false
}, content)

make("TextLabel", {
    Size = UDim2.new(1, 0, 0, 35),
    BackgroundTransparency = 1,
    Text = "ACESSO AUTORIZADO",
    TextColor3 = GREEN,
    TextSize = 16,
    Font = Enum.Font.GothamBold
}, panel)

make("TextLabel", {
    Size = UDim2.new(1, 0, 0, 30),
    Position = UDim2.fromOffset(0, 35),
    BackgroundTransparency = 1,
    Text = "Jogador: " .. Player.Name,
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 12
}, panel)

local settings = {
    "Configuração A",
    "Configuração B",
    "Configuração C"
}

for i, name in ipairs(settings) do
    local button = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 35),
        Position = UDim2.fromOffset(0, 72 + (i - 1) * 40),
        BackgroundColor3 = Color3.fromRGB(25, 40, 29),
        Text = name .. " [OFF]",
        TextColor3 = GREEN,
        TextSize = 12
    }, panel)

    round(button)

    local active = false

    button.MouseButton1Click:Connect(function()
        active = not active
        button.Text = name .. (active and " [ON]" or " [OFF]")
    end)
end

-- API
local function validate(key)
    if not requestFunction then
        return false, "HTTP indisponível."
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
            Body = HttpService:JSONEncode({
                action = "verify",
                player_id = Player.Name,
                key = key
            })
        })
    end)

    if not success or not response then
        return false, "Falha na conexão."
    end

    if response.StatusCode ~= 200 then
        return false, "Erro HTTP: " .. tostring(response.StatusCode)
    end

    local decodedSuccess, data = pcall(function()
        return HttpService:JSONDecode(response.Body)
    end)

    if not decodedSuccess or type(data) ~= "table" then
        return false, "Resposta inválida."
    end

    if data.ok and data.valid then
        return true, "Key válida!"
    end

    return false, "Key inválida ou expirada."
end

-- Abrir site
getKey.MouseButton1Click:Connect(function()
    local success = pcall(function()
        if type(setclipboard) == "function" then
            setclipboard(SITE_URL)
        end

        if type(openbrowser) == "function" then
            openbrowser(SITE_URL)
        end
    end)

    if not success then
        status.Text = "Link: copie no navegador."
    else
        status.Text = "Link GET KEY preparado."
    end
end)

-- Validar Key
local authenticated = false

verify.MouseButton1Click:Connect(function()
    if keyBox.Text == "" then
        status.Text = "Digite sua Key!"
        return
    end

    verify.Text = "VERIFICANDO..."

    task.spawn(function()
        local valid, message = validate(keyBox.Text)

        verify.Text = "VERIFICAR KEY"
        status.Text = message

        if valid then
            authenticated = true

            keyBox.Visible = false
            getKey.Visible = false
            verify.Visible = false
            status.Visible = false

            panel.Visible = true
        end
    end)
end)

-- Abrir e fechar
orb.MouseButton1Click:Connect(function()
    window.Visible = not window.Visible
end)

close.MouseButton1Click:Connect(function()
    window.Visible = false
end)

print("[BOBLOX] Interface carregada.")
