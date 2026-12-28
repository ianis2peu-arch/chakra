---
tags: [scripting, networking]
---
# Remotes

The only supported way for a client and the server to talk.

| Object | Direction | Yields | Delivery |
|---|---|---|---|
| RemoteEvent | one way | no | reliable and ordered, even across different RemoteEvents |
| UnreliableRemoteEvent | one way | no | may drop or reorder, 1,000 byte payload limit |
| RemoteFunction | request and reply | yes | reliable; order against RemoteEvents is not guaranteed |

```lua
-- Client -> server
remote:FireServer(itemId)
remote.OnServerEvent:Connect(function(player, itemId) end) -- player is added by the engine

-- Server -> one client / all clients
remote:FireClient(player, data)
remote:FireAllClients(data)
remote.OnClientEvent:Connect(function(data) end)

-- Ask and wait
local ok, coins = buyFunction:InvokeServer(itemId)
buyFunction.OnServerInvoke = function(player, itemId) return true, 40 end
```

## Choosing

- Default to RemoteEvent.
- Use UnreliableRemoteEvent for things that are stale a moment later: aim direction, cosmetic effects, positions. Add a sequence number if order matters.
- Use RemoteFunction only when the client needs an answer.
- **Do not use `InvokeClient`.** A client that errors makes the server error, and one that never answers makes the server wait forever.

## What happens to your arguments

- Tables are copied. Identity and metatables are lost, so send plain data and rebuild objects on the other side.
- Non-string keys become strings. Do not mix array and dictionary keys, and leave no `nil` holes.
- Functions arrive as `nil`. So do instances the receiver cannot see.

## Timing

- Messages with no handler are queued until one connects, with a limit. After that they are discarded with an error. Unreliable ones are discarded at once.
- Handlers *start* in order. If one yields, the next can overtake it.
- Client to server has a rate limit shared by all remotes of that type. RemoteEvents over the limit are delayed, unreliable ones dropped.

## Keep traffic small

Send what changed, not the whole inventory. Send on change, not every frame. See [networking optimisation](networking-optimisation.md).

## Every OnServerEvent is an open door

Check type, value, permission and rate, in that order. See [security](security.md).

## Sources

- [Remote events and callbacks (docs)](https://create.roblox.com/docs/scripting/events/remote)
