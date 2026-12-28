---
tags: [scripting, performance, networking]
---
# Instance streaming

The game sends each player only the part of the map near them. This saves memory and makes joining faster. It is on by default in new places.

## Settings from the docs (on Workspace, in Studio only)

| Setting | Advice |
|---|---|
| StreamingMinRadius | keep 64 |
| StreamingTargetRadius | keep 1024 |
| ModelStreamingBehavior | Improved |
| StreamOutBehavior | Opportunistic, frees memory early |
| StreamingIntegrityMode | PauseOutsideLoadedArea |

## What it changes for scripts

A part on the server may not exist on the client **yet**, or may go away again.

```lua
-- breaks when the house is far away
local door = workspace.House.Door

-- must have it: wait
local house = workspace:WaitForChild("House")

-- can work without it: check
local house = workspace:FindFirstChild("House")
if house then end
```

- Set a model's `ModelStreamingMode` to **Atomic** if a script needs all its parts together. You still wait for the model itself.
- **Persistent** models are always there. Use this for very few things, because they always use memory.
- A remote can arrive before the part it talks about. Send the position or an id as well.
- React to things that come and go with [tags](collection-service-and-attributes.md): `GetInstanceAddedSignal` and `GetInstanceRemovedSignal`.
- A client [raycast](raycasting.md) cannot hit something that is not loaded.
- Only Workspace streams. Things in ReplicatedStorage always load.

## Before a teleport inside the map

Call `player:RequestStreamAroundAsync(position)` on the server first, so the player does not land in an empty area.

## Far away things

Set `Model.LevelOfDetail` to SLIM. The model then has a light copy that you see from far away. Keep each model small, about 64 studs.

## Connects to
- [Performance](performance.md), [Client-server model](client-server-model.md), [Raycasting](raycasting.md), [NPCs and pathfinding](npcs-and-pathfinding.md)

## Sources
- Videos: [Suphi Kaner](../sources/scripting-tutorials.md)
- Docs: [Streaming](https://create.roblox.com/docs/workspace/streaming), [Techniques](https://create.roblox.com/docs/workspace/streaming/techniques), [SLIM](https://create.roblox.com/docs/workspace/streaming/slim)
