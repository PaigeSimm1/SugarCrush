local rs = game.ReplicatedStorage
local ire = rs:WaitForChild("ImportantRE")

local pickaxes = rs:WaitForChild("Pickaxes")
local backpacks = rs:WaitForChild("Backpacks")

local moduleScripts = rs:WaitForChild("Important Stuffz")
local stonesConfig = require(moduleScripts:WaitForChild("Stones"))
local oresConfig = require(moduleScripts:WaitForChild("Ores"))
local backpacksConfig = require(moduleScripts:WaitForChild("Backpacks"))
local otherConfig = require(moduleScripts:WaitForChild("OtherSettings"))

local client = game.Players.LocalPlayer
local char = script.Parent
local mouse = client:GetMouse()

local mainArea = workspace:WaitForChild("MainArea")

local backpack = client:WaitForChild("Backpack")

local pickaxeValue = client:WaitForChild("Equipment"):WaitForChild("Pickaxe")
local backpackValue = client:WaitForChild("Equipment"):WaitForChild("Backpack")

local backpackInventory = client:WaitForChild("BackpackInventory")

local plrGui = client:WaitForChild("PlayerGui")
local oreGui = plrGui:WaitForChild("OreGui")
local alertGui = plrGui:WaitForChild("AlertGui")

local currentSelectionBox = nil

game:GetService("RunService").Heartbeat:Connect(function()
	mouse.TargetFilter = mainArea:WaitForChild("OreArea")
	local target = mouse.Target

	local pickaxe = char:FindFirstChildOfClass("Tool")

	if target and target.Parent == workspace:WaitForChild("Spawned Ores Folder") and (char.HumanoidRootPart.Position - target.Position).Magnitude <= otherConfig.MaxOreRange and pickaxe and pickaxe.Name == pickaxeValue.Value then
		
-- Selection Box
		if not currentSelectionBox or currentSelectionBox.Parent == nil then
			currentSelectionBox = Instance.new("SelectionBox")
		end
		currentSelectionBox.Adornee = target
		currentSelectionBox.Parent = target
		
		
-- Ore GUI
		local oreName = target.Name
		local oreHealth = target.STRENGTH.Value
		local oreMaxHealth = oresConfig[oreName] and oresConfig[oreName].strength or stonesConfig[oreName].strength
		
		if alertGui.Enabled == true and mouse.Hit then
			oreHealth = oreMaxHealth
			
		end
		oreGui.BarBG.OreName.Text = oreName
		oreGui.BarBG.CurrentHealth.Text = oreHealth .. "/" .. oreMaxHealth

		local xScale = oreHealth / oreMaxHealth
		if oreHealth < oreMaxHealth then
			oreGui.BarBG.Bar:TweenSize(UDim2.new(xScale, 0, 1, 0), "InOut", "Linear", 0.3)
		else
			oreGui.BarBG.Bar.Size = UDim2.new(xScale, 0, 1, 0)
		end

		oreGui.Enabled = true

		local backpackStorage = backpacksConfig[backpackValue.Value].storage
		local totalBackpackContents = 0
		for i, oreValue in pairs(backpackInventory:GetChildren())	do
			totalBackpackContents += oreValue.Value
			
			local difference = backpackStorage - totalBackpackContents
			
-- Alert GUI Handling
			if totalBackpackContents == backpackStorage or oreHealth > difference then 
				alertGui.Enabled = true
			end
		end
		alertGui.Area.CloseButton.MouseButton1Click:Connect(function()
			alertGui.Enabled = false
		end)

		alertGui.Area.SurfaceButton.MouseButton1Click:Connect(function()
			char.HumanoidRootPart.CFrame = mainArea.SpawnLocation.CFrame + Vector3.new(0, 10, 0)
		end)

	elseif currentSelectionBox then
		currentSelectionBox:Destroy()
		oreGui.Enabled = false
	end
end)

-- Clicking Ores
mouse.Button1Up:Connect(function()
	mouse.TargetFilter = mainArea:WaitForChild("OreArea")

	local pickaxe = char:FindFirstChild(pickaxeValue.Value)
	if pickaxe then

		local target = mouse.Target
		if target and target.Parent == workspace:WaitForChild("Spawned Ores Folder") then

			ire:FireServer("MINE ORE", {target})
		end
	end
end)