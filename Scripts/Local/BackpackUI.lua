local rs = game.ReplicatedStorage

local moduleScripts = rs:WaitForChild("Important Stuffz")
local stonesConfig = require(moduleScripts:WaitForChild("Stones"))
local oresConfig = require(moduleScripts:WaitForChild("Ores"))
local backpacksConfig = require(moduleScripts:WaitForChild("Backpacks"))

local client = game.Players.LocalPlayer

local backpackValue = client:WaitForChild("Equipment"):WaitForChild("Backpack")
local backpackInventory = client:WaitForChild("BackpackInventory")

local plrGui = client:WaitForChild("PlayerGui")
local backpackGui = plrGui:WaitForChild("BackpackGui")

function updateBackpackGui()
	repeat
		task.wait(0.1)
	until backpackValue.Value ~= nil

	local backpackStorage = backpacksConfig[backpackValue.Value].storage

	local totalBackpackContents = 0
	for i, oreValue in pairs(backpackInventory:GetChildren())	do
		totalBackpackContents += oreValue.Value
	end

	local yScale = totalBackpackContents / backpackStorage
	backpackGui.BarBG.Bar:TweenSize(UDim2.new(1, 0, yScale, 0), "InOut", "Linear", 0.3)

	backpackGui.BarBG.CurrentBackpackFill.Text = totalBackpackContents .."/".. backpackStorage
	backpackGui.BarBG.CurrentBackpackFill.Position = UDim2.new(2.92, 0, 1 - yScale, 0)
end
updateBackpackGui()
for ore, config in pairs(oresConfig) do
	local oreValue = backpackInventory:WaitForChild(ore)
	oreValue:GetPropertyChangedSignal("Value"):Connect(updateBackpackGui)
end

for ore, config in pairs(stonesConfig) do
	local oreValue = backpackInventory:WaitForChild(ore)
	oreValue:GetPropertyChangedSignal("Value"):Connect(updateBackpackGui)
end

backpackValue:GetPropertyChangedSignal("Value"):Connect(updateBackpackGui)