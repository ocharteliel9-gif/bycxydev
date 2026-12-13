-- ============================================================
-- BYCXY MODI V3 — loader.lua (CON NOTIFICACIONES Y ANTI-CACHÉ)
-- ============================================================
local USER = "ocharteliel9-gif"
local REPO = "bycxydev"
local BRANCH = "main"

-- El "?t=" evita que GitHub te dé una versión vieja del archivo
local url = string.format("https://raw.githubusercontent.com/%s/%s/%s/main.lua?t=%d", USER, REPO, BRANCH, os.time())

local function notify(title, text)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {Title = title, Text = text, Duration = 5})
    end)
end

notify("BYCXY MODI", "Descargando menú desde GitHub...")

local ok, code = pcall(function() return game:HttpGet(url) end)
if not ok or type(code) ~= "string" or #code < 100 then
    notify("❌ ERROR", "No se pudo descargar main.lua. Revisa tu internet.")
    return
end

local fn, err = loadstring(code)
if not fn then
    notify("❌ ERROR DE SINTAXIS", "El código en main.lua está mal copiado.")
    warn("[BYCXY MODI] Error de sintaxis: " .. tostring(err))
    return
end

local ok2, err2 = pcall(fn)
if not ok2 then
    notify("❌ ERROR DE EJECUCIÓN", "El menú falló al abrirse.")
    warn("[BYCXY MODI] Error en ejecución: " .. tostring(err2))
else
    notify("✅ ÉXITO", "El menú se ha abierto.")
end
