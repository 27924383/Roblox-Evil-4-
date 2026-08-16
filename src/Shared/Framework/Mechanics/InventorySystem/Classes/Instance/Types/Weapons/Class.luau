local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Debris = workspace.Debris
local Interactable = workspace.Interactables

local Breakable = Interactable.Breakable

local LootBoxes = Breakable.LootBoxes
local Windows = Breakable.Windows
local Crows = Breakable.Crows

local Player = Players.LocalPlayer
local Backpack = Player.Backpack

local Framework = ReplicatedStorage.Framework

local Data = Framework.Data
local Packages = Framework.Packages
local Mechanics = Framework.Mechanics

local Shared = require(script.Parent.Shared)

local InventorySystem = require(Mechanics.InventorySystem)
local CameraSystem = require(Mechanics.CameraSystem)
local EnemySystem = require(Mechanics.EnemySystem)

local Enum = require(Mechanics.CameraSystem.Enum)

local Signals = require(Packages.Signals)
local VFXHandler = require(Packages.VFXHandler)

local States = require(Data.States)

local Class = {}
local Created = {}
local ActiveMelee = {}

Class.__index = Class

local ShotParams = RaycastParams.new()

ShotParams.FilterType = Enum.RaycastFilterType.Exclude
ShotParams:AddToFilter({Debris})

local function HandleHit(Firepower, BodyPart, VFXPosition)
	local Enemy : Model = BodyPart:FindFirstAncestorOfClass("Model")
	local IsPlayer = Enemy and Players:GetPlayerFromCharacter(Enemy)
	local HitSomething = false

	local EnemyHumanoid : Humanoid = Enemy and Enemy:FindFirstChildOfClass("Humanoid")

	local EnemyIsALootbox = BodyPart:IsDescendantOf(LootBoxes) :: Model
	local EnemyIsAWindow = BodyPart:IsDescendantOf(Windows) :: boolean
	local IsACrow = BodyPart:IsDescendantOf(Crows) :: boolean

	if EnemyHumanoid and not IsPlayer then
		local Damage = 14 * Firepower
		local EnemyInstance = EnemySystem:GetEnemyByModel(Enemy)

		if EnemyInstance then
			EnemyInstance:TakeDamage(Damage, BodyPart)
			VFXHandler:PlayEffect("Blood", VFXPosition)
			HitSomething = true
		end
	end

	if EnemyIsALootbox then
		if Enemy then
			Enemy:Destroy()
		else
			BodyPart:Destroy()
		end

		HitSomething = true
	end

	if IsACrow then
		if Enemy then
			Enemy:Destroy()
		else
			BodyPart:Destroy()
		end

		HitSomething = true
	end

	if EnemyIsAWindow and Enemy then
		local Properties = Enemy:FindFirstChild("JumpingProperties")
		local IgnoresEnable = Properties and Properties:FindFirstChild("IgnoresEnable")

		if Properties and not IgnoresEnable then
			local JumpPrompt = Properties.Start.JumpingPrompt.Jump :: ProximityPrompt

			JumpPrompt.Enabled = true
			Properties.Allowed.Value = true
		end

		local WindowPart = Enemy.PrimaryPart or BodyPart

		WindowPart:Destroy()
		HitSomething = true
	end

	return HitSomething
end

function Class.Melee(Model, Stats)
	local CooldownState = States.OnCooldown
	local Parent = Model.Parent and Model.Parent:GetFullName() or "nil"

	if ActiveMelee[Model] then
		return
	end

	if CooldownState.Active then
		return
	end

	local AttackPeriod = Stats.AttackPeriod :: Vector2
	local FiringSpeed = Stats.FiringSpeed :: number
	local Firepower = Stats.Firepower :: number

	local Blade = Model:FindFirstChild("Hitbox", true) :: Part

	assert(Blade, `Blade is missing for {Model.Name}`)

	ActiveMelee[Model] = true

	local TimePassed = 0

	CooldownState:ForceEnable(true)

	local Sound = Shared.GetSound(Model, "Shooting")
	local Animation, IsModule = Shared.GetAnimation(Model, "Shooting")

	if Sound then
		Sound:Play()
	end

	if Animation and IsModule then
		Animation(Model, Stats)
	end

	local Completed = false

	while TimePassed < FiringSpeed do
		local InPeriod = TimePassed >= AttackPeriod.X and TimePassed <= AttackPeriod.Y

		if not Completed and InPeriod then
			local Hits = workspace:GetPartsInPart(Blade)

			for _, Part in Hits do
				local HitSomething = HandleHit(Firepower, Part, Part.Position)

				if HitSomething then Completed = true break end
			end
		end

		TimePassed += RunService.Heartbeat:Wait()
	end

	CooldownState:ForceEnable(false)
	ActiveMelee[Model] = nil
end

function Class:GetStoredAmmo()
	local Items = InventorySystem:GetItemMatches(self.AmmoType)
	local Amount = 0

	for _, Item in Items do
		Amount += Item.Amount
	end

	return Amount
end

function Class:RemoveStoredAmmo(Amount)
	local Item = InventorySystem:GetItem(self.AmmoType)
	if not Item then return end

	Item:RemoveFromStack(Amount)

	return true
end

function Class:CanReload()
	local OnCooldown = States.OnCooldown

	local Capacity = self.Parent:GetStatValue("Capacity")

	local Ammo = self.Ammo
	local StoredAmmo = self:GetStoredAmmo()

	if OnCooldown.Active then return end
	if Ammo >= Capacity then return end
	if StoredAmmo == 0 then return end

	return true
end

function Class:Reload()
	local ReloadingState = States.Reloading
	local OnCooldown = States.OnCooldown

	local Capacity = self.Parent:GetStatValue("Capacity")
	local ReloadSpeed = self.Parent:GetStatValue("Reload Speed")

	local Ammo = self.Ammo
	local StoredAmmo = self:GetStoredAmmo()

	if not self:CanReload() then return end

	CameraSystem.Enabled(Enum._CameraModes.Disabled)

	OnCooldown:ForceEnable(true)
	ReloadingState:ForceEnable(true)

	local BulletsMissingUntilFull = Capacity - Ammo

	local Sound = Shared.GetSound(self.Model, "Reloading")
	local Animation, IsModule = Shared.GetAnimation(self.Model, "Reloading")

	if IsModule then
		Animation(self, Sound)
	end

	local AmountToReload = math.min(StoredAmmo, BulletsMissingUntilFull)
	local WasRemoved = self:RemoveStoredAmmo(AmountToReload)

	if not WasRemoved then
		OnCooldown:ForceEnable(false)
		ReloadingState:ForceEnable(false)
		CameraSystem.Enabled(Enum._CameraModes.Enabled)

		return
	end

	self.Ammo += AmountToReload

	self.OnReload:Fire()

	task.wait(ReloadSpeed)

	OnCooldown:ForceEnable(false)
	ReloadingState:ForceEnable(false)

	CameraSystem.Enabled(Enum._CameraModes.Enabled)

	self.Parent:Update("Status")
end

function Class:Shoot()
	if not self.Model then return end
	if not self.Model.Enabled then return end

	if States.OnCooldown.Active then return end
	if not States.Aiming.Active then return end

	local Ammo = self.Ammo
	local OutOfAmmo = Ammo <= 0

	if OutOfAmmo then
		self:Reload()

		return
	end

	local FiringSpeed = self.Parent:GetStatValue("Firing Speed")

	local Laser = self.Model:FindFirstChild("Laser")
	assert(Laser, "Laser is missing or weapon is melee!, " .. self.Name)

	local Start = Laser:FindFirstChild("Start")
	local End = Laser:FindFirstChild("End")

	assert(Start and End, "Start or end is missing in " .. self.Name .. "'s laser")

	local RayCast = workspace:Raycast(Start.WorldPosition, (End.WorldPosition - Start.WorldPosition).Unit * 150, ShotParams)

	States.OnCooldown:ForceEnable(true)

	self.Ammo -= 1
	self.OnShot:Fire()

	local Sound = Shared.GetSound(self.Model, "Shooting")
	local Animation, IsModule = Shared.GetAnimation(self.Model, "Shooting")

	if Sound then Sound:Play() end
	if IsModule then Animation(self.Model) end

	if RayCast and RayCast.Instance then
		local Firepower = self.Parent:GetStatValue("Firepower")

		HandleHit(Firepower, RayCast.Instance, RayCast.Position)
	end

	task.wait(FiringSpeed)

	States.OnCooldown:ForceEnable(false)

	self.Parent:Update("Status")
end

function Class:EnableInput(Boolean)

end

function Class.New(Weapon)
	local BaseInfo = Weapon.BaseInfo

	local Gun = {
		Name = Weapon.Name;
		Model = Weapon.Instance :: Tool;

		OnShot = Signals:CreateSignal();
		OnReload = Signals:CreateSignal();

		Ammo = Weapon:GetStatValue("Capacity");
		AmmoType = BaseInfo.AmmoType;

		CriticalChance = BaseInfo.CriticalChance;
		Price = BaseInfo.Price;

		Parent = Weapon;
	}

	setmetatable(Gun, Class)
	Weapon.GunClass = Gun

	Gun.Model.Parent = Backpack
	Gun.Model.Activated:Connect(function()
		Gun:Shoot()
	end)

	Gun.Model.Destroying:Connect(function()  
		Created[Gun.Model] = nil
	end)

	Created[Gun.Model] = Gun

	return Gun
end

return Class