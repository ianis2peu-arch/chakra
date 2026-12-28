---
tags: [scripting, maths]
---
# CFrames and vectors

- **Vector3** is a point or a direction: three numbers.
- **CFrame** is a position **and** a rotation.

## Vectors

```lua
local offset = b.Position - a.Position   -- from A to B
local distance = offset.Magnitude
local direction = offset.Unit            -- length 1. Breaks (NaN) if the distance is 0
```

- **Dot** of two directions: 1 is the same way, 0 is sideways, -1 is opposite. `look:Dot(toPlayer) > 0.7` means "roughly in front of me".
- **Cross** gives a direction at 90 degrees to both.

## CFrames

```lua
CFrame.new(0, 5, 0)                             -- position
CFrame.lookAt(from, to)                         -- look at a point
part.CFrame * CFrame.new(0, 0, -5)              -- 5 studs in front of the part
part.CFrame * CFrame.Angles(0, math.rad(90), 0) -- turn on the spot
part.CFrame + Vector3.new(0, 5, 0)              -- 5 up in the world
a.CFrame:Lerp(b.CFrame, 0.5)                    -- halfway
```

- **Front is -Z.** So "in front" is a negative Z.
- **The order matters.** `cf * CFrame.new(...)` moves in the direction of the part. Turn and then move is not the same as move and then turn.
- Angles are in radians. `math.rad(180)` is pi.
- `LookVector`, `RightVector` and `UpVector` are the three directions of a CFrame.
- `a.CFrame:ToObjectSpace(b.CFrame)` is where B is, seen from A. Save it to keep a pet or a building at the same place.
- Move a whole model with `model:PivotTo(cframe)`.
- `CFrame.lookAt` has a problem straight up or down. Give it another up vector.

## Grid for a building game

`math.round(x / 4) * 4` puts a number on a grid of 4 studs.

## Connects to
- [Physics](physics.md), [Raycasting](raycasting.md), [Camera](camera.md), [Animation](animation.md)

## Sources
- Videos: [Suphi Kaner](../sources/scripting-tutorials.md), [BrawlDev Advanced](../sources/brawldev-advanced.md)
- Docs: [CFrames](https://create.roblox.com/docs/workspace/cframes), [Vector3](https://create.roblox.com/docs/reference/engine/datatypes/Vector3)
