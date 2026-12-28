-- Tick = damage each second (scaled by the attacker). Slow = share of speed lost. Mods apply to the victim.
return {
	Burn = { Color = Color3.fromRGB(255, 122, 56), Tick = 3 },
	Soak = { Color = Color3.fromRGB(86, 170, 214), Slow = 0.28 },
	Rend = { Color = Color3.fromRGB(196, 58, 70), Tick = 2.5, NoRegen = true },
	Root = { Color = Color3.fromRGB(118, 168, 92), Slow = 1 },
	Shock = { Color = Color3.fromRGB(176, 150, 255), Taken = 0.12 },
	Fracture = { Color = Color3.fromRGB(190, 164, 124), GuardTaken = 0.5 },
}
