local RunService = game:GetService("RunService")

local Signals = require(script.Signals)

local Class = {}
local CreatedSprings = {}
Class.__index = Class

function Class:ChangePosition(Position : Vector3)
	self.Position = Position
end

function Class:Destroy()
	local Index = table.find(CreatedSprings, self)
	if not Index then return end

	table.remove(CreatedSprings, Index)
	table.clear(self)
end

function Class.New(Position : Vector3, Properties : {Speed : number, Loss : number})
	local Spring = {
		Position = Position or Vector3.zero;
		CurrentPosition = Position or vector.zero;

		Updated = Signals:CreateSignal(); 

		Loss = Properties.Loss or 5;
		Speed = Properties.Speed or 20;
		
		Velocity = Vector3.zero
	}

	setmetatable(Spring, Class)
	table.insert(CreatedSprings, Spring)

	return Spring	
end

RunService.RenderStepped:Connect(function(DeltaTime)
	DeltaTime *= 10
	
	for _, Spring in CreatedSprings do
		local Offset = (Spring.CurrentPosition - Spring.Position)

		local Speed = Spring.Speed
		local Loss = Spring.Loss
		local Velocity = Spring.Velocity

		local Force = -Speed * Offset - Loss * Velocity

		local DesiredVelocity = Velocity + Force * DeltaTime
		local DesiredPosition = Spring.CurrentPosition + (DesiredVelocity * DeltaTime)

		Velocity = DesiredVelocity
		
		Spring.CurrentPosition = DesiredPosition
		Spring.Updated:Fire(DesiredPosition)
	end
end)

return Class