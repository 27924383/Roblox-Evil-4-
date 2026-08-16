local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContentProvider = game:GetService("ContentProvider")

local Sounds = SoundService
local Assets = ReplicatedStorage

--script.Parent.Enabled = true

local function Load(Folder)
	local Content = Folder:GetDescendants()

	ContentProvider:PreloadAsync(Content)
end

Load(Sounds)
Load(Assets)
Load(workspace:WaitForChild("Interactables"))

warn("LOADED!")

script.Parent:Destroy()