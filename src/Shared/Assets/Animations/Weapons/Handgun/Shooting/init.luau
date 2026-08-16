local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")

local Player = Players.LocalPlayer

local Framework = ReplicatedStorage.Framework

local Mechanics = Framework.Mechanics
local Packages = Framework.Packages

local ExtraUtilities = require(Packages.ExtraUtilities)
local AnimationHandler = require(Mechanics.AnimationSystem)

local function assert(Bool :boolean, Error : string)
	if not Bool then
		error(Error, 1)
	end
end

local function HideGunBeam(Bool : boolean)
	local BeamFolder = workspace.Debris.GunLaser
	for _, v in BeamFolder:GetChildren() do
		if Bool == true then
			local OldTransparency = v:GetAttribute("OriginalTransparency")
			if not OldTransparency then
				v:SetAttribute("OriginalTransparency", v.Transparency)
			end

			v.Transparency = 1
		else
			local OldTransparency = v:GetAttribute("OriginalTransparency")
			if OldTransparency then
				v.Transparency = OldTransparency
			end
		end
	end
end

local function ShotVFX(Gun : Tool)
	local ShootingEffectAttachment = Gun:FindFirstChild("ShootingEffect", true)

	if ShootingEffectAttachment then
		local ShootingEffect = ShootingEffectAttachment:FindFirstChild("ParticleEmitter") :: ParticleEmitter
		local ShootingLight = ShootingEffectAttachment:FindFirstChild("ShootingLight") :: PointLight

		ExtraUtilities:TimedDisable(ShootingLight, .1)

		ShootingEffect:Emit(1)
	end
end

local function DropBullet(Gun : Tool)	
	local Bullet = Gun:FindFirstChild("DropBullet")
	if Bullet then
		local VFXBullet = Bullet:Clone() :: Part
		local VectorForce = VFXBullet:FindFirstChild("VectorForce", true)
		local Motor6D = VFXBullet:FindFirstChildOfClass("Motor6D")

		if Motor6D then
			Motor6D:Destroy()
		end

		ExtraUtilities:TimedDisable(VectorForce, .05)

		VFXBullet.CanCollide = true
		VFXBullet.CanTouch = true
		VFXBullet.CanQuery = true

		VFXBullet.Transparency = 0

		VFXBullet:PivotTo(Bullet:GetPivot())

		VFXBullet.Parent = workspace
		Debris:AddItem(VFXBullet, 10)
	end
end

local function PlayAnimation(Gun : Tool)
	local Character = Player.Character
	if not Character then return end

	local Anim = AnimationHandler.Play(Character, script, "Anim", {Priority = Enum.AnimationPriority.Action3})
	if not Anim then return end
	
	Anim:AdjustWeight(5)
	HideGunBeam(true)

	Anim.Stopped:Once(function()
		HideGunBeam(false)
		Anim:Stop()
	end)
end

return function(Gun : Tool)
	assert(Gun, "Gun is missing in the shooting function!")

	ShotVFX(Gun)
	PlayAnimation(Gun)
	DropBullet(Gun)
end
