local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Framework = ReplicatedStorage.Framework
local Packages = Framework.Packages

local StateMachine = require(Packages.StateMachine)

return {
	OnCooldown = StateMachine:New("PlayerSeparate", "OnCooldown", 0, false);
	OnInventory = StateMachine:New("Player", "Inventory", 0, false);

	OnAction = StateMachine:New("Player", "Action", 2, false);
	OnCutscene = StateMachine:New("Player", "Cutscene", 3, false);
	Bear_Trapped = StateMachine:New("Player", "Bear_Trapped", 2, false);

	Taking = StateMachine:New("Player", "Taking", 0, false);

	Idle = StateMachine:New("Player", "Idle", 0, true);
	Walking = StateMachine:New("Player", "Walking", 1, true);
	Sprinting = StateMachine:New("Player", "Sprinting", 2, true);

	Aiming = StateMachine:New("Player", "Aiming", 3, true);
	Reloading = StateMachine:New("Player", "Reloading", 4, true);
	Knife = StateMachine:New("Player", "Knife", 5, true)
}