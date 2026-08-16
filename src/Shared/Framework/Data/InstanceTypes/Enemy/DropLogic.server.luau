local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Framework = ReplicatedStorage.Framework

local Data = Framework.Data
local Packages = Framework.Packages

local ItemData = require(Data.Items)

local ItemHandler = require(Packages.ItemManager)
local VFXHandler = require(Packages.VFXHandler)

local Crow = script.Parent.Parent
local Drops = require(script.Parent)

local function GetRandomItemFromSelection()
	local GameSeed = workspace:GetAttribute("Seed")
	local ChosenNumber = Random.new(GameSeed):NextInteger(0, 100)

	local Chance = 0

	for _, InfoTable in Drops do
		Chance += InfoTable.Chance

		local IsChosen = Chance >= ChosenNumber
		if not IsChosen then continue end

		local Valid = InfoTable.Item ~= "Nothing"
		if not Valid then return end

		return InfoTable
	end

	return nil
end

Crow.Destroying:Connect(function()
	local ChosenItem = GetRandomItemFromSelection()
	if not ChosenItem then return end

	local Name = ChosenItem.Item.Name
	local Amount = ChosenItem.Amount
	
	local Item = ItemHandler.Main.GetItem(Name) :: Model

	local ItemSize = Item:GetExtentsSize()
	local Position = Crow:GetPivot() - Vector3.new(0,0,0)

	ItemHandler.Main.DropItem(Name, Position, Amount)
end)
