local rs = game.ReplicatedStorage
local ire = rs:WaitForChild("ImportantRE")

local configuration = rs:WaitForChild("Important Stuffz")

local pickaxes = rs:WaitForChild("Pickaxes")
local pickaxesConfig = require(configuration:FindFirstChild("Pickaxes"))

local backpacks = rs:WaitForChild("Backpacks")
local backpacksConfig = require(configuration:WaitForChild("Backpacks"))
local oresConfig = require(configuration:WaitForChild("Ores"))
local stonesConfig = require(configuration:WaitForChild("Stones"))

local otherConfig = require(configuration:WaitForChild("OtherSettings"))

local animations = rs:WaitForChild("Animations")

local pickaxeCooldowns = {}

ire.OnServerEvent:Connect(function(plr, instruction, data)

	if instruction == "BUY PICKAXE" then

		local cash = plr.leaderstats.Coins
		local plrPickaxe = plr.Equipment.Pickaxe

		local newPickaxe = data[1]

		if pickaxes:FindFirstChild(newPickaxe) and plrPickaxe.Value ~= newPickaxe then
			local price = pickaxesConfig[newPickaxe].cost

			if price <= cash.Value then
				cash.Value -= price

				for i, tool in pairs(plr.Backpack:GetChildren()) do
					if tool.Name == plrPickaxe.Value then
						tool:Destroy()
					end
				end
				if plr.Character then
					for i, child in pairs(plr.Character:GetChildren()) do
						if child:IsA("Tool") and child.Name == plrPickaxe.Value then 
							child:Destroy()
						end
					end
				end

				plrPickaxe.Value = newPickaxe
				pickaxes[plrPickaxe.Value]:Clone().Parent = plr.Backpack
			end
		end

	elseif instruction == "BUY BACKPACK" then

		local cash = plr.leaderstats.Coins
		local plrBackpack = plr.Equipment.Backpack

		local newBackpack = data[1]

		if backpacks:FindFirstChild(newBackpack) and plrBackpack.Value ~= newBackpack then
			local price = backpacksConfig[newBackpack].cost

			if price <= cash.Value then
				cash.Value -= price

				plrBackpack.Value = newBackpack

				if plr.Character then
					local existingBackpack = plr.Character:FindFirstChild("BACKPACK")
					if existingBackpack then existingBackpack:Destroy() end

					local newBackpackModel = backpacks[plrBackpack.Value]:Clone()
					newBackpackModel.Name = "BACKPACK"

					for i, descendant in pairs(plrBackpack:GetDescendants()) do
						if descendant:IsA("BasePart") and descendant ~= plrBackpack.RootAttachment then
							local newWC = Instance.new("WeldConstraint")
							newWC.Part0 = plrBackpack.RootAttachment
							newWC.Part1 = descendant
							newWC.Parent = plrBackpack.RootAttachment
						end
					end

					local backpackWeld = Instance.new("Weld")
					backpackWeld.Name = "BACKPACK WELD"
					backpackWeld.Part0 = plr.Character:FindFirstChild("UpperTorso") or plr.Character:FindFirstChild("Torso")
					backpackWeld.Part1 = newBackpackModel:WaitForChild("RootAttachment")
					backpackWeld.Parent = plr.Character:FindFirstChild("UpperTorso") or plr.Character:FindFirstChild("Torso")

					newBackpackModel.Parent = plr.Character
				end
			end
		end

	elseif instruction == "MINE ORE" then

		if not pickaxeCooldowns[plr] then

			local char = plr.Character
			local mouseTarget = data[1]
			if char and char.Humanoid.Health > 0 and mouseTarget and mouseTarget.Parent == workspace:WaitForChild("Spawned Ores Folder") then

				local distance = (char.HumanoidRootPart.Position - mouseTarget.Position).Magnitude
				if distance <= otherConfig.MaxOreRange then

					local backpackStorageSize = backpacksConfig[plr.Equipment.Backpack.Value].storage

					local oresInBackpack = 0
					local backpackInventory = plr.BackpackInventory
					for i, oreValue in pairs(backpackInventory:GetChildren()) do
						oresInBackpack += oreValue.Value
					end

					if oresInBackpack < backpackStorageSize then

						if char:FindFirstChildOfClass("Tool") and char:FindFirstChildOfClass("Tool").Name == plr.Equipment.Pickaxe.Value then
							pickaxeCooldowns[plr] = true

							local swingAnim = char.Humanoid.Animator:LoadAnimation(animations.PickaxeSwing)
							swingAnim:Play()

							local pickaxeDamage = pickaxesConfig[plr.Equipment.Pickaxe.Value].damage
							mouseTarget.STRENGTH.Value -= pickaxeDamage
							
							local difference = backpackStorageSize - oresInBackpack
							local oreName = mouseTarget.Name
							
							if mouseTarget.STRENGTH.Value <= 0 then

								local oreName = mouseTarget.Name
								plr.BackpackInventory[oreName].Value += oresConfig[oreName] and oresConfig[oreName].strength or stonesConfig[oreName].strength

								mouseTarget:Destroy()
								
							elseif mouseTarget.STRENGTH.Value > difference then
								
								mouseTarget.STRENGTH.Value = oresConfig[oreName].strength or stonesConfig[oresConfig].strength
								oresInBackpack = oresInBackpack
							end
							
							task.wait(pickaxesConfig[plr.Equipment.Pickaxe.Value].cooldown)
							pickaxeCooldowns[plr] = false
						end
					end
				end
			end
		end
	end
end)
