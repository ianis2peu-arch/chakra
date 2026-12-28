-- A hit of Force on a target that has Has. Damage multiplies that hit; Add applies a status; Clear removes Has.
return {
	{ Name = "Conduct", Force = "Storm", Has = "Soak", Damage = 1.3, Add = "Shock", Time = 3, Clear = true },
	{ Name = "Scald", Force = "Flame", Has = "Soak", Damage = 1.45, Clear = true },
	{ Name = "Wildfire", Force = "Flame", Has = "Root", Damage = 1.15, Add = "Burn", Time = 7, Clear = true },
	{ Name = "Fan", Force = "Gale", Has = "Burn", Damage = 1.2, Add = "Burn", Time = 6, Spread = 14 },
	{ Name = "Shatter", Force = "Stone", Has = "Fracture", Damage = 1.2, GuardBreak = true, Clear = true },
	{ Name = "Overgrow", Force = "Nature", Has = "Soak", Damage = 1.1, Add = "Root", Time = 1.6, Clear = true },
}
