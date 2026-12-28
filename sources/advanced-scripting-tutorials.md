---
tags: [source, video, scripting]
---
# GnomeCode: Advanced Scripting Tutorials

The [full playlist](https://www.youtube.com/playlist?list=PLtMUa6NlF10e4fXN-sGK_QHs3akBCYyo-). Notes are in my own words. **Check** marks advice that is outdated or unsafe compared with the current Roblox docs.

## Local scripts
[Watch](https://youtu.be/myaGOnACzSY)
- A LocalScript changes only that player's copy of the game. It is like editing a web page in your own browser. [0:21](https://youtu.be/myaGOnACzSY?t=21)
- It runs from StarterGui, StarterPack, StarterPlayer and the character. It does not run from Workspace. [2:29](https://youtu.be/myaGOnACzSY?t=149)
- A GUI button that opens a door locally opens it for one player only. Start a test with two players to see it. [6:37](https://youtu.be/myaGOnACzSY?t=397)
- To change the game for everyone, ask the server through a RemoteEvent.
- Feeds: [client-server model](../concepts/client-server-model.md), [remotes](../concepts/remotes.md)

## Module scripts
[Watch](https://youtu.be/HoLIx9tvT8w)
- A module returns one value, usually a table. Other scripts load it with `require`.
- Good first use: a table of fruit with prices and colours that many scripts share. [2:26](https://youtu.be/HoLIx9tvT8w?t=146)
- Second use: functions, such as `Fruit.spawnFruit(name)`. Check that the name exists before you spawn. [4:27](https://youtu.be/HoLIx9tvT8w?t=267)
- Feeds: [module scripts](../concepts/module-scripts.md)

## The dark arts of troubleshooting
[Watch](https://youtu.be/aFKaY-PmR08)
- Understand a script before you paste it. You cannot fix code you do not understand.
- Format the document first, then look for red underlines. [2:24](https://youtu.be/aFKaY-PmR08?t=144)
- The Output gives the script and the line. Click it to jump there. [6:27](https://youtu.be/aFKaY-PmR08?t=387)
- "Attempt to index nil with X" means the thing before `X` is nil, not `X` itself.
- Capital letters matter: `Vector3`, `Humanoid`.
- A logic error gives no message. Add prints to see how far the code gets. [10:28](https://youtu.be/aFKaY-PmR08?t=628)
- Breakpoints pause the game so you can read every value in the Watch and Call Stack windows. [14:36](https://youtu.be/aFKaY-PmR08?t=876)
- Read the docs for the function. Example: `MoveTo` gives up after 8 seconds, which explains an NPC that stops. [18:41](https://youtu.be/aFKaY-PmR08?t=1121)
- When you ask for help, say what you expected, what happened, and what you tried. [20:44](https://youtu.be/aFKaY-PmR08?t=1244)
- Feeds: [debugging](../concepts/debugging.md)

## TweenService
[Watch](https://youtu.be/SySp1wTsCkY)
- `TweenInfo` holds the time, style, direction, repeat count and reverse. A repeat count of -1 loops forever. [2:30](https://youtu.be/SySp1wTsCkY?t=150)
- One tween can change several properties at once.
- Anchor the part, or physics fights the tween.
- Feeds: [tweening](../concepts/tweening.md)

## Lerping
[Watch](https://youtu.be/R-xurNJtx7M)
- `a:Lerp(b, alpha)` gives a point between a and b. 0 is the start and 1 is the end. [2:26](https://youtu.be/R-xurNJtx7M?t=146)
- On `Heartbeat`, add `deltaTime` to a timer and use `timer / total` as alpha. Disconnect when it reaches 1. [4:26](https://youtu.be/R-xurNJtx7M?t=266)
- You can change the target while it moves. A tween cannot do that. [8:34](https://youtu.be/R-xurNJtx7M?t=514)
- Feeds: [tweening](../concepts/tweening.md), [CFrames and vectors](../concepts/cframe-and-vectors.md)

## Raycasting
[Watch](https://youtu.be/Wl3mXFlRPo4)
- The direction from A to B is `B - A`. [0:24](https://youtu.be/Wl3mXFlRPo4?t=24)
- Use it for line of sight: cast from the enemy to the player and see whether the first hit belongs to the player.
- **Check:** `RaycastFilterType.Blacklist` is the old name. Use `Exclude`. [4:36](https://youtu.be/Wl3mXFlRPo4?t=276)
- Feeds: [raycasting](../concepts/raycasting.md)

## How to secure your game against exploiters
[Watch](https://youtu.be/2jvahdJnQRI)
- An exploiter can read everything the client has, including ReplicatedStorage and LocalScripts. [0:23](https://youtu.be/2jvahdJnQRI?t=23)
- If the client sends the price, it can send zero or a negative number and gain gold. Keep prices on the server. [2:25](https://youtu.be/2jvahdJnQRI?t=145)
- Nearby players can own the physics of loose parts. Use `part:SetNetworkOwner(nil)` for zombies and coins. [6:32](https://youtu.be/2jvahdJnQRI?t=392)
- `Touched` can be faked. Check the distance on the server too. [8:33](https://youtu.be/2jvahdJnQRI?t=513)
- Speed check: every half second compare distance over time with the allowed speed plus some margin. Falling is faster than walking, so tune it. [10:33](https://youtu.be/2jvahdJnQRI?t=633)
- Fly check: cast rays down and count how long the player stays in the air. [16:46](https://youtu.be/2jvahdJnQRI?t=1006)
- Move a suspect back to the last good place. Do not ban, because lag looks the same as cheating. [22:51](https://youtu.be/2jvahdJnQRI?t=1371)
- **Check:** use `os.clock()` instead of `tick()`. Roblox now also offers [server authority](../concepts/server-authority.md), which checks movement for you.
- Feeds: [security](../concepts/security.md), [physics](../concepts/physics.md)

## Object oriented programming
[Watch](https://youtu.be/2NVNKPr-7HE)
- An object keeps its data and its functions together. A constructor such as `Food.new` makes one.
- `__index` tells Luau where to look when the object itself does not have a field. [4:33](https://youtu.be/2NVNKPr-7HE?t=273)
- A method called with `:` receives the object as `self`. [8:39](https://youtu.be/2NVNKPr-7HE?t=519)
- Use it only when you have many similar things. A single system does not need it. [12:44](https://youtu.be/2NVNKPr-7HE?t=764)
- Feeds: [metatables and OOP](../concepts/metatables-and-oop.md)

## CollectionService
[Watch](https://youtu.be/UsPYgIW3rv8)
- Tag every sliding door and let one script run them all. Fix a bug once and every door is fixed. [2:28](https://youtu.be/UsPYgIW3rv8?t=148)
- **Check:** also listen to `GetInstanceAddedSignal`, or doors that appear later will not work. Studio has tag editing built in, so no plugin is needed.
- Feeds: [collection service and attributes](../concepts/collection-service-and-attributes.md)
