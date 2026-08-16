local PathfindingService = game:GetService("PathfindingService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GanadoFunctions = {}

local Assets = ReplicatedStorage.Assets
local EnemyModels = Assets.Enemies
local GanadoModels = EnemyModels.Ganados

local EnemiesFolder = workspace.Enemies

local Framework = ReplicatedStorage.Framework

local Packages = Framework.Packages
local Mechanics = Framework.Mechanics

local Parent = script.Parent.Parent

local RagdollSystem = require(Mechanics.RagdollSystem)

local Types = require(Parent.Types)
local Shared = require(Parent.Shared)
local TweenService = require(Parent.Tweens)

local ExtraFunctions = require(Packages.ExtraUtilities)
local StateMachine = require(Packages.StateMachine)
local Signals = require(Packages.Signals)

local AnimationSystem = require(Mechanics.AnimationSystem)
local AnimationsFolder = AnimationSystem:GetAnimationsOf("Enemy").AxeGanado :: Folder

local function FolderToAnims(Animator : Animator, Folder : Folder)
	local ToReturn = {}

	for _, Animation in Folder:GetChildren() do
		if not Animation:IsA("Animation") then
			ToReturn[Animation.Name] = FolderToAnims(Animator, Animation)
		else
			ToReturn[Animation.Name] = Animator:LoadAnimation(Animation)
		end
	end

	return ToReturn
end

GanadoFunctions.MoveTowardsTarget = Shared.MoveTowardsTarget

function GanadoFunctions:CheckForPlayers() : Player
	local self = self :: Types.Ganado

	local Player = ExtraFunctions:GetClosestPlayerTo(self.Model.Head.Position, true, 200)

	if Player then
		self.Agroed = true
		self.Target = Player
		self.OnAgro:Fire(Player)
	end

	return Player
end

function GanadoFunctions:TakeDamage(Damage : number, Bodypart : Part)
	local self = self :: Types.Ganado
	local Humanoid = self.Model.Humanoid :: Humanoid

	Humanoid:TakeDamage(Damage)
	self.OnBeingHit:Fire(Bodypart)
end

function GanadoFunctions:Activate()
	local self = self :: Types.Ganado

	local Settings = {
		["Attacking"] = {
			Cooldown = 3;
			AttackAngle = 7;
			StartEnd = Vector2.new(0.2, 0.6);

			LookAtTarget = true;
		};

		SmallestDistanceBeforeAttacking = 5;
		DistanceBeforeRunning = 25;

		--Ignore this part if canthrowobject is false cuz the ganado wont use this variable if that's false
		DistanceBeforeThrowingObject = 20;
	}

	local States = {
		self.StunnedState;
		self.AttackingState;
		self.WalkingState;
		self.RunningState;
		self.IdleState;
	}

	local DistanceFromTarget

	local CanRun
	local TargetInRange
	local RangeBoosted = false

	local Humanoid = self.Model.Humanoid :: Humanoid
	local Animator = Humanoid.Animator :: Animator

	local LastStunThread

	local function StopAllAnims(...)
		local Exceptions = {...}

		for _, Animation : Animation in Animator:GetPlayingAnimationTracks() do
			if table.find(Exceptions, Animation) then continue end

			Animation:Stop()
		end
	end

	-- \\ requirements //

	self.AttackingState:AddRequirement(function()
		return TargetInRange and not self.Frozen
	end)

	self.RunningState:AddRequirement(function()
		return self.Target and CanRun and not self.Frozen
	end)

	self.WalkingState:AddRequirement(function()
		return self.Target and not CanRun and not self.Frozen
	end)

	-- \\ activations //

	self.IdleState.OnActivation:Connect(function()
		StopAllAnims(self.Animations.Idle, self.Animations.Agro)
		self.Animations.Idle:Play()
	end)

	self.WalkingState.OnActivation:Connect(function()
		StopAllAnims(self.Animations.Walking, self.Animations.Agro)
		self.Animations.Walking:Play()

		Settings.DistanceBeforeRunning += 5

		Humanoid.WalkSpeed = self.Stats.WalkSpeed
	end)

	self.RunningState.OnActivation:Connect(function()
		StopAllAnims(self.Animations.Running, self.Animations.Agro)
		self.Animations.Running:Play()

		Settings.DistanceBeforeRunning -= 5

		Humanoid.WalkSpeed = self.Stats.RunSpeed
	end)

	-- \\ while loops //

	self.WalkingState.WhileEnabled:Connect(function()
		self:MoveTowardsTarget()
	end)

	self.RunningState.WhileEnabled:Connect(function()
		self:MoveTowardsTarget()
	end)

	self.AttackingState.WhileEnabled:Connect(function()
		StopAllAnims(self.Animations.Attack, self.Animations.Agro)
		Humanoid:MoveTo(self.Model:GetPivot().Position)

		local StartingPivot = self.Model:GetPivot()
		local Rotation = Vector3.new(CFrame.lookAt(StartingPivot.Position, self.Target.Character:GetPivot().Position):ToOrientation())

		local Info = TweenInfo.new(.3, Enum.EasingStyle.Linear, Enum.EasingDirection.In)

		if Settings.Attacking.LookAtTarget then
			TweenService:CreateVariableTween(0, Info, 1, function(Alpha)
				self.Model:PivotTo(StartingPivot:Lerp(CFrame.new(StartingPivot.Position) * CFrame.fromEulerAnglesYXZ(0, Rotation.Y, 0), Alpha) * CFrame.Angles(0,math.rad(Settings.Attacking.AttackAngle), 0))
			end):Play()
		end

		self.Model.PrimaryPart.Anchored = true
		task.delay(Info.Time, function()
			self.Model.PrimaryPart.Anchored = false
		end)

		local Weapon = self.Model:FindFirstChild("Weapon", true) :: Part
		if not Weapon then warn("Weapon missing!") return end

		local WeaponHitbox = Weapon.Size

		self.Animations.Attack:Play()
		self.Animations.Attack.Looped = false

		local HitReg = task.delay(Settings.Attacking.StartEnd.X, function()
			local Debounce = false

			while true do
				if Debounce then
					break
				end

				local CurrentPlayerState = StateMachine:GetActiveStateFor("Player")
				local Instances = workspace:GetPartBoundsInBox(Weapon:GetPivot(), WeaponHitbox)

				for _, Part : Part in Instances do
					if Debounce then break end
					if self.Dead then break end

					local Model = Part:FindFirstAncestorOfClass("Model")
					local IsPlayer = Players:GetPlayerFromCharacter(Model)
					local OnInvincibilityFrame = CurrentPlayerState.Name == "DoingAction"

					if self.Frozen or OnInvincibilityFrame then
						Debounce = true
						break
					end

					if IsPlayer then
						Debounce = true

						local TargetHumanoid : Humanoid = Model.Humanoid

						TargetHumanoid.Health = math.max(1, TargetHumanoid.Health - self.Stats.Strength)
						break
					end
				end

				RunService.Stepped:Wait()
			end
		end)

		task.delay(Settings.Attacking.StartEnd.Y, function()
			task.cancel(HitReg)
		end)

		task.wait(Settings.Attacking.Cooldown)
	end)

	-- \\ deactivations // --

	self.WalkingState.OnDeactivation:Connect(function()
		Humanoid:MoveTo(self.Model:GetPivot().Position)
	end)

	self.OnAgro:Connect(function()
		self.Animations.Agro:Play()
	end)

	self.OnBeingHit:Connect(function(BodyPart : BasePart)
		local TrueLastThread = LastStunThread

		local function CancelOldThread()
			if TrueLastThread then
				task.cancel(TrueLastThread)
			end

		end

		local StunLogics = {
			["Head"] = function()
				self.KickPrompt.Enabled = true
				CancelOldThread()

				local DesiredAnim = self.Animations.Stuns[BodyPart.Name] :: AnimationTrack
				StopAllAnims(DesiredAnim, self.Animations.Agro)

				DesiredAnim.Looped = false

				DesiredAnim:Play()
				DesiredAnim:AdjustSpeed(0.6)

				DesiredAnim.Ended:Wait()
				self.KickPrompt.Enabled = false

				task.wait(1)
			end,

			["Kick"] = function()
				self.KickPrompt.Enabled = false
				CancelOldThread()

				local TargetPos = BodyPart.CFrame
				local EnemyPos = self.Model:GetPivot()

				local DesiredAnim = self.Animations.Stuns[BodyPart.Name] :: AnimationTrack
				StopAllAnims(DesiredAnim)

				DesiredAnim.Looped = false
				DesiredAnim:Play()

				local Rotation = Vector3.new(CFrame.lookAt(EnemyPos.Position, self.Target.Character:GetPivot().Position):ToOrientation())

				self.Model:PivotTo(CFrame.new(EnemyPos.Position) * CFrame.fromEulerAnglesYXZ(0, Rotation.Y, 0) * CFrame.Angles(0,math.rad(Settings.Attacking.AttackAngle), 0))
				EnemyPos = self.Model:GetPivot()

				local DesiredCF = self.Model:GetPivot() * CFrame.new(Vector3.new(0,0,5))
				local Collided = false

				TweenService:CreateVariableTween(0,TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.In), 1, function(Alpha)
					if Collided then return end

					Collided = ExtraFunctions:CollisionMoveTo(self.Model, self.Model:GetPivot():Lerp(DesiredCF, Alpha))
				end):Play()

				DesiredAnim.Ended:Wait()
			end,
		}

		local Func = StunLogics[BodyPart.Name]
		if not Func then return end

		LastStunThread = task.spawn(function()


			self.StunnedState:ForceEnable(true)
			Humanoid.WalkSpeed = 0

			CancelOldThread()
			Func()

			self.StunnedState:ForceEnable(false)
		end)
	end)

	Humanoid.Died:Connect(function()
		self.Dead = true
		self.KickPrompt:Destroy()
		self.OnDeath:Fire()

		for _, State in States do
			State:Enable(false)
		end

		RagdollSystem.Ragdoll(self.Model)

		task.wait(30)

		self.Model:Destroy()
	end)

	for _, State in States do
		State:Enable(true)
	end

	RunService.Stepped:Connect(function()
		if not self.Agroed then
			self:CheckForPlayers()
			return
		end

		local CurrentPlayerState = StateMachine:GetActiveStateFor("Player")
		RangeBoosted = CurrentPlayerState.Name == "Running"

		DistanceFromTarget = (self.Target.Character:GetPivot():Inverse() * self.Model:GetPivot()).Position.Magnitude

		TargetInRange = (DistanceFromTarget <= Settings.SmallestDistanceBeforeAttacking + (RangeBoosted and 2 or 0))
		CanRun = (DistanceFromTarget >= Settings.DistanceBeforeRunning)
	end)
end

function GanadoFunctions.SetModelUp(Name : string, Position : CFrame, Model : Model) : Model
	Model = Model or ExtraFunctions:ChooseRandom(GanadoModels:GetChildren()) :: Model

	if not Model then return end
	Model = Model:Clone()

	for _, Part in Model:GetDescendants() do
		if Part:IsA("BasePart") then
			Part.CollisionGroup = "Ganado"
		end
	end

	Model.Name = Name
	Model:PivotTo(Position)
	Model.Parent = EnemiesFolder

	return Model
end

function GanadoFunctions.Start(Name, Position : CFrame, Stats : Types.Stats, Model : Model)
	local Model = GanadoFunctions.SetModelUp(Name, Position, Model)

	local Humanoid = Model.Humanoid :: Humanoid
	local Animator = Humanoid.Animator :: Animator

	local Ganado = {
		Stats = Stats;

		Agroed = false;
		Target = false;
		Frozen = false;

		Model = Model; 

		Position = Position.Position;

		StunnedState = StateMachine:New(Model, "Stunned", 7, false);
		AttackingState = StateMachine:New(Model, "Attacking", 6, true);
		RunningState = StateMachine:New(Model, "Running", 5, true);
		WalkingState = StateMachine:New(Model, "Walking", 4, true);
		IdleState = StateMachine:New(Model, "Idle", 3, true);

		OnAgro = Signals:CreateSignal();
		OnStun = Signals:CreateSignal();
		OnAttack = Signals:CreateSignal();
		OnBeingHit = Signals:CreateSignal();
		OnDeath = Signals:CreateSignal();

		Path = PathfindingService:CreatePath({
			AgentRadius = 2,
			WaypointSpacing = 2
		});

		KickPrompt = Instance.new("ProximityPrompt");

		Animations = FolderToAnims(Animator, AnimationsFolder)
	}

	Humanoid.MaxHealth = Ganado.Stats.Health
	Humanoid.Health = Ganado.Stats.Health

	Ganado.KickPrompt.Name = "Kick"
	Ganado.KickPrompt.ClickablePrompt = false
	Ganado.KickPrompt.Enabled = false
	Ganado.KickPrompt.RequiresLineOfSight = false
	Ganado.KickPrompt.Style = Enum.ProximityPromptStyle.Custom
	Ganado.KickPrompt.MaxActivationDistance = 3.5

	Ganado.KickPrompt.Parent = Ganado.Model

	setmetatable(Ganado, {__index = GanadoFunctions})

	Ganado:Activate()
	return Ganado
end

return GanadoFunctions