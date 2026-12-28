---
tags: [concept, luau]
---
# Luau types

Types find mistakes while you write, not while players play. They are optional and are **not checked at run time**.

Put `--!strict` on the first line. `--!nonstrict` is the relaxed default, and `--!nocheck` turns it off.

```lua
type Item = { Name: string, Price: number, Rarity: "Common" | "Rare" }
type Inventory = { [string]: Item }     -- dictionary
local names: { string } = {}            -- list
local target: Player? = nil             -- Player or nil
local function buy(player: Player, id: string): (boolean, string?) ... end
```

- `A | B` is one or the other, `A & B` is both, `T?` may be nil.
- After `if target then`, or `x:IsA("BasePart")`, or `typeof(x) == "string"`, Luau knows the smaller type. This is *refinement*.
- `any` switches checks off. `unknown` makes you check first, so use it for things that come from a client.
- `value :: Type` tells Luau the type when it cannot know. Often needed for `{} :: { Item }`.
- Generic: `type List<T> = { T }`.
- `export type` in a [module](module-scripts.md) lets other scripts use it as `Module.Type`.

**Trap:** a type on a [remote](remotes.md) handler proves nothing. An exploiter can send anything, so check with `typeof` at run time. See [security](security.md).

The new type solver adds `keyof`, type functions and better tables. Studio offers `require` autocomplete and hover types in strict scripts.

## Connects to
- [Luau basics](luau-basics.md), [Metatables and OOP](metatables-and-oop.md), [Module scripts](module-scripts.md), [Debugging](debugging.md)

## Sources
- [Type checking](https://create.roblox.com/docs/luau/type-checking), [Luau types](https://luau.org/types), [Refinements](https://luau.org/types/type-refinements)
