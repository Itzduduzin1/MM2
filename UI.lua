local BASE = "https://raw.githubusercontent.com/Itzduduzin1/MM2/main/"

local UI = {}

local function fetchModule(name)
    local ok, src = pcall(game.HttpGet, game, BASE .. name .. ".lua?t=" .. os.time())

    if not ok then
        warn("[RoleESP] falha ao baixar " .. name .. ": " .. tostring(src))
        return nil
    end

    local fn, err = loadstring(src)

    if not fn then
        warn("[RoleESP] erro de sintaxe/404 em " .. name .. ": " .. tostring(err))
        return nil
    end

    local ok2, result = pcall(fn)

    if not ok2 then
        warn("[RoleESP] erro ao executar " .. name .. ": " .. tostring(result))
        return nil
    end

    return result
end

function UI.Load(ESP, onClose)
    local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
    local Settings = ESP.Settings

    -- módulo do GunDrop (se falhar, o resto da UI continua funcionando)
    local GunGrab = fetchModule("GunGrab")

    if GunGrab then
        GunGrab:Init()
    end

    -- sem ToggleUIKeybind: o Rayfield usa o padrão (K) pra esconder a janela
    local Window = Rayfield:CreateWindow({
        Name = "Role ESP",
        LoadingTitle = "Role ESP",
        LoadingSubtitle = "Assassin / Xerife / Innocent",
        ConfigurationSaving = { Enabled = false },
        DisableRayfieldPrompts = true,
        KeySystem = false
    })

    local ESPTab = Window:CreateTab("ESP", 4483362458)
    local ColorsTab = Window:CreateTab("Cores", 4483362458)
    local GunTab = Window:CreateTab("Gun", 4483362458)
    local ConfigTab = Window:CreateTab("Config", 4483362458)

    -- ESP
    ESPTab:CreateSection("Geral")

    local EnableToggle
    EnableToggle = ESPTab:CreateToggle({
        Name = "Ativar ESP",
        CurrentValue = Settings.Enabled,
        Flag = "ESPEnabled",
        Callback = function(value)
            ESP:SetEnabled(value)
        end
    })

    ESPTab:CreateKeybind({
        Name = "Tecla de ligar/desligar",
        CurrentKeybind = "J",
        HoldToInteract = false,
        Flag = "ToggleKey",
        Callback = function()
            EnableToggle:Set(not Settings.Enabled)
        end
    })

    ESPTab:CreateToggle({
        Name = "Mostrar Innocents",
        CurrentValue = Settings.ShowInnocent,
        Flag = "ShowInnocent",
        Callback = function(value)
            Settings.ShowInnocent = value
            ESP:Refresh()
        end
    })

    ESPTab:CreateToggle({
        Name = "Mostrar nomes",
        CurrentValue = Settings.ShowNames,
        Flag = "ShowNames",
        Callback = function(value)
            Settings.ShowNames = value
            ESP:Refresh()
        end
    })

    ESPTab:CreateToggle({
        Name = "Mostrar role embaixo do nome",
        CurrentValue = Settings.ShowRole,
        Flag = "ShowRole",
        Callback = function(value)
            Settings.ShowRole = value
            ESP:Refresh()
        end
    })

    ESPTab:CreateToggle({
        Name = "Usar Display Name",
        CurrentValue = Settings.UseDisplayName,
        Flag = "UseDisplayName",
        Callback = function(value)
            Settings.UseDisplayName = value
            ESP:Refresh()
        end
    })

    ESPTab:CreateSection("Aparência")

    ESPTab:CreateSlider({
        Name = "Transparência do preenchimento",
        Range = { 0, 1 },
        Increment = 0.05,
        CurrentValue = Settings.FillTransparency,
        Flag = "FillTransparency",
        Callback = function(value)
            Settings.FillTransparency = value
            ESP:Refresh()
        end
    })

    ESPTab:CreateSlider({
        Name = "Transparência do contorno",
        Range = { 0, 1 },
        Increment = 0.05,
        CurrentValue = Settings.OutlineTransparency,
        Flag = "OutlineTransparency",
        Callback = function(value)
            Settings.OutlineTransparency = value
            ESP:Refresh()
        end
    })

    -- Cores
    ColorsTab:CreateSection("Cores dos roles")

    local function addColor(flag, name, default, onChange)
        ColorsTab:CreateColorPicker({
            Name = name,
            Color = default,
            Flag = flag,
            Callback = function(color)
                onChange(color)
                ESP:Refresh()
            end
        })
    end

    addColor("ColorAssassin", "Assassin", Settings.Colors.Assassin, function(c)
        Settings.Colors.Assassin = c
    end)

    addColor("ColorXerife", "Xerife", Settings.Colors.Xerife, function(c)
        Settings.Colors.Xerife = c
    end)

    addColor("ColorInnocent", "Innocent", Settings.Colors.Innocent, function(c)
        Settings.Colors.Innocent = c
    end)

    addColor("ColorOutline", "Contorno", Settings.OutlineColor, function(c)
        Settings.OutlineColor = c
    end)

    -- Gun
    GunTab:CreateSection("GunDrop")

    if GunGrab then
        local GS = GunGrab.Settings

        local GunToggle
        GunToggle = GunTab:CreateToggle({
            Name = "Pegar GunDrop automaticamente",
            CurrentValue = GS.Enabled,
            Flag = "GunGrabEnabled",
            Callback = function(value)
                GunGrab:SetEnabled(value)
            end
        })

        GunTab:CreateKeybind({
            Name = "Tecla de ligar/desligar",
            CurrentKeybind = "H",
            HoldToInteract = false,
            Flag = "GunGrabKey",
            Callback = function()
                GunToggle:Set(not GS.Enabled)
            end
        })

        GunTab:CreateSlider({
            Name = "Tempo máximo esperando pegar (s)",
            Range = { 0.5, 5 },
            Increment = 0.25,
            CurrentValue = GS.PickupTimeout,
            Flag = "GunPickupTimeout",
            Callback = function(value)
                GS.PickupTimeout = value
            end
        })

        GunTab:CreateSlider({
            Name = "Espera antes de voltar (s)",
            Range = { 0, 1 },
            Increment = 0.05,
            CurrentValue = GS.ReturnDelay,
            Flag = "GunReturnDelay",
            Callback = function(value)
                GS.ReturnDelay = value
            end
        })
    else
        GunTab:CreateLabel("GunGrab.lua não carregou, veja o console (F9).")
    end

    -- Config
    ConfigTab:CreateSection("Script")

    ConfigTab:CreateLabel("K minimiza a janela. J: ESP. H: GunDrop.")

    ConfigTab:CreateButton({
        Name = "Fechar e remover tudo",
        Callback = function()
            if onClose then
                onClose()
            end
        end
    })

    Rayfield:Notify({
        Title = "Role ESP",
        Content = "Carregado com sucesso.",
        Duration = 4
    })

    return {
        Destroy = function()
            if GunGrab then
                pcall(function()
                    GunGrab:Destroy()
                end)
            end

            pcall(function()
                Rayfield:Destroy()
            end)
        end
    }
end

return UI
