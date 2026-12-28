---
tags: [scripting, physics, networking]
---
# Physics

## Words you need

- **Assembly**: parts that are joined rigidly. They move as one body.
- **Force** pushes, **torque** turns. An **impulse** is one push at one moment.
- **Constraint**: a connection or a motor, such as a hinge, a spring or `AlignPosition`.

One anchored part holds its whole assembly. Anchor only the root part. If you anchor all the parts, they become many assemblies, and that is slower.

## Moving things

| You want | Use |
|---|---|
| Go to a point or follow | AlignPosition, AlignOrientation |
| Constant speed | LinearVelocity, AngularVelocity |
| Constant push | VectorForce |
| One hit or jump | `part:ApplyImpulse(direction * part.AssemblyMass)` |
| Car wheels | CylindricalConstraint with SpringConstraint |
| Drag with the mouse | DragDetector |

BodyPosition, BodyVelocity and BodyGyro are old. Use the ones above.

**Throw to a point:** `velocity = (target - start) / t + Vector3.new(0, workspace.Gravity * t / 2, 0)`

## Network ownership

Loose parts near a player are calculated **on that player's device**. This feels fast. But the owner can move the part anywhere, and can send false `Touched` events.

- A part that decides the game, such as a ball or a prize: anchor it, or call `part:SetNetworkOwner(nil)`. It can then look less smooth for players.
- A car: give it to the driver when they sit down, and check its speed on the server.
- See the owners in Studio: Visualization Options, then Network owners.

More in [security](security.md). The newer way is [server authority](server-authority.md).

## Collisions

- `CanCollide` blocks, `CanTouch` fires Touched, `CanQuery` is seen by raycasts. Turn off the ones you do not need.
- **Collision groups** let players walk through each other but not through walls. Create the groups in one script.
- `Touched` fires many times for one step and only for physical movement. Use a debounce, or ask with `workspace:GetPartsInPart` for a zone.

## Speed

- Parts that stand still go to sleep and cost almost nothing.
- `Workspace.PhysicsSteppingMethod = Adaptive` can make physics up to 2.5 times faster. Racing games and complex machines should stay on Fixed.

## Connects to
- [CFrames and vectors](cframe-and-vectors.md), [Security](security.md), [Networking optimisation](networking-optimisation.md), [Tweening](tweening.md)

## Sources
- Videos: [Suphi Kaner](../sources/scripting-tutorials.md), [BrawlDev Advanced](../sources/brawldev-advanced.md)
- Docs: [Assemblies](https://create.roblox.com/docs/physics/assemblies), [Network ownership](https://create.roblox.com/docs/physics/network-ownership), [Mover constraints](https://create.roblox.com/docs/physics/mover-constraints), [Collisions](https://create.roblox.com/docs/workspace/collisions), [Adaptive timestepping](https://create.roblox.com/docs/physics/adaptive-timestepping)
