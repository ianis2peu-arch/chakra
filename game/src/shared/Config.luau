-- Every tuning number that is not content. Shared, so the client can predict; the server never reads the client's copy.
return {
	Combat = {
		ParryWindow = 0.22, -- seconds after a fresh block press
		ParryRepress = 0.65, -- a block pressed sooner than this after the last one cannot parry, so mashing fails
		ParryStun = 0.95,
		ParryGuardDamage = 30,
		FeintStamina = 12,
		FeintRecover = 0.12,
		DashIFrames = 0.24,
		DashTime = 0.22,
		DashDistance = 17,
		DashCooldown = 1.1,
		DashStamina = 20,
		HitStun = 0.42,
		GuardBreakStun = 1.6,
		ChainReset = 1.0, -- idle time before the light chain starts over
		ChainCooldown = 0.55, -- pause after a finished chain
		Buffer = 0.28, -- an action pressed this early is queued
		BeatEarly = 0.02, -- on-beat window, measured from the moment recovery ends
		BeatLate = 0.13,
		BeatBonus = 0.08, -- damage per on-beat stack
		BeatMax = 4,
		StunProof = 0.75, -- protection after a long stun, so nobody is held forever
		StunBudget = 3.2, -- seconds of chained stun before StunProof starts
		LaunchTime = 1.0,
		LaunchHeight = 12,
		ReachSlack = 1.5, -- studs forgiven for latency
		BackDot = -0.35, -- hits from behind ignore blocks
		SparringDamage = 0.6, -- player against player
	},
	Move = { Walk = 16, Sprint = 27, Block = 7, Attack = 9, SprintStamina = 9, MaxStep = 60 },
	Regen = { Chakra = 5, Stamina = 24, StaminaDelay = 0.7, Guard = 15, GuardDelay = 1.6, Health = 0.025, HealthDelay = 8 },
	Flow = { Max = 100, Hit = 4, Beat = 5, Parry = 18, Decay = 2.5, DecayDelay = 6, Lost = 6 },
	Base = { Health = 120, Chakra = 100, Stamina = 100, Guard = 100 },
	PerStat = { Health = 2, Chakra = 1.2, Stamina = 0.8, Guard = 0.8, Damage = 1 / 150 },
	Points = { Start = 10, PerLevel = 8, StatReset = 250, ArtReset = 150 },
	Create = { Budget = 10, BurdenMax = 6, Rolls = 3 },
	Loadout = 5,
	Rate = { Act = 25, ActBurst = 40, Request = 6, RequestBurst = 12 },
}
