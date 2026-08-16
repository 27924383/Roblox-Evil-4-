local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Framework = ReplicatedStorage.Framework
local Packages = Framework.Packages

local ExtraUtilities = require(Packages.ExtraUtilities)
local Types = require(script.Parent.Types)

local Shared = {}

function Shared:MoveTowardsTarget()
	local self = self :: Types.Ganado
	local Target = self.Target

	if self.Moving then return end

	self.Moving = true

	local Position = self.Model:GetPivot().Position
	local TargetPosition = Target.Character:GetPivot().Position

	local OnSight = ExtraUtilities.PlayerVisibleAt(Position, Target)

	local Humanoid = self.Model.Humanoid :: Humanoid

	task.defer(function()
		if not OnSight then
			self.Path:ComputeAsync(Position, TargetPosition)

			local Waypoints = self.Path:GetWaypoints()

			for Index, Waypoint : PathWaypoint in Waypoints do

				Humanoid:MoveTo(Waypoint.Position)
				Humanoid.MoveToFinished:Wait()

				local OnSight = ExtraUtilities.PlayerVisibleAt(self.Model:GetPivot().Position, Target)

				if OnSight then break end
			end
		else
			Humanoid:MoveTo(TargetPosition)
			task.wait()
		end
	end)

	self.Moving = false
end

return Shared