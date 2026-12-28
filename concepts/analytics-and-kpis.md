---
tags: [concept, analytics]
---
# Analytics and KPIs

Numbers tell you **where** to look. They rarely tell you why.

## What each number points at
| Number | Low value suggests |
|---|---|
| D1 retention | [onboarding](onboarding.md), core loop or [performance](performance.md) |
| D7 retention | [progression](progression-and-goals.md) and mid-term goals |
| D30 retention | endgame, social ties, fresh content |
| Average session time | the main action, or nothing to aim for |
| Conversion | shop visibility, price, first offer |
| ARPPU (per payer) | nothing left worth buying, or a disappointing first purchase |
| ARPDAU (per daily player) | conversion and ARPPU together |

Compare with **similar games**, not with a number from a video. The dashboard shows the 50th to 90th percentile for games like yours. In the docs' example that range is 12.11% to 18.73% for D1. The [Konner video](../sources/developer-stories.md) quotes about 6% as the middle of one genre.

## Order of work
Fix D1 and session time, then D7 and D30, then monetization, and only then pay for traffic. After each update, check all four pages again.

## Events you log
All are server only and work only in a published game. Charts take up to a day, but **View Events** is near real time.

- **Economy**: `LogEconomyEvent`, sources and sinks. Net should stay near zero.
- **Funnel**: `LogOnboardingFunnelStepEvent`, or `LogFunnelStepEvent` with a session id for repeated flows such as a shop.
- **Journey**: `LogJourneyEvent`, for paths that branch. Set the stages up in Creator Hub first.
- **Custom**: `LogCustomEvent`, with an optional value.

```luau
AnalyticsService:LogCustomEvent(player, "PlantSeed", 1, {
	[Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = "Plant - Turnip",
})
```

Use one event with custom fields instead of `PlantTurnip`, `PlantCabbage` and so on.

Limits: 120 + 20 × players requests a minute, 100 event names, 10 funnels with 100 steps, 3 custom fields (strings only), 8,000 field combinations.

## Watching a live game
- **Performance** page: compare place versions after an update. Server frame rate should be 60, client CPU time under 16 ms.
- **Alerts**: up to 20 per game, sent to a webhook. Needs 100 daily players. Use a duration of 5 to avoid false alarms.
- **Error Report**: keep ids and coordinates out of error messages so they group together.
- **Observability → Sessions**: filter to players who stopped at one funnel step and read their client logs.
- **Server crashes**: an out-of-memory snapshot shows which folder filled the server.

## In the game
`AnalyticsService:GetPlayerSegmentsAsync` tells you, for example, whether a player is new, so you can show extra help.

## Connects to
- [Experiments and configs](experiments-and-configs.md), [Discovery and growth](discovery-and-growth.md), [Monetization](monetization.md), [Virtual economy](virtual-economy.md), [Debugging](debugging.md)

## Sources
- [Analytics Essentials](../sources/level-up-essentials.md)
- [Analytics docs](https://create.roblox.com/docs/production/analytics), [Event types and limits](https://create.roblox.com/docs/production/analytics/event-types), [Observability](https://create.roblox.com/docs/production/analytics/observability)
