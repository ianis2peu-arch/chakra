---
tags: [source, video, scripting]
---
# BrawlDev: Advanced Scripting

The [full playlist](https://www.youtube.com/playlist?list=PLQ1Qd31Hmi3WKkVHnadvhOOjz04AuMYAf). Notes are in my own words. **Check** marks advice that is outdated or unsafe compared with the current Roblox docs.

## 1. Local scripts and client-server
[Watch](https://youtu.be/dRgvhjr2Dx0)
- The server owns the game and copies its state to every client. A change made by a client stays on that client.
- In the output, blue lines come from the client and green lines come from the server. You can switch the view while testing. [6:37](https://youtu.be/dRgvhjr2Dx0?t=397)
- Use `WaitForChild` in LocalScripts, because parts may not have loaded yet. [10:43](https://youtu.be/dRgvhjr2Dx0?t=643)
- Feeds: [client-server model](../concepts/client-server-model.md)

## 2. Destroy, Remove and Debris
[Watch](https://youtu.be/DCIv8MbUVBQ)
- `Destroy` locks the parent, disconnects events and destroys the children. `Remove` only hides the object, so do not use it. [4:23](https://youtu.be/DCIv8MbUVBQ?t=263)
- `Debris:AddItem(obj, seconds)` deletes later without pausing your script. [6:24](https://youtu.be/DCIv8MbUVBQ?t=384)
- Feeds: [memory leaks](../concepts/memory-leaks.md)

## 3. Tools
[Watch](https://youtu.be/drQkCsL80KM)
- StarterPack is copied to the Backpack on each spawn. An equipped tool moves into the character. [8:37](https://youtu.be/drQkCsL80KM?t=517)
- The grip part must be named exactly `Handle` and must not be anchored. [6:34](https://youtu.be/drQkCsL80KM?t=394)
- Events: `Equipped`, `Unequipped`, `Activated`, `Deactivated`. [10:39](https://youtu.be/drQkCsL80KM?t=639)
- Read every script in a Toolbox model before you use it, because some contain backdoors.
- Feeds: [tools and humanoids](../concepts/tools-and-humanoids.md), [security](../concepts/security.md)

## 4. Task functions
[Watch](https://youtu.be/BPYT_I6OPps)
- `task.spawn` lets two loops run at the same time. [10:50](https://youtu.be/BPYT_I6OPps?t=650)
- `task.defer` runs after the current work. [14:59](https://youtu.be/BPYT_I6OPps?t=899) `task.cancel` stops a waiting thread.
- Feeds: [task scheduler](../concepts/task-scheduler.md)

## 5. Remote events
[Watch](https://youtu.be/rxBldFKWaTc)
- `FireServer` always gives `OnServerEvent` the player first. The server can answer one client or all clients.
- Coins changed on the client do not change on the server. [10:38](https://youtu.be/rxBldFKWaTc?t=638)
- Test with a local server and two players. [25:06](https://youtu.be/rxBldFKWaTc?t=1506)
- **Check:** the example sends the coin amount from the client. An exploiter can send any number. The server must decide the amount.
- Feeds: [remotes](../concepts/remotes.md), [security](../concepts/security.md)

## 6. Remote functions
[Watch](https://youtu.be/cwMMFL-ZtFY)
- `OnServerInvoke` is one callback that you assign with `=`. It returns a value to the client.
- Avoid `InvokeClient`: a client can error, leave or never answer. [14:52](https://youtu.be/cwMMFL-ZtFY?t=892)
- **Check:** the shop example receives the price from the client. Look up the price on the server.
- Feeds: [remotes](../concepts/remotes.md)

## 7. Vector3
[Watch](https://youtu.be/BUvdvh49SG4)
- Position, size and orientation are all three numbers: X, Y and Z. You can add vectors and multiply them by a number.
- To teleport a character, move it a few studs above the floor. **Check:** use `character:PivotTo()` today.
- Feeds: [CFrames and vectors](../concepts/cframe-and-vectors.md)

## 8. Coroutines
[Watch](https://youtu.be/IyOCe716sZ0)
- A coroutine is a function that can pause and continue. Its states are suspended, running and dead.
- `coroutine.resume` returns success first and then the yielded values.
- Use one when you need a strict pause and continue order. Otherwise `task.spawn` is simpler.
- Feeds: [task scheduler](../concepts/task-scheduler.md)

## 9. Sounds and SoundGroups
[Watch](https://youtu.be/iZlh13mUwtU)
- `Play`, `Pause`, `Resume` and `Stop`. Stop goes back to the start. [6:31](https://youtu.be/iZlh13mUwtU?t=391)
- The parent decides who hears it. In Workspace or SoundService everyone hears it, in a player's GUI only that player hears it, and inside a part it gets quieter with distance. [8:38](https://youtu.be/iZlh13mUwtU?t=518)
- SoundGroup volume multiplies each sound's volume. It does not replace it. [18:59](https://youtu.be/iZlh13mUwtU?t=1139)
- An effect such as reverb or chorus inside a group changes the whole group. [21:05](https://youtu.be/iZlh13mUwtU?t=1265)
- **Check:** a sound joins a group through its `SoundGroup` property. Being a child of the group is not enough.
- Feeds: [sound](../concepts/sound.md)

## 10. CollectionService
[Watch](https://youtu.be/POsw3BZH-bc)
- Give all kill bricks one tag and run them from one script, not one script per brick. [2:26](https://youtu.be/POsw3BZH-bc?t=146)
- `GetTagged` returns the objects with a tag. `GetTags` returns the tags on one object. `GetAllTags` returns every tag. [8:34](https://youtu.be/POsw3BZH-bc?t=514)
- Tag names are case sensitive.
- `GetInstanceAddedSignal` and `GetInstanceRemovedSignal` catch objects that arrive or leave later, which matters with streaming. [18:49](https://youtu.be/POsw3BZH-bc?t=1129)
- Feeds: [CollectionService and attributes](../concepts/collection-service-and-attributes.md), [instance streaming](../concepts/instance-streaming.md)

## 11. Module scripts
[Watch](https://youtu.be/xYMbv8cS1os)
- A module returns one value, usually a table of functions and data. `require` gives you that table, not the instance. [6:33](https://youtu.be/xYMbv8cS1os?t=393)
- Code in a module runs only after something requires it. [8:37](https://youtu.be/xYMbv8cS1os?t=517)
- **Check:** it runs once on the server and once on each client. They do not share the table's values.
- Feeds: [module scripts](../concepts/module-scripts.md)

## 12. TweenService
[Watch](https://youtu.be/okbX_NtmEqc)
- A tween needs an instance, a `TweenInfo` and a table of goal properties. It does nothing until `Play`. [8:45](https://youtu.be/okbX_NtmEqc?t=525)
- One tween can change several properties. [14:53](https://youtu.be/okbX_NtmEqc?t=893)
- `Play` also continues a paused tween. `Cancel` stops it. [16:56](https://youtu.be/okbX_NtmEqc?t=1016)
- `tween.Completed:Wait()` waits for the exact end. [19:04](https://youtu.be/okbX_NtmEqc?t=1144)
- **Check:** the default easing is Quad and Out, not Sine and In as the video guesses.
- Feeds: [tweening](../concepts/tweening.md)

## 13. UserInputService
[Watch](https://youtu.be/cGpoz-LRaBA)
- It works only on the client. `InputBegan` fires for the press and `InputEnded` for the release.
- Stop early when `gameProcessedEvent` is true, or typing in chat will trigger your keys. [8:36](https://youtu.be/cGpoz-LRaBA?t=516)
- `JumpRequest` fires many times for one jump, so add a debounce. [16:50](https://youtu.be/cGpoz-LRaBA?t=1010)
- Use `IsKeyDown` for key combinations. Use the time between presses for a double tap. [21:02](https://youtu.be/cGpoz-LRaBA?t=1262)
- **Check:** `KeyCode` covers gamepad buttons too. `TouchEnabled` is also true on laptops with a touch screen, so use `PreferredInput` to choose the interface. Use `os.clock()` in place of `tick()`.
- Feeds: [player input](../concepts/player-input.md)

## 14. ContextActionService
[Watch](https://youtu.be/gsA2_hlvfF0)
- Bind an action only while it makes sense, for example when a tool is equipped, and unbind it afterwards. [8:31](https://youtu.be/gsA2_hlvfF0?t=511)
- It can create a mobile button. You can set its title, image and position. [18:51](https://youtu.be/gsA2_hlvfF0?t=1131)
- `BindActionAtPriority` decides which action gets a shared key. [14:39](https://youtu.be/gsA2_hlvfF0?t=879)
- **Check:** the video says priority goes from 0 to 100. It is any integer, and the default is 2000. For new projects the docs recommend the Input Action System.
- Feeds: [player input](../concepts/player-input.md)

## 15. CFrames
[Watch](https://youtu.be/8Ycrq3yp-ME)
- A CFrame is position and rotation together. `CFrame.Angles` uses radians, so convert with `math.rad`. [6:33](https://youtu.be/8Ycrq3yp-ME?t=393)
- You combine CFrames with `*`, not `+`. `cf * CFrame.new(0, 0, -5)` moves in the object's own directions. [16:49](https://youtu.be/8Ycrq3yp-ME?t=1009)
- `LookVector`, `RightVector` and `UpVector` are one-stud directions. Multiply one by a distance to move that way. [20:58](https://youtu.be/8Ycrq3yp-ME?t=1258)
- **Check:** use `CFrame.lookAt` to face a point and `model:PivotTo()` to move a model. The video says `*` and `ToWorldSpace` differ, but they give the same result.
- Feeds: [CFrames and vectors](../concepts/cframe-and-vectors.md)

## 16. Bindable events and functions
[Watch](https://youtu.be/Z8X2Fc1Iz0s)
- Bindables talk between scripts on the same side. Several scripts can listen to one bindable event. [2:22](https://youtu.be/Z8X2Fc1Iz0s?t=142)
- Listen on `bindable.Event`, not on the instance. [6:36](https://youtu.be/Z8X2Fc1Iz0s?t=396) No player argument is added.
- `...` accepts any number of values. Put them in a table with `{...}`. [10:39](https://youtu.be/Z8X2Fc1Iz0s?t=639)
- Use a module to share code. Use a bindable event to announce something to many listeners. [18:50](https://youtu.be/Z8X2Fc1Iz0s?t=1130)
- Feeds: [events and signals](../concepts/events-and-signals.md)

## 17. DataStoreService
[Watch](https://youtu.be/TIZ3qsCX5S0)
- A data store works like a dictionary on Roblox's servers. Publish the game and turn on "Studio access to API services" to test it. [6:40](https://youtu.be/TIZ3qsCX5S0?t=400)
- Use `player.UserId` as the key, because names can change. [37:37](https://youtu.be/TIZ3qsCX5S0?t=2257)
- Every call can fail, so wrap it in `pcall` and handle the failure. [19:04](https://youtu.be/TIZ3qsCX5S0?t=1144)
- `UpdateAsync` reads and writes in one step, so it is safer when two servers write to one key. [29:26](https://youtu.be/TIZ3qsCX5S0?t=1766)
- Keep related values in one table instead of many stores, and save at intervals, not on every change. [43:48](https://youtu.be/TIZ3qsCX5S0?t=2628)
- **Check:** the video says `pcall` tries again. It does not. It only catches the error, and you write the retry loop yourself. The example also gives 0 coins when loading fails, which can overwrite a real save. Mark the session as not loaded and do not save it.
- Feeds: [data stores](../concepts/data-stores.md)

## 18. Ordered data stores
[Watch](https://youtu.be/GfKYmecLVn4)
- `GetOrderedDataStore` can sort its values. `GetSortedAsync(ascending, pageSize, min, max)` returns pages. [8:36](https://youtu.be/GfKYmecLVn4?t=516)
- Read `GetCurrentPage`, check `IsFinished`, then call `AdvanceToNextPageAsync`. [14:55](https://youtu.be/GfKYmecLVn4?t=895)
- For a global leaderboard, clone one row template for each entry and turn the UserId into a name with `GetNameFromUserIdAsync`. [23:10](https://youtu.be/GfKYmecLVn4?t=1390)
- Clear the old rows before every refresh, or they pile up. [27:21](https://youtu.be/GfKYmecLVn4?t=1641)
- **Check:** ordered stores hold whole numbers only. A 10-second refresh in every server uses up your request limit fast, so refresh about once a minute.
- Feeds: [data stores](../concepts/data-stores.md), [progression and goals](../concepts/progression-and-goals.md)

## 19. Badges
[Watch](https://youtu.be/eYHgLbrCiTM)
- Create badges on the Creator Dashboard and copy the badge ID, which is not the image ID. [4:24](https://youtu.be/eYHgLbrCiTM?t=264)
- Check `UserHasBadgeAsync` before awarding, and check `IsEnabled` from `GetBadgeInfoAsync`. [8:30](https://youtu.be/eYHgLbrCiTM?t=510)
- The short form is `pcall(service.Method, service, args)`. Use a dot, and pass the service as the first argument. [16:47](https://youtu.be/eYHgLbrCiTM?t=1007)
- **Check:** the final script awards the badge when the player already has it. The condition must be `not hasBadge`.
- Feeds: [progression and goals](../concepts/progression-and-goals.md)

## 20. Animations
[Watch](https://youtu.be/zSK7bOoxuig)
- Insert a rig, open the Animation Editor, set keyframes, publish, and use the new ID in an `Animation` object. [8:41](https://youtu.be/zSK7bOoxuig?t=521)
- `LoadAnimation` returns an `AnimationTrack`, which you play and stop. [12:49](https://youtu.be/zSK7bOoxuig?t=769)
- If an animation looks weak, its priority is too low and it blends with idle. Use Action. [16:51](https://youtu.be/zSK7bOoxuig?t=1011)
- Call `AdjustSpeed` after `Play`. [20:57](https://youtu.be/zSK7bOoxuig?t=1257)
- Animation events mark one exact frame, for example the moment a sword hits. Read them with `GetMarkerReachedSignal`. [23:01](https://youtu.be/zSK7bOoxuig?t=1381)
- An animation must belong to the owner of the game, user or group. R6 and R15 animations do not mix. [29:03](https://youtu.be/zSK7bOoxuig?t=1743)
- **Check:** load tracks from the `Animator`. `Humanoid:LoadAnimation` is deprecated.
- Feeds: [animation](../concepts/animation.md)

## 21. Game passes
[Watch](https://youtu.be/nh7MYYL5CGE)
- A pass is bought once and kept forever. Use `MarketplaceService`, not the old GamePassService. [6:37](https://youtu.be/nh7MYYL5CGE?t=397)
- Prompt on the client and grant on the server after `PromptGamePassPurchaseFinished`. [10:41](https://youtu.be/nh7MYYL5CGE?t=641)
- Also check `UserOwnsGamePassAsync` on join, because players can buy the pass on the game's page. [12:48](https://youtu.be/nh7MYYL5CGE?t=768)
- Put a pass tool in the Backpack and in StarterGear, so that it survives a respawn. [20:59](https://youtu.be/nh7MYYL5CGE?t=1259)
- Feeds: [monetization](../concepts/monetization.md)

## 22. Developer products
[Watch](https://youtu.be/n29WMYNTZHs)
- A product can be bought many times. Roblox does not remember what you granted, so your game must. [16:57](https://youtu.be/n29WMYNTZHs?t=1017)
- One server script sets `MarketplaceService.ProcessReceipt`. A table maps each product ID to its grant function. [6:36](https://youtu.be/n29WMYNTZHs?t=396)
- Return `PurchaseGranted` only after the reward is given and saved. In every other case return `NotProcessedYet`, and Roblox will try again. [12:47](https://youtu.be/n29WMYNTZHs?t=767)
- Save `PurchaseId`, so that a repeated receipt does not give the reward twice. [19:02](https://youtu.be/n29WMYNTZHs?t=1142)
- **Check:** the video grants the reward inside an `UpdateAsync` callback. Roblox can run that callback more than once. It is safer to change the reward and the purchase ID together in the player's own saved data.
- Feeds: [monetization](../concepts/monetization.md), [data stores](../concepts/data-stores.md)

## 23. String functions
[Watch](https://youtu.be/tji_rwua5F4)
- `len`, `find` (start and end position), `match` (the text itself), `gmatch` (loop over every match), `split`, `upper`, `lower`, `reverse` and `rep`.
- `gsub` replaces text. The replacement can be a string, a table or a function, and it also returns the number of changes. [4:32](https://youtu.be/tji_rwua5F4?t=272)
- `%w+` means one word. `split` uses a comma unless you give another separator. [10:44](https://youtu.be/tji_rwua5F4?t=644)
- `string.format("%.2f", n)` gives two decimals and `%010d` fills with zeros up to 10 digits. [16:56](https://youtu.be/tji_rwua5F4?t=1016)
- Feeds: [Luau basics](../concepts/luau-basics.md)

## 24. RunService
[Watch](https://youtu.be/Sx6MB6mMsYo)
- Each frame has steps: input, rendering, waiting scripts, physics, then Heartbeat. Choose an event by whether you need to act before rendering, before physics or after physics. [4:30](https://youtu.be/Sx6MB6mMsYo?t=270)
- Multiply movement by `deltaTime`, so that speed is the same on slow and fast devices. [14:48](https://youtu.be/Sx6MB6mMsYo?t=888)
- Disconnect the event when you no longer need it. [12:44](https://youtu.be/Sx6MB6mMsYo?t=764)
- `IsStudio`, `IsServer` and `IsClient` tell a shared module where it is running. [27:16](https://youtu.be/Sx6MB6mMsYo?t=1636)
- **Check:** the video says RenderStepped and Stepped run more often than Heartbeat. Each runs once per frame and only the order differs. The docs now prefer `PreRender`, `PreSimulation` and `PostSimulation`.
- Feeds: [task scheduler](../concepts/task-scheduler.md), [performance](../concepts/performance.md)

## 25. ReplicatedFirst and loading screens
[Watch](https://youtu.be/NIstQ3krceg)
- ReplicatedFirst reaches the client before everything else, so a custom loading screen goes there. [2:25](https://youtu.be/NIstQ3krceg?t=145)
- Call `RemoveDefaultLoadingScreen`, clone your screen into PlayerGui, and destroy it when loading ends. [10:41](https://youtu.be/NIstQ3krceg?t=641)
- `ContentProvider:PreloadAsync` takes a table. Use the index divided by the total as the bar's progress. [18:54](https://youtu.be/NIstQ3krceg?t=1134)
- **Check:** the video preloads every service in the game, which makes players wait. The docs say to preload only what the first screen needs.
- Feeds: [performance](../concepts/performance.md), [onboarding](../concepts/onboarding.md)

## 26. TeleportService
[Watch](https://youtu.be/vNsAGifGCvA)
- One game can hold many places. `TeleportAsync(placeId, {players}, options)` needs a table of players. It does not work in Studio. [10:47](https://youtu.be/vNsAGifGCvA?t=647)
- `TeleportOptions.ShouldReserveServer` creates a private server for that group, which is good for match rooms. [20:56](https://youtu.be/vNsAGifGCvA?t=1256)
- Send small settings such as difficulty with `SetTeleportData` and read them with `player:GetJoinData()`. Keep coins and progress in data stores. [27:04](https://youtu.be/vNsAGifGCvA?t=1624)
- PlaceId names the place. JobId names one running server. [29:04](https://youtu.be/vNsAGifGCvA?t=1744)
- Teleports fail, so retry a limited number of times. [39:14](https://youtu.be/vNsAGifGCvA?t=2354)
- Feeds: [teleport and messaging](../concepts/teleport-and-messaging.md)

## 27. Teams
[Watch](https://youtu.be/2GI7tc6LHfw)
- `AutoAssignable` places new players in the smallest team. [4:37](https://youtu.be/2GI7tc6LHfw?t=277)
- For team spawns, turn off `Neutral` and set `TeamColor`. `BrickColor` changes only the look. [8:50](https://youtu.be/2GI7tc6LHfw?t=530)
- Set `player.Team`, and compare teams before dealing damage to stop friendly fire. [19:05](https://youtu.be/2GI7tc6LHfw?t=1145)
- For team selection, the button fires a remote, and the server sets the team and calls `LoadCharacter`. [23:08](https://youtu.be/2GI7tc6LHfw?t=1388)
- **Check:** the team door opens for everybody while it is open. Use collision groups to let only one team through.
- Feeds: [remotes](../concepts/remotes.md), [physics](../concepts/physics.md)

## 28. Time
[Watch](https://youtu.be/hbBLg9t_Hjc)
- A Unix timestamp counts seconds from 1 January 1970 UTC. `DateTime.now().UnixTimestamp` gives the current one. [2:29](https://youtu.be/hbBLg9t_Hjc?t=149)
- Build dates with `fromUniversalTime` and show them with `FormatLocalTime`. [12:49](https://youtu.be/hbBLg9t_Hjc?t=769)
- Use `os.clock()` to measure how long code takes. [16:54](https://youtu.be/hbBLg9t_Hjc?t=1014)
- **Check:** `tick()` is deprecated, but `os.time()` is fine for simple timestamps. The code redemption runs on the client. Check codes and dates on the server.
- Feeds: [Luau basics](../concepts/luau-basics.md), [liveops](../concepts/liveops.md)

## 29. Humanoid
[Watch](https://youtu.be/MSzs0ran6fE)
- A Humanoid turns a model into a character: `Health`, `MaxHealth`, `WalkSpeed`, `JumpHeight` or `JumpPower`. [2:23](https://youtu.be/MSzs0ran6fE?t=143)
- Raise `MaxHealth` before `Health`, because health cannot go above the maximum. Damage belongs on the server.
- `StateChanged` gives the old and new state. `ChangeState` forces one. [10:35](https://youtu.be/MSzs0ran6fE?t=635)
- `Humanoid:MoveTo` walks in a straight line and `Model:MoveTo` teleports. [18:52](https://youtu.be/MSzs0ran6fE?t=1132)
- Double jump: in Freefall, allow one more `ChangeState(Jumping)` and reset it on Landed. [22:56](https://youtu.be/MSzs0ran6fE?t=1376)
- Feeds: [tools and humanoids](../concepts/tools-and-humanoids.md), [NPCs and pathfinding](../concepts/npcs-and-pathfinding.md)

## 30. Subscriptions
[Watch](https://youtu.be/rmLBSnxGXQA)
- A subscription renews every month until the player cancels. Your account needs ID or phone verification to create one. [6:41](https://youtu.be/rmLBSnxGXQA?t=401)
- The ID is a string that starts with `EXP-`, so keep the quotes. [8:42](https://youtu.be/rmLBSnxGXQA?t=522)
- Check `GetUserSubscriptionStatusAsync` on join and again on `Players.UserSubscriptionStatusChanged`. [12:50](https://youtu.be/rmLBSnxGXQA?t=770)
- A door opened by the server opens for everybody. The video moves it to the client so that only the subscriber sees it open. [19:00](https://youtu.be/rmLBSnxGXQA?t=1140)
- **Check:** an exploiter can open a client-side door. Valuable rewards still need a server check.
- Feeds: [monetization](../concepts/monetization.md)

## 31. Drag detectors
[Watch](https://youtu.be/k7DuVZgDaFI)
- Put a `DragDetector` in a part and players can drag it. No script is needed. [3:23](https://youtu.be/k7DuVZgDaFI?t=203)
- `ResponseStyle` Physical uses forces. Geometric moves the part exactly with the mouse. An anchored part always acts like Geometric. [3:23](https://youtu.be/k7DuVZgDaFI?t=203), [6:45](https://youtu.be/k7DuVZgDaFI?t=405)
- `DragStyle` sets the kind of movement: along a line, on a plane, turning, or with the camera view. A second style works while the player holds a key. [6:45](https://youtu.be/k7DuVZgDaFI?t=405), [9:59](https://youtu.be/k7DuVZgDaFI?t=599), [13:21](https://youtu.be/k7DuVZgDaFI?t=801)
- Lower `MaxForce` so that a part cannot fly away. `Responsiveness` sets how fast it follows. [13:21](https://youtu.be/k7DuVZgDaFI?t=801), [16:40](https://youtu.be/k7DuVZgDaFI?t=1000)
- Limits count from the start of each drag. For a drawer set `ReferenceInstance` to an anchored part, or the drawer moves further with every drag. [23:24](https://youtu.be/k7DuVZgDaFI?t=1404), [26:47](https://youtu.be/k7DuVZgDaFI?t=1607), [30:14](https://youtu.be/k7DuVZgDaFI?t=1814)
- `DragStart`, `DragContinue` and `DragEnd` tell scripts what happens and which player does it. [30:14](https://youtu.be/k7DuVZgDaFI?t=1814), [33:30](https://youtu.be/k7DuVZgDaFI?t=2010)
- `PermissionPolicy` decides who may drag. The video names it but does not show it. [33:30](https://youtu.be/k7DuVZgDaFI?t=2010)
- Feeds: [physics](../concepts/physics.md), [player input](../concepts/player-input.md)

## 32. Camera
[Watch](https://youtu.be/FhCNvyuZ-mE)
- Each player has their own camera, so change it in a LocalScript through `workspace.CurrentCamera`. [6:36](https://youtu.be/FhCNvyuZ-mE?t=396)
- Set `CameraType` to Scriptable before you set `CFrame`, or the default camera overwrites your change. [8:41](https://youtu.be/FhCNvyuZ-mE?t=521)
- Tween the camera's CFrame from one part to another for a cutscene. [12:43](https://youtu.be/FhCNvyuZ-mE?t=763)
- To spectate, set `CameraSubject` to another player's Humanoid. [25:07](https://youtu.be/FhCNvyuZ-mE?t=1507)
- A wider field of view feels faster and a narrow one zooms in.
- `WorldToScreenPoint` turns a 3D position into a screen position, for example to fly a coin to the counter. [20:56](https://youtu.be/FhCNvyuZ-mE?t=1256)
- Feeds: [camera](../concepts/camera.md)

## 33. Controller vibration
[Watch](https://youtu.be/V4VmhlfDliE)
- Test with Studio's controller emulator. Check `IsVibrationSupported` and `IsMotorSupported` first. [6:34](https://youtu.be/V4VmhlfDliE?t=394)
- A motor value goes from 0 (off) to 1 (strongest), and it stays on until you set it to 0. [8:39](https://youtu.be/V4VmhlfDliE?t=519)
- A small module with start, stop and a duration keeps this tidy. [12:44](https://youtu.be/V4VmhlfDliE?t=764)
- **Check:** the docs now recommend the `HapticEffect` object for new work.
- Feeds: [player input](../concepts/player-input.md)

## 34. Lighting
[Watch](https://youtu.be/222FqNznlkU)
- `Ambient` colours indoor places and `OutdoorAmbient` colours outdoor places. [2:27](https://youtu.be/222FqNznlkU?t=147)
- Add effects under Lighting: SunRays, ColorCorrection, Bloom, Blur, DepthOfField, Sky and Atmosphere. [4:35](https://youtu.be/222FqNznlkU?t=275)
- `ClockTime` is a number from 0 to 24. Add minutes in a loop with `SetMinutesAfterMidnight` for a day and night cycle. [12:49](https://youtu.be/222FqNznlkU?t=769)
- Street lamps listen to `GetPropertyChangedSignal("ClockTime")` and turn on between 18 and 6. [19:00](https://youtu.be/222FqNznlkU?t=1140)
- Feeds: [lighting and effects](../concepts/lighting-and-effects.md)

## 35. Pathfinding
[Watch](https://youtu.be/ckA4fVkAjIA)
- `MoveTo` alone walks into walls. `PathfindingService` finds waypoints around them. [2:27](https://youtu.be/ckA4fVkAjIA?t=147)
- Wrap `ComputeAsync` in `pcall` and also check `path.Status`. [14:51](https://youtu.be/ckA4fVkAjIA?t=891)
- Walk to each waypoint, wait for `MoveToFinished`, and jump when the waypoint's action is Jump. [10:41](https://youtu.be/ckA4fVkAjIA?t=641)
- `Costs` makes some materials or labelled zones less attractive, so the NPC avoids lava. A larger `AgentRadius` keeps it away from edges. [18:52](https://youtu.be/ckA4fVkAjIA?t=1132)
- A chasing NPC measures the distance to each player and follows the nearest one in range. [27:04](https://youtu.be/ckA4fVkAjIA?t=1624)
- **Check:** use `math.huge` to forbid a zone completely. A high number only discourages it.
- Feeds: [NPCs and pathfinding](../concepts/npcs-and-pathfinding.md)

## 36. Physics
[Watch](https://youtu.be/0Dt-Ab8czPw)
- An assembly is a group of rigidly connected parts, and physics moves it as one. Force moves it and torque turns it. [4:25](https://youtu.be/0Dt-Ab8czPw?t=265)
- `LinearVelocity` keeps a speed and `AngularVelocity` keeps a spin. Both need an attachment. [6:29](https://youtu.be/0Dt-Ab8czPw?t=389)
- `AlignPosition` and `AlignOrientation` make a pet follow. The goal is the root position minus LookVector times 3 plus RightVector times 3. [14:45](https://youtu.be/0Dt-Ab8czPw?t=885)
- For a ragdoll, turn off `BreakJointsOnDeath` and replace each Motor6D with a BallSocketConstraint. Keep the neck fixed. [18:56](https://youtu.be/0Dt-Ab8czPw?t=1136)
- For a projectile, change velocity by gravity times `deltaTime` every frame, then move by the average of the old and new velocity. [33:11](https://youtu.be/0Dt-Ab8czPw?t=1991)
- Feeds: [physics](../concepts/physics.md), [CFrames and vectors](../concepts/cframe-and-vectors.md)

## 37. Raycasting
[Watch](https://youtu.be/u6I17z6ggUg)
- A ray is an origin and a direction. The length of the direction is the range. The result has `Instance`, `Position`, `Material`, `Normal` and `Distance`. [6:36](https://youtu.be/u6I17z6ggUg?t=396)
- From A to B the direction is `B - A`. For a fixed range use `(B - A).Unit * range`. [23:14](https://youtu.be/u6I17z6ggUg?t=1394)
- `RaycastParams` chooses which objects to ignore. Ignore the shooter's own character. [15:03](https://youtu.be/u6I17z6ggUg?t=903)
- Build the ignore list again for each shot. A list that only grows is a memory leak. [29:23](https://youtu.be/u6I17z6ggUg?t=1763)
- `Spherecast`, `Blockcast` and `Shapecast` are rays with volume. [33:36](https://youtu.be/u6I17z6ggUg?t=2016)
- **Check:** the gun trusts the origin sent by the client. The server must check distance, fire rate and that the shooter is alive.
- Feeds: [raycasting](../concepts/raycasting.md), [security](../concepts/security.md)
