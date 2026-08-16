export type _EnemyTypes = {
	number
}

export type _CustomEnemyTypes = {
	number
}

local CustomEnums = {
	_EnemyTypes = {
		AxeGanado = 1;
		ForkGanado = 2;
		KnifeGanado = 3;
		
		ForkGanadoStart = 4;
	};
}

setmetatable(CustomEnums, {__index = Enum})

return CustomEnums