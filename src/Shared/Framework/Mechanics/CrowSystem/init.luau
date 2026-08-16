local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = ReplicatedStorage.Assets
local Animations = Assets.Animations.Crow

local Interactables = workspace.Interactables
local Breakable = Interactables.Breakable
local CrowsFolder = Breakable.Crows

local Class = {}
local Crows = {}

Class.__index = Class

function Class:FlyAway(Speed)
	if self.FlyingAway then return end
	self.FlyingAway = true
	
	local Crow = self.Model
	Crows[Crow] = nil
	
	for _, Part in Crow:GetDescendants() do
		local Valid = Part:IsA("BasePart")
		if not Valid then continue end

		Part.CanQuery = false
	end

	local AnimationController = Crow.AnimationController :: AnimationController
	local Animator = AnimationController.Animator :: Animator
	
	local StartAnim = Animator:LoadAnimation(Animations.Start)
	local DuringAnim = Animator:LoadAnimation(Animations.Flying)
	
	local WalkSpeed = 17
	
	StartAnim:Play()
	StartAnim.Looped = false
	
	StartAnim.Stopped:Once(function()
		DuringAnim:Play()
		DuringAnim.Looped = true
	end)
	
	task.wait(1)
	
	local MoveDirection = Random.new():NextUnitVector() * Vector3.new(1,0,1) * WalkSpeed
	local Rot = CFrame.lookAt(Vector3.zero, MoveDirection).Rotation

	local Connection = RunService.Heartbeat:Connect(function(DeltaTime)
		local HeightBoost = Vector3.new(0,Speed, 0)
		
		local ExtraPos = (MoveDirection + HeightBoost) * DeltaTime 
		
		local CrowPivot = CFrame.new(Crow:GetPivot().Position)
		local EndPos = CrowPivot * CFrame.new(ExtraPos)
		
		Crow:PivotTo(EndPos * Rot)
	end)
	
	task.wait(20)
	
	if not Crow then return end
	
	Connection:Disconnect()
	Crow:Destroy()
end

Class.New = function(Model)	
	for _, Part in Model:GetChildren() do
		local Valid = Part:IsA("BasePart")
		if not Valid then continue end
		
		Part.CollisionGroup = "Crow"
	end
	
	Model.Parent = CrowsFolder
	
	local Table = {
		Model = Model, 
		FlyingAway = false
	}
	
	setmetatable(Table, Class)
	
	Crows[Model] = Table
	
	return {Model = Model}
end

Class.GetCrows = function()
	return Crows
end

return Class