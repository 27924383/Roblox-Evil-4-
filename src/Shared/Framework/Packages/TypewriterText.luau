local RunService = game:GetService("RunService")
local Module = {}

local PausingSymbols = {
	["."] = 0.5;
	[","] = 0.2;
	["?"] = 0.2;
}

function Module.Typewrite(Text, Function) : ()
	local TimePassed = 0
	local Index = 1
	
	local LettersPerSecond = 10

	local LastText = ""
	
	while Index < #Text do
		local DesiredLetter = string.sub(Text, Index, Index)
		
		local IsSkip = DesiredLetter == " "
		local IsPause = PausingSymbols[DesiredLetter]
		
		if IsSkip then Index += 1 end

		if IsPause then 
			task.wait(IsPause)
		else
			if not IsSkip then
				task.wait(1 / LettersPerSecond)
			end
		end
		
		Index += 1

		local NewText = string.sub(Text, 1, Index)
		local Broken = Function(NewText)

		if Broken then break end

		LastText = NewText
	end
end

return Module
