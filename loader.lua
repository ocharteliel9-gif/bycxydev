-- ============================================================
-- BYCXY MODI V3 — loader.lua (CONFIGURACIÓN CORREGIDA)
-- ============================================================

local USER   = "ocharteliel9-gif"
local REPO   = "bycxydev"
local BRANCH = "main"

local url = string.format(
    "https://raw.githubusercontent.com/%s/%s/%s/main.lua",
    USER, REPO, BRANCH
)

print("[BYCXY MODI] Descargando desde: " .. url)

local ok, code = pcall(function()
    return game:HttpGet(url)
end)

if not ok or type(code) ~= "string" or #code < 100 then
    warn("[BYCXY MODI] No se pudo descargar main.lua: " .. tostring(code))
    return
end

local fn, err = loadstring(code)
if not fn then
    warn("[BYCXY MODI] Error de sintaxis en main.lua: " .. tostring(err))
    return
end

local ok2, err2 = pcall(fn)
if not ok2 then
    warn("[BYCXY MODI] Error en ejecución: " .. tostring(err2))
end
