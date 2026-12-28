---
tags: [scripting, npc]
---
# NPCs and pathfinding

`Humanoid:MoveTo(point)` walks straight, also into a wall. `PathfindingService` finds a way around.

```lua
local path = PathfindingService:CreatePath({
	AgentRadius = 2, AgentHeight = 5, AgentCanJump = true,
	Costs = { Water = 20, Lava = math.huge },  -- Lava is the Label of a PathfindingModifier
})

local ok = pcall(function() path:ComputeAsync(root.Position, goal) end)
if ok and path.Status == Enum.PathStatus.Success then
	for _, waypoint in path:GetWaypoints() do
		if waypoint.Action == Enum.PathWaypointAction.Jump then humanoid.Jump = true end
		humanoid:MoveTo(waypoint.Position)
		if not humanoid.MoveToFinished:Wait() then break end  -- stuck, calculate again
	end
end
```

- Limits: 3,000 studs in a straight line and 20,000 nodes. Big mazes can fail early.
- `path.Blocked` tells you that something is in the way. Calculate again if the block is **ahead**.
- `MoveTo` gives up after 8 seconds. Then `MoveToFinished` sends `false`.
- A **PathfindingModifier** makes a zone expensive, forbidden, or passable like a door. A **PathfindingLink** connects two places, such as with a boat.

## An enemy that hunts

1. A few times a second, find the nearest living player in range.
2. Can it see them? Use a [raycast](raycasting.md). If yes, walk straight. This is cheap.
3. If no, use pathfinding. Do it again only when the target moved some studs.
4. Near enough: attack with a cooldown, on the server.

## Many NPCs

Humanoids are expensive.

- One script with [tags](collection-service-and-attributes.md) for all NPCs, not one script in each.
- NPCs that only stand: `AnimationController` and no Humanoid.
- Turn off states you do not need: `humanoid:SetStateEnabled(...)`.
- Play the animations on the client. Use dead NPCs again instead of making new ones.
- For hundreds: the server keeps only position, goal and health, and the clients show the models. The server then checks hits with **its own** numbers.

## Connects to
- [Tools and humanoids](tools-and-humanoids.md), [Animation](animation.md), [Performance](performance.md), [Networking optimisation](networking-optimisation.md)

## Sources
- Videos: [Suphi Kaner](../sources/scripting-tutorials.md), [BrawlDev Advanced](../sources/brawldev-advanced.md)
- Docs: [Pathfinding](https://create.roblox.com/docs/characters/pathfinding), [Characters](https://create.roblox.com/docs/characters)
