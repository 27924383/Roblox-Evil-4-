local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Framework = ReplicatedStorage.Framework
local Packages = Framework.Packages

local Types = require(script.Types)
local StateClass = require(script.StateClass)
local CustomRbxSignals = require(Packages.Signals)

local States = {}
local CreatedStates = {}

export type State = Types.State

local IsClient = RunService:IsClient()

local function ListenToStates(Object)
	coroutine.wrap(function()
		while true do
			local StateList = CreatedStates[Object]

			local ChosenState
			local BiggestPriority = 0

			for _, State : State in StateList do
				local Forced = State.ForceEnabled

				if not Forced then
					if not State.Enabled then continue end
					if not State.Auto_Enables then continue end
				end

				if Forced or State:IsAllowedToEnable() then

					if ChosenState then
						local ChosenIsForced = ChosenState.ForceEnabled
						local LessImportant = (State.Priority < ChosenState.Priority)

						if LessImportant and not Forced then continue end
						
						if ChosenIsForced then
							if Forced then
								if LessImportant then continue end
							else
								continue
							end
						end
					end
					
					ChosenState = State
					BiggestPriority = State.Priority
				end	
			end

			States:EnableState(Object, ChosenState, RunService.RenderStepped:Wait())
		end
	end)()
end

function States:New(Object, State_Name, Priority, Auto_Enables) : State
	local State = {
		Object = Object;
		Name = State_Name;
		Priority = Priority;

		Auto_Enables = Auto_Enables;
		Active = false;
		Enable_Requirements = {};
	}

	State.OnActivation = CustomRbxSignals:CreateSignal()
	State.OnDeactivation = CustomRbxSignals:CreateSignal()
	State.WhileEnabled = CustomRbxSignals:CreateSignal()

	State.PreActivation = CustomRbxSignals:CreateSignal()
	State.PreDeactivation = CustomRbxSignals:CreateSignal()
	State.OnTrigger = CustomRbxSignals:CreateSignal()

	local New = false

	if not CreatedStates[Object] then
		New = true
		CreatedStates[Object] = {
			["CurrentState"] = nil;
		}

	end

	setmetatable(State, {__index = StateClass})
	table.insert(CreatedStates[Object], State)

	State.OnActivation:Connect(function(...)
		State.Active = true

		State.OnTrigger:Fire(true, ...)
	end)

	State.OnDeactivation:Connect(function(...)
		State.Active = false

		State.OnTrigger:Fire(false, ...)
	end)

	if New then
		ListenToStates(Object)
	end

	return State
end

function States:GetActiveStateFor(Object : Instance): State
	if CreatedStates[Object] then
		return CreatedStates[Object].CurrentState
	end
end

function States:EnableState(Object : Instance, State : State)
	local StateObject = CreatedStates[Object]
	if not StateObject then return end

	local OldState = StateObject.CurrentState :: State

	if OldState == State then 
		if State then
			State.WhileEnabled:Fire()
		end

		return 
	end

	if State then
		State.PreActivation:Fire(OldState)
	end

	if OldState then
		OldState.PreDeactivation:Fire(State)
		OldState.OnDeactivation:Fire(State)
	end

	if State then
		State.OnActivation:Fire(OldState)
	end

	StateObject.CurrentState = State
end

function States:GetState(Object : Instance, StateName : string, Yields : boolean) : State
	local ToReturn = nil

	while not ToReturn do
		for _, State : State in pairs(CreatedStates[Object] or {}) do
			if State.Name == StateName then ToReturn = State end
		end

		if ToReturn or not Yields then
			return ToReturn
		end

		RunService.Heartbeat:Wait()
	end
end

return States