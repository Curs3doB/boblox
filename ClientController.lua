-- StarterPlayer/StarterPlayerScripts/ClientController.lua
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")
local HatchEgg = RemoteEvents:WaitForChild("HatchEgg")
local StealEgg = RemoteEvents:WaitForChild("StealEgg")
local UpdateMoney = RemoteEvents:WaitForChild("UpdateMoney")
local EggStolen = RemoteEvents:WaitForChild("EggStolen")

-- HUD de dinheiro
local gui = Instance.new("ScreenGui")
gui.Name = "MainHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local moneyLabel = Instance.new("TextLabel")
moneyLabel.Size = UDim2.new(0, 200, 0, 40)
moneyLabel.Position = UDim2.new(0, 10, 0, 10)
moneyLabel.BackgroundColor3 = Color3.fromRGB(0,0,0)
moneyLabel.BackgroundTransparency = 0.4
moneyLabel.TextColor3 = Color3.fromRGB(255,215,0)
moneyLabel.TextScaled = true
moneyLabel.Text = "Money: $0"
moneyLabel.Parent = gui

UpdateMoney.OnClientEvent:Connect(function(money)
    moneyLabel.Text = "Money: $" .. money
end)

-- Notificação de roubo
EggStolen.OnClientEvent:Connect(function(thiefName)
    local notif = Instance.new("TextLabel")
    notif.Size = UDim2.new(0, 300, 0, 50)
    notif.Position = UDim2.new(0.5, -150, 0.2, 0)
    notif.BackgroundColor3 = Color3.fromRGB(200,0,0)
    notif.TextColor3 = Color3.new(1,1,1)
    notif.TextScaled = true
    notif.Text = thiefName .. " stole your egg!"
    notif.Parent = gui
    task.delay(3, function() notif:Destroy() end)
end)

-- Interação: clicar em ovo na sua base para chocar (E) ou roubar ovo de outra base
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.E then
        local char = player.Character
        if not char or not char.PrimaryPart then return end
        -- Procurar ovo próximo
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") and obj.Name:match("^Egg_") then
                if (obj.Position - char.PrimaryPart.Position).Magnitude < 8 then
                    -- Se for sua base, chocar
                    local baseName = "Base_" .. player.UserId
                    if obj.Parent and obj.Parent.Name == baseName then
                        HatchEgg:FireServer(obj)
                    else
                        -- roubar
                        local ownerId = tonumber(obj.Parent.Name:match("Base_(%d+)"))
                        if ownerId then
                            StealEgg:FireServer(ownerId)
                        end
                    end
                    break
                end
            end
        end
    end
end)

-- Instruções na tela
local hint = Instance.new("TextLabel")
hint.Size = UDim2.new(0, 400, 0, 30)
hint.Position = UDim2.new(0.5, -200, 1, -40)
hint.BackgroundTransparency = 1
hint.TextColor3 = Color3.new(1,1,1)
hint.TextScaled = true
hint.Text = "Press E near an egg to hatch (yours) or steal (others). Buy eggs at the shop."
hint.Parent = gui
