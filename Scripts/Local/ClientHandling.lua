local rs = game.ReplicatedStorage
local ire = rs:WaitForChild("ImportantRE")

local client = game.Players.LocalPlayer

local plrGui = client:WaitForChild("PlayerGui")
local oreGui = plrGui:WaitForChild("OreGui")
local backpackGui = plrGui:WaitForChild("BackpackGui")
local shopGui = plrGui:WaitForChild("ShopGui")
local alertGui = plrGui:WaitForChild("AlertGui")


local surfaceGui = plrGui:WaitForChild("TpToSurfaceGui")
local failedDataWarning = plrGui:WaitForChild("FailedToLoadDataWarning")

oreGui.Enabled, shopGui.Enabled, failedDataWarning.Enabled, backpackGui.Enabled, surfaceGui.Enabled, alertGui.Enabled = false, false, false, true, true, false

--Server requests to this client
ire.OnClientEvent:Connect(function(instruction)

	if instruction == "FAILED TO LOAD DATA" then
		plrGui.FailedToLoadDataWarning.Enabled = true
	end
end)