local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Framework = ReplicatedStorage.Framework
local Packages = Framework.Packages

local CustomRbxSignals = require(Packages.Signals)
local JBStateMachine = require(Packages.StateMachine)

export type Stats = {
	Health : number;
	Strength : number;
	WalkSpeed : number;
	RunSpeed : number;
	
	UsesProjectiles : boolean;
}

export type Ganado = {
	Stats : Stats;
	
	Agroed : boolean;
	Frozen : boolean;
	Moving : boolean;
	
	Target : Player;
	
	Model : Model;
	
	Position : Vector3;
	Path : Path;
	
	Animations : {};
	
	TargetIsInSight : (self : Ganado) -> boolean;
	CheckForPlayers : (self : Ganado) -> Player;
	Activate : (self : Ganado) -> nil;
	SetModelUp : (self : Ganado, Position : CFrame) -> Model;
	TakeDamage : (self : Ganado, Amount : number, BodyPart : BasePart) -> nil;
	MoveTowardsTarget : (self : Ganado) -> nil;
	
	KickPrompt : ProximityPrompt;
	
	StunnedState : JBStateMachine.State;
	AttackingState : JBStateMachine.State;
	RunningState : JBStateMachine.State;
	WalkingState : JBStateMachine.State;
	IdleState : JBStateMachine.State;

	OnAgro : CustomRbxSignals.Signal;
	OnAttack : CustomRbxSignals.Signal;
	OnBeingHit : CustomRbxSignals.Signal;
	OnDeath : CustomRbxSignals.Signal;
}

return {}
