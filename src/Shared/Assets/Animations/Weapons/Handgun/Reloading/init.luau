local RunService = game:GetService("RunService")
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

local function PlayAnimation(Gun, SFX : Sound)
	local Character = Player.Character
	if not Character then return end

	local Anim = AnimationHandler.Play(Character, script, "Anim", {Priority = Enum.AnimationPriority.Action3})
	if not Anim then return end
	
	local ReloadTime = Gun.Parent:GetStatValue("Reload Speed")
	local Length = Anim.Length
	
	while Length == 0 do
		RunService.Heartbeat:Wait()
		Length = Anim.Length
	end
	
	local Speed = (Length / ReloadTime)
	
	Anim:AdjustWeight(5)
	
	SFX.PlaybackSpeed = Speed
	Anim:AdjustSpeed(Speed)
	
	SFX:Play()
	HideGunBeam(true)

	Anim.Stopped:Once(function()
		HideGunBeam(false)
		Anim:Stop()
	end)
end

local function DropMagazine(self)	
	local Magazine = self.Model:FindFirstChild("DropMagazine")
	
	if Magazine then
		local VFXMagazine = Magazine:Clone() :: Part
		local Motor6D = VFXMagazine:FindFirstChildOfClass("Motor6D")

		if Motor6D then
			Motor6D:Destroy()
		end

		VFXMagazine.CanCollide = true
		VFXMagazine.CanTouch = true
		VFXMagazine.CanQuery = true

		VFXMagazine.Transparency = 0

		VFXMagazine:PivotTo(Magazine:GetPivot())

		VFXMagazine.Parent = workspace
		Debris:AddItem(VFXMagazine, 10)
	end
end

return function(Weapon, SFX)
	assert(Weapon, "Gun is missing!!!!!")

	DropMagazine(Weapon)
	PlayAnimation(Weapon, SFX)
end