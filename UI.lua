local UI = {}

function UI.Load(ESP, onClose)
    local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
    local Settings = ESP.Settings

    local Window = Fluent:CreateWindow({
        Title = "Role ESP",
        SubTitle = "Assassin / Xerife / Innocent",
        TabWidth = 160,
        Size = UDim2.fromOffset(580, 460),
        Acrylic = false,
        Theme = "Dark",
        MinimizeKey = Enum.KeyCode.RightControl
    })

    local Tabs = {
        ESP = Window:AddTab({ Title = "ESP", Icon = "eye" }),
        Colors = Window:AddTab({ Title = "Cores", Icon = "palette" }),
        Misc = Window:AddTab({ Title = "Config", Icon = "settings" })
    }

    -- ESP
    local EnableToggle = Tabs.ESP:AddToggle("ESPEnabled", {
        Title = "Ativar ESP",
        Default = Settings.Enabled
    })

    EnableToggle:OnChanged(function(value)
        ESP:SetEnabled(value)
    end)

    local InnocentToggle = Tabs.ESP:AddToggle("ShowInnocent", {
        Title = "Mostrar Innocents",
        Default = Settings.ShowInnocent
    })

    InnocentToggle:OnChanged(function(value)
        Settings.ShowInnocent = value
        ESP:Refresh()
    end)

    Tabs.ESP:AddKeybind("ToggleKey", {
        Title = "Tecla de ligar/desligar",
        Mode = "Toggle",
        Default = "K",
        Callback = function()
            EnableToggle:SetValue(not EnableToggle.Value)
        end
    })

    local FillSlider = Tabs.ESP:AddSlider("FillTransparency", {
        Title = "Transparência do preenchimento",
        Default = Settings.FillTransparency,
        Min = 0,
        Max = 1,
        Rounding = 2
    })

    FillSlider:OnChanged(function(value)
        Settings.FillTransparency = value
        ESP:Refresh()
    end)

    local OutlineSlider = Tabs.ESP:AddSlider("OutlineTransparency", {
        Title = "Transparência do contorno",
        Default = Settings.OutlineTransparency,
        Min = 0,
        Max = 1,
        Rounding = 2
    })

    OutlineSlider:OnChanged(function(value)
        Settings.OutlineTransparency = value
        ESP:Refresh()
    end)

    -- Cores
    local function addColor(id, title, default, onChange)
        local picker = Tabs.Colors:AddColorpicker(id, {
            Title = title,
            Default = default
        })

        picker:OnChanged(function()
            onChange(picker.Value)
            ESP:Refresh()
        end)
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
    Tabs.Misc:AddParagraph({
        Title = "Dica",
        Content = "Aperte RightControl para minimizar a janela."
    })

    Tabs.Misc:AddButton({
        Title = "Fechar e remover tudo",
        Description = "Apaga a UI, o loop e todos os highlights",
        Callback = function()
            if onClose then
                onClose()
            end
        end
    })

    Window:SelectTab(1)

    Fluent:Notify({
        Title = "Role ESP",
        Content = "Carregado com sucesso.",
        Duration = 4
    })

    return {
        Destroy = function()
            pcall(function()
                Fluent:Destroy()
            end)
        end
    }
end

return UI
