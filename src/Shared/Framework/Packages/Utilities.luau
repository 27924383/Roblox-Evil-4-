local UserInputService = game:GetService("UserInputService")

local Functions = {
	KeyPressed = {};
	KeyDown = {};
	
	InputTypeUsed = {};
	InputTypeDown = {}
}

local StoredEvents = {}

function Functions.KeyPressed:Connect(Keycode : Enum.KeyCode, Function : (InputObject : InputObject) -> nil)
	if StoredEvents[Keycode] then
		table.insert(StoredEvents[Keycode], Function)
	else
		StoredEvents[Keycode] = {Function}
	end
end

function Functions.KeyDown:Connect(Keycode : Enum.KeyCode, Function : () -> nil)
	local OldFunction = Function
	
	local function Destroy()
		local Events = StoredEvents[Keycode]
		if not Events then return end

		local Index = table.find(Events, Function)
		if not Index then return end

		table.remove(Events, Index)
	end

	Function = function(InputObject)
		local Valid = InputObject.UserInputState == Enum.UserInputState.Begin
		if not Valid then return end

		OldFunction()
	end
	
	Functions.KeyPressed:Connect(Keycode, Function)

	return {Destroy = Destroy}
end

function Functions.KeyDown:Once(Keycode : Enum.KeyCode, Function : () -> nil)
	local OldFunction = Function
	
	local function Destroy()
		local Events = StoredEvents[Keycode]
		if not Events then return end
		
		local Index = table.find(Events, Function)
		if not Index then return end

		table.remove(Events, Index)
	end
	
	Function = function(InputObject)
		local Valid = InputObject.UserInputState == Enum.UserInputState.Begin
		if not Valid then return end

		OldFunction()
		Destroy()
	end
	
	Functions.KeyPressed:Connect(Keycode, Function)
	
	return {Destroy = Destroy}
end

function Functions.InputTypeUsed:Connect(UserInputType : Enum.UserInputType, Function : (InputObject : InputObject) -> nil)
	if StoredEvents[UserInputType] then
		table.insert(StoredEvents[UserInputType], Function)
	else
		StoredEvents[UserInputType] = {Function}
	end
end

function Functions.InputTypeDown:Connect(UserInputType : Enum.UserInputType, Function : () -> nil)
	Functions.InputTypeUsed:Connect(UserInputType, function(InputObject)
		local Valid = InputObject.UserInputState == Enum.UserInputState.Begin

		if not Valid then return end

		Function()
	end)
end

local function InputFunction(...)
	local Info = {...}

	local Input = Info[1]
	local Processed = Info[2]

	if Processed then return end

	local KeycodeOnStoredEvents = StoredEvents[Input.KeyCode]

	local UserInputTypeOnStoredEvents = StoredEvents[Input.UserInputType]

	local OnStoredEvents = KeycodeOnStoredEvents or UserInputTypeOnStoredEvents

	if OnStoredEvents then
		for _, Function in OnStoredEvents do
			task.spawn(Function, ...)
		end
	end
end

UserInputService.InputBegan:Connect(InputFunction)
UserInputService.InputEnded:Connect(InputFunction)

return Functions