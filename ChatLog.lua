local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer

local ChatLog = {}

ChatLog.Settings = {
    MaxMessages = 100,
    OnMessage = nil -- function(text, player), a UI usa pra mostrar
}

ChatLog.Messages = {}

local connections = {}
local running = false

function ChatLog:Add(player, message)
    local tag = (player == LocalPlayer and "[EU]")
        or (player.Team == LocalPlayer.Team and "[AMIGO]")
        or "[INIMIGO]"

    local text = tag .. " " .. player.Name .. ": " .. message

    table.insert(self.Messages, text)

    if #self.Messages > self.Settings.MaxMessages then
        table.remove(self.Messages, 1)
    end

    if self.Settings.OnMessage then
        self.Settings.OnMessage(text, player)
    end
end

function ChatLog:Hook(player)
    table.insert(connections, player.Chatted:Connect(function(message)
        self:Add(player, message)
    end))
end

function ChatLog:Init()
    if running then
        return
    end

    running = true

    for _, player in ipairs(Players:GetPlayers()) do
        self:Hook(player)
    end

    table.insert(connections, Players.PlayerAdded:Connect(function(player)
        self:Hook(player)
    end))
end

function ChatLog:Destroy()
    running = false
    self.Settings.OnMessage = nil

    for _, connection in ipairs(connections) do
        connection:Disconnect()
    end

    table.clear(connections)
    table.clear(self.Messages)
end

return ChatLog
