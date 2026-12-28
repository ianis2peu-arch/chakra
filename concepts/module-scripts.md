---
tags: [concept, scripting]
---
# Module scripts

A script that returns **one** value, usually a table of functions. Others get it with `require`. It is how you share code and settings instead of copying them.

```lua
-- ReplicatedStorage/ItemConfig
return table.freeze({
	WoodSword = { Damage = 10, Price = 50 },
	IronSword = { Damage = 25, Price = 400 },
})
```

## Rules
- It runs **once per side**. Every later `require` gets the same table, so a change is seen by all scripts on that side.
- Server and client each have **their own** copy. Changing a value on the client does not change it on the server.
- Two modules that require each other fail. Move the shared part to a third one, or pass things in through `start()`.
- It must return exactly one value, and not `nil`.
- `require` waits if the module waits. Do not put a long `task.wait` at the top.

## Where
Shared code and item settings: `ReplicatedStorage`. Secrets, drop chances and data code: `ServerScriptService` or `ServerStorage`. A module does nothing until someone requires it.

## Good uses
- Settings in one place, so balancing is one edit.
- One module per system: `InventoryService`, `ShopService`, with a `start()` called by one entry script. See [project structure](project-structure.md).
- [Classes](metatables-and-oop.md).
- Wrapping a dangerous API once, such as [data stores](data-stores.md) with `pcall` and retry.

`_G` also shares values, but the load order is not safe. Use modules.

## Connects to
- [Project structure](project-structure.md), [Tables and loops](tables-and-loops.md), [Metatables and OOP](metatables-and-oop.md), [Tags and attributes](collection-service-and-attributes.md)

## Sources
- [BrawlDev Advanced](../sources/brawldev-advanced.md), [Roblox scripting tutorials 2024](../sources/roblox-scripting-tutorials-2024.md)
- [Reuse code](https://create.roblox.com/docs/scripting/module)
