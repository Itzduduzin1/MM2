local UI = {}

local GEN2_URL = "https://sirius.menu/gen2"

-- no dropdown de seleção única, o valor pode vir como texto ou como tabela
local function firstValue(value)
    if type(value) == "table" then
        return value[1]
    end

    return value
end

function UI.Load(ESP, GunGrab, onClose, Extra)
    -- compatível com um main.lua antigo, que passava (ESP, onClose)
    if type(GunGrab) ~= "table" then
        onClose = onClose or GunGrab
        GunGrab = nil
    end

    Extra = Extra or {}

    local Rayfield = loadstring(game:HttpGet(GEN2_URL))()
    local Settings = ESP.Settings

    local Window = Rayfield:CreateWindow({
        name = "Role ESP",
        subtitle = "Assassin / Xerife / Innocent",
        sidebarLayout = true,
        theme = "Amethyst",
        -- auto save e auto load: salva a cada mudança e carrega ao abrir
        configuration = {
            autoSave = true,
            autoLoad = true,
            fileName = "RoleESP"
        }
    })

    local ESPTab = Window:CreateTab({ name = "ESP" })
    local ColorsTab = Window:CreateTab({ name = "Cores" })
    local GunTab = Window:CreateTab({ name = "Gun" })

    ---------------------------------------------------------------------
    -- ESP
    ---------------------------------------------------------------------
    ESPTab:CreateSection({ name = "Geral" })

    local EnableToggle = ESPTab:CreateToggle({
        name = "Ativar ESP",
        flag = "ESPEnabled",
        value = Settings.Enabled,
        callback = function(value)
            ESP:SetEnabled(value)
        end
    })

    ESPTab:CreateKeybind({
        name = "Tecla de ligar/desligar",
        flag = "ESPKey",
        value = Enum.KeyCode.J,
        callback = function()
            local newValue = not Settings.Enabled

            ESP:SetEnabled(newValue)
            EnableToggle:Set(newValue)
        end
    })

    ESPTab:CreateToggle({
        name = "Mostrar Innocents",
        flag = "ShowInnocent",
        value = Settings.ShowInnocent,
        callback = function(value)
            Settings.ShowInnocent = value
            ESP:Refresh()
        end
    })

    ESPTab:CreateToggle({
        name = "Mostrar nomes",
        flag = "ShowNames",
        value = Settings.ShowNames,
        callback = function(value)
            Settings.ShowNames = value
            ESP:Refresh()
        end
    })

    ESPTab:CreateToggle({
        name = "Mostrar role embaixo do nome",
        flag = "ShowRole",
        value = Settings.ShowRole,
        callback = function(value)
            Settings.ShowRole = value
            ESP:Refresh()
        end
    })

    ESPTab:CreateToggle({
        name = "Usar Display Name",
        flag = "UseDisplayName",
        value = Settings.UseDisplayName,
        callback = function(value)
            Settings.UseDisplayName = value
            ESP:Refresh()
        end
    })

    ESPTab:CreateSection({ name = "Aparência" })

    ESPTab:CreateSlider({
        name = "Transparência do preenchimento",
        flag = "FillTransparency",
        range = { 0, 1 },
        increment = 0.05,
        value = Settings.FillTransparency,
        callback = function(value)
            Settings.FillTransparency = value
            ESP:Refresh()
        end
    })

    ESPTab:CreateSlider({
        name = "Transparência do contorno",
        flag = "OutlineTransparency",
        range = { 0, 1 },
        increment = 0.05,
        value = Settings.OutlineTransparency,
        callback = function(value)
            Settings.OutlineTransparency = value
            ESP:Refresh()
        end
    })

    ---------------------------------------------------------------------
    -- Cores
    ---------------------------------------------------------------------
    ColorsTab:CreateSection({ name = "Cores dos roles" })

    local function addColor(flag, name, default, onChange)
        ColorsTab:CreateColorPicker({
            name = name,
            flag = flag,
            color = default,
            callback = function(color)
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
    GunTab:CreateSection({ name = "GunDrop" })

    if GunGrab then
        local GS = GunGrab.Settings

        local GunToggle = GunTab:CreateToggle({
            name = "Pegar GunDrop automaticamente",
            flag = "GunGrabEnabled",
            value = GS.Enabled,
            callback = function(value)
                GunGrab:SetEnabled(value)
            end
        })

        GunTab:CreateKeybind({
            name = "Tecla de ligar/desligar",
            flag = "GunGrabKey",
            value = Enum.KeyCode.H,
            callback = function()
                local newValue = not GS.Enabled

                GunGrab:SetEnabled(newValue)
                GunToggle:Set(newValue)
            end
        })

        GunTab:CreateSlider({
            name = "Tempo máximo esperando pegar",
            flag = "GunPickupTimeout",
            range = { 0.5, 5 },
            increment = 0.25,
            suffix = "s",
            value = GS.PickupTimeout,
            callback = function(value)
                GS.PickupTimeout = value
            end
        })

        GunTab:CreateSlider({
            name = "Espera antes de voltar",
            flag = "GunReturnDelay",
            range = { 0, 1 },
            increment = 0.05,
            suffix = "s",
            value = GS.ReturnDelay,
            callback = function(value)
                GS.ReturnDelay = value
            end
        })
    else
        GunTab:CreateText({
            name = "GunGrab",
            text = "GunGrab.lua não carregou, veja o console (F9)."
        })
    end

    ---------------------------------------------------------------------
    -- Aimbot
    ---------------------------------------------------------------------
    if Extra.Aimbot then
        local AimTab = Window:CreateTab({ name = "Aimbot" })
        local AS = Extra.Aimbot.Settings

        AimTab:CreateSection({ name = "Mira" })

        AimTab:CreateToggle({
            name = "Ativar Aimbot",
            flag = "AimEnabled",
            value = AS.Enabled,
            callback = function(value)
                Extra.Aimbot:SetEnabled(value)
            end
        })

        AimTab:CreateKeybind({
            name = "Tecla (um clique liga/desliga a mira)",
            flag = "AimKey",
            value = Enum.KeyCode.E,
            callback = function()
                Extra.Aimbot:Toggle()
            end
        })

        AimTab:CreateSlider({
            name = "Intensidade",
            flag = "AimIntensity",
            range = { 0, 100 },
            increment = 5,
            suffix = "%",
            value = AS.Intensity * 100,
            callback = function(value)
                AS.Intensity = value / 100
            end
        })

        AimTab:CreateSlider({
            name = "FOV",
            flag = "AimFOV",
            range = { 50, 800 },
            increment = 10,
            value = AS.FOV,
            callback = function(value)
                AS.FOV = value
            end
        })

        local partNames = {}

        for label in pairs(Extra.Aimbot.Parts) do
            table.insert(partNames, label)
        end

        table.sort(partNames)

        AimTab:CreateDropdown({
            name = "Alvo corporal",
            flag = "AimPart",
            options = partNames,
            value = "Cabeça",
            callback = function(value)
                Extra.Aimbot:SetTargetPart(firstValue(value))
            end
        })

        AimTab:CreateDropdown({
            name = "Filtro",
            flag = "AimFilter",
            options = { "Todos", "Equipe Inimiga", "Equipe Específica", "Jogador Específico" },
            value = "Todos",
            callback = function(value)
                AS.FilterMode = firstValue(value)
            end
        })

        AimTab:CreateInput({
            name = "Nome do jogador ou da equipe",
            flag = "AimSpecificName",
            placeholder = "usado nos filtros específicos",
            value = "",
            callback = function(text)
                AS.SpecificName = text
            end
        })

        AimTab:CreateDropdown({
            name = "Modo de visão",
            flag = "AimView",
            options = { "1ª Pessoa", "3ª Pessoa" },
            value = "3ª Pessoa",
            callback = function(value)
                AS.ViewMode = firstValue(value)
            end
        })
    end

    ---------------------------------------------------------------------
    -- Chat
    ---------------------------------------------------------------------
    if Extra.ChatLog then
        local ChatTab = Window:CreateTab({ name = "Chat" })

        ChatTab:CreateSection({ name = "Histórico de mensagens" })

        -- o console rola sozinho e guarda só as últimas mensagens
        local chatConsole = ChatTab:CreateConsole({
            name = "Chat",
            text = table.concat(Extra.ChatLog.Messages, "\n"),
            height = 320,
            follow = true,
            maxLines = 100,
            forgetState = true
        })

        Extra.ChatLog.Settings.OnMessage = function(text)
            pcall(function()
                chatConsole:Append(text)
            end)
        end
    end

    ---------------------------------------------------------------------
    -- Config
    ---------------------------------------------------------------------
    local ConfigTab = Window:CreateTab({ name = "Config" })

    ConfigTab:CreateSection({ name = "Script" })

    ConfigTab:CreateText({
        name = "Atalhos",
        text = "K esconde a janela (dá pra trocar na engrenagem). J: ESP. H: GunDrop. E: Aimbot. As configurações são salvas e carregadas sozinhas."
    })

    ConfigTab:CreateButton({
        name = "Fechar e remover tudo",
        callback = function()
            if onClose then
                onClose()
            end
        end
    })

    pcall(function()
        Window:Notify({
            title = "Role ESP",
            content = "Carregado com sucesso.",
            duration = 4
        })
    end)

    return {
        Destroy = function()
            pcall(function()
                Window:Unload()
            end)
        end
    }
end

return UI
