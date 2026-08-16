local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Player = Players.LocalPlayer

local Framework = ReplicatedStorage.Framework

local Data = Framework.Data
local Packages = Framework.Packages
local Mechanics = Framework.Mechanics

local AnimationSystem = require(Mechanics.AnimationSystem)

local States = require(Data.States)
local Settings = require(Data.Settings)

local Utilities = require(Packages.Utilities)

local PlrAnimations = AnimationSystem:GetCategory("Player")
local GunAnimations = AnimationSystem:GetCategory("Weapons")

local function GetCharacter()
	return Player.Character or Player.CharacterAdded:Wait()
end

local function IsWalking()
	local Character = Player.Character
	if not Character then return end
	
	local Humanoid = Character:FindFirstChild("Humanoid") :: Humanoid
	if not Humanoid then return end
	
	return Humanoid.MoveDirection.Magnitude > 0
end

local function IsRunning()
	local Character = Player.Character
	if not Character then return end

	local Humanoid = Character:FindFirstChild("Humanoid") :: Humanoid
	if not Humanoid then return end
	
	local RootPart = Character.HumanoidRootPart :: Part
	local MoveDirection = Humanoid.MoveDirection
	
	local RelativeMoveDirection = -RootPart.CFrame:VectorToObjectSpace(MoveDirection).Unit
	
	local Forwards = math.round(RelativeMoveDirection.Z) == 1
	local ShiftDown = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift);

	return ShiftDown and Forwards
end

local function GetCurrentGun()
	local Character = GetCharacter()
	local Weapon = Character:FindFirstChildOfClass("Tool")
	
	return Weapon, Character
end

local function LoadWeaponAnim(Name : string)
	local Gun, Character = GetCurrentGun()
	if not Gun then return end
	
	local Animations = GunAnimations:FindFirstChild(Gun.Name)
	if not Animations then return end

	AnimationSystem.Play(Character, Animations, Name, {Looped = true, Priority = Enum.AnimationPriority.Action2}):AdjustWeight(5)
end

local function UnloadWeaponAnim(Name : string)
	local Gun, Character = GetCurrentGun()
	if not Gun then return end

	local Animations = GunAnimations:FindFirstChild(Gun.Name)
	if not Animations then return end

	AnimationSystem.Stop(Character, Name)	
end

--

States.Idle:AddRequirement(function()
	return not IsWalking()
end)

States.Walking:AddRequirement(function()
	return IsWalking() and not IsRunning()
end)

States.Sprinting:AddRequirement(function()
	return IsWalking() and IsRunning()
end)

--

States.Idle.OnActivation:Connect(function()
	local Character = GetCharacter()
	local Humanoid = Character:FindFirstChild("Humanoid") :: Humanoid
	
	if not Humanoid then return end

	Humanoid.WalkSpeed = Settings.WalkSpeed
	
	AnimationSystem.Play(Character, PlrAnimations, "Idling", {Looped = true})
	LoadWeaponAnim("Idling")
end)

States.Walking.OnActivation:Connect(function()
	local Character = GetCharacter()
	local Humanoid = Character:FindFirstChild("Humanoid") :: Humanoid

	if not Humanoid then return end
	
	Humanoid.WalkSpeed = Settings.WalkSpeed
	
	AnimationSystem.Play(Character, PlrAnimations, "Walking", {Looped = true})
	LoadWeaponAnim("Walking")
end)

States.Sprinting.OnActivation:Connect(function()
	local Character = GetCharacter()
	local Humanoid = Character:FindFirstChild("Humanoid") :: Humanoid

	if not Humanoid then return end
	
	Humanoid.WalkSpeed = Settings.SprintSpeed

	AnimationSystem.Play(Character, PlrAnimations, "Sprinting", {Looped = true})
	LoadWeaponAnim("Sprinting")
end)

--

States.Idle.OnDeactivation:Connect(function(NewState)
	if NewState == States.OnAction then return end
	
	local Character = GetCharacter()
	
	AnimationSystem.Stop(Character, "Idling")
	UnloadWeaponAnim("Idling")
end)

States.Walking.OnDeactivation:Connect(function(NewState)
	local Character = GetCharacter()
	
	AnimationSystem.Stop(Character, "Walking")
	UnloadWeaponAnim("Walking")
	
	if NewState == States.OnAction then 
		local Character = GetCharacter()
		local Humanoid = Character:FindFirstChild("Humanoid") :: Humanoid

		if not Humanoid then return end

		AnimationSystem.Play(Character, PlrAnimations, "Idling", {Looped = true})
		LoadWeaponAnim("Idling")
	end
end)

States.Sprinting.OnDeactivation:Connect(function(NewState)
	local Character = GetCharacter()
	local Humanoid = Character:FindFirstChild("Humanoid") :: Humanoid

	if not Humanoid then return end

	Humanoid.WalkSpeed = Settings.WalkSpeed

	AnimationSystem.Stop(Character, "Sprinting")
	UnloadWeaponAnim("Sprinting")
	
	if NewState == States.OnAction then 
		local Character = GetCharacter()
		local Humanoid = Character:FindFirstChild("Humanoid") :: Humanoid

		if not Humanoid then return end

		AnimationSystem.Play(Character, PlrAnimations, "Idling", {Looped = true})
		LoadWeaponAnim("Idling")
	end
end)

--

States.Idle:Enable(true)
States.Walking:Enable(true)
States.Sprinting:Enable(true)

local Character = GetCharacter()
local Humanoid = Character:FindFirstChild("Humanoid") :: Humanoid

if Humanoid then
	Humanoid.WalkSpeed = Settings.WalkSpeed
end