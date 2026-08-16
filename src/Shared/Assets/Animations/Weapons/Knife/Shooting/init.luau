local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Player = Players.LocalPlayer

local Framework = ReplicatedStorage.Framework
local Mechanics = Framework.Mechanics

local AnimationHandler = require(Mechanics.AnimationSystem)

local function Assert(Bool :boolean, Error : string)
	if not Bool then
		error(Error, 1)
	end
end

local function PlayAnimation(Gun : Tool, Stats)
	local Character = Player.Character
	if not Character then return end

	local KnifeSwing = AnimationHandler.Play(Character, script, "KnifeSwing", {Priority = Enum.AnimationPriority.Action3})
	if not KnifeSwing then return end

	local FadeTime = .2
	local TimeLeft = Stats.FiringSpeed - FadeTime
	if TimeLeft < 0 then TimeLeft = 0 end

	task.delay(TimeLeft, function()
		if KnifeSwing.IsPlaying then
			KnifeSwing:Stop(FadeTime)
		end
	end)
end

return function(Gun : Tool, Stats)
	Assert(Gun, "Gun is missing in the shooting function!")

	PlayAnimation(Gun, Stats)
end
