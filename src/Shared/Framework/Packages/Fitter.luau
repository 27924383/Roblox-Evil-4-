local Handler = {}

local function GetAspectRatio(Viewport : ViewportFrame)
	local AbsoluteSize = Viewport.AbsoluteSize
	
	return AbsoluteSize.X / AbsoluteSize.Y
end

local function GetHorizontalFov(Viewport : ViewportFrame, Camera : Camera)
	local Radians = math.rad(Camera.FieldOfView) / 2

	local Height = math.tan(Radians) * GetAspectRatio(Viewport)
	local ConclusiveRadian = math.atan(Height) * 2
	
	return math.deg(ConclusiveRadian)
end

function Handler.GetDistance(Object : Model, Viewport : ViewportFrame, Camera : Camera, Rotated : boolean)
	local IsModel = Object:IsA("Model")
	local PrimaryPart = IsModel and Object.PrimaryPart
	
	local Size = ((IsModel and ((PrimaryPart and PrimaryPart.Size) or Object:GetExtentsSize())) or Object.Size) / 2
	
	if Rotated then
		Size = Vector3.new(Size.Y, Size.X, Size.Z)
	end
	
	local VerticalFov = Camera.FieldOfView
	
	local HorizontalFov = GetHorizontalFov(Viewport, Camera)
	
	local DistY = Size.Y / math.tan(math.rad(VerticalFov / 2))
	local DistX = Size.X / math.tan(math.rad(HorizontalFov / 2))
	
	local ToReturn = math.max(DistX, DistY)

	return ToReturn
end


return Handler