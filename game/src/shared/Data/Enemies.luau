-- Attacks use the same art schema and the same server code as players. Windup is the warning the player gets.
return {
	Dummy = { -- never dies, never moves on its own: practice
		Name = "Straw Man", Text = "Forgives everything.", Level = 1, Health = 100000, Guard = 100, Damage = 1, Speed = 0, Scale = 1,
		Aggro = 0, XP = 0, Marks = 0, Renown = 0, Color = Color3.fromRGB(196, 168, 104), Glow = Color3.fromRGB(196, 168, 104), Attacks = {},
	},
	Mournling = {
		Name = "Mournling", Text = "A grief nobody finished.", Level = 2, Health = 62, Guard = 40, Damage = 1, Speed = 15, Scale = 0.95,
		Aggro = 42, XP = 26, Marks = 7, Renown = 4, Color = Color3.fromRGB(58, 64, 78), Glow = Color3.fromRGB(150, 210, 214),
		Attacks = {
			{ Id = "Claw", Kind = "Cone", Damage = 9, Windup = 0.5, Recover = 0.5, Range = 6, Width = 6, Cooldown = 1.6, Near = 6, Pose = "SlashR" },
			{ Id = "Lunge", Kind = "Dash", Damage = 12, Windup = 0.75, Recover = 0.7, Range = 18, Width = 5, Cooldown = 6, Near = 18, Far = 8, Pose = "Dash" },
		},
	},
	LanternWretch = {
		Name = "Lantern Wretch", Text = "It kept the light on for someone.", Level = 4, Health = 55, Guard = 30, Damage = 1, Speed = 13, Scale = 1, Keep = 26,
		Aggro = 60, XP = 34, Marks = 10, Renown = 5, Color = Color3.fromRGB(74, 62, 52), Glow = Color3.fromRGB(255, 186, 92),
		Attacks = {
			{ Id = "Spit", Kind = "Projectile", Damage = 11, Windup = 0.7, Recover = 0.5, Range = 60, Speed = 52, Radius = 2.4, Status = "Burn", StatusTime = 2.5, Cooldown = 2.8, Near = 55, Far = 9, Pose = "Thrust" },
			{ Id = "Shove", Kind = "Cone", Damage = 6, Windup = 0.45, Recover = 0.6, Range = 6, Width = 7, Knock = 40, Cooldown = 3, Near = 8, Pose = "HeavyPunch" },
		},
	},
	HuskSentinel = {
		Name = "Husk Sentinel", Text = "Armour that forgot to be empty.", Level = 7, Health = 150, Guard = 110, Damage = 1.15, Speed = 12, Scale = 1.25, Blocks = true,
		Aggro = 44, XP = 80, Marks = 24, Renown = 12, Color = Color3.fromRGB(96, 92, 86), Glow = Color3.fromRGB(210, 90, 80),
		Attacks = {
			{ Id = "Cleave", Kind = "Cone", Damage = 17, Windup = 0.8, Recover = 0.8, Range = 9, Width = 11, Cooldown = 2.4, Near = 9, Pose = "SlashR" },
			{ Id = "Stamp", Kind = "Burst", Damage = 20, Windup = 1.0, Recover = 0.9, Radius = 11, Unblockable = true, Cooldown = 8, Near = 9, Knock = 36, Pose = "Overhead" },
		},
	},
	Instructor = {
		Name = "Instructor Halvane", Text = "Hits you exactly as hard as you need.", Level = 9, Health = 330, Guard = 120, Damage = 1.05, Speed = 19, Scale = 1.05, Blocks = true, Yield = 0.15, Human = true, Duelist = true,
		Aggro = 80, XP = 200, Marks = 80, Renown = 0, Color = Color3.fromRGB(64, 58, 80), Glow = Color3.fromRGB(226, 206, 150),
		Attacks = {
			{ Id = "OneTwo", Kind = "Cone", Damage = 10, Windup = 0.38, Recover = 0.3, Range = 7, Width = 7, Cooldown = 1.1, Near = 7, Pose = "JabR" },
			{ Id = "Lesson", Kind = "Cone", Damage = 18, Windup = 0.7, Recover = 0.7, Range = 9, Width = 8, Guard = 50, Cooldown = 5, Near = 8, Pose = "HeavyPunch" },
			{ Id = "CloseDistance", Kind = "Dash", Damage = 12, Windup = 0.45, Recover = 0.4, Range = 24, Width = 5, Cooldown = 5, Near = 26, Far = 10, Pose = "Dash" },
		},
	},
	Ossuin = {
		Name = "Ossuin, Keeper of the Drowned Bell", Text = "He rings so the lake will not forget.", Level = 14, Health = 1150, Guard = 260, Damage = 1.2, Speed = 14, Scale = 2.1, Boss = true,
		Aggro = 75, XP = 900, Marks = 260, Renown = 120, Title = "Bell-Breaker", Color = Color3.fromRGB(52, 74, 84), Glow = Color3.fromRGB(130, 236, 226),
		-- Each phase starts at a share of health and adds its attacks to the ones before it.
		Phases = {
			{ At = 1, Line = "\"Stand still. It is easier when you stand still.\"" },
			{ At = 0.66, Line = "\"Do you hear them? They know your step.\"", Summon = { "Mournling", 3 }, Speed = 1.1 },
			{ At = 0.33, Line = "\"Then ring WITH me.\"", Summon = { "LanternWretch", 2 }, Speed = 1.25, Cooldown = 0.75 },
		},
		Attacks = {
			{ Id = "BellArm", Kind = "Cone", Damage = 20, Windup = 0.75, Recover = 0.7, Range = 15, Width = 16, Cooldown = 2, Near = 15, Knock = 30, Pose = "SlashR" },
			{ Id = "Undertow", Kind = "Burst", Damage = 12, Windup = 0.9, Recover = 0.3, Radius = 28, Knock = -62, Status = "Soak", StatusTime = 4, Cooldown = 11, Near = 30, Far = 10, Pose = "Focus" },
			{ Id = "Toll", Kind = "Ring", Damage = 24, Windup = 1.1, Recover = 1.2, Range = 55, Speed = 34, Unblockable = true, Cooldown = 12, Near = 50, Pose = "Overhead", Phase = 1 },
			{ Id = "Tide", Kind = "Projectile", Damage = 14, Windup = 0.7, Recover = 0.5, Range = 80, Speed = 60, Radius = 3.5, Count = 5, Spread = 14, Status = "Soak", StatusTime = 3, Cooldown = 7, Near = 80, Far = 16, Pose = "SlashL", Phase = 2 },
			{ Id = "Drown", Kind = "Zone", Damage = 9, Windup = 0.9, Recover = 0.5, Offset = 0, OnTarget = true, Radius = 10, Duration = 6, Status = "Soak", StatusTime = 2, Cooldown = 9, Near = 60, Pose = "Overhead", Phase = 3 },
		},
	},
}
