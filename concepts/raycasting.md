---
tags: [scripting, combat]
---
# Raycasting

Send an invisible line and ask what it hits first. Use it for guns, ground checks, line of sight and placing objects.

```lua
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = { character }   -- do not hit yourself

local direction = (target - origin).Unit * 200      -- 200 studs long
local result = workspace:Raycast(origin, direction, params)
if result then
	print(result.Instance, result.Position, result.Normal, result.Distance)
end
```

- The second value is a **direction with a length**, not the end point. From A to B it is `B - A`.
- The longest ray is 15,000 studs.
- `result` is `nil` when nothing was hit. Always check.
- `Normal` points straight out of the surface. Use it to put a sign flat on a wall.
- A part with `CanQuery = false` is ignored.
- For a thick ray use `Spherecast` or `Blockcast`.

## From the mouse

```lua
local pos = UserInputService:GetMouseLocation()
local ray = workspace.CurrentCamera:ViewportPointToRay(pos.X, pos.Y)
local result = workspace:Raycast(ray.Origin, ray.Direction * 500, params)
```

This works better than `player:GetMouse()`, because you choose what to ignore. For a touch, use the position from the input object.

## A gun that is fair

1. The client shoots at once for the picture and sound, and sends the direction.
2. The server checks: is the player alive, holding the gun, not too fast, with ammo, and is the origin near their character?
3. The server makes its own ray and gives the damage.

Never accept "I hit player X for 100" from a client. See [security](security.md).

## Traps

- With [streaming](instance-streaming.md) the client cannot hit parts that are not loaded.
- Make a new filter list, or empty the old one. A list that only grows is a [memory leak](memory-leaks.md).

## Connects to
- [CFrames and vectors](cframe-and-vectors.md), [Security](security.md), [Tools and humanoids](tools-and-humanoids.md)

## Sources
- Videos: [BrawlDev Advanced](../sources/brawldev-advanced.md)
- Docs: [Raycasting](https://create.roblox.com/docs/workspace/raycasting)
