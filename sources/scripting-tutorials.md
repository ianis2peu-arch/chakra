---
tags: [source, video, scripting, advanced]
---
# Suphi Kaner: Scripting Tutorials

The [full playlist](https://www.youtube.com/playlist?list=PLbar9g_csd57fT1C-2k1wqcXR94M-hf0q). These are long and advanced lessons. Notes are in my own words. **Check** marks advice that is outdated or unsafe compared with the current Roblox docs.

## Packet, a networking library
[Watch](https://youtu.be/WoIElUdj64A)
- Packet replaces remotes and sends less data. You name each packet and list the type of each value, the same on both sides. [2:26](https://youtu.be/WoIElUdj64A?t=146)
- Choose the smallest type that fits. A `U8` holds 0 to 255 in one byte. A bigger number wraps around to zero, so pick the range with care. [6:29](https://youtu.be/WoIElUdj64A?t=389)
- Key names cost nothing, because both sides already know them. [10:33](https://youtu.be/WoIElUdj64A?t=633)
- Eight booleans fit in one byte. A fixed list of messages costs one byte per message, because only its number is sent. [25:04](https://youtu.be/WoIElUdj64A?t=1504)
- Requests to a client have a time limit, so an exploiter cannot leave the server waiting forever. [16:46](https://youtu.be/WoIElUdj64A?t=1006)
- The server throws away a message above a size limit. [49:42](https://youtu.be/WoIElUdj64A?t=2982)
- The gain comes from two things: putting many calls into one, and small types. For one call with no data, a normal remote was smaller (14 bytes against 17). For 1,000 calls it was about 14 KB against 1 KB. [58:00](https://youtu.be/WoIElUdj64A?t=3480)
- Do not put many messages into one unreliable remote. If it is lost, all of them are lost. [49:42](https://youtu.be/WoIElUdj64A?t=2982)
- **Check:** start with normal remotes. Use a library like this only when you measured a network problem.
- Feeds: [networking optimisation](../concepts/networking-optimisation.md), [remotes](../concepts/remotes.md)

## Global Framework
[Watch](https://youtu.be/SVLFkdeh6c8)
- A module and a plugin that share types and values between scripts and keep autocomplete working. [2:31](https://youtu.be/SVLFkdeh6c8?t=151)
- Start a game in three stages. First every script runs and registers its things. Then they initialise. Then they start. A loop that never ends belongs only in the last stage. [39:34](https://youtu.be/SVLFkdeh6c8?t=2374)
- This solves the random order in which scripts run. [35:26](https://youtu.be/SVLFkdeh6c8?t=2126)
- For inheritance, copying the functions is faster than a long chain of `__index`. [45:45](https://youtu.be/SVLFkdeh6c8?t=2745)
- Example game: connect `PlayerAdded`, then also loop over the players who are already there. [1:16:20](https://youtu.be/SVLFkdeh6c8?t=4580)
- Keep trying to load the data while the player is online, and show the player to other scripts only after loading. Save only if the data was loaded. [1:26:37](https://youtu.be/SVLFkdeh6c8?t=5197), [1:34:56](https://youtu.be/SVLFkdeh6c8?t=5696)
- `BindToClose` keeps the server alive until the last save is done. [1:37:03](https://youtu.be/SVLFkdeh6c8?t=5823)
- When a client says it touched a coin, the server looks the coin up in its own list. Two players can touch the same coin at once. [2:10:11](https://youtu.be/SVLFkdeh6c8?t=7811)
- **Check:** the video waits five seconds instead of using session locking. That can lose or copy items if the old server saves late. Use a session lock. The distance check for the coin is left as a to-do, so add it.
- Feeds: [project structure](../concepts/project-structure.md), [data stores](../concepts/data-stores.md), [metatables and OOP](../concepts/metatables-and-oop.md), [Luau types](../concepts/luau-types.md)

## AnimationController
[Watch](https://youtu.be/ZPviBfpPloE)
- Doors and props can use the animation editor too. Add an AnimationController with an Animator, and join the parts with Motor6Ds. [0:25](https://youtu.be/ZPviBfpPloE?t=25)
- The offsets `C0` and `C1` decide the point it turns around, so a door turns at its edge. [2:27](https://youtu.be/ZPviBfpPloE?t=147)
- An animation event such as "pause" lets a script stop the door while it is open. [6:33](https://youtu.be/ZPviBfpPloE?t=393)
- The test with hundreds of moving doors: animation used about 16 ms of CPU and no network while moving. Server tweens used about 60 ms and 1,800 KB per second. Physics used about 32 ms and 41 KB per second. [18:51](https://youtu.be/ZPviBfpPloE?t=1131), [22:56](https://youtu.be/ZPviBfpPloE?t=1376)
- Only the physics door carries a player who stands on it. [16:44](https://youtu.be/ZPviBfpPloE?t=1004)
- Feeds: [animation](../concepts/animation.md), [tweening](../concepts/tweening.md), [networking optimisation](../concepts/networking-optimisation.md)

## AnimationController synchronisation
[Watch](https://youtu.be/AkF-4x7qfzM)
- A key frame always takes the shortest turn. For a full spin add key frames less than 180 degrees apart. [4:31](https://youtu.be/AkF-4x7qfzM?t=271)
- A late client plays from the first frame and does not skip. A player who joins later starts at the right moment. [12:50](https://youtu.be/AkF-4x7qfzM?t=770)
- A paused animation costs the same as a stopped one. [16:54](https://youtu.be/AkF-4x7qfzM?t=1014)
- For a door that never goes out of step, the server sets an attribute with the wanted state, and each client plays towards it. [25:08](https://youtu.be/AkF-4x7qfzM?t=1508)
- `frame.CFrame:PointToObjectSpace(playerPosition).Z` tells which side the player is on, so the door opens away from them. [31:23](https://youtu.be/AkF-4x7qfzM?t=1883)
- Leave a little unused time at both ends, because an animation that reaches its end stops and jumps back. [35:32](https://youtu.be/AkF-4x7qfzM?t=2132)
- Feeds: [animation](../concepts/animation.md), [attributes](../concepts/collection-service-and-attributes.md)

## Tower Defense (7 hours)
[Watch](https://youtu.be/UamdKI7k4Mw)
- The main idea is a deterministic game. Server and clients run the same steps from the same start time and the same random seed, so they reach the same result. The server never sends enemy positions. [2:28](https://youtu.be/UamdKI7k4Mw?t=148)
- The game counts in ticks. Each heartbeat works out which tick it should be, from the server time, and catches up. Do not use delta time for the rules of such a game. [17:00](https://youtu.be/UamdKI7k4Mw?t=1020), [19:05](https://youtu.be/UamdKI7k4Mw?t=1145)
- The video uses 48 ticks per second. Between 30 and 60 is sensible, because more forces slow devices to run several ticks in one frame. [1:29:05](https://youtu.be/UamdKI7k4Mw?t=5345)
- Never loop over a dictionary when the order matters. The order can differ on each machine. Use an array or a linked list. [23:15](https://youtu.be/UamdKI7k4Mw?t=1395)
- For the same reason sort `GetChildren()` by something unique, such as the name. [3:55:35](https://youtu.be/UamdKI7k4Mw?t=14135)
- The path is cut into thousands of small steps made once at the start. An enemy only stores its step number. [1:02:17](https://youtu.be/UamdKI7k4Mw?t=3737)
- Every two studs there is a waypoint that fires an event. A tower listens to the waypoints where the path enters and leaves its range, so no distance check runs each frame. [4:31](https://youtu.be/UamdKI7k4Mw?t=271), [1:31:08](https://youtu.be/UamdKI7k4Mw?t=5468)
- One `workspace:BulkMoveTo` with the `FireCFrameChanged` mode moves all enemies at once. [1:20:47](https://youtu.be/UamdKI7k4Mw?t=4847)
- To remove an item from the middle of an array quickly, move the last item into its place. [1:24:54](https://youtu.be/UamdKI7k4Mw?t=5094)
- A tower that appears must also look for enemies that are already inside its range. Without this a slow tower speeds enemies up when they leave. [4:01:40](https://youtu.be/UamdKI7k4Mw?t=14500)
- Keep an unlimited speed value and clamp only the value you use. Then slowing and restoring always match. [3:14:11](https://youtu.be/UamdKI7k4Mw?t=11651)
- New towers are ordered for a tick a few seconds in the future, so players with a slow connection still build at the same time. [4:22:18](https://youtu.be/UamdKI7k4Mw?t=15738)
- Adding two random numbers gives a bell curve. Its middle moves with the difficulty and picks stronger enemies. [3:49:22](https://youtu.be/UamdKI7k4Mw?t=13762)
- Both sides must use up the random numbers in the same order. The server still draws the number for the sideways offset, although it has no models. [5:38:17](https://youtu.be/UamdKI7k4Mw?t=20297)
- The server side has no models at all, only numbers. A `WorldModel` outside Workspace lets it raycast against a tower without sending it to clients. [5:44:32](https://youtu.be/UamdKI7k4Mw?t=20672)
- The server checks who owns a tower, whether it stands on a platform, and that it is destroyed only once. The client does the same checks only to save messages. [6:46:15](https://youtu.be/UamdKI7k4Mw?t=24375), [7:02:47](https://youtu.be/UamdKI7k4Mw?t=25367)
- Decimal numbers can differ slightly between processors. Use whole numbers for rules, and let the server send the few values that come from decimals. [6:48:19](https://youtu.be/UamdKI7k4Mw?t=24499)
- Players who join late need the current towers and either a round start event or the state of the round. [7:06:52](https://youtu.be/UamdKI7k4Mw?t=25612)
- **Check:** the checks for coins and owned towers are left as a to-do. Also check the type of every argument, for example that the position is a `CFrame` and the tower name exists. Both sides know the seed, so an exploiter can predict the waves.
- Feeds: [networking optimisation](../concepts/networking-optimisation.md), [npcs and pathfinding](../concepts/npcs-and-pathfinding.md), [performance](../concepts/performance.md), [security](../concepts/security.md), [raycasting](../concepts/raycasting.md), [tables and loops](../concepts/tables-and-loops.md), [cframe and vectors](../concepts/cframe-and-vectors.md)


## Linked List / Signals
[Watch](https://youtu.be/DTEraIOfoS0)
- In a linked list every item points to the next one. In a doubly linked list it also points to the one before, so an item can be removed without a search. [0:27](https://youtu.be/DTEraIOfoS0?t=27), [1:14:08](https://youtu.be/DTEraIOfoS0?t=4448)
- `table.remove` in the middle moves all later items down. This is written in C and is fast. In the tests about 500 items had to move before a linked list won. [12:47](https://youtu.be/DTEraIOfoS0?t=767)
- Choose by features, not by speed. The speed matters only with about 5,000 items or more and changes at the front. [14:50](https://youtu.be/DTEraIOfoS0?t=890)
- While you loop over a dictionary you may remove items, but you must never add new ones. While you loop forward over an array, removing an earlier item makes the loop skip one. A linked list allows both. [41:31](https://youtu.be/DTEraIOfoS0?t=2491), [57:45](https://youtu.be/DTEraIOfoS0?t=3465), [1:14:08](https://youtu.be/DTEraIOfoS0?t=4448)
- Loop over an array backwards when you remove items in the loop. [53:42](https://youtu.be/DTEraIOfoS0?t=3222)
- `task.defer` hides these problems, because the functions run after the loop is finished. [59:51](https://youtu.be/DTEraIOfoS0?t=3591)
- With `SignalBehavior` set to Deferred, a function connected during a fire does not run for that fire. With Immediate the result can be different, so do not depend on the order. [31:18](https://youtu.be/DTEraIOfoS0?t=1878)
- Bindable events run the newest connection first. Do not build game rules on that order. [20:59](https://youtu.be/DTEraIOfoS0?t=1259)
- A custom signal can keep finished threads and use them again. This saves the cost of a new thread for each call. [1:22:20](https://youtu.be/DTEraIOfoS0?t=4940), [1:40:44](https://youtu.be/DTEraIOfoS0?t=6044)
- Feeds: [events and signals](../concepts/events-and-signals.md), [tables and loops](../concepts/tables-and-loops.md), [task scheduler](../concepts/task-scheduler.md)


## RemoteFunction
[Watch](https://youtu.be/A14qFAyFYhQ)
- Never call `InvokeClient` on a normal RemoteFunction. If the client does not answer, the server thread waits forever and leaks memory. [0:24](https://youtu.be/A14qFAyFYhQ?t=24)
- Safe replacement: send a RemoteEvent, yield the thread, and start a `task.delay` that resumes it with `nil` after about five seconds. When the answer comes first, cancel the delay. [2:30](https://youtu.be/A14qFAyFYhQ?t=150), [6:39](https://youtu.be/A14qFAyFYhQ?t=399)
- Keep a list of waiting threads for each player and remove the empty list, so nothing stays behind. [8:41](https://youtu.be/A14qFAyFYhQ?t=521)
- An answer can arrive when nobody asked. The server must ignore it. [10:45](https://youtu.be/A14qFAyFYhQ?t=645)
- `debug.setmemorycategory` gives a script its own line in the Developer Console (F9), which makes a leak easy to see. [0:24](https://youtu.be/A14qFAyFYhQ?t=24)
- **Check:** the version matches answers by order only. Send a number with each question, so that a late answer cannot be used for the next question. Also clear the list when a player leaves.
- Feeds: [remotes](../concepts/remotes.md), [memory leaks](../concepts/memory-leaks.md), [security](../concepts/security.md), [debugging](../concepts/debugging.md)


## Curves & Tweening
[Watch](https://youtu.be/OAZvYqbzOWI)
- A `FloatCurve` holds points of time and value and draws a smooth line through them. Each point can be constant, linear or cubic. [0:25](https://youtu.be/OAZvYqbzOWI?t=25)
- A `Vector3Curve` holds three of these, for X, Y and Z. This gives a curved path through points in the world. [17:00](https://youtu.be/OAZvYqbzOWI?t=1020)
- Use the distance between points divided by the speed as the time. Then the part moves at an even pace. [27:13](https://youtu.be/OAZvYqbzOWI?t=1633)
- `workspace:GetServerTimeNow()` with the modulus operator puts a looping platform at the same place for all players, without sending data. [39:40](https://youtu.be/OAZvYqbzOWI?t=2380)
- `TweenService:GetValue(alpha, style, direction)` gives the easing number only, so you can use it on anything. [41:45](https://youtu.be/OAZvYqbzOWI?t=2505)
- With streaming on, set the path model to Atomic, so all its points arrive together. Listen to `ChildAdded` and `ChildRemoved`, and clean up when the model leaves. [29:14](https://youtu.be/OAZvYqbzOWI?t=1754), [31:23](https://youtu.be/OAZvYqbzOWI?t=1883)
- `GetChildren()` has no fixed order, so name the points with numbers. [33:27](https://youtu.be/OAZvYqbzOWI?t=2007)
- Feeds: [tweening](../concepts/tweening.md), [instance streaming](../concepts/instance-streaming.md), [networking optimisation](../concepts/networking-optimisation.md), [metatables and oop](../concepts/metatables-and-oop.md)


## Luau Type Checking
[Watch](https://youtu.be/eRVDL7xlN8g)
- Types only help you while you write. A wrong type gives a warning in the editor and does not stop the game. [2:26](https://youtu.be/eRVDL7xlN8g?t=146)
- `--!strict` works out the types from the values. `--!nonstrict` often gives `any`, which hides mistakes. The video prefers strict. [20:57](https://youtu.be/eRVDL7xlN8g?t=1257)
- `number?` means a number or nil. [10:38](https://youtu.be/eRVDL7xlN8g?t=638)
- Give a long type a name with `type`, and use `export type` so other modules can use it as `Module.TypeName`. [16:48](https://youtu.be/eRVDL7xlN8g?t=1008)
- **Check:** the video is older than the current type solver, so some messages and defaults have changed. The idea is the same. See the Luau docs.
- Feeds: [luau types](../concepts/luau-types.md), [module scripts](../concepts/module-scripts.md)


## Hoverboard
[Watch](https://youtu.be/uKzVmOdPKRQ)
- When a player sits down, the server gives them network ownership of the board with `seat:SetNetworkOwner(player)`. A LocalScript then moves it, so it reacts at once. [2:34](https://youtu.be/uKzVmOdPKRQ?t=154), [4:34](https://youtu.be/uKzVmOdPKRQ?t=274)
- Each step shoots a ray down. The closer the ground, the stronger a `VectorForce` pushes up. [18:48](https://youtu.be/uKzVmOdPKRQ?t=1128)
- Add the speed of the board to the end of the ray. This stops the bouncing and also sees hills in front. [27:04](https://youtu.be/uKzVmOdPKRQ?t=1624)
- An `AlignOrientation` holds the wanted direction. `look:Cross(yAxis)` always gives a flat right vector. [10:39](https://youtu.be/uKzVmOdPKRQ?t=639)
- Multiply the turning speed by delta time, so it does not depend on the frame rate. [29:08](https://youtu.be/uKzVmOdPKRQ?t=1748)
- Air drag grows with the speed squared. Tilting against the movement also slows the board and reduces drifting. [31:14](https://youtu.be/uKzVmOdPKRQ?t=1874), [33:16](https://youtu.be/uKzVmOdPKRQ?t=1996)
- **Check:** the player controls the physics of the board, so an exploiter can fly or teleport with it. Check the speed and position on the server when it matters.
- Feeds: [physics](../concepts/physics.md), [cframe and vectors](../concepts/cframe-and-vectors.md), [raycasting](../concepts/raycasting.md), [security](../concepts/security.md)

## Flight Physics
[Watch](https://youtu.be/V3nKBCnJOKQ)
- Air pushes against each flat side of a part. The force is the dot product of the air direction and the side, times the area, times the speed squared, times the air density. [4:34](https://youtu.be/V3nKBCnJOKQ?t=274), [39:37](https://youtu.be/V3nKBCnJOKQ?t=2377)
- Use `part:GetVelocityAtPosition(part.Position)`, not the speed of the whole plane. Each wing then feels its own air, and the plane stops rolling by itself. [47:50](https://youtu.be/V3nKBCnJOKQ?t=2870)
- Hinges with a servo act as flaps. Attributes on each hinge say how far it turns for the W, S, A and D keys. [33:21](https://youtu.be/V3nKBCnJOKQ?t=2001)
- Shoot a short ray out of each side. If another part of the plane blocks it, that side gets no air. [52:03](https://youtu.be/V3nKBCnJOKQ?t=3123)
- `workspace.GlobalWind` is easy to add to the air speed. [58:14](https://youtu.be/V3nKBCnJOKQ?t=3494)
- Make the air thinner with height. This limits how high a plane can go without an invisible wall. [1:02:23](https://youtu.be/V3nKBCnJOKQ?t=3743)
- Start with a small air density. A large value can make the forces explode and crash Studio. [41:40](https://youtu.be/V3nKBCnJOKQ?t=2500)
- Feeds: [physics](../concepts/physics.md), [cframe and vectors](../concepts/cframe-and-vectors.md), [raycasting](../concepts/raycasting.md)


## Content Streaming
[Watch](https://youtu.be/d8pqcfxqmek)
- With streaming on, the server sends only the parts near the player. A part that a client does not have costs no network data when it moves. [2:25](https://youtu.be/d8pqcfxqmek?t=145)
- Inside the minimum radius parts are sent first. Between the minimum and the target radius they are sent when there is time. [4:27](https://youtu.be/d8pqcfxqmek?t=267)
- Keep the minimum radius clearly smaller than the target radius. If they are equal and the integrity mode waits for the minimum radius, the game pauses all the time. [6:30](https://youtu.be/d8pqcfxqmek?t=390)
- `ReplicationFocus` can point to another part, for example a drone the player controls. [8:31](https://youtu.be/d8pqcfxqmek?t=511)
- Opportunistic stream-out removes far parts at once. The video suggests it for worlds with many moving parts, and low memory mode for worlds that stand still. [12:36](https://youtu.be/d8pqcfxqmek?t=756), [16:40](https://youtu.be/d8pqcfxqmek?t=1000)
- An Atomic model arrives and leaves as one piece. A nonatomic model stays as an empty shell, and its attributes still reach the client. [18:40](https://youtu.be/d8pqcfxqmek?t=1120), [20:47](https://youtu.be/d8pqcfxqmek?t=1247)
- Persistent models are always there. You can also make a model persistent for one player with `AddPersistentPlayer`. [22:49](https://youtu.be/d8pqcfxqmek?t=1369)
- Moving things to ReplicatedStorage on the client is not the same as streaming. The server still sends their changes. [14:39](https://youtu.be/d8pqcfxqmek?t=879)
- A low-detail mesh can stand in for a model that is streamed out. It is made in Studio, not while the game runs. [24:54](https://youtu.be/d8pqcfxqmek?t=1494), [26:54](https://youtu.be/d8pqcfxqmek?t=1614)
- Feeds: [instance streaming](../concepts/instance-streaming.md), [performance](../concepts/performance.md), [networking optimisation](../concepts/networking-optimisation.md)


## Optimizing Tweens
[Watch](https://youtu.be/ZJnMimf9n5Y)
- A tween on the server sends every step to every client. In the test one part used about 1.5 KB per second. [0:27](https://youtu.be/ZJnMimf9n5Y?t=27)
- Better: the server sends the part, the tween settings and the goal once. Each client plays the tween itself. It also looks smoother. [2:27](https://youtu.be/ZJnMimf9n5Y?t=147), [8:34](https://youtu.be/ZJnMimf9n5Y?t=514)
- `TweenInfo` cannot go through a remote. Send a table and build the `TweenInfo` on the client. [4:29](https://youtu.be/ZJnMimf9n5Y?t=269), [6:31](https://youtu.be/ZJnMimf9n5Y?t=391)
- After the tween time the server sets the final values itself, so both sides agree. [14:48](https://youtu.be/ZJnMimf9n5Y?t=888)
- If a new tween starts early, cancel the old delayed step. [18:58](https://youtu.be/ZJnMimf9n5Y?t=1138)
- **Check:** clean the table of threads when a part is destroyed. Players who join during a tween do not see it, only the end. A moving part that players stand on or that blocks them can differ from the server for a short time.
- Feeds: [tweening](../concepts/tweening.md), [networking optimisation](../concepts/networking-optimisation.md), [remotes](../concepts/remotes.md)


## Stop exploiters setting humanoid states
[Watch](https://youtu.be/hr_8svt1n1E)
- A player who is close to an unanchored NPC can get network ownership of it. Then their client can set its state to Dead, and it dies for everyone. [0:25](https://youtu.be/hr_8svt1n1E?t=25)
- Three ways to stop it: anchor the root part, call `rootPart:SetNetworkOwner(nil)`, or turn the Dead state off on the server. [2:25](https://youtu.be/hr_8svt1n1E?t=145), [4:32](https://youtu.be/hr_8svt1n1E?t=272)
- With the Dead state off, the server turns it on again itself when the health is zero, and then sets the state. [6:33](https://youtu.be/hr_8svt1n1E?t=393)
- `SetNetworkOwner(nil)` is the simplest, but the server must then calculate the physics of every NPC. [4:32](https://youtu.be/hr_8svt1n1E?t=272)
- **Check:** with the third way an exploiter can still move the NPC or make it fall over. For enemies that matter keep the owner on the server.
- Feeds: [security](../concepts/security.md), [physics](../concepts/physics.md), [npcs and pathfinding](../concepts/npcs-and-pathfinding.md)


## Replication, Client-Server Model
[Watch](https://youtu.be/Ng1uYpFcpOA)
- Each computer has its own copy of the game. The server sends messages, and an honest client copies the change. An exploiter can ignore it or lie. [0:25](https://youtu.be/Ng1uYpFcpOA?t=25), [2:25](https://youtu.be/Ng1uYpFcpOA?t=145)
- Changes to properties, attributes, scripts and new instances go from the server to the clients, not back. [8:44](https://youtu.be/Ng1uYpFcpOA?t=524), [10:51](https://youtu.be/Ng1uYpFcpOA?t=651)
- What does go from a client to the server: the position of parts it owns, its own character movement, humanoid states of models it owns, and equipping or dropping its own tools. [8:44](https://youtu.be/Ng1uYpFcpOA?t=524), [12:54](https://youtu.be/Ng1uYpFcpOA?t=774), [17:04](https://youtu.be/Ng1uYpFcpOA?t=1024)
- Health changed by a client stays on that client. [12:54](https://youtu.be/Ng1uYpFcpOA?t=774)
- Test it yourself: start a local server with one player and compare both windows. The network stats show how much is sent. [4:30](https://youtu.be/Ng1uYpFcpOA?t=270)
- Feeds: [client server model](../concepts/client-server-model.md), [security](../concepts/security.md), [physics](../concepts/physics.md)


## Inverse Kinematics, HingeConstraint
[Watch](https://youtu.be/8fV-XOOj6O4)
- An `IKControl` bends a chain of joints so that the end reaches a target. You set the chain root (upper arm), the end effector (hand) and the target (an attachment on the steering wheel). [2:21](https://youtu.be/8fV-XOOj6O4?t=141), [4:25](https://youtu.be/8fV-XOOj6O4?t=265)
- Type Transform copies position and rotation. LookAt turns the head to a point. A pole decides where the elbow points. [6:27](https://youtu.be/8fV-XOOj6O4?t=387), [8:28](https://youtu.be/8fV-XOOj6O4?t=508)
- Make the control when the character is added, switch it on when they sit, and off when they stand. [20:54](https://youtu.be/8fV-XOOj6O4?t=1254), [22:56](https://youtu.be/8fV-XOOj6O4?t=1376)
- When two controls touch the same body, the higher priority runs later. The body turns first, then the hands. [53:51](https://youtu.be/8fV-XOOj6O4?t=3231)
- A weight a little below 1, such as 0.999, lets the head give up when the target is behind it. [51:44](https://youtu.be/8fV-XOOj6O4?t=3104)
- To share the camera direction, send it only when the angle changed enough and at least 0.1 seconds passed. Always send the last value after the wait, or the server keeps an old direction. [29:09](https://youtu.be/8fV-XOOj6O4?t=1749), [35:14](https://youtu.be/8fV-XOOj6O4?t=2114), [37:15](https://youtu.be/8fV-XOOj6O4?t=2235)
- Show your own player's value at once, and the others from the server value. [49:40](https://youtu.be/8fV-XOOj6O4?t=2980)
- **Check:** the server should check that the value is a `Vector3` and make its length 1, because `NaN` or a huge vector can come from an exploiter. The workarounds for bugs in this video may no longer be needed.
- Feeds: [animation](../concepts/animation.md), [networking optimisation](../concepts/networking-optimisation.md), [cframe and vectors](../concepts/cframe-and-vectors.md), [security](../concepts/security.md)


## Random, Infinite Obby
[Watch](https://youtu.be/gJg48CFb39Q)
- `Random.new(seed)` always gives the same list of numbers for the same seed. Server and all clients can build the same level without sending it. [2:50](https://youtu.be/gJg48CFb39Q?t=170), [4:51](https://youtu.be/gJg48CFb39Q?t=291)
- Sort the list of models by name first, because `GetChildren()` has no fixed order. [6:56](https://youtu.be/gJg48CFb39Q?t=416)
- Each model has a Start and an End part. Pivot the new model on the End of the last one, and add models when the player is within 200 studs. [8:58](https://youtu.be/gJg48CFb39Q?t=538), [10:58](https://youtu.be/gJg48CFb39Q?t=658)
- A "Chance" attribute puts a model in the list more than once, so it is chosen more often. [13:01](https://youtu.be/gJg48CFb39Q?t=781), [15:03](https://youtu.be/gJg48CFb39Q?t=903)
- **Check:** in this video the client tells the server how much damage it took and that it got a point. An exploiter can send a negative number or endless points. The server must know the level from the seed and decide itself. The far parts are never removed, so also delete old models.
- Feeds: [tables and loops](../concepts/tables-and-loops.md), [security](../concepts/security.md), [networking optimisation](../concepts/networking-optimisation.md)


## Sync Time Between Server And Client
[Watch](https://youtu.be/FfCs6ASfcuc)
- A clock on each client that agrees with the server gives day and night and round timers without sending data every second. [0:25](https://youtu.be/FfCs6ASfcuc?t=25)
- `os.time()` comes from the computer of the player and can be changed. `os.clock()` is different on every machine. [2:32](https://youtu.be/FfCs6ASfcuc?t=152), [6:37](https://youtu.be/FfCs6ASfcuc?t=397)
- The video asks the server for its clock once and adds half of the ping. [8:39](https://youtu.be/FfCs6ASfcuc?t=519), [10:42](https://youtu.be/FfCs6ASfcuc?t=642)
- For a round, send only the end time once. Each client counts down to it. [12:47](https://youtu.be/FfCs6ASfcuc?t=767), [14:47](https://youtu.be/FfCs6ASfcuc?t=887)
- **Check:** today use `workspace:GetServerTimeNow()`. It does this for you.
- Feeds: [networking optimisation](../concepts/networking-optimisation.md), [task scheduler](../concepts/task-scheduler.md), [lighting and effects](../concepts/lighting-and-effects.md)

## Teleporting, Places, Server Communication, DataStore
[Watch](https://youtu.be/c4DymnlVuL0)
- One experience can have several places. Use only `TeleportAsync`; the older teleport functions are replaced by it. It can fail, so call it in `pcall`. [6:33](https://youtu.be/c4DymnlVuL0?t=393), [8:34](https://youtu.be/c4DymnlVuL0?t=514)
- Teleporting does not work in Studio. Publish and test in the real game. [10:40](https://youtu.be/c4DymnlVuL0?t=640)
- A reserved server is a private copy of a place that you enter with an access code. `game.PrivateServerId` tells which one you are in, and it is empty on a normal server. [18:52](https://youtu.be/c4DymnlVuL0?t=1132), [29:04](https://youtu.be/c4DymnlVuL0?t=1744)
- Because only one reserved server runs for one id, it can load its data at the start and save it once in `BindToClose`. [24:55](https://youtu.be/c4DymnlVuL0?t=1495), [33:05](https://youtu.be/c4DymnlVuL0?t=1985)
- MessagingService sends the player count of one server to the others, for example to show it above a door. [39:24](https://youtu.be/c4DymnlVuL0?t=2364), [41:27](https://youtu.be/c4DymnlVuL0?t=2487)
- Lua detail: `a:f(x)` is the same as `a.f(a, x)`. This is why `pcall(store.GetAsync, store, key)` works. [8:34](https://youtu.be/c4DymnlVuL0?t=514)
- **Check:** the video pastes the access code into the script by hand. Better save the code in a data store or memory store. Save also at a regular time, not only when the server closes, because a crash loses everything. Console cross-play settings can open two servers for one code, so two servers may write the same key.
- Feeds: [teleport and messaging](../concepts/teleport-and-messaging.md), [data stores](../concepts/data-stores.md)


## Projectile Physics
[Watch](https://youtu.be/OlZk66luZYo)
- To hit a point after a chosen time: velocity = direction / time + up * gravity * time / 2. [4:35](https://youtu.be/OlZk66luZYo?t=275), [6:39](https://youtu.be/OlZk66luZYo?t=399), [8:47](https://youtu.be/OlZk66luZYo?t=527)
- `ApplyImpulse(velocity * mass)` gives the same result as setting the velocity. [4:35](https://youtu.be/OlZk66luZYo?t=275)
- The logarithm of the distance gives a natural flight time: short throws are quick, long throws do not take forever. [10:54](https://youtu.be/OlZk66luZYo?t=654)
- To hit a moving target, aim at its position plus its velocity times the flight time. [14:56](https://youtu.be/OlZk66luZYo?t=896)
- Set the network owner to nil, so the ball does not stutter when it changes owner. [12:55](https://youtu.be/OlZk66luZYo?t=775)
- Feeds: [physics](../concepts/physics.md), [cframe and vectors](../concepts/cframe-and-vectors.md)


## DataStore (Saving & Loading Player Data)
[Watch](https://youtu.be/B446FyN1xtc)
- Keep a folder of default values. Copy it into each player and fill in the saved values. A new value then has a default for old players. [4:40](https://youtu.be/B446FyN1xtc?t=280), [10:46](https://youtu.be/B446FyN1xtc?t=646)
- If loading fails, kick the player and do not save. A `loaded` table makes sure that only loaded data is saved. [8:45](https://youtu.be/B446FyN1xtc?t=525), [16:57](https://youtu.be/B446FyN1xtc?t=1017)
- `BindToClose` waits until all players are saved. You have about 30 seconds. [18:59](https://youtu.be/B446FyN1xtc?t=1139)
- A trade during leaving can copy items. Destroy the data folder as soon as it is read for saving, so that a late trade fails. [18:59](https://youtu.be/B446FyN1xtc?t=1139), [20:59](https://youtu.be/B446FyN1xtc?t=1259)
- Other scripts wait for the folder with a time limit, because it never appears when loading failed. [23:01](https://youtu.be/B446FyN1xtc?t=1381)
- **Check:** `SetAsync` without a session lock can still lose or copy items when a player changes servers quickly. Use `UpdateAsync` with a lock, retry after errors and save every few minutes. Also start the save for players who were already there when the script connected.
- Feeds: [data stores](../concepts/data-stores.md), [security](../concepts/security.md)


## Multi Thread, Parallel Scripts, MicroProfiler
[Watch](https://youtu.be/BbIPalpAfaI)
- Ctrl+Alt+F6 opens the MicroProfiler and Ctrl+P pauses it. Wide frames are slow frames. [0:25](https://youtu.be/BbIPalpAfaI?t=25), [2:25](https://youtu.be/BbIPalpAfaI?t=145)
- Put `debug.profilebegin("name")` and `debug.profileend()` around your code to see it there. [4:36](https://youtu.be/BbIPalpAfaI?t=276)
- Scripts normally run one after another, even with many cores. [6:36](https://youtu.be/BbIPalpAfaI?t=396)
- For parallel work a script must be inside an Actor and use `ConnectParallel` or `task.desynchronize()`. Scripts in the same Actor still run one after another, so use several Actors. [10:40](https://youtu.be/BbIPalpAfaI?t=640), [12:46](https://youtu.be/BbIPalpAfaI?t=766), [14:48](https://youtu.be/BbIPalpAfaI?t=888)
- Go back with `task.synchronize()` before you change parts. That code waits for all parallel work. [14:48](https://youtu.be/BbIPalpAfaI?t=888), [16:55](https://youtu.be/BbIPalpAfaI?t=1015)
- Do not depend on the order in which scripts run. [16:55](https://youtu.be/BbIPalpAfaI?t=1015)
- Feeds: [parallel luau](../concepts/parallel-luau.md), [performance](../concepts/performance.md), [debugging](../concepts/debugging.md)


## Minimap
[Watch](https://youtu.be/fsom_THrNhE)
- A `ViewportFrame` shows copies of the map parts from a camera high above. A small field of view makes the picture flat. [2:26](https://youtu.be/fsom_THrNhE?t=146), [4:30](https://youtu.be/fsom_THrNhE?t=270)
- A viewport draws again only when its camera or its parts change. So the video moves the finished picture and redraws only when the player enters a new chunk. [6:34](https://youtu.be/fsom_THrNhE?t=394), [8:37](https://youtu.be/fsom_THrNhE?t=517), [10:44](https://youtu.be/fsom_THrNhE?t=644)
- Integer part = which chunk, remainder (modulus) = where in the chunk. [8:37](https://youtu.be/fsom_THrNhE?t=517)
- The camera height and the chunk size must fit the field of view exactly, or the picture jumps at the border. [14:52](https://youtu.be/fsom_THrNhE?t=892)
- Player markers move every frame, but the map does not. [25:15](https://youtu.be/fsom_THrNhE?t=1515)
- For a big map show only the parts of the current chunk. [27:17](https://youtu.be/fsom_THrNhE?t=1637)
- Feeds: [camera](../concepts/camera.md), [gui building](../concepts/gui-building.md), [performance](../concepts/performance.md)


## Slice / Cut Parts
[Watch](https://youtu.be/JV8W8C-8o_c)
- Cutting means `SubtractAsync` two times with a big block, once above and once below the cut. Then remove the old part. [2:31](https://youtu.be/JV8W8C-8o_c?t=151), [45:47](https://youtu.be/JV8W8C-8o_c?t=2747)
- The cut is a CFrame made with `CFrame.fromMatrix` from the start point, the end point and the camera direction. The three axes must be at 90 degrees, so use the cross product. [33:22](https://youtu.be/JV8W8C-8o_c?t=2002), [39:36](https://youtu.be/JV8W8C-8o_c?t=2376)
- `Activated` is not enough for dragging a tool. Use `InputBegan` and `InputEnded` and remember which input started it. [12:54](https://youtu.be/JV8W8C-8o_c?t=774), [16:58](https://youtu.be/JV8W8C-8o_c?t=1018)
- Do not send the mouse position every frame. Send it when it moved more than a few studs, and move the target smoothly on your own client. [25:12](https://youtu.be/JV8W8C-8o_c?t=1512), [27:15](https://youtu.be/JV8W8C-8o_c?t=1635)
- These functions take time. Make both halves first, then parent them and push them apart. Anchor the old part while you wait. [54:04](https://youtu.be/JV8W8C-8o_c?t=3244), [56:04](https://youtu.be/JV8W8C-8o_c?t=3364)
- On touch, hold the camera still while cutting and ignore touches on the thumbstick. [1:06:22](https://youtu.be/JV8W8C-8o_c?t=3982)
- **Check:** the video itself says that the server must repeat every check: is the part in the allowed folder, is it close enough, and is the CFrame valid. Each cut costs a lot, so also limit how often and how small.
- Feeds: [tools and humanoids](../concepts/tools-and-humanoids.md), [cframe and vectors](../concepts/cframe-and-vectors.md), [player input](../concepts/player-input.md), [security](../concepts/security.md)


## Flying Physics
[Watch](https://youtu.be/FYl0JvUZq4I)
- `ContextActionService:BindAction` gives a key and a touch button for one function. Return `Pass` if other actions should also get the key. [0:41](https://youtu.be/FYl0JvUZq4I?t=41), [4:47](https://youtu.be/FYl0JvUZq4I?t=287), [27:33](https://youtu.be/FYl0JvUZq4I?t=1653)
- While flying, set the humanoid state to Physics. A `VectorForce` holds the character up and an `AlignOrientation` turns it. [8:53](https://youtu.be/FYl0JvUZq4I?t=533), [10:54](https://youtu.be/FYl0JvUZq4I?t=654)
- Force to float = mass times gravity. Read `AssemblyMass`, because tools and accessories change it. [15:07](https://youtu.be/FYl0JvUZq4I?t=907)
- Drag stops the character. A power of about 1.2 feels better than the real 2, because it also stops slow movement. [17:13](https://youtu.be/FYl0JvUZq4I?t=1033), [19:17](https://youtu.be/FYl0JvUZq4I?t=1157)
- `Humanoid.MoveDirection` works for keyboard, touch and gamepad. [23:25](https://youtu.be/FYl0JvUZq4I?t=1405)
- `CFrame.lookAt` fails when you look straight up or down. Choose another up vector then. [33:49](https://youtu.be/FYl0JvUZq4I?t=2029)
- Set a flag before a `task.wait`, so that a second key press cannot start flying twice. [37:49](https://youtu.be/FYl0JvUZq4I?t=2269)
- **Check:** the client owns its character, so flying is easy to cheat. If flying is a paid or earned power, the server must know who may fly.
- Feeds: [player input](../concepts/player-input.md), [physics](../concepts/physics.md), [animation](../concepts/animation.md), [tools and humanoids](../concepts/tools-and-humanoids.md)


## Cars With Suspension
[Watch](https://youtu.be/FVOowr2DXbM)
- Each wheel uses a `CylindricalConstraint` (up and down, and turning) and a `SpringConstraint`. [5:20](https://youtu.be/FVOowr2DXbM?t=320), [11:29](https://youtu.be/FVOowr2DXbM?t=689), [13:30](https://youtu.be/FVOowr2DXbM?t=810)
- Give the constraint limits, so the spring never gets to zero length. [11:29](https://youtu.be/FVOowr2DXbM?t=689)
- Put the wheels and the body in collision groups that do not touch each other. [5:20](https://youtu.be/FVOowr2DXbM?t=320), [7:27](https://youtu.be/FVOowr2DXbM?t=447)
- A low and central weight stops the car from rolling over. [54:27](https://youtu.be/FVOowr2DXbM?t=3267)
- Top speed: motor angular velocity = max speed divided by wheel radius. [44:12](https://youtu.be/FVOowr2DXbM?t=2652)
- Turn the front attachments with a short tween, so steering looks smooth. [48:18](https://youtu.be/FVOowr2DXbM?t=2898), [50:24](https://youtu.be/FVOowr2DXbM?t=3024)
- Disconnect the old event when the player leaves the seat, or each event runs twice. [33:57](https://youtu.be/FVOowr2DXbM?t=2037), [36:00](https://youtu.be/FVOowr2DXbM?t=2160)
- When leaving, move the player to the highest of several exit points, so they do not end up under the ground. [1:02:43](https://youtu.be/FVOowr2DXbM?t=3763)
- **Check:** the driver owns the car, so an exploiter can move it anywhere. Check its speed on the server.
- Feeds: [physics](../concepts/physics.md), [memory leaks](../concepts/memory-leaks.md), [security](../concepts/security.md)


## Greedy Meshing Algorithm
[Watch](https://youtu.be/L6P86i5O9iU)
- Voxel games join neighbouring blocks of the same kind into one larger part. In the example 256 parts became 163. [0:27](https://youtu.be/L6P86i5O9iU?t=27)
- First join along Z, then join columns with the same length along X. A third axis works in the same way. [4:32](https://youtu.be/L6P86i5O9iU?t=272), [12:42](https://youtu.be/L6P86i5O9iU?t=762), [19:01](https://youtu.be/L6P86i5O9iU?t=1141)
- Work on tables first and create the parts only at the end. [8:39](https://youtu.be/L6P86i5O9iU?t=519)
- Fewer parts draw faster, but the calculation takes longer. When a block changes, it is simplest to build the chunk again. [19:01](https://youtu.be/L6P86i5O9iU?t=1141), [21:03](https://youtu.be/L6P86i5O9iU?t=1263)
- Feeds: [performance](../concepts/performance.md), [tables and loops](../concepts/tables-and-loops.md)


## Loops Perfectly Timed
[Watch](https://youtu.be/hOdxbcfqLEc)
- `task.wait(1)` always waits a little more than one second, so a loop slowly gets late. [0:25](https://youtu.be/hOdxbcfqLEc?t=25)
- Wait for `delay - os.clock() % delay` to stay on the clock. [4:28](https://youtu.be/hOdxbcfqLEc?t=268), [6:30](https://youtu.be/hOdxbcfqLEc?t=390)
- A loop cannot wait less than one frame. For faster steps add up the delta time on Heartbeat and run the step several times. [8:35](https://youtu.be/hOdxbcfqLEc?t=515), [10:35](https://youtu.be/hOdxbcfqLEc?t=635)
- Limit how many steps run in one frame, or a slow device gets slower and slower. (This is my addition.)
- Feeds: [task scheduler](../concepts/task-scheduler.md)


## Compress / Optimize Datastore
[Watch](https://youtu.be/ws3-gfJXw_U)
- One key holds about 4 million characters. Measure with `#HttpService:JSONEncode(data)`. [0:24](https://youtu.be/ws3-gfJXw_U?t=24), [2:31](https://youtu.be/ws3-gfJXw_U?t=151)
- Round numbers first. Saving 433507 for 433.507 also removes long decimal errors. In the test this went from about 70,000 to 176,000 parts in one key. [6:42](https://youtu.be/ws3-gfJXw_U?t=402), [8:47](https://youtu.be/ws3-gfJXw_U?t=527)
- Save x, y, z one after another in one list and not in a small table for each part. [10:50](https://youtu.be/ws3-gfJXw_U?t=650), [12:58](https://youtu.be/ws3-gfJXw_U?t=778)
- Writing numbers with 90 different characters and joining them into one string gave about 297,000 parts. [15:00](https://youtu.be/ws3-gfJXw_U?t=900), [37:34](https://youtu.be/ws3-gfJXw_U?t=2254)
- Some characters, such as the double quote, take two places in JSON. [21:05](https://youtu.be/ws3-gfJXw_U?t=1265)
- **Check:** do the rounding first. Special text formats are hard to read and to repair, so use them only for large builds. Always save a version number with the data. Today a `buffer` can also be saved in a data store and is simpler than your own text format.
- Feeds: [data stores](../concepts/data-stores.md)


## Stop Hackers / Exploiters
[Watch](https://youtu.be/SFAwwmb8G6o)
- An exploiter can run anything that a LocalScript can run, read your LocalScripts and fire your remotes with any value. [4:25](https://youtu.be/SFAwwmb8G6o?t=265)
- For every number from a client check in this order: is it a number, is it not `NaN` (`x == x`), is it above zero, round it down, and does the player have enough. [4:25](https://youtu.be/SFAwwmb8G6o?t=265), [6:27](https://youtu.be/SFAwwmb8G6o?t=387), [8:33](https://youtu.be/SFAwwmb8G6o?t=513), [10:34](https://youtu.be/SFAwwmb8G6o?t=634)
- Touched events can be faked. The client reports touches for its own character, and it can move parts it owns, or its character, to the item. [12:39](https://youtu.be/SFAwwmb8G6o?t=759), [14:43](https://youtu.be/SFAwwmb8G6o?t=883), [16:43](https://youtu.be/SFAwwmb8G6o?t=1003)
- Setting the owner of the character to nil stops this but makes walking feel slow, so do not do it. [18:44](https://youtu.be/SFAwwmb8G6o?t=1124)
- Better: the server remembers the last good position and time, works out the speed, and refuses if it is too high. Leave some room for lag. [20:47](https://youtu.be/SFAwwmb8G6o?t=1247), [22:52](https://youtu.be/SFAwwmb8G6o?t=1372)
- A destroyed part can still be sent through a remote. Check that its parent is not nil. A debounce alone does not fix this. [31:03](https://youtu.be/SFAwwmb8G6o?t=1863), [33:04](https://youtu.be/SFAwwmb8G6o?t=1984), [35:09](https://youtu.be/SFAwwmb8G6o?t=2109)
- **Check:** teleports, falls and vehicles are also fast, so tell your check about them. Mark an item as taken before you give the reward. Roblox now also has server authority, which solves much of the movement problem.
- Feeds: [security](../concepts/security.md), [remotes](../concepts/remotes.md), [server authority](../concepts/server-authority.md)


## How To Structure Your Project
[Watch](https://youtu.be/YsXijBUUmmM)
- One Script on the server and one LocalScript on the client load all modules. All game code is in modules. [0:25](https://youtu.be/YsXijBUUmmM?t=25), [12:51](https://youtu.be/YsXijBUUmmM?t=771)
- First load all, then call `initialize` on all, then `initiate` on all. A module may use the others only in the last step. This fixes problems with the load order. [4:31](https://youtu.be/YsXijBUUmmM?t=271)
- ReplicatedFirst is a good place for your own loading screen. [14:52](https://youtu.be/YsXijBUUmmM?t=892)
- **Check:** the video puts the modules in `_G`, which gives no autocomplete and hides mistakes in names. A normal `require` is safer.
- Feeds: [project structure](../concepts/project-structure.md), [module scripts](../concepts/module-scripts.md)


## Metatables
[Watch](https://youtu.be/bk8UVm-gxBs)
- `__index` runs only when a key is missing. It can be a function, for example to calculate a value once and keep it, or another table. [0:27](https://youtu.be/bk8UVm-gxBs?t=27), [2:33](https://youtu.be/bk8UVm-gxBs?t=153), [4:39](https://youtu.be/bk8UVm-gxBs?t=279)
- `__call`, `__add`, `__eq` and `__tostring` let a table act like a function or a number, compare by value and print nicely. [4:39](https://youtu.be/bk8UVm-gxBs?t=279), [6:40](https://youtu.be/bk8UVm-gxBs?t=400), [18:55](https://youtu.be/bk8UVm-gxBs?t=1135), [21:01](https://youtu.be/bk8UVm-gxBs?t=1261)
- Put shared functions in the class table and not in each object. This saves memory. [14:52](https://youtu.be/bk8UVm-gxBs?t=892), [16:55](https://youtu.be/bk8UVm-gxBs?t=1015)
- `__add` should return a new object and not change the old one. [18:55](https://youtu.be/bk8UVm-gxBs?t=1135)
- Feeds: [metatables and oop](../concepts/metatables-and-oop.md)


## Ski Lifts, Trains, Airplanes, Boats, Cars
[Watch](https://youtu.be/srQQewc548g)
- An invisible anchored target jumps from point to point, and an `AlignPosition` and an `AlignOrientation` pull the model behind it. [12:49](https://youtu.be/srQQewc548g?t=769), [21:05](https://youtu.be/srQQewc548g?t=1265)
- Wait time = distance divided by speed, so the model arrives just when the target moves on. [16:56](https://youtu.be/srQQewc548g?t=1016), [19:00](https://youtu.be/srQQewc548g?t=1140)
- Total length divided by the wanted distance, then rounded, gives the number of cabins. [37:28](https://youtu.be/srQQewc548g?t=2248), [39:33](https://youtu.be/srQQewc548g?t=2373)
- If each client moves the models, the network use fell from about 5 KB to 0.2 KB per second. The server only moves the targets. [47:45](https://youtu.be/srQQewc548g?t=2865), [51:53](https://youtu.be/srQQewc548g?t=3113)
- Things that swing on a hinge look different on each client, and seats do not work on client-only models. Keep those on the server. [51:53](https://youtu.be/srQQewc548g?t=3113), [53:56](https://youtu.be/srQQewc548g?t=3236)
- Feeds: [physics](../concepts/physics.md), [networking optimisation](../concepts/networking-optimisation.md)


## Pathfinding, Client VS Server, Unlimited Humanoids
[Watch](https://youtu.be/JyMxrcqEzu8)
- The server keeps only the goal of each NPC as an attribute. Each client creates the model, finds the path and plays the animations. The network use is then almost zero. [0:23](https://youtu.be/JyMxrcqEzu8?t=23), [12:48](https://youtu.be/JyMxrcqEzu8?t=768), [17:00](https://youtu.be/JyMxrcqEzu8?t=1020)
- 200 NPCs run by the server were jerky. The same number run by the client was smooth. [4:28](https://youtu.be/JyMxrcqEzu8?t=268)
- Far NPCs are moved to ReplicatedStorage and jump to the goal without pathfinding. [25:09](https://youtu.be/JyMxrcqEzu8?t=1509), [27:09](https://youtu.be/JyMxrcqEzu8?t=1629)
- Path costs make an NPC avoid water. `agentRadius` and `agentHeight` must fit the model. [29:11](https://youtu.be/JyMxrcqEzu8?t=1751), [31:15](https://youtu.be/JyMxrcqEzu8?t=1875)
- If the NPC does not reach a waypoint in time, move it there. [37:26](https://youtu.be/JyMxrcqEzu8?t=2246)
- **Check:** each client sees the NPC in a slightly different place. For fighting, the server must decide from its own data who is near and what is hit.
- Feeds: [npcs and pathfinding](../concepts/npcs-and-pathfinding.md), [networking optimisation](../concepts/networking-optimisation.md), [animation](../concepts/animation.md), [security](../concepts/security.md)


## Snake Game, scripting basics
[Watch](https://youtu.be/mZMuWkc0cYg)
- A first lesson on variables, loops, functions, scope and tables. Always use `local`. [0:23](https://youtu.be/mZMuWkc0cYg?t=23), [2:23](https://youtu.be/mZMuWkc0cYg?t=143), [4:27](https://youtu.be/mZMuWkc0cYg?t=267)
- `pairs` goes through all keys. `ipairs` goes through 1, 2, 3 and stops at a gap. [6:28](https://youtu.be/mZMuWkc0cYg?t=388)
- Snake trick: do not move every part. Take the last part and put it at the front. [21:00](https://youtu.be/mZMuWkc0cYg?t=1260), [23:07](https://youtu.be/mZMuWkc0cYg?t=1387)
- Add a part only when the character moved a certain distance. [17:00](https://youtu.be/mZMuWkc0cYg?t=1020), [19:00](https://youtu.be/mZMuWkc0cYg?t=1140)
- Clean up the parts and the table when the character is removed. [25:09](https://youtu.be/mZMuWkc0cYg?t=1509)
- Feeds: [luau basics](../concepts/luau-basics.md), [tables and loops](../concepts/tables-and-loops.md)

## Motor6D Transform
[Watch](https://youtu.be/BRYp2-rdpXQ)
- `Motor6D.Transform` is applied to all motors together, just before the physics step. This is faster than changing `C0` or `C1` one by one. [0:25](https://youtu.be/BRYp2-rdpXQ?t=25)
- Transform is not copied from the server to the clients. So each side can move the part in its own way. [2:28](https://youtu.be/BRYp2-rdpXQ?t=148)
- Door example: the server only changes an `angle` attribute. Each client sees the change and tweens the door. The server jumps straight to the final angle, so its NPCs can walk through. [8:43](https://youtu.be/BRYp2-rdpXQ?t=523), [12:48](https://youtu.be/BRYp2-rdpXQ?t=768)
- In the test 25 ms per frame for motors against 28 ms for `BulkMoveTo`. That is a small difference on one computer. The simpler code is the bigger gain. [16:55](https://youtu.be/BRYp2-rdpXQ?t=1015), [18:55](https://youtu.be/BRYp2-rdpXQ?t=1135)
- Feeds: [animation](../concepts/animation.md), [tweening](../concepts/tweening.md), [networking optimisation](../concepts/networking-optimisation.md), [performance](../concepts/performance.md)


## PI and Radians
[Watch](https://youtu.be/HycTEVPs5g4)
- Pi is the length around a circle divided by its width, about 3.14. [0:28](https://youtu.be/HycTEVPs5g4?t=28)
- One radian is the angle where the curved edge is as long as the radius. A full circle is 2 × pi radians, so 180 degrees is pi. [2:29](https://youtu.be/HycTEVPs5g4?t=149)
- Roblox angles in `CFrame.Angles` are in radians. Write `math.rad(90)`. (This is my addition.)
- Feeds: [cframe and vectors](../concepts/cframe-and-vectors.md)


## Modulus Operator
[Watch](https://youtu.be/hsyDKyS8zUc)
- `x % n` is the remainder. It counts from 0 up to just below `n` and then starts at 0 again.
- To get 1 to 5 again and again, use `(i - 1) % 5 + 1`. [3:24](https://youtu.be/hsyDKyS8zUc?t=204)
- One loop can make a grid: `x = i % size` and `z = math.floor(i / size)`, with `i` starting at 0. [3:24](https://youtu.be/hsyDKyS8zUc?t=204)
- Feeds: [luau basics](../concepts/luau-basics.md), [tables and loops](../concepts/tables-and-loops.md)


## ipairs vs pairs
[Watch](https://youtu.be/Dpl7Ek29DRs)
- `ipairs` goes through 1, 2, 3 in order. `pairs` goes through every key, and you may not depend on the order.
- **Check:** the video describes `ipairs` as a loop up to the length of the table. In fact it stops at the first `nil`. In new Luau code you can also write `for key, value in myTable do`.
- Feeds: [tables and loops](../concepts/tables-and-loops.md)
