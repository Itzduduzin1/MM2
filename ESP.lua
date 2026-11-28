local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local ESP = {}

local HIGHLIGHT_NAME = "RoleHighlight"

ESP.Teams = {
    Assassin = { Tool = "Knife" },
    Xerife = { Tool = "Gun" },
    Innocent = {}
}

ESP.Settings = {
    Enabled = true,
    ShowInnocent = true,
    FillTransparency = 0.5,
    OutlineTransparency = 0,
    OutlineColor = Color3.fromRGB(255, 255, 255),
    Colors = {
        Assassin = Color3.fromRGB(255, 60, 60),
        Xerife = Color3.fromRGB(60, 140, 255),
        Innocent = Color3.fromRGB(60, 255, 120)
    }
}

local running = false
local connections = {}

local function removeHighlight(char)
    local highlight = char and char:FindFirstChild(HIGHLIGHT_NAME)

    if highlight then
        highlight:Destroy()
    end
end

local function hasTool(player, toolName)
    local backpack = player:FindFirstChild("Backpack")

    if backpack and backpack:FindFirstChild(toolName) then
        return true
    end

    local char = player.Character

    return char ~= nil and char:FindFirstChild(toolName) ~= nil
end

function ESP:GetRole(player)
    if hasTool(player, self.Teams.Assassin.Tool) then
        return "Assassin"
    elseif hasTool(player, self.Teams.Xerife.Tool) then
        return "Xerife"
    end

    return "Innocent"
end

function ESP:Apply(player)
    if player == LocalPlayer then
        return
    end

    local settings = self.Settings
    local char = player.Character
    local humanoid = char and char:FindFirstChildOfClass("Humanoid")

    if not settings.Enabled or not humanoid or humanoid.Health <= 0 then
        removeHighlight(char)
        return
    end

    local role = self:GetRole(player)

    if role == "Innocent" and not settings.ShowInnocent then
        removeHighlight(char)
        return
    end

    local highlight = char:FindFirstChild(HIGHLIGHT_NAME)

    if not highlight then
        highlight = Instance.new("Highlight")
        highlight.Name = HIGHLIGHT_NAME
        highlight.Adornee = char
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.Parent = char
    end

    highlight.FillColor = settings.Colors[role]
    highlight.OutlineColor = settings.OutlineColor
    highlight.FillTransparency = settings.FillTransparency
    highlight.OutlineTransparency = settings.OutlineTransparency
end

function ESP:Refresh()
    for _, player in ipairs(Players:GetPlayers()) do
        self:Apply(player)
    end
end

function ESP:Clear()
    for _, player in ipairs(Players:GetPlayers()) do
        removeHighlight(player.Character)
    end
end

function ESP:SetEnabled(value)
    self.Settings.Enabled = value == true

    if self.Settings.Enabled then
        self:Refresh()
    else
        self:Clear()
    end
end

function ESP:Init()
    if running then
        return
    end

    running = true

    table.insert(connections, Players.PlayerRemoving:Connect(function(player)
        removeHighlight(player.Character)
    end))

    task.spawn(function()
        while running do
            task.wait(0.5)

            if self.Settings.Enabled then
                self:Refresh()
            end
        end
    end)
end

function ESP:Destroy()
    running = false
    self.Settings.Enabled = false

    for _, connection in ipairs(connections) do
        connection:Disconnect()
    end

    table.clear(connections)
    self:Clear()
end

return ESP
