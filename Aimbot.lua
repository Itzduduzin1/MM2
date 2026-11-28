local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

local Aimbot = {}

Aimbot.Parts = {
    ["Todos"] = "Todos",
    ["Varar Escudo"] = "SmartPierce",
    ["Cabeça"] = "Head",
    ["Torso"] = "Torso",
    ["Braço Dir."] = "Right Arm",
    ["Braço Esq."] = "Left Arm",
    ["Perna Dir."] = "Right Leg",
    ["Perna Esq."] = "Left Leg"
}

Aimbot.Settings = {
    Enabled = false,
    Active = false,                          -- alterna ao apertar a tecla
    Key = Enum.UserInputType.MouseButton2,   -- KeyCode ou UserInputType
    FOV = 300,
    Intensity = 0.8,                         -- 0 a 1
    TargetPart = "Head",
    ViewMode = "3ª Pessoa",                  -- "1ª Pessoa" ou "3ª Pessoa"
    FilterMode = "Todos",                    -- Todos / Equipe Inimiga / Equipe Específica / Jogador Específico
    SpecificName = "Todos"
}

local running = false
local connections = {}

local function isVisible(settings, part, char)
    -- só "Varar Escudo" respeita paredes
    if settings.TargetPart ~= "SmartPierce" then
        return true
    end

    local camera = workspace.CurrentCamera
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = {
        LocalPlayer.Character,
        camera,
        char:FindFirstChild("Shield"),
        char:FindFirstChild("Escudo")
    }
    params.FilterType = Enum.RaycastFilterType.Exclude

    local result = workspace:Raycast(camera.CFrame.Position, part.Position - camera.CFrame.Position, params)

    return result == nil or result.Instance:IsDescendantOf(char)
end

local function passesFilter(settings, player)
    local mode = settings.FilterMode

    if mode == "Equipe Inimiga" and player.Team == LocalPlayer.Team then
        return false
    end

    if mode == "Equipe Específica" and (not player.Team or player.Team.Name ~= settings.SpecificName) then
        return false
    end

    if mode == "Jogador Específico" and player.Name ~= settings.SpecificName then
        return false
    end

    return true
end

local function pickPart(settings, char)
    if settings.TargetPart == "SmartPierce" then
        for _, name in ipairs({ "Right Arm", "Left Arm", "Right Leg", "Left Leg" }) do
            local part = char:FindFirstChild(name)

            if part and isVisible(settings, part, char) then
                return part
            end
        end

        return nil
    end

    local part = char:FindFirstChild(settings.TargetPart == "Todos" and "Head" or settings.TargetPart)

    if part and isVisible(settings, part, char) then
        return part
    end

    return nil
end

function Aimbot:Step()
    local settings = self.Settings

    if not (settings.Enabled and settings.Active) then
        return
    end

    local camera = workspace.CurrentCamera
    local mouse = UserInputService:GetMouseLocation()
    local bestPart, bestScreen
    local bestDist = settings.FOV

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and passesFilter(settings, player) then
            local part = pickPart(settings, player.Character)

            if part then
                local pos, onScreen = camera:WorldToViewportPoint(part.Position)

                if onScreen then
                    local dist = (Vector2.new(pos.X, pos.Y) - mouse).Magnitude

                    if dist < bestDist then
                        bestDist = dist
                        bestPart = part
                        bestScreen = pos
                    end
                end
            end
        end
    end

    if not bestPart then
        return
    end

    if settings.ViewMode == "3ª Pessoa" and mousemoverel then
        mousemoverel((bestScreen.X - mouse.X) * settings.Intensity, (bestScreen.Y - mouse.Y) * settings.Intensity)
    else
        local goal = CFrame.new(camera.CFrame.Position, bestPart.Position)
        camera.CFrame = camera.CFrame:Lerp(goal, settings.Intensity * 0.2)
    end
end

function Aimbot:SetEnabled(value)
    self.Settings.Enabled = value == true

    if not self.Settings.Enabled then
        self.Settings.Active = false
    end
end

function Aimbot:SetTargetPart(label)
    self.Settings.TargetPart = self.Parts[label] or label
end

function Aimbot:Init()
    if running then
        return
    end

    running = true

    table.insert(connections, RunService.RenderStepped:Connect(function()
        self:Step()
    end))

    -- um clique na tecla liga/desliga a mira
    table.insert(connections, UserInputService.InputBegan:Connect(function(input, processed)
        if processed then
            return
        end

        local key = self.Settings.Key

        if input.KeyCode == key or input.UserInputType == key then
            self.Settings.Active = not self.Settings.Active
        end
    end))
end

function Aimbot:Destroy()
    running = false
    self.Settings.Enabled = false
    self.Settings.Active = false

    for _, connection in ipairs(connections) do
        connection:Disconnect()
    end

    table.clear(connections)
end

return Aimbot
