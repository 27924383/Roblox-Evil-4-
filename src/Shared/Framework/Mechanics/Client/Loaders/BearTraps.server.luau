local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = ReplicatedStorage.Assets
local Animations = Assets.Animations

local TrapModel = Assets.Trap
local TrapAnims = Animations["Bear Trap"]

local Framework = ReplicatedStorage.Framework

local Mechanics = Framework.Mechanics
local Data = Framework.Data

local Player = Players.LocalPlayer

local States = require(Data.States)

local AnimationSystem = require(Mechanics.AnimationSystem)
local MovementSystem = require(Mechanics.MovementSystem)
local CameraSystem = require(Mechanics.CameraSystem)

local CamEnum = require(Mechanics.CameraSystem.Enum)

local Traps = CollectionService:GetTagged("Bear Trap")
local ActiveTraps = {}

local function IsPlayer(Part : Part)
	local Parent = Part:FindFirstAncestorWhichIsA("Model")
	if not Parent then return end

	local IsPlayer = Players:GetPlayerFromCharacter(Parent)
	return IsPlayer
end

local function HandleTrapCollision(Trap)
	local HitBox = Trap.HitBox
	local Connection

	Connection = HitBox.Touched:Connect(function(Part)
		local Valid = IsPlayer(Part) :: Player
		if not Valid then return end

		local Character = Valid.Character :: Model
		if not Character then return end
		Connection:Disconnect()

		local RootPart = Character.HumanoidRootPart
		local UpperTorso = Character.UpperTorso

		local Align = RootPart:FindFirstChildOfClass("AlignOrientation") :: AlignOrientation
		local PointLight = Instance.new("PointLight", UpperTorso)

		local PlayerRot = Align.CFrame.Rotation
		local TrapRot = PlayerRot * CFrame.Angles(0, math.rad(90), 0)

		local PlayerCFrame = CFrame.new(Trap:GetPivot().Position) * PlayerRot * CFrame.new(-0.6, 3, 0.6)
		local TrapCFrame = CFrame.new(Trap:GetPivot().Position) * TrapRot

		Trap:PivotTo(TrapCFrame)
		Character:PivotTo(PlayerCFrame)

		States.Bear_Trapped:ForceEnable(true)

		AnimationSystem.Play(Character, TrapAnims, "Escape", {Looped = false})
		local TrapEscape = AnimationSystem.Play(Trap, TrapAnims, "TrapEscape", {Looped = false})
		
		task.delay(TrapEscape.Length, function()
			TrapEscape:Play()
			
			TrapEscape.TimePosition = TrapEscape.Length - .001
			TrapEscape:AdjustSpeed(0)
		end)
		
		Debris:AddItem(PointLight, 3)
		task.wait(3)

		States.Bear_Trapped:ForceEnable(false)	
	end)
end

local function SetupTrapModels()
	for _, Trap in Traps do
		local IsClosed = Trap:GetAttribute("Closed")
		local Clone = TrapModel:Clone()

		local Pivot = Trap:GetPivot()
		local Parent = Trap.Parent

		Clone:PivotTo(Pivot)

		Clone:SetAttribute("Closed", IsClosed)
		Clone.Parent = Parent

		if not IsClosed then
			table.insert(ActiveTraps, Clone)
		end

		Trap:Destroy()
	end

	for _, Trap in ActiveTraps do
		HandleTrapCollision(Trap)
	end
end

States.Bear_Trapped.OnTrigger:Connect(function(Enabled)
	local Character = Player.Character
	if not Character then return end

	local Humanoid = Character.Humanoid :: Humanoid
	local RootPart = Character.HumanoidRootPart :: BasePart

	local Damage = (Enabled and 15) or 0

	local CamEnabled = (Enabled and CamEnum._CameraModes.Disabled) or CamEnum._CameraModes.Enabled
	local CamMode = (Enabled and CamEnum._CameraTypes.Jumping) or CamEnum._CameraTypes.Standard
	local CamSubject = (Enabled and Character.UpperTorso) or RootPart

	CameraSystem.Enabled(CamEnabled)
	CameraSystem.ChangeCameraMode(CamMode, .4)
	CameraSystem.ChangeCameraSubject(CamSubject)

	Humanoid:TakeDamage(Damage)
	MovementSystem:Enable(not Enabled)

	RootPart.Anchored = Enabled
end)

SetupTrapModels()
