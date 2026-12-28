---
tags: [scripting, security]
---
# Security

**Never trust the client.** An exploiter controls their whole machine: they can read every replicated script, move their character anywhere, fire any remote with any argument at any rate, and trigger prompts and Touched from any distance.

## Check every remote, in this order

1. **Type.** `typeof(x) == "Vector3"`. For instances also check it is a descendant of the folder you expect. A table can imitate an instance with fake `Name`, `Parent` and `Price`.
2. **Value.** Range, whole number where needed, string length, valid UTF-8 with `utf8.len`. Reject NaN and infinity with `math.isfinite`.
3. **Permission.** Alive? Close enough? Owns it? Can afford it? Off cooldown?
4. **Rate.** Per player, on the server.

```lua
buyRemote.OnServerEvent:Connect(function(player, itemId, amount)
	if type(itemId) ~= "string" or type(amount) ~= "number" then return end
	if not math.isfinite(amount) or amount < 1 or amount > 99 or amount % 1 ~= 0 then return end
	local item = Items[itemId] -- the price comes from the server table, never from the client
	if not item or not limiter:allow(player.UserId) then return end
	if not isNearShop(player) then return end
	purchase(player, item, amount)
end)
```

### Why NaN matters

`0/0` is a number, but every comparison with it is false. `if gold < 0 or gold > max then reject` lets it through, then it poisons every sum it touches, including saves.

### Rate limiting

A token bucket allows short bursts and stops sustained spam: capacity 5 over 10 seconds gives 5 at once, then one every 2 seconds. Clear the player's bucket on `PlayerRemoving`.

## Objects that behave like remotes

- **ProximityPrompt**: only `Triggered` has a server distance check. Hold events do not, and hold time can be faked.
- **ClickDetector**: no server checks at all.
- **DragDetector**: only `Enabled` and `PermissionPolicy` are respected.
- **Touched** on parts the client owns can be faked or suppressed.

If the part is unanchored, the exploiter can take ownership and pull it to them. Anchor anything important.

## Relay remotes

When one client causes an effect on others, the server must be a gatekeeper. Validate and rate limit before `FireAllClients`, or one player can flash and shake everybody's screen.

## Hit validation for guns

Client sends shot origin and what it hit. Server checks: origin near the character, hit position near the target, no *static* wall between, fire rate, ammo, team, target alive, not reloading. Allow slack for latency. See [raycasting](raycasting.md).

## Purchases and saves

- Grant products only in `ProcessReceipt`. `PromptProductPurchaseFinished` can be spoofed. See [monetization](monetization.md).
- Bad data can make a save fail, and a failed save after a trade duplicates items. Validate both players before changing either. See [data stores](data-stores.md).

## Places and leaks

- Turn on **Secure within universe only** so clients cannot teleport themselves to subplaces. Kicking on join is too late, since content already replicated.
- Keep unreleased content in a separate universe. A date check in a script does not hide it.

## Design beats detection

- Ordered checkpoints beat "was the time too short?".
- No points for killing a freshly spawned player beats hunting for bots.
- Server-computed damage beats filtering damage values.

## When you must detect

- Signals: impossible finish time, impossible income rate, robot-perfect click intervals. Add to a suspicion score; never ban on one signal.
- **Honeypot**: a remote no real script fires. Any call is an exploiter.
- Respond in steps: log → cancel the effect (rubber-band) → restrict trading → kick or ban with the Ban API. Delay visible punishment so you do not teach them the trigger.

## Device trust (new)

`Player.DeviceTrustLevel` is Pending, Unknown, None, Standard or Full. Read it on the server and reject through `IntegrityService.EvaluatePlayerDeviceTrust`, not in `PlayerAdded`. At the time of writing the docs list Android, Chromebook, Quest and web as covered; Windows, macOS, iOS and consoles report `Unknown`. Do not compare levels as numbers.

## Free models

Toolbox models can hide backdoors. Read the scripts (scroll right, code can hide behind whitespace), sandbox the model and grant only the capabilities it needs.

## Connects to

[remotes](remotes.md) · [client-server model](client-server-model.md) · [server authority](server-authority.md) · [physics](physics.md) for network ownership

## Sources

- [Security tactics (docs)](https://create.roblox.com/docs/scripting/security/security-tactics), [client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary), [defensive design](https://create.roblox.com/docs/scripting/security/defensive-design), [detection](https://create.roblox.com/docs/scripting/security/server-side-detection), [access control](https://create.roblox.com/docs/scripting/security/access-control), [network ownership](https://create.roblox.com/docs/scripting/security/network-ownership), [device trust](https://create.roblox.com/docs/scripting/security/device-trust), [third-party assets](https://create.roblox.com/docs/scripting/security/third-party-vulnerabilities)
