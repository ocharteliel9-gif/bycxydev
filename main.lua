--[[
    ============================================================
    BYCXY MODI V3 — WINDUI RED EDITION
    Autor: Bycxy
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

-- Comprobar loadstring
local hasLoadstring = type(loadstring) == "function"
if not hasLoadstring and type(getgenv) == "function" then
    local g = getgenv()
    if type(g.loadstring) == "function" then
        loadstring = g.loadstring
        hasLoadstring = true
    end
end
diag("loadstring", hasLoadstring, hasLoadstring and nil or "no disponible en este executor")
if not hasLoadstring then
    warn("[BYCXY MODI] Tu executor no expone loadstring. Cambia de executor o habilítalo.")
    return
end

-- Comprobar HttpGet
local hasHttpGet = type(game.HttpGet) == "function"
diag("game:HttpGet", hasHttpGet, hasHttpGet and nil or "no disponible")
if not hasHttpGet then return end

-- ============================================================
-- CARGAR WINDUI CON FALLBACKS
-- ============================================================
local WINDUI_URLS = {
    "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua",
    "https://raw.githubusercontent.com/Footagesus/WindUI/main/main.lua",
    "https://raw.githubusercontent.com/Footagesus/WindUI/master/main.lua",
}

local WindUI = nil
for i, url in ipairs(WINDUI_URLS) do
    print("[BYCXY MODI] Intentando WindUI desde: " .. url)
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
        else
            diag("WindUI sintaxis (" .. i .. ")", false, tostring(err))
        end
    else
        diag("WindUI descarga (" .. i .. ")", false, tostring(code))
    end
end

if not WindUI then
    warn("[BYCXY MODI] Todas las URLs de WindUI fallaron. Diagnóstico completo:")
    for _, line in ipairs(DIAG) do warn("  " .. line) end
    return
end

-- ============================================================
-- TEMA ROJO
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

-- ============================================================
-- VENTANA
-- ============================================================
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
diag("CreateWindow", true)

-- ============================================================
-- CONFIG MANAGER
-- ============================================================
local MainConfig = nil
pcall(function()
    MainConfig = Window.ConfigManager:CreateConfig("bycxy_main")
end)
diag("ConfigManager", MainConfig ~= nil)

-- ============================================================
-- SERVICIOS
-- ============================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local StartTime = os.clock()
local ESP_Folder = Instance.new("Folder")
ESP_Folder.Name = "BycxyESP"
ESP_Folder.Parent = game:GetService("CoreGui")
local ESP_Enabled = false

-- ============================================================
-- DASHBOARD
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

if MainConfig then
    TabDash:Button({
        Title = "Guardar Configuración",
        Callback = function()
            local ok = pcall(function() MainConfig:Save() end)
            WindUI:Notify({ Title = "Bycxy", Content = ok and "Guardado." or "No se pudo guardar.", Icon = "check", Duration = 3 })
        end,
    })
    TabDash:Button({
        Title = "Cargar Configuración",
        Callback = function()
            local ok = pcall(function() MainConfig:Load() end)
            WindUI:Notify({ Title = "Bycxy", Content = ok and "Cargado." or "No se pudo cargar.", Icon = "download", Duration = 3 })
        end,
    })
end

-- ============================================================
-- COMBAT (ESP ROJO)
-- ============================================================
local TabCombat = Window:Tab({ Title = "Combat", Icon = "swords" })
TabCombat:Section({ Title = "ESP Rojo" })

local espToggle = TabCombat:Toggle({
    Title = "Activar ESP",
    Desc = "Resalta otros jugadores con contorno rojo.",
    Default = false,
    Callback = function(state)
        ESP_Enabled = state
        if not state then
            for _, obj in ipairs(ESP_Folder:GetChildren()) do obj:Destroy() end
        end
    end,
})
if MainConfig then pcall(function() MainConfig:Register("ESP", espToggle) end) end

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
-- VISUALS (FPS)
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
-- SETTINGS
-- ============================================================
local TabSettings = Window:Tab({ Title = "Settings", Icon = "settings" })
TabSettings:Section({ Title = "Fondo" })
TabSettings:Input({
    Title = "Asset ID del Fondo",
    Value = "rbxassetid://906642675723434",
    Callback = function(v)
        pcall(function() Window:SetBackgroundImage(v) end)
    end,
})
TabSettings:Slider({
    Title = "Transparencia",
    Value = { Min = 0, Max = 1, Default = 0.30 },
    Step = 0.05,
    Callback = function(v) pcall(function() Window:SetBackgroundImageTransparency(v) end) end,
})

-- ============================================================
-- DIAGNOSTICS (para que veas qué falla)
-- ============================================================
local TabDiag = Window:Tab({ Title = "Diagnostics", Icon = "shield" })
TabDiag:Section({ Title = "Estado del sistema" })
local diagLabel = TabDiag:Label({ Title = table.concat(DIAG, "\n") })
TabDiag:Button({
    Title = "Refrescar",
    Callback = function()
        pcall(function() diagLabel:Set(table.concat(DIAG, "\n")) end)
    end,
})

-- ============================================================
-- NOTIFICACIÓN FINAL
-- ============================================================
WindUI:Notify({
    Title = "BYCXY MODI V3",
    Content = "Cargado. Autor: Bycxy",
    Icon = "check",
    Duration = 5,
})
