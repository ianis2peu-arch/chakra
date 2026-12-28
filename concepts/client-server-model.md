---
tags: [scripting, networking]
---
# Client-server model

Every Roblox game is one server plus one client per player. The server owns the truth. Clients draw the world, read input and ask for things.

## Where code and content live

| Container | Runs or visible on | Use |
|---|---|---|
| ServerScriptService | Server only | Game logic. Never replicates. |
| ServerStorage | Server only | Assets and modules clients must not see |
| ReplicatedStorage | Both | Shared modules, remotes. Everything here is downloaded at join. |
| ReplicatedFirst | Client, first | Loading screen only |
| StarterPlayerScripts | Client, once per join | Client systems |
| StarterCharacterScripts | Client, each spawn | Character-bound code |
| StarterGui | Client, copied to PlayerGui | Interface |

## Replication rules

- Instances and most property changes made on the server appear on all clients.
- Changes made on a client stay on that client. Main exceptions: the player's own character and any unanchored part whose **network ownership** the client holds. See [physics](physics.md).
- If something ever enters a replicated container, assume every client can see it, even when it is invisible, disabled or never required.
- LocalScripts and ModuleScripts that replicate can be decompiled. Never put server logic or secrets in ReplicatedStorage behind an `IsServer()` check.
- Passing a server-only instance through a remote arrives as `nil`.

## Do on the client

Visual effects, tweens, camera, sounds, NPC animation when there are many NPCs. Server-side tweens replicate every frame and look choppy. See [tweening](tweening.md) and [performance](performance.md).

## Decide on the server

Damage, currency, inventory, purchases, progress, teleports to restricted places. See [security](security.md).

## Connects to

[remotes](remotes.md) · [server authority](server-authority.md) · [instance streaming](instance-streaming.md) · [project structure](project-structure.md)

## Sources

- [Access control (docs)](https://create.roblox.com/docs/scripting/security/access-control), [Improve performance (docs)](https://create.roblox.com/docs/performance-optimization/improve)
