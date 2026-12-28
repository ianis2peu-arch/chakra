-- Six forces, five arts each. An art is data; the server runs it by Kind (see AbilityService):
--   Cone: box in front. Burst: circle around you. Projectile. Dash. Ward: buff on yourself. Zone: a place that keeps hurting.
-- Cost is chakra. Points, Level, Rank, Mastery and Needs are what learning it takes.
return {
	Flame = {
		Color = Color3.fromRGB(255, 118, 54), Text = "Pressure. Burns keep working after you step away.",
		Arts = {
			{ Id = "CinderFan", Tier = "Basic", Name = "Cinder Fan", Kind = "Cone", Text = "Sweep a sheet of embers in front of you.", Damage = 18, Cost = 18, Cooldown = 5, Windup = 0.28, Recover = 0.25, Range = 14, Width = 14, Status = "Burn", StatusTime = 4, Pose = "SlashR", Points = 1, Level = 1 },
			{ Id = "BankedCoals", Tier = "Defensive", Name = "Banked Coals", Kind = "Ward", Text = "Take 25% less damage for 5s. Anyone who strikes you catches fire.", Cost = 22, Cooldown = 16, Windup = 0.15, Duration = 5, Mods = { taken = -0.25 }, Thorns = "Burn", Pose = "Focus", Points = 1, Level = 2 },
			{ Id = "SparkStep", Tier = "Mobility", Name = "Spark Step", Kind = "Dash", Text = "Rush through enemies and leave them burning.", Damage = 10, Cost = 14, Cooldown = 7, Windup = 0.08, Range = 26, Width = 6, Status = "Burn", StatusTime = 3, Pose = "Dash", Points = 1, Level = 3 },
			{ Id = "KilnBreath", Tier = "Advanced", Name = "Kiln Breath", Kind = "Zone", Text = "Turn the ground ahead into a furnace for 5s.", Damage = 7, Cost = 34, Cooldown = 14, Windup = 0.45, Recover = 0.3, Offset = 14, Radius = 10, Duration = 5, Status = "Burn", StatusTime = 2, Pose = "Overhead", Points = 2, Level = 6, Needs = "CinderFan" },
			{ Id = "NoonWithoutShade", Tier = "Ultimate", Name = "Noon Without Shade", Kind = "Burst", Text = "Everything near you sees noon at once. Cannot be blocked.", Damage = 62, Cost = 60, Cooldown = 50, Windup = 0.9, Recover = 0.5, Radius = 22, Status = "Burn", StatusTime = 8, Knock = 55, Unblockable = true, Pose = "Overhead", Points = 3, Level = 10, Rank = 2, Mastery = 4, Needs = "KilnBreath", Flow = 60 },
		},
	},
	Tide = {
		Color = Color3.fromRGB(84, 172, 220), Text = "Control. Slow them, drag them, outlast them.",
		Arts = {
			{ Id = "UndertowLine", Tier = "Basic", Name = "Undertow Line", Kind = "Projectile", Text = "A rope of water that drags what it hits to you.", Damage = 14, Cost = 18, Cooldown = 6, Windup = 0.26, Recover = 0.2, Range = 60, Speed = 95, Radius = 3, Status = "Soak", StatusTime = 4, Knock = -58, Pose = "Thrust", Points = 1, Level = 1 },
			{ Id = "Stillwater", Tier = "Defensive", Name = "Stillwater", Kind = "Ward", Text = "Heal yourself and allies near you for 16% of health over 4s.", Cost = 30, Cooldown = 20, Windup = 0.35, Duration = 4, Heal = 0.16, Radius = 16, Pose = "Focus", Points = 1, Level = 2 },
			{ Id = "Slipstream", Tier = "Mobility", Name = "Slipstream", Kind = "Dash", Text = "Glide a long way. Enemies you pass are soaked.", Damage = 6, Cost = 12, Cooldown = 6, Windup = 0.05, Range = 32, Width = 6, Status = "Soak", StatusTime = 4, Pose = "Dash", Points = 1, Level = 3 },
			{ Id = "DrowningRing", Tier = "Advanced", Name = "Drowning Ring", Kind = "Burst", Text = "A closing ring of water that pulls everyone in.", Damage = 28, Cost = 34, Cooldown = 14, Windup = 0.45, Recover = 0.3, Radius = 17, Status = "Soak", StatusTime = 5, Knock = -40, Pose = "Focus", Points = 2, Level = 6, Needs = "UndertowLine" },
			{ Id = "SeaRemembers", Tier = "Ultimate", Name = "The Sea Remembers", Kind = "Zone", Text = "The old shoreline returns for 7s. Enemies in it are soaked and crushed.", Damage = 15, Cost = 60, Cooldown = 55, Windup = 0.9, Recover = 0.4, Offset = 8, Radius = 22, Duration = 7, Status = "Soak", StatusTime = 2, Pose = "Overhead", Points = 3, Level = 10, Rank = 2, Mastery = 4, Needs = "DrowningRing", Flow = 60 },
		},
	},
	Gale = {
		Color = Color3.fromRGB(150, 226, 196), Text = "Air. Launch first, answer questions later.",
		Arts = {
			{ Id = "PaperWind", Tier = "Basic", Name = "Paper Wind", Kind = "Projectile", Text = "Three folded blades of air in a narrow fan.", Damage = 7, Cost = 16, Cooldown = 5, Windup = 0.2, Recover = 0.2, Range = 55, Speed = 120, Radius = 2.4, Count = 3, Spread = 9, Status = "Rend", StatusTime = 3, Pose = "SlashL", Points = 1, Level = 1 },
			{ Id = "EmptySleeve", Tier = "Defensive", Name = "Empty Sleeve", Kind = "Ward", Text = "The next 2 hits within 4s pass through you.", Cost = 24, Cooldown = 18, Windup = 0.1, Duration = 4, Evade = 2, Mods = { speed = 0.1 }, Pose = "Focus", Points = 1, Level = 2 },
			{ Id = "LongBreath", Tier = "Mobility", Name = "Long Breath", Kind = "Dash", Text = "Leap up and forward, high enough to reach launched enemies.", Damage = 0, Cost = 10, Cooldown = 6, Windup = 0.05, Range = 24, Width = 6, Lift = 52, Pose = "Dash", Points = 1, Level = 3 },
			{ Id = "Upturn", Tier = "Advanced", Name = "Upturn", Kind = "Burst", Text = "Throw everyone around you into the air.", Damage = 20, Cost = 30, Cooldown = 12, Windup = 0.35, Recover = 0.15, Radius = 13, Launch = true, Pose = "Uppercut", Points = 2, Level = 6, Needs = "PaperWind" },
			{ Id = "SkyComesDown", Tier = "Ultimate", Name = "Sky Comes Down", Kind = "Burst", Text = "The whole weight of the air lands ahead of you. Cannot be blocked.", Damage = 66, Cost = 60, Cooldown = 50, Windup = 0.85, Recover = 0.5, Radius = 16, Offset = 18, Status = "Rend", StatusTime = 6, Unblockable = true, Pose = "Overhead", Points = 3, Level = 10, Rank = 2, Mastery = 4, Needs = "Upturn", Flow = 60 },
		},
	},
	Stone = {
		Color = Color3.fromRGB(196, 166, 120), Text = "Weight. Break the guard, then the person.",
		Arts = {
			{ Id = "CairnFist", Tier = "Basic", Name = "Cairn Fist", Kind = "Cone", Text = "A stacked blow that cracks guards.", Damage = 17, Cost = 18, Cooldown = 5.5, Windup = 0.34, Recover = 0.28, Range = 10, Width = 9, Guard = 38, Status = "Fracture", StatusTime = 5, Pose = "HeavyPunch", Points = 1, Level = 1 },
			{ Id = "StandingStone", Tier = "Defensive", Name = "Standing Stone", Kind = "Ward", Text = "For 5s take 35% less damage and you cannot be staggered. You move slowly.", Cost = 26, Cooldown = 18, Windup = 0.2, Duration = 5, Armor = true, Mods = { taken = -0.35, speed = -0.35 }, Pose = "Focus", Points = 1, Level = 2 },
			{ Id = "LandslideShoulder", Tier = "Mobility", Name = "Landslide Shoulder", Kind = "Dash", Text = "Charge with your shoulder and carry the hit through.", Damage = 16, Cost = 16, Cooldown = 8, Windup = 0.14, Range = 22, Width = 7, Guard = 26, Knock = 36, Pose = "Dash", Points = 1, Level = 3 },
			{ Id = "FaultLine", Tier = "Advanced", Name = "Fault Line", Kind = "Cone", Text = "A long crack in the ground. Blocking does not help.", Damage = 34, Cost = 34, Cooldown = 13, Windup = 0.6, Recover = 0.35, Range = 30, Width = 7, Unblockable = true, Status = "Fracture", StatusTime = 6, Pose = "Overhead", Points = 2, Level = 6, Needs = "CairnFist" },
			{ Id = "MountainsVerdict", Tier = "Ultimate", Name = "Mountain's Verdict", Kind = "Burst", Text = "Drop the idea of a mountain on the ground in front of you.", Damage = 74, Cost = 60, Cooldown = 55, Windup = 1.05, Recover = 0.6, Radius = 18, Offset = 14, Guard = 200, Status = "Fracture", StatusTime = 8, Knock = 30, Pose = "Overhead", Points = 3, Level = 10, Rank = 2, Mastery = 4, Needs = "FaultLine", Flow = 60 },
		},
	},
	Storm = {
		Color = Color3.fromRGB(170, 142, 255), Text = "Tempo. Short cooldowns, thin margins.",
		Arts = {
			{ Id = "NeedleArc", Tier = "Basic", Name = "Needle Arc", Kind = "Projectile", Text = "A quick needle of lightning.", Damage = 14, Cost = 14, Cooldown = 3.5, Windup = 0.16, Recover = 0.16, Range = 70, Speed = 190, Radius = 2, Status = "Shock", StatusTime = 2.5, Pose = "JabR", Points = 1, Level = 1 },
			{ Id = "StaticCoat", Tier = "Defensive", Name = "Static Coat", Kind = "Ward", Text = "For 5s attackers are shocked and your cooldowns run 20% faster.", Cost = 22, Cooldown = 17, Windup = 0.12, Duration = 5, Thorns = "Shock", Mods = { cooldown = -0.2 }, Pose = "Focus", Points = 1, Level = 2 },
			{ Id = "WhiteThread", Tier = "Mobility", Name = "White Thread", Kind = "Dash", Text = "Cross the gap in a blink.", Damage = 9, Cost = 15, Cooldown = 5.5, Windup = 0.04, Range = 28, Width = 5, Status = "Shock", StatusTime = 2, Pose = "Dash", Points = 1, Level = 3 },
			{ Id = "RodAndGround", Tier = "Advanced", Name = "Rod and Ground", Kind = "Zone", Text = "Plant a rod. Lightning looks for it every second for 5s.", Damage = 11, Cost = 32, Cooldown = 13, Windup = 0.35, Recover = 0.2, Offset = 12, Radius = 9, Duration = 5, Status = "Shock", StatusTime = 1.5, Pose = "Thrust", Points = 2, Level = 6, Needs = "NeedleArc" },
			{ Id = "VeyrsQuestion", Tier = "Ultimate", Name = "Veyr's Question", Kind = "Cone", Text = "One line of light, asked once. Cannot be blocked.", Damage = 68, Cost = 60, Cooldown = 48, Windup = 0.8, Recover = 0.45, Range = 60, Width = 7, Unblockable = true, Status = "Shock", StatusTime = 6, Pose = "Thrust", Points = 3, Level = 10, Rank = 2, Mastery = 4, Needs = "RodAndGround", Flow = 60 },
		},
	},
	Nature = {
		Color = Color3.fromRGB(134, 190, 98), Text = "Patience. Hold them still and take what they had.",
		Arts = {
			{ Id = "BriarCast", Tier = "Basic", Name = "Briar Cast", Kind = "Cone", Text = "Briars run along the ground and hold feet still.", Damage = 13, Cost = 20, Cooldown = 7, Windup = 0.32, Recover = 0.25, Range = 18, Width = 8, Status = "Root", StatusTime = 1.5, Pose = "SlashL", Points = 1, Level = 1 },
			{ Id = "Barkskin", Tier = "Defensive", Name = "Barkskin", Kind = "Ward", Text = "Heal 10% of health over 5s and take 15% less damage.", Cost = 28, Cooldown = 19, Windup = 0.25, Duration = 5, Heal = 0.1, Mods = { taken = -0.15 }, Pose = "Focus", Points = 1, Level = 2 },
			{ Id = "VineSwing", Tier = "Mobility", Name = "Vine Swing", Kind = "Dash", Text = "A vine takes you up and over.", Damage = 0, Cost = 12, Cooldown = 6.5, Windup = 0.06, Range = 28, Width = 6, Lift = 40, Pose = "Dash", Points = 1, Level = 3 },
			{ Id = "Gravebloom", Tier = "Advanced", Name = "Gravebloom", Kind = "Zone", Text = "Flowers that drink from enemies and feed you.", Damage = 8, Cost = 36, Cooldown = 16, Windup = 0.45, Recover = 0.25, Offset = 12, Radius = 11, Duration = 6, Leech = 0.5, Pose = "Focus", Points = 2, Level = 6, Needs = "BriarCast" },
			{ Id = "OrchardWakes", Tier = "Ultimate", Name = "The Orchard Wakes", Kind = "Burst", Text = "Roots rise from an orchard that is no longer there.", Damage = 52, Cost = 60, Cooldown = 52, Windup = 0.9, Recover = 0.45, Radius = 24, Status = "Root", StatusTime = 2.4, Leech = 0.3, Pose = "Overhead", Points = 3, Level = 10, Rank = 2, Mastery = 4, Needs = "Gravebloom", Flow = 60 },
		},
	},
}
