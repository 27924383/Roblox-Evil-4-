local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Framework = ReplicatedStorage.Framework

local Data = Framework.Data
local Packages = Framework.Packages

local ItemData = require(Data.Items)

local ItemHandler = require(Packages.ItemManager)
local VFXHandler = require(Packages.VFXHandler)

local Ganado = script.Parent.Parent
local Drops = require(script.Parent).Drops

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

local ChosenItem = GetRandomItemFromSelection()
if not ChosenItem then return end

local Name = ChosenItem.Item.Name
local Amount = ChosenItem.Amount
local GanadoCF = Ganado:GetPivot() 

local Params = RaycastParams.new()
Params.FilterType = Enum.RaycastFilterType.Include

Params:AddToFilter(workspace.Map)
Params:AddToFilter(workspace.Terrain)

local Raycast = workspace:Raycast(GanadoCF.Position + Vector3.new(0,1,0), Vector3.new(0,-100, 0), Params)

local Position = Raycast and Raycast.Position
assert(Position, "Issue in drop code")
local Item = ItemHandler.Main.GetItem(Name) :: Model

local ItemSize = Item:GetExtentsSize()
local YOffset = (ItemSize.Y) / 2

ItemHandler.Main.DropItem(Name, CFrame.new(Position + Vector3.new(0, YOffset, 0)), Amount)
