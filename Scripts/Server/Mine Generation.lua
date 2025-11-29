local rs = game.ReplicatedStorage

local stones = rs:WaitForChild("StoneTypes")
local ores = rs:WaitForChild("OreTypes"):GetChildren()
for i, stone in pairs(stones:GetChildren()) do
	table.insert(ores, stone)
end

local configuration = rs:WaitForChild("Important Stuffz")

local oresConfig = require(configuration:WaitForChild("Ores"))
local stonesConfig = require(configuration:WaitForChild("Stones"))

local otherConfig = require(configuration:WaitForChild("OtherSettings"))

local MiningArea = workspace:WaitForChild("MainArea")


while true do

	local miningOresFolder = workspace:FindFirstChild("Spawned Ores Folder") or Instance.new("Folder")
	miningOresFolder.Name = "Spawned Ores Folder"
	miningOresFolder.Parent = workspace

	miningOresFolder:ClearAllChildren()
	
	local oreZone = MiningArea:WaitForChild("OreArea")

	for i, plr in pairs(game.Players:GetPlayers()) do
		local char = plr.Character
		if char and char.HumanoidRootPart.Position.Y <= oreZone.Position.Y then
			plr:LoadCharacter()
	end
end

local oresWide = math.ceil(oreZone.Size.X / stones["Soft Stone"].Size.X)
local oresLong = math.ceil(oreZone.Size.Z / stones["Soft Stone"].Size.Z)
local oresDeep = otherConfig.OreDepth

local oreStart = oreZone.Position + Vector3.new(-oreZone.Size.X/2, oreZone.Size.Y/2, -oreZone.Size.Z/2) + Vector3.new(stones["Soft Stone"].Size.X/2, -stones["Soft Stone"].Size.Y/2, stones["Soft Stone"].Size.Z/2)

for y = 0, (oresDeep - 1) do
	for x = 0, (oresWide - 1) do
		for z = 0, (oresLong - 1) do

			local orePosition = oreStart + Vector3.new(x * stones["Soft Stone"].Size.X, -y * stones["Soft Stone"].Size.Y, z * stones["Soft Stone"].Size.Z)

			local availableOres = {}
			for i, ore in pairs(ores) do
				local config = oresConfig[ore.Name] or stonesConfig[ore.Name]
				if config.minDepth <= y and config.maxDepth >= y then
					for n = 1, config.chance do
						table.insert(availableOres, ore)
					end
				end
			end
				
			local chosenOre = availableOres[Random.new():NextInteger(1, #availableOres)]:Clone()
			chosenOre.Position = orePosition
			chosenOre.Parent = workspace:FindFirstChild("Spawned Ores Folder")

			local oreHealth = Instance.new("NumberValue")
			oreHealth.Name = "STRENGTH"
			oreHealth.Value = oresConfig[chosenOre.Name] and oresConfig[chosenOre.Name].strength or stonesConfig[chosenOre.Name].strength
			oreHealth.Parent = chosenOre
				
		end
	end
end

	task.wait(otherConfig.QuarryRefreshTime)
end