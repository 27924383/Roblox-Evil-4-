local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Framework = ReplicatedStorage.Framework
local Packages = Framework.Packages

local Signals = require(Packages.Signals)

return {
	Categories = {};
	
	Events = {
		ItemAdded = Signals:CreateSignal();
		ItemEquipped = Signals:CreateSignal();
		ItemDestroyed = Signals:CreateSignal();
		ItemRotated = Signals:CreateSignal();
		
		MovementBinded = Signals:CreateSignal();
		CursorMoved = Signals:CreateSignal();
		
		Interacted = Signals:CreateSignal();
		InteractionCursorMoved = Signals:CreateSignal();
		
		Enabled = Signals:CreateSignal();
	};
	
	SlotColors = {
		Selection = Color3.fromRGB(163, 166, 3);
		Default = Color3.fromRGB(72, 72, 72);
	};
}