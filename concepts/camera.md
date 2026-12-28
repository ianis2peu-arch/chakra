---
tags: [scripting, camera]
---
# Camera

Each player has their own camera: `workspace.CurrentCamera`. Only a client script can use it.

## Without code

In StarterPlayer you set the zoom distance, first person only, and what happens when a wall is in the way. Try this first.

## Your own camera

```lua
local camera = workspace.CurrentCamera
camera.CameraType = Enum.CameraType.Scriptable       -- stops the normal camera

RunService.PreRender:Connect(function()              -- before each picture
	local root = character:FindFirstChild("HumanoidRootPart")
	if root then
		camera.CFrame = CFrame.lookAt(root.Position + Vector3.new(0, 30, 20), root.Position)
	end
end)
```

- Give it back with `camera.CameraType = Enum.CameraType.Custom`.
- For a small effect such as a shake, keep the normal camera and change `Humanoid.CameraOffset`, or use `RunService:BindToRenderStep` just after the camera step.
- `FieldOfView` is 70 by default. A little more feels faster when sprinting. Change it with a [tween](tweening.md).
- A cutscene: tween `camera.CFrame` from one invisible part to the next.

## Good habits

- Let players skip a cutscene and turn off shaking. Some people feel sick.
- Disconnect the loop when the mode ends. See [memory leaks](memory-leaks.md).
- `WorldToViewportPoint` tells you where a 3D point is on the screen, and if it is in view.
- A ViewportFrame has its own camera. See [GUI building](gui-building.md).

## Connects to
- [CFrames and vectors](cframe-and-vectors.md), [Raycasting](raycasting.md), [Player input](player-input.md)

## Sources
- Videos: [BrawlDev Advanced](../sources/brawldev-advanced.md), [Suphi Kaner](../sources/scripting-tutorials.md)
- Docs: [Camera](https://create.roblox.com/docs/workspace/camera)
