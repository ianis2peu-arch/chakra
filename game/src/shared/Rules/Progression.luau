local Config = require(script.Parent.Parent.Config)
local Ranks = require(script.Parent.Parent.Data.Ranks)

local Progression = {}

function Progression.xpFor(level: number): number -- experience needed to leave this level
	return math.floor(70 * level ^ 1.45 + 50)
end

function Progression.masteryFor(mastery: number): number -- art uses that hit, to leave this mastery
	return 20 + mastery * 15
end

function Progression.levelCap(rank: number): number
	return Ranks[rank].LevelCap
end

function Progression.statCap(rank: number): number
	return Ranks[rank].StatCap
end

function Progression.statPoints(level: number): number
	return Config.Points.Start + (level - 1) * Config.Points.PerLevel
end

-- Adds experience, returns the new level, the rest, and how many levels were gained. Stops at the rank's cap.
function Progression.addXP(level: number, xp: number, gain: number, rank: number): (number, number, number)
	local cap, gained = Progression.levelCap(rank), 0
	xp += gain
	while level < cap and xp >= Progression.xpFor(level) do
		xp -= Progression.xpFor(level)
		level += 1
		gained += 1
	end
	if level >= cap then xp = math.min(xp, Progression.xpFor(level) - 1) end
	return level, xp, gained
end

return Progression
