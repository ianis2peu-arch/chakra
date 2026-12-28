---
tags: [scripting]
---
# Events and signals

Roblox code is event-driven: you say what should happen when something occurs, instead of checking every frame.

```lua
local connection = part.Touched:Connect(function(hit) end)
connection:Disconnect()
part.Touched:Once(function(hit) end)   -- one time, then disconnects itself
local hit = part.Touched:Wait()        -- pause this thread until it fires
```

## Same-side messages

- **BindableEvent**: one way, does not yield, several listeners in no fixed order.
- **BindableFunction**: returns a value, yields, only the last callback assigned counts. With no callback the caller waits forever.
- A [module script](module-scripts.md) is often simpler than either.
- Arguments follow the same rules as [remotes](remotes.md): tables are copied, metatables lost, mixed keys unsafe.

## Deferred mode

`Workspace.SignalBehavior = Deferred` is the recommended setting and what the templates use. Handlers run at the next resumption point instead of in the middle of your line. Consequences:

- Do not set a flag in a handler and read it on the next line.
- In `Destroying`, the instance has already been destroyed.
- Use `:Once()` instead of "disconnect inside the handler".
- Events that trigger each other stop at a depth of 10.

## Connects to

[memory leaks](memory-leaks.md) · [task library and scheduler](task-scheduler.md) · [remotes](remotes.md)

## Sources

- [Events (docs)](https://create.roblox.com/docs/scripting/events), [Bindable events](https://create.roblox.com/docs/scripting/events/bindable), [Deferred events](https://create.roblox.com/docs/scripting/events/deferred)
