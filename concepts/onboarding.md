---
tags: [concept, design, retention]
---
# Onboarding

The first few minutes for a new player, also called the first-time user experience (FTUE). It is what day 1 retention mostly measures.

## What it must do
1. Teach moving and the [core loop](core-loop.md): what to do and why.
2. Reach the fun fast. Roblox suggests under five minutes. Never lock the first fun behind progression.
3. Give a quick win: fast early levels, a first quest done in the first minute, a collection that already has two entries.
4. Give a few starter items and a little currency, so the shop and customisation make sense.
5. Show what is still locked, then finish with a clear next step and a moment of joy.

## How to teach
- Show, do not tell. Arrows, beams, colour and lighting beat text.
- Teach each thing when it is needed, not all at once.
- Use a timed hint: if most players find the action in 10 seconds, show help at 11.
- Hide advanced UI from new players and reveal it later.
- Say clearly when the guided part is over.

## Finding the leak
Log an onboarding funnel, find the biggest drop, fix that one step, repeat.

```luau
local AnalyticsService = game:GetService("AnalyticsService")
-- server only, and only in a published game
AnalyticsService:LogOnboardingFunnelStepEvent(player, 2, "Plant Seed")
```

If a client reports the step, check on the server that the step number is valid.

## Real examples
- RIVALS moved the spawn next to the match pads and added a big Play button. Small changes, measured one by one, turned the launch around.
- Dragon Adventures told players to fly to a target that phones did not render. A beam and an arrow fixed it.
- 99 Nights moved an ignored crafting board closer and put an exclamation mark on it.

## Counterexample: 88 minutes of a new player
A [solo run in Calamity](../sources/calamity-videos.md) shows leaks that numbers alone would not explain:
- The player skipped the tutorial guide, and learned about quick slots 46 minutes into the video.
- Nine creation steps come before the first fight, and most cannot be undone.
- They saved skill points and forgot basic strength, then lost to every group. The game did not warn them.

Watch recordings of your own new players in the same way. Write down each minute where they say "what?".

## Connects to
- [Analytics and KPIs](analytics-and-kpis.md), [Prototyping and playtesting](prototyping-and-playtesting.md), [Progression and goals](progression-and-goals.md), [UI and UX design](ui-ux-design.md), [Performance](performance.md)

## Sources
- [Onboarding Essentials](../sources/level-up-essentials.md), [Developer stories](../sources/developer-stories.md)
- [Onboarding docs](https://create.roblox.com/docs/production/game-design/onboarding), [Funnel events](https://create.roblox.com/docs/production/analytics/funnel-events), [Retention](https://create.roblox.com/docs/production/analytics/retention)
