local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer

local GunGrab = {}

GunGrab.Settings = {
    Enabled = true,
    DropName = "GunDrop",     -- nome do objeto a vigiar
    ToolName = "Gun",         -- se já tiver essa tool, não pega
    KnifeName = "Knife",      -- se tiver essa tool (Backpack ou Character), não teleporta
    AliveAttribute = "Alive", -- atributo do player que precisa ser true
    PickupTimeout = 1.5,      -- tempo máx. esperando o drop sumir
    ReturnDelay = 0.1         -- espera antes de voltar
}

local running = false
local busy = false
local connections = {}

local function getHRP()
    local char = LocalPlayer.Character

    return char and char:FindFirstChild("HumanoidRootPart")
end

local function isAlive(attributeName)
    return LocalPlayer:GetAttribute(attributeName) == true
end

-- procura a tool no Backpack e no Character
local function hasTool(toolName)
    local char = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChild("Backpack")

    return (backpack ~= nil and backpack:FindFirstChild(toolName) ~= nil)
        or (char ~= nil and char:FindFirstChild(toolName) ~= nil)
end

-- retorna o CFrame do drop e uma BasePart pra encostar
local function getDropInfo(drop)
    if drop:IsA("BasePart") then
        return drop.CFrame, drop
    end

    if drop:IsA("Model") then
        local part = drop.PrimaryPart or drop:FindFirstChildWhichIsA("BasePart", true)

        return drop:GetPivot(), part
    end

    return nil, nil
end

local function touch(hrp, part)
    if part and firetouchinterest then
        firetouchinterest(hrp, part, 0)
        task.wait()
        firetouchinterest(hrp, part, 1)
    end
end

function GunGrab:Grab(drop)
    local settings = self.Settings

    if not running or not settings.Enabled or busy then
        return
    end

    if not drop or not drop.Parent then
        return
    end

    -- só teleporta se estiver vivo (atributo Alive = true)
    if not isAlive(settings.AliveAttribute) then
        return
    end

    -- não teleporta se tiver a Knife (Backpack ou Character)
    if hasTool(settings.KnifeName) then
        return
    end

    -- se já tem a Gun, não precisa pegar (apague este bloco pra ignorar a Gun)
    if hasTool(settings.ToolName) then
        return
    end

    local char = LocalPlayer.Character
    local hrp = getHRP()
    local humanoid = char and char:FindFirstChildOfClass("Humanoid")

    if not hrp or not humanoid or humanoid.Health <= 0 then
        return
    end

    local dropCFrame, dropPart = getDropInfo(drop)

    if not dropCFrame then
        return
    end

    busy = true

    local oldCFrame = hrp.CFrame

    -- teleporta até o drop
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.CFrame = dropCFrame
    touch(hrp, dropPart)

    -- espera pegar (drop some) ou estourar o tempo
    local startTime = os.clock()
    local stillAlive = true

    while running and drop.Parent and (os.clock() - startTime) < settings.PickupTimeout do
        -- se morreu no meio do processo, cancela
        if not isAlive(settings.AliveAttribute) then
            stillAlive = false
            break
        end

        local currentHRP = getHRP()

        if currentHRP then
            currentHRP.CFrame = dropCFrame
            touch(currentHRP, dropPart)
        end

        task.wait(0.05)
    end

    if stillAlive and isAlive(settings.AliveAttribute) then
        task.wait(settings.ReturnDelay)

        -- volta pro lugar antigo
        local returnHRP = getHRP()

        if returnHRP then
            returnHRP.AssemblyLinearVelocity = Vector3.zero
            returnHRP.CFrame = oldCFrame
        end
    end

    busy = false
end

function GunGrab:Check(inst)
    if inst.Name == self.Settings.DropName and (inst:IsA("Model") or inst:IsA("BasePart")) then
        task.spawn(self.Grab, self, inst)
    end
end

function GunGrab:SetEnabled(value)
    self.Settings.Enabled = value == true
end

function GunGrab:Init()
    if running then
        return
    end

    running = true

    -- observa tudo que aparece no workspace
    table.insert(connections, workspace.DescendantAdded:Connect(function(inst)
        self:Check(inst)
    end))

    -- se já existir um GunDrop quando o módulo iniciar
    for _, inst in ipairs(workspace:GetDescendants()) do
        self:Check(inst)
    end
end

function GunGrab:Destroy()
    running = false
    self.Settings.Enabled = false

    for _, connection in ipairs(connections) do
        connection:Disconnect()
    end

    table.clear(connections)
end

return GunGrab
