---
tags: [concept, scripting, performance]
---
# Parallel Luau

Runs script work on several CPU cores. Use it for much **calculation** with little change to the world: hit checks, terrain generation, many NPC decisions.

## How
1. Put the script under an `Actor`.
2. `task.desynchronize()` moves to the parallel phase. There you may read most things and calculate.
3. `task.synchronize()` moves back. Only here may you change instances.

```lua
RunService.Heartbeat:ConnectParallel(function()
	local target = findTarget()  -- heavy, read only
	task.synchronize()
	npc.Humanoid:MoveTo(target)  -- changes the world
end)
```

## Rules
- Scripts in **one** actor never run at the same time as each other. You need many actors, often more than there are cores (the docs give 64 as reasonable for hit checks).
- `require` before you desynchronize. It is not allowed in parallel.
- Each actor has its own copy of a module's state.
- Share data with `Actor:SendMessage` and `BindToMessageParallel`, or with a `SharedTable`.
- Check the *thread safety* tag of each API in the reference. No tag means unsafe.
- One very long calculation still blocks the frame. Cut it into pieces.

Measure first. If the MicroProfiler does not show script time as the problem, this only adds complexity.

## Connects to
- [Performance](performance.md), [Task scheduler](task-scheduler.md), [NPCs and pathfinding](npcs-and-pathfinding.md), [Raycasting](raycasting.md)

## Sources
- [Parallel Luau docs](https://create.roblox.com/docs/scripting/multithreading)
