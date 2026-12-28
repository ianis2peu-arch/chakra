-- Everything picked on the creation screen besides the lineage.
local function c(r, g, b) return Color3.fromRGB(r, g, b) end
return {
	RarityCost = { Common = 0, Uncommon = 1, Rare = 2, Epic = 4, Legendary = 6, Mythic = 8 },
	RarityOrder = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic" },
	Origins = {
		{ Id = "Ferryborn", Text = "Raised on the Lowmere crossing. Start with +60 marks and friends at the dock.", Marks = 60, Stats = { Grace = 3 } },
		{ Id = "Foundling", Text = "Left at a wheelstone. Start with +3 Will and nothing to lose.", Stats = { Will = 3 } },
		{ Id = "Deserter", Text = "You left a settlement's guard. You kept the blade.", Weapon = "Blade", Stats = {} },
		{ Id = "Apprentice", Text = "Two years of sweeping a master's floor. One extra art point.", ArtPoints = 1, Stats = {} },
	},
	Boons = {
		{ Id = "IronStomach", Name = "Iron Stomach", Cost = 2, Text = "+6% health", Mods = { health = 0.06 } },
		{ Id = "DeepWell", Name = "Deep Well", Cost = 2, Text = "+10% chakra", Mods = { chakra = 0.1 } },
		{ Id = "LightFeet", Name = "Light Feet", Cost = 3, Text = "Dash returns 12% sooner", Mods = { dashCd = -0.12 } },
		{ Id = "HeavyHands", Name = "Heavy Hands", Cost = 3, Text = "+6% weapon damage", Mods = { weapon = 0.06 } },
		{ Id = "LongStudy", Name = "Long Study", Cost = 3, Text = "+6% art damage", Mods = { ability = 0.06 } },
		{ Id = "ThickSkin", Name = "Thick Skin", Cost = 4, Text = "Take 5% less damage", Mods = { taken = -0.05 } },
		{ Id = "SteadyEye", Name = "Steady Eye", Cost = 4, Text = "Perfect block window +0.04s", Mods = { parry = 0.04 } },
		{ Id = "QuickStudy", Name = "Quick Study", Cost = 2, Text = "+6% experience", Mods = { xp = 0.06 } },
		{ Id = "OpenHand", Name = "Open Hand", Cost = 3, Text = "+15% Flow from everything", Mods = { flow = 0.15 } },
		{ Id = "SlowPoison", Name = "Slow Poison", Cost = 2, Text = "Effects you cause last 12% longer", Mods = { status = 0.12 } },
	},
	Burdens = {
		{ Id = "OldWound", Name = "Old Wound", Refund = 2, Text = "-6% health", Mods = { health = -0.06 } },
		{ Id = "ShortBreath", Name = "Short Breath", Refund = 2, Text = "-12% stamina", Mods = { stamina = -0.12 } },
		{ Id = "LeakyVessel", Name = "Leaky Vessel", Refund = 3, Text = "Chakra returns 18% slower", Mods = { chakraRegen = -0.18 } },
		{ Id = "BadSleeper", Name = "Bad Sleeper", Refund = 2, Text = "-6% experience", Mods = { xp = -0.06 } },
		{ Id = "GlassJaw", Name = "Glass Jaw", Refund = 4, Text = "Take 7% more damage", Mods = { taken = 0.07 } },
	},
	Skins = { c(255, 224, 196), c(236, 192, 154), c(206, 154, 112), c(160, 108, 74), c(112, 74, 52), c(74, 50, 38) },
	HairColors = { c(28, 26, 32), c(74, 48, 34), c(150, 92, 50), c(206, 176, 122), c(226, 226, 232), c(120, 40, 48), c(52, 78, 108), c(70, 100, 78) },
	EyeColors = { c(60, 50, 44), c(92, 150, 190), c(110, 164, 104), c(206, 160, 70), c(196, 70, 78), c(170, 140, 230) },
	OutfitColors = { c(38, 42, 56), c(70, 44, 44), c(48, 62, 52), c(86, 74, 58), c(58, 48, 76), c(150, 146, 138) },
	Hairs = { "Shorn", "Swept", "Topknot", "Loose", "Spined", "Hooded" },
	Faces = { "Calm", "Stern", "Tired", "Scarred" },
	Outfits = { "Wrap", "Long Coat", "Pauldron" },
	Accessories = { "None", "Half Mask", "Reed Hat", "Scarf" },
}
