local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Assets = ReplicatedStorage.Assets
local Framework = ReplicatedStorage.Framework

local Data = Framework.Data
local Packages = Framework.Packages

local VFXHandler = require(Packages.VFXHandler)

local ItemsFolder = Assets.Items

local Functions = {}

local Item_Types = {
	["Ammo"] = "Ammo";
	["Healing"] = "Healing";
	["Pesetas"] = "Pesetas";
	["Weapons"] = "Weapons";
}

local Items = require(Data.Items)

local function TableIndexFind(ToFindTable : {}, Index)
	if typeof(ToFindTable) ~= "table" then return end

	local ToReturn = nil

	if ToFindTable[Index] then
		ToReturn = ToFindTable[Index]
	end

	if not ToReturn then
		for _, v in ToFindTable do
			if typeof(v) == "table" then
				if not ToReturn then
					ToReturn = TableIndexFind(v, Index)
				end
			end
		end
	end

	return ToReturn
end

function Functions.GetItem(Name : string, Type : any) : Model
	if not Name then return end

	if Type then
		local TypeFolder = ItemsFolder:FindFirstChild(Type) :: Folder

		if TypeFolder then
			return TypeFolder:FindFirstChild(Name)
		end
	end

	local Item = ItemsFolder:FindFirstChild(Name, true)
	assert(Item, "Item " .. Name .. " was not found!")

	return Item
end

function Functions.GetTypeOfItem(Instance : Instance) : string
	local Name = Instance.Name

	local Item = Functions.GetItem(Name)
	
	local Type = Item.Parent
	return Type.Name
end

function Functions.GetInfo(Tool : Instance, StatName : string)
	local IsString = typeof(Tool) == "string"
	
	local ToolInfo = TableIndexFind(Items, (IsString and Tool) or Tool.Name)

	return ToolInfo and ToolInfo[StatName] or not StatName and ToolInfo
end

function Functions.DropItem(Name : string, Position : CFrame, Amount : number)
	local Item = Functions.GetItem(Name) :: Model
	if not Item then return end

	local ConvertedPos = CFrame.new(Position.Position) * CFrame.Angles(0,0,math.rad(90))

	local AuraSize = Functions.GetInfo(Name, "AuraSize")
	local AuraColor = Functions.GetInfo(Name, "AuraColor")

	Item = Item:Clone()
	Item:PivotTo(Position)

	Item:SetAttribute("Amount", Amount)
	
	Item.Parent = workspace
	VFXHandler:PlayEffect("ItemDropped", Item)
end

return {Main = Functions, Types = Item_Types}
