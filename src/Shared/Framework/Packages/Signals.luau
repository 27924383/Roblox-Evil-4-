local Functions = {}

local RbxScriptFunctions = {}
local SignalFunctions = {}

local Signals = {}

local RunService = game:GetService("RunService")
local Prefix = "_Functions"

export type Signal = {
	Fire : (self : Signal, Arguments : any) -> nil;
	
	Connect : (self : Signal, Func : (any)) -> RBXScriptConnection;
	ConnectParallel : (self : Signal, Func : (any)) -> nil;
	Once : (self : Signal, Func : (any)) -> nil;
	Wait : (self : Signal) -> nil;
}

function RbxScriptFunctions:Connect(FuncToTrigger)
	table.insert(self.ToTrigger, FuncToTrigger)
	
	return {Disconnect = function()
		table.remove(self.ToTrigger, table.find(self.ToTrigger, FuncToTrigger))
	end,}
end

function RbxScriptFunctions:Wait()
    local ToTriggerFuncs = self.ToTrigger
    local Completed = false

    table.insert(ToTriggerFuncs, function(...)
        Completed = ... or true
    end)

    while not Completed do RunService.Heartbeat:Wait() end

    return Completed
end

function RbxScriptFunctions:Once(FuncToTrigger)
    local ToTriggerFuncs = self.ToTrigger

    local func

    func = function(...)
        FuncToTrigger(...)
        table.remove(ToTriggerFuncs, table.find(ToTriggerFuncs, func))
    end

    table.insert(ToTriggerFuncs, func)
end

function SignalFunctions:Fire(...)
	if not self then 
		print(...)
	end
    for _, v in self.ToTrigger do
        v(...)
    end
end

function Functions:CreateSignal() : Signal
    local Signal = {
        ToTrigger = {};
        Fire = SignalFunctions.Fire;

        Connect = RbxScriptFunctions.Connect;
        ConnectParallel = RbxScriptFunctions.Connect;
        Wait = RbxScriptFunctions.Wait;
        Once = RbxScriptFunctions.Once;
    }

    return Signal
end

return Functions