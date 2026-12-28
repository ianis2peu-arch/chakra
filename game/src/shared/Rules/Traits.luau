-- Conditional bonuses. `ctx` is a plain table filled by the server's CombatService, so this stays testable.
local Traits = {}

local Tests = {
	LowHealth = function(ctx) return ctx.health <= 0.35 end,
	FullHealth = function(ctx) return ctx.health >= 0.8 end,
	AfterParry = function(ctx) return ctx.sinceParry <= 3 end,
	AfterDash = function(ctx) return ctx.sinceDash <= 1.5 end,
	AfterArt = function(ctx) return ctx.sinceArt <= 3 end,
	HighFlow = function(ctx) return ctx.flow >= 60 end,
	Outnumbered = function(ctx) return ctx.near >= 2 end,
	Duel = function(ctx) return ctx.near == 1 end,
	Launched = function(ctx) return ctx.targetLaunched == true end,
	Behind = function(ctx) return ctx.behind == true end,
	TargetHas = function(ctx, arg) return ctx.targetStatus ~= nil and ctx.targetStatus[arg] ~= nil end,
}

-- The value of one modifier: always-on mods, plus temporary wards, plus the lineage trait when its condition holds.
function Traits.value(key: string, mods, wards, trait, ctx): number
	local sum = mods[key] or 0
	for _, ward in wards do sum += (ward.Mods and ward.Mods[key]) or 0 end
	if trait and trait.Mods[key] and Tests[trait.When](ctx, trait.Arg) then sum += trait.Mods[key] end
	return sum
end

return Traits
