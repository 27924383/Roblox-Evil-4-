local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Framework = ReplicatedStorage.Framework
local Assets = ReplicatedStorage.Assets

local Enemies = Assets.Enemies

local Data = Framework.Data
local Packages = Framework.Packages
local Mechanics = Framework.Mechanics

local EnemyEnum = require(Mechanics.EnemySystem.Enum)
local ItemData = require(Data.Items)

local ItemHandler = require(Packages.ItemManager)

local Info = {
	Drops = {
		{
			Item = ItemData.Pesetas["Small Treasure"];

			Amount = 250;
			Chance = 100
		};
	};
	
	Arguments = {
		Name = "StartGanado", 
		Type = EnemyEnum._EnemyTypes.AxeGanado,
		Stats = {
			Health = 30;
			Strength = 20;
			WalkSpeed = 6;
			RunSpeed = 11;
		},
		
		Model = Enemies.Ganados.BaldingGanado
	}
};

return Info