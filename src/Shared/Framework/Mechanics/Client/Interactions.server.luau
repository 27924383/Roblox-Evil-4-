local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local ProximityPromptService = game:GetService("ProximityPromptService")

local Player = Players.LocalPlayer

local PlayerGui = Player.PlayerGui
local Character = Player.Character or Player.CharacterAdded:Wait() 

local ActionGui = PlayerGui:WaitForChild("Action", 999)

Player.CharacterAdded:Connect(function(char) 
	Character = char 
end)

local Framework = ReplicatedStorage.Framework
local Assets = ReplicatedStorage.Assets

local PlayerAnimations = Assets.Animations.Player

local Packages = Framework.Packages
local Mechanics = Framework.Mechanics
local Data = Framework.Data

local CameraSystem = require(Mechanics.CameraSystem)
local Enum = require(Mechanics.CameraSystem.Enum)

local MovementSystem = require(Mechanics.MovementSystem)
local InventorySystem = require(Mechanics.InventorySystem)
local AnimationSystem = require(Mechanics.AnimationSystem)
local EnemySystem = require(Mechanics.EnemySystem)
local HudSystem = require(Mechanics.HudSystem)

local TypewriterText = require(Packages.TypewriterText)
local ExtraFunctions = require(Packages.ExtraUtilities)
local StateMachine = require(Packages.StateMachine)
local Utilities = require(Packages.Utilities)

local Keycodes = require(Data.Keycodes)
local States = require(Data.States)

local ActionUi = ActionGui.ActionUI
local ActionText = ActionGui.ActionText

local Debounce = false
local PromptInRange = false
local ExamineSkipped = false
local OnInventory = false

local KickHitboxVisible = false

local ExamineThread
local OnAction = States.OnAction

local PromptFunctions = {}

local function MakePart(Info : {})
	local Part = Instance.new("Part")
	Part.Anchored = true
	Part.CanCollide = false
	Part.CanTouch = false
	Part.Size = Vector3.new(2,2,2)
	Part.CanQuery = false

	for i, v in Info do
		Part[i] = v
	end

	Part.Parent = workspace.Debris
	Part.Transparency = .8
	Debris:AddItem(Part, .5)

	return Part
end

local function GetEnemies(Table)
	local List = {}

	for _, Part in Table do
		local Character = Part.Parent:IsA("Model") and Part.Parent
		if not Character then continue end

		local Valid = not table.find(List, Character) and Character:FindFirstChild("Humanoid")
		if not Valid then continue end
		
		if Valid.Health <= 0 then continue end
		
		table.insert(List, Character)
	end

	return List
end

local function GetInRange(Character)
	local HitboxSize = Vector3.new(7,4,3.5)
	local CFrame = Character:GetPivot() * CFrame.new(0,0,-HitboxSize.Z / 2)

	local Parts = workspace:GetPartBoundsInBox(CFrame, HitboxSize)

	if KickHitboxVisible then
		MakePart({CFrame = CFrame, Size = HitboxSize})
	end

	return GetEnemies(Parts)
end

ProximityPromptService.PromptShown:Connect(function(Prompt)
	if Debounce then return end

	ActionUi.ActionName.Text = Prompt.Name
	PromptInRange = true

	ActionUi.Visible = true
end)

ProximityPromptService.PromptHidden:Connect(function()
	PromptInRange = false

	ActionUi.Visible = false
end)

local function AddFunctionToAction(ActionName : string, Function : (Prompt : ProximityPrompt) -> nil)
	PromptFunctions[ActionName] = Function
end

local function GetActionByName(Name : string)
	return PromptFunctions[Name] or function()
		warn("Function for", Name, "Is missing!")
	end
end

States.OnAction.OnTrigger:Connect(function(Enabled)
	MovementSystem:Enable(not Enabled)
end)

States.OnCutscene.OnTrigger:Connect(function(Enabled)
	MovementSystem:Enable(not Enabled)
end)

States.OnInventory.PreActivation:Connect(function()
	OnInventory = true
end)

States.OnInventory.OnDeactivation:Connect(function()
	OnInventory = false
end)

AddFunctionToAction("Jump", function(Prompt)
	OnAction:ForceEnable(true)

	local Humanoid = Character:FindFirstChildOfClass("Humanoid")
	local Animator = Humanoid:FindFirstChildOfClass("Animator")

	local JumpingProperties = Prompt.Parent.Parent.Parent

	local Allowed = JumpingProperties.Allowed
	local BackFourth = JumpingProperties.BackFourth
	local UsesSubject = JumpingProperties.UsesSubject

	if not Allowed.Value then
		OnAction:ForceEnable(false)
		return
	end

	local Start = JumpingProperties.Start
	local End = JumpingProperties.End

	local Category = Prompt.Parent.Parent.Parent
	local Animation = Category:FindFirstChildOfClass("Animation")

	if Start and End and Animation then
		local DistOne = (Start.Position - Character.PrimaryPart.Position).Magnitude
		local DistTwo = (End.Position - Character.PrimaryPart.Position).Magnitude

		local NearestBlock
		local FarthestBlock

		NearestBlock = (DistOne < DistTwo and Start) or End
		FarthestBlock = (NearestBlock ~= Start and Start) or End 

		local EndPosition = CFrame.new(FarthestBlock.Position) * NearestBlock.CFrame.Rotation
		local Tween = TweenService:Create(Character.HumanoidRootPart, TweenInfo.new(.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {CFrame = CFrame.new(Vector3.new(NearestBlock.Position.X, Character.PrimaryPart.Position.Y, NearestBlock.Position.Z)) * NearestBlock.CFrame.Rotation})

		CameraSystem.Enabled(Enum._CameraModes.Disabled)
		CameraSystem.ChangeCameraSubject(Character.UpperTorso)
		CameraSystem.ChangeCameraMode(Enum._CameraTypes.Jumping, .4)
		
		Character.HumanoidRootPart.Anchored = true
		
		Tween:Play()
		Tween.Completed:Wait()

		local PlayableAnim = AnimationSystem.Play(Character, Category, Animation.Name, {Looped = true, Priority = Enum.AnimationPriority.Action3})
		local BreakMarker = PlayableAnim:GetMarkerReachedSignal("Break")

		local _ = BreakMarker and BreakMarker:Once(function()
			local Window = JumpingProperties.Parent:FindFirstChildOfClass("Part")
			if not Window then return end

			Window:Destroy()
		end)

		PlayableAnim.DidLoop:Wait()
		PlayableAnim:Stop(0)

		Player.Character:PivotTo(EndPosition)
		Character.HumanoidRootPart.Anchored = false
		
		task.wait(.1)
		
		task.spawn(function()
			task.wait(.2)

			OnAction:ForceEnable(false)
		end)
		
		CameraSystem.ChangeCameraSubject(Character.HumanoidRootPart)
		CameraSystem.ChangeCameraMode(Enum._CameraTypes.Standard, .2)
		CameraSystem.Enabled(Enum._CameraModes.Enabled)
	end
end)

AddFunctionToAction("Take", function(Prompt)
	local ObjectToTake = Prompt.Object.Value
	local Amount = ObjectToTake:GetAttribute("Amount")

	InventorySystem.Take(ObjectToTake, Amount or 1)
end)

AddFunctionToAction("Kick", function(Prompt)
	local Animation = PlayerAnimations.Kicking
	
	OnAction:ForceEnable(true)
	
	local Kick = AnimationSystem.Play(Character, PlayerAnimations, "Kicking")
	Kick:AdjustSpeed(1.3)
	
	local Sound = SoundService.Combat.Kick
	
	local TimePassed = 0
	local Hitreg = Vector2.new(.3, .5)

	local TimeStart = Hitreg.X
	local TimeEnd = Hitreg.Y

	local Connection
	local Blacklist = {Character}
	
	local function EndSequence()
		Connection:Disconnect()
	end
	
	local StartedBefore = false

	Connection = RunService.Heartbeat:Connect(function(DeltaTime)
		TimePassed += DeltaTime

		local CanStart = TimePassed >= TimeStart
		local ShouldEnd = TimePassed >= TimeEnd

		local WillEnd = ShouldEnd and StartedBefore

		if WillEnd then return end
		if not CanStart then return end
		StartedBefore = true
		
		local InRange = GetInRange(Character)
		local TimeTillHit = (TimeStart - TimePassed)

		for _, Enemy in InRange do
			local AlreadyLooped = Blacklist[Enemy] or table.find(Blacklist, Enemy)
			if AlreadyLooped then continue end

			Blacklist[Enemy] = task.delay(TimeTillHit, function()
				local Ganado = EnemySystem:GetEnemyByModel(Enemy)
				
				Ganado:TakeDamage(23, {Name = "Kick", CFrame = Character:GetPivot()})
				
				if Sound.IsPlaying then return end
				Sound:Play()
			end)
		end
	end)

	Kick.Stopped:Wait()

	OnAction:ForceEnable(false)
end)

AddFunctionToAction("Examine", function(Prompt)
	local Info = TweenInfo.new(.4)
	
	OnAction:ForceEnable(true)
	HudSystem.EnableHud(false, Info)
	CameraSystem.Enabled(Enum._CameraModes.Disabled)

	local Text = Prompt.ObjectText
	local SplitText = string.split(Text, ". ")

	for _, Text in SplitText do
		local SkipsDot = string.find(Text, "!") or string.find(Text, "?") or string.find(Text, ".")
		local ToAdd = SkipsDot and "" or "."
		
		Text = Text .. ToAdd
		
		ExamineThread = task.defer(function()
			TypewriterText.Typewrite(Text, function(ToBeWritten)
				ActionText.Text = ToBeWritten

				if ExamineSkipped then
					ExamineSkipped = false
					ActionText.Text = Text
					task.wait(.4)
					return true
				end
			end)

			ExtraFunctions:WaitFor(2, function()
				return ExamineSkipped
			end)

			ExamineThread = nil
		end)

		while ExamineThread do
			RunService.Stepped:Wait()
		end

		ActionText.Text = ""
		ExamineSkipped = false
	end

	CameraSystem.Enabled(Enum._CameraModes.Enabled)
	HudSystem.EnableHud(true, Info)
	OnAction:ForceEnable(false)
end)

ProximityPromptService.PromptTriggered:Connect(function(Prompt)
	local CurrentState = StateMachine:GetActiveStateFor("Player")

	local AllowedStates = {
		"Idle";
		"Walking";
		"Running"
	}

	local IsRotating = MovementSystem.PlayerRotating
	local Invalid = not table.find(AllowedStates, CurrentState.Name)

	if Debounce then return end
	if OnInventory then return end
	if IsRotating then return end
	if Invalid then return end

	Debounce = true
	ActionUi.Visible = false

	local DesiredFunction = GetActionByName(Prompt.Name)
	DesiredFunction(Prompt)

	if PromptInRange then
		ActionUi.Visible = true
	end

	Debounce = false
end)

Utilities.KeyDown:Connect(Keycodes.Select, function()
	if ExamineThread then
		ExamineSkipped = true
	end
end)