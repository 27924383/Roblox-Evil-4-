local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Framework = ReplicatedStorage.Framework
local Packages = Framework.Packages

local SoundHandler = require(Packages.SoundHandler)
local Variables = require(script.Parent.Variables).Events

local Sounds = SoundHandler.GetSounds("Inventory")

local function ClonedPlay(Sound : Sound)
	local ClonedSound = Sound:Clone()
	ClonedSound.PlayOnRemove = true
	ClonedSound.Parent = Sound.Parent
	
	ClonedSound:Destroy()
end

Variables.Enabled:Connect(function(Boolean)
	local DesiredSound = (Boolean and Sounds.Open) or Sounds.Close
	
	DesiredSound:Play()
end)

Variables.Interacted:Connect(function(Interacting)
	if not Interacting then return end
	
	ClonedPlay(Sounds.Interact)
end)

Variables.InteractionCursorMoved:Connect(function()
	ClonedPlay(Sounds.InteractionCursorMove)	
end)

Variables.MovementBinded:Connect(function(Enabled)
	if Enabled then
		ClonedPlay(Sounds.EnterMoveMode)
	else
		ClonedPlay(Sounds.LeaveMoveMode)
	end
end)

Variables.ItemEquipped:Connect(function(Weapon)
	if not Weapon then return end
	ClonedPlay(Sounds["Equip/Use"])
end)

Variables.ItemDestroyed:Connect(function()
	ClonedPlay(Sounds.DeleteItem)
end)

Variables.ItemRotated:Connect(function(...)
	ClonedPlay(Sounds.RotateItem)
end)

Variables.CursorMoved:Connect(function(SnappedToOtherWeapon : boolean)
	ClonedPlay(Sounds.CursorMove)
end)