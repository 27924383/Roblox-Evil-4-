local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Variables = require(script.Parent.Variables)

local Framework = ReplicatedStorage.Framework

local Packages = Framework.Packages
local Mechanics = Framework.Mechanics
local Data = Framework.Data

local InterfaceEffects = require(Packages.InterfaceEffects)
local HudSystem = require(Mechanics.HudSystem)
local States = require(Data.States)

local Functions = {}

function Functions.GetMaxCells(Grid : Frame)
	local Slots = Grid.Slots :: UIGridLayout
	local UIGridLayout = Slots.UIGridLayout :: UIGridLayout

	local X = math.floor(math.ceil(Grid.AbsoluteSize.X) / math.floor(UIGridLayout.AbsoluteCellSize.X))
	local Y = math.floor(math.ceil(Grid.AbsoluteSize.Y) / math.floor(UIGridLayout.AbsoluteCellSize.Y))

	return Vector2.new(X,Y)
end

function Functions.ClearSlots(Grid : Frame)
	local Slots = Grid.Slots :: UIGridLayout
	local UIGridLayout = Slots.UIGridLayout :: UIGridLayout

	for _, Instance in Slots:GetChildren() do
		local Valid = Instance ~= UIGridLayout

		if not Valid then continue end

		Instance:Destroy()
	end
end

function Functions.GetSlot(Position : Vector2, Category : string)
	local Categories = Variables.Categories
	local Slots = Categories[Category]

	local ID = Position.Y .. "_" .. Position.X

	return Slots[ID]
end

function Functions.Project(Position : Vector2, Size : Vector2, Category : string, self)
	local Offset = Vector2.one
	Size = Size or Vector2.one
	
	local Colliders = {}
	
	local Valid = true

	local Reason
	
	for X = 1, Size.X do
		for Y = 1, Size.Y do
			local Offset = Vector2.new(X,Y) - Offset
			local Slot = Functions.GetSlot(Position + Offset, Category)
			
			local Occupied = Slot and Slot.OccupiedBy
			if not Slot then
				Valid = false
				Reason = "Lack of slots"

				break
			end

			if Occupied and Occupied ~= self then
				Valid = false
				Reason = "Colliders"
				
				local AlreadyAdded = Colliders[Occupied.ID]
				if AlreadyAdded then continue end
				
				Colliders[Occupied.ID] = Occupied
			end
		end
	end
	
	return Valid, Colliders, Reason
end

function Functions.DiscardTray(Enabled : boolean, Instant : boolean)
	local Player = Players.LocalPlayer
	local PlayerGui = Player.PlayerGui
	
	local Inventory = PlayerGui:WaitForChild("Inventory")
	local Holder = Inventory.Holder

	local Categories = Holder.Inventory.Categories
	local Grid = Categories.Discard.Grid
	
	local CategoryInfo = Variables.Categories["Discard"]
	local Info = TweenInfo.new(Instant and 0 or 0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)

	local DesiredFunc = Enabled and "ComeFrom" or "OutFrom"

	local Tween = InterfaceEffects[DesiredFunc]("Right", Grid, Info)
	HudSystem.EnableHud(not Enabled, Info)
	
	if not Instant then
		CategoryInfo.OnTween = true
	end

	if Enabled then
		Grid.Visible = true
		
		if Instant then return end 
		Tween.Completed:Once(function(PbState)
			local Valid = PbState == Enum.PlaybackState.Completed
			if not Valid then return end

			CategoryInfo.OnTween = false
		end)
	else
		if Instant then Grid.Visible = false return end
		
		Tween.Completed:Once(function(PbState)
			local Valid = PbState == Enum.PlaybackState.Completed
			if not Valid then return end

			Grid.Visible = false
			CategoryInfo.OnTween = false
		end)
	end
end

function Functions.EnableInventory(Enabled : boolean)
	local Requirement = States.OnInventory.Enable_Requirements[1]
	local Valid = Requirement(Enabled)
	
	if not Valid then return end
	States.OnInventory:ForceEnable(Enabled)
end

function Functions.GetItems()
	local Items = {}

	local Categories = Variables.Categories

	for Name, SlotList in Categories do
		for _, Slot in SlotList do
			local Valid = typeof(Slot) == "table"
			if not Valid then continue end

			local Occupied = Slot.OccupiedBy

			local ID = Occupied and Occupied.ID
			if not ID then continue end

			local Invalid = Items[ID]
			if Invalid then continue end

			Items[ID] = Occupied
		end
	end

	return Items
end

return Functions