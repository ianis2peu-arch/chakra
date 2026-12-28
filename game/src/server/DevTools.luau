-- Studio only. From the command bar, on the server side of a playtest:
--   game.ServerStorage.Dev:Invoke("Set", player, { Level = 8, Renown = 300, StatPoints = 50 })
--   game.ServerStorage.Dev:Invoke("Go", player, "BellArena")     -- any name in Workspace.World.Markers
local PlayerService = require(script.Parent.PlayerService)

return function(world)
	local dev = Instance.new("BindableFunction")
	dev.Name = "Dev"
	dev.OnInvoke = function(what: string, player: Player, arg)
		if what == "Set" then
			local char = PlayerService.character(player)
			for key, value in arg do char[key] = value end
			PlayerService.reward(player, {}, true)
		elseif what == "Go" then
			PlayerService.moveTo(player, world.Markers[arg].Position + Vector3.new(0, 4, 12))
		end
	end
	dev.Parent = game:GetService("ServerStorage")
end
