local rs = game.ReplicatedStorage
local configuration = rs:WaitForChild("Important Stuffz")

local oresConfig = require(configuration:WaitForChild("Ores"))
local stonesConfig = require(configuration:WaitForChild("Stones"))

local pickaxesConfig = require(configuration:FindFirstChild("Pickaxes"))

local MiningArea = workspace:WaitForChild("MainArea")

local touchDebounce = {}

MiningArea:WaitForChild("SellZone").Touched:Connect(function(hit)
	local plr = game.Players:GetPlayerFromCharacter(hit.Parent)

	if plr and not touchDebounce[plr] then
		touchDebounce[plr] = true

		local totalMinedValue = 0

		for i, oreValue in pairs(plr.BackpackInventory:GetChildren()) do
			local oreCost = oresConfig[oreValue.Name] and oresConfig[oreValue.Name].cost or stonesConfig[oreValue.Name] and stonesConfig[oreValue.Name].cost
			totalMinedValue += oreValue.Value * oreCost

			oreValue.Value = 0
		end

		local pickaxeMultiplier = pickaxesConfig[plr.Equipment.Pickaxe.Value].multiplier
		totalMinedValue *= pickaxeMultiplier

		plr.leaderstats.Coins.Value += totalMinedValue

		task.wait(3)
		touchDebounce[plr] = false
	end
end)