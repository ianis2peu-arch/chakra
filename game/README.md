# Chakra, the game

An original action RPG for Roblox, in Luau. This is milestone 1: a playable foundation.

![The first boss](docs/images/boss.jpg)

| Read | For |
|---|---|
| [Game Design Document](docs/GDD.md) | The whole game: world, lineages, combat, settlements, roadmap |
| [Technical architecture](docs/ARCHITECTURE.md) | Where scripts go, how they talk, security, adding content |

## Play it in Studio

**Easiest:** open a new Baseplate in Roblox Studio, and delete the baseplate and spawn. Then:

1. Turn on *File > Game Settings > Security > Allow HTTP Requests*. (The place must be saved to Roblox for this setting to show.)
2. Open the command bar with *View > Command Bar*.
3. Paste all of [`tools/sync.luau`](tools/sync.luau) and press Enter. This puts every script in its place.
4. Optional, to see the map while editing: `require(game.ServerScriptService.Server.WorldBuilder).build()`. Without it, the map is made when the game starts.
5. Press **Play**.

**With Rojo:** `rojo build game/default.project.json -o Chakra.rbxlx`, or `rojo serve` while you work.

## Turn on saving

1. *File > Publish to Roblox*.
2. *Game Settings > Security > Enable Studio Access to API Services*.

Until then the game says "Not saved", and progress is lost when you press Stop.

## Controls

| | Keyboard | Gamepad |
|---|---|---|
| Strike | Left mouse | X |
| Launcher | Space + strike, from the second hit | A + X |
| Heavy | R | Y |
| Block, perfect block | F | L1 |
| Dash | Q | B |
| Sprint | Left Shift | L3 |
| Arts | 1 to 5 | R1, R2, L2, right, left |
| Sense | J | Up |
| Menu | M | Select |

Touch devices get buttons on the right side.

## First ten minutes

Talk to Instructor Halvane, hit the straw men, touch the wheelstone, press M and spend your points. Then take *Quiet the Wood* from the board. At level 8 with 300 renown, Halvane gives you the rank trial. At level 10, look for the bell.

## Test tools (Studio only)

Press Play, switch to the server view, and use the command bar:

```lua
local me = game.Players:GetPlayers()[1]
game.ServerStorage.Dev:Invoke("Set", me, { Level = 10, Rank = 2, StatPoints = 60, ArtPoints = 12 })
game.ServerStorage.Dev:Invoke("Go", me, "BellArena")
```
