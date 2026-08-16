local SoundService = game:GetService("SoundService")

local Handler = {}

local function assert(Boolean, Error_Message)
	if not Boolean then
		error(Error_Message, 1)
	end
end

function Handler.GetSounds(Name : string)
	local Sounds = SoundService:FindFirstChild(Name) or SoundService:WaitForChild(Name, 10)
	
	assert(Sounds, Name .. "is missing!")
	
	return Sounds
end

return Handler
