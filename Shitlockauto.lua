local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")
local camera = workspace.CurrentCamera

local isJumping = false
local renderConnection = nil

local function enableCustomShiftLock()
	-- Lock cursor to center
	UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
	
	-- Rotate character to match camera orientation on every frame
	renderConnection = RunService.RenderStepped:Connect(function()
		if rootPart and camera then
			local _, yYaw, _ = camera.CFrame:ToOrientation()
			rootPart.CFrame = CFrame.new(rootPart.Position) * CFrame.Angles(0, yYaw, 0)
		end
	end)
end

local function disableCustomShiftLock()
	-- Disconnect frame listener
	if renderConnection then
		renderConnection:Disconnect()
		renderConnection = nil
	end
	
	-- Unlock cursor
	UserInputService.MouseBehavior = Enum.MouseBehavior.Default
end

-- Detect when jumping or airborne
humanoid.StateChanged:Connect(function(_, newState)
	if newState == Enum.HumanoidStateType.Jumping or newState == Enum.HumanoidStateType.Freefall then
		if not isJumping then
			isJumping = true
			enableCustomShiftLock()
		end
	elseif newState == Enum.HumanoidStateType.Landed or newState == Enum.HumanoidStateType.Running then
		if isJumping then
			isJumping = false
			disableCustomShiftLock()
		end
	end
end)