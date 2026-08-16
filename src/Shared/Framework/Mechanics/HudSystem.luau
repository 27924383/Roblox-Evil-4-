local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local Framework = ReplicatedStorage.Framework
local Packages = Framework.Packages

local InterfaceEffects = require(Packages.InterfaceEffects)

local Player = Players.LocalPlayer
local PlayerGui = Player.PlayerGui

local HealthScreenGui = PlayerGui:WaitForChild("Healthbar")
local HealthGui = HealthScreenGui.HealthGUI

local System = {}

function System.Setup()
	local Character = Player.Character or Player.CharacterAdded:Wait()

	local Humanoid = Character:WaitForChild("Humanoid")
	local HealthFrame = HealthGui.HealthFrame

	local LeftSide = HealthFrame.Left.Circle
	local RightSide = HealthFrame.Right.Circle

	if Humanoid then
		local DegreesPerHP = (360 - 90) / Humanoid.MaxHealth

		local function UpdateHealth(Health)
			Health = math.max(Health, 0)

			local TotalDegrees = (DegreesPerHP * Health)

			if (TotalDegrees - (90)) > 0 then
				LeftSide.Visible = true

				TweenService:Create(LeftSide.UIGradient, TweenInfo.new(.1, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {Rotation = TotalDegrees - 90}):Play()

				RightSide.UIGradient.Rotation = 0
			else
				local DesiredRotation = -TotalDegrees - (TotalDegrees - (180)) / -2

				LeftSide.Visible = false

				TweenService:Create(RightSide.UIGradient, TweenInfo.new(.1, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {Rotation = DesiredRotation}):Play()
			end
		end

		UpdateHealth(Humanoid.Health)
		Humanoid.HealthChanged:Connect(UpdateHealth)
	else
		error("Error in health manager, humanoid was NOT found", 1)
	end

end

function System.EnableHud(Enabled : boolean, Info)
	local DesiredFunc = Enabled and "ComeFrom" or "OutFrom"
	InterfaceEffects[DesiredFunc]("Right", HealthGui, Info)
end

InterfaceEffects.StorePosition(HealthGui)

return System