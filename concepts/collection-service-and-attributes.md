---
tags: [concept, scripting]
---
# Tags and attributes

**Tags** say what a thing *is*. **Attributes** hold its *settings*. Together they let one script run a hundred kill bricks.

```lua
local CollectionService = game:GetService("CollectionService")

local function setUp(part)
	part.Touched:Connect(function(hit)
		local humanoid = hit.Parent:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid:TakeDamage(part:GetAttribute("Damage") or 100)
		end
	end)
end

CollectionService:GetInstanceAddedSignal("KillBrick"):Connect(setUp)
for _, part in CollectionService:GetTagged("KillBrick") do
	setUp(part)
end
```
- Handle **both** the ones that exist and the ones that come later. With [streaming](instance-streaming.md) on the client, things come and go all the time.
- Clean up in `GetInstanceRemovedSignal`. See [memory leaks](memory-leaks.md).
- Attributes hold numbers, strings, booleans, vectors, colors and similar. Not tables and not functions. For those use a [module](module-scripts.md).
- The server's attributes replicate to clients. A client's change does not go back.
- Listen with `GetAttributeChangedSignal("Name")`.
- Do not count on a property change arriving before a remote fired after it. Order is only kept for changes of the same kind.
- Attributes replace most old `IntValue` and `BoolValue` objects from older tutorials. `leaderstats` still needs value objects.

## Connects to
- [Module scripts](module-scripts.md), [Events and signals](events-and-signals.md), [Instance streaming](instance-streaming.md), [Project structure](project-structure.md)

## Sources
- [Attributes](https://create.roblox.com/docs/scripting/attributes), [CollectionService](https://create.roblox.com/docs/reference/engine/classes/CollectionService)
