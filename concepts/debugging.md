---
tags: [scripting, testing]
---
# Debugging

## In this order

1. **Read the red line** in the Output window. It names the script and the line number. Click it.
2. **Which side?** In Output, blue is the client and green is the server. Something that "does not work" is often a client change that the server never sees.
3. **Print the values** just before the line: `print("damage", typeof(damage), damage)`.
4. **Use a breakpoint** if printing is not enough. Click next to the line number. The game stops there and you see every variable.
5. **Make it smaller** until only the problem is left.

## Breakpoint types

- *Conditional*: stops only when for example `health <= 0`.
- *Logpoint*: prints without stopping and without changing the code.
- Choose client or server under "Trigger At".

## Common errors

| Message | Usual reason |
|---|---|
| attempt to index nil with 'X' | The thing before the dot does not exist yet. Use `WaitForChild`, or check first |
| Infinite yield possible on ... | The name is wrong, or the server never made it |
| attempt to perform arithmetic on nil | A value was never set, or a number is text |
| Nothing happens, no error | The script is in a place where it does not run, or an `if` is false |

## Testing

- **Server & Clients** mode opens several players. Use it for everything with remotes.
- Change the view from client to server in the middle of a test to see both worlds.
- Device Simulator for phones, Network Simulator (beta) for a bad connection.
- Data stores, purchases and teleports: test in a second, private copy of the game, not in the live one.

## In the live game

- F9 opens the Developer Console: errors, memory, network. Only people with edit rights see the server part.
- The Creator Hub shows errors and crashes for all players.
- `pcall` keeps the game running after an error, but it hides the error. Always `warn` the message.
- Turn on `--!strict`. Studio then finds many mistakes before you press Play. See [Luau types](luau-types.md).

## Connects to
- [Performance](performance.md), [Luau types](luau-types.md), [Client-server model](client-server-model.md), [Memory leaks](memory-leaks.md)

## Sources
- Videos: [BrawlDev Advanced](../sources/brawldev-advanced.md), [Suphi Kaner](../sources/scripting-tutorials.md)
- Docs: [Debugging](https://create.roblox.com/docs/studio/debugging), [Testing modes](https://create.roblox.com/docs/studio/testing-modes), [Developer Console](https://create.roblox.com/docs/studio/developer-console), [Error monitoring](https://create.roblox.com/docs/production/analytics/error-report)
