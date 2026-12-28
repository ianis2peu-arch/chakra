# Graph Report - chakra  (2026-12-28)

## Corpus Check
- Corpus is ~37,489 words - fits in a single context window. You may not need a graph.

## Summary
- 339 nodes · 1028 edges · 11 communities
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- Security, networking and movement
- Game design, growth and game study
- Saving data and services
- Luau and code structure
- Timing, camera and light
- Menus and GUI
- Characters, tools and NPCs
- Rays and CFrames
- Player input
- Money
- Tags and attributes

## God Nodes (most connected - your core abstractions)
1. `Security` - 49 edges
2. `GUI building` - 39 edges
3. `Data stores` - 29 edges
4. `Luau basics` - 27 edges
5. `Physics` - 27 edges
6. `Performance` - 26 edges
7. `CFrames and vectors` - 25 edges
8. `Networking optimisation` - 25 edges
9. `Player input` - 25 edges
10. `Tools and humanoids` - 25 edges

## Surprising Connections (you probably didn't know these)
- `Progress bar (video)` --references--> `GUI building`  [EXTRACTED]
  sources/roblox-scripting-tutorials-2024.md → concepts/gui-building.md
- `Raycasting (video)` --references--> `Raycasting`  [EXTRACTED]
  sources/advanced-scripting-tutorials.md → concepts/raycasting.md
- `Kicking players (video)` --references--> `Security`  [EXTRACTED]
  sources/roblox-scripting-tutorials-2024.md → concepts/security.md
- `RunService (video)` --references--> `IsServer`  [EXTRACTED]
  sources/brawldev-advanced.md → concepts/client-server-model.md
- `Flying Physics (video)` --references--> `MoveDirection`  [EXTRACTED]
  sources/scripting-tutorials.md → concepts/player-input.md

## Hyperedges (group relationships)
- **Growth loop: core loop, onboarding, measure, improve** — concepts_core_loop, concepts_onboarding, concepts_analytics_and_kpis, concepts_experiments_and_configs, concepts_liveops [INFERRED 0.85]
- **Safe reward flow: input, remote, server check, save** — concepts_player_input, concepts_remotes, concepts_security, concepts_virtual_economy, concepts_data_stores [INFERRED 0.85]
- **Smooth world: server keeps state, client moves** — concepts_networking_optimisation, concepts_tweening, concepts_physics, concepts_client_server_model, concepts_npcs_and_pathfinding [INFERRED 0.85]

## Communities (11 total, 0 thin omitted)

### Community 0 - "Security, networking and movement"
Cohesion: 0.09
Nodes (58): AlignOrientation, Animator, ApplyImpulse, GetChildren, GetServerTimeNow, GetValue, InvokeClient, IsServer (+50 more)

### Community 1 - "Game design, growth and game study"
Cohesion: 0.12
Nodes (49): AI workflows in Studio, Analytics and KPIs, Calamity player guide, Character builds, Combat design, Core loop, Discovery and growth, Experiments and configs (+41 more)

### Community 2 - "Saving data and services"
Cohesion: 0.08
Nodes (46): BindToClose, buffer, CanCollide, GetSortedAsync, pcall, PublishAsync, ReplicatedStorage, require (+38 more)

### Community 3 - "Luau and code structure"
Cohesion: 0.08
Nodes (42): AddItem, Connect, Destroy, Vector3, WaitForChild, Debugging, Events and signals, Luau basics (+34 more)

### Community 4 - "Timing, camera and light"
Cohesion: 0.10
Nodes (35): AlignPosition, CFrame, ClockTime, CurrentCamera, deltaTime, Heartbeat, Lerp, OutdoorAmbient (+27 more)

### Community 5 - "Menus and GUI"
Cohesion: 0.12
Nodes (30): AutomaticCanvasSize, Changed, DisplayOrder, Enabled, GetPropertyChangedSignal, MouseButton1Click, ResetOnSpawn, Triggered (+22 more)

### Community 6 - "Characters, tools and NPCs"
Cohesion: 0.16
Nodes (21): Activated, AnimationController, CharacterAdded, Equipped, GetPlayerFromCharacter, Handle, MoveTo, MoveToFinished (+13 more)

### Community 7 - "Rays and CFrames"
Cohesion: 0.18
Nodes (19): Angles, Blockcast, Instance, lookAt, LookVector, Normal, PivotTo, RightVector (+11 more)

### Community 8 - "Player input"
Cohesion: 0.20
Nodes (16): gameProcessed, HapticEffect, InputBegan, InputEnded, IsKeyDown, MoveDirection, PermissionPolicy, PreferredInput (+8 more)

### Community 9 - "Money"
Cohesion: 0.25
Nodes (14): GetUserSubscriptionStatusAsync, NotProcessedYet, ProcessReceipt, PromptGamePassPurchaseFinished, PromptProductPurchaseFinished, PurchaseGranted, PurchaseId, UserOwnsGamePassAsync (+6 more)

### Community 10 - "Tags and attributes"
Cohesion: 0.39
Nodes (9): GetAttributeChangedSignal, GetInstanceAddedSignal, GetInstanceRemovedSignal, Tags and attributes, Instance streaming, CollectionService (video), CollectionService (video), Attributes (video) (+1 more)

## Knowledge Gaps
- **4 isolated node(s):** `Made on Roblox #1: 99 Nights in the Forest (video)`, `Made on Roblox #2: RIVALS (video)`, `Made on Roblox: Twin Atlas (Dragon Adventures) (video)`, `How to make players addicted to your Roblox game (Konner) (video)`
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 4 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `BrawlDev: Advanced Scripting` connect `Timing, camera and light` to `Security, networking and movement`, `Game design, growth and game study`, `Saving data and services`, `Luau and code structure`, `Characters, tools and NPCs`, `Rays and CFrames`, `Player input`, `Money`, `Tags and attributes`?**
  _High betweenness centrality (0.170) - this node is a cross-community bridge._
- **What connects `Made on Roblox #1: 99 Nights in the Forest (video)`, `Made on Roblox #2: RIVALS (video)`, `Made on Roblox: Twin Atlas (Dragon Adventures) (video)` to the rest of the system?**
  _4 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Security, networking and movement` be split into smaller, more focused modules?**
  _Cohesion score 0.08590441621294616 - nodes in this community are weakly interconnected._
- **Why does `Official Roblox and Luau docs` connect `Game design, growth and game study` to `Security, networking and movement`, `Saving data and services`, `Luau and code structure`, `Timing, camera and light`, `Menus and GUI`, `Characters, tools and NPCs`, `Rays and CFrames`, `Player input`, `Money`, `Tags and attributes`?**
  _High betweenness centrality (0.152) - this node is a cross-community bridge._
- **Should `Game design, growth and game study` be split into smaller, more focused modules?**
  _Cohesion score 0.12074829931972789 - nodes in this community are weakly interconnected._
- **Why does `Security` connect `Security, networking and movement` to `Game design, growth and game study`, `Saving data and services`, `Menus and GUI`, `Characters, tools and NPCs`, `Rays and CFrames`, `Player input`, `Money`?**
  _High betweenness centrality (0.137) - this node is a cross-community bridge._
- **Should `Saving data and services` be split into smaller, more focused modules?**
  _Cohesion score 0.08309178743961353 - nodes in this community are weakly interconnected._