---
tags: [home]
---
# Roblox knowledge map

Start here. Every note is short, links to related notes, and names its sources. For the picture, open [Roblox map](<Roblox map.canvas>) in Obsidian.

## If you only read five

1. [Core loop](concepts/core-loop.md): what the player does again and again
2. [Client-server model](concepts/client-server-model.md): why your change does not show for others
3. [Security](concepts/security.md): never trust the client
4. [Data stores](concepts/data-stores.md): do not lose player progress
5. [Onboarding](concepts/onboarding.md): most players leave in the first minutes

## 1. Plan the game

Decide what is fun and for whom, before you build much.

- [Roblox audience and platform](concepts/roblox-audience-and-platform.md)
- [Core loop](concepts/core-loop.md)
- [Prototyping and playtesting](concepts/prototyping-and-playtesting.md)
- [Onboarding](concepts/onboarding.md)
- [Progression and goals](concepts/progression-and-goals.md)
- [Quests and missions](concepts/quests-and-missions.md)
- [Character builds](concepts/character-builds.md)
- [Virtual economy](concepts/virtual-economy.md)
- [UI and UX design](concepts/ui-ux-design.md)

## 2. Learn to script

The language and how a project is organised.

- [Luau basics](concepts/luau-basics.md)
- [Tables and loops](concepts/tables-and-loops.md)
- [Events and signals](concepts/events-and-signals.md)
- [Module scripts](concepts/module-scripts.md)
- [Metatables and OOP](concepts/metatables-and-oop.md)
- [Luau types](concepts/luau-types.md)
- [Task scheduler](concepts/task-scheduler.md)
- [Project structure](concepts/project-structure.md)
- [Tags and attributes](concepts/collection-service-and-attributes.md)
- [Debugging](concepts/debugging.md)

## 3. Client, server and safety

Who decides what, and how to stop cheating.

- [Client-server model](concepts/client-server-model.md)
- [Remotes](concepts/remotes.md)
- [Security](concepts/security.md)
- [Server authority](concepts/server-authority.md)
- [Data stores](concepts/data-stores.md)
- [Memory stores and other cloud storage](concepts/memory-stores.md)
- [Teleport and messaging](concepts/teleport-and-messaging.md)

## 4. Build the gameplay

The parts players see and touch.

- [GUI building](concepts/gui-building.md)
- [Player input](concepts/player-input.md)
- [Tools and humanoids](concepts/tools-and-humanoids.md)
- [Combat design](concepts/combat-design.md)
- [NPCs and pathfinding](concepts/npcs-and-pathfinding.md)
- [Physics](concepts/physics.md)
- [CFrames and vectors](concepts/cframe-and-vectors.md)
- [Raycasting](concepts/raycasting.md)
- [Camera](concepts/camera.md)

## 5. Make it feel good

Movement, sound and light.

- [Tweening](concepts/tweening.md)
- [Animation](concepts/animation.md)
- [Sound](concepts/sound.md)
- [Lighting and effects](concepts/lighting-and-effects.md)

## 6. Make it fast

Most players use a phone.

- [Performance](concepts/performance.md)
- [Networking optimisation](concepts/networking-optimisation.md)
- [Instance streaming](concepts/instance-streaming.md)
- [Memory leaks](concepts/memory-leaks.md)
- [Parallel Luau](concepts/parallel-luau.md)

## 7. Launch, earn and grow

What to do when real players arrive.

- [Analytics and KPIs](concepts/analytics-and-kpis.md)
- [Experiments and configs](concepts/experiments-and-configs.md)
- [Discovery and growth](concepts/discovery-and-growth.md)
- [LiveOps](concepts/liveops.md)
- [Monetization](concepts/monetization.md)
- [Season pass](concepts/season-pass.md)
- [AI workflows in Studio](concepts/ai-workflows.md)

## 8. Game study: Calamity

One big new game, seen from the player side.

- [Calamity player guide](concepts/calamity-guide.md)

## I have a problem

| Problem | Read |
|---|---|
| Players leave quickly | [Onboarding](concepts/onboarding.md), [Core loop](concepts/core-loop.md), [Analytics and KPIs](concepts/analytics-and-kpis.md) |
| Nobody finds my game | [Discovery and growth](concepts/discovery-and-growth.md), [Roblox audience and platform](concepts/roblox-audience-and-platform.md) |
| Progress is lost or items are copied | [Data stores](concepts/data-stores.md), [Security](concepts/security.md) |
| Exploiters give themselves money | [Security](concepts/security.md), [Remotes](concepts/remotes.md) |
| It lags on phones | [Performance](concepts/performance.md), [Instance streaming](concepts/instance-streaming.md), [Networking optimisation](concepts/networking-optimisation.md) |
| It gets slower over time | [Memory leaks](concepts/memory-leaks.md), [Debugging](concepts/debugging.md) |
| My menu looks wrong on phones | [GUI building](concepts/gui-building.md), [UI and UX design](concepts/ui-ux-design.md) |
| A script does nothing | [Debugging](concepts/debugging.md), [Client-server model](concepts/client-server-model.md) |
| Moving things look jerky | [Tweening](concepts/tweening.md), [Physics](concepts/physics.md), [Networking optimisation](concepts/networking-optimisation.md) |
| Fights feel unfair | [Combat design](concepts/combat-design.md), [Server authority](concepts/server-authority.md) |
| All players make the same build | [Character builds](concepts/character-builds.md) |
| Players do not buy anything | [Monetization](concepts/monetization.md), [Virtual economy](concepts/virtual-economy.md) |

## Sources

- [Level Up series (Roblox Creators)](sources/level-up-essentials.md): 8 videos
- [Roblox staff sessions and explainers](sources/roblox-staff-sessions.md): 7 videos
- [Developer stories and growth videos](sources/developer-stories.md): 5 videos
- [TheDevKing: Beginner's Roblox Scripting](sources/beginners-scripting.md): 19 videos
- [AlvinBlox: Roblox Scripting Tutorials 2024](sources/roblox-scripting-tutorials-2024.md): 28 videos
- [BrawlDev: GUI](sources/brawldev-gui.md): 16 videos
- [BrawlDev: Advanced Scripting](sources/brawldev-advanced.md): 37 videos
- [GnomeCode: Advanced Scripting Tutorials](sources/advanced-scripting-tutorials.md): 9 videos
- [GnomeCode: Saving Player Data](sources/saving-player-data.md): 2 videos
- [Suphi Kaner: Scripting Tutorials](sources/scripting-tutorials.md): 39 videos
- [Calamity player videos](sources/calamity-videos.md): 6 videos
- [Official Roblox and Luau docs](sources/roblox-docs.md)

## Graph

- [Graph report](graphify-out/GRAPH_REPORT.md): the most connected ideas
- `graphify-out/graph.html`: open it in a browser
