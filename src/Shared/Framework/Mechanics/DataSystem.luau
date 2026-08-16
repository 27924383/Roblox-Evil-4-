local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Framework = ReplicatedStorage.Framework

local Mechanics = Framework.Mechanics
local Packages = Framework.Packages

local ItemManager = require(Packages.ItemManager)
local Signals = require(Packages.Signals)

local Handler = {}

local DefaultData = {
	Ptas = 0;
	
	Inventory = {
		["Handgun"] = {
			Position = Vector2.new(1,1);
			Stats = ItemManager.Main.GetInfo("Handgun");
			
			Equipped = true;
		};
		
		["Handgun Ammo"] = {Position = Vector2.new(4,1), Amount = 20};
		["First Aid"] = {Position =  Vector2.new(4,2)}
	};
}

function Handler:SaveData()
end

function Handler:LoadData()	
end

function Handler:GetData()
	return DefaultData
end

Handler.DataUpdated = Signals:CreateSignal()
 
return Handler
