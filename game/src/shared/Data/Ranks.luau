-- Six ranks. Each raises the level cap and the most one stat can hold.
-- `Open = false` ranks are designed (see GDD section 6) but their trials are later milestones.
return {
	{ Name = "Kindled", LevelCap = 10, StatCap = 30, Renown = 0, Unlocks = "Basic arts, hamlet contracts, the Drownwood" },
	{ Name = "Threaded", LevelCap = 20, StatCap = 55, Renown = 300, TrialLevel = 8, Trial = "TrialThreaded", Open = true, Unlocks = "Ultimate arts, tier II contracts, the Drowned Bell" },
	{ Name = "Sworn", LevelCap = 30, StatCap = 80, Renown = 1200, TrialLevel = 20, Unlocks = "Settlement oath, second discipline, vows" },
	{ Name = "Bound", LevelCap = 40, StatCap = 105, Renown = 3500, TrialLevel = 30, Unlocks = "Awakening deeds, faction war" },
	{ Name = "Ascendant", LevelCap = 50, StatCap = 130, Renown = 8000, TrialLevel = 40, Unlocks = "Fusion disciplines, forbidden arts" },
	{ Name = "Wheelborn", LevelCap = 60, StatCap = 150, Renown = 16000, TrialLevel = 50, Unlocks = "The Axle, world bosses at full strength" },
}
