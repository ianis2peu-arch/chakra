-- Can this character take this mission now? The menu greys out with the same rules the server enforces.
local Shared = script.Parent.Parent
local Missions = require(Shared.Data.Missions)
local Ranks = require(Shared.Data.Ranks)

return function(char, id: string): (boolean, string?)
	local mission = Missions[id]
	if not mission then return false, "Unknown contract" end
	if mission.Once and (char.Done[id] or 0) > 0 then return false, "Done" end
	if char.Level < mission.Level then return false, "Needs level " .. mission.Level end
	if mission.Trial then
		if char.Rank ~= mission.Trial - 1 then return false, "Done" end
		local need = Ranks[mission.Trial].Renown
		if char.Renown < need then return false, "Needs " .. need .. " renown" end
	elseif char.Rank < (mission.Rank or 1) then
		return false, "Needs rank " .. Ranks[mission.Rank].Name
	end
	return true
end
