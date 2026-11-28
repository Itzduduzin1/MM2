local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

local TAS = {}

local HOLOGRAM_NAME = "TASHologram"
local FRAME_SIZE = 24 -- bytes por frame (posição nos 12 primeiros)

TAS.Settings = {
    Folder = "tas",
    SelectedFiles = {},
    Running = false,
    HologramPos = nil,
    OnStatus = nil -- function(text), a UI usa pra mostrar o estado
}

local function status(self, text)
    if self.Settings.OnStatus then
        self.Settings.OnStatus(text)
    end
end

local function removeHologram()
    local holo = workspace:FindFirstChild(HOLOGRAM_NAME)

    if holo then
        holo:Destroy()
    end
end

function TAS:SpawnHologram(cframe)
    local holo = workspace:FindFirstChild(HOLOGRAM_NAME)

    if not holo then
        holo = Instance.new("Part")
        holo.Name = HOLOGRAM_NAME
        holo.Size = Vector3.new(4, 0.4, 4)
        holo.Anchored = true
        holo.CanCollide = false
        holo.Material = Enum.Material.Neon
        holo.Color = Color3.fromRGB(0, 150, 255)
        holo.Transparency = 0.4
        holo.Parent = workspace

        local attachment = Instance.new("Attachment", holo)
        local light = Instance.new("PointLight", attachment)
        light.Color = Color3.fromRGB(0, 200, 255)
        light.Range = 15
        light.Brightness = 3
    end

    holo.CFrame = cframe
    self.Settings.HologramPos = cframe.Position
end

-- Lê os frames depois do cabeçalho "TASB" (blocos de 24 bytes, posição X Y Z).
function TAS:Parse(content)
    local startIdx = string.find(content, "TASB", 1, true)

    if not startIdx or not string.unpack then
        return nil
    end

    local stream = string.sub(content, startIdx + 4)
    local frames = {}
    local pointer = 1

    while pointer + 11 <= #stream do
        local ok, x, y, z = pcall(string.unpack, "<fff", stream, pointer)

        if ok then
            table.insert(frames, CFrame.new(x, y, z))
        end

        pointer = pointer + FRAME_SIZE
    end

    return frames
end

function TAS:Init()
    if makefolder then
        pcall(makefolder, self.Settings.Folder)
    end
end

-- lista os arquivos .tas da pasta (caminho completo)
function TAS:ListFiles()
    local result = {}

    if listfiles then
        local ok, files = pcall(listfiles, self.Settings.Folder)

        for _, file in ipairs(ok and files or {}) do
            if string.sub(file, -4) == ".tas" then
                table.insert(result, file)
            end
        end
    end

    return result
end

function TAS:SetSelected(files)
    self.Settings.SelectedFiles = files
end

local function getHRP()
    local char = LocalPlayer.Character

    return char and char:FindFirstChild("HumanoidRootPart")
end

function TAS:Play()
    local settings = self.Settings

    if settings.Running then
        return
    end

    if #settings.SelectedFiles == 0 then
        status(self, "ERRO: selecione pelo menos um TAS")
        return
    end

    local okRead, firstContent = pcall(readfile, settings.SelectedFiles[1])
    local firstFrames = okRead and self:Parse(firstContent)

    if not firstFrames or #firstFrames == 0 then
        status(self, "ERRO: estrutura TASB inválida")
        return
    end

    self:SpawnHologram(firstFrames[1])
    status(self, "Fique parado em cima do holograma azul")

    settings.Running = true

    task.spawn(function()
        -- espera o jogador ficar parado em cima do holograma
        while settings.Running do
            local hrp = getHRP()

            if hrp and (hrp.Position - settings.HologramPos).Magnitude < 3.5
                and hrp.AssemblyLinearVelocity.Magnitude < 0.2 then
                break
            end

            task.wait(0.1)
        end

        if not settings.Running then
            return
        end

        for index, path in ipairs(settings.SelectedFiles) do
            if not settings.Running then
                break
            end

            local ok, content = pcall(readfile, path)
            local frames = ok and self:Parse(content)

            if frames then
                status(self, "Reproduzindo TAS (" .. index .. "/" .. #settings.SelectedFiles .. ")")

                for _, cframe in ipairs(frames) do
                    if not settings.Running then
                        break
                    end

                    local hrp = getHRP()

                    if hrp then
                        hrp.CFrame = cframe
                    end

                    RunService.Heartbeat:Wait()
                end
            end
        end

        if settings.Running then
            status(self, "Fila TAS concluída")
        end

        settings.Running = false
        removeHologram()
    end)
end

function TAS:Stop()
    self.Settings.Running = false
    removeHologram()
    status(self, "Execução abortada")
end

function TAS:Destroy()
    self.Settings.Running = false
    self.Settings.OnStatus = nil
    removeHologram()
end

return TAS
