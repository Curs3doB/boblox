-- ServerScriptService/GameManager.lua
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local moneyStore = DataStoreService:GetDataStore("PlayerMoney_v1")
local petsStore = DataStoreService:GetDataStore("PlayerPets_v1")

local RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")
local UpdateMoney = RemoteEvents:WaitForChild("UpdateMoney")
local EggStolen = RemoteEvents:WaitForChild("EggStolen")

-- Estado em memória
local playerData = {}

local function loadData(player)
    local ok, money = pcall(function() return moneyStore:GetAsync(player.UserId) end)
    local ok2, pets = pcall(function() return petsStore:GetAsync(player.UserId) end)
    playerData[player.UserId] = {
        Money = (ok and money) or 0,
        Pets = (ok2 and pets) or {},
        Eggs = {},
    }
    UpdateMoney:FireClient(player, playerData[player.UserId].Money)
end

local function saveData(player)
    local d = playerData[player.UserId]
    if not d then return end
    pcall(function() moneyStore:SetAsync(player.UserId, d.Money) end)
    pcall(function() petsStore:SetAsync(player.UserId, d.Pets) end)
end

Players.PlayerAdded:Connect(loadData)
Players.PlayerRemoving:Connect(saveData)

game:BindToClose(function()
    for _, p in ipairs(Players:GetPlayers()) do saveData(p) end
end)

-- API global
_G.GameData = playerData

_G.AddMoney = function(player, amount)
    local d = playerData[player.UserId]
    if not d then return end
    d.Money = d.Money + amount
    UpdateMoney:FireClient(player, d.Money)
end

_G.GetMoney = function(player)
    local d = playerData[player.UserId]
    return d and d.Money or 0
end

-- Renda passiva dos pets (a cada 5s)
task.spawn(function()
    while true do
        task.wait(5)
        for _, player in ipairs(Players:GetPlayers()) do
            local d = playerData[player.UserId]
            if d then
                local income = 0
                for _, pet in ipairs(d.Pets) do
                    income = income + (pet.Income or 0)
                end
                if income > 0 then
                    _G.AddMoney(player, income)
                end
            end
        end
    end
end)

-- Notificar roubo
_G.NotifySteal = function(victim, thiefName)
    EggStolen:FireClient(victim, thiefName)
end
