local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Player = Players.LocalPlayer

local Framework = ReplicatedStorage.Framework
local Mechanics = Framework.Mechanics
local Packages = Framework.Packages

local ItemManager = require(Packages.ItemManager)
local InvVariables = require(Mechanics.InventorySystem.Variables)

local Type = {}

local Lookups = {
	Usable = {
		"Use";
		"Examine";
		"Discard";
	};

	Default = {
		"Examine";
		"Discard";
	};
}

local Functions = {
	Use = function(Item)
		local Character = Player.Character
		if not Character then return end

		local Humanoid = Character:FindFirstChildOfClass("Humanoid")
		if not Humanoid then return end

		local Healing = ItemManager.Main.GetInfo(Item.Instance, "Healing")
		if not Healing then return end

		local AtFullHealth = Humanoid.Health >= Humanoid.MaxHealth
		if AtFullHealth then return end

		Humanoid.Health = math.min(Humanoid.Health + Healing, Humanoid.MaxHealth)
		Item:RemoveFromStack(1)

		InvVariables.Events.ItemUsed:Fire(Item)
	end;

	Examine = function(Item)
		Item:Examine()
	end;

	Discard = function(Item)
		Item:Destroy()
	end;
}

function Type.Interactions(Item)
	local Healing = ItemManager.Main.GetInfo(Item.Instance, "Healing")
	local Lookup = Healing and Lookups.Usable or Lookups.Default

	return Lookup, Functions
end

function Type.Setup(Weapon)
end

return Type