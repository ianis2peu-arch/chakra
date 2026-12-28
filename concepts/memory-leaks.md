---
tags: [scripting, performance]
---
# Memory leaks

Servers live for days, so a small leak per player becomes a crash.

## Causes

1. **Connections that never disconnect.** The connection keeps the function and everything it uses alive. `Destroy()` cleans up an instance's connections, but a leaving Player and their character are not destroyed by default.
2. **Tables that only grow**, such as `data[player] = {}` with no removal.
3. **Animations** kept alive after their model is gone.

## Fixes

```lua
Players.PlayerRemoving:Connect(function(player)
	playerData[player] = nil
end)
```

- Turn on `Workspace.PlayerCharacterDestroyBehavior`.
- Use `:Once()` when you need an event one time.
- `Destroy()` things instead of parenting them to `nil`.
- Keep connections in a list and clean them together when the owner goes away.

## Spotting one

In the Developer Console memory tab, watch **LuaHeap**, **InstanceCount** and **PlaceScriptMemory**. A line that only rises is a leak. Studio's Scene Analysis has an *Unparented instances* view that names the script holding on.

## Connects to

[events and signals](events-and-signals.md) · [performance](performance.md) · [debugging](debugging.md)

## Sources

- [Improve performance (docs)](https://create.roblox.com/docs/performance-optimization/improve), [Scene Analysis (docs)](https://create.roblox.com/docs/performance-optimization/scene-analysis)
