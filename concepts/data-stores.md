---
tags: [scripting, data]
---
# Data stores

Permanent storage shared by every server of the game. Server scripts only.

## The shape that works

1. On join: load once, inside `pcall`, into a server table.
2. During play: read and change only that table.
3. Save on a timer, on leave, on shutdown, and while processing a purchase.

```lua
local store = DataStoreService:GetDataStore("PlayerData")

local function load(player)
	local ok, data = pcall(store.GetAsync, store, "User_" .. player.UserId)
	if not ok then
		player:Kick("Your data could not load. Please rejoin.") -- or let them play, but never save
		return
	end
	sessions[player] = data or { Coins = 0, Items = {} }
end

local function save(player)
	local data = sessions[player]
	if not data then return end -- never loaded, so never overwrite
	pcall(store.UpdateAsync, store, "User_" .. player.UserId, function() return data end)
end

game:BindToClose(function() -- 30 seconds at most, so save everyone in parallel
	-- task.spawn a save per player, then wait until all are done
end)
```

This is a sketch. It has no [session locking](#session-locking), so do not use it as is for a game with trading.

## Rules

- **One key per player** (`User_<id>`), one table inside. Things that change together must live in one key.
- `UpdateAsync` when the new value depends on the old one or two servers may write. `SetAsync` for a blind overwrite.
- The `UpdateAsync` callback must not yield. Returning `nil` cancels the write.
- **A failed load must never lead to a save.** Otherwise default data replaces real progress.
- Retries: exponential backoff, random jitter, a maximum, and *in order per key*. An old retry can land after a newer save.
- A failed write may still have happened. Check with `GetAsync` and `UseCache = false`.
- Give each player's autosave a random start offset. The docs sample saves every 180 s.
- Studio uses the live data once API access is on. Use a separate test game.

## Session locking

Two servers can hold the same player for a moment: slow save, quick rejoin, teleport. Whichever saves last wins, and with trading that duplicates items. The fix is to write a lock ID in the key inside the same `UpdateAsync` that loads the data, refuse to load while someone else's fresh lock is there, and release it with the final save. Locks need an expiry in case a server crashes. A maintained library does this for you; check that it is maintained. The docs call **DataStore2 legacy** and advise against it for new games.

## What can be saved

Numbers, strings, booleans, tables, buffers. Not Instances, Vector3, CFrame or Color3, so convert them to numbers first. Not NaN or infinity. No mixed tables.

## Limits (docs, December 2026)

| Limit | Value |
|---|---|
| Value size | 4,194,304 characters per key |
| Key, store and scope names | 50 characters each |
| Per key | 25 MB read and 4 MB write per minute |
| Reads, whole game | 300 + 40 × players per minute |
| Writes, whole game | 300 + 20 × players per minute |
| Storage | 500 MB + 1 MB per lifetime player |

`UpdateAsync` costs a read and a write. Data is compressed for you, so do not compress it yourself. Older tutorials that build their own compression solved a problem the platform now handles.

## Ordered data stores

Numbers only, sorted, no versions. Use for all-time leaderboards: `GetSortedAsync(false, 100)`. For weekly boards use [memory stores](memory-stores.md).

## Undo

Versions are kept for 30 days, one per key per UTC hour. Take a snapshot through Open Cloud before shipping any change to save code.

## Privacy

Put the UserId in the key so Roblox can process deletion requests automatically with a `User_{UserId}` template.

## Connects to

[memory stores](memory-stores.md) · [monetization](monetization.md) for receipts · [security](security.md) · [module scripts](module-scripts.md)

## Sources

- [Data stores (docs)](https://create.roblox.com/docs/cloud-services/data-stores), [best practices](https://create.roblox.com/docs/cloud-services/data-stores/best-practices), [limits and errors](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits), [player data and purchasing](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing), [versioning and caching](https://create.roblox.com/docs/cloud-services/data-stores/versioning-listing-and-caching)
