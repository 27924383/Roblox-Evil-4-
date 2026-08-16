local Players = game:GetService("Players")
local WhitelistedPlayers = require(script.WhitelistedPlayers)

Players.PlayerAdded:Connect(function(Player)
	if not table.find(WhitelistedPlayers, Player.UserId) then
		Player:Kick("User not on whitelist :)")
	end
end)