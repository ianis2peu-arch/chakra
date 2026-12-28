---
tags: [source, video, ui]
---
# BrawlDev: GUI

The [full playlist](https://www.youtube.com/playlist?list=PLQ1Qd31Hmi3Xnlu8u9hCYClLurMQYJIrz). Notes are in my own words. **Check** marks advice that is outdated or unsafe compared with the current Roblox docs.

## 1. Intro to GUI
[Watch](https://youtu.be/boFURxnptyY)
- Everything in StarterGui is copied into each player's PlayerGui. Change the copy in PlayerGui while the game runs. [6:27](https://youtu.be/boFURxnptyY?t=387)
- Nothing shows without a `ScreenGui` as the container. [4:22](https://youtu.be/boFURxnptyY?t=262)
- `Enabled` shows or hides the whole screen. `ResetOnSpawn` off keeps changes after the player dies. `DisplayOrder` decides which screen is on top. [8:28](https://youtu.be/boFURxnptyY?t=508)
- **Check:** `IgnoreGuiInset` lets your UI go under the Roblox top bar. The space is reserved for Roblox buttons, so keep your own buttons out of it. The newer property is `ScreenInsets`.
- Feeds: [GUI building](../concepts/gui-building.md)

## 2. TextLabel
[Watch](https://youtu.be/mZiWXE1uy2M)
- Background and text have separate colours and separate transparency. `ZIndex` orders items inside one screen. [2:26](https://youtu.be/mZiWXE1uy2M?t=146)
- A currency label is a LocalScript that listens to `coins.Changed` and sets the text. [12:51](https://youtu.be/mZiWXE1uy2M?t=771)
- **Check:** also set the text once at the start. The example shows the old text until the first change.
- Feeds: [GUI building](../concepts/gui-building.md), [events and signals](../concepts/events-and-signals.md)

## 3. TextButton
[Watch](https://youtu.be/QYskgw5n40s)
- `AutoButtonColor` darkens the button on hover for free. [2:39](https://youtu.be/QYskgw5n40s?t=159)
- `MouseEnter` and `MouseLeave` are for hover. `MouseButton1Click` is the main click. Right click is only for PC. [8:58](https://youtu.be/QYskgw5n40s?t=538)
- A random phrase is `phrases[math.random(#phrases)]`. Do not write the number of phrases by hand. [15:09](https://youtu.be/QYskgw5n40s?t=909)
- **Check:** use `Activated` for buttons. It works for mouse, touch and gamepad.
- Feeds: [GUI building](../concepts/gui-building.md), [player input](../concepts/player-input.md)

## 4. Scale and offset
[Watch](https://youtu.be/em_XglmWSEU)
- A `UDim2` has four numbers: X scale, X offset, Y scale, Y offset. Scale is a share of the parent. Offset is pixels. [12:55](https://youtu.be/em_XglmWSEU?t=775)
- The origin is the top left corner. [2:29](https://youtu.be/em_XglmWSEU?t=149)
- Test in the device emulator on a phone, a tablet and a console. [8:50](https://youtu.be/em_XglmWSEU?t=530)
- **Check:** the video says you cannot use both and should never use offset. You can combine them. `UDim2.new(1, -20, 0, 40)` means full width minus 20 pixels. Offset is good for small margins.
- Feeds: [GUI building](../concepts/gui-building.md)

## 5. TextBox
[Watch](https://youtu.be/YjitnP6BZRQ)
- `PlaceholderText` tells the player what to type. Turn off `ClearTextOnFocus` when they should be able to edit their old text. [4:27](https://youtu.be/YjitnP6BZRQ?t=267)
- `FocusLost` gives `enterPressed`, so you can submit only on Enter. [10:33](https://youtu.be/YjitnP6BZRQ?t=633)
- `CaptureFocus`, `IsFocused` and `ReleaseFocus` control the box from code. [12:34](https://youtu.be/YjitnP6BZRQ?t=754)
- **Check:** text that other players can see must be filtered with `TextService` on the server. The video does not say this.
- Feeds: [GUI building](../concepts/gui-building.md), [security](../concepts/security.md)

## 6. ImageLabel and ImageButton
[Watch](https://youtu.be/7iZWVbq9A1c)
- In code the image needs the full text `rbxassetid://` plus the number. A number alone fails. [4:31](https://youtu.be/7iZWVbq9A1c?t=271)
- `ImageColor3` tints the image, so one white icon can have many colours. [6:38](https://youtu.be/7iZWVbq9A1c?t=398)
- `HoverImage` and `PressedImage` swap the picture without a script. [10:46](https://youtu.be/7iZWVbq9A1c?t=646)
- Feeds: [GUI building](../concepts/gui-building.md)

## 7. Frame and ScrollingFrame
[Watch](https://youtu.be/H_Yp_Rf85iU)
- A child's position and size are relative to its frame, not to the screen. Move the frame and everything in it moves. [4:32](https://youtu.be/H_Yp_Rf85iU?t=272)
- `ClipsDescendants` hides what goes outside the frame. [2:26](https://youtu.be/H_Yp_Rf85iU?t=146)
- In a ScrollingFrame set `AutomaticCanvasSize`, so the list grows when you add items. [10:45](https://youtu.be/H_Yp_Rf85iU?t=645)
- Feeds: [GUI building](../concepts/gui-building.md)

## 8. SurfaceGui
[Watch](https://youtu.be/I6wsrRApuus)
- It puts UI on one face of a part. `Adornee` chooses the part and `Face` chooses the side. [4:28](https://youtu.be/I6wsrRApuus?t=268)
- `MaxDistance` hides it from far away. `LightInfluence` 0 makes it ignore the darkness of the world. [8:31](https://youtu.be/I6wsrRApuus?t=511)
- With `PixelsPerStud` a smaller number makes the content look bigger. [16:36](https://youtu.be/I6wsrRApuus?t=996)
- `ToolPunchThroughDistance` decides how near you must be to press it while you hold a tool. [14:35](https://youtu.be/I6wsrRApuus?t=875)
- Feeds: [GUI building](../concepts/gui-building.md)

## 9. BillboardGui
[Watch](https://youtu.be/ZH7sJD_k-Ts)
- It floats above a part and always faces the camera. Size it with scale, so it shrinks with distance. [4:24](https://youtu.be/ZH7sJD_k-Ts?t=264)
- `StudsOffset` moves it relative to the camera. `StudsOffsetWorldSpace` moves it in the world. [6:24](https://youtu.be/ZH7sJD_k-Ts?t=384)
- `PlayerToHideFrom` hides a name tag from its owner. [8:26](https://youtu.be/ZH7sJD_k-Ts?t=506)
- Health bar: the width is `Health / MaxHealth`. Update it from `GetPropertyChangedSignal("Health")` and once at the start. [16:29](https://youtu.be/ZH7sJD_k-Ts?t=989)
- Turn the default bar off with `HealthDisplayType`. [20:37](https://youtu.be/ZH7sJD_k-Ts?t=1237)
- Feeds: [GUI building](../concepts/gui-building.md), [tools and humanoids](../concepts/tools-and-humanoids.md)

## 10. VideoFrame
[Watch](https://youtu.be/xoTov10jzMc)
- Wait for `IsLoaded` before you call `Play`. The `Ended` event tells you when it finishes. [6:24](https://youtu.be/xoTov10jzMc?t=384)
- Under a part the sound is 3D. In a place with no position the sound is the same everywhere. [8:31](https://youtu.be/xoTov10jzMc?t=511)
- **Check:** the limits in the video (two videos at once, 30 seconds, the Robux upload price) are from its recording date. Read the current docs before you plan around them.
- Feeds: [GUI building](../concepts/gui-building.md), [sound](../concepts/sound.md)

## 11. Rich text
[Watch](https://youtu.be/NXEsxmigy5Q)
- Turn on `RichText`, then format part of a string with tags such as `<b>`, `<u>`, `<font color="rgb(255,0,0)">` and `<stroke>`. [2:28](https://youtu.be/NXEsxmigy5Q?t=148)
- Close tags in reverse order. The last opened is the first closed. [4:32](https://youtu.be/NXEsxmigy5Q?t=272)
- Use single quotes around the Luau string, because the tags contain double quotes. [8:34](https://youtu.be/NXEsxmigy5Q?t=514)
- `<br/>` starts a new line. Write `&lt;` and `&gt;` to show real angle brackets. [14:44](https://youtu.be/NXEsxmigy5Q?t=884)
- Feeds: [GUI building](../concepts/gui-building.md)

## 12. Proximity prompt
[Watch](https://youtu.be/MrY2HJAlBM4)
- A `ProximityPrompt` in a part, attachment or model shows "press E" near it. It works with keyboard, gamepad and touch. [0:23](https://youtu.be/MrY2HJAlBM4?t=23), [2:27](https://youtu.be/MrY2HJAlBM4?t=147)
- `ObjectText` names the thing and `ActionText` names the action. `HoldDuration` makes the player hold the key. [2:27](https://youtu.be/MrY2HJAlBM4?t=147), [4:29](https://youtu.be/MrY2HJAlBM4?t=269)
- `Triggered` gives you the player. `TriggerEnded` fires when they let go. [4:29](https://youtu.be/MrY2HJAlBM4?t=269), [6:33](https://youtu.be/MrY2HJAlBM4?t=393)
- On a large part the prompt is in the centre and may not show. Put it in an attachment at the right place. [10:36](https://youtu.be/MrY2HJAlBM4?t=636)
- `Exclusivity` decides if several prompts may show at once. [12:39](https://youtu.be/MrY2HJAlBM4?t=759), [14:43](https://youtu.be/MrY2HJAlBM4?t=883)
- A `ClickDetector` only adds a click with the mouse. The prompt does more. [14:43](https://youtu.be/MrY2HJAlBM4?t=883), [16:50](https://youtu.be/MrY2HJAlBM4?t=1010)
- **Check:** his local example lets the client fire a remote that takes health. For real actions connect `Triggered` in a server script, and still check distance and state there.
- Feeds: [gui building](../concepts/gui-building.md), [player input](../concepts/player-input.md), [security](../concepts/security.md)

## 13. UI layouts
[Watch](https://youtu.be/jRnyca_BWZQ)
- `UIGridLayout` for an inventory, `UIListLayout` for a menu, `UIPageLayout` for pages you swipe. They also place items that a script adds while the game runs. [0:24](https://youtu.be/jRnyca_BWZQ?t=24)
- A list can wrap to the next line and can stretch items with flex settings. [2:28](https://youtu.be/jRnyca_BWZQ?t=148)
- Combine them: a page layout outside, and a grid inside each page. [6:32](https://youtu.be/jRnyca_BWZQ?t=392)
- Feeds: [GUI building](../concepts/gui-building.md)

## 14. Appearance modifiers
[Watch](https://youtu.be/Oc3NN-yJgIU)
- `UICorner` rounds corners. A scale of 0.5 is the maximum and makes a pill or a circle. [0:25](https://youtu.be/Oc3NN-yJgIU?t=25)
- `UIStroke` outlines the text by default. Set `ApplyStrokeMode` to Border to outline the box. [2:32](https://youtu.be/Oc3NN-yJgIU?t=152)
- `UIPadding` adds space inside. `UIGradient` blends colours and can also fade transparency. [4:32](https://youtu.be/Oc3NN-yJgIU?t=272)
- Tween the health bar's size, so it slides instead of jumping. [6:38](https://youtu.be/Oc3NN-yJgIU?t=398)
- Feeds: [GUI building](../concepts/gui-building.md), [tweening](../concepts/tweening.md)

## 15. UI constraints
[Watch](https://youtu.be/A2HxjcHNcXk)
- `UIScale` resizes a panel and everything in it. Tween it for a pop effect, with the anchor point at the centre. [0:25](https://youtu.be/A2HxjcHNcXk?t=25)
- `AutomaticSize` grows a frame to fit its content. [2:32](https://youtu.be/A2HxjcHNcXk?t=152)
- `UISizeConstraint` and `UITextSizeConstraint` set the smallest and biggest size. [4:33](https://youtu.be/A2HxjcHNcXk?t=273)
- `UIAspectRatioConstraint` stops icons from stretching on other screens. [6:38](https://youtu.be/A2HxjcHNcXk?t=398)
- Feeds: [GUI building](../concepts/gui-building.md)

## 16. ViewportFrame
[Watch](https://youtu.be/51hHMXf8z5c)
- It draws 3D models inside 2D UI. Use it for shop items and pets.
- Make your own `Camera`, set its CFrame and give it to `CurrentCamera`. The Studio camera does not follow in the real game. [2:23](https://youtu.be/51hHMXf8z5c?t=143)
- Put the model in a `WorldModel` if you want animations to play. [8:36](https://youtu.be/51hHMXf8z5c?t=516)
- On hover, tween the model closer and rotate it on `RenderStepped`. Disconnect when the mouse leaves. [16:49](https://youtu.be/51hHMXf8z5c?t=1009)
- **Check:** the example rotates one degree per frame, so it spins faster at a higher frame rate. Multiply by `deltaTime`.
- Feeds: [GUI building](../concepts/gui-building.md), [camera](../concepts/camera.md)
