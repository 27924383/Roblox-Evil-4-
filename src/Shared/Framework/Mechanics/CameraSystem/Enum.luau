type CameraType = {
	Offset : {X : number, Y : number, Z : number};
	MaxAngles : {Up : number, Down : number, Left : number, Right : number};
	
	FieldOfView : number;
	Sensibility : number;
	BodyRotation : boolean
}

local CustomEnums = {
	_CameraInfo = {
		["Sensibility"] = {X = 0.2, Y = 0.18};
		["Axis"] = {Pitch = 0, Yaw = 0, Subject = nil};

		["Subject"] = nil;
		["LinkSubject"] = nil;
		
		["CutsceneMode"] = 0;
	};

	_BodyForces = {
		Yaw = 0
	};

	_CameraTypes = {
		["Current"] = {} :: CameraType;

		["Standard"] = {
			Offset = {X = 2.2, Y = 2, Z = 3.5};
			MaxAngles = {Up = 10, Down = 10, Left = 2, Right = 15};

			FieldOfView = 70;
			Sensibility = 0.5;
			BodyRotation = false;

		};
		
		["Jumping"] = {
			Offset = {X = 0, Y = 0, Z = 0};
			MaxAngles = {Up = 10, Down = 10, Left = 2, Right = 15};

			FieldOfView = 65;
			Sensibility = 0.5;
			BodyRotation = false;

		};

		["Aiming"] = {
			Offset = {X = 3, Y = 1.7, Z = 2.3};
			MaxAngles = {Up = 70, Down = 60, Left = 0, Right = 0};

			FieldOfView = 55;
			Sensibility = 1;    
			BodyRotation = true;

		};

		["Knife"] = {
			Offset = {X = 3, Y = 1.5, Z = 2.6};
			MaxAngles = {Up = 70, Down = 60, Left = 0, Right = 0};

			FieldOfView = 60;
			Sensibility = 1;
			BodyRotation = true;

		};

	};

	_CameraModes = {
		Disabled = 0;
		DisabledWithoutUpdates = 1;    
		Enabled = 2;
	};

	_CutsceneModes = {
		Disabled = 0;
		FullyEnabled = 1;
		SmoothingOnly = 2;
	};
}

setmetatable(CustomEnums, {__index = Enum})

return CustomEnums