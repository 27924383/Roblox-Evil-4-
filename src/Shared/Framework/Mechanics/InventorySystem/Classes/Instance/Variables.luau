return {
	Colors = {
		Selection = Color3.fromRGB(163, 166, 3); -- Hovering
		Default = Color3.fromRGB(72, 72, 72);
		
		SelectionInterfaceOn = Color3.fromRGB(255, 215, 0);
		SelectionInterfaceOff = Color3.fromRGB(250, 250, 250)
	};
	
	Defaults = {
		Category = "Suitcase";
		
		Position = Vector2.new(1,1);
		Size = Vector2.new(1,1);
		
		Amount = 1;
		
		CollisionSlots = {};
		LoadedStats = {};
		Collides = true;
	};

	Index = {
		Default = 6; -- Item Index
		Moving = 14;
		
		Selected = 10; -- hovering
		Selection = 14; -- menu that pops up smh
	}
}