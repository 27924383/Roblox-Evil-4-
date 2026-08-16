export type State = {
    Object : Instance;
    Name : string;
    Priority : number;
    Auto_Enables : boolean;
    Enable_Requirements : {any};
    
	Enabled : boolean;
	Active : boolean;
	ForceEnabled : boolean;
	
	PreActivation : RBXScriptSignal;
	PreDeactivation : RBXScriptSignal;
	
	OnActivation : RBXScriptSignal;
	OnTrigger : RBXScriptSignal;
	
	WhileEnabled : RBXScriptSignal;
    OnDeactivation : RBXScriptSignal;
    
    AddRequirement : (self, Requirement : () -> true) -> nil;
	Enable : (self, Boolean : boolean) -> nil;
	ForceEnable : (self, Boolean : boolean) -> nil;
	IsAllowedToEnable : (self) -> boolean;
}

export type self = State

return {}