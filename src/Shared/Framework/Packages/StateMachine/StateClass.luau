local StateFuncs = {}
local Types = require(script.Parent:WaitForChild("Types"))

type State = Types.State

function StateFuncs:AddRequirement(Requirement : any)
    local self = self :: State
    
    table.insert(self.Enable_Requirements, Requirement)
end

function StateFuncs:IsAllowedToEnable()
	local self = self :: State
	
	for _, Func in self.Enable_Requirements do
		if not Func() then return end
	end
	
	return true
end

function StateFuncs:Enable(Boolean : boolean)
    local self = self :: State
    
    self.Enabled = Boolean
end

function StateFuncs:ForceEnable(Boolean : boolean)
	local self = self :: State

	self.ForceEnabled = Boolean
end

return StateFuncs
