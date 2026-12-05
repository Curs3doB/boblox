-- ServerScriptService/EggSpawner.lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")
local HatchEgg = RemoteEvents:WaitForChild("HatchEgg")

-- Tabela de ovos e pets
local EGG_TYPES = {
    { Name = "Common Egg", Price = 100,   Rarity = "Common",    Color = Color3.fromRGB(200,200,200) },
    { Name = "Rare Egg",   Price = 500,   Rarity = "Rare",      Color = Color3.fromRGB(0,150,255) },
    { Name = "Epic Egg",   Price = 2000,  Rarity = "Epic",      Color = Color3.fromRGB(170,0,255) },
    { Name = "Legendary Egg", Price = 10000, Rarity = "Legendary", Color = Color3.fromRGB(255,215,0) },
}

local PETS = {
    Common    = { {Name="Chick", Income=1}, {Name="Bunny", Income=2} },
    Rare      = { {Name="Fox", Income=5}, {Name="Penguin", Income=6} },
    Epic      = { {Name="Dragon", Income=15}, {Name="Unicorn", Income=20} },
    Legendary = { {Name="Phoenix", Income=50}, {Name="Kraken", Income=75} },
}

local function rollPet(rarity)
    local pool = PETS[rarity]
    return pool[math.random(1, #pool)]
end

-- Criar ovos na loja (Workspace/EggShop)
local shop = Workspace:FindFirstChild("EggShop") or Instance.new("Model", Workspace)
shop.Name = "EggShop"
local spawnPos = Vector3.new(0, 5, 0)

for i, egg in ipairs(EGG_TYPES) do
    local part = Instance.new("Part")
    part.Name = egg.Name
    part.Size = Vector3.new(2, 3, 2)
    part.Position = spawnPos + Vector3.new((i-1)*4, 0, 0)
    part.Anchored = true
    part.BrickColor = BrickColor.new(egg.Color)
    part.Material = Enum.Material.SmoothPlastic
    part.Parent = shop

    local billboard = Instance.new("BillboardGui", part)
    billboard.Size = UDim2.new(0, 120, 0, 40)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    local label = Instance.new("TextLabel", billboard)
    label.Size = UDim2.new(1,0,1,0)
    label.BackgroundTransparency = 1
    label.Text = egg.Name .. "\n$" .. egg.Price
    label.TextColor3 = Color3.new(1,1,1)
    label.TextScaled = true

    -- ClickDetector para comprar
    local cd = Instance.new("ClickDetector", part)
    cd.MouseClick:Connect(function(player)
        local money = _G.GetMoney(player)
        if money >= egg.Price then
            _G.AddMoney(player, -egg.Price)
            -- Entregar ovo ao jogador (colocar no inventário/base)
            local eggItem = Instance.new("Part")
            eggItem.Name = "Egg_" .. egg.Name
            eggItem.Size = Vector3.new(1.5, 2, 1.5)
            eggItem.BrickColor = BrickColor.new(egg.Color)
            eggItem.Material = Enum.Material.SmoothPlastic
            eggItem:SetAttribute("EggType", egg.Name)
            eggItem:SetAttribute("Rarity", egg.Rarity)
            -- Colocar na base do jogador
            local base = Workspace:FindFirstChild("Base_" .. player.UserId)
            if base then
                eggItem.Position = base.Position + Vector3.new(0, 2, 0)
                eggItem.Parent = base
            else
                eggItem.Position = player.Character and player.Character.PrimaryPart.Position + Vector3.new(0,2,0) or Vector3.new(0,5,0)
                eggItem.Parent = Workspace
            end
        else
            -- feedback insuficiente
        end
    end)
end

-- Chocar ovo (chamado pelo cliente)
HatchEgg.OnServerEvent:Connect(function(player, eggPart)
    if not eggPart or not eggPart.Parent then return end
    local rarity = eggPart:GetAttribute("Rarity")
    if not rarity then return end
    local petData = rollPet(rarity)
    -- Adicionar pet ao jogador
    local d = _G.GameData[player.UserId]
    if d then
        table.insert(d.Pets, { Name = petData.Name, Income = petData.Income, Rarity = rarity })
    end
    -- Efeito visual: destruir ovo, spawnar pet
    local pos = eggPart.Position
    eggPart:Destroy()
    local pet = Instance.new("Part")
    pet.Name = petData.Name
    pet.Size = Vector3.new(1.5, 1.5, 1.5)
    pet.Position = pos
    pet.BrickColor = BrickColor.new("Bright green")
    pet.Material = Enum.Material.Neon
    pet.Parent = Workspace
    local billboard = Instance.new("BillboardGui", pet)
    billboard.Size = UDim2.new(0, 100, 0, 30)
    billboard.StudsOffset = Vector3.new(0, 2, 0)
    billboard.AlwaysOnTop = true
    local label = Instance.new("TextLabel", billboard)
    label.Size = UDim2.new(1,0,1,0)
    label.BackgroundTransparency = 1
    label.Text = petData.Name .. " (+" .. petData.Income .. "/5s)"
    label.TextColor3 = Color3.new(1,1,1)
    label.TextScaled = true
    -- Mover pet para base do jogador
    task.delay(1, function()
        local base = Workspace:FindFirstChild("Base_" .. player.UserId)
        if base and pet.Parent then
            pet.Position = base.Position + Vector3.new(math.random(-3,3), 2, math.random(-3,3))
            pet.Parent = base
        end
    end)
end)
