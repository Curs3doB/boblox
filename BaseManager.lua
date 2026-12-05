-- ServerScriptService/BaseManager.lua
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")
local StealEgg = RemoteEvents:WaitForChild("StealEgg")

-- Criar base para cada jogador
local function createBase(player)
    local base = Instance.new("Model")
    base.Name = "Base_" .. player.UserId
    base.Parent = Workspace

    local floor = Instance.new("Part")
    floor.Name = "Floor"
    floor.Size = Vector3.new(20, 1, 20)
    floor.Position = Vector3.new((player.UserId % 5) * 30, 0, math.floor(player.UserId / 5) * 30)
    floor.Anchored = true
    floor.BrickColor = BrickColor.new("Medium stone grey")
    floor.Material = Enum.Material.SmoothPlastic
    floor.Parent = base

    -- Spawn do jogador na base
    local spawn = Instance.new("SpawnLocation")
    spawn.Position = floor.Position + Vector3.new(0, 2, 0)
    spawn.Anchored = true
    spawn.Parent = base

    -- Plot de eggs (área de roubo)
    local plot = Instance.new("Part")
    plot.Name = "EggPlot"
    plot.Size = Vector3.new(8, 0.5, 8)
    plot.Position = floor.Position + Vector3.new(6, 1, 6)
    plot.Anchored = true
    plot.BrickColor = BrickColor.new("Bright yellow")
    plot.Material = Enum.Material.Neon
    plot.Transparency = 0.5
    plot.Parent = base

    -- Label com nome do dono
    local billboard = Instance.new("BillboardGui", floor)
    billboard.Size = UDim2.new(0, 200, 0, 50)
    billboard.StudsOffset = Vector3.new(0, 5, 0)
    billboard.AlwaysOnTop = true
    local label = Instance.new("TextLabel", billboard)
    label.Size = UDim2.new(1,0,1,0)
    label.BackgroundTransparency = 1
    label.Text = player.Name .. "'s Base"
    label.TextColor3 = Color3.new(1,1,1)
    label.TextScaled = true

    return base
end

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function(char)
        task.wait(0.5)
        if not Workspace:FindFirstChild("Base_" .. player.UserId) then
            createBase(player)
        end
    end)
end)

-- Roubar ovo da base de outro jogador
StealEgg.OnServerEvent:Connect(function(thief, targetUserId)
    local victimBase = Workspace:FindFirstChild("Base_" .. targetUserId)
    if not victimBase then return end
    -- Procurar um ovo na base
    local egg = nil
    for _, child in ipairs(victimBase:GetChildren()) do
        if child.Name:match("^Egg_") then
            egg = child
            break
        end
    end
    if not egg then return end
    -- Verificar proximidade (anti-teleport)
    local thiefChar = thief.Character
    if not thiefChar or not thiefChar.PrimaryPart then return end
    local dist = (thiefChar.PrimaryPart.Position - egg.Position).Magnitude
    if dist > 15 then return end

    -- Transferir ovo para o ladrão
    local newEgg = egg:Clone()
    local thiefBase = Workspace:FindFirstChild("Base_" .. thief.UserId)
    if thiefBase then
        newEgg.Position = thiefBase.Position + Vector3.new(0, 2, 0)
        newEgg.Parent = thiefBase
    else
        newEgg.Parent = Workspace
    end
    egg:Destroy()

    -- Notificar vítima
    local victim = Players:GetPlayerByUserId(targetUserId)
    if victim then
        _G.NotifySteal(victim, thief.Name)
    end
end)
