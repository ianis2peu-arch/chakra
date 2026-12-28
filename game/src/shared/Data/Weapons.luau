-- Chain entries: Damage, Windup (before the hit), Recover (after it), Reach, Width, Pose (a motion clip), and optionally
-- More: seconds from one hit to the next, for moves that cut more than once. Damage is for each hit.
-- Windups follow the hit moments of the clips, so what you see is what the server counts.
return {
	Fists = {
		Name = "Bare Hands", Style = "Fast and close. Every third hit in a chain drains guard.", Price = 0, Lunge = 16,
		Chain = {
			{ Damage = 7, Windup = 0.18, Recover = 0.17, Reach = 6, Width = 6, Pose = "fw_M1_1_Weighty" },
			{ Damage = 7, Windup = 0.18, Recover = 0.17, Reach = 6, Width = 6, Pose = "fw_M1_2_Weighty" },
			{ Damage = 8, Windup = 0.16, Recover = 0.20, Reach = 6, Width = 6, Pose = "fw_M1_4", Guard = 22 },
			{ Damage = 8, Windup = 0.17, Recover = 0.18, Reach = 6, Width = 6, Pose = "fw_M1_1_Weighty" },
			{ Damage = 13, Windup = 0.24, Recover = 0.34, Reach = 7, Width = 7, Pose = "fw_SpinKick", Knock = 42 },
		},
		Heavy = { Damage = 19, Windup = 0.50, Recover = 0.40, Reach = 7, Width = 7, Pose = "fw_ChargedPunch", Guard = 40, Knock = 34 },
	},
	Blade = {
		Name = "Ferryman's Blade", Style = "Even reach and speed. The last cut opens a wound.", Price = 120, Lunge = 14,
		Chain = {
			{ Damage = 10, Windup = 0.21, Recover = 0.20, Reach = 8, Width = 8, Pose = "Slash1" },
			{ Damage = 10, Windup = 0.20, Recover = 0.20, Reach = 8, Width = 8, Pose = "Slash2" },
			{ Damage = 6, Windup = 0.18, More = { 0.21 }, Recover = 0.20, Reach = 8, Width = 8, Pose = "Slash3" },
			{ Damage = 11, Windup = 0.24, Recover = 0.20, Reach = 8, Width = 8, Pose = "Slash4" },
			{ Damage = 17, Windup = 0.42, Recover = 0.32, Reach = 9, Width = 9, Pose = "Slash5", Knock = 38, Status = "Rend", StatusTime = 4 },
		},
		Heavy = { Damage = 25, Windup = 0.52, Recover = 0.40, Reach = 9, Width = 9, Pose = "Heavy1", Guard = 38, Knock = 30 },
	},
	Spear = {
		Name = "Reed Spear", Style = "Longest reach, narrow hits. Keep your distance.", Price = 150, Lunge = 10,
		Chain = {
			{ Damage = 10, Windup = 0.24, Recover = 0.20, Reach = 12, Width = 4, Pose = "Spear1" },
			{ Damage = 10, Windup = 0.24, Recover = 0.21, Reach = 12, Width = 4, Pose = "Spear2" },
			{ Damage = 12, Windup = 0.28, Recover = 0.22, Reach = 11, Width = 11, Pose = "Spear3" },
			{ Damage = 18, Windup = 0.45, Recover = 0.34, Reach = 12, Width = 13, Pose = "Spear5", Knock = 46 },
		},
		Heavy = { Damage = 26, Windup = 0.60, Recover = 0.44, Reach = 14, Width = 4.5, Pose = "SpearH2", Guard = 34, Knock = 26 },
	},
	Katana = {
		Name = "Heron Edge", Style = "The quickest steel. Many light cuts, little guard damage.", Price = 260, Lunge = 18,
		Chain = {
			{ Damage = 8, Windup = 0.21, Recover = 0.16, Reach = 8, Width = 8, Pose = "Katana1", Guard = 5 },
			{ Damage = 7, Windup = 0.13, Recover = 0.18, Reach = 8, Width = 8, Pose = "Katana2", Guard = 5 },
			{ Damage = 8, Windup = 0.17, Recover = 0.16, Reach = 8, Width = 8, Pose = "Katana3", Guard = 5 },
			{ Damage = 5, Windup = 0.18, More = { 0.2 }, Recover = 0.18, Reach = 8, Width = 8, Pose = "Katana5", Guard = 4 },
			{ Damage = 15, Windup = 0.40, Recover = 0.30, Reach = 10, Width = 8, Pose = "Katana7", Knock = 30, Status = "Rend", StatusTime = 3 },
		},
		Heavy = { Damage = 13, Windup = 0.28, More = { 0.44 }, Recover = 0.36, Reach = 10, Width = 9, Pose = "KatanaH2", Guard = 16, Knock = 18 },
	},
	Great = {
		Name = "Gravewarden", Style = "Slow and wide. Breaks guards and moves whole groups.", Price = 320, Lunge = 9,
		Chain = {
			{ Damage = 15, Windup = 0.27, Recover = 0.34, Reach = 10, Width = 12, Pose = "Great2", Guard = 24 },
			{ Damage = 17, Windup = 0.38, Recover = 0.30, Reach = 10, Width = 12, Pose = "Great1", Guard = 26 },
			{ Damage = 28, Windup = 0.62, Recover = 0.46, Reach = 11, Width = 10, Pose = "Great4", Guard = 40, Knock = 52 },
		},
		Heavy = { Damage = 36, Windup = 0.74, Recover = 0.56, Reach = 11, Width = 11, Pose = "GreatH1", Guard = 60, Knock = 44 },
	},
}
