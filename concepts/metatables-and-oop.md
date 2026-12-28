---
tags: [concept, luau]
---
# Metatables and OOP

A **metatable** tells Luau what to do when a table cannot do something itself. The most used field is `__index`: where to look when a key is missing. Classes are built on it.

```lua
--!strict
local Sword = {}
Sword.__index = Sword -- missing keys are looked up in Sword

type SwordData = { owner: Player, damage: number }
export type Sword = typeof(setmetatable({} :: SwordData, Sword))

function Sword.new(owner: Player, damage: number): Sword
	return setmetatable({ owner = owner, damage = damage }, Sword)
end

function Sword.swing(self: Sword)
	print(self.owner.Name, "hits for", self.damage)
end

return Sword
```
Call it with a colon: `mySword:swing()`. The type for `self` must be written by hand today, or strict mode does not know its fields.

## Useful fields
`__index` (read a missing key), `__newindex` (write a new key), `__call` (use a table as a function), `__add`, `__eq`, `__lt`, `__tostring`, `__len`, `__iter`, `__mode` (weak table).

- Inside `__index` or `__newindex` functions use `rawget` and `rawset`, or the function calls itself for ever.
- `__index` that points to a **table** is fast. A function, or a long chain, is slow.
- Weak tables (`__mode = "k"`) let the garbage collector remove entries. Do not use them to see if an Instance still exists.

## When to use classes
Good: many things with own state and life, such as weapons, enemies, or plots. Give each a `Destroy` that disconnects events, see [memory leaks](memory-leaks.md).
Not needed: one-off systems. A plain [module](module-scripts.md) is simpler. Prefer putting small parts together over deep inheritance.

Metatables do **not** survive a [remote](remotes.md) or a [data store](data-stores.md). Send plain data and rebuild the object.

## Connects to
- [Tables and loops](tables-and-loops.md), [Module scripts](module-scripts.md), [Luau types](luau-types.md), [Memory leaks](memory-leaks.md)

## Sources
- [BrawlDev Advanced](../sources/brawldev-advanced.md), [Advanced scripting tutorials](../sources/advanced-scripting-tutorials.md)
- [Metatables](https://create.roblox.com/docs/luau/metatables), [Typed OOP](https://luau.org/types/object-oriented-programs)
