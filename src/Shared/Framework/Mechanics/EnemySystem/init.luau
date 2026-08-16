local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Handler = {}
local AliveEnemies = {}

local Enemies = workspace.Enemies

local Framework = ReplicatedStorage.Framework
local Mechanics = Framework.Mechanics

local Types = require(script.Types)

local Variables = require(Mechanics.InventorySystem.Variables)
local Enum = require(script.Enum)

function Handler.LoadEnemy(Object : Part) : Types.Ganado
	local EnemyInfo = Object:FindFirstChild("Enemy")
	assert(EnemyInfo, "Issue found!")
	
	local Info = require(EnemyInfo)

	local Arguments = Info.Arguments
	local Pivot = Object:GetPivot()
	
	local Enemy = Handler.CreateEnemy(Arguments.Name, Pivot, Arguments.Type, Arguments.Stats, Arguments.Model)
	local Model = Enemy.Model
	
	EnemyInfo.Parent = Model
	
	Enemy.OnDeath:Connect(function()
		local Clone = script.DropLogic:Clone()
		Clone.Parent = EnemyInfo
		Clone.Enabled = true
	end)
	
	Object:Destroy()
	return Enemy
end

function Handler.WaitUntilAllowed(Object : Part) : Types.Ganado
	while true do
		local Allowed = Object:GetAttribute("Allowed")
		if Allowed then break end

		RunService.Heartbeat:Wait()
	end

	Handler.LoadEnemy(Object)
end

function Handler.AllowFrom(Start, End)
	for Index = Start, End do
		local Name = "Enemy_" .. Index
		local Object = Enemies:FindFirstChild(Name)

		assert(Object, "Issue on the enemy system WaitAllowanceFrom function!")

		Object:SetAttribute("Allowed", true)
	end
end

function Handler.WaitAllowanceFrom(Start, End)
	for Index = Start, End do
		local Name = "Enemy_" .. Index
		local Object = Enemies:FindFirstChild(Name)
		
		assert(Object, "Issue on the enemy system WaitAllowanceFrom function!")
		
		task.defer(Handler.WaitUntilAllowed, Object)
	end
end

function Handler.CreateEnemy(Name : string, Position : CFrame, Type : Enum._EnemyTypes, Stats : Types.Stats, Model : Model) : Types.Ganado
	Type = script.GanadoTypes:FindFirstChild(Type)
	if not Type then return end

	local Enemy = require(Type).Start(Name, Position, Stats, Model) :: Types.Ganado
	AliveEnemies[Enemy.Model] = Enemy

	return Enemy
end

function Handler:GetEnemyByModel(Model : Model)
	return AliveEnemies[Model]
end

Variables.Events.Enabled:Connect(function(Boolean : boolean)
	for _, Enemy in AliveEnemies do
		Enemy.Frozen = Boolean
	end
end)

return Handler