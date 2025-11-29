local client = game.Players.LocalPlayer
local char = script.Parent

local mainArea = workspace:WaitForChild("MainArea")

local plrGui = client:WaitForChild("PlayerGui")
local surfaceGui = plrGui:WaitForChild("TpToSurfaceGui")

surfaceGui.SurfaceButton.MouseButton1Click:Connect(function()
	char.HumanoidRootPart.CFrame = mainArea.SpawnLocation.CFrame + Vector3.new(0, 10, 0)
end)