# Chakra, the game

An original action RPG for Roblox, in Luau. This is milestone 1: a playable foundation.

![The hamlet](docs/images/hamlet.jpg)
![The first boss](docs/images/boss.jpg)
![The Drownwood](docs/images/forest.jpg)
![Kiln Breath, a fire art](docs/images/arts.jpg)

| Read | For |
|---|---|
| [Game Design Document](docs/GDD.md) | The whole game: world, lineages, combat, settlements, roadmap |
| [Technical architecture](docs/ARCHITECTURE.md) | Where scripts go, how they talk, security, adding content |

## Play it in Studio

**Easiest:** open the ready file `Chakra.rbxl` in Roblox Studio and press **Play**. It has everything. The first start takes a while, because the server builds the models.

**From this repository, with Rojo:** `rojo build game/default.project.json -o Chakra.rbxl`, or `rojo serve` while you work.

The motion clips, particle layers and cutscene camera are made by others and may not be passed on, so they are not in this public repository. They belong in `game/private/` (`Clips`, `Effects`, `CutsceneKit`). Without them the game runs, but bodies do not move their limbs.

## Publish it

1. *File > Publish to Roblox*.
2. *File > Experience Settings > Security > Allow Mesh / Image APIs*. Without this there is no map and no bodies.

## Turn on saving

*Experience Settings > Security > Enable Studio Access to API Services*, in a published place.

Until then the game says "Not saved", and progress is lost when you press Stop.

## Controls

| | Keyboard | Gamepad |
|---|---|---|
| Strike | Left mouse | X |
| Launcher | Space + strike, from the second hit | A + X |
| Heavy | R | Y |
| Feint | Right mouse, while a swing is raised | Down |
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

## Credits

- Fist motion clips by **fwjelaa** (FWJ Studios). Used with credit.
- Cutscene camera from **KomaCutscenes**.
- Particle layers collected by KomaCutscenes. They belong to the people who shared them; where known: MysticSlashOs, Vortexes, Tosic, FireBall OpenSource, Lightning, TornadoOs, Skyrim Healing, ereee, PortalOpenSource, lightningburst, yinandchang, Cinnamon, bloody orbs.
- Sounds: Pro Sound Effects and APM Music, from Roblox's licensed library.
- Models and map: made for this game with the roblox-map-builder skill.
