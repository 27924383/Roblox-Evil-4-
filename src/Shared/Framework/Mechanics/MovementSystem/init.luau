local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Framework = ReplicatedStorage.Framework

local Data = Framework.Data
local Mechanics = Framework.Mechanics

local Keycodes = require(Data.Keycodes)

local Enum = require(Mechanics.CameraSystem.Enum)
local CameraSystem = require(Mechanics.CameraSystem)

local Tweens = require(script.Tweens)
local FootstepSounds = require(script.FootstepSounds)

local Player = game.Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Character = Player.Character or Player.CharacterAdded:Wait() and Player.Character

local Direction = Vector3.new(0,0,0)
local Rotation = 0

local RootPart = Character:WaitForChild("HumanoidRootPart")
local Humanoid = Character:WaitForChild("Humanoid")

local KeysPressed = {}
local Module = {}

local Keycode = Enum.KeyCode

local Enabled = false

local function Lerp(A, B, C)
	return A + (B - A) * C
end

RunService.Heartbeat:Connect(function(Delta)
	local RootPartAlignOrientation = RootPart:FindFirstChildOfClass("AlignOrientation")
	if not RootPartAlignOrientation then return end
	
	local LookVectors = {
		[Keycode.W] = RootPartAlignOrientation.CFrame.LookVector;
		[Keycode.S] = -RootPartAlignOrientation.CFrame.LookVector;
		[Keycode.Up] = RootPartAlignOrientation.CFrame.LookVector;
		[Keycode.Down] = -RootPartAlignOrientation.CFrame.LookVector;
	}

	local Rotation_Amounts = {
		[Keycode.A] = 70;
		[Keycode.D] = -70;
		[Keycode.Left] = 70;
		[Keycode.Right] = -70;
	}

	local RealDirection = Vector3.new(0,0,0)

	for Keycode, ToAdd in LookVectors do
		if KeysPressed[Keycode] then
			RealDirection += ToAdd
		end
	end

	if not Enabled or Module.PlayerRotating then
		Humanoid:MoveTo(RootPart.Position)

		return
	end

	local NotMoving = RealDirection == Vector3.zero

	local RunInput = KeysPressed[Keycode.LeftShift]
	local BackwardsInput = KeysPressed[Keycode.S]
	local ForwardsInput = KeysPressed[Keycode.W]

	local QuickRotationInput = KeysPressed[Keycodes["Quick rotation"]]
	local QuickRotationMimick = RunInput and BackwardsInput and not ForwardsInput

	if QuickRotationMimick or (QuickRotationInput and NotMoving) then
		local FirstT = RunInput
		local SecondT = BackwardsInput

		if QuickRotationInput then
			FirstT = QuickRotationInput
			SecondT = tick()
		end

		local TimeDifference = math.abs(FirstT - SecondT)
		local UnderTimeLimit = TimeDifference <= 0.05 * (Delta * 60)

		if UnderTimeLimit then
			Module.PlayerRotating = true

			local Connection
			local Info = Enum._CameraInfo.Axis

			local OldYaw = Info.Yaw

			local TimeToTurn = 0.4
			local TimePassed = 0

			Tweens:CreateVariableTween(0, TweenInfo.new(TimeToTurn, Enum.EasingStyle.Linear, Enum.EasingDirection.In), 1, function(Alpha)
				Info.Yaw = Lerp(OldYaw, 0, Alpha)
			end):Play()

			Connection = RunService.RenderStepped:Connect(function(DeltaTime)
				local HasTime = TimePassed < TimeToTurn
				TimePassed += DeltaTime

				Enum._BodyForces.Yaw += math.rad((DeltaTime / TimeToTurn) * 180)

				if HasTime then return end

				Module.PlayerRotating = false
				Connection:Disconnect()
			end)

			if QuickRotationInput then
				KeysPressed[Keycodes["Quick rotation"]] = nil
			else
				KeysPressed[Keycode.LeftShift] = nil
				KeysPressed[Keycode.S] = nil
			end
		end
	end

	for Keycode, DegreesPerSec in (Rotation_Amounts) do
		if KeysPressed[Keycode] then
			local RealDegreePerSec = DegreesPerSec

			if NotMoving then
				RealDegreePerSec = DegreesPerSec > 0 and 180 or -180
			end

			Rotation += Delta / 1 * RealDegreePerSec
		end
	end

	if Rotation and Rotation ~= 0 then
		Enum._BodyForces.Yaw += math.rad(Rotation)
		Rotation = 0
	end

	Humanoid:Move(RealDirection)
end)

UserInputService.InputBegan:Connect(function(Input, processed)
	if processed then return end
	KeysPressed[Input.KeyCode] = tick()
end)

UserInputService.InputEnded:Connect(function(Input, processed)
	if processed then return end
	KeysPressed[Input.KeyCode] = nil
end)

function Module:Enable(Boolean : boolean)
	Enabled = Boolean
end

FootstepSounds.Setup()

return Module