local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local Assets = ReplicatedStorage.Assets
local Player = Players.LocalPlayer

local Crow = Assets.Crow
local Crows = CollectionService:GetTagged("Crow")

local ScareDistance = 25
local FlySpeed = 7

local Handler = require(script.Parent)

for _, Object in Crows do
	local Drops = Object:FindFirstChild("CrowDrops")
	assert(Drops, "Issue here")
	
	local Parent = Object.Parent
	local CFrame = Object:GetPivot()
	
	local Clone = Crow:Clone()
	
	Clone:PivotTo(CFrame)
	
	Drops.Parent = Clone
	Clone.Parent = Parent
	
	Object:Destroy()
	
	Handler.New(Clone)
end

RunService.Heartbeat:Connect(function()
	local Character = Player.Character
	if not Character then return end
	
	local Crows = Handler.GetCrows()
	
	for Model, Crow in Crows do
		local FlyingAway = Crow.FlyingAway
		if FlyingAway then continue end
		
		local Alive = Model.Parent ~= nil
		if not Alive then
			Crows[Model] = nil
			
			continue
		end
		
		local CrowCFrame = Model:GetPivot()
		local CharCFrame = Character:GetPivot()
		
		local Distance = (CrowCFrame.Position - CharCFrame.Position).Magnitude
		
		local Scared = Distance <= ScareDistance
		if not Scared then continue end
		
		Crow:FlyAway(FlySpeed)
	end
end)