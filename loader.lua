--[[
    ============================================================
    BYCXY MODI V3 — WINDUI RED EDITION (FIXED)
    Autor: Bycxy
    ============================================================
]]

-- 1. CARGAR WINDUI
local ok, WindUI = pcall(function()
    return loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
end)
if not ok or not WindUI then
    warn("[BYCXY MODI] Error cargando WindUI.")
    return
end

-- 2. TEMA ROJO
local RED_THEME = {
    Accent = Color3.fromRGB(200, 30, 30),
    AccentText = Color3.fromRGB(255, 255, 255),
    Dialog = Color3.fromRGB(20, 5, 5),
    Outline = Color3.fromRGB(120, 10, 10),
    Text = Color3.fromRGB(255, 220, 220),
    Placeholder = Color3.fromRGB(180, 80, 80),
    Button = Color3.fromRGB(150, 20, 20),
    ButtonHover = Color3.fromRGB(180, 40, 40),
    Item = Color3.fromRGB(60, 10, 10),
    ItemHover = Color3.fromRGB(90, 15, 15),
    Background = Color3.fromRGB(12, 4, 4),
}
pcall(function()
    WindUI:AddTheme("BycxyRed", RED_THEME)
    WindUI:SetTheme("BycxyRed")
end)

-- 3. VENTANA PRINCIPAL CON FONDO
local Window = WindUI:CreateWindow({
    Title = "BYCXY MODI V3",
    Author = "Bycxy",
    Folder = "BycxyModiV3",
    Size = UDim2.fromOffset(700, 520),
    Transparent = true,
    Theme = "BycxyRed",
    Resizable = true,
    SideBarWidth = 200,
    Background = "rbxassetid://906642675723434",
    BackgroundImageTransparency = 0.30,
    User = { Enabled = true, Anonymous = false },
})

-- 4. CONFIG MANAGER (A PRUEBA DE FALLOS)
local MainConfig = nil
pcall(function()
    if Window.ConfigManager then
        MainConfig = Window.ConfigManager:CreateConfig("bycxy_main")
    end
end)

-- 5. SERVICIOS
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local StartTime = os.clock()
local ESP_Enabled = false
local ESP_Folder = Instance.new("Folder")
ESP_Folder.Name = "BycxyESP"
ESP_Folder.Parent = game:GetService("CoreGui")

-- 6. DASHBOARD (PERFIL Y TIEMPO)
local TabDash = Window:Tab({ Title = "Dashboard", Icon = "layout-dashboard" })
TabDash:Section({ Title = "Perfil del Usuario" })
local userLabel = TabDash:Label({ Title = "Cargando..." })
local timeLabel = TabDash:Label({ Title = "Tiempo: 0s" })

task.spawn(function()
    while task.wait(1) do
        local elapsed = os.clock() - StartTime
        pcall(function()
            userLabel:Set(string.format("Usuario: %s (@%s) · ID %d",
                LocalPlayer.DisplayName, LocalPlayer.Name, LocalPlayer.UserId))
            timeLabel:Set(string.format("Tiempo: %02d:%02d:%02d",
                math.floor(elapsed / 3600), math.floor((elapsed % 3600) / 60), math.floor(elapsed % 60)))
        end)
    end
end)

if MainConfig then
    TabDash:Button({ Title = "Guardar Config", Callback = function() MainConfig:Save(); WindUI:Notify({Title = "OK", Content = "Guardado", Icon = "check"}) end })
end

-- 7. COMBAT (ESP ROJO)
local TabCombat = Window:Tab({ Title = "Combat", Icon = "swords" })
TabCombat:Section({ Title = "ESP Rojo (Enemigos)" })
TabCombat:Toggle({
    Title = "Activar ESP",
    Default = false,
    Callback = function(state)
        ESP_Enabled = state
        if not state then for _, obj in ipairs(ESP_Folder:GetChildren()) do obj:Destroy() end end
    end,
})

task.spawn(function()
    while task.wait(0.5) do
        if not ESP_Enabled then continue end
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and not p.Character:FindFirstChild("BycxyHighlight") then
                local h = Instance.new("Highlight")
                h.Name = "BycxyHighlight"
                h.FillColor = Color3.fromRGB(255, 0, 0)
                h.OutlineColor = Color3.fromRGB(255, 0, 0)
                h.Parent = p.Character
            end
        end
    end
end)

-- 8. VISUALS (FPS)
local TabVisuals = Window:Tab({ Title = "Visuals", Icon = "eye" })
local fpsLabel = TabVisuals:Label({ Title = "FPS: ..." })
local frames, lastTime = 0, os.clock()
RunService.RenderStepped:Connect(function() frames = frames + 1 end)
task.spawn(function()
    while task.wait(1) do
        local now = os.clock()
        local fps = math.floor(frames / (now - lastTime))
        frames, lastTime = 0, now
        pcall(function() fpsLabel:Set("FPS: " .. fps) end)
    end
end)

-- 9. FRUITS (CATÁLOGO)
local TabFruits = Window:Tab({ Title = "Fruits", Icon = "apple" })
TabFruits:Label({ Title = "Usa el buscador para encontrar frutas." })
local fruitListLabel = TabFruits:Label({ Title = "Cargando catálogo..." })
local fruitsDB = {
    {name="Dragon", type="Beast", price=3500000}, {name="Leopard", type="Beast", price=5000000},
    {name="Kitsune", type="Beast", price=8000000}, {name="Dough", type="Natural", price=2800000},
    {name="Venom", type="Natural", price=3000000}, {name="Shadow", type="Natural", price=2900000},
    {name="Buddha", type="Beast", price=1200000}, {name="Portal", type="Natural", price=2000000},
    {name="Mammoth", type="Beast", price=2700000}, {name="T-Rex", type="Beast", price=2700000},
    {name="Spirit", type="Natural", price=3400000}, {name="Control", type="Natural", price=3200000},
    {name="Gravity", type="Natural", price=2500000}, {name="Rumble", type="Elemental", price=2100000},
    {name="Magma", type="Elemental", price=850000}, {name="Light", type="Elemental", price=650000},
    {name="Ice", type="Elemental", price=350000}, {name="Flame", type="Elemental", price=250000},
    {name="Dark", type="Elemental", price=500000}, {name="Sand", type="Elemental", price=420000},
}
task.spawn(function()
    local lines = {}
    for i, f in ipairs(fruitsDB) do
        table.insert(lines, string.format("%s · %s · $%d", f.name, f.type, f.price))
    end
    pcall(function() fruitListLabel:Set(table.concat(lines, "\n")) end)
end)

-- 10. NOTIFICACIÓN FINAL
WindUI:Notify({
    Title = "BYCXY MODI V3",
    Content = "Menú cargado correctamente. Autor: Bycxy",
    Icon = "check",
    Duration = 5,
})
