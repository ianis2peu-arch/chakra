---
tags: [concept, design, game-study]
---
# Character builds

A build is a set of choices that makes one player's character different from another's. It turns "I levelled up" into "I made this". The example here is Calamity, studied from the player's side.

## Four layers, from fixed to free
| Layer | In Calamity | Can you undo it? |
|---|---|---|
| Identity | life mode, clan, technique, flaws | no, only a new character |
| Direction | stat points | yes, expensive |
| Detail | skill tree | yes, cheaper, and one node for very little |
| Today | gear and skill bar | free |

The closer to daily play, the cheaper the undo. That is a good rule to copy.

## Why it creates interest
- **One budget for everything.** Clan, technique and perks share 20 points, so a strong technique means fewer perks. No choice is free.
- **You can never fill it all.** 1,008 stat points against seven stats with a maximum of 300. The menu says so openly.
- **Flaws pay points.** Players write their own difficulty, and flaws give a character a story.
- **Thresholds.** Barrier matters at 100, 200 and 300, not at 199. Thresholds give clear goals, but the points in between feel empty.
- **Discounts guide without forcing.** The Gojo clan makes its own family's technique cheaper.
- **Builds make videos.** Four of the six videos exist to explain builds. That is free [discovery](discovery-and-growth.md).

## What goes wrong
- **Permanent choices before the first fight.** New players must decide what they cannot understand yet. So they leave the game to watch a guide first. Let them play, then lock. Or give one free full reset early.
- **Trap options.** Two guides give opposite advice about Intelligence. A stat that is good while levelling and worthless at the end punishes people who chose it, unless a reset is easy.
- **Free value.** Players will give up what they never use and take power for it. A price must hurt. Calamity's vows no longer pay for moves you do not use, one video says.
- **Too many numbers.** Say what one more point does. Calamity does this: "one more point: +0.4% EXP".

## Check your numbers
Players do this arithmetic, so do it first: total points at the maximum level ÷ the maximum of a stat = how many stats can be full. In Calamity that is 1,008 ÷ 299 ≈ 3.4. That is why finished builds look alike: three full stats and a rest.

## Check the budget on the server
The client only sends the wish. The server owns the prices.

```luau
local COST = { Shrine = 18, TenShadows = 16, GojoClan = 6, GlassesFlaw = -1 }
local BUDGET, MAX_FROM_FLAWS = 20, 10

local function isValidBuild(picks: unknown): boolean
	if type(picks) ~= "table" then return false end
	local spent, refund, seen = 0, 0, {}
	for _, name in picks :: { any } do
		if type(name) ~= "string" or seen[name] then return false end
		local cost = COST[name]
		if not cost then return false end
		seen[name] = true
		if cost < 0 then refund -= cost else spent += cost end
	end
	return refund <= MAX_FROM_FLAWS and spent <= BUDGET + refund
end
```

Also check that there is exactly one technique and one clan. Save the **choices**, not the finished damage numbers. Then a balance patch works for old characters too.

## Connects to
- [Progression and goals](progression-and-goals.md), [Combat design](combat-design.md), [Virtual economy](virtual-economy.md), [Onboarding](onboarding.md), [Security](security.md), [Data stores](data-stores.md), [Calamity player guide](calamity-guide.md)

## Sources
- [Calamity player videos](../sources/calamity-videos.md). The conclusions for developers are mine, not the players'.
