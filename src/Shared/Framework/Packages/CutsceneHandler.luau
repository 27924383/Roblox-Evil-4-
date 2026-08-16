local AnimationClipProvider = game:GetService("AnimationClipProvider")
local KeyframeSequenceProvider = game:GetService("KeyframeSequenceProvider")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")


local CutsceneFunctions = {
	Action = {};
	Effect = {}
}

local MainFunctions = {}

local function assert(Value : any, ErrorMessage : string)
	if not Value then
		error(ErrorMessage)
	end
end

--[[
function CutsceneFunctions.Action.EquipTool(Name:string, Item:string)
	local DesiredCharacter
	local Player = Players.LocalPlayer

	if Name == "Leon" or Name == "Character" or Name == "Player" then
		DesiredCharacter = Players.LocalPlayer.Character
	end

	assert(DesiredCharacter, "Desired character was not found!")

	local EquippedWeapon = DesiredCharacter:FindFirstChildOfClass("Tool")
	local DesiredEquippedWeapon = ItemHandler.Functions.GetItem(Item) :: Tool

	if not DesiredEquippedWeapon then
		warn("weapon ", Item, " is missing in the items folder!")
	end
	
	DesiredEquippedWeapon = DesiredEquippedWeapon:Clone()
	DesiredEquippedWeapon.Parent = Player.Backpack
	
	local Humanoid = DesiredCharacter:FindFirstChild("Humanoid")
	local LastTool = EquippedWeapon
	
	if LastTool then
		local LastToolInstance = Instance.new("ObjectValue")
		LastToolInstance.Name = "LastToolBeforeCutscene"
		LastToolInstance.Value = LastTool
		LastToolInstance.Parent = DesiredCharacter
	end
	
	Humanoid:EquipTool(DesiredEquippedWeapon)	
end]]

function CutsceneFunctions.Action.UnequipTool(Name:string, Item:string)
	local Player = Players.LocalPlayer
	local DesiredCharacter

	if Name == "Leon" or Name == "Character" or Name == "Player" then
		DesiredCharacter = Players.LocalPlayer.Character
	end

	assert(DesiredCharacter, "Desired character was not found!")

	local EquippedWeapon = DesiredCharacter:FindFirstChildOfClass("Tool")
	local Humanoid = DesiredCharacter:FindFirstChildOfClass("Humanoid")
	local LastTool = DesiredCharacter:FindFirstChildOfClass("Tool")
	
	if EquippedWeapon.Name == Item then
		local LastTool = DesiredCharacter:FindFirstChild("LastToolBeforeCutscene")
		if LastTool then	
			Humanoid:EquipTool(LastTool.Value)
		else
			Humanoid:UnequipTools()
		end
	end
end

function CutsceneFunctions.Effect.Blackout(Time)
	local Player = Players.LocalPlayer
	local ScreenGui = Instance.new("ScreenGui")
	ScreenGui.Name = "BlackoutEffect"
	ScreenGui.IgnoreGuiInset = true
	ScreenGui.DisplayOrder = 999

	local Frame = Instance.new("Frame")
	Frame.Size = UDim2.new(2,0,2,0)
	Frame.Position = UDim2.new(0,0,0,0)
	Frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	Frame.ZIndex = 1000	

	Frame.Parent = ScreenGui
	ScreenGui.Parent = Player.PlayerGui

	Debris:AddItem(ScreenGui, Time)
end

local function RemoveBorders(String)
	String = string.split(String, "(")
	String[2] = string.sub(String[2], 1, string.len(String[2]) - 1)

	return String
end

local function SplitAndRemoveSpaces(String, Separator)
	local SplitString = string.split(String, Separator)
	for i, v in ipairs(SplitString) do
		SplitString[i] = string.gsub(v, " ", "")
	end
	return SplitString
end

function MainFunctions.GetKeyframeEvents(ID)
	local KFSequence

	while not KFSequence do
		local Success = pcall(function()
			KFSequence = AnimationClipProvider:GetAnimationClipAsync(ID)
		end)
	end

	local Events = {}

	for _, Keyframe : KeyframeMarker in KFSequence:GetDescendants() do
		if Keyframe:IsA("MarkerCurve") then
			table.insert(Events, Keyframe.Length, Keyframe)
		end
	end

	table.sort(Events)

	return Events
end

function MainFunctions.PlayFromAnimationEvents(EventsTable)
	for Time, Event in pairs(EventsTable) do

		local EventType = Event.Name
		local EventActions = RemoveBorders(Event.Value)

		local FunctionName = EventActions[1]
		local FunctionArguments = SplitAndRemoveSpaces(EventActions[2], ",")

		local EventType_Cutscene = CutsceneFunctions[EventType]

		if not EventType_Cutscene then
			print("Event type ".. EventType .. " is missing!")
			return
		end

		local Event_Function = EventType_Cutscene[FunctionName]

		if not Event_Function then
			print("Event function ".. FunctionName, " is missing!")
			return
		end

		task.delay(Time, function()
			Event_Function(table.unpack(FunctionArguments))
		end)

	end
end

return {MainFunctions = MainFunctions, CutsceneFunctions = CutsceneFunctions}
