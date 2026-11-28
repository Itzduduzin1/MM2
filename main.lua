local BASE = "https://raw.githubusercontent.com/Itzduduzin1/MM2/main/"

local env = (getgenv and getgenv()) or _G
local ENV_KEY = "__RoleESP"

-- remove a instância antiga (UI + módulos + loops)
if env[ENV_KEY] then
    pcall(env[ENV_KEY])
    env[ENV_KEY] = nil
end

local function fetch(name)
    -- ?t= evita o cache do GitHub raw
    local url = BASE .. name .. ".lua?t=" .. os.time()

    local ok, src = pcall(game.HttpGet, game, url)
    if not ok then
        warn("[RoleESP] falha ao baixar " .. name .. ": " .. tostring(src))
        return nil
    end

    local fn, err = loadstring(src)
    if not fn then
        warn("[RoleESP] erro de sintaxe/404 em " .. name .. ": " .. tostring(err))
        warn("[RoleESP] início do conteúdo: " .. tostring(src):sub(1, 80))
        return nil
    end

    local ok2, result = pcall(fn)
    if not ok2 then
        warn("[RoleESP] erro ao executar " .. name .. ": " .. tostring(result))
        return nil
    end

    return result
end

local ESP = fetch("ESP")
local UI = fetch("UI")

if not ESP or not UI then
    return warn("[RoleESP] abortado, veja os avisos acima")
end

-- módulos opcionais: se algum falhar, o resto continua funcionando
local GunGrab = fetch("GunGrab")
local Extra = {
    Aimbot = fetch("Aimbot"),
    TAS = fetch("TAS"),
    ChatLog = fetch("ChatLog")
}

local ui

local function destroy()
    if ui then
        pcall(ui.Destroy)
    end

    pcall(function()
        ESP:Destroy()
    end)

    if GunGrab then
        pcall(function()
            GunGrab:Destroy()
        end)
    end

    for _, module in pairs(Extra) do
        pcall(function()
            module:Destroy()
        end)
    end

    env[ENV_KEY] = nil
end

env[ENV_KEY] = destroy

ESP:Init()

if GunGrab then
    GunGrab:Init()
end

for _, module in pairs(Extra) do
    module:Init()
end

local ok, result = pcall(UI.Load, ESP, GunGrab, destroy, Extra)
if not ok then
    warn("[RoleESP] erro na UI: " .. tostring(result))
else
    ui = result
    print("[RoleESP] UI carregada")
end
