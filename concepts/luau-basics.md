---
tags: [concept, luau]
---
# Luau basics

Roblox's language. It grew from Lua 5.1, so old Lua books still help, but Luau has more.

## Values
`nil`, `boolean`, `number` (one kind, exact up to 2^53), `string`, `table`, `function`, plus `vector`, `buffer`, `thread`, and Roblox types such as `Vector3` and `Instance`.

- Only `false` and `nil` count as false. **`0` and `""` count as true.**
- Not equal is `~=`. Join strings with `..`.
- `const x = 5` cannot be given a new value. It does not lock the inside of a table. For that use `table.freeze`.

## What Luau adds to Lua
```lua
score += 10                               -- compound assignment
local n = 7 // 2                          -- floor division, 3
local text = `{player.Name} has {score}`  -- backtick strings
local size = if isBig then 10 else 2      -- if as a value
for key, value in inventory do end        -- no pairs() needed
continue                                  -- skip to the next round of a loop
```
Prefer `if a then b else c` over `a and b or c`. The old form gives the wrong answer when `b` is `false`.

## Scope
Always write `local`. A variable without it is global to the script: slower, and typos create new variables silently. A `local` inside a block ends with the block. An inner `local` with the same name hides the outer one, a common bug.

## Functions
- Missing arguments become `nil`, extra ones are ignored.
- A function can return many values: `local ok, result = pcall(fn)`.
- `object:Method(x)` is the same as `object.Method(object, x)`. Mixing up `.` and `:` is the most common beginner error.
- Pass the function itself to `Connect`, not its result: `Connect(onTouched)`, not `Connect(onTouched())`.

## Errors
Calls that go over the network (`...Async`) can fail. Wrap them in `pcall`:
```lua
local ok, result = pcall(function()
	return store:GetAsync(key)
end)
if not ok then warn(result) end
```

## Speed, only when it matters
- `--!native` or `@native` helps server functions that do much number work. It costs memory and start time, so mark single functions, not every script.
- Avoid making tables and closures in code that runs every frame.
- `getfenv`, `setfenv` and `loadstring` switch off optimisations.
- Saving `math.max` in a local is an old trick and not needed any more.

## Connects to
- [Tables and loops](tables-and-loops.md), [Luau types](luau-types.md), [Metatables and OOP](metatables-and-oop.md), [Module scripts](module-scripts.md), [Debugging](debugging.md)

## Sources
- [Roblox scripting tutorials 2024](../sources/roblox-scripting-tutorials-2024.md), [Beginner's scripting](../sources/beginners-scripting.md)
- [Luau syntax](https://luau.org/syntax), [Compatibility with Lua](https://luau.org/compatibility), [Performance](https://luau.org/performance), [Luau in Roblox docs](https://create.roblox.com/docs/luau)
