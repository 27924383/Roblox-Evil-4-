local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Framework = ReplicatedStorage.Framework

local Data = Framework.Data
local Packages = Framework.Packages

local ItemData = require(Data.Items)

local ItemHandler = require(Packages.ItemManager)

local ChanceTable = {
	{
		Item = ItemData.Pesetas["Small Treasure"];

		Amount = 250;
		Chance = 100
	};
};

return ChanceTable