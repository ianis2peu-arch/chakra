---
tags: [concept, engine, security, networking]
---
# Server authority

A mode where clients send **inputs** and the server decides where characters and physics objects are.

## Classic and new
| | Classic | Server authority |
|---|---|---|
| Who moves the character | the player's own device | the server |
| Speed and fly hacks | possible, you must detect them | the server ignores the claim |
| Two players pushing one object | jerky, one client owns it | smooth for both |
| Delay on your own actions | none | hidden by prediction |

## How the delay is hidden
1. You press jump. Your device sends the input and also **predicts** the jump at once.
2. The server simulates and sends the true result.
3. If they differ, your device rolls back and corrects.

Other players' input cannot be predicted, so you see them slightly in the past, and an object they hit can jump. Hide the jump by moving only the **visual** smoothly toward the true position.

## What it does not do
It does not check your remotes. Prices, damage, cooldowns and rewards still need [server checks](security.md).

## Connects to
- [Client-server model](client-server-model.md), [Security](security.md), [Physics and network ownership](physics.md), [Networking optimisation](networking-optimisation.md)

## Sources
- [How Server Authority works](../sources/roblox-staff-sessions.md)
- [Server authority docs](https://create.roblox.com/docs/projects/server-authority)
