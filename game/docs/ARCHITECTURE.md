# Chakra: technical architecture

How the first milestone is built, why, and where each script goes. For what the game is, read the [Game Design Document](GDD.md).

## 1. The idea in one picture

```mermaid
flowchart LR
  subgraph Client[Player's device]
    Controls -->|"Act: what was pressed"| Net1((remotes))
    Menus -->|"Request: may I?"| Net1
    Net2((remotes)) --> Store --> Hud & Menus & Creation
    Net2 --> Vfx & Poses
  end
  subgraph Server
    PlayerService --> CombatService
    MissionService --> EnemyService --> CombatService
    MissionService --> PlayerService --> DataService --> DS[(DataStore)]
  end
  Net1 --> PlayerService
  PlayerService & CombatService & MissionService --> Net2
  Shared[Shared: data and rules] -.-> Client & Server
```

- **The client says what it wants. The server decides what happened.** No message from the client contains damage, a target, a price or a reward.
- **Content is data.** A new art, enemy or contract is a new table entry. The server runs it by its `Kind`.
- **Rules are shared.** The menu greys out a button with the same function the server uses to refuse the request. Only the server's answer counts.
- **Choices are saved, results are computed.** The save holds "Vigor 30", never "Health 180", so a balance change reaches everybody.

## 2. Where each script goes in Studio

`tools/sync.luau` or Rojo puts everything in place. This is the result:

| In the repository | In Studio | Type |
|---|---|---|
| `src/shared/` | ReplicatedStorage > **Shared** | Folder of ModuleScripts |
| `src/server/` | ServerScriptService > **Server** | Script with ModuleScripts inside |
| `src/client/` | StarterPlayer > StarterPlayerScripts > **Client** | LocalScript with ModuleScripts inside |
| `src/tests/` | ServerStorage > **Tests** | ModuleScript |
| `src/kit/` | ServerStorage > **KitData** | The 3D models as packed text, written by the Blender build |
| `src/world/` | ServerStorage > **WorldData** | Ground heights and the place of every map piece |
| `private/` (not in this public repository) | ReplicatedStorage > **Clips**, **Effects**, **CutsceneKit** | Motion clips, particle layers, cutscene camera |
| made at start by `KitLoader` | ReplicatedStorage > **Kit** | Finished MeshParts, ready to clone |
| made by `WorldBuilder` | Workspace > **World**, Terrain, Lighting | Map |
| made at start by `Net` | ReplicatedStorage > **Remotes** | Five remotes |

Only two scripts start by themselves: **Server** and **Client**. They require the others.

### Shared

| Module | Job |
|---|---|
| `Config` | Every tuning number that is not content |
| `Net` | Creates or finds the remotes |
| `Kit` | Clones a 3D piece |
| `Looks` | Dresses an R6 skeleton in kit pieces: players, enemies, weapons |
| `Data/*` | Disciplines, Lineages, Creation, Weapons, Enemies, Missions, Ranks, Stats, Statuses, Reactions, Settlements |
| `Rules/Build` | Creation budget, stats, what may be learned |
| `Rules/Progression` | Levels, caps, mastery |
| `Rules/Traits` | When a lineage trait is active |
| `Rules/Available` | Who may take which contract |
| `Rules/Hit` | Hit shapes as plain math |

### Server

| Module | Job | Uses |
|---|---|---|
| `init` | Builds the models and the map, then starts everything in order | all |
| `KitLoader` | Turns the packed models into MeshParts, once | none |
| `DataService` | Load, save, session lock | none |
| `CombatService` | Every fight: actors, strikes, arts, effects, projectiles | Shared |
| `EnemyService` | Spawning, camps, thinking, boss phases | Combat |
| `PlayerService` | Creation, spawning, growth, menu requests | Combat, Data |
| `MissionService` | Contracts, steps, credit for kills | Combat, Enemy, Player |
| `WorldBuilder` | Makes terrain, places the pieces, invisible walls, lights and people | Kit |
| `Limiter` | Stops message floods | none |
| `DevTools` | Studio only: set level, move the player | Player |

Dependencies go one way. Combat knows nothing about contracts. It calls the functions in `Combat.OnDeath` and `Combat.OnHit`, and other services add theirs.

### Client

| Module | Job |
|---|---|
| `Store` | The last state from the server. Screens listen to it |
| `Controls` | Keyboard, gamepad and touch. Answers at once with motion |
| `Poses` | Plays motion clips on the joints: stand, run, strikes, dodges, reactions, hit stop |
| `Fx` | Building blocks: shard meshes, particle layers, blade trails, afterimages, camera |
| `Vfx` | Which effect belongs to which event |
| `Sounds` | Every sound: layers, takes, music by situation |
| `Cutscene` | Boss intro, rank-up, the breath before an ultimate |
| `Hud` | Everything visible during play |
| `Menus` | The seven-tab window |
| `Creation` | The character creation stage |
| `Ui` | Colours, fonts, panel, button, bar |

## 3. How the scripts talk

| Remote | Direction | Used for | Contents |
|---|---|---|---|
| `Act` (event) | client to server | Fighting | A name, and at most a direction, a slot number or on/off |
| `Request` (function) | client to server | Menus | A name and ids. Returns ok and a reason |
| `State` (event) | server to one client | Character sheet and contract | The whole character. Many changes in one frame become one message |
| `Push` (event) | server to one client | Things that must arrive | Cooldown, knockback, level, contract result |
| `Fx` (unreliable event) | server to players near it | Things that are only looks | Poses, hits, warnings |

Health bars, guard, Flow and effects travel as **attributes** on the character, rounded, ten times a second at most.

**One strike, step by step**

1. You click. `Controls` turns you, plays the pose, and sends `Act "Light"`.
2. The server checks: message rate, alive, not stunned, not in another action, chain timing.
3. After the windup the server tests a box in front of *its own* copy of your character.
4. For each target it checks evade, parry, block, traits, reactions and guard, in that order.
5. It applies damage and sends `Fx "Hit"`. Sparks and numbers appear.

If step 2 or 3 fails, you saw a swing and nothing else happened.

## 4. Security

| Attack | Answer |
|---|---|
| Send fake damage or targets | There is no such message |
| Attack faster | Timing is kept on the server. Extra presses are ignored |
| Flood the server | Token buckets: 25 acts and 6 requests a second |
| Send broken values (NaN, tables, huge numbers) | Type and range checks before use |
| Learn, buy or spend without the means | `Rules` checks on the server |
| Pick a lineage that was not rolled | The rolls are kept on the server |
| Accept or buy from far away | The server measures the distance |
| Teleport | More than 60 studs in half a second is undone |
| Copy progress with two servers | Session lock on the save |
| Lose progress when data stores fail | A save that did not load is never written. The player is asked to rejoin |

**What is still open.** Roblox lets each client move its own body. A cheater can therefore ignore knockback, or run somewhat faster than allowed, below the teleport limit. They cannot attack while stunned. Roblox's *Server Authority* mode closes this gap. It is a Workspace setting that must be chosen in Studio, and it changes how movement code is written, so it is the first technical task of milestone 2.

## 5. Models and motion without uploads

- The models are made in Blender by script, packed as text, and turned into MeshParts by the **server** when it starts. Clients receive finished meshes. A client that builds them itself runs out of its mesh memory.
- Clips are written on the joints every frame by the client. That allows speeding up, freezing (hit stop) and blending at any moment. The server knows only times: windup, extra cuts, recovery.
- A published game needs *Experience Settings > Security > Allow Mesh / Image APIs*. Without it the models cannot be made.

## 6. Scale

- **Hits are math, not physics.** Loops over the fighters are cheaper than physics queries at this size, and do not depend on animation.
- **Enemies think 8 times a second**, and camps exist only when a player is near.
- **Effects go only to players near them**, on an unreliable channel.
- **The map streams.** Only waypoint markers and contract objects are always present.

The design target is 40 players and about 60 active enemies in a server. **This was not load-tested.** One player was tested. The first number to watch is the server's heartbeat time in the MicroProfiler.

## 7. Adding content

| To add | Edit | Code needed |
|---|---|---|
| An art | `Data/Disciplines` | None, if it fits a Kind: Cone, Burst, Projectile, Dash, Ward, Zone |
| A lineage | `Data/Lineages`. Weights must add up to 100 | None, if the trait condition exists |
| A contract | `Data/Missions`, and its id in `ORDER` in `Menus` | None, if the step kinds fit |
| A weapon | `Data/Weapons`, its parts in `Looks`, and the list in `Menus` | None |
| An enemy | `Data/Enemies`, its body in `Looks` | None |
| A place | `WorldBuilder`: a `marker(...)` | A little |

Then run the checks. They catch wrong ids, missing numbers and odds that do not add up.

## 8. Tests

| Test | How | Last result |
|---|---|---|
| Rules and content, 11 checks | Command bar: `print(require(game.ServerStorage.Tests)())` | 11 passed |
| Saving, against a pretend data store | `tests-offline/save.luau` with a Luau runner | Passed |
| Whole game, current version | Driven in Studio with one player: creation, menu, respawn, all five weapons, arts of five forces, block, parry, feint, the trial with its rank-up scene, and The Drowned Bell from the board to the reward | Worked after fixes |
| Missions, first version | First Light, Quiet the Wood and waves 1 to 3 of Hold the Stone. Their code did not change, the map and models did | Worked then |

**Not tested:** two or more players, real data stores, phones and gamepads, load, the arts of Gale beyond Upturn, how the sounds are mixed, the last wave of Hold the Stone, and the ends of Lamp Oil, Who Rang It? and Empty Armour.

## 9. Known shortcuts

- Enemies walk straight at you and sidestep obstacles. Indoor areas will need `PathfindingService`.
- The models are built again at every server start, which takes a while. Uploading them once as assets removes the wait and the security setting.
- Without the files of `private/` the game runs, but bodies do not move their limbs, and scenes and particle layers are missing.
