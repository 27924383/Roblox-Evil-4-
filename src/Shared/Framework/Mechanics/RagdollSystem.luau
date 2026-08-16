local Handler = {}

local Loaded = {}

function Handler.Ragdoll(Model : Model)
	local Humanoid = Model:FindFirstChildOfClass("Humanoid")
	local RootPart = Model.HumanoidRootPart
	
	Humanoid:ChangeState(Enum.HumanoidStateType.Dead)
	RootPart.CanCollide = false
	
	Loaded[Model] = Loaded[Model] or {}
	
	for _, Layer in Model:GetChildren() do
		for _, Child in Layer:GetChildren() do
			local IsRootPart = Child == RootPart
			if IsRootPart then continue end

			local Motor = (Child:IsA("Motor6D") and Child) :: Motor6D
			if not Motor then continue end
			
			local P1Root = Motor.Part0 == RootPart
			local P2Root = Motor.Part1 == RootPart
			
			if P1Root or P2Root then continue end

			local Att1 = Instance.new("Attachment", Motor.Part0)
			local Att2 = Instance.new("Attachment", Motor.Part1)
			
			Att1.CFrame = Motor.C0
			Att2.CFrame = Motor.C1

			local BallMotor = Instance.new("BallSocketConstraint")
			
			BallMotor.Attachment0 = Att1
			BallMotor.Attachment1 = Att2

			BallMotor.Enabled = true
			
			BallMotor.LimitsEnabled = true
			BallMotor.TwistLimitsEnabled = true
			
			BallMotor.Parent = Model

			Motor.Enabled = false
			
			Motor.Part0.CanCollide = true
			Motor.Part1.CanCollide = true

			table.insert(Loaded[Model], Att1)
			table.insert(Loaded[Model], Att2)
			table.insert(Loaded[Model], BallMotor)
		end
	end
end

function Handler.DeRagdoll(Model : Model)
	if not Loaded[Model] then return end
	
	for _, Asset in Loaded[Model] do
		Asset:Destroy()
	end
	
	local RootPart = Model.HumanoidRootPart
	local Humanoid = Model.Humanoid :: Humanoid
	
	Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
	RootPart.CanCollide = true
	
	for _, Layer in Model:GetChildren() do
		for _, Child in Layer:GetChildren() do
			local IsRootPart = Child == RootPart
			if IsRootPart then continue end

			local Motor = (Child:IsA("Motor6D") and Child) :: Motor6D
			if not Motor then continue end
			
			local P1Root = Motor.Part0 == RootPart
			local P2Root = Motor.Part1 == RootPart
			
			if P1Root or P2Root then continue end
			
			Motor.Enabled = true
			
			Motor.Part0.CanCollide = true
			Motor.Part1.CanCollide = true
		end
	end
end

return Handler