local Variables = require(script.Variables)
local Types = require(script.Types)

export type Slot = Types.Slot

local Class = {}
Class.__index = Class

function Class:Occupy(Instance)
	local Frame = self.Slot::Frame

	self.OccupiedBy = Instance
end

function Class:Select(Enabled : boolean)
	local Slot = self.Slot :: Frame

	local IsOccupied = self.OccupiedBy

	if IsOccupied then
		if IsOccupied.Collides then
			IsOccupied:Select(Enabled)

			Enabled = false
		end
	end

	local SelectionStroke = Slot.Outline :: UIStroke

	local Colors = Variables.SlotColors
	local Indexes = Variables.Index

	local DesiredColor = Enabled and Colors.Selection or Colors.Default
	local DesiredZIndex = Enabled and Indexes.Selected or Indexes.Default

	self.Selected = Enabled

	Slot.ZIndex = DesiredZIndex
	SelectionStroke.Color = DesiredColor
end

function Class.New(Frame : Frame, Position : Vector2) : Types.Slot
	local Slot = {
		Slot = Frame,
		Selected = false,
		OccupiedBy = nil,
		
		Position = Position
	}

	setmetatable(Slot, Class)

	return Slot
end

return Class