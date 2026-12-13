--[[
    ============================================================
    BYCXY MODI V3 — WINDUI RED EDITION
    Autor: Bycxy
    Fondo: rbxassetid://906642675723434
    ============================================================
]]

-- ============================================================
-- DIAGNÓSTICO INICIAL
-- ============================================================
local DIAG = {}
local function diag(name, ok, err)
    DIAG[#DIAG+1] = string.format("[%s] %s%s",
        ok and "OK " or "FAIL", name, err and (" → " .. tostring(err)) or "")
    print("[BYCXY MODI] " .. DIAG[#DIAG])
end

local hasLoadstring = type(loadstring) == "function"
if not hasLoadstring and type(getgenv) == "function" then
    local g = getgenv()
    if type(g.loadstring) == "function" then
        loadstring = g.loadstring
        hasLoadstring = true
    end
end
diag("loadstring", hasLoadstring, hasLoadstring and nil or "no disponible")
if not hasLoadstring then return end

local hasHttpGet = type(game.HttpGet) == "function"
diag("game:HttpGet", hasHttpGet, hasHttpGet and nil or "no disponible")
if not hasHttpGet then return end

-- ============================================================
-- CARGAR WINDUI (CON FALLBACKS OFICIALES)
-- ============================================================
local WINDUI_URLS = {
    "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua",
    "https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua",
    "https://raw.githubusercontent.com/Footagesus/WindUI/main/main.lua",
}

local WindUI = nil
for i, url in ipairs(WINDUI_URLS) do
    local ok, code = pcall(function() return game:HttpGet(url) end)
    if ok and type(code) == "string" and #code > 200 then
        local fn, err = loadstring(code)
        if fn then
            local ok2, result = pcall(fn)
            if ok2 and result then
                WindUI = result
                diag("WindUI (" .. i .. ")", true)
                break
            else
                diag("WindUI ejecución (" .. i .. ")", false, tostring(result))
            end
        end
    end
end

if not WindUI then
    warn("[BYCXY MODI] Todas las URLs de WindUI fallaron.")
    return
end

-- ============================================================
-- TEMA ROJO Y VENTANA
-- ============================================================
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

local okWin, Window = pcall(function()
    return WindUI:CreateWindow({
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
end)

if not okWin or not Window then
    warn("[BYCXY MODI] CreateWindow falló: " .. tostring(Window))
    return
end

-- ============================================================
-- CONFIG MANAGER (Guardado nativo de WindUI)
-- ============================================================
local ConfigManager = Window.ConfigManager
local MainConfig = ConfigManager:CreateConfig("bycxy_main")

-- ============================================================
-- SERVICIOS Y VARIABLES GLOBALES
-- ============================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local StartTime = os.clock()
local ESP_Enabled = false
local ESP_Folder = Instance.new("Folder")
ESP_Folder.Name = "BycxyESP"
ESP_Folder.Parent = game:GetService("CoreGui")

-- ============================================================
-- DASHBOARD (Perfil + Tiempo + Config)
-- ============================================================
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
            timeLabel:Set(string.format("Tiempo de uso: %02d:%02d:%02d",
                math.floor(elapsed / 3600), math.floor((elapsed % 3600) / 60), math.floor(elapsed % 60)))
        end)
    end
end)

TabDash:Button({
    Title = "Guardar Configuración",
    Callback = function()
        pcall(function() MainConfig:Save() end)
        WindUI:Notify({ Title = "Bycxy", Content = "Configuración guardada.", Icon = "check", Duration = 3 })
    end,
})

TabDash:Button({
    Title = "Cargar Configuración",
    Callback = function()
        pcall(function() MainConfig:Load() end)
        WindUI:Notify({ Title = "Bycxy", Content = "Configuración cargada.", Icon = "download", Duration = 3 })
    end,
})

-- ============================================================
-- COMBAT (ESP ROJO + CONTADOR DE CLICS)
-- ============================================================
local TabCombat = Window:Tab({ Title = "Combat", Icon = "swords" })
TabCombat:Section({ Title = "ESP Rojo (Enemigos)" })

local espToggle = TabCombat:Toggle({
    Title = "Activar ESP",
    Desc = "Resalta otros jugadores con contorno rojo.",
    Default = false,
    Flag = "ESP_Enabled",
    Callback = function(state)
        ESP_Enabled = state
        if not state then
            for _, obj in ipairs(ESP_Folder:GetChildren()) do obj:Destroy() end
        end
    end,
})
MainConfig:Register("ESP", espToggle)

task.spawn(function()
    while task.wait(0.5) do
        if not ESP_Enabled then continue end
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and not p.Character:FindFirstChild("BycxyHighlight") then
                local h = Instance.new("Highlight")
                h.Name = "BycxyHighlight"
                h.FillColor = Color3.fromRGB(255, 0, 0)
                h.OutlineColor = Color3.fromRGB(255, 0, 0)
                h.FillTransparency = 0.6
                h.OutlineTransparency = 0
                h.Parent = p.Character
            end
        end
    end
end)

TabCombat:Section({ Title = "Contador de Clics" })
local clickCount = 0
local clickLabel = TabCombat:Label({ Title = "Clics: 0" })
UserInputService.InputBegan:Connect(function(input, processed)
    if not processed and input.UserInputType == Enum.UserInputType.MouseButton1 then
        clickCount = clickCount + 1
        pcall(function() clickLabel:Set("Clics: " .. clickCount) end)
    end
end)
TabCombat:Button({
    Title = "Reiniciar",
    Callback = function() clickCount = 0; clickLabel:Set("Clics: 0") end,
})

-- ============================================================
-- VISUALS (FPS REAL)
-- ============================================================
local TabVisuals = Window:Tab({ Title = "Visuals", Icon = "eye" })
TabVisuals:Section({ Title = "Rendimiento" })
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

-- ============================================================
-- SETTINGS (FONDO Y APARIENCIA)
-- ============================================================
local TabSettings = Window:Tab({ Title = "Settings", Icon = "settings" })
TabSettings:Section({ Title = "Fondo" })
local bgInput = TabSettings:Input({
    Title = "Asset ID del Fondo",
    Value = "rbxassetid://906642675723434",
    Callback = function(v)
        pcall(function() Window:SetBackgroundImage(v) end)
    end,
})
MainConfig:Register("BackgroundID", bgInput)

TabSettings:Slider({
    Title = "Transparencia",
    Value = { Min = 0, Max = 1, Default = 0.30 },
    Step = 0.05,
    Callback = function(v) pcall(function() Window:SetBackgroundImageTransparency(v) end) end,
})

-- ============================================================
-- NOTIFICACIONES (PRUEBAS)
-- ============================================================
local TabNotif = Window:Tab({ Title = "Notifications", Icon = "bell" })
TabNotif:Section({ Title = "Pruebas de Notificación" })
TabNotif:Button({ Title = "Éxito", Callback = function() WindUI:Notify({ Title = "OK", Content = "Operación correcta.", Icon = "check", Duration = 3 }) end })
TabNotif:Button({ Title = "Info", Callback = function() WindUI:Notify({ Title = "Info", Content = "Mensaje informativo.", Icon = "info", Duration = 3 }) end })
TabNotif:Button({ Title = "Advertencia", Callback = function() WindUI:Notify({ Title = "Atención", Content = "Requiere revisión.", Icon = "alert-triangle", Duration = 3 }) end })

-- ============================================================
-- FRUITS (CATÁLOGO CON BÚSQUEDA REAL)
-- ============================================================
local TabFruits = Window:Tab({ Title = "Fruits", Icon = "apple" })
TabFruits:Section({ Title = "Catálogo de Frutas (Referencia)" })
local fruitsDB = {
    {name="Rocket", type="Natural", rarity="Common", price=5000},
    {name="Spin", type="Natural", rarity="Common", price=7500},
    {name="Chop", type="Natural", rarity="Common", price=30000},
    {name="Spring", type="Natural", rarity="Uncommon", price=60000},
    {name="Bomb", type="Natural", rarity="Uncommon", price=80000},
    {name="Smoke", type="Elemental", rarity="Uncommon", price=100000},
    {name="Spike", type="Natural", rarity="Uncommon", price=180000},
    {name="Flame", type="Elemental", rarity="Rare", price=250000},
    {name="Falcon", type="Beast", rarity="Rare", price=300000},
    {name="Ice", type="Elemental", rarity="Rare", price=350000},
    {name="Sand", type="Elemental", rarity="Rare", price=420000},
    {name="Dark", type="Elemental", rarity="Rare", price=500000},
    {name="Diamond", type="Natural", rarity="Rare", price=600000},
    {name="Light", type="Elemental", rarity="Legendary", price=650000},
    {name="Rubber", type="Natural", rarity="Rare", price=750000},
    {name="Barrier", type="Natural", rarity="Rare", price=800000},
    {name="Magma", type="Elemental", rarity="Legendary", price=850000},
    {name="Door", type="Natural", rarity="Legendary", price=950000},
    {name="Buddha", type="Beast", rarity="Legendary", price=1200000},
    {name="Love", type="Natural", rarity="Legendary", price=1300000},
    {name="Spider", type="Natural", rarity="Legendary", price=1500000},
    {name="Sound", type="Natural", rarity="Legendary", price=1700000},
    {name="Phoenix", type="Beast", rarity="Legendary", price=1800000},
    {name="Rumble", type="Elemental", rarity="Legendary", price=2100000},
    {name="Paw", type="Natural", rarity="Legendary", price=2300000},
    {name="Gravity", type="Natural", rarity="Legendary", price=2500000},
    {name="Dough", type="Natural", rarity="Mythical", price=2800000},
    {name="Shadow", type="Natural", rarity="Mythical", price=2900000},
    {name="Venom", type="Natural", rarity="Mythical", price=3000000},
    {name="Control", type="Natural", rarity="Mythical", price=3200000},
    {name="Spirit", type="Natural", rarity="Mythical", price=3400000},
    {name="Dragon", type="Beast", rarity="Mythical", price=3500000},
    {name="Leopard", type="Beast", rarity="Mythical", price=5000000},
    {name="Kitsune", type="Beast", rarity="Mythical", price=8000000},
}
local fruitSearch = TabFruits:Input({ Title = "Buscar Fruta", Placeholder = "ej: dragon", Callback = function() end })
local fruitListLabel = TabFruits:Label({ Title = "..." })
local function refreshFruits()
    local query = (fruitSearch.Value or ""):lower()
    local lines = {}
    for _, f in ipairs(fruitsDB) do
        if query == "" or f.name:lower():find(query, 1, true) then
            lines[#lines+1] = string.format("%s · %s · %s · $%d", f.name, f.type, f.rarity, f.price)
        end
    end
    fruitListLabel:Set(#lines > 0 and table.concat(lines, "\n") or "Sin resultados.")
end
task.spawn(function() while task.wait(1) do refreshFruits() end end)

-- ============================================================
-- UTILITY (RELOJ)
-- ============================================================
local TabUtil = Window:Tab({ Title = "Utility", Icon = "wrench" })
TabUtil:Section({ Title = "Reloj del Sistema" })
local clockLabel = TabUtil:Label({ Title = "Hora: ..." })
task.spawn(function()
    while task.wait(1) do
        pcall(function() clockLabel:Set("Hora: " .. os.date("%H:%M:%S")) end)
    end
end)

-- ============================================================
-- DIAGNÓSTICO (VISIBLE EN EL MENÚ)
-- ============================================================
local TabDiag = Window:Tab({ Title = "Diagnostics", Icon = "shield" })
TabDiag:Section({ Title = "Estado del Sistema" })
local diagLabel = TabDiag:Label({ Title = table.concat(DIAG, "\n") })
TabDiag:Button({
    Title = "Refrescar",
    Callback = function() pcall(function() diagLabel:Set(table.concat(DIAG, "\n")) end) end,
})

-- ============================================================
-- NOTIFICACIÓN FINAL
-- ============================================================
WindUI:Notify({
    Title = "BYCXY MODI V3",
    Content = "Menú cargado correctamente. Autor: Bycxy",
    Icon = "check",
    Duration = 5,
})
