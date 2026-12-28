---
tags: [concept, business, analytics]
---
# Experiments and configs

**Configs** change values in a live game without a restart. **Experiments** give different values to different players and measure which is better.

## Configs
```lua
local ConfigService = game:GetService("ConfigService") -- server only
local snapshot = ConfigService:GetConfigAsync()
local bossHealth = snapshot:GetValue("bossHealth") or 500
```
- Good for feature switches, balance numbers, prices, and timed events.
- A snapshot does **not** update by itself. Call `snapshot:Refresh()`, for example between rounds, so numbers do not change in the middle of a fight. `UpdateAvailable` tells you when there is something new.
- For values per player (country, new or returning, payer), use `GetConfigForPlayerAsync(player)`.
- The first load can throw, so use `pcall` and keep a default in code.
- Changes are staged first. Test in Studio, then publish. They reach servers in about a minute.
- Test with `ConfigService:SetTestingValue(key, value)`.
- Limits: 1,000 active configs, 100 conditions per game, 20 per key.
- Clients cannot call the service. Send the value on with an attribute or a remote.

A useful pattern is to publish new content **hidden behind a config**, then switch it on at the event time.

## Experiments
1. Write the hypothesis: "If I change X, then Y goes up, because Z."
2. Choose **one** goal metric before you start.
3. Look at the *minimum detectable effect*. Under about 1,000 daily players you may never get a clear answer.
4. One variant against control, 50/50, large rollout, 14 to 60 days.
5. Call `GetValue` only when the player reaches the tested thing. That call is what enrolls them.
6. Do not change related content while it runs.
7. Wait for the full time. New things look good at first only because they are new.
8. No statistical significance means no decision. Write down the result anyway.

Look at the first 24 hours only for harm (playtime -10%, revenue or payer conversion -20%).

## What worked for others
Roblox staff said about 1 in 4 experiments found a real playtime gain, 5% on average. Their examples were easier first blocks, a shop that opens at a certain level, and better mobile controls.

## Connects to
- [Analytics and KPIs](analytics-and-kpis.md), [Monetization](monetization.md), [LiveOps](liveops.md), [Onboarding](onboarding.md)

## Sources
- [Roblox staff sessions](../sources/roblox-staff-sessions.md)
- [Configs](https://create.roblox.com/docs/production/configs), [Experiments](https://create.roblox.com/docs/production/experiments)
