---
tags: [scripting, networking, performance]
---
# Networking optimisation

Everything the server changes goes to every player. Send less, and send it less often.

## In this order

1. **Do not send it.** Can the client work it out alone? Effects, tweens, sounds and NPC animations can run on the client.
2. **Send only changes.** One item was bought, so send that item and not the whole inventory.
3. **Send less often.** A position 10 to 20 times a second and smooth movement in between looks good.
4. **Send smaller data.** Only do this when you measured a problem.

## Patterns from the videos

- **Moving platforms and NPCs:** the server keeps only the goal. Each client moves its own copy. In one test this went from about 5 KB to 0.2 KB per second.
- **Attributes as state:** the server sets `Open = true` on a door, and the clients react. Players who join later get the right state too. A remote alone does not do this.
- **Shared clock:** `workspace:GetServerTimeNow()` lets all clients show the same moment. Send "starts at time T".
- **UnreliableRemoteEvent** for positions and effects that are old a moment later.
- **Buffers** pack numbers very small. A `u8` needs one byte.

## What costs a lot

- A server tween, or a server loop that moves parts every frame.
- A remote on every mouse movement.
- Making or removing a big map in one step. Do it in pieces.
- Sending to all players when only the near ones need it.

## Do not forget

- What only the client calculates cannot be trusted. Damage, money and "is it near" stay on the server. See [security](security.md).
- Measure first: Developer Console (F9), then Network.
- For fights with parries, send players to near servers. See [combat design](combat-design.md).
- Test with delay. Studio's Network Simulator (beta) adds latency and lost packets.

## Connects to
- [Remotes](remotes.md), [Performance](performance.md), [Physics](physics.md), [NPCs and pathfinding](npcs-and-pathfinding.md), [Tweening](tweening.md)

## Sources
- Videos: [Suphi Kaner](../sources/scripting-tutorials.md)
- Docs: [Improve performance](https://create.roblox.com/docs/performance-optimization/improve), [Network simulator](https://create.roblox.com/docs/studio/network-simulator)
