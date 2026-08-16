local CustomEnums = {
	StatPositions = {
		Equipped = UDim2.fromScale(0, 0);
		Ammo = UDim2.fromScale(0.7, 0);
		Amount = UDim2.fromScale(0.7, 0.7);
	}
}

setmetatable(CustomEnums, {__index = Enum})

return CustomEnums