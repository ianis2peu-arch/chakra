---
tags: [concept, design, combat, game-study]
---
# Combat design

What makes close fighting feel good or unfair. The examples come from players of Calamity, who say very clearly what annoys them.

## The basic circle
Every tool needs an answer, and the answer needs a cost.

| Tool | Beaten by | If you miss |
|---|---|---|
| Light attack | block, parry | small |
| Block | guard break, heavy attack | your guard wears down |
| Parry or counter | waiting | open for a moment |
| Dash | good timing | cooldown |
| Big technique | distance, dash | long cooldown, energy gone |

Calamity's Counter Kick shows it well: brace for a second, hit back if someone attacks, stand open if nobody does.

## What players praised
- A **starter** that leads into other moves (Rush, Drop Kick, Aftershock). Combos come from "they cannot answer for 1.5 seconds".
- Loud success: Black Flash is rare, and everybody shouts when it happens.
- A new weapon that changes the fight at once.
- A reward you can **use**, such as an enemy you beat and then ride.

## What players hated, and a fix
| Complaint | Fix to try |
|---|---|
| Groups all attack together | let one or two attack, the others circle |
| The boss flies away all the time | give a clear moment on the ground |
| Every small hit cancels mine | short protection after being hit a few times |
| Healing stopped when the inventory opened | allow it, or grey it out and say why |
| Ranked enemies run and hide | smaller arena, a timer, or a reward for pressure |
| "It did not connect" | show the hit area while testing, and test with lag |

Passive play is not bad behaviour. If waiting for a counter is the safest plan, good players will wait. Change the reward, not the players.

## Lag is part of the design
One player lost to the same enemy on a far server and won on a near one.

- With 100 ms round trip, you see the attack late and your press arrives late. Together that takes 100 ms from your time to react. The docs say most players have 100 to 300 ms, so choose parry windows for that and test with [simulated lag](networking-optimisation.md) in Studio.
- Show ping and region, and let players change servers. Calamity shows both.
- Raise the weight of the **latency** signal in [matchmaking](https://create.roblox.com/docs/matchmaking/attributes-and-signals) if your game is about timing.
- Play the swing and the sound at once on the client. Let the server decide the damage.

## Who decides a hit
The server. The client says "I attacked", never "I hit player X for 100".

```luau
-- server. Only the server writes these attributes.
local PARRY = 0.25

local function resolveHit(attacker: Model, target: Model, damage: number)
	local a, t = attacker.PrimaryPart, target.PrimaryPart
	local hum = target:FindFirstChildOfClass("Humanoid")
	if not (a and t and hum) or hum.Health <= 0 then return end
	if (a.Position - t.Position).Magnitude > 10 then return end

	local parriedAt = target:GetAttribute("ParryAt")
	if parriedAt and os.clock() - parriedAt <= PARRY then
		attacker:SetAttribute("StunnedUntil", os.clock() + 1)
		return
	end
	hum:TakeDamage(damage)
end
```

Also check the attack cooldown, and that the attacker is alive and not stunned. Keep a cooldown on the parry as well, or people press it all the time.

## Connects to
- [Character builds](character-builds.md), [Raycasting](raycasting.md), [Animation](animation.md), [NPCs and pathfinding](npcs-and-pathfinding.md), [Server authority](server-authority.md), [Networking optimisation](networking-optimisation.md), [Security](security.md), [Tools and humanoids](tools-and-humanoids.md), [Calamity player guide](calamity-guide.md)

## Sources
- [Calamity player videos](../sources/calamity-videos.md): solo progression, gauntlets, Shrine build. The fixes are my suggestions, not tested in Calamity.
- [Client-server docs](https://create.roblox.com/docs/projects/client-server) for the usual delay, [Matchmaking signals](https://create.roblox.com/docs/matchmaking/attributes-and-signals)
