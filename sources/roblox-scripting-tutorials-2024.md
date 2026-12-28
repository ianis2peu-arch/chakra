---
tags: [source, video, scripting]
---
# AlvinBlox: Roblox Scripting Tutorials 2024

The [full playlist](https://www.youtube.com/playlist?list=PLsbxI7NIoTtj2O6Dv9xmhhTAdD55Za9V_). 28 short lessons. Notes are in my own words. **Check** marks advice that is outdated or unsafe compared with the current Roblox docs.

## User interface

### On and off button
[Watch](https://youtu.be/1diAdzEl24o)
- Keep the on or off value in an attribute, so other scripts can read it. Set it to `not` its current value on each click. [0:25](https://youtu.be/1diAdzEl24o?t=25)
- Set the text and the light once when the script starts, not only after a click. [4:30](https://youtu.be/1diAdzEl24o?t=270)
- Feeds: [GUI building](../concepts/gui-building.md), [attributes](../concepts/collection-service-and-attributes.md)

### Progress bar
[Watch](https://youtu.be/-Da8-Sv54_Q)
- One frame inside another. The inner width is `value / goal`, written with `UDim2.fromScale`. [2:23](https://youtu.be/-Da8-Sv54_Q?t=143)
- Use `math.clamp(x, 0, 1)` so the bar cannot leave its frame. [4:27](https://youtu.be/-Da8-Sv54_Q?t=267)
- Feeds: [GUI building](../concepts/gui-building.md)

### Clickable button
[Watch](https://youtu.be/dqJ7ZxBnmHY)
- A menu is always there. The button only flips `Visible`. [2:27](https://youtu.be/dqJ7ZxBnmHY?t=147)
- One LocalScript for the whole screen is easier than one per button.
- `frame.Visible and "Close" or "Open"` picks one of two texts. Luau also has `if a then b else c` as a value, which is clearer.
- Feeds: [GUI building](../concepts/gui-building.md), [Luau basics](../concepts/luau-basics.md)

### UserInputService
[Watch](https://youtu.be/vwuu1ulPrLQ)
- `InputBegan` and `InputEnded` give the key, click or touch. It works only on the client. [0:22](https://youtu.be/vwuu1ulPrLQ?t=22)
- Stop when `gameProcessed` is true, or typing E in the chat will open your menu. [4:22](https://youtu.be/vwuu1ulPrLQ?t=262)
- `IsKeyDown` checks a key at this moment.
- Feeds: [player input](../concepts/player-input.md)

## Objects

### Instance.new
[Watch](https://youtu.be/QbPBo-Qap4A)
- Use the class name, with the right capital letters.
- Set all properties first and set `Parent` last. Then the server sends one complete object. Do not use the second argument. [4:39](https://youtu.be/QbPBo-Qap4A?t=279)
- Feeds: [performance](../concepts/performance.md), [networking optimisation](../concepts/networking-optimisation.md)

### GetChildren
[Watch](https://youtu.be/k4SN9qO-too)
- `GetChildren` returns the direct children. `GetDescendants` returns everything below. [6:29](https://youtu.be/k4SN9qO-too?t=389)
- Loop with `for index, child in children do`. You do not need `pairs`. Do not depend on the order. [2:25](https://youtu.be/k4SN9qO-too?t=145)
- Feeds: [tables and loops](../concepts/tables-and-loops.md)

### ClearAllChildren
[Watch](https://youtu.be/BKMekMdv2zo)
- It destroys everything inside an object, which is good for a building plot. [0:24](https://youtu.be/BKMekMdv2zo?t=24)
- In a shop list it would also destroy the grid layout. Loop and destroy only the frames. [2:25](https://youtu.be/BKMekMdv2zo?t=145)
- Feeds: [memory leaks](../concepts/memory-leaks.md), [GUI building](../concepts/gui-building.md)

### Attributes
[Watch](https://youtu.be/afHVMK2wnPc)
- Your own properties on any object, such as a price or health. `SetAttribute`, `GetAttribute`, `GetAttributes`. [0:24](https://youtu.be/afHVMK2wnPc?t=24)
- `GetAttributeChangedSignal(name)` fires when one changes. [2:24](https://youtu.be/afHVMK2wnPc?t=144)
- Feeds: [attributes](../concepts/collection-service-and-attributes.md)

### Color3
[Watch](https://youtu.be/Fa9XK931-A8)
- Use `Color3.fromRGB(255, 0, 0)`. `Color3.new` wants numbers from 0 to 1. [0:24](https://youtu.be/Fa9XK931-A8?t=24)
- A data store cannot hold a Color3, so save three numbers.
- UI properties end in 3, such as `BackgroundColor3`. [2:27](https://youtu.be/Fa9XK931-A8?t=147)
- Feeds: [data stores](../concepts/data-stores.md)

### Vector3
[Watch](https://youtu.be/AQL22iUymeM)
- Three numbers together: a position, a size or a direction. You can add two of them. [2:31](https://youtu.be/AQL22iUymeM?t=151)
- Feeds: [CFrames and vectors](../concepts/cframe-and-vectors.md)

### Moving a model
[Watch](https://youtu.be/6WDdhgUtPjI)
- `model:PivotTo(cframe)` moves it and `model:GetPivot()` reads where it is. The old `SetPrimaryPartCFrame` is not needed. [0:23](https://youtu.be/6WDdhgUtPjI?t=23)
- Feeds: [CFrames and vectors](../concepts/cframe-and-vectors.md)

### TweenService
[Watch](https://youtu.be/cEnFiqLu9XM)
- `TweenService:Create(object, info, goals):Play()`. The goal is a final place, not a distance to move. [2:28](https://youtu.be/cEnFiqLu9XM?t=148)
- Look at easings.net to choose a style. [4:34](https://youtu.be/cEnFiqLu9XM?t=274)
- `Play` does not wait. Use `tween.Completed` when something must happen after. [8:39](https://youtu.be/cEnFiqLu9XM?t=519)
- Feeds: [tweening](../concepts/tweening.md)

## Events and timing

### Changed
[Watch](https://youtu.be/paRHxtuk_Mc)
- `Changed` fires for every property. `GetPropertyChangedSignal("Anchored")` fires for one, so prefer it. [2:30](https://youtu.be/paRHxtuk_Mc?t=150)
- Round status: the server writes a StringValue in ReplicatedStorage and each client updates its label. [4:30](https://youtu.be/paRHxtuk_Mc?t=270)
- Feeds: [events and signals](../concepts/events-and-signals.md)

### Touched
[Watch](https://youtu.be/zwaUwnY4p5g)
- `Players:GetPlayerFromCharacter(hit.Parent)` is the right test for a player. A Humanoid can also be an NPC. [2:25](https://youtu.be/zwaUwnY4p5g?t=145)
- It fires for every body part, so add a debounce. [4:28](https://youtu.be/zwaUwnY4p5g?t=268)
- **Check:** one shared debounce blocks everybody. For a shop pad or a coin, keep one debounce per player.
- Feeds: [events and signals](../concepts/events-and-signals.md)

### CharacterAdded
[Watch](https://youtu.be/EfmDl7LD4yo)
- A player joins first and the character comes later, again after each death. Put speed and tags in `CharacterAdded`. [0:26](https://youtu.be/EfmDl7LD4yo?t=26)
- Connect `PlayerAdded` at the top of the script, before anything that waits, or you miss players. [2:29](https://youtu.be/EfmDl7LD4yo?t=149)
- Feeds: [events and signals](../concepts/events-and-signals.md), [tools and humanoids](../concepts/tools-and-humanoids.md)

### Humanoid.Died
[Watch](https://youtu.be/YAbfq2GUGJo)
- Connect it inside `CharacterAdded`, because each life has a new Humanoid. [0:28](https://youtu.be/YAbfq2GUGJo?t=28)
- A counter inside `PlayerAdded` belongs to one player.
- Feeds: [tools and humanoids](../concepts/tools-and-humanoids.md)

### task.spawn
[Watch](https://youtu.be/lLWmlFpmIu0)
- It starts a second thread, so a wait inside does not stop the rest of the script. `task.cancel` ends it. [2:25](https://youtu.be/lLWmlFpmIu0?t=145)
- **Check:** the video calls this parallel. It is not. The threads take turns on one core. Real parallel code needs [Actors](../concepts/parallel-luau.md).
- Feeds: [task scheduler](../concepts/task-scheduler.md)

## Services and data

### GetService
[Watch](https://youtu.be/gLVUBnZ0RIQ)
- `game:GetService("Name")` gives you ready-made features. Store each service in a variable at the top.
- Feeds: [project structure](../concepts/project-structure.md)

### ReplicatedStorage
[Watch](https://youtu.be/GByMF5MYDBE)
- Client and server both see it. ServerStorage and ServerScriptService are private to the server. [2:32](https://youtu.be/GByMF5MYDBE?t=152)
- Put remotes and shared models there. Never put secrets there, because an exploiter can read everything in it. [4:37](https://youtu.be/GByMF5MYDBE?t=277)
- ReplicatedFirst loads before everything, so it is the place for a loading screen. [8:44](https://youtu.be/GByMF5MYDBE?t=524)
- Feeds: [client-server model](../concepts/client-server-model.md), [security](../concepts/security.md)

### ModuleScripts
[Watch](https://youtu.be/IyC8c1ZcueA)
- A module runs when another script requires it. An error inside it also stops that script. [2:25](https://youtu.be/IyC8c1ZcueA?t=145)
- You can use modules from others, for example ProfileService for safe saving with session locks. [4:25](https://youtu.be/IyC8c1ZcueA?t=265)
- **Check:** ProfileService has been replaced by ProfileStore from the same author. Read any module before you trust it.
- Feeds: [module scripts](../concepts/module-scripts.md), [data stores](../concepts/data-stores.md)

### Data stores
[Watch](https://youtu.be/KQMdyljRh28)
- The key is the UserId as text. The value is a table of simple data. [2:28](https://youtu.be/KQMdyljRh28?t=148)
- Turn on Studio access to API services to test it. [4:35](https://youtu.be/KQMdyljRh28?t=275)
- Copy the default table for a new player, or all new players share the same table. [8:50](https://youtu.be/KQMdyljRh28?t=530)
- Wrap every call in `pcall`. [6:43](https://youtu.be/KQMdyljRh28?t=403)
- **Check:** the example treats a failed load like a new player. That can overwrite real data with defaults. When the load fails, do not save. Use `UpdateAsync` to change values.
- Feeds: [data stores](../concepts/data-stores.md)

### MessagingService
[Watch](https://youtu.be/U5KS9QZetXI)
- `PublishAsync(topic, data)` and `SubscribeAsync(topic, fn)` talk between all running servers. Good for live events and for removing a player from any server. [0:23](https://youtu.be/U5KS9QZetXI?t=23)
- Test it in a published game, not in Studio. [2:25](https://youtu.be/U5KS9QZetXI?t=145)
- **Check:** delivery is not guaranteed. For a ban, use the [Ban API](https://create.roblox.com/docs/reference/engine/classes/Players#BanAsync), which also blocks rejoining.
- Feeds: [teleport and messaging](../concepts/teleport-and-messaging.md)

### HttpService
[Watch](https://youtu.be/kD_hA-JLEOo)
- Only the server can send web requests, and you must turn it on in game settings. `JSONDecode` changes the answer into a table. [0:26](https://youtu.be/kD_hA-JLEOo?t=26)
- **Check:** the example uses a public proxy to reach Roblox. The owner of a proxy sees everything you send, so never send keys through it. Wrap requests in `pcall`.
- Feeds: [security](../concepts/security.md)

### Talking NPCs
[Watch](https://youtu.be/prO8yLJvhrY)
- `TextChatService:DisplayBubble(part, text)` works on the client. The server must send a RemoteEvent to all clients. [2:27](https://youtu.be/prO8yLJvhrY?t=147)
- Filter any text that a player wrote. [4:33](https://youtu.be/prO8yLJvhrY?t=273)
- **Check:** do not use the old `Chat` service in new work.
- Feeds: [NPCs and pathfinding](../concepts/npcs-and-pathfinding.md)

## Money and moderation

### Developer products
[Watch](https://youtu.be/5YNFRCD0pd0)
- A product can be bought many times. The client prompts, and the server gives the item in `ProcessReceipt`. [2:24](https://youtu.be/5YNFRCD0pd0?t=144)
- Return `PurchaseGranted` only when the item is given. Return `NotProcessedYet` when the player has left, and Roblox tries again later. [6:28](https://youtu.be/5YNFRCD0pd0?t=388)
- Use a table from product id to function instead of many `elseif` lines. [8:31](https://youtu.be/5YNFRCD0pd0?t=511)
- **Check:** also save the `PurchaseId`, so the same receipt is never paid twice, and save the player's data before you return `PurchaseGranted`.
- Feeds: [monetization](../concepts/monetization.md)

### Game passes
[Watch](https://youtu.be/qNtvMvWaVY8)
- A pass is bought once. Prompt on the client and check `UserOwnsGamePassAsync` on the server. [2:26](https://youtu.be/qNtvMvWaVY8?t=146)
- Give the benefit again in `CharacterAdded`, because each respawn resets the character. [4:28](https://youtu.be/qNtvMvWaVY8?t=268)
- **Check:** also listen to `PromptGamePassPurchaseFinished`, so a buyer gets the benefit without rejoining.
- Feeds: [monetization](../concepts/monetization.md)

### Kicking players
[Watch](https://youtu.be/ilb63OGERYc)
- `player:Kick(reason)`. A list of UserIds stops them from coming back to the same server. [0:25](https://youtu.be/ilb63OGERYc?t=25)
- If a remote can kick, the server must check that the sender is an admin.
- **Check:** the list is lost when the server closes. Use `Players:BanAsync` for a real ban.
- Feeds: [security](../concepts/security.md)

### How players cheat
[Watch](https://youtu.be/7CjCgOp_-Nw)
- An exploiter can fire your remote directly and skip the check in your button. [0:23](https://youtu.be/7CjCgOp_-Nw?t=23)
- Changing their cash on their own screen does nothing if the server checks its own number. [2:24](https://youtu.be/7CjCgOp_-Nw?t=144)
- Feeds: [security](../concepts/security.md), [remotes](../concepts/remotes.md)
