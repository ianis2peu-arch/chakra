---
tags: [source, docs]
---
# Official Roblox and Luau docs

Read from the public GitHub copies of the docs, state of 26 December 2026. Notes are in my own words and are spread over the concept notes. When a video and the docs disagree, the notes follow the docs.

| Part of the docs | What to take from it | Notes |
|---|---|---|
| [Strategies](https://create.roblox.com/docs/get-started/strategies) | Ways to start, from a small first game to a team | [prototyping](../concepts/prototyping-and-playtesting.md), [audience and platform](../concepts/roblox-audience-and-platform.md) |
| [Game design](https://create.roblox.com/docs/production/game-design) | Loops, onboarding, quests, balance, season passes, live updates | [core loop](../concepts/core-loop.md), [onboarding](../concepts/onboarding.md), [quests](../concepts/quests-and-missions.md), [virtual economy](../concepts/virtual-economy.md), [season pass](../concepts/season-pass.md), [live ops](../concepts/liveops.md) |
| [Analytics](https://create.roblox.com/docs/production/analytics) | Retention, session time, funnels, errors | [analytics](../concepts/analytics-and-kpis.md), [experiments](../concepts/experiments-and-configs.md) |
| [Monetization](https://create.roblox.com/docs/production/monetization) | Passes, products, subscriptions, prices, rules for random items | [monetization](../concepts/monetization.md) |
| [Security](https://create.roblox.com/docs/scripting/security/security-tactics) | The client is not trusted. Check type, value, right and speed | [security](../concepts/security.md), [server authority](../concepts/server-authority.md) |
| [Performance](https://create.roblox.com/docs/performance-optimization) | Design for weak phones, find the slow part, fix, watch | [performance](../concepts/performance.md), [streaming](../concepts/instance-streaming.md), [networking](../concepts/networking-optimisation.md) |
| [Data stores](https://create.roblox.com/docs/cloud-services/data-stores) | Limits, `UpdateAsync`, session locks, versions | [data stores](../concepts/data-stores.md), [memory stores](../concepts/memory-stores.md) |
| [Remote events](https://create.roblox.com/docs/scripting/events/remote) | Order, limits, what cannot be sent | [remotes](../concepts/remotes.md), [events](../concepts/events-and-signals.md) |
| [Scripting](https://create.roblox.com/docs/scripting/scheduler) | Scheduler, modules, attributes, parallel code | [task scheduler](../concepts/task-scheduler.md), [module scripts](../concepts/module-scripts.md), [parallel Luau](../concepts/parallel-luau.md) |
| [luau.org](https://luau.org/syntax) | Syntax, types, how the language is made fast | [Luau basics](../concepts/luau-basics.md), [Luau types](../concepts/luau-types.md), [metatables](../concepts/metatables-and-oop.md) |
| [UI](https://create.roblox.com/docs/ui/on-screen-containers), [input](https://create.roblox.com/docs/input) | Menus and controls for every device | [GUI building](../concepts/gui-building.md), [player input](../concepts/player-input.md) |
| [Physics](https://create.roblox.com/docs/physics/assemblies), [workspace](https://create.roblox.com/docs/workspace/collisions) | Assemblies, ownership, rays, camera | [physics](../concepts/physics.md), [raycasting](../concepts/raycasting.md), [CFrames](../concepts/cframe-and-vectors.md), [camera](../concepts/camera.md) |
| [Characters](https://create.roblox.com/docs/characters), [animation](https://create.roblox.com/docs/animation/using) | Tools, NPCs, paths, joints | [tools and humanoids](../concepts/tools-and-humanoids.md), [NPCs](../concepts/npcs-and-pathfinding.md), [animation](../concepts/animation.md) |
| [Audio](https://create.roblox.com/docs/audio), [environment](https://create.roblox.com/docs/environment) | The new audio objects, light and effects | [sound](../concepts/sound.md), [lighting and effects](../concepts/lighting-and-effects.md) |

## Not read

The full engine reference (every class and function) was used to look things up, not read from start to end. I also did not read the parts about avatars and the Marketplace, 3D modelling, education, or Open Cloud web services.
