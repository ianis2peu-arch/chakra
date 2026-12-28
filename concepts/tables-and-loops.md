---
tags: [concept, luau]
---
# Tables and loops

The table is Luau's only container. It is a **list** (`{"a", "b"}`, first index is **1**) or a **dictionary** (`{Coins = 5}`).

## Loops
| Loop | Use |
|---|---|
| `for i = 1, 10, 2 do` | count, with an optional step |
| `for i, v in list do` | go through a table |
| `while condition do` | repeat while true, always with a `task.wait()` in endless loops |
| `repeat ... until condition` | runs at least once |

Dictionary order is not fixed. If order matters, keep a list too.

## Everyday calls
`table.insert(t, v)`, `table.remove(t, i)`, `table.find(t, v)`, `table.sort(t, function(a, b) return a > b end)`, `table.concat(t, ", ")`, `table.clone(t)`, `table.clear(t)`, `table.freeze(t)`.

## Traps
- **A table is a reference.** `local b = a` makes a second name, not a copy. `table.clone` copies one level only. Player data made from a default template needs a **deep** copy, or all players share the inner tables.
- `#t` counts only the list part. On a dictionary it gives 0. To ask if a dictionary is empty use `next(t) == nil`.
- Do not remove items from a list while looping forward. Loop backward: `for i = #t, 1, -1 do`.
- A `nil` in the middle of a list makes its length unreliable.
- Do not mix list and dictionary keys in one table. [Remotes](remotes.md) and [data stores](data-stores.md) lose part of it.
- Looking up `t[key]` is instant. `table.find` reads the list one by one. For "is X in here?" use `set[X] = true`.
- For a queue, keep a first and a last index. `table.remove(t, 1)` moves every item.

## Connects to
- [Luau basics](luau-basics.md), [Metatables and OOP](metatables-and-oop.md), [Module scripts](module-scripts.md), [Data stores](data-stores.md)

## Sources
- [Roblox scripting tutorials 2024](../sources/roblox-scripting-tutorials-2024.md), [Beginner's scripting](../sources/beginners-scripting.md)
- [Tables](https://create.roblox.com/docs/luau/tables), [Control structures](https://create.roblox.com/docs/luau/control-structures), [Queues](https://create.roblox.com/docs/luau/queues)
