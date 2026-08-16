local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local ExtraFuncs = {}

local Debris = workspace.Debris

local Player = Players.LocalPlayer

local OnSightParams = RaycastParams.new()
OnSightParams.FilterType = Enum.RaycastFilterType.Exclude
OnSightParams:AddToFilter(Debris)

local function assert(Bool : boolean, Error_message : string)
	if not Bool then
		error(Error_message, 1)
	end
end

function ExtraFuncs:ChooseRandom(Table : {})
	local TableSize = #Table
	local Invalid = false
	
	if TableSize == 0 then
		Invalid = true
		for _, _ in Table do
			TableSize += 1
		end
	end
	
	local Chosen = Random.new():NextInteger(1, TableSize)
	
	if Invalid then
		local Index = 1
		for _, v in Table do
			if Chosen == Index then
				return v
			end
			Index += 1
		end
	else
		return Table[Chosen]
	end
end

function ExtraFuncs:GetClosestPlayerTo(Position : Vector3, HasToBeOnSight : boolean, MaxDistance : number)
	local ClosestDistance = MaxDistance
	local ClosestPlayer
	
	local OnSight = false
	
	for _, Player in Players:GetPlayers() do
		local Character = Player.Character or Player.CharacterAdded:Wait()
		local PlayerPosition = Character:GetPivot().Position		
		
		local OnSightRay = workspace:Raycast(Position, (PlayerPosition - Position), OnSightParams)
		local Distance = (Position - PlayerPosition).Magnitude
		
		if HasToBeOnSight and not OnSightRay or (OnSightRay.Instance and not OnSightRay.Instance:IsDescendantOf(Character)) then continue end
		
		if Distance > (MaxDistance or Distance) then continue end
		if Distance >= ClosestDistance then continue end
		
		ClosestDistance = Distance
		ClosestPlayer = Player
		OnSight = OnSightRay and true or false
	end
	
	return ClosestPlayer, OnSight
end

function ExtraFuncs.PlayerVisibleAt(Position : Vector3, Player : Player)
	local Character = Player.Character or Player.CharacterAdded:Wait()
	local PlayerPosition = Character:GetPivot().Position
	
	local OnSightRay = workspace:Raycast(Position, (PlayerPosition - Position), OnSightParams)
	
	if not OnSightRay or (OnSightRay.Instance and not OnSightRay.Instance:IsDescendantOf(Character)) then return end
	
	return true
end

function ExtraFuncs:TimedDisable(instance:Instance, Time:number)
	assert(instance and Time, "Argument is missing in timedEnable!")

	instance.Enabled = true

	task.delay(Time,function()
		instance.Enabled = false
	end)
end

function ExtraFuncs:ExecuteWhenDone(Animation : AnimationTrack, ToExec)
	task.spawn(function()
		Animation.Stopped:Wait()
		ToExec()
	end)
end

function ExtraFuncs:CollisionMoveTo(Model : Model, DesiredCFrame : CFrame)
	local ModelSize = Model:GetExtentsSize() * Vector3.new(0.8,0.6,0.8)
	local ModelPosition = Model:GetPivot()
	
	local Params = RaycastParams.new()
	
	Params.FilterType = Enum.RaycastFilterType.Exclude
	
	Params:AddToFilter(Model)
	Params:AddToFilter(Debris)
	
	Params:AddToFilter(Player.Character)
	
	local Ray = workspace:Spherecast(ModelPosition.Position,.5, (DesiredCFrame.Position - ModelPosition.Position), Params)

	if Ray then
		Model:MoveTo(Ray.Position)
		
		return true
	else
		Model:MoveTo(DesiredCFrame.Position)
	end
end

function ExtraFuncs:WaitFor(Seconds : number, Exeption : () -> boolean)
	local TimePassed = 0

	while true do
		if Exeption() then break end
		if TimePassed >= Seconds then break end

		TimePassed += RunService.Heartbeat:Wait()
	end
end

function ExtraFuncs:IsAnimPlaying(Animator : Animator, Animation : AnimationClip)
	for _, v in ipairs(Animator:GetPlayingAnimationTracks()) do
		if (v == Animation) or (v.Name == Animation.Name) then
			return v
		end
	end
end

return ExtraFuncs
