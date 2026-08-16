local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local Player = Players.LocalPlayer
local PlayerGui = Player.PlayerGui

local Healthbar = PlayerGui:WaitForChild("Healthbar", 999)
local InventoryGui = PlayerGui:WaitForChild("Inventory", 999)

local Framework = ReplicatedStorage.Framework
local Sounds = SoundService.Interactions

local Data = Framework.Data
local Packages = Framework.Packages
local Mechanics = Framework.Mechanics

local Classes = script.Classes

local States = require(Data.States)
local HudSystem = require(Mechanics.HudSystem)
local InterfaceEffects = require(Packages.InterfaceEffects)

local Shared = require(script.Shared)
local Variables = require(script.Variables)

local Events = Variables.Events

local SlotClass = require(Classes.Slot)
local CursorClass = require(Classes.Cursor)
local InstanceClass = require(Classes.Instance)

local Debounce = false

local System = {
	Variables = Variables
}

local function HandleVisibility(Tween, Boolean, Forced)
	if Boolean then
		InventoryGui.Enabled = true

		local _ = Tween and task.wait(Tween.TweenInfo.Time * 0.5)
		local _ = not Forced and CursorClass.EnableInput(nil, true, true)

		return
	end

	local _ = not Forced and CursorClass.EnableInput(nil, false)
	local _ = Tween and Tween.Completed:Wait()

	InventoryGui.Enabled = false
end

local function HandleMovementAndCamera(Enabled : boolean)
	local MovementSystem = require(Mechanics.MovementSystem)
	local CameraSystem = require(Mechanics.CameraSystem)

	local Enum = require(Mechanics.CameraSystem.Enum)
	local CameraMode = (not Enabled and Enum._CameraModes.Disabled) or Enum._CameraModes.Enabled

	MovementSystem:Enable(Enabled)
	CameraSystem.Enabled(CameraMode)
end

function System:Start()
	local Inventory = PlayerGui:WaitForChild("Inventory") -- I'm keeping this idk why
	local Holder = Inventory.Holder

	local Categories = Holder.Inventory.Categories
	local Templates = Holder.Inventory.Templates
	
	InterfaceEffects.StorePosition(Categories.Discard.Grid)
	InterfaceEffects.OutFrom("Right", Categories.Discard.Grid, TweenInfo.new(0))

	local TemplateCell = Templates.Cell

	for _, Instance in Categories:GetChildren() do
		local Grid = Instance.Grid
		local Name = Instance.Name

		local Slots = Grid.Slots

		local CellCount = Shared.GetMaxCells(Grid)

		local LoadedCategory = {
			CellCount = CellCount;
			Grid = Grid;
			OnTween = false;
			Name = Name
		}

		Shared.ClearSlots(Grid)

		for Y = 1, CellCount.Y do
			for X = 1, CellCount.X do
				local ID = Y .. "_" .. X -- for proper frame alignment :>
				local Position = Vector2.new(X, Y)

				local Cell = TemplateCell:Clone()

				Cell.Name = ID
				Cell.Visible = true
				Cell.Parent = Slots

				LoadedCategory[ID] = SlotClass.New(Cell, Position)
			end
		end

		Variables.Categories[Name] = LoadedCategory
	end

	CursorClass.New()
end

function System.DiscardTray(Enabled : boolean)
	Shared.DiscardTray(Enabled)
end

function System.AddItem(Instance : Tool, Properties : {})
	if not Instance then return end
	Properties = Properties or {}
	
	local Item = InstanceClass.New(Instance, Properties.Amount)
	if not Item then return end
	
	Item:Setup(Properties.Position)

	CursorClass.Update()
	Events.ItemAdded:Fire(Item, Instance)

	return Item
end

function System.Take(Instance : Instance, Amount : number)
	if not Instance then return end
	
	local ItemManager = require(Packages.ItemManager)
	
	local IsForced = ItemManager.Main.GetInfo(Instance, "TakeForced")
	local StackSize = ItemManager.Main.GetInfo(Instance, "StackSize") or 1

	local Name = Instance.Name

	States.Taking:ForceEnable(true)
	HandleVisibility(nil, true, true)
	
	local function PlaySound()
		local Sound = Sounds.Take:FindFirstChild(Name)
		local _ = Sound and Sound:Play()
	end
	
	InventoryGui.Holder.Transparency = 1
	
	local Matches = System:GetItemMatches(Name)
	local HasMatches = Matches[1]
	
	local Item = InstanceClass.New(Instance)

	if IsForced then
		PlaySound()
	end
	
	local WasTaken = Item:Take(Amount)
	InventoryGui.Enabled = false

	if WasTaken then
		local Clone = Instance:Clone()
		local ValidMatches = false
			
		Item:Destroy()
		
		if HasMatches then
			for _, Match in Matches do
				local Invalid = Match.Amount >= StackSize
				if Invalid then continue end
				
				ValidMatches = true
				
				Match:AddToStack(Amount)
				break
			end
		end
		
		if not ValidMatches then
			System.AddItem(Clone, {Amount = Amount})
		end
		
		if not IsForced then
			PlaySound()
		end
	end

	States.Taking:ForceEnable(false)
end

function System:Enabled(Boolean : boolean)
	Shared.EnableInventory(Boolean)
end

function System:GetItems()
	return Shared.GetItems()
end

function System:GetItem(Name : string)
	local Items = Shared.GetItems()
	
	local ToReturn
	
	for _, Item in Items do
		local Same = Item.Name == Name
		if not Same then continue end
		
		ToReturn = ToReturn or Item
		
		local Valid = ToReturn.Amount < Item.Amount
		if not Valid then continue end
		
		ToReturn = Item
	end
	
	return ToReturn
end

function System:GetItemMatches(Name : string)
	local Items = Shared.GetItems()

	local ToReturn = {}

	for _, Item in Items do
		local Same = Item.Name == Name
		if not Same then continue end

		table.insert(ToReturn, Item)
	end
	
	return ToReturn
end

States.OnInventory:AddRequirement(function(Enabled)
	local Cursor = CursorClass.GetCursor()
	
	local InputEnabled = Cursor:GetInputState()
	local MovementBinded = CursorClass.Variables.MovementBinded
	
	local AllowedToEnd = (Enabled and not InputEnabled) or (not Enabled and InputEnabled)
	local ToReturn = AllowedToEnd and not MovementBinded

	return ToReturn
end)

States.OnInventory.PreActivation:Connect(function()
	HandleMovementAndCamera(false)
end)

States.OnInventory.OnTrigger:Connect(function(Boolean)
	if Debounce then return end
	Debounce = true
	
	Variables.Events.Enabled:Fire(Boolean)

	if Boolean then 
		InstanceClass.Update(nil, "DisplayCharacter")
	end

	local DarkBG = InventoryGui.Holder
	local TweenInfo = TweenInfo.new(.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)

	local DesiredTransparency = (Boolean and 1 or 0)
	local BaseTransparency = (Boolean and 0 or 1)

	DarkBG.Transparency = BaseTransparency

	local Tween = TweenService:Create(DarkBG, TweenInfo, {Transparency = DesiredTransparency})
	Tween:Play()

	CursorClass.New()
	
	HandleVisibility(Tween, Boolean)

	Debounce = false
	System.Interactable = Boolean
end)

States.OnInventory.OnDeactivation:Connect(function()
	HandleMovementAndCamera(true)
end)

States.Taking.OnActivation:Connect(function()
	HandleMovementAndCamera(false)
	
	HudSystem.EnableHud(false, TweenInfo.new(0))
end)

States.Taking.OnDeactivation:Connect(function()
	HandleMovementAndCamera(true)
	
	HudSystem.EnableHud(true, TweenInfo.new(0.4))
end)

return System