local BASE = "https://raw.githubusercontent.com/Itzduduzin1/MM2/main/"

local env = (getgenv and getgenv()) or _G
local ENV_KEY = "__RoleESP"

-- remove a instância antiga (UI + loop + highlights)
if env[ENV_KEY] then
    pcall(env[ENV_KEY])
    env[ENV_KEY] = nil
end

local function load(name)
    return loadstring(game:HttpGet(BASE .. name .. ".lua"))()
end

local ESP = load("ESP")
local UI = load("UI")

local ui

local function destroy()
    if ui then
        ui.Destroy()
    end

    ESP:Destroy()
    env[ENV_KEY] = nil
end

env[ENV_KEY] = destroy

ESP:Init()
ui = UI.Load(ESP, destroy)
