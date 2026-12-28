-- Steps run in order. Kinds: Kill, Boss, Examine, Collect, Reach, Hold, Duel.
-- Marker names point at parts in Workspace.World.Markers, which WorldBuilder makes.
return {
	FirstLight = { Name = "First Light", Kind = "Training", Giver = "Halvane", Tier = 1, Level = 1, Once = true, Text = "Halvane wants to see what the road taught you.",
		Steps = {
			{ Kind = "Reach", Marker = "TrainingYard", Text = "Walk to the training yard" },
			{ Kind = "Kill", Enemy = "Dummy", Count = 8, Text = "Land 8 hits on the straw men" },
			{ Kind = "Reach", Marker = "Wheelstone_Hamlet", Text = "Touch the wheelstone and spend your points" },
		}, Reward = { XP = 120, Marks = 40, Renown = 10 } },
	QuietTheWood = { Name = "Quiet the Wood", Kind = "Elimination", Giver = "Board", Tier = 1, Level = 1, Text = "The Drownwood is crying again. Finish what the mourners could not.",
		Steps = { { Kind = "Kill", Enemy = "Mournling", Count = 6, Marker = "Drownwood", Text = "Lay 6 Mournlings to rest" } }, Reward = { XP = 190, Marks = 70, Renown = 45 } },
	LampOil = { Name = "Lamp Oil", Kind = "Retrieval", Giver = "Board", Tier = 1, Level = 2, Text = "A supply cart never arrived. The oil still will.",
		Steps = {
			{ Kind = "Collect", Set = "OilFlask", Count = 4, Marker = "BrokenCart", Text = "Gather 4 oil flasks near the broken cart" },
			{ Kind = "Reach", Marker = "HamletGate", Text = "Bring the oil back to the hamlet gate" },
		}, Reward = { XP = 200, Marks = 85, Renown = 45 } },
	WhoRangIt = { Name = "Who Rang It?", Kind = "Investigation", Giver = "Board", Tier = 1, Level = 3, Text = "A bell under the lake rang at noon. Nobody owns up. Press J to sense traces.",
		Steps = {
			{ Kind = "Examine", Set = "BellClue", Count = 3, Marker = "LakeShore", Text = "Examine 3 traces along the lake shore" },
			{ Kind = "Kill", Enemy = "LanternWretch", Count = 2, Marker = "LakeShore", Text = "Put out the 2 lights that followed you" },
		}, Reward = { XP = 260, Marks = 90, Renown = 60 } },
	HoldTheStone = { Name = "Hold the Stone", Kind = "Survival", Giver = "Board", Tier = 2, Level = 5, Text = "Something wants the old wheelstone in the wood. Do not let it have it.",
		Steps = { { Kind = "Hold", Marker = "Wheelstone_Wood", Waves = 4, Enemies = { "Mournling", "Mournling", "LanternWretch" }, Text = "Hold the wood's wheelstone for 4 waves" } }, Reward = { XP = 420, Marks = 140, Renown = 80 } },
	EmptyArmour = { Name = "Empty Armour", Kind = "Elimination", Giver = "Board", Tier = 2, Level = 6, Text = "The ruin guards were buried. They have gone back to work.",
		Steps = { { Kind = "Kill", Enemy = "HuskSentinel", Count = 3, Marker = "Ruins", Text = "Stop 3 Husk Sentinels in the ruins" } }, Reward = { XP = 480, Marks = 170, Renown = 90 } },
	TrialThreaded = { Name = "Trial of the Thread", Kind = "Trial", Giver = "Halvane", Tier = 2, Level = 8, Rank = 1, Trial = 2, Text = "Halvane vouches for you, if you are still standing after.",
		Steps = { { Kind = "Duel", Enemy = "Instructor", Marker = "TrainingYard", Text = "Make Instructor Halvane yield" } }, Reward = { XP = 250, Marks = 150, Renown = 0 } },
	DrownedBell = { Name = "The Drowned Bell", Kind = "Boss", Giver = "Board", Tier = 3, Level = 10, Rank = 2, Text = "The bell has a keeper. Bring friends, or bring patience.",
		Steps = {
			{ Kind = "Reach", Marker = "BellGate", Text = "Find the sunken chapel past the ruins" },
			{ Kind = "Boss", Enemy = "Ossuin", Count = 1, Marker = "BellArena", Text = "Silence Ossuin" },
		}, Reward = { XP = 1200, Marks = 400, Renown = 200 } },
}
