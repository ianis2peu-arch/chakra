---
tags: [concept, scripting, performance]
---
# Task scheduler

Decides what runs when, inside every frame.

## The task library
| Call | Does |
|---|---|
| `task.wait(s)` | pause this thread, returns the real time waited |
| `task.spawn(f, ...)` | run now, beside the current code |
| `task.defer(f, ...)` | run at the end of the current step |
| `task.delay(s, f, ...)` | run later |
| `task.cancel(thread)` | stop a waiting thread |

`wait()`, `spawn()` and `delay()` are old and slower. Most videos before 2021 use them. Replace them one for one.

## Order in one frame
1. `PreRender` (old name `RenderStepped`), client only: camera and things that must match the picture. Keep it tiny.
2. `PreSimulation` (`Stepped`): just before physics. Apply forces here.
3. Physics runs.
4. `PostSimulation` (`Heartbeat`): after physics. Most game logic.

Always multiply by `dt`, so that speed is the same at 30 and 240 frames a second.

## Habits
- Every endless loop needs a wait.
- Prefer an [event](events-and-signals.md) over checking again and again.
- Spread big work over frames: do some, then `task.wait()`.
- Code with a wait can wake up in a changed world. The player may have left. Check again after the wait.
- `coroutine` gives finer control (`create`, `resume`, `yield`). For most work `task` is enough, and it shows errors properly.

## Debounce
Touch events fire many times. Remember that a thing is on cooldown, per player if needed:
```lua
local busy = {}
part.Touched:Connect(function(hit)
	local player = Players:GetPlayerFromCharacter(hit.Parent)
	if not player or busy[player] then return end
	busy[player] = true
	giveCoin(player)
	task.wait(1)
	busy[player] = nil
end)
```

## Connects to
- [Events and signals](events-and-signals.md), [Performance](performance.md), [Parallel Luau](parallel-luau.md), [Camera](camera.md)

## Sources
- [BrawlDev Advanced](../sources/brawldev-advanced.md), [Beginner's scripting](../sources/beginners-scripting.md)
- [Schedule code](https://create.roblox.com/docs/scripting/scheduler), [Debounce patterns](https://create.roblox.com/docs/scripting/debounce)
