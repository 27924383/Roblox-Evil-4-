local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPack = game:GetService("StarterPack")

local Player = Players.LocalPlayer
local PlayerGui = Player.PlayerGui
local Backpack = Player:WaitForChild("Backpack")

local Healthbar = PlayerGui:WaitForChild("Healthbar", 999)
local AmmoLabel = Healthbar.HealthGUI.Ammo

local Framework = ReplicatedStorage.Framework
local Assets = ReplicatedStorage.Assets

local Animations = Assets.Animations
local WeaponAnimations = Animations.Weapons

local Mechanics = Framework.Mechanics
local Packages = Framework.Packages
local Data = Framework.Data

local InventorySystemFolder = Mechanics.InventorySystem
local InventoryClasses = InventorySystemFolder.Classes
local WeaponTypes = InventoryClasses.Instance.Types.Weapons

local States = require(Data.States)
local Keycodes = require(Data.Keycodes)

local LaserAttachment = require(Packages.LaserAttachment)
local ItemManager = require(Packages.ItemManager)

local Enum = require(Mechanics.CameraSystem.Enum)
local CameraSystem = require(Mechanics.CameraSystem)
local MovementSystem = require(Mechanics.MovementSystem)
local AnimationSystem = require(Mechanics.AnimationSystem)
local InventorySystem = require(InventorySystemFolder)
local WeaponClass = require(WeaponTypes.Class)

local TransitionTime = .2

local KnifeTemplate = Assets.Items.Weapons.Knife
assert(KnifeTemplate, "Knife is missing!")

local KnifeInfo = ItemManager.Main.GetInfo("Knife")
local KnifeKeys = Keycodes["Equip Knife"]
local KnifeAnimations = WeaponAnimations.Knife

local Knife = KnifeTemplate
local KnifeConnection = nil
local PreviousWeapon = nil

local function GetKnife()
	local Character = Player.Character
	local IsCached = Knife and (Knife.Parent == Backpack or Knife.Parent == Character)
	if IsCached then return Knife end

	if KnifeConnection then
		KnifeConnection:Disconnect()
	end

	KnifeConnection = Knife.Activated:Connect(function()
		if not States.Knife.Active then return end

		WeaponClass.Melee(Knife, KnifeInfo)
	end)

	return Knife
end

local function GetEquippedTool()
	local Character = Player.Character
	if not Character then return end

	return Character:FindFirstChildOfClass("Tool"), Character
end

local function GetEquippedWeapon()
	local ItemList = InventorySystem:GetItems()

	for _, Item in ItemList do
		local IsGun = Item.GunClass
		if not IsGun then continue end

		local Equipped = Item.Equipped
		if not Equipped then continue end

		return Item
	end

	return
end

local function SetupAmmoDisplay()
	local CurrentWeapon

	RunService.Heartbeat:Connect(function()
		if States.Knife.Active then
			AmmoLabel.Text = "--"

			return
		end

		local Equipped = CurrentWeapon and CurrentWeapon.Equipped
		if not Equipped then 
			local HasTool = GetEquippedTool()
			CurrentWeapon = (HasTool and GetEquippedWeapon()) or nil
			
			if not CurrentWeapon then
				AmmoLabel.Text = "--"
				
				return
			end
		end

		local GunClass = CurrentWeapon.GunClass
		if not GunClass then return end

		local Ammo = GunClass.Ammo
		if not Ammo then return end

		AmmoLabel.Text = Ammo
	end)

	InventorySystem.Variables.Events.ItemEquipped:Connect(function(Item, Equipped)
		CurrentWeapon = Equipped and Item or nil
	end)
end

local function LoadWeaponAnim(Name : string)
	local Gun, Character = GetEquippedTool()
	if not Gun then return end

	local Animations = WeaponAnimations:FindFirstChild(Gun.Name)
	if not Animations then return end

	AnimationSystem.Play(Character, Animations, Name, {Looped = true, Priority = Enum.AnimationPriority.Action})
end

local function AimingWait()
	local TimePassed = 0

	while States.OnCooldown.Active do
		TimePassed += RunService.Heartbeat:Wait()
	end

	local TimeLeft = TransitionTime - TimePassed
	if TimeLeft < 0 then return end

	task.wait(TimeLeft)
end

local function AimingEnd(NewState)
	local Character = Player.Character
	if not Character then return end

	AnimationSystem.Stop(Character, "Aiming")

	local SwitchingToKnife = NewState == States.Knife
	if SwitchingToKnife then return end

	LoadWeaponAnim("Idling")

	CameraSystem.ChangeCameraMode(Enum._CameraTypes.Standard, TransitionTime)

	MovementSystem:Enable(true)
end

local function AimingStart()
	local Weapon, Character = GetEquippedTool()
	if not Weapon or not Character then return end

	local Folder = WeaponAnimations:FindFirstChild(Weapon.Name)
	if not Folder then return end

	MovementSystem:Enable(false)

	LoadWeaponAnim("Idling")
	AnimationSystem.Play(Character, Folder, "Aiming", {Looped = true})	
	
	CameraSystem.ChangeCameraMode(Enum._CameraTypes.Aiming, TransitionTime)
	AimingWait()
end

local function KnifeHeld()
	for _, Keycode in KnifeKeys do
		if UserInputService:IsKeyDown(Keycode) then return true end
	end

	return false
end

local function KnifeStart()
	local Character = Player.Character
	if not Character then return end

	local Humanoid = Character:FindFirstChildOfClass("Humanoid")
	if not Humanoid then return end

	local Knife = GetKnife()

	local EquippedWeapon = Character:FindFirstChildOfClass("Tool")
	PreviousWeapon = EquippedWeapon ~= Knife and EquippedWeapon or nil

	Humanoid:UnequipTools()
	Humanoid:EquipTool(Knife)
	
	warn(Knife.Parent, Knife:GetChildren())

	MovementSystem:Enable(false)
	AnimationSystem.Play(Character, KnifeAnimations, "Idle", {Looped = true; Priority = Enum.AnimationPriority.Action})

	CameraSystem.ChangeCameraMode(Enum._CameraTypes.Knife, TransitionTime)
end

local function KnifeEnd(NewState)
	local Character = Player.Character
	if not Character then return end

	local Humanoid = Character:FindFirstChildOfClass("Humanoid")
	if not Humanoid then return end

	AnimationSystem.Stop(Character, "Idle")

	Humanoid:UnequipTools()

	if PreviousWeapon and PreviousWeapon.Parent then
		Humanoid:EquipTool(PreviousWeapon)
	end

	PreviousWeapon = nil

	local KeepsCombat = NewState == States.Aiming or NewState == States.Reloading
	CameraSystem.ChangeCameraSubject(Character.HumanoidRootPart, TransitionTime)
	
	if KeepsCombat then return end

	CameraSystem.ChangeCameraMode(Enum._CameraTypes.Standard, TransitionTime)
	MovementSystem:Enable(true)
end

States.Aiming:AddRequirement(function()
	local IsAiming = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)

	return IsAiming and GetEquippedTool()
end)

States.Reloading:AddRequirement(function()
	local KeyDown = UserInputService:IsKeyDown(Keycodes["Reload Weapon"])
	local Aiming = States.Aiming.Active

	local Weapon = GetEquippedWeapon()
	local CanReload = Weapon and Weapon.GunClass:CanReload()
	return KeyDown and Aiming and CanReload
end)

States.Knife:AddRequirement(function()
	local Held = KnifeHeld()
	local ReloadInput = UserInputService:IsKeyDown(Keycodes["Reload Weapon"])
	local ReloadingWeapon = ReloadInput and (States.Aiming.Active or States.Reloading.Active)
	
	local Blocked = States.OnInventory.Active or States.OnAction.Active or States.OnCutscene.Active or States.Taking.Active
	local Knife = GetKnife()
	local Available = Knife.Parent == Backpack or Knife.Parent == Player.Character

	return Held and not ReloadingWeapon and not Blocked and Available
end)

States.Aiming.OnTrigger:Connect(function(Active : boolean, State : "Either old or new")
	if Active then
		if State ~= States.Reloading then
			AimingStart()
		end
		
		LaserAttachment.Visible(true)
	else
		if State ~= States.Reloading then
			AimingEnd(State)
		end
		
		LaserAttachment.Visible(false)
	end
end)

States.Reloading.OnActivation:Connect(function()
	local Weapon = GetEquippedWeapon()
	if not Weapon then return end

	MovementSystem:Enable(false)
	Weapon.GunClass:Reload()
end)

States.Reloading.OnDeactivation:Connect(function(NewState)
	if NewState == States.Aiming then return end
	
	AimingEnd()
end)

States.Knife.OnActivation:Connect(function(OldState)
	KnifeStart()
end)
States.Knife.OnDeactivation:Connect(KnifeEnd)

States.Reloading:Enable(true)
States.Aiming:Enable(true)
States.Knife:Enable(true)

GetKnife()
SetupAmmoDisplay()