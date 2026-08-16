local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Module : Module = {} :: Module
local TweenFunctions = {
    Ended = {};
    Started = {};
    Paused = {};
    Looped = {};
}
TweenFunctions.__index = TweenFunctions

local InAction = {}

local Framework = ReplicatedStorage.Framework
local Packages = Framework.Packages

local CustomRbxSignals = require(Packages.Signals)

local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

type Module = {
    Play : (self : CustomTween) -> nil;
    Stop : (self : CustomTween) -> nil;
    Pause : (self : CustomTween) -> nil;
    Reset : (self : CustomTween) -> nil;   
    GetTimePassed : (self : CustomTween) -> number;
}

export type CustomTween = {
    Instance : Instance;
    TweenInfo : TweenInfo;
    Properties : {};
    OriginalProperties : {};

    Paused : boolean;
    Completed : boolean;
    Reversed : boolean;
    LoopsLeft : number;

    IsBulkTween : boolean;
    IsVariable : boolean;
    IsPlaying : boolean;

    OnStart : RBXScriptSignal;
    OnPause : RBXScriptSignal;
    OnEnd : RBXScriptSignal;
    OnLoop : RBXScriptSignal;

    Play : (self : CustomTween) -> nil;
    Stop : (self : CustomTween) -> nil;
    Pause : (self : CustomTween) -> nil;
    Reset : (self : CustomTween) -> nil;   
    GetTimePassed : (self : CustomTween) -> number;
}

local function Lerp(First, Second, Alpha)
    return First + (Second - First) * Alpha
end

function TweenFunctions:Play()
    local DelayTime = self.TweenInfo.DelayTime

    if not self.Completed and not self.IsPlaying then
        self.IsPlaying = true
        self.Paused = false

        if DelayTime and self.Alpha == 0 then
            task.delay(DelayTime, function()
                table.insert(InAction, self)

                self.OnStart:Fire()
            end)

            return
        end

        self.OnStart:Fire()
        table.insert(InAction, self)
    end
end

function TweenFunctions:Stop(TweenState)
    self.Completed = true
    self.IsPlaying = false

    self.OnEnd:Fire(TweenState or Enum.TweenStatus.Canceled)
end

function TweenFunctions:Pause()
    self.IsPlaying = false
    self.Paused = true
    self.OnPause:Fire()
end

function TweenFunctions:Reset()
    local PropertiesTable = self.OriginalProperties
    local IsReversed = self.Reversed

    if IsReversed then
        PropertiesTable = self.Properties
    end

    local CFrames = {}
    local Parts = {}

    for PropertyName, PropertyValue in PropertiesTable do

        if PropertyName == "CFrame" then
            table.insert(CFrames, PropertyValue)
            table.insert(Parts,  self.Instance)
            continue
        end

        self.Instance[PropertyName] = PropertyValue
    end

    if #Parts > 0 then
        workspace:BulkMoveTo(Parts,CFrames)
    end

    self.TimePassed = 0
    self.Alpha = (not IsReversed and 0) or 1
    self.Completed = false
end

function TweenFunctions:GetTimePassed()
    return self.TimePassed or 0
end

function Module:CreateTween(Instance : Instance, Tween_Info : TweenInfo, Properties : {}, IsVariable : (any) -> nil) : CustomTween  
    local Tween = {
        Instance = Instance;
        TweenInfo = Tween_Info or TweenInfo.new();

        Properties = Properties;      
        OriginalProperties = {};

        LoopsLeft = Tween_Info.RepeatCount;
        TimePassed = 0;
        Alpha = 0;

        IsVariable = IsVariable;
    }

    Tween.OnEnd = CustomRbxSignals:CreateSignal(Tween, "OnEnd")
    Tween.OnPause = CustomRbxSignals:CreateSignal(Tween, "OnPause")
    Tween.OnStart = CustomRbxSignals:CreateSignal(Tween, "OnStart")
    Tween.OnLoop = CustomRbxSignals:CreateSignal(Tween, "OnLoop")

    setmetatable(Tween, TweenFunctions)

    return Tween
end

function Module:CreateVariableTween(Variable : any, Tween_Info : TweenInfo, Value : any, ToConnectFunction)
    return Module.CreateTween(Module, {Value = Variable}, Tween_Info, {Value = Value}, ToConnectFunction)
end

function Module:BulkTween(Instances : {}, Tween_Info : TweenInfo, Properties : {})
    local Tween =  Module.CreateTween(Module, Instances, Tween_Info, Properties)
    Tween.IsBulkTween = true

    return Tween
end

local DesiredConnection

if RunService:IsClient() then
    DesiredConnection = RunService.RenderStepped
else
    DesiredConnection = RunService.Heartbeat
end

DesiredConnection:Connect(function(DeltaTime)
    local InstancesAffected = {}

    for Index, Tween : CustomTween in ipairs(InAction) do
        if Tween.Paused then continue end

        local Tween_Info = Tween.TweenInfo

        local Instance = Tween.Instance

        if Tween.Completed then 
            table.remove(InAction, Index)
            InstancesAffected[Instance] = nil
            continue 
        end

        local EasingStyle = Tween_Info.EasingStyle
        local EasingDirection = Tween_Info.EasingDirection
        local Reverses = Tween_Info.Reverses

        local IsReversed = Tween.Reversed
        local IsVariable = Tween.IsVariable
        local IsBulkTween = Tween.IsBulkTween

        local OriginalProperties = Tween.OriginalProperties

        local Alpha = (DeltaTime / Tween_Info.Time) * (not IsReversed and 1 or -1)

        Tween.Alpha = math.clamp(Alpha + Tween.Alpha, 0 , 1)
        Tween.TimePassed = Tween.TimePassed + DeltaTime

        local TweenAlpha = TweenService:GetValue(Tween.Alpha, EasingStyle, EasingDirection)

        if not IsVariable then
            local OldTween = InstancesAffected[Instance]

            if OldTween and OldTween ~= Tween then
                OldTween:Stop()
            end

            InstancesAffected[Instance] = Tween
        end

        if IsBulkTween then
            for _, Instance in ipairs(Instance) do
                for PropertyName, PropertyValue in pairs(Tween.Properties) do
                    if not OriginalProperties[PropertyName] then
                        OriginalProperties[PropertyName] = Instance[PropertyName]
                    end

                    if not IsVariable then
                        Instance[PropertyName] = OriginalProperties[PropertyName]:Lerp(PropertyValue, TweenAlpha)
                    else
                        Instance[PropertyName] = Lerp(OriginalProperties[PropertyName],PropertyValue, TweenAlpha)
                    end
                end
            end
        else
            for PropertyName, PropertyValue in pairs(Tween.Properties) do
                if not OriginalProperties[PropertyName] then
                    OriginalProperties[PropertyName] = Instance[PropertyName]
                end

                if not IsVariable then
                    Instance[PropertyName] = OriginalProperties[PropertyName]:Lerp(PropertyValue, TweenAlpha)
                else
                    Instance[PropertyName] = Lerp(OriginalProperties[PropertyName],PropertyValue, TweenAlpha)
                end
            end 
        end

        if IsVariable then
            IsVariable(Instance["Value"])
        end

        if Tween:GetTimePassed() >= Tween_Info.Time then
            local NeededAmount = 0

            if Reverses then
                NeededAmount = -1
                Tween.Reversed = not Tween.Reversed
                Tween:Reset()
            end

            if Tween.LoopsLeft > NeededAmount then
                Tween.LoopsLeft -= 1
                Tween:Reset()

                Tween.OnLoop:Fire()
                continue
            end

            if (not Reverses) or (Reverses and IsReversed) then
                Tween:Stop(Enum.TweenStatus.Completed)
            end
        end   
    end
end)

return Module