---
tags: [scripting, ui, animation]
---
# Tweening

A tween changes a property smoothly from its value now to a new value.

```lua
local TweenService = game:GetService("TweenService")
local info = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local tween = TweenService:Create(frame, info, { Position = UDim2.fromScale(0.5, 0.5) })
tween:Play()
tween.Completed:Wait()
```

- It works for numbers, colours, positions, sizes, CFrames and more. It does not work for text or `true`/`false`.
- **Quad Out** is the default and fits most menus. **Back Out** gives a small pop. **Linear** is for things that turn all the time.
- Menus: 0.15 to 0.3 seconds. Longer feels slow. (My rule, not from the docs.)

## Good habits

- **Tween on the client.** A tween on the server sends every step to every player and looks jerky. Send one remote or change one [attribute](collection-service-and-attributes.md), and let each client tween.
- Cancel the old tween, or start from the value now, when the player opens and closes a menu fast.
- A door: the server moves its own door at once, and the clients show the movement.
- A tween does not carry a player who stands on it. For platforms use [physics](physics.md) constraints.
- A model with many parts: tween one root part that the others are welded to, or a CFrame value with `PivotTo`.

## When not to tween

- The goal moves all the time: use a spring or `Lerp` with delta time.
- The goal is an exact physical movement: use [physics](physics.md).
- A character moves its arms or legs: use an [animation](animation.md).

## Connects to
- [GUI building](gui-building.md), [Networking optimisation](networking-optimisation.md), [Animation](animation.md)

## Sources
- Videos: [BrawlDev GUI](../sources/brawldev-gui.md), [Suphi Kaner](../sources/scripting-tutorials.md)
- Docs: [UI animation](https://create.roblox.com/docs/ui/animation), [TweenService](https://create.roblox.com/docs/reference/engine/classes/TweenService)
