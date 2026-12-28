---
tags: [scripting, input]
---
# Player input

Players use a keyboard, a phone or a gamepad. Build for all three.

## Which tool

| Tool | Use |
|---|---|
| **Input Action System** | Best for new games. One action, many keys, set up in Studio |
| ContextActionService | One function for a key and a touch button, from a script |
| UserInputService | Raw keys, mouse and touch |
| ProximityPrompt, ClickDetector, DragDetector | Input on an object in the world |

## Input Action System

- **InputContext** holds a group of actions, for example "Play" or "Menu". Switch the whole group on or off.
- **InputAction** is one thing the player does, such as Sprint.
- **InputBinding** connects it to a key, a gamepad button or a screen button.

```lua
local sprint = game:GetService("ReplicatedStorage").Inputs.PlayContext.Sprint
sprint.Pressed:Connect(function() end)
sprint.Released:Connect(function() end)
```

It is also the input that [server authority](server-authority.md) needs.

## UserInputService

```lua
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end        -- the player is typing or used a menu
	if input.KeyCode == Enum.KeyCode.Q then dash() end
end)
```

- Always check `gameProcessed`, or typing Q in chat will dash.
- To know the device, use `UserInputService.PreferredInput`. `TouchEnabled` is also true on a laptop with a touch screen.
- `Humanoid.MoveDirection` already works for every device.

## Rules

- Input exists only on the client. Send the *wish* to the server ("I want to dash"), and let the server check the cooldown. See [security](security.md).
- Show the player what happened at once, and let the server confirm after.
- Vibration on gamepads and phones uses `HapticEffect`. Keep it short.

## Connects to
- [GUI building](gui-building.md), [Remotes](remotes.md), [Tools and humanoids](tools-and-humanoids.md), [Server authority](server-authority.md)

## Sources
- Videos: [BrawlDev Advanced](../sources/brawldev-advanced.md), [Suphi Kaner](../sources/scripting-tutorials.md)
- Docs: [Input](https://create.roblox.com/docs/input), [Input Action System](https://create.roblox.com/docs/input/input-action-system), [Mobile](https://create.roblox.com/docs/input/mobile), [Gamepad](https://create.roblox.com/docs/input/gamepad)
