---
tags: [scripting, combat, character]
---
# Tools and humanoids

## Tool

- Put it in **StarterPack** to give it to everyone, or clone it into `player.Backpack`.
- One part must be called `Handle`. No part may be anchored, or the player gets stuck.
- No model needed, for example a spell: turn off `RequiresHandle`.
- Events: `Equipped`, `Unequipped`, `Activated` (a click or a tap).
- An equipped tool moves from the Backpack into the character. Look in **both** when you search for it.

## Humanoid

```lua
humanoid:TakeDamage(20)     -- a ForceField protects against this
humanoid.Health -= 20       -- this always works
humanoid.WalkSpeed = 24     -- 16 is normal
humanoid.Died:Connect(function() end)
```

- Find the player: `Players:GetPlayerFromCharacter(model)`. It is `nil` for an NPC.
- The character is new after every death. Connect again in `CharacterAdded`, and also handle a character that is already there.
- States such as Jumping, Swimming and Physics can be changed or turned off.

## A sword that is fair

1. The client plays the swing at once and tells the server "I swing".
2. The server checks: does the player hold the sword, is the cooldown over, are they alive?
3. The server looks for targets near the player with `workspace:GetPartBoundsInBox` and gives the damage.
4. Hit each target once per swing. Keep a table of who was hit.

`Touched` alone is weak. It fires many times, and exploiters can fake it. See [security](security.md).

The client can change its own `WalkSpeed`, so check the real movement on the server, or use [server authority](server-authority.md).

## Connects to
- [Animation](animation.md), [Raycasting](raycasting.md), [Player input](player-input.md), [Security](security.md), [NPCs and pathfinding](npcs-and-pathfinding.md)

## Sources
- Videos: [BrawlDev Advanced](../sources/brawldev-advanced.md), [Beginner scripting](../sources/beginners-scripting.md)
- Docs: [In-game tools](https://create.roblox.com/docs/players/tools), [Characters](https://create.roblox.com/docs/characters)
