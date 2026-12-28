---
tags: [design, ui, scripting]
---
# GUI building

How to make menus and buttons that fit every screen. What makes a menu *good* is in [UI and UX design](ui-ux-design.md).

## Where it goes

| Container | Use |
|---|---|
| ScreenGui in StarterGui | Menus on the screen. Copied to each player's PlayerGui |
| SurfaceGui | On the side of a part, such as a sign |
| BillboardGui | Floats above something and turns to the camera |

- Change the copy in **PlayerGui**, never the original in StarterGui.
- `ResetOnSpawn` is on by default, so the menu starts again after every death. Turn it off for shops and settings.
- `DisplayOrder` decides which ScreenGui is in front.

## Size and position

`UDim2.new(scaleX, offsetX, scaleY, offsetY)`. Scale is a share of the parent. Offset is pixels.

- Use Scale for big things, so they fit on phone and PC. Use Offset for thin borders and small gaps.
- `AnchorPoint = 0.5, 0.5` with `Position = 0.5, 0, 0.5, 0` is the exact centre.
- `UIAspectRatioConstraint` keeps icons square. `UISizeConstraint` sets the smallest and largest size.
- `UIListLayout` for rows, `UIGridLayout` for an inventory. They place new items for you.
- A `ScrollingFrame` with `AutomaticCanvasSize` grows with its content.
- Keep the bottom corners free on phones. The thumbstick and jump button are there.

## A button

```lua
-- LocalScript inside the button
local button = script.Parent
local remote = game:GetService("ReplicatedStorage"):WaitForChild("BuyItem")

button.Activated:Connect(function()  -- works for mouse, touch and gamepad
	remote:FireServer("Sword")       -- the server decides if the player can pay
end)
```

Use `Activated`, not `MouseButton1Click`. Hover does not exist on touch screens, so never hide needed information behind it.

## Other useful parts

- **ProximityPrompt**: "press E" near a door or a shop. It shows the right button on every device.
- **ViewportFrame**: a 3D model inside the menu. It needs its own camera.
- **RichText**: bold or coloured words inside one label.
- **TextBox**: text from a player that others will see must go through `TextService:FilterStringAsync` on the server.

## Common mistakes

- Only testing in your own Studio window. Use the Device Simulator.
- Connecting the same button again every time the menu opens. See [memory leaks](memory-leaks.md).
- Checking the price only in the menu. See [security](security.md).

## Connects to
- [UI and UX design](ui-ux-design.md), [Tweening](tweening.md), [Player input](player-input.md), [Remotes](remotes.md)

## Sources
- Videos: [BrawlDev GUI](../sources/brawldev-gui.md)
- Docs: [On-screen containers](https://create.roblox.com/docs/ui/on-screen-containers), [Position and size](https://create.roblox.com/docs/ui/position-and-size), [Size modifiers](https://create.roblox.com/docs/ui/size-modifiers), [Proximity prompts](https://create.roblox.com/docs/ui/proximity-prompts), [Text filtering](https://create.roblox.com/docs/ui/text-filtering)
