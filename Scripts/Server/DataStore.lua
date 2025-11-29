local dss = game:GetService("DataStoreService")
local ds = dss:GetOrderedDataStore("Sugar Crush DataStore")

local rs = game:WaitForChild("ReplicatedStorage")
local ire = rs:WaitForChild("ImportantRE")

local stones = rs:WaitForChild("StoneTypes")
local ores = rs:WaitForChild("OreTypes"):GetChildren()
for i, stone in pairs(stones:GetChildren()) do
	table.insert(ores, stone)
end

local configuration = rs:WaitForChild("Important Stuffz")

local pickaxes = rs:WaitForChild("Pickaxes")
local backpacks = rs:WaitForChild("Backpacks")


function saveData(plr)

	if not plr:FindFirstChild("FAILED TO LOAD DATA") then

		local coins = plr.leaderstats.Coins.Value

		local pickaxe = plr.Equipment.Pickaxe.Value
		local backpack = plr.Equipment.Backpack.Value

		local backpackInventory = {}
		for i, oreValue in pairs(plr.BackpackInventory:GetChildren()) do
			backpackInventory[oreValue.Name] = oreValue.Value
		end

		local compiledData = {
			Coins = coins,
			Pickaxe = pickaxe,
			Backpack = backpack,
			BackpackInventory = backpackInventory
		}


		local success, err
		while not success do

			if err then
				warn(err)
			end

			success, err = pcall(function()
				ds:GetAsync(plr.UserId, compiledData)
			end)
			task.wait(1)
		end
	end
end

game.Players.PlayerRemoving:Connect(saveData)

game:BindToClose(function()
	for i, plr in pairs(game.Players:GetPlayers()) do
		saveData(plr)
	end
end)

--- Leaderboard stuff
game.Players.PlayerAdded:Connect(function(plr)

	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = plr

	local coinValue = Instance.new("IntValue")
	coinValue.Name = "Coins"
	coinValue.Parent = leaderstats

	--- Background asset stuff
	local equipmentFolder = Instance.new("Folder")
	equipmentFolder = Instance.new("Folder")
	equipmentFolder.Name = "Equipment"
	equipmentFolder.Parent = plr

	local pickaxeValue = Instance.new("StringValue")
	pickaxeValue.Name = "Pickaxe"
	pickaxeValue.Parent = equipmentFolder

	local backpackValue = Instance.new("StringValue")
	backpackValue.Name = "Backpack"
	backpackValue.Parent = equipmentFolder

	local backpackInventory = Instance.new("Folder")
	backpackInventory.Name = "BackpackInventory"
	backpackInventory.Parent = plr

	for i, ore in pairs(ores) do
		local oreValue = Instance.new("IntValue")
		oreValue.Name = ore.Name
		oreValue.Parent = backpackInventory
	end

	plr.CharacterAdded:Connect(function(char)

		repeat  task.wait(0.1) until pickaxeValue.Value ~= nil and backpackValue.Value ~= nil

		local plrPickaxe = pickaxes[pickaxeValue.Value]:Clone()
		plrPickaxe.Parent = plr:WaitForChild("Backpack")

		local plrBackpack = backpacks[backpackValue.Value]:Clone()
		plrBackpack.Name = "BACKPACK"

		for i, descendant in pairs(plrBackpack:GetDescendants()) do
			if descendant:IsA("BasePart") and descendant ~= plrBackpack.RootAttachment then
				local newWC = Instance.new("WeldConstraint")
				newWC.Part0 = plrBackpack.RootAttachment
				newWC.Part1 = descendant
				newWC.Parent = plrBackpack.RootAttachment
			end
		end

		--- Backpack attachment
		local backpackWeld = Instance.new("Weld")
		backpackWeld.Name = "Backpack Weld"
		backpackWeld.Part0 = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
		backpackWeld.Part1 = plrBackpack:WaitForChild("RootAttachment")
		backpackWeld.Parent = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")

		plrBackpack.Parent = char
	end)


	local success, data = pcall(function()
		return ds:GetAsync(plr.UserId)
	end)

	if success then 

		local cash = data and data.Cash or 0
		local pickaxe = data and data.Pickaxe or "Spoon"
		local backpack = data and data.Backpack or "Basic Backpack"
		local backpackInventoryData = data and data.BackpackInventory or {}

		coinValue.Value = cash
		pickaxeValue.Value = pickaxe
		backpackValue.Value = backpack

		for ore, amount in pairs(backpackInventoryData) do
			backpackInventory[ore].Value = amount
		end

		print("Data successfully loaded for "..plr.Name)

	else 
		warn("Data not loaded for "..plr.Name)

		local failedToLoad = Instance.new("StringValue")
		failedToLoad.Name = "FAILED TO LOAD DATA"
		failedToLoad.Parent = plr

		ire:FireClient(plr, "FAILED TO LOAD DATA")
	end
end)