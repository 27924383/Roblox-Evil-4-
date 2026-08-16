local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local Debris = workspace.Debris

local Framework = ReplicatedStorage.Framework
local Packages = Framework.Packages



local Enum = require(script.Enum)
local NumberTweens = require(script.Tweens)

local Events = require(Packages.Signals)

local System = {}
local Settings = {
	Enabled = Enum._CameraModes.Enabled;
	CurrentType = Enum._CameraTypes.Standard;

	TransitionStarted = Events:CreateSignal();
	TransitionEnded = Events:CreateSignal();

	Transitioning = false;
	TransitionTweens = {};
}

local function DeepClone(Table : {})
	local Cloned = {}

	for Index, Value in Table do
		local IsTable = typeof(Value) == "table"

		Cloned[Index] = (IsTable and DeepClone(Value)) or Value
	end

	return Cloned
end

function System.Start()
	local Player = Players.LocalPlayer
	local Character = Player.Character or Player.CharacterAdded:Wait()

	local Humanoid = Character.Humanoid :: Humanoid

	local RootPart = Character.HumanoidRootPart :: Part
	local Camera = workspace.CurrentCamera

	local RootOrientation = script.AlignOrientation:Clone()
	local SubjectTransition = nil
	local SubjectTween = nil
	local SubjectValue = nil
	local SubjectConnection = nil

	RootOrientation.Attachment0 = RootPart.RootAttachment
	RootOrientation.Parent = RootPart

	Humanoid.AutoRotate = false

	local CollisionParams = RaycastParams.new()
	CollisionParams:AddToFilter({
		Character,
		Debris, 
		workspace.Enemies,
		workspace.Decorations
	})

	local function Load()
		local Type = Enum._CameraTypes.Standard
		local Offset = Type.Offset
		local OffsetVector = Vector3.new(Offset.X, Offset.Y, Offset.Z)

		Enum._CameraTypes.Current = DeepClone(Type)
		Enum._CameraInfo.Subject = RootPart
		Settings.CurrentType = Type

		Camera.CFrame = RootPart:GetPivot() * CFrame.new(OffsetVector)
		Camera.Focus = CFrame.new(RootPart.Position)
		Camera.FieldOfView = Type.FieldOfView

		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter

		while Camera.CameraType ~= Enum.CameraType.Scriptable do
			Camera.CameraType = Enum.CameraType.Scriptable

			RunService.RenderStepped:Wait()
		end
	end

	local function EndOldTransitionTweens()
		for _, Tween in Settings.TransitionTweens do
			Tween:Stop()
		end

		table.clear(Settings.TransitionTweens)
	end

	local function TweenVariablesOf(CurrentMode, DesiredMode, TweenInfoData)
		for PropertyName, PropertyValue in CurrentMode do
			local IsTable = typeof(PropertyValue) == "table"
			local IsBoolean = typeof(PropertyValue) == "boolean"

			if IsTable then
				TweenVariablesOf(PropertyValue, DesiredMode[PropertyName], TweenInfoData)
			else
				local DesiredValue = DesiredMode[PropertyName]

				if not IsBoolean then
					local Tween = NumberTweens:CreateVariableTween(PropertyValue, TweenInfoData, DesiredValue, function(Val)
						CurrentMode[PropertyName] = Val
					end)

					Settings.TransitionTweens[Tween] = Tween

					Tween.OnEnd:Once(function()
						Settings.TransitionTweens[Tween] = nil
					end)

					Tween:Play()
				else
					CurrentMode[PropertyName] = DesiredValue
				end
			end    
		end
	end

	function System.ChangeCameraMode(DesiredOne : "Enum._CameraTypes", Time : number)
		local Types = Enum._CameraTypes
		local Info = Enum._CameraInfo

		local IsSame = Settings.CurrentType == DesiredOne
		if IsSame then return end

		local DesiredName = "Unknown"
		for Name, Type in Types do
			if Type == DesiredOne then
				DesiredName = Name
				break
			end
		end

		local DesiredCamera = DesiredOne :: any
		local TransitionInfo = TweenInfo.new(Time, Enum.EasingStyle.Linear, Enum.EasingDirection.In)

		Settings.TransitionStarted:Fire(Types.Current, DesiredOne)
		Settings.Transitioning = true

		EndOldTransitionTweens()
		Settings.CurrentType = DesiredOne
		TweenVariablesOf(Types.Current, DesiredOne, TransitionInfo)

		local OldYaw = Info.Axis.Yaw
		local OldPitch = Info.Axis.Pitch

		local OldCamCF = Camera.CFrame
		local CameraRot = Vector3.new(OldCamCF:ToOrientation())

		local LastTween

		local Tweens = {
			NumberTweens:CreateVariableTween(0, TransitionInfo, 1, function(Alpha)
				Alpha = 1 - Alpha

				Info.Axis.Pitch = OldPitch * Alpha
				Info.Axis.Yaw = OldYaw * Alpha

			end);

			NumberTweens:CreateTween(RootOrientation, TransitionInfo, {CFrame = CFrame.fromEulerAnglesXYZ(0, CameraRot.Y,0)})
		}

		for _, Tween in Tweens do
			Tween:Play()

			LastTween = Tween
		end

		LastTween.OnEnd:Once(function(Status)
			local Failed = Status == Enum.TweenStatus.Canceled
			if Failed then return end

			Settings.Transitioning = false
			Settings.TransitionEnded:Fire(DesiredOne, Types.Current)
		end)
	end

	function System.ChangeCameraSubject(DesiredOne : "Object", Time)
		DesiredOne = DesiredOne or RootPart
		local DesiredSubject = DesiredOne :: BasePart

		local LastSubject = Enum._CameraInfo.Subject :: BasePart
		local IsSame = LastSubject == DesiredOne
		if IsSame then return end

		if SubjectTween then
			SubjectTween:Cancel()
			SubjectTween = nil
		end

		if SubjectConnection then
			SubjectConnection:Disconnect()
			SubjectConnection = nil
		end

		if SubjectValue then
			SubjectValue:Destroy()
			SubjectValue = nil
		end

		Enum._CameraInfo.Subject = DesiredSubject

		if not Time or Time <= 0 then
			SubjectTransition = nil
			return
		end

		local Transition = {
			Start = LastSubject:GetPivot();
			End = DesiredSubject:GetPivot();
			CFrame = LastSubject:GetPivot();
		}

		SubjectTransition = Transition

		local Value = Instance.new("CFrameValue")
		Value.Value = Transition.Start

		local Connection = Value.Changed:Connect(function(NewValue)
			if SubjectTransition ~= Transition then return end

			Transition.CFrame = NewValue
		end)

		local Tween = TweenService:Create(Value, TweenInfo.new(Time, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {Value = Transition.End})
		SubjectValue = Value
		
		SubjectConnection = Connection
		SubjectTween = Tween

		Tween.Completed:Connect(function(Status)
			if SubjectTransition ~= Transition then return end
			if Status == Enum.PlaybackState.Cancelled then return end

			SubjectTransition = nil
			SubjectTween = nil
			
			SubjectConnection = nil
			SubjectValue = nil
			
			Connection:Disconnect()
			Value:Destroy()
		end)

		Tween:Play()
	end

	function System.LinkSubject(DesiredOne : "Object to link")
		Enum._CameraInfo.LinkSubject = DesiredOne
	end

	function System.Enabled(Mode : "Enum._CameraModes")
		Settings.Enabled = Mode or Enum._CameraModes.DisabledWithoutUpdates
	end

	local Updates = {
		Camera = function(DeltaTime)
			local Info = Enum._CameraInfo
			local Type = Enum._CameraTypes.Current

			local Offset = Type.Offset

			local Subject = Info.Subject :: BasePart
			local LinkSubject = Info.LinkSubject :: BasePart

			local OffsetVector = Vector3.new(Offset.X, Offset.Y, Offset.Z)

			local SubjectCFrame = Subject:GetPivot()
			local Transition = SubjectTransition

			if Transition then
				SubjectCFrame = Transition.CFrame
			end
			local LinkCFrame = LinkSubject and LinkSubject:GetPivot()

			if LinkSubject then
				local LinkOffset = LinkCFrame:ToObjectSpace(SubjectCFrame).Position * Vector3.new(0,0,1)

				SubjectCFrame *= CFrame.new(-LinkOffset)
			end

			local DesiredCFrame = SubjectCFrame * CFrame.new(OffsetVector)
			local DesiredPosition = DesiredCFrame.Position
			local Direction = DesiredPosition - SubjectCFrame.Position
			local HasDistance = Direction.Magnitude > 0
			local Cast = HasDistance and workspace:Spherecast(SubjectCFrame.Position, .4, Direction, CollisionParams)

			if Cast then
				local CollisionOffset = Cast.Normal * .4

				DesiredPosition = Cast.Position + CollisionOffset
			end

			Camera.CFrame = CFrame.new(DesiredPosition) * DesiredCFrame.Rotation
			Camera.Focus = CFrame.new(SubjectCFrame.Position)
			Camera.FieldOfView = Type.FieldOfView
		end,

		Axis = function(DeltaTime)
			local Info = Enum._CameraInfo
			local Body = Enum._BodyForces

			local PitchAngle = CFrame.Angles(Info.Axis.Pitch, 0, 0)
			local YawAngle = CFrame.Angles(0, Info.Axis.Yaw, 0)
			local BodyAngle = CFrame.Angles(0, Body.Yaw, 0)

			RootOrientation.CFrame *= BodyAngle
			Camera.CFrame *= YawAngle * PitchAngle
			
			Body.Yaw = 0
		end,
	}

	RunService.RenderStepped:Connect(function(DeltaTime)
		local Invalid = Settings.Enabled == Enum._CameraModes.DisabledWithoutUpdates
		if Invalid then return end

		Updates.Camera(DeltaTime)
		Updates.Axis(DeltaTime)

		local Enabled = Settings.Enabled == Enum._CameraModes.Enabled
		if not Enabled then return end

		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
	end)

	UserInputService.InputChanged:Connect(function(InputObject, Processed)
		if Processed then return end

		local State = Settings.Enabled
		local Enabled = State == Enum._CameraModes.Enabled

		local OnTransition = Settings.Transitioning

		if not Enabled then return end
		if OnTransition then return end

		local Valid = InputObject.UserInputType == Enum.UserInputType.MouseMovement
		if not Valid then return end

		local Delta = InputObject.Delta

		local Info = Enum._CameraInfo
		local Types = Enum._CameraTypes

		local Type = Types.Current

		local Sensibility = Info.Sensibility
		local TypeSensibility = Type.Sensibility

		local OldPitch = Info.Axis.Pitch
		local OldYaw = Info.Axis.Yaw

		local X = -math.rad(math.clamp(Delta.X, -20, 20)) * Sensibility.X * TypeSensibility
		local Y = -math.rad(math.clamp(Delta.Y, -20, 20)) * Sensibility.Y * TypeSensibility

		local NewPitch = math.clamp(OldPitch + Y, math.rad(-Types.Current.MaxAngles.Down), math.rad(Types.Current.MaxAngles.Up))
		local NewYaw = math.clamp(OldYaw + X, math.rad(-Types.Current.MaxAngles.Right), math.rad(Types.Current.MaxAngles.Left))

		Info.Axis.Pitch = NewPitch
		Info.Axis.Yaw = NewYaw

		local SupposedYaw = (OldYaw + X)

		local OverLimit = SupposedYaw ~= Info.Axis.Yaw
		local BodyRotates = Type.BodyRotation

		if not OverLimit or not BodyRotates then return end
		local BodyRotation = (SupposedYaw - Info.Axis.Yaw) * 2

		Enum._BodyForces.Yaw += BodyRotation
	end)

	Load()

	return Enum
end

return System