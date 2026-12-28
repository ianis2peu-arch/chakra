-- Chain entries: Damage, Windup (before the hit), Recover (after it), Reach, Width, Pose.
return {
	Fists = {
		Name = "Bare Hands", Style = "Fast and close. Every third hit in a chain drains guard.", Price = 0,
		Chain = {
			{ Damage = 7, Windup = 0.13, Recover = 0.20, Reach = 6, Width = 6, Pose = "JabR" },
			{ Damage = 7, Windup = 0.13, Recover = 0.20, Reach = 6, Width = 6, Pose = "JabL" },
			{ Damage = 8, Windup = 0.15, Recover = 0.22, Reach = 6, Width = 6, Pose = "Elbow", Guard = 22 },
			{ Damage = 8, Windup = 0.14, Recover = 0.21, Reach = 6, Width = 6, Pose = "JabL" },
			{ Damage = 13, Windup = 0.20, Recover = 0.34, Reach = 7, Width = 7, Pose = "Kick", Knock = 42 },
		},
		Heavy = { Damage = 19, Windup = 0.46, Recover = 0.42, Reach = 7, Width = 7, Pose = "HeavyPunch", Guard = 40, Knock = 34 },
	},
	Blade = {
		Name = "Ferryman's Blade", Style = "Even reach and speed. The last cut opens a wound.", Price = 120,
		Chain = {
			{ Damage = 10, Windup = 0.17, Recover = 0.25, Reach = 8, Width = 8, Pose = "SlashR" },
			{ Damage = 10, Windup = 0.17, Recover = 0.25, Reach = 8, Width = 8, Pose = "SlashL" },
			{ Damage = 11, Windup = 0.18, Recover = 0.26, Reach = 8, Width = 8, Pose = "SlashR" },
			{ Damage = 16, Windup = 0.24, Recover = 0.38, Reach = 9, Width = 9, Pose = "Overhead", Knock = 38, Status = "Rend", StatusTime = 4 },
		},
		Heavy = { Damage = 25, Windup = 0.52, Recover = 0.46, Reach = 9, Width = 9, Pose = "Overhead", Guard = 38, Knock = 30 },
	},
	Spear = {
		Name = "Reed Spear", Style = "Longest reach, narrow hits. Keep your distance.", Price = 150,
		Chain = {
			{ Damage = 10, Windup = 0.20, Recover = 0.28, Reach = 12, Width = 4, Pose = "Thrust" },
			{ Damage = 10, Windup = 0.20, Recover = 0.28, Reach = 12, Width = 4, Pose = "Thrust" },
			{ Damage = 17, Windup = 0.27, Recover = 0.40, Reach = 11, Width = 13, Pose = "SlashR", Knock = 46 },
		},
		Heavy = { Damage = 26, Windup = 0.58, Recover = 0.50, Reach = 14, Width = 4.5, Pose = "Thrust", Guard = 34, Knock = 26 },
	},
}
