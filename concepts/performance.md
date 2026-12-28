---
tags: [scripting, performance]
---
# Performance

At 60 FPS you have **16.67 ms** per frame. Consistency matters more than the average: 59 fast frames and one 400 ms frame still feels broken.

## Who you are building for

From the docs: Android is roughly 65% of a typical game's players, and about 60% of those have 2–4 GB of RAM. Pick one weak phone as your baseline and test on it. The Studio emulator is wrong about memory, because Studio runs the server too.

Suggested ceiling for a weak device, from the docs example: under **1,000 draw calls** and **1,000,000 triangles**.

## Find the problem first

| Tool | Open with | Shows |
|---|---|---|
| Developer Console | F9 | memory, server heartbeat, ping, logs |
| MicroProfiler | Ctrl+Alt+F6 (the docs also list Ctrl+F6) | what ran in each frame |
| Render stats | Shift+F2 | draw calls, triangles |
| Scene Analysis | Studio, Window menu | which instances and scripts use memory |
| Performance dashboard | Creator Hub | live crash rate, memory and FPS |

MicroProfiler colours: orange means scripts, physics or animation were slowest; blue means rendering; red means waiting for the GPU. Wrap your own code in `debug.profilebegin("name")` and `debug.profileend()`.

## Usual causes and fixes

**Scripts**
- React to events instead of checking every frame.
- Split a 100 ms job into slices with `task.wait()`, or use [parallel Luau](parallel-luau.md).
- `--!native` can speed up number-heavy server scripts.

**Rendering**
- Same mesh ID and same texture are drawn in one call. Upload a mesh once and duplicate it. Importing a whole map at once gives every copy its own ID and breaks this.
- Avoid partial transparency, especially overlapping.
- Turn off `CastShadow` on small parts and `Shadows` on minor lights.
- RenderFidelity Automatic or Performance.

**Physics**
- Anchor everything that does not need to move.
- CollisionFidelity Box for small things; invisible parts as collision for big ones; Precise almost never.

**Humanoids**
- Expensive. Use AnimationController for static NPCs, disable unused states, animate on the client, pool instead of respawning. See [NPCs and pathfinding](npcs-and-pathfinding.md).

**Network**
- Tween on the client. Send changes, not state every frame. See [networking optimisation](networking-optimisation.md).

**Memory**
- [Instance streaming](instance-streaming.md) is the biggest single win.
- Texture memory follows pixels, not file size. 512×512 is enough for most things, 256 for small ones.
- Leaks: see [memory leaks](memory-leaks.md).

**Load time**
- Keep ReplicatedStorage and ReplicatedFirst small. Preload only the loading screen, main menu and spawn area, never the whole Workspace.

## Server numbers

Memory = 6.25 GiB + 100 MiB × highest player count reached. Stay under 50%. Heartbeat is capped at 60; lower means the server is behind, and everyone's ping rises.

## Sources

- [Performance optimization (docs)](https://create.roblox.com/docs/performance-optimization): design, identify, improve, monitor, MicroProfiler, scene analysis and test on hardware
