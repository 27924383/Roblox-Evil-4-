local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")

while StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.All) do
	UserInputService.MouseIconEnabled = false
	
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
	
	task.wait()
end