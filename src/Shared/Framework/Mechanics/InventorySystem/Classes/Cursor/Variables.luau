return {
	Defaults = {
		Category = "Suitcase";
		Position = Vector2.new(1,1);
		TakesInput = false;
	};
	
	MovementBinded = nil;
	
	Keybinds = {
		[Enum.KeyCode.W] = Vector2.new(0,-1);
		[Enum.KeyCode.S] = Vector2.new(0,1);
		
		[Enum.KeyCode.A] = Vector2.new(-1,0);
		[Enum.KeyCode.D] = Vector2.new(1,0)
	}
}