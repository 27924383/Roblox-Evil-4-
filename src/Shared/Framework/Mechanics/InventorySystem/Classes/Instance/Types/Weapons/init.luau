local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Player = Players.LocalPlayer

local Framework = ReplicatedStorage.Framework
local Packages = Framework.Packages
local Mechanics = Framework.Mechanics

local InvVariables = require(Mechanics.InventorySystem.Variables)
local GunClass = require(script.Class)
local ItemManager = require(Packages.ItemManager)

local Type = {}
local Class = {}

local Lookup = {	
	"Equip";
	"Examine";
	"Discard"}

local Functions = {
	Equip = function(Weapon)
		local Equipped = Weapon:Equip()
		if not Equipped then return end

		InvVariables.Events.ItemEquipped:Fire(Weapon, true)

		Weapon:Update("Status")
		Weapon:Update("DisplayCharacter")
	end,

	Examine = function(Weapon)
		Weapon:Examine()
	end,

	Discard = function(Weapon)
		local WasEquipped = Weapon.Equipped

		Weapon:Destroy()
		if WasEquipped then
			Weapon:Update("DisplayCharacter")
			
			InvVariables.Events.ItemEquipped:Fire(nil, false)
		end
	end,
}

function Class:GetStatValue(Name : string)
	local Levels = self.Levels
	local StatList = self.Stats

	local Level = Levels[Name]
	if not Level then return end

	local Exists = StatList[Level]
	if not Exists then return end

	return Exists[Name], Level
end

function Class:Equip()
	local Instance = self.Instance
	local Character = Player.Character

	if not Character then return end
	if not Instance then return end

	local Humanoid = Character:FindFirstChild("Humanoid") :: Humanoid

	while not Humanoid do
		Humanoid = Character:FindFirstChild("Humanoid")
		task.wait()
	end

	Instance.Parent = Player.Backpack

	Humanoid:UnequipTools()
	Humanoid:EquipTool(Instance)
	
	self:Update("Equipped")

	return true
end

function Type.Interactions()
	return Lookup, Functions
end

function Type.Setup(Weapon)
	local Model = Weapon.Model

	local BaseInfo = ItemManager.Main.GetInfo(Model)
	local Stats = BaseInfo.Stats

	Weapon.Stats = Stats
	Weapon.BaseInfo = BaseInfo

	Weapon.Levels = {}

	for Name, Value in Stats[1] do
		Weapon.Levels[Name] = 1;
	end

	for Index, Value in Class do
		Weapon[Index] = Value
	end

	GunClass.New(Weapon)
end

return Type