---
tags: [concept, scripting, networking]
---
# Teleport and messaging

## Teleport
Moves players to another place or server. Server only: `TeleportService:TeleportAsync(placeId, players, options)`. The client `Teleport()` is deprecated.

```lua
local options = Instance.new("TeleportOptions")
options.ReservedServerId = HttpService:GenerateGUID(false) -- a private match
local ok, err = pcall(function()
	return TeleportService:TeleportAsync(PLACE_ID, team, options)
end)
```
- Reuse the same ID to send more people to the same reserved server. Older videos use `ReserveServerAsync` and access codes. That still works but is the old way.
- Set only one of `ReservedServerId`, `VipServerId` or `ServerInstanceId`.
- A call can succeed and the teleport still fail. Handle `TeleportInitFailed`, wait (15 s when `Flooded`), and retry a few times.
- `SetTeleportData` is visible to the player and can be faked. Use it for "which door", never for coins. Real data goes through [data stores](data-stores.md) or [memory stores](memory-stores.md).
- Save the player **before** the teleport. The next server may load before the old one has saved, so [session locking](data-stores.md) matters here.
- *Access Control for Places* decides if people can join inner places directly. Choose *Secure within universe only* if progress gates matter.

## Messages between servers
`MessagingService:PublishAsync(topic, data)` and `SubscribeAsync(topic, fn)` reach every running server of the game. Good for announcements and "rare item found".
- Delivery is best effort. A message can be lost, so never carry money or items with it.
- Messages are small and rate limited. For a queue or shared state, use [memory stores](memory-stores.md).

## Connects to
- [Memory stores](memory-stores.md), [Data stores](data-stores.md), [Security](security.md), [Client-server model](client-server-model.md)

## Sources
- [Teleport between places](https://create.roblox.com/docs/projects/teleport), [Teleport to private servers](https://create.roblox.com/docs/projects/teleport-private-servers), [Cross-server messaging](https://create.roblox.com/docs/cloud-services/cross-server-messaging)
