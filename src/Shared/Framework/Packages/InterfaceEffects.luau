local TweenService = game:GetService("TweenService")

local Positions = {}
local Effects = {}

local function MultiplyUdims(A : UDim2, B : UDim2)
	return UDim2.fromScale(A.X.Scale * B.X.Scale, A.Y.Scale * B.Y.Scale)
end

function Effects.StorePosition(Frame)
	if Positions[Frame] then return end
	Positions[Frame] = Frame.Position
end

function Effects.ComeFrom(Position : "Top, Bottom, Left, Right", Frame : Frame, Info : TweenInfo)
	local UDims = {
		Top = UDim2.fromScale(0, 1);
		Bottom = UDim2.fromScale(0, -1);
		
		Left = UDim2.fromScale(-1, 0);
		Right = UDim2.fromScale(1, 0);
	}
	
	local FramePosition = Positions[Frame]
	local Tween = TweenService:Create(Frame, Info, {Position = FramePosition})
	
	if Info.Time == 0 then
		Frame.Position = FramePosition
		
		return
	end

	Tween:Play()
	
	return Tween
end

function Effects.OutFrom(Position : "Top, Bottom, Left, Right", Frame : Frame, Info : TweenInfo)
	local UDims = {
		Top = UDim2.fromScale(0, 1);
		Bottom = UDim2.fromScale(0, -1);

		Left = UDim2.fromScale(-1, 0);
		Right = UDim2.fromScale(1, 0);
	}

	local FramePosition = Positions[Frame]

	local FrameSize = Frame.Size

	local DirectionPosition = (UDims[Position] or UDims.Top) :: UDim2
	local DirectionalSize = MultiplyUdims(FrameSize, DirectionPosition)

	local DesiredPosition = (FramePosition + DirectionPosition + DirectionalSize)
	local Tween = TweenService:Create(Frame, Info, {Position = DesiredPosition})

	if Info.Time == 0 then
		Frame.Position = DesiredPosition

		return
	end

	Tween:Play()

	return Tween
end

return Effects