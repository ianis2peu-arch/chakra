---
tags: [design, monetization]
---
# Season pass

A limited-time track of tiers. Players do missions tied to the [core loop](core-loop.md), earn pass XP and claim rewards. It is a content cadence, a retention tool and a product in one.

## Starting numbers from the docs

- Season length: about **1 month**.
- Break between seasons: at least **1 week**, to prevent burnout for players and the team.
- Tiers: start with **10**.

## Rules

- Everyone is enrolled in the free track automatically.
- Premium includes everything free has, plus extra daily missions and better rewards.
- Show premium missions to free players, locked. That is the advert.
- Someone who upgrades mid-season gets every premium reward for tiers already passed.
- Players **claim** rewards with a button, so they notice them and return to the pass UI. Give unclaimed rewards automatically at season end.
- The final reward carries the season. Make it new, show it as a 3D model in the world, and retire it afterwards.
- Always show progress, time left and reward status.
- Catch-up: double XP in the last week.
- Later additions: weekly hard missions, co-op missions.

## Production checklist

- Assets made once: pass UI, missions UI, mission icons.
- Assets made each season: final reward, theme art.
- Tech: data hooks per mission, tier progress in [data stores](data-stores.md), the pass UI.

A season pass is different from a *game pass*, which is a one-time purchase. See [monetization](monetization.md).

## Sources

- [Season pass design (docs)](https://create.roblox.com/docs/production/game-design/season-pass-design)
- [Monetization foundations (docs)](https://create.roblox.com/docs/production/game-design/monetization-foundations)
