local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local Effects = {}

local function GetEffectPart(Duration : number) : Part
	local Part = Instance.new("Part")

	Part.Anchored = true
	Part.Size = Vector3.zero

	Part.CanCollide = false
	Part.CanQuery = false
	Part.CanTouch = false

	Part.Transparency = 1

	if Duration then
		Debris:AddItem(Part, Duration)
	end

	return Part
end

local function AddEffect(Name, Func : (any) -> nil)
	Effects[Name] = Func
end

function Effects:GetEffect(Name)
	return Effects[Name]
end

AddEffect("ItemDropped", function(Part)
	if not Part then return end
	
	local Effects = script.ItemEffects

	local Mark = Effects.Mark:Clone()
	local Attachment = GetEffectPart()

	Attachment:PivotTo(Part:GetPivot())

	Mark.Parent = Attachment
	Attachment.Parent = Part
	
	Mark:Emit(1)
end)

AddEffect("WoodenBoxBreak", function(Position)
	if not Position then return end
	local Effects = script.WoodEffects

	local Big = Effects.Big:Clone()
	local Small = Effects.Small:Clone()

	local Part = GetEffectPart(10)

	Big.Parent = Part
	Small.Parent = Part

	Big:Emit(4) 
	Small:Emit(7)

	Part.Position = Position
	Part.Parent = workspace
end)

AddEffect("Blood", function(Position)
	if not Position then return end
	local Effects = script.BloodEffects

	local Big = Effects.Big:Clone()
	local Small = Effects.Small:Clone()

	local Part = GetEffectPart(10)

	Big.Parent = Part
	Small.Parent = Part

	Big:Emit(8) 
	Small:Emit(10)

	Part.Position = Position
	Part.Parent = workspace
end)

return Effects
