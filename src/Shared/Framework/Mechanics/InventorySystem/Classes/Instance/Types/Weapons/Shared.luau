local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = ReplicatedStorage.Assets
local Animations = Assets.Animations

local WeaponAnimations = Animations.Weapons

local Shared = {}

function Shared.GetSound(Weapon : Tool, Name : string): Sound
	assert(Weapon, "Weapon is missing in the GetSound function!")
	assert(Name, "Give a name for the GetSound function!")

	local Sounds = SoundService.Weapons
	local GunSoundFolder = Sounds:FindFirstChild(Weapon.Name) 

	if not GunSoundFolder then return end

	local DesiredSound = GunSoundFolder:FindFirstChild(Name)
	return DesiredSound
end

function Shared.GetAnimation(Weapon : Tool, Name : string)
	assert(Weapon, "Weapon is missing in the GetAnimation function!")
	assert(Name, "Give a name for the GetAnimation function!")
	
	local Animations = WeaponAnimations:FindFirstChild(Weapon.Name)
	if not Animations then return end

	local DesiredAnimation = Animations:FindFirstChild(Name)
	if not DesiredAnimation then return end

	if DesiredAnimation.ClassName == "ModuleScript" then
		return require(DesiredAnimation :: ModuleScript), true
	else
		return DesiredAnimation
	end
end

function Shared.GetEnemyAnimations(EnemyType : string, Name : string)
	assert(Name, "Animation name is missing in the getenemy func!")
	
	local EnemyAnimations = Animations.Enemy:FindFirstChild(EnemyType)
	if not EnemyAnimations then return end
	
	return EnemyAnimations:FindFirstChild(Name)
end

return Shared