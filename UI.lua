local UI = {}

function UI.Load(ESP, onClose)
    local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
    local Settings = ESP.Settings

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

    -- Config
    ConfigTab:CreateSection("Script")

    ConfigTab:CreateLabel("K minimiza a janela. J liga/desliga o ESP.")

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
            pcall(function()
                Rayfield:Destroy()
            end)
        end
    }
end

return UI
