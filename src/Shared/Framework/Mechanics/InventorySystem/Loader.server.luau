local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Framework = ReplicatedStorage.Framework

local Mechanics = Framework.Mechanics
local Packages = Framework.Packages
local Data = Framework.Data

local DataSystem = require(Mechanics.DataSystem)
local States = require(Data.States)

local Utilities = require(Packages.Utilities)
local ItemManager = require(Packages.ItemManager)

local Handler = require(script.Parent)

Handler:Start()

local function LoadItems()
	local PlayerData = DataSystem:GetData()

	for Name, Info in PlayerData.Inventory do
		local Model = ItemManager.Main.GetItem(Name):Clone()
		local Amount = Info.Amount

		local Item = Handler.AddItem(Model, Info)

		if Info.Equipped then
			Item:Equip()
		end

		PlayerData.Inventory[Name] = Item
	end
end

Handler.Variables.Events.MovementBinded:Connect(function(Enabled)
	local Items = Handler:GetItems()
	local ItemIsOnSidebar = false

	for _, Item in Items do
		local Category = Item.Category
		ItemIsOnSidebar = Category == "Discard"

		if ItemIsOnSidebar then break end
	end

	local Cancels = ItemIsOnSidebar and not Enabled
	if Cancels then return end

	Handler.DiscardTray(Enabled)
end)

Utilities.KeyDown:Connect(Enum.KeyCode.I, function()
	local Bool = not Handler.Interactable
	Handler:Enabled(Bool)
end)

States.OnInventory.OnDeactivation:Connect(function(Bool)
	local Items = Handler:GetItems()
	local SidebarItems = {}

	for _, Item in Items do
		local Category = Item.Category
		local OnSidebar = Category == "Discard"

		if not OnSidebar then continue end
		table.insert(SidebarItems, Item)
	end

	Handler.DiscardTray(false)

	for _, Item in SidebarItems do
		Item:Destroy()
	end
end)

LoadItems()