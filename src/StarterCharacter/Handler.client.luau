local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Player = Players.LocalPlayer
local Framework = ReplicatedStorage.Framework

local Mechanics = Framework.Mechanics
local Packages = Framework.Packages
local Data = Framework.Data

local HudSystem = require(Mechanics.HudSystem)
local DataSystem = require(Mechanics.DataSystem)
local Enum = require(Mechanics.CameraSystem.Enum)
local CameraSystem = require(Mechanics.CameraSystem)
local MovementSystem = require(Mechanics.MovementSystem)

local States = require(Data.States)

local LaserAttachment = require(Packages.LaserAttachment)
local StateMachine = require(Packages.StateMachine)

local function MoveArms()
	local Character = Player.Character
	if not Character then return end

	local CamInfo = Enum._CameraInfo.Axis
	local CurrentState = StateMachine:GetActiveStateFor("Player")

	local RightUpperArm = Character:FindFirstChild("RightUpperArm", true)
	local LeftUpperArm = Character:FindFirstChild("LeftUpperArm", true)
	local Head = Character:FindFirstChild("Head")

	local RightShoulder = RightUpperArm:FindFirstChild("RightShoulder", true)
	local LeftShoulder = LeftUpperArm:FindFirstChild("LeftShoulder", true)

	local HeadRotation = Head:FindFirstChild("HeadRotationM6", true)

	local ArmMovement = (CurrentState == States.Aiming) or (CurrentState == States.Reloading) or (CurrentState == States.Knife)

	if ArmMovement then
		RightShoulder.C0 = CFrame.new(RightShoulder.C0.Position) * CFrame.Angles(CamInfo.Pitch, 0, 0)
		LeftShoulder.C0 = CFrame.new(LeftShoulder.C0.Position) * RightShoulder.C0.Rotation
	else
		RightShoulder.C0 = RightShoulder.C0:Lerp(CFrame.new(RightShoulder.C0.Position), .1)
		LeftShoulder.C0 = LeftShoulder.C0:Lerp(CFrame.new(LeftShoulder.C0.Position), .1)
	end

	HeadRotation.C0 = CFrame.new(HeadRotation.C0.Position) * CFrame.Angles(CamInfo.Pitch * 0.7, CamInfo.Yaw * 0.75, 0)
end

local function RenderSteppedUpdates()
	MoveArms()
	LaserAttachment.Update()
end

RunService.Heartbeat:Connect(RenderSteppedUpdates)

States.OnCutscene.OnActivation:Connect(function()
	MovementSystem:Enable(false)
end)

States.OnCutscene.OnDeactivation:Connect(function()
	MovementSystem:Enable(true)
end)

CameraSystem:Start()
HudSystem.Setup()

CameraSystem.Enabled(Enum._CameraModes.Enabled)
MovementSystem:Enable(true)