local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Debris = workspace.Debris
local Player = Players.LocalPlayer

local LaserBeamBall = ReplicatedStorage.LaserBeam
local LaserBeamCylinder = Instance.new("Part")

LaserBeamCylinder.Anchored = true

LaserBeamCylinder.Transparency = 0.7
LaserBeamCylinder.CastShadow = false
LaserBeamCylinder.Color = Color3.fromRGB(255, 0, 0)
LaserBeamCylinder.Material = Enum.Material.Neon

LaserBeamCylinder.Shape = Enum.PartType.Cylinder
LaserBeamCylinder.Size = Vector3.new(0,0,0)

LaserBeamCylinder.CanCollide = false
LaserBeamCylinder.CanQuery = false
LaserBeamCylinder.CanTouch = false
LaserBeamCylinder.Parent = ReplicatedStorage

local BeamArgs = RaycastParams.new()
BeamArgs.FilterType = Enum.RaycastFilterType.Exclude
BeamArgs:AddToFilter(Debris)

local Handler = {}

local function GetEquippedWeapon()
	local Character = Player.Character
	if not Character then return end

	return Character:FindFirstChildOfClass("Tool")
end

function Handler.Visible(Enabled : boolean)
	local Parent = (Enabled and Debris.GunLaser) or ReplicatedStorage

	LaserBeamCylinder.Parent = Parent
	LaserBeamBall.Parent = Parent
end

function Handler.Update()
		local Weapon = GetEquippedWeapon()
		if not Weapon then return end

		local Laser = Weapon:FindFirstChild("Laser")
		if not Laser then return end

		local Start = Laser:FindFirstChild("Start") :: Attachment
		local End = Laser:FindFirstChild("End") :: Attachment

		if not Start or not End then return end

		local OffsetVector = Vector3.new(1,0,0)
		local DesiredPos = Start.WorldCFrame * CFrame.new(OffsetVector)

		local Orientation = (DesiredPos.Position - Start.WorldPosition)

		local Raycast = workspace:Raycast(Start.WorldPosition, Orientation.Unit * 150, BeamArgs)

		if Raycast and Raycast.Position then
			End.WorldPosition = Raycast.Position
		else
			End.WorldPosition = (Start.WorldCFrame * CFrame.new(Vector3.new(150,0,0))).Position
		end

		local Distance = (Start.WorldPosition - End.WorldPosition)

		LaserBeamCylinder.Size = Vector3.new(Distance.Magnitude, 0.06, 0.06)

		LaserBeamCylinder.CFrame = CFrame.lookAt(Start.WorldPosition, End.WorldPosition) * CFrame.new(0,0, -Distance.Magnitude / 2) * CFrame.Angles(0,math.rad(90),0)

		local Distance = (Start.WorldPosition - End.WorldPosition).Magnitude

		local DesiredSizeVector = math.clamp(Distance / 60, 0.29, 1) * 1.1

		LaserBeamBall.Position = End.WorldPosition
		LaserBeamBall.Size = Vector3.new(DesiredSizeVector, DesiredSizeVector, DesiredSizeVector / 2)
	end

return Handler