local UI = {}

local REPO = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/"

function UI.Load(ESP, onClose)
    local Library = loadstring(game:HttpGet(REPO .. "Library.lua"))()
    local Settings = ESP.Settings

    Library.ToggleKeybind = Enum.KeyCode.RightControl

    local Window = Library:CreateWindow({
        Title = "Role ESP",
        Footer = "Assassin / Xerife / Innocent",
        Center = true,
        AutoShow = true
    })

    local Tabs = {
        ESP = Window:AddTab("ESP", "eye"),
        Colors = Window:AddTab("Cores", "palette"),
        Config = Window:AddTab("Config", "settings")
    }

    -- ESP
    local General = Tabs.ESP:AddLeftGroupbox("Geral")

    local EnableToggle = General:AddToggle("ESPEnabled", {
        Text = "Ativar ESP",
        Default = Settings.Enabled,
        Callback = function(value)
            ESP:SetEnabled(value)
        end
    })

    -- a tecla K liga/desliga o toggle acima
    EnableToggle:AddKeyPicker("ToggleKey", {
        Default = "K",
        Mode = "Toggle",
        Text = "Ligar/desligar ESP",
        NoUI = false
    })

    General:AddToggle("ShowInnocent", {
        Text = "Mostrar Innocents",
        Default = Settings.ShowInnocent,
        Callback = function(value)
            Settings.ShowInnocent = value
            ESP:Refresh()
        end
    })

    local Look = Tabs.ESP:AddRightGroupbox("Aparência")

    Look:AddSlider("FillTransparency", {
        Text = "Transparência do preenchimento",
        Default = Settings.FillTransparency,
        Min = 0,
        Max = 1,
        Rounding = 2,
        Callback = function(value)
            Settings.FillTransparency = value
            ESP:Refresh()
        end
    })

    Look:AddSlider("OutlineTransparency", {
        Text = "Transparência do contorno",
        Default = Settings.OutlineTransparency,
        Min = 0,
        Max = 1,
        Rounding = 2,
        Callback = function(value)
            Settings.OutlineTransparency = value
            ESP:Refresh()
        end
    })

    -- Cores
    local ColorBox = Tabs.Colors:AddLeftGroupbox("Cores dos roles")

    local function addColor(id, text, default, onChange)
        ColorBox:AddLabel(text):AddColorPicker(id, {
            Default = default,
            Title = text,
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
    local Misc = Tabs.Config:AddLeftGroupbox("Script")

    Misc:AddLabel("RightControl minimiza a janela.")

    Misc:AddButton({
        Text = "Fechar e remover tudo",
        Func = function()
            if onClose then
                onClose()
            end
        end
    })

    Library:Notify({
        Title = "Role ESP",
        Description = "Carregado com sucesso.",
        Time = 4
    })

    return {
        Destroy = function()
            pcall(function()
                Library:Unload()
            end)
        end
    }
end

return UI
