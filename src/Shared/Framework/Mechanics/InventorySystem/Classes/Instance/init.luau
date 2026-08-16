--!nocheck

local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local Player = Players.LocalPlayer
local PlayerGui = Player.PlayerGui

local InventoryGui = PlayerGui:WaitForChild("Inventory", 999)
local Holder = InventoryGui.Holder

local Inventory = Holder.Inventory
local Inspection = Holder.Inspection

local OnDisplay = Inspection.Main.OnDisplay
local Background = Inspection.Main.BG

local Items = Inventory.Items
local Templates = Inventory.Templates
local Categories = Inventory.Categories

local Framework = ReplicatedStorage.Framework
local Assets = ReplicatedStorage.Assets

local Animations = Assets.Animations

local Mechanics = Framework.Mechanics
local Packages = Framework.Packages

local InventoryHandler = script.Parent.Parent
local CursorClass = script.Parent.Cursor

local TypesFolder = script.Types
local Variables = require(script.Variables)

local Cursor = require(CursorClass)

local HudSystem = require(Mechanics.HudSystem)
local AnimationSystem = require(Mechanics.AnimationSystem)

local Fitter = require(Packages.Fitter)
local Utilities = require(Packages.Utilities)
local ItemManager = require(Packages.ItemManager)

local InvVariables = require(InventoryHandler.Variables)
local Shared = require(InventoryHandler.Shared)

local InventoryVariables = require(script.Parent.Parent.Variables)
local CursorVariables = require(CursorClass.Variables)

local Class = {}
Class.__index = Class

local Id = 1

local function DeepClone(Table : {})
	local Cloned = {}

	for Index, Value in Table do
		local IsTable = typeof(Value) == "table"

		Cloned[Index] = IsTable and DeepClone(Value) or Value
	end

	return Cloned
end

function Class:PlacementValid(Position : Vector2, Category : string)
	return Shared.Project(Position, self.Size, Category, self)
end

function Class:FindAvailableSlot(Category : string) : Vector2
	local Grid = InvVariables.Categories[Category]

	local CellCount = Grid.CellCount

	for X = 1, CellCount.X do
		for Y = 1, CellCount.Y do
			local Position = Vector2.new(X,Y)

			local Valid, _, Reason = Shared.Project(Position, self.Size, Category, self)
			if Valid then return Position end
		end
	end
end

function Class:MoveTo(Position : Vector2, Category : string)
	local Category = Category or self.Category

	local Slot = Shared.GetSlot(Position, Category)

	if not Slot then return end

	self.Position = Position
	self.Category = Category

	self:Update("Position")
end

function Class:AbideByCursor(Enabled : boolean, IsSwitch : boolean)
	local DesiredAnchorPoint = Enabled and Vector2.new(0, 0.05) or Vector2.zero
	local Viewport = self.Viewport

	Viewport.AnchorPoint = DesiredAnchorPoint
	
	Cursor.MoveTo(nil, self.Position)

	self.AbidesByCursor = Enabled
	if not IsSwitch then
		InventoryVariables.Events.MovementBinded:Fire(Enabled and self)
	end

	CursorVariables.MovementBinded = Enabled and self
	self:Update("Status")

	Cursor.Update(nil, nil, true)

	if not Enabled then
		self:Update("Collision")
	end
end

function Class:Update(Property : string, ...)
	local Properties = {
		Viewport = function()
			local Model = self.Model
			local Viewport = Templates.Item:Clone()
			local Camera = Instance.new("Camera", Viewport)

			Viewport.Name = self.Name
			Viewport.Visible = true
			Viewport.CurrentCamera = Camera

			self.Camera = Camera
			self.Viewport = Viewport
			Viewport.Parent = Items
		end,

		Size = function()
			local ScreenSize = Holder.AbsoluteSize

			local Position = Vector2.one
			local Category = self.Category
			local Viewport = self.Viewport
			local Size = self.Size

			if not Viewport then return end

			local TopSlot = Shared.GetSlot(Position, Category)
			local BottomSlot = Shared.GetSlot(Size, Category)

			local BottomOffset = BottomSlot.Slot.AbsoluteSize

			local ViewportSize = (BottomSlot.Slot.AbsolutePosition + BottomOffset - TopSlot.Slot.AbsolutePosition) / ScreenSize

			Viewport.Size = UDim2.fromScale(ViewportSize.X, ViewportSize.Y)
			self:Update("Status")
		end;

		Position = function()
			local ScreenSize = Holder.AbsoluteSize

			local ItemPosition = self.Position
			local ItemCategory = self.Category
			local Viewport = self.Viewport
			local ItemSize = self.Size

			if not Viewport then return end

			local SlotTable = Shared.GetSlot(ItemPosition, ItemCategory)

			local Slot = SlotTable.Slot :: Frame

			local Offset = Templates.Item.AbsolutePosition
			local Position = (Slot.AbsolutePosition - Offset) / ScreenSize

			Viewport.Position = UDim2.fromScale(Position.X, Position.Y)
			self:Update("Status")
		end;

		Collision = function()
			if not self.Collides then return end

			local Position = self.Position
			local Category = self.Category
			local Size = self.Size

			local LastSlots = self.CollisionSlots

			local Offset = Vector2.new(1,1)
			local Start = Position

			local Colliders = {}

			for X = 1, Size.X do
				for Y = 1, Size.Y do
					local Position = Position + Vector2.new(X,Y) - Offset
					local Slot = Shared.GetSlot(Position, Category)

					Slot:Occupy(self)
					table.insert(Colliders, Slot)
				end
			end

			for Index, Slot in LastSlots do
				local Same = table.find(Colliders, Slot)
				local Different = Slot.OccupiedBy ~= self

				if Same or Different then continue end

				Slot:Occupy(false)
			end

			self.CollisionSlots = Colliders
		end;

		Model = function()
			local Camera = self.Camera
			local Model = self.Model
			local Viewport = self.Viewport

			local Rotation = self.Rotation

			if not Model or not Viewport then return end

			local IsRotated = self.Rotation == 90 or self.Rotation == 270
			local Distance = Fitter.GetDistance(Model, Viewport, Camera, IsRotated) * 1.2

			local DesiredCFrame = Camera.CFrame * CFrame.new(0,0, -Distance) * CFrame.Angles(0, 0, math.rad(Rotation))

			Model:PivotTo(DesiredCFrame)
			Model.Parent = Viewport
		end;

		DisplayCharacter = function()
			local Character = Player.Character
			Character.Archivable = true

			local CharacterViewport = Holder.Character.ViewportFrame
			local WorldModel = CharacterViewport.WorldModel

			local Placeholder = WorldModel.Placeholder

			local Clone = Character:Clone()
			local Weapon = Clone:FindFirstChildOfClass("Tool")

			Clone.Name = "Placeholder"

			for _, Instance in Clone:GetDescendants() do
				local IsScript = Instance:IsA("LocalScript") or Instance:IsA("Script") or Instance:IsA("ModuleScript")

				if IsScript then
					Instance:Destroy()
				end
			end

			Clone:PivotTo(Placeholder:GetPivot())
			Clone.PrimaryPart.Anchored = true

			Placeholder:Destroy()
			Clone.Parent = WorldModel

			local Animation = AnimationSystem.Play(Clone, Animations.Player, "Idling", {Looped = true})
			Animation:AdjustWeight(100, 0)

			if Weapon then
				local ToolAnims = AnimationSystem:GetAnimationsOf("Weapons")

				local Exists = ToolAnims:FindFirstChild(Weapon.Name)
				if not Exists then return end

				local Animation = AnimationSystem.Play(Clone, Exists, "InventoryIdling", {Looped = true})
				if not Animation then return end

				Animation:AdjustWeight(100, 0)
			end
		end,

		SelectionInterface = function()
			if not self.Type then return end

			local Interface = Templates.Selection

			local function GetButton(Index)
				local Buttons = Interface.Buttons

				return Buttons:FindFirstChild(tostring(Index))
			end

			local ColorOn = Variables.Colors.SelectionInterfaceOn
			local ColorOff = Variables.Colors.SelectionInterfaceOff

			local Buttons = Interface.Buttons		
			local Button = GetButton(self.Select_Index)
			
			local Type = require(self.Type)

			local Lookup = Type.Interactions(self)

			for _, Secondary : TextButton in Buttons:GetChildren() do
				local Index = tonumber(Secondary.Name)
				local Text = Lookup[Index]
				local Visible = Text ~= nil

				Secondary.Visible = Visible
				if not Visible then continue end

				local IsSelected = Secondary == Button
				local DesiredColor = IsSelected and ColorOn or ColorOff

				Secondary.Text = Text
				Secondary.TextColor3 = DesiredColor
				Secondary.TextStrokeColor3 = Color3.fromRGB(45, 30, 0)
				Secondary.TextStrokeTransparency = IsSelected and 0.2 or 1

				local Stroke = Secondary:FindFirstChildOfClass("UIStroke")
				if Stroke then
					Stroke.Color = ColorOn
					Stroke.Transparency = IsSelected and 0.05 or 1
				end
			end
		end;

		Status = function()
			local Viewport = self.Viewport
			if not Viewport then return end

			self:Update("Amount")
			self:Update("Equipped")
			self:Update("ZIndex")
		end,

		Amount = function()
			local LoadedStats = self.LoadedStats
			local IsGun = self.GunClass

			local ItemPosition = self.Position
			local ItemCategory = self.Category

			local Amount = (IsGun and IsGun.Ammo) or self.Amount
			local Viewport = self.Viewport

			local ItemSize = self.Size
			local ScreenSize = Holder.AbsoluteSize

			local Valid = Amount and Amount > 1

			if not LoadedStats then return end
			if not Valid then
				local LoadedStat = LoadedStats["Amount"]

				if not LoadedStat then return end

				LoadedStat:Destroy()
				LoadedStats["Amount"] = nil

				return 
			end

			if not Viewport then return end

			local Template = Templates.Stats.Amount

			local Interface = LoadedStats.Amount or Template:Clone()
			local Label = Interface.Label

			LoadedStats.Amount = Interface		

			local YOffset = Template.AbsolutePosition
			local XOffset = (Viewport.AbsoluteSize - Template.AbsoluteSize)

			local Position = (Viewport.AbsolutePosition - YOffset + XOffset) / ScreenSize

			Label.Text = Amount
			self:Update("ZIndex")

			Interface.Visible = true
			Interface.Position = UDim2.fromScale(Position.X, Position.Y)

			Interface.Parent = Inventory.Stats
		end,

		Equipped = function()
			local Character = Player.Character
			local Weapon = Character and Character:FindFirstChildOfClass("Tool")

			local Equipped = Weapon == self.Instance

			local LoadedStats = self.LoadedStats

			local ItemPosition = self.Position
			local ItemCategory = self.Category

			local Viewport = self.Viewport

			local ItemSize = self.Size
			local ScreenSize = Holder.AbsoluteSize

			self.Equipped = Equipped

			if not Viewport then return end
			if not Equipped then
				local LoadedStat = LoadedStats["Equipped"]
				if not LoadedStat then return end

				LoadedStat:Destroy()
				LoadedStats["Equipped"] = nil

				self.Equipped = false

				return 
			end

			local Template = Templates.Stats.Equipped
			local Offset = UDim2.fromScale(0, 0.01)

			local Interface = LoadedStats.Equipped or Template:Clone()
			local Label = Interface.Label

			local YOffset = Template.AbsolutePosition
			local Position = (Viewport.AbsolutePosition - YOffset) / ScreenSize

			LoadedStats.Equipped = Interface
			self:Update("ZIndex")

			Interface.Visible = true
			Interface.Position = UDim2.fromScale(Position.X, Position.Y) + Offset

			Interface.Parent = Inventory.Stats
		end,
		
		ZIndex = function()
			local IsMoving = self.AbidesByCursor
			local IsSelected = self.Selected
			local Viewport = self.Viewport
			if not Viewport then return end
			
			local Indexes = Variables.Index
			
			local SelectedIndex = IsSelected and Indexes.Selected or Indexes.Default
			local MovingIndex = (IsMoving and Indexes.Moving) or Indexes.Default
			
			local Desired = math.max(SelectedIndex, MovingIndex)
			local LoadedStats = self.LoadedStats
			
			Viewport.ZIndex = Desired

			for _, Frame : Frame in LoadedStats do
				Frame.ZIndex = Desired + 1

				for _, Child in Frame:GetChildren() do
					pcall(function()
						Child.ZIndex = Desired + 2
					end)
				end
			end
		end,
	}

	local Function = Properties[Property]
	if not Function then return end
	
	Function(...)
end

function Class:Select(Enabled : boolean)
	self.Selected = Enabled
	local Viewport = self.Viewport
		
	local Colors = Variables.Colors
	local Outline = Viewport.Outline

	local DesiredColor = Enabled and Colors.Selection or Colors.Default
	
	Outline.Color = DesiredColor
	self:Update("ZIndex")
end

function Class:Interact(Enabled : boolean)
	task.defer(function()
		local Interface = Templates.Selection
		local EndSize = UDim2.fromScale(0.066, 0)

		local CursorInput = Cursor.GetInputState()
		local StopsCursor = not (Enabled and CursorInput)

		Cursor.EnableInput(nil, StopsCursor)

		self.Interacting = Enabled
		self.Select_Index = 1

		self:Update("SelectionInterface")
		self:Update("Status")

		Interface.Visible = Enabled

		Interface.Position = UDim2.fromScale(0,0)
		Interface.Size = UDim2.fromScale(0, Interface.Size.Y.Scale)

		if not Enabled then return end
		InvVariables.Events.Interacted:Fire(true)
		local TweenInfo = TweenInfo.new(.2, Enum.EasingStyle.Sine, Enum.EasingDirection.In)

		local Viewport = self.Viewport
		local ScreenSize = Holder.AbsoluteSize

		local YOffset = Interface.AbsolutePosition
		local XOffset = Viewport.AbsoluteSize * Vector2.new(1,0)

		local OffsetPosition = (Viewport.AbsolutePosition - YOffset + XOffset)
		local GlanceOffset = UDim2.fromScale(0.005, 0.01)

		local ScalePosition = OffsetPosition / ScreenSize
		local DesiredPosition = UDim2.fromScale(ScalePosition.X, ScalePosition.Y) + GlanceOffset

		Interface.ZIndex = Variables.Index.Selection
		Interface.Position = DesiredPosition

		TweenService:Create(Interface, TweenInfo, {Size = Interface.Size + EndSize}):Play()

		if self.Interact_InputLoaded then return end
		local Type = require(self.Type)

		local Lookup, Interactions = Type.Interactions(self)

		local function Input()
			return self.Interacting and self.Interact_InputLoaded
		end

		local function UseSelected(Index)
			if not Input() then return end

			self.Select_Index = Index or self.Select_Index

			local Name = Lookup[self.Select_Index]
			if not Name then return end

			local DesiredFunction = Interactions[Name]
			assert(DesiredFunction, "Function for button " .. Name .. " is missing!")

			self.Interact(self, false)
			InvVariables.Events.Interacted:Fire(false)

			DesiredFunction(self)
		end

		Utilities.KeyDown:Connect(Enum.KeyCode.W, function()
			if not Input() then return end

			local EndIndex = self.Select_Index - 1

			local Exists = Lookup[EndIndex]
			if not Exists then return end
			InvVariables.Events.InteractionCursorMoved:Fire()

			self.Select_Index = EndIndex
			self:Update("SelectionInterface")
		end)

		Utilities.KeyDown:Connect(Enum.KeyCode.S, function()
			if not Input() then return end

			local EndIndex = self.Select_Index + 1

			local Exists = Lookup[EndIndex]
			if not Exists then return end
			InvVariables.Events.InteractionCursorMoved:Fire()

			self.Select_Index = EndIndex
			self:Update("SelectionInterface")
		end)

		Utilities.KeyDown:Connect(Enum.KeyCode.Return, function()
			UseSelected()
		end)

		Utilities.KeyDown:Connect(Enum.KeyCode.Backspace, function()
			if not Input() then return end

			self.Interact(self, false)
			InvVariables.Events.Interacted:Fire(false)
		end)

		for _, Button : TextButton in Interface.Buttons:GetChildren() do
			Button.Activated:Connect(function()
				local Index = Button:GetAttribute("PositionInList")

				UseSelected(Index)
			end)
		end

		self.Interact_InputLoaded = true
	end)
end

function Class:Resize(Size : Vector2)
	self.Size = Size or self.Size

	self:Update("Size")
	self:Update("Model")
end

function Class:AddToStack(Amount : number)
	local Limit = ItemManager.Main.GetInfo(self.Instance, "StackSize") or 1
	local FinishedProduct = self.Amount + Amount

	local AboveLimit = FinishedProduct > Limit
	local Negative = FinishedProduct <= 0

	if AboveLimit then
		local Rest = FinishedProduct - Limit

		self.Amount = Limit
		self:Update("Status")
		
		local Overflow = Class.New(self.Instance:Clone(), Rest)
		Overflow:Setup()
		
	elseif not AboveLimit and not Negative then
		self.Amount = FinishedProduct
		self:Update("Status")
	end

	if Negative then
		local Rest = math.abs(FinishedProduct)
		local HasRest = Rest > 0

		local Name = self.Name

		self:Destroy()

		if HasRest then
			local Items = Shared.GetItems()

			for _, Item in Items do
				local Same = (Item.Name == Name)

				if Same then
					Item:RemoveFromStack(Rest)

					return
				end
			end
		end
	end
end

function Class:RemoveFromStack(Amount : number)
	self:AddToStack(-Amount)
end

function Class:Examine()
	task.defer(function()
		if self.Examining then return end

		local Connection
		local Inputs = {}

		local function ClearInputs()
			for _, Input in Inputs do
				Input:Destroy()
			end

			table.clear(Inputs)
		end

		local function Enable(Boolean : boolean)
			HudSystem.EnableHud(not Boolean, TweenInfo.new(0))
			self.Examining = Boolean

			Inspection.Main.Visible = Boolean
			Background.Inspecting.Visible = Boolean
			Background.Taking.Visible = false

			Cursor.EnableInput(nil, not Boolean)

			if not Boolean then
				if Connection then
					Connection:Disconnect()
					Connection = nil
				end

				OnDisplay.Item:ClearAllChildren()

				return
			end

			local Inspecting = Background.Inspecting

			local DescriptionFrame = Inspecting.WeaponDescription
			local StatsFrame = Inspecting.WeaponStats

			local NameLabel = DescriptionFrame.WeaponName
			local DescriptionLabel = DescriptionFrame.WeaponDescription

			local Name = self.Name
			local Stats = self.Stats

			local Description = ItemManager.Main.GetInfo(self.Model, "Description") or ""

			local DisplayViewport = OnDisplay.Item
			DisplayViewport:ClearAllChildren()

			local ToDisplay = self.Model:Clone()
			local Camera = Instance.new("Camera", DisplayViewport)

			local BaseRotation = CFrame.Angles(math.rad(5), 0, math.rad(12))
			local Degrees = 0

			Connection = RunService.Heartbeat:Connect(function(DeltaTime)
				local Distance = Fitter.GetDistance(ToDisplay, DisplayViewport, Camera, false) * 2.3
				local Rotation = CFrame.Angles(0, math.rad(Degrees), 0)

				local DesiredCFrame = Camera.CFrame * CFrame.new(0,0, -Distance) * Rotation * BaseRotation

				ToDisplay:PivotTo(DesiredCFrame)

				Degrees += DeltaTime * 80

				if Degrees >= 360 then
					Degrees -= 360
				end
			end)

			DisplayViewport.CurrentCamera = Camera
			ToDisplay.Parent = DisplayViewport

			local HasStats = (Stats and true) or false

			NameLabel.Text = Name
			DescriptionLabel.Text = Description

			StatsFrame.Visible = HasStats

			if not HasStats then return end

			for _, Frame in StatsFrame:GetChildren() do
				local StatDetected, StatLevel = self:GetStatValue(Frame.Name)

				if StatDetected then
					local StatCubes = Frame.StatCubes
					local StatDisplay = Frame.StatDisplay

					StatDisplay.Lv.Text = tostring(StatDetected)

					for Index = 1, #StatCubes:GetChildren() do
						local StatCube = StatCubes:FindFirstChild(tostring(Index))

						if not StatCube then continue end

						if Index <= StatLevel then
							StatCube.BackgroundColor3 = Color3.fromRGB(72, 141, 149)
							StatCube.BackgroundTransparency = 0.4
						else
							StatCube.BackgroundColor3 = Color3.fromRGB(88, 102, 100)
							StatCube.BackgroundTransparency = 0.4
						end
					end
				end
			end
		end

		Enable(true)

		Inputs[1] = Utilities.KeyDown:Once(Enum.KeyCode.Return, function()
			ClearInputs()
			Enable(false)
		end)

		Inputs[2] = Utilities.KeyDown:Once(Enum.KeyCode.Backspace, function()
			ClearInputs()
			Enable(false)
		end)
	end)
end

function Class:Take(Amount : number)
	if self.Taking then return end
	Amount = math.max(Amount or 1, 1)
	
	local Connection

	local Buttons = Background.Taking.WeaponSelection

	local TakeText = ItemManager.Main.GetInfo(self.Model, "TakeText")
	local IsForced = ItemManager.Main.GetInfo(self.Model, "TakeForced")

	local Taken = false

	local Inputs = {}

	local function ClearInputs()
		for _, Input in Inputs do
			Input:Destroy()
		end

		table.clear(Inputs)
	end

	local function Enable(Boolean : boolean)
		self.Taking = Boolean

		Inspection.Main.Visible = Boolean
		Background.Taking.Visible = Boolean
		Background.Inspecting.Visible = false

		if not Boolean then
			if Connection then
				Connection:Disconnect()
				Connection = nil
			end

			OnDisplay.Item:ClearAllChildren()

			return
		end

		local Taking = Background.Taking
		local DescriptionLabel = Taking.WeaponDescription

		local Name = self.Name
		local Stats = self.Stats

		local Adapted = TakeText and string.gsub(TakeText, "{Amount}", tostring(Amount))

		local Description = Adapted or "Take the " .. self.Name .. "?"

		local DisplayViewport = OnDisplay.Item
		DisplayViewport:ClearAllChildren()

		local ToDisplay = self.Model:Clone()
		local Camera = Instance.new("Camera", DisplayViewport)

		local BaseRotation = CFrame.Angles(math.rad(5), 0, math.rad(12))
		local Degrees = 0

		Connection = RunService.Heartbeat:Connect(function(DeltaTime)
			local Distance = Fitter.GetDistance(ToDisplay, DisplayViewport, Camera, false) * 2.3
			local Rotation = CFrame.Angles(0, math.rad(Degrees), 0)

			local DesiredCFrame = Camera.CFrame * CFrame.new(0,0, -Distance) * Rotation * BaseRotation

			ToDisplay:PivotTo(DesiredCFrame)

			Degrees += DeltaTime * 80

			if Degrees >= 360 then
				Degrees -= 360
			end
		end)

		DisplayViewport.CurrentCamera = Camera
		ToDisplay.Parent = DisplayViewport

		DescriptionLabel.Text = Description
	end

	Enable(true)

	local Order = {
		{Button = Buttons.Yes, Function = function()
			Taken = true
			ClearInputs()	
		end};

		{Button = Buttons.No, Function = function()
			ClearInputs()
		end}
	}

	local Index = 1
	local MaxIndex = #Order

	local ColorOn = Variables.Colors.SelectionInterfaceOn
	local ColorOff = Variables.Colors.SelectionInterfaceOff

	local function Update()
		for InfoIndex, Info in Order do
			local Selected = InfoIndex == Index

			Info.Button.Visible = not IsForced
			Info.Button.TextColor3 = (Selected and ColorOn) or ColorOff
		end
	end

	Update()

	Inputs[1] = Utilities.KeyDown:Connect(Enum.KeyCode.A, function()
		if IsForced then return end

		Index += 1

		if Index > MaxIndex then
			Index = 1
		end
		
		InvVariables.Events.InteractionCursorMoved:Fire()
		Update()
	end)

	Inputs[2] = Utilities.KeyDown:Connect(Enum.KeyCode.D, function()
		if IsForced then return end

		Index -= 1

		if Index < 1 then
			Index = MaxIndex
		end
		
		InvVariables.Events.InteractionCursorMoved:Fire()
		Update()
	end)

	Inputs[3] = Utilities.KeyDown:Once(Enum.KeyCode.Return, function()
		local ChosenInfo = (IsForced and Order[1]) or Order[Index]
		assert(ChosenInfo, "Take option is missing!")

		self.Taking = false
		ChosenInfo.Function()	
	end)

	while self.Taking do
		RunService.Heartbeat:Wait()
	end

	Enable(false)
	return Taken
end

function Class:Destroy()
	if not self.Model then return end

	local IsBinded = CursorVariables.MovementBinded == self

	if IsBinded then
		CursorVariables.MovementBinded = nil
	end

	self.Model:Destroy()
	self.Instance:Destroy()

	if self.Viewport then
		InvVariables.Events.ItemDestroyed:Fire()
		
		self.Viewport:Destroy()
		self.Collides = false

		for _, Stat in self.LoadedStats do
			Stat:Destroy()
		end
	end

	for _, Slot in self.CollisionSlots do
		Slot:Occupy(nil)
	end

	table.clear(self)
	Cursor.Update(nil)
end

function Class:Rotate()
	local NewSize = Vector2.new(self.Size.Y, self.Size.X)

	local NewRotation = self.Rotation + 90

	if NewRotation >= 360 then
		NewRotation = 0
	end

	self.Rotation = NewRotation
	InvVariables.Events.ItemRotated:Fire(self)

	self:Resize(NewSize)	
end

function Class:Setup(Position : Vector2)
	local IsForced = ItemManager.Main.GetInfo(self.Instance, "TakeForced")
	if IsForced then return end

	local FreeSlot = (Position and self:PlacementValid(Position, "Suitcase") and Position) or self:FindAvailableSlot("Suitcase")
	if not FreeSlot then
		FreeSlot = self:FindAvailableSlot("Discard")

		Shared.EnableInventory(true)
		Shared.DiscardTray(true, true)

		self.Category = "Discard"

		while not FreeSlot do
			RunService.Heartbeat:Wait()
			FreeSlot = self:FindAvailableSlot("Discard")
		end

		Cursor.MoveTo(nil, FreeSlot, "Discard")
	end

	self:Update("Viewport")
	
	self.Position = FreeSlot
	self:MoveTo(FreeSlot)

	self:Update("Size")
	self:Update("Model")
	self:Update("Status")
	self:Update("Collision")
end

function Class.New(Instance : Model, Amount : number)
	if not Instance then return end
	
	local TypeName = ItemManager.Main.GetTypeOfItem(Instance)
	local Type = TypesFolder:FindFirstChild(TypeName) or TypesFolder.Default

	local IsForced = ItemManager.Main.GetInfo(Instance, "TakeForced")
	local IsWeapon = Type == TypesFolder.Weapons
	local HasWeaponStats = ItemManager.Main.GetInfo(Instance, "Stats") ~= nil

	if IsWeapon and not HasWeaponStats then
		Type = TypesFolder.Default
	end

	Amount = math.max(Amount or 1, 1)

	local Defaults = Variables.Defaults
	local Item = DeepClone(Defaults)
	
	Item.Instance = Instance
	Item.Model = Instance:Clone()
	Item.Size = ItemManager.Main.GetInfo(Instance, "Size")
	
	Item.Type = Type
	Item.Name = Instance.Name

	Item.Amount = 0
	Item.Rotation = 0
	Item.ID = Id
	
	setmetatable(Item, Class)
	
	local Extras = Type and require(Type).Setup(Item)
	if Extras then Extras(Item) end
	
	if not IsForced then
		Item:AddToStack(Amount)
	end
	
	Id += 1

	return Item
end

return Class