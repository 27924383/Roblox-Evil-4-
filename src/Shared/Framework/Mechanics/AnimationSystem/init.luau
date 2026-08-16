local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local Framework = ReplicatedStorage.Framework
local Data = Framework.Data

local States = require(Data.States)

local System = {}
local Cache = {}

local Loaders = {}

function System:GetCategory(Name : string)
	local Assets = ReplicatedStorage.Assets
	local Animations = Assets.Animations

	return Animations:FindFirstChild(Name)
end

function System:GetAnimationsOf(Name : string)
	local Assets = ReplicatedStorage.Assets
	local Animations = Assets.Animations
	
	local DesiredAnims = Animations:FindFirstChild(Name)

	if not DesiredAnims then
		for _, Anims in Animations:GetChildren() do
			local FolderName = Anims.Name

			if string.find(FolderName, Name) then
				if DesiredAnims then
					print("Overlap happened between ".. DesiredAnims.Name .. " and " .. Anims.Name .. " while looking for " .. Name)
				end

				DesiredAnims = Anims
			end
		end
	end

	return DesiredAnims
end

function System.Play(Model : Model, Category : Folder, Name : string, Properties : {}) : AnimationTrack
	Cache[Model] = Cache[Model] or {}
	Properties = Properties or {}

	local Animator = Model:FindFirstChild("Animator", true) :: Animator
	local Animation = Category:FindFirstChild(Name) :: Animation

	if not Animation or not Animator then return end

	local LoadedAnimation = (Cache[Model][Animation] or Animator:LoadAnimation(Animation)) :: AnimationTrack
	if LoadedAnimation.IsPlaying then return LoadedAnimation end

	for Name, Value in Properties do
		LoadedAnimation[Name] = Value
	end

	LoadedAnimation:Play(.2)

	Cache[Model][Animation] = LoadedAnimation
	return LoadedAnimation
end

function System.Stop(Model : Model, Name : string)
	local Cache = (Cache[Model] or {})[Name]
	local Animator = Model:FindFirstChild("Animator", true) :: Animator

	if Cache then
		Cache:Stop(.2)
		
		return
	end
	
	local LoadedAnimations = Animator:GetPlayingAnimationTracks()
	
	for _, Animation : AnimationTrack in LoadedAnimations do
		local Valid = Animation.Name == Name
		
		if Valid then
			Animation:Stop(.2)
		end
	end
end

for _, Loader in Loaders do
	task.spawn(Loader)
end

return System