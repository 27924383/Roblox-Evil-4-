local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local Framework = ReplicatedStorage.Framework
local FootstepSounds = SoundService.Footstep

local Data = Framework.Data
local Packages = Framework.Packages

local States = require(Data.States) 
local StateMachine = require(Packages.StateMachine)

local Player = Players.LocalPlayer

local SoundStates = {
	[States.Walking] = {SoundSpeed = 1.3};
	[States.Sprinting] = {SoundSpeed = 2}
}

local OriginalSpeeds = {}
local CurrentSound

local function FindSoundState(State)
	return SoundStates[State]
end

local function FindSound(MaterialName)
	for _, Instance in FootstepSounds:GetChildren() do
		local Name = Instance.Name
		local Valid = string.find(Name, MaterialName)
		
		if Valid then return Instance end
	end
end

local function RemoveDefaultSounds()
	local Character = Player.Character or Player.CharacterAdded:Wait()
	local HumanoidRootPart = Character.HumanoidRootPart
	
	for _, Instance in HumanoidRootPart:GetChildren() do
		local Valid = Instance:IsA("Sound")
		if not Valid then continue end
		
		Instance:Destroy()
	end
end

return {
	Setup = function()

		RemoveDefaultSounds()
		Player.CharacterAdded:Connect(RemoveDefaultSounds)

		RunService.Heartbeat:Connect(function()
			local Character = Player.Character
			if not Character then return end

			local Humanoid = Character:FindFirstChild("Humanoid") :: Humanoid
			if not Humanoid then return end
			
			local State = StateMachine:GetActiveStateFor("Player")
			if not State then return end
			
			local FloorMaterial = Humanoid.FloorMaterial
			
			local SoundInfo = FindSoundState(State) or {}
			local Sound = FindSound(FloorMaterial.Name) :: Sound
			
			local OldSound = (CurrentSound and CurrentSound ~= Sound) :: Sound
			if OldSound then
				CurrentSound.Playing = false
				CurrentSound.TimePosition = 0
			end
			
			if not Sound then return end
			
			local OriginalSpeed = OriginalSpeeds[Sound]
			if not OriginalSpeed then
				OriginalSpeeds[Sound] = Sound.PlaybackSpeed
				OriginalSpeed = OriginalSpeeds[Sound]
			end
			
			local WillPlay = SoundInfo.SoundSpeed
			
			Sound.Playing = WillPlay
			Sound.PlaybackSpeed = (OriginalSpeed * (SoundInfo.SoundSpeed or 1))
			CurrentSound = WillPlay and Sound or CurrentSound
		end)
	end
}