# Graph Report - chakra  (2026-12-28)

## Corpus Check
- Corpus is ~33,123 words - fits in a single context window. You may not need a graph.

## Summary
- 329 nodes · 979 edges · 10 communities
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- Luau and code structure
- Movement, physics and speed
- Game design, growth and money
- Saving data and services
- Timing, rays, camera and light
- Menus and GUI
- Characters, tools and NPCs
- Security and networking
- Player input
- Tags and attributes

## God Nodes (most connected - your core abstractions)
1. `Security` - 47 edges
2. `GUI building` - 39 edges
3. `Data stores` - 28 edges
4. `Luau basics` - 27 edges
5. `Physics` - 27 edges
6. `Performance` - 26 edges
7. `CFrames and vectors` - 25 edges
8. `Player input` - 25 edges
9. `Tools and humanoids` - 24 edges
10. `Networking optimisation` - 23 edges

## Surprising Connections (you probably didn't know these)
- `Vector3 (video)` --references--> `CFrames and vectors`  [EXTRACTED]
  sources/roblox-scripting-tutorials-2024.md → concepts/cframe-and-vectors.md
- `Progress bar (video)` --references--> `GUI building`  [EXTRACTED]
  sources/roblox-scripting-tutorials-2024.md → concepts/gui-building.md
- `Raycasting (video)` --references--> `Raycasting`  [EXTRACTED]
  sources/advanced-scripting-tutorials.md → concepts/raycasting.md
- `Kicking players (video)` --references--> `Security`  [EXTRACTED]
  sources/roblox-scripting-tutorials-2024.md → concepts/security.md
- `RunService (video)` --references--> `IsServer`  [EXTRACTED]
  sources/brawldev-advanced.md → concepts/client-server-model.md

## Hyperedges (group relationships)
- **Growth loop: core loop, onboarding, measure, improve** — concepts_core_loop, concepts_onboarding, concepts_analytics_and_kpis, concepts_experiments_and_configs, concepts_liveops [INFERRED 0.85]
- **Safe reward flow: input, remote, server check, save** — concepts_player_input, concepts_remotes, concepts_security, concepts_virtual_economy, concepts_data_stores [INFERRED 0.85]
- **Smooth world: server keeps state, client moves** — concepts_networking_optimisation, concepts_tweening, concepts_physics, concepts_client_server_model, concepts_npcs_and_pathfinding [INFERRED 0.85]

## Communities (10 total, 0 thin omitted)

### Community 0 - "Luau and code structure"
Cohesion: 0.07
Nodes (57): AddItem, CanCollide, Connect, Destroy, ReplicatedStorage, require, ServerScriptService, ServerStorage (+49 more)

### Community 1 - "Movement, physics and speed"
Cohesion: 0.09
Nodes (57): AlignOrientation, AlignPosition, Angles, Animator, ApplyImpulse, GetChildren, GetServerTimeNow, lookAt (+49 more)

### Community 2 - "Game design, growth and money"
Cohesion: 0.11
Nodes (49): GetUserSubscriptionStatusAsync, GetValue, PreloadAsync, PromptGamePassPurchaseFinished, UserOwnsGamePassAsync, AI workflows in Studio, Analytics and KPIs, Core loop (+41 more)

### Community 3 - "Saving data and services"
Cohesion: 0.09
Nodes (39): BindToClose, buffer, GetSortedAsync, NotProcessedYet, pcall, ProcessReceipt, PublishAsync, PurchaseGranted (+31 more)

### Community 4 - "Timing, rays, camera and light"
Cohesion: 0.10
Nodes (34): Blockcast, CFrame, ClockTime, CurrentCamera, deltaTime, Heartbeat, Instance, Lerp (+26 more)

### Community 5 - "Menus and GUI"
Cohesion: 0.12
Nodes (30): AutomaticCanvasSize, Changed, DisplayOrder, Enabled, GetPropertyChangedSignal, MouseButton1Click, ResetOnSpawn, Triggered (+22 more)

### Community 6 - "Characters, tools and NPCs"
Cohesion: 0.16
Nodes (21): Activated, AnimationController, CharacterAdded, Equipped, GetPlayerFromCharacter, Handle, MoveTo, MoveToFinished (+13 more)

### Community 7 - "Security and networking"
Cohesion: 0.20
Nodes (18): InvokeClient, IsServer, Parent, PromptProductPurchaseFinished, Client-server model, Remotes, Security, Server authority (+10 more)

### Community 8 - "Player input"
Cohesion: 0.20
Nodes (16): gameProcessed, HapticEffect, InputBegan, InputEnded, IsKeyDown, MoveDirection, PermissionPolicy, PreferredInput (+8 more)

### Community 9 - "Tags and attributes"
Cohesion: 0.36
Nodes (8): GetAttributeChangedSignal, GetInstanceAddedSignal, GetInstanceRemovedSignal, Tags and attributes, CollectionService (video), CollectionService (video), Attributes (video), On and off button (video)

## Knowledge Gaps
- **4 isolated node(s):** `Made on Roblox #1: 99 Nights in the Forest (video)`, `Made on Roblox #2: RIVALS (video)`, `Made on Roblox: Twin Atlas (Dragon Adventures) (video)`, `How to make players addicted to your Roblox game (Konner) (video)`
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 4 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `BrawlDev: Advanced Scripting` connect `Timing, rays, camera and light` to `Luau and code structure`, `Movement, physics and speed`, `Game design, growth and money`, `Saving data and services`, `Characters, tools and NPCs`, `Security and networking`, `Player input`, `Tags and attributes`?**
  _High betweenness centrality (0.178) - this node is a cross-community bridge._
- **What connects `Made on Roblox #1: 99 Nights in the Forest (video)`, `Made on Roblox #2: RIVALS (video)`, `Made on Roblox: Twin Atlas (Dragon Adventures) (video)` to the rest of the system?**
  _4 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Luau and code structure` be split into smaller, more focused modules?**
  _Cohesion score 0.06641604010025062 - nodes in this community are weakly interconnected._
- **Why does `Official Roblox and Luau docs` connect `Game design, growth and money` to `Luau and code structure`, `Movement, physics and speed`, `Saving data and services`, `Timing, rays, camera and light`, `Menus and GUI`, `Characters, tools and NPCs`, `Security and networking`, `Player input`?**
  _High betweenness centrality (0.155) - this node is a cross-community bridge._
- **Should `Movement, physics and speed` be split into smaller, more focused modules?**
  _Cohesion score 0.08521303258145363 - nodes in this community are weakly interconnected._
- **Why does `Security` connect `Security and networking` to `Luau and code structure`, `Movement, physics and speed`, `Game design, growth and money`, `Saving data and services`, `Timing, rays, camera and light`, `Menus and GUI`, `Characters, tools and NPCs`, `Player input`?**
  _High betweenness centrality (0.131) - this node is a cross-community bridge._
- **Should `Game design, growth and money` be split into smaller, more focused modules?**
  _Cohesion score 0.10714285714285714 - nodes in this community are weakly interconnected._