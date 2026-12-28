---
tags: [scripting, data]
---
# Memory stores and other cloud storage

Pick by how long the data lives and who writes it.

| Service | Lives | Use |
|---|---|---|
| Luau table | until the server closes | live session data |
| Memory store | up to 45 days | matchmaking queues, daily boards, auctions, shared state between servers |
| [Data store](data-stores.md) | forever | player progress |
| Config | until changed, read-only in game | tuning values, feature flags. Rolls out over about 5 minutes. See [experiments and configs](experiments-and-configs.md) |
| Secrets store | until changed, read-only | API keys for HTTP calls |

## Memory store types

- **Hash map**: key to value, no order. Best above roughly 1,000 keys. Spread automatically.
- **Sorted map**: ordered keys, for leaderboards.
- **Queue**: first in first out with priority, for matchmaking. Read, process, then remove.

## Limits

- Memory for the whole game: 64 KB + 1.2 KB per user. When it is full, writes fail.
- Requests: 1,000 + 120 per concurrent user, per minute. Range reads cost one unit per item returned.
- Always set the shortest expiry that works, and delete what you are done with.
- A sorted map or queue sits on one partition. If it gets too hot, split it into several by `userId % n`.

## Talking between servers

MessagingService publishes a message to all servers right now. Memory stores hold state that a server can read later. Use the message to say *something changed*, the store to say *what it is*. See [teleporting and cross-server messages](teleport-and-messaging.md).

## Sources

- [Choose between cloud services (docs)](https://create.roblox.com/docs/cloud-services/data-stores-vs-memory-stores), [Memory stores](https://create.roblox.com/docs/cloud-services/memory-stores), [best practices](https://create.roblox.com/docs/cloud-services/memory-stores/best-practices)
