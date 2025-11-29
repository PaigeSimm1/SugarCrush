local rs = game.ReplicatedStorage
local ire = rs:WaitForChild("ImportantRE")

local pickaxes = rs:WaitForChild("Pickaxes")
local backpacks = rs:WaitForChild("Backpacks")

local moduleScripts = rs:WaitForChild("Important Stuffz")
local pickaxesConfig = require(moduleScripts:WaitForChild("Pickaxes"))
local backpacksConfig = require(moduleScripts:WaitForChild("Backpacks"))

local guiTemplates = rs:WaitForChild("GuiTemplates")
local displayModelPositions = rs:WaitForChild("DisplayModelPositions")

local mainArea = workspace:WaitForChild("MainArea")
local storeZone = mainArea:WaitForChild("StoreZone")

local client = game.Players.LocalPlayer
local char = script.Parent
local mouse = client:GetMouse()

local backpack = client:WaitForChild("Backpack")

local pickaxeValue = client:WaitForChild("Equipment"):WaitForChild("Pickaxe")
local backpackValue = client:WaitForChild("Equipment"):WaitForChild("Backpack")

local backpackInventory = client:WaitForChild("BackpackInventory")

local plrGui = client:WaitForChild("PlayerGui")
local oreGui = plrGui:WaitForChild("OreGui")
local backpackGui = plrGui:WaitForChild("BackpackGui")
local shopGui = plrGui:WaitForChild("ShopGui")
local alertGui = plrGui:WaitForChild("AlertGui")

shopGui.Enabled = false

local currentShop = nil 

function displayItem(itemName)
	local item = pickaxes:FindFirstChild(itemName) or backpacks:FindFirstChild(itemName)

	if currentShop and item then
		shopGui.ItemName.Text = itemName

		local vpf = shopGui.ItemViewer
		vpf:ClearAllChildren()

		local vpfCam = Instance.new("Camera")
		vpf.CurrentCamera = vpfCam
		vpfCam.Parent = vpf

		local displayModel = Instance.new("Model")
		displayModel.Parent = vpf

		for i, descendant in pairs(item:GetDescendants()) do
			if descendant:IsA("BasePart") then
				local clonedPart = descendant:Clone()
				clonedPart.Parent = displayModel
			end
		end

		displayModel.PrimaryPart =
			displayModel:FindFirstChild(displayModelPositions.Pickaxe.PrimaryPart.Name)
			or displayModel:FindFirstChild(displayModelPositions.Backpack.PrimaryPart.Name)
			or displayModel:FindFirstChild("Handle")
			or displayModel:FindFirstChild("RootAttachment")
			or displayModel:FindFirstChildOfClass("BasePart")

		displayModel:SetPrimaryPartCFrame(
			displayModelPositions.Pickaxe:FindFirstChild(displayModel.PrimaryPart.Name) and displayModelPositions.Pickaxe.PrimaryPart.CFrame
				or displayModelPositions.Backpack:FindFirstChild(displayModel.PrimaryPart.Name) and displayModelPositions.Backpack.PrimaryPart.CFrame
				or CFrame.new(0, 0, -10)
		)

		vpfCam.CFrame = displayModelPositions.Pickaxe:FindFirstChild(displayModel.PrimaryPart.Name) and displayModelPositions.Pickaxe["CAMERA REFERENCE"].CFrame
			or displayModelPositions.Backpack:FindFirstChild(displayModel.PrimaryPart.Name) and displayModelPositions.Backpack["CAMERA REFERENCE"].CFrame
			or CFrame.new(0, 0, 0)

		if itemName == pickaxeValue.Value or itemName == backpackValue.Value then
			shopGui.BuyButton.Text = "Using"
			shopGui.BuyButton.BackgroundColor3 = Color3.fromRGB(58, 134, 54)
		else 
			shopGui.BuyButton.Text = "Buy for $" .. (pickaxesConfig[itemName] and pickaxesConfig[itemName].cost or backpacksConfig[itemName].cost)
			shopGui.BuyButton.BackgroundColor3 = Color3.fromRGB(64, 208, 86)
		end

		for i, child in pairs(shopGui.StatsFrame.StatsContainer:GetChildren()) do
			if child:IsA("Frame") then
				child:Destroy()
			end
		end

		if currentShop == "PICKAXE" then
			local damageStat = guiTemplates:WaitForChild("StatisticFrame"):Clone()
			damageStat.StatisticName.Text = "Damage:"
			damageStat.StatisticValue.Text = pickaxesConfig[itemName].damage
			damageStat.Parent = shopGui.StatsFrame.StatsContainer

			local multiplierStat = guiTemplates:WaitForChild("StatisticFrame"):Clone()
			multiplierStat.StatisticName.Text = "Multiplier:"
			multiplierStat.StatisticValue.Text = "x" .. pickaxesConfig[itemName].multiplier
			multiplierStat.Parent = shopGui.StatsFrame.StatsContainer
		end
	end
end

shopGui.ExitButton.MouseButton1Click:Connect(function()
	shopGui.Enabled = false
	char.Humanoid.WalkSpeed = 16
end)

shopGui.BuyButton.MouseButton1Click:Connect(function()

	if currentShop then
		local selectedItem = shopGui.ItemName.Text
		if selectedItem ~= pickaxeValue.Value and selectedItem ~= backpackValue.Value then

			if client.leaderstats.Coins.Value >= (pickaxesConfig[selectedItem] and pickaxesConfig[selectedItem].cost or backpacksConfig[selectedItem].cost) then
				ire:FireServer("BUY " .. currentShop, {selectedItem})
			end
		end
	end
end)

shopGui.LeftButton.MouseButton1Click:Connect(function()

	local currentItem = shopGui.ItemName.Text

	if currentShop == "PICKAXE" then

		local pickaxesByPrice = {}
		for pickaxe, config in pairs(pickaxesConfig) do

			if config.cost > 0 then
				table.insert(pickaxesByPrice, pickaxe)
			end
		end

		table.sort(pickaxesByPrice, function(a, b)
			return pickaxesConfig[a].cost < pickaxesConfig[b].cost
		end)

		local currentIndex = table.find(pickaxesByPrice, currentItem)
		if currentIndex and currentIndex > 1 then
			local newIndex = currentIndex - 1

			displayItem(pickaxesByPrice[newIndex])
		end

	elseif currentShop == "BACKPACK" then

		local backpacksByPrice = {}
		for backpack, config in pairs(backpacksConfig) do

			if config.cost > 0 then
				table.insert(backpacksByPrice, backpack)
			end
		end

		table.sort(backpacksByPrice, function(a, b)
			return backpacksConfig[a].cost < backpacksConfig[b].cost
		end)

		local currentIndex = table.find(backpacksByPrice, currentItem)
		if currentIndex and currentIndex > 1 then
			local newIndex = currentIndex - 1

			displayItem(backpacksByPrice[newIndex])
		end
	end
end)

shopGui.RightButton.MouseButton1Click:Connect(function()

	local currentItem = shopGui.ItemName.Text

	if currentShop == "PICKAXE" then

		local pickaxesByPrice = {}
		for pickaxe, config in pairs(pickaxesConfig) do

			if config.cost > 0 then
				table.insert(pickaxesByPrice, pickaxe)
			end
		end

		table.sort(pickaxesByPrice, function(a, b)
			return pickaxesConfig[a].cost < pickaxesConfig[b].cost
		end)

		local currentIndex = table.find(pickaxesByPrice, currentItem)
		if currentIndex and currentIndex < #pickaxesByPrice then
			local newIndex = currentIndex + 1

			displayItem(pickaxesByPrice[newIndex])
		end

	elseif currentShop == "BACKPACK" then

		local backpacksByPrice = {}
		for backpack, config in pairs(backpacksConfig) do

			if config.cost > 0 then
				table.insert(backpacksByPrice, backpack)
			end
		end

		table.sort(backpacksByPrice, function(a, b)
			return backpacksConfig[a].cost < backpacksConfig[b].cost
		end)

		local currentIndex = table.find(backpacksByPrice, currentItem)
		if currentIndex and currentIndex < #backpacksByPrice then
			local newIndex = currentIndex + 1

			displayItem(backpacksByPrice[newIndex])
		end
	end
end)

storeZone.Touched:Connect(function(hit)
	if hit.Parent == char and shopGui.Enabled == false then
		currentShop = "BACKPACK"
		
		char.Humanoid.WalkSpeed = 0
		
		if backpacksConfig[backpackValue.Value].cost > 0 then
			displayItem(backpackValue.Value)
		else
			local backpacksByPrice = {}
			for backpack, config in pairs(backpacksConfig) do

				if config.cost > 0 then
					table.insert(backpacksByPrice, backpack)
				end
			end
			table.sort(backpacksByPrice, function(a, b)
				return backpacksConfig[a].cost < backpacksConfig[b].cost
			end)

			displayItem(backpacksByPrice[1])
		end

		shopGui.Enabled = true

		while (char.HumanoidRootPart.Position - storeZone.Position).Magnitude <= mainArea.BackpackShopZone.Size.Z/2 do
			task.wait(0.3)
		end
		shopGui.Enabled = false

	end
end)

shopGui.PickaxeButton.MouseButton1Click:Connect(function(hit)
	if currentShop == "BACKPACK" and shopGui.PickaxeButton.Activated and shopGui.Enabled == true then
		currentShop = "PICKAXE"

		if pickaxesConfig[pickaxeValue.Value].cost > 0 then
			displayItem(pickaxeValue.Value)
		else
			local pickaxesByPrice = {}
			for pickaxe, config in pairs(pickaxesConfig) do

				if config.cost > 0 then
					table.insert(pickaxesByPrice, pickaxe)
				end
			end
			table.sort(pickaxesByPrice, function(a, b)
				return pickaxesConfig[a].cost < pickaxesConfig[b].cost
			end)

			displayItem(pickaxesByPrice[1])
		end

		shopGui.Enabled = true

		while (char.HumanoidRootPart.Position - storeZone.Position).Magnitude <= mainArea.PickaxeShopZone.Size.Z/2 do
			task.wait(0.3)
		end
		shopGui.Enabled = false
	end
end)

shopGui.BackpackButton.MouseButton1Click:Connect(function(hit)
	if currentShop == "PICKAXE" and shopGui.BackpackButton.Activated and shopGui.Enabled == true then
		currentShop = "BACKPACK"

		if backpacksConfig[backpackValue.Value].cost > 0 then
			displayItem(backpackValue.Value)
		else
			local backpacksByPrice = {}
			for backpack, config in pairs(backpacksConfig) do

				if config.cost > 0 then
					table.insert(backpacksByPrice, backpack)
				end
			end
			table.sort(backpacksByPrice, function(a, b)
				return backpacksConfig[a].cost < backpacksConfig[b].cost
			end)

			displayItem(backpacksByPrice[1])
		end

		shopGui.Enabled = true

		while (char.HumanoidRootPart.Position - storeZone.Position).Magnitude <= mainArea.BackpackShopZone.Size.Z/2 do
			task.wait(0.3)
		end
		shopGui.Enabled = false
	end
end)

storeZone.TouchEnded:Connect(function(hit)
	if hit.Parent ~= "Humanoid" then
		game.Players.LocalPlayer.WalkSpeed = 16
		print("Resumed Movement")
	end
end)