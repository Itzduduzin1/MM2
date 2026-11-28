local UI = {}

function UI.Load(ESP, GunGrab, onClose, Extra)
    -- compatível com um main.lua antigo, que passava (ESP, onClose)
    if type(GunGrab) ~= "table" then
        onClose = onClose or GunGrab
        GunGrab = nil
    end

    Extra = Extra or {}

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
    local GunTab = Window:CreateTab("Gun", 4483362458)

    ---------------------------------------------------------------------
    -- ESP
    ---------------------------------------------------------------------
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

    ---------------------------------------------------------------------
    -- Cores
    ---------------------------------------------------------------------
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

    ---------------------------------------------------------------------
    -- Gun
    ---------------------------------------------------------------------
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

    ---------------------------------------------------------------------
    -- Aimbot
    ---------------------------------------------------------------------
    if Extra.Aimbot then
        local AimTab = Window:CreateTab("Aimbot", 4483362458)
        local AS = Extra.Aimbot.Settings

        AimTab:CreateSection("Mira")

        AimTab:CreateToggle({
            Name = "Ativar Aimbot",
            CurrentValue = AS.Enabled,
            Flag = "AimEnabled",
            Callback = function(value)
                Extra.Aimbot:SetEnabled(value)
            end
        })

        AimTab:CreateKeybind({
            Name = "Tecla (um clique liga/desliga a mira)",
            CurrentKeybind = "E",
            HoldToInteract = false,
            Flag = "AimKey",
            Callback = function()
                AS.Active = AS.Enabled and not AS.Active
            end
        })

        AimTab:CreateSlider({
            Name = "Intensidade (%)",
            Range = { 0, 100 },
            Increment = 5,
            CurrentValue = AS.Intensity * 100,
            Flag = "AimIntensity",
            Callback = function(value)
                AS.Intensity = value / 100
            end
        })

        AimTab:CreateSlider({
            Name = "FOV",
            Range = { 50, 800 },
            Increment = 10,
            CurrentValue = AS.FOV,
            Flag = "AimFOV",
            Callback = function(value)
                AS.FOV = value
            end
        })

        local partNames = {}

        for label in pairs(Extra.Aimbot.Parts) do
            table.insert(partNames, label)
        end

        table.sort(partNames)

        AimTab:CreateDropdown({
            Name = "Alvo corporal",
            Options = partNames,
            CurrentOption = { "Cabeça" },
            MultipleOptions = false,
            Flag = "AimPart",
            Callback = function(option)
                Extra.Aimbot:SetTargetPart(option[1])
            end
        })

        AimTab:CreateDropdown({
            Name = "Filtro",
            Options = { "Todos", "Equipe Inimiga", "Equipe Específica", "Jogador Específico" },
            CurrentOption = { "Todos" },
            MultipleOptions = false,
            Flag = "AimFilter",
            Callback = function(option)
                AS.FilterMode = option[1]
            end
        })

        AimTab:CreateInput({
            Name = "Nome do jogador ou da equipe",
            PlaceholderText = "usado nos filtros específicos",
            RemoveTextAfterFocusLost = false,
            Callback = function(text)
                AS.SpecificName = text
            end
        })

        AimTab:CreateDropdown({
            Name = "Modo de visão",
            Options = { "1ª Pessoa", "3ª Pessoa" },
            CurrentOption = { "3ª Pessoa" },
            MultipleOptions = false,
            Flag = "AimView",
            Callback = function(option)
                AS.ViewMode = option[1]
            end
        })
    end

    ---------------------------------------------------------------------
    -- Parkour (TAS)
    ---------------------------------------------------------------------
    if Extra.TAS then
        local TasTab = Window:CreateTab("Parkour", 4483362458)
        local TS = Extra.TAS.Settings

        TasTab:CreateSection("Fila de TAS")

        local statusLabel = TasTab:CreateLabel("Status: selecione os arquivos")

        TS.OnStatus = function(text)
            pcall(function()
                statusLabel:Set("Status: " .. text)
            end)
        end

        local fileDropdown = TasTab:CreateDropdown({
            Name = "Arquivos .tas",
            Options = Extra.TAS:ListFiles(),
            CurrentOption = {},
            MultipleOptions = true,
            Flag = "TasFiles",
            Callback = function(options)
                Extra.TAS:SetSelected(options)
            end
        })

        TasTab:CreateButton({
            Name = "Atualizar lista",
            Callback = function()
                fileDropdown:Refresh(Extra.TAS:ListFiles())
            end
        })

        TasTab:CreateButton({
            Name = "Preparar e iniciar TAS",
            Callback = function()
                Extra.TAS:Play()
            end
        })

        TasTab:CreateButton({
            Name = "Parar / limpar",
            Callback = function()
                Extra.TAS:Stop()
            end
        })
    end

    ---------------------------------------------------------------------
    -- Chat
    ---------------------------------------------------------------------
    if Extra.ChatLog then
        local ChatTab = Window:CreateTab("Chat", 4483362458)

        ChatTab:CreateSection("Histórico de mensagens")

        for _, text in ipairs(Extra.ChatLog.Messages) do
            ChatTab:CreateLabel(text)
        end

        Extra.ChatLog.Settings.OnMessage = function(text)
            ChatTab:CreateLabel(text)
        end
    end

    ---------------------------------------------------------------------
    -- Config
    ---------------------------------------------------------------------
    local ConfigTab = Window:CreateTab("Config", 4483362458)

    ConfigTab:CreateSection("Script")

    ConfigTab:CreateLabel("K minimiza a janela. J: ESP. H: GunDrop. E: Aimbot.")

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
