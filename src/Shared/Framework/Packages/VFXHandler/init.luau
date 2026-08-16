local Effects = require(script.Effects)

local Handler = {}

function Handler:PlayEffect(Name : string, ... : "Arguments")
	local EffectFunc = Effects:GetEffect(Name)
	if not EffectFunc then return end
	
	EffectFunc(...)
end

return Handler