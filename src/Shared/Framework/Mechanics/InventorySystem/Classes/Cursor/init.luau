local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Player = Players.LocalPlayer
local PlayerGui = Player.PlayerGui

local InventoryGui = PlayerGui:WaitForChild("Inventory", 999)

local Inventory = InventoryGui.Holder.Inventory

local Hovering = Inventory.Hovering
local HoveringStartPos = Hovering.Position
local HoveringStartSize = UDim2.new(-Hovering.Size.X.Scale, 0, HoveringStartPos.Y.Scale, 0)
local HoveringEndPos = HoveringStartSize

local Framework = ReplicatedStorage.Framework

local Packages = Framework.Packages
local InventorySystem = script.Parent.Parent

local Shared = require(InventorySystem.Shared)
local Utilities = require(Packages.Utilities)

local InventoryVariables = require(InventorySystem.Variables)
local Variables = require(script.Variables)

local Class = {}
Class.__index = Class

local Current

local function DeepClone(Table : {})
	local Cloned = {}

	for Index, Value in Table do
		local IsTable = typeof(Value) == "table"

		Cloned[Index] = IsTable and DeepClone(Value) or Value
	end

	return Cloned
end

local function GetSize(Table : {})
	local Size = 0

	for _ in Table do
		Size += 1
	end

	return Size
end

local function GetAvailableCategories()
	local Available = {}

	for Name, Category in InventoryVariables.Categories do
		local Valid = Category.Grid and Category.Grid.Visible
		if not Valid then continue end
		
		local OnTween = Category.OnTween
		if OnTween then continue end

		Available[Name] = Category
	end

	return Available
end

local function GetClosestCategoryToDirection(Reference : Frame, ReferenceDirection : Vector2)
	local AvailableCategories = GetAvailableCategories()
	local OurGrid = Reference

	local ClosestGrid
	local ClosestMagnitude

	for _, Category in AvailableCategories do
		local Grid = Category.Grid :: Frame
		local Invalid = Reference == Grid
		if Invalid then continue end

		local Direction = (Grid.AbsolutePosition - Reference.AbsolutePosition).Unit
		local Magnitude = (Direction - ReferenceDirection).Magnitude

		local Passes = not ClosestMagnitude or ClosestMagnitude and ClosestMagnitude > Magnitude
		if not Passes then continue end

		ClosestGrid = Category
		ClosestMagnitude = Magnitude
	end

	if not ClosestMagnitude then return end
	if not ClosestGrid then return end
	
	local Invalid = ClosestMagnitude > .5
	if Invalid then return end

	return ClosestGrid
end

function Class:TryCategorySwitchInDirection(Direction : Vector2)
	local self = self or Current

	local OurSlot = self:GetSlot()
	local OurSlotFrame = OurSlot.Slot :: Frame
	local OurCategoryName = self.Category

	local OurCategory = InventoryVariables.Categories[OurCategoryName]
	local OurGrid = OurCategory.Grid

	local BestCategory = GetClosestCategoryToDirection(OurGrid, Direction)

	if not BestCategory then return end

	local ClosestSlot
	local ClosestDistance

	for _, Slot in BestCategory do
		local IsTable = type(Slot) == "table"
		local Valid = IsTable and Slot.Slot

		if not Valid then continue end

		local SlotFrame = Slot.Slot :: Frame
		local Distance = (OurSlotFrame.AbsolutePosition - SlotFrame.AbsolutePosition).Magnitude

		local Passes = not ClosestDistance or (ClosestDistance and ClosestDistance > Distance)
		if not Passes then continue end

		ClosestSlot = Slot
		ClosestDistance = Distance
	end

	if not ClosestSlot then return end
	
	self:MoveTo(ClosestSlot.Position, BestCategory.Name)
	InventoryVariables.Events.CursorMoved:Fire()
end

function Class:Update(LastSlot, Precary)
	local self = self or Current

	local Category = self.Category
	local Position = self.Position

	local BindedTo = Variables.MovementBinded
	
	local AvailableCategories = GetAvailableCategories()
	local CursorOnValid = false
	
	for _, AvailableCategory in AvailableCategories do
		CursorOnValid = AvailableCategory.Name == Category

		if CursorOnValid then break end
	end
	
	if not CursorOnValid then
		LastSlot = self:GetSlot()
		
		self.Position = Variables.Defaults.Position
		self.Category = Variables.Defaults.Category
		
		Category = self.Category
		Position = self.Position
	end

	if LastSlot then
		LastSlot:Select(false)
	end

	local Slot = Shared.GetSlot(Position, Category)
	local Name = (BindedTo and BindedTo.Name) or (Slot.OccupiedBy and Slot.OccupiedBy.Name) or ""

	Hovering.Label.Text = Name

	if Precary then return end
	Slot:Select(true)
end

function Class:GetSlot()
	local self = self or Current
	return Shared.GetSlot(self.Position, self.Category)
end

function Class:MoveTo(Position : Vector2, Category : string)
	local self = self or Current
	local Category = Category or self.Category

	local LastSlot = self:GetSlot()
	local Slot = Shared.GetSlot(Position, Category)

	local MovementBinded = Variables.MovementBinded

	if not Slot then
		local Direction = Position - LastSlot.Position
		self:TryCategorySwitchInDirection(Direction)

		return
	end

	self.Position = Position
	self.Category = Category
	
	if MovementBinded then
		MovementBinded:MoveTo(Position, Category)
		self:Update(nil, true)

		return
	end
	
	self:Update(LastSlot)
end

function Class:MoveBy(Direction : Vector2, Category : string)
	local self = self or Current
	local NewPosition = self.Position + Direction

	self:MoveTo(NewPosition, Category)

	local Slot = Shared.GetSlot(NewPosition, self.Category)
	if Slot then
		InventoryVariables.Events.CursorMoved:Fire()
	end
end

function Class:ShiftBy(Direction : Vector2, Category : string)
	local self = self or Current

	local Category = Category or self.Category
	local Start = self.Position

	local Moved = 1

	local Reference = Shared.GetSlot(Start, Category)
	local StartOccupied = Reference.OccupiedBy

	while true do
		local Slot = Shared.GetSlot(Start + Direction * Moved, Category)
		if not Slot then break end

		local CurrentOccupied = Slot.OccupiedBy
		local Valid = StartOccupied and StartOccupied ~= CurrentOccupied

		if Valid then break end

		Moved += 1
	end

	self:MoveBy(Direction * Moved)
end

function Class:EnableInput(Enabled : boolean, Boot : boolean)
	local self = self or Current

	local TweenInfo = TweenInfo.new(.4, Enum.EasingStyle.Cubic, Enum.EasingDirection.In, 0, false, (Boot and .5) or 0)
	local DesiredPosition = Enabled and HoveringStartPos or HoveringEndPos	

	self.TakesInput = Enabled

	local Tween = TweenService:Create(Hovering, TweenInfo, {Position = DesiredPosition})
	Tween:Play()

	if self.InputLoaded then return end
	local Debounce = false

	local function Input()
		return self.TakesInput and not Debounce
	end
	
	local function AbideUpdate()
		local Slot = self:GetSlot()

		if not Slot then return end

		local Leaving = Variables.MovementBinded
		local Occupied = Slot.OccupiedBy

		local Instance = Leaving or Occupied
		if not Instance then return end

		if Leaving then
			local Valid, Colliders, Reason = Instance:PlacementValid(self.Position, self.Category)

			local ToSwitch = Reason == "Colliders" and GetSize(Colliders) == 1
			if ToSwitch then
				for _, Collider in Colliders do
					Instance:AbideByCursor(false, true)
					Collider:AbideByCursor(true)

					Instance:Select(false)
					Collider:Select(true)

					return
				end
			end

			if not Valid then return end

			Instance:AbideByCursor(false)
			self:EnableInput(true)
		else
			Instance:AbideByCursor(true)
		end
	end
	
	local function AbideCheck()
		if not Input() then return end
		
		Debounce = true
		
		AbideUpdate()
		
		Debounce = false
	end

	for Key, Direction in Variables.Keybinds do
		Utilities.KeyDown:Connect(Key, function()
			if not Input() then return end
			local Slot = self:GetSlot()

			local IsOccupied = Slot.OccupiedBy
			local Invalid = Variables.MovementBinded

			local Valid = IsOccupied and not Invalid
			if Valid then
				self:ShiftBy(Direction)
			else
				self:MoveBy(Direction)
			end
		end)
	end

	Utilities.KeyDown:Connect(Enum.KeyCode.Backspace, AbideCheck)

	Utilities.KeyDown:Connect(Enum.KeyCode.R, function()
		if not Input() then return end

		local Selected = Variables.MovementBinded
		local Size = Selected and Selected.Size

		if not Selected then return end

		Selected:Rotate()
	end)

	Utilities.KeyDown:Connect(Enum.KeyCode.Return, function()
		if not Input() then return end

		local Slot = self:GetSlot()
		if not Slot then return end

		local Occupied = Slot.OccupiedBy
		local Selected = Variables.MovementBinded

		if Selected then AbideCheck() Debounce = false return end
		if not Occupied then return end

		Occupied:Interact(true)
	end)

	self.InputLoaded = true
end

function Class:GetInputState() : boolean
	local self = self or Current

	return self.TakesInput
end

function Class.GetCursor()
	return Current
end

function Class.New()
	local Defaults = Variables.Defaults
	local Cursor = Current or DeepClone(Defaults)

	setmetatable(Cursor, Class)

	Cursor:Update()
	Cursor:EnableInput(Defaults.TakesInput)

	Current = Cursor

	return Cursor
end

Class.Variables = Variables

return Class