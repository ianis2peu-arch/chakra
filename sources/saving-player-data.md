---
tags: [source, video, scripting, data]
---
# GnomeCode: Saving Player Data

The [full playlist](https://www.youtube.com/playlist?list=PLtMUa6NlF10dzytn5ZSJXnR6wVArmRRl1). Notes are in my own words. **Check** marks advice that is outdated or unsafe compared with the current Roblox docs.

## How to save parts and models
[Watch](https://youtu.be/YbjsoMFVndU)
- Save the smallest thing that lets you rebuild the object. This is called serialization.
- If the model already exists in your game, save only its name and clone the matching model from ServerStorage on load. [0:23](https://youtu.be/YbjsoMFVndU?t=23)
- A data store cannot hold a `Vector3`, `Color3` or Instance. Save the X, Y and Z numbers, and do the same for size, colour and rotation. [4:28](https://youtu.be/YbjsoMFVndU?t=268)
- Save an enum, such as the part shape, by its name. [12:43](https://youtu.be/YbjsoMFVndU?t=763)
- A matching deserialize function reads the numbers and builds the part again. [8:35](https://youtu.be/YbjsoMFVndU?t=515)
- A new player has no saved data, so start with an empty table. [14:46](https://youtu.be/YbjsoMFVndU?t=886)
- **Check:** the example stores values by position in a list. Named keys such as `size` and `color` are safer, because you can add a new one later without breaking old saves.
- Feeds: [data stores](../concepts/data-stores.md)

## Save player data with data stores
[Watch](https://youtu.be/H-cDbjd5-bs)
- Keep the live data of all players in one table on the server, with the user id as the key. Load it on join and save it on leave. [0:00](https://youtu.be/H-cDbjd5-bs?t=0)
- Save only if there is loaded data. Saving an empty table after a failed load wipes the player. [3:18](https://youtu.be/H-cDbjd5-bs?t=198)
- Put each call in `pcall` and try up to five times with a wait between. [3:18](https://youtu.be/H-cDbjd5-bs?t=198), [6:35](https://youtu.be/H-cDbjd5-bs?t=395)
- After five failed loads, kick the player with a clear message. This is better than playing with wrong data. [9:50](https://youtu.be/H-cDbjd5-bs?t=590)
- Connect the visible leaderstats value and the table, so both always have the same number. [13:06](https://youtu.be/H-cDbjd5-bs?t=786)
- Data stores work in Studio only after you publish the game and turn on API access. [13:06](https://youtu.be/H-cDbjd5-bs?t=786)
- `BindToClose` gives 30 seconds. Start one `task.spawn` for each player, so the saves run together. [16:29](https://youtu.be/H-cDbjd5-bs?t=989), [19:43](https://youtu.be/H-cDbjd5-bs?t=1183)
- **Check:** this uses `SetAsync` without a session lock and saves only at the end. Use `UpdateAsync`, save every few minutes and remove the player from the table after saving. Also, `BindToClose` does not wait for threads that you started with `task.spawn`. Count them and wait until all are done.
- Feeds: [data stores](../concepts/data-stores.md)
