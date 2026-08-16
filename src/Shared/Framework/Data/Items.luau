return {
	["Ammo"] = {
		["Handgun Ammo"] = {
			Name = "Handgun Ammo";
			
			Size = Vector2.new(2,1);
			StackSize = 20;
			
			Description = "just good ol' 9mm ammo.";
			TakeText = "Take the Handgun Ammo({Amount})?";

			AuraColor = Color3.new(1, 0, 0);
			AuraSize = Vector3.new(2.5, 2, 2)
		};
	};

	["Healing"] = {
		["Green Herb"] = {
			Name = "Green Herb";
			
			Size = Vector2.new(1,2);
			Healing = 40;
			Description = "Heals part of your health.";
		};
		
		["Yellow Herb"] = {
			Name = "Yellow Herb";

			Size = Vector2.new(1,2);
			Description = "Can be mixed with green and red herbs.";
		};
		
		["Red Herb"] = {
			Name = "Red Herb";

			Size = Vector2.new(1,2);
			Description = "Can be mixed with green and yellow herbs.";
		};
		
		["First Aid"] = {
			Name = "First Aid";
			
			Size = Vector2.new(1,2);
			Healing = math.huge;
			
			Description = "Fully heals you.";
		}
	};

	["Weapons"] = {
		["Handgun"] = {
			Name = "Handgun";
			
			Size = Vector2.new(3,2);
			Description = "A standard 9mm handgun.";
			
			["Stats"] = {
				{
					["Capacity"] = 10;
					["Firepower"] = 1;
					["Firing Speed"] = 0.47;
					["Reload Speed"] = 1.73
				};

				{
					["Prices"] = {
						["Capacity"] = 4000;
						["Firepower"] = 7000;
						["Firing Speed"] = 5000;
						["Reload Speed"] = 4000;
					};

					["Capacity"] = 13;
					["Firepower"] = 1.2;
					["Firing Speed"] = 0.4;
					["Reload Speed"] = 1.47
				};

				{
					["Prices"] = {
						["Capacity"] = 6000;
						["Firepower"] = 10000;
						["Firing Speed"] = 12000;
						["Reload Speed"] = 10000;
					};

					["Capacity"] = 16;
					["Firepower"] = 1.4;
					["Firing Speed"] = 0.33;
					["Reload Speed"] = 0.87
				};

				{
					["Prices"] = {
						["Capacity"] = 8000;
						["Firepower"] = 15000;
					};

					["Capacity"] = 19;
					["Firepower"] = 1.6;
				};

				{
					["Prices"] = {
						["Capacity"] = 10000;
						["Firepower"] = 18000;
					};

					["Capacity"] = 22;
					["Firepower"] = 1.8;
				};

				{
					["Prices"] = {
						["Capacity"] = 12000;
						["Firepower"] = 20000;
					};

					["Capacity"] = 25;
					["Firepower"] = 2;
				};
			};

			["Specials"] = {};
			["AmmoType"] = "Handgun Ammo";
			
			["CriticalChance"] = 10;
			["Price"] = 20000;

			AuraColor = Color3.new(1, 1, 0);		
			AuraSize = Vector3.new(2.5, 2, 2)
		};
		
		["Skull"] = {
			Name = "Skull";
			
			Size = Vector2.new(2,2);
			Description = "Real.";
			StackSize = 69;

			AuraColor = Color3.new(1, 0, 1);
			AuraSize = Vector3.new(2.5, 2, 2)
		};
	};

	["Permanent Weapons"] = {
		["Knife"] = {
			Name = "Knife";

			Firepower = 1.3;
			FiringSpeed = 0.85;
			AttackPeriod = Vector2.new(0.1, 0.85)
		}
	};

	["Pesetas"] = {
		["Small Treasure"] = {
			Name = "Small Treasure";
			
			Description = "";
			
			TakeText = "You got {Amount} <font size='1'> PTAS. </font>";
			TakeForced = true;
			
			AuraColor = Color3.new(1, 1, 0);		
			AuraSize = Vector3.new(2.5, 2, 2)
		}
	}
}