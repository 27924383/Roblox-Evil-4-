local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Framework = ReplicatedStorage.Framework

local Interactables = workspace.Interactables
local Enemies = workspace.Enemies
local Breakables = Interactables.Breakable

local CrowsFolder = Breakables.Crows
local TrapsFolder = Breakables.Traps

local Data = Framework.Data
local Mechanics = Framework.Mechanics

local EnemyEnum = require(Mechanics.EnemySystem.Enum)

return {
	Enemies = {
		Requisite = function(Instance)
			local Drops = script.Enemy:Clone()

			Drops.Parent = Instance
			Drops.Name = "Enemy"
			
			Instance:AddTag("Enemy")
			Instance:SetAttribute("Allowed", false)
	
			Instance.Parent = Enemies
			
			Instance.Name = "Enemy_" .. #Enemies:GetChildren()
			Instance:PivotTo(Instance:GetPivot() * CFrame.new(0,2.5,0))
		end,
		
		Enum = EnemyEnum;
		Stats = {
			Health = 0;
			Strength = 0;
			WalkSpeed = 0;
			RunSpeed = 0;

			UsesProjectiles = 0;
		}
	};
	
	Crow = {
		Requisite = function(Instance)
			if not Instance then return end
			local Drops = script.Crow:Clone()
			
			Drops.Parent = Instance
			Drops.Name = "CrowDrops"
			
			Instance:AddTag("Crow")
			Instance.Parent = CrowsFolder
		end,
	};
	
	["Bear Trap"] = {
		Requisite = function(Instance)
			if not Instance then return end
			
			Instance:AddTag("Bear Trap")
			Instance:SetAttribute("Closed", false)
			
			Instance.BrickColor = BrickColor.Red()
			Instance.Parent = TrapsFolder
		end,
	}
}