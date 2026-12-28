---
tags: [scripting, animation]
---
# Animation

```lua
local animator = humanoid:WaitForChild("Animator")
local animation = Instance.new("Animation")
animation.AnimationId = "rbxassetid://123"     -- your own id

local track = animator:LoadAnimation(animation) -- load once
track.Priority = Enum.AnimationPriority.Action
track:Play()

track:GetMarkerReachedSignal("Hit"):Connect(function() end) -- a moment in the animation
```

- **Load once and play many times.** Loading for every sword swing leaves old tracks behind.
- **Priority** decides which one wins: Core, Idle, Movement, then Action. If your attack does not show, the priority is too low.
- **Markers** play a step sound or a hit effect at the right moment. The server must still decide the damage.
- The animation must belong to the owner of the game (you or the group), or it will not play.
- Your own character: play it on the client, and other players see it too. NPCs: see [NPCs and pathfinding](npcs-and-pathfinding.md).

## Without a Humanoid

Doors, chests and machines: `AnimationController` with an `Animator` inside. It is lighter than a Humanoid.

## With code

- **IKControl**: a hand reaches a door handle, or a head looks at a player.
- **Motor6D.Transform**: move a joint each frame. It is fast, and it does not copy from server to client.
- **AnimationConstraint** is the newer joint that can also react to physics.

## Animation or tween?

Characters with joints: animation. One part, or a menu: [tween](tweening.md).

## Connects to
- [Tweening](tweening.md), [Tools and humanoids](tools-and-humanoids.md), [NPCs and pathfinding](npcs-and-pathfinding.md), [Sound](sound.md)

## Sources
- Videos: [Suphi Kaner](../sources/scripting-tutorials.md), [BrawlDev Advanced](../sources/brawldev-advanced.md)
- Docs: [Using animations](https://create.roblox.com/docs/animation/using), [Animation events](https://create.roblox.com/docs/animation/events), [Inverse kinematics](https://create.roblox.com/docs/animation/inverse-kinematics)
