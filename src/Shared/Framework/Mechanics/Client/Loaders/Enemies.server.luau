local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = ReplicatedStorage.Assets
local Animations = Assets.Animations

local TrapModel = Assets.Trap
local TrapAnims = Animations["Bear Trap"]

local Framework = ReplicatedStorage.Framework

local Mechanics = Framework.Mechanics

local EnemySystem = require(Mechanics.EnemySystem)
local Enemies = CollectionService:GetTagged("Enemy")

for _, Enemy in Enemies do
	local Valid = Enemy:GetAttribute("Allowed") == true
	if not Valid then continue end
	
	EnemySystem.LoadEnemy(Enemy)
end
