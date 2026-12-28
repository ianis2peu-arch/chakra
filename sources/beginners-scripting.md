---
tags: [source, video, scripting, beginner]
---
# TheDevKing: Beginner's Roblox Scripting

The [full playlist](https://www.youtube.com/playlist?list=PLhieaQmOk7nIfMZ1UmvKGPrwuwQVwAvFa), made in 2018 and 2019. The basics are still true, but some habits are old. Notes are in my own words. **Check** marks what changed.

## Changes since 2019 that apply to every lesson

- Write `task.wait()` instead of `wait()`.
- Set the parent last. Do not use the second argument of `Instance.new`.
- Put server scripts in ServerScriptService, not inside Workspace.
- `for key, value in t do` works without `pairs` or `ipairs`.
- Write `x += 1` instead of `x = x + 1`.

## 1. Studio basics
[Watch](https://youtu.be/BkYwRdCukZA)
- Open Explorer, Properties and Output from the View tab. [2:26](https://youtu.be/BkYwRdCukZA?t=146)
- `Anchored` keeps a part in place. `CanCollide` off lets you walk through it. [6:32](https://youtu.be/BkYwRdCukZA?t=392)
- Feeds: [project structure](../concepts/project-structure.md)

## 2. Printing
[Watch](https://youtu.be/IQQWcDNwVRE)
- `print` writes to the Output. Players do not see it. It is your first tool for finding bugs. [0:23](https://youtu.be/IQQWcDNwVRE?t=23)
- Two dashes start a comment. [2:25](https://youtu.be/IQQWcDNwVRE?t=145)
- Feeds: [debugging](../concepts/debugging.md)

## 3. Variables
[Watch](https://youtu.be/0Dc2dCYoxxs)
- A variable is a labelled box for a value. Text needs quotes. A name cannot start with a number. [0:23](https://youtu.be/0Dc2dCYoxxs?t=23)
- Feeds: [Luau basics](../concepts/luau-basics.md)

## 4. Arithmetic and the game tree
[Watch](https://youtu.be/Ml934kVACbM)
- Each dot goes one level down: `workspace.Baseplate.Transparency`. Children sit below their parent. [4:30](https://youtu.be/Ml934kVACbM?t=270)
- Store the object in a variable, not its property. A stored number does not change the part.
- **Check:** the video calls this object oriented programming. It is only reading objects. For the real thing see [metatables and OOP](../concepts/metatables-and-oop.md). For material write `Enum.Material.Wood` instead of `"Wood"`.
- Feeds: [Luau basics](../concepts/luau-basics.md)

## 5. Functions
[Watch](https://youtu.be/wzobefw_ny0)
- Code you write once and run many times. Nothing happens until you call it. [2:26](https://youtu.be/wzobefw_ny0?t=146)
- Feeds: [Luau basics](../concepts/luau-basics.md)

## 6. Scope and returning
[Watch](https://youtu.be/dH-q3QpFvYI)
- A `local` inside a function does not exist outside it. Outside you get `nil`. [2:23](https://youtu.be/dH-q3QpFvYI?t=143)
- `return` sends a value back to the line that called the function. [4:26](https://youtu.be/dH-q3QpFvYI?t=266)
- Feeds: [Luau basics](../concepts/luau-basics.md)

## 7. Parameters
[Watch](https://youtu.be/u_ISBaMhrLA)
- Parameters are variables that the caller fills in, so one function can do many jobs. [2:22](https://youtu.be/u_ISBaMhrLA?t=142)
- Feeds: [Luau basics](../concepts/luau-basics.md)

## 8 and 9. If, else and elseif
[Watch 8](https://youtu.be/5iQTzOaMjwE), [Watch 9](https://youtu.be/H7579TaCFCQ)
- One `=` sets a value. Two `==` compare. `and` needs both, `or` needs one. [2:28](https://youtu.be/5iQTzOaMjwE?t=148)
- Luau checks from the top and runs only the first branch that is true. `else` runs when none is. [2:28](https://youtu.be/H7579TaCFCQ?t=148)
- Feeds: [Luau basics](../concepts/luau-basics.md)

## 10 and 13. Events
[Watch 10](https://youtu.be/Cyjus9EQf48), [Watch 13](https://youtu.be/V9NxvxndAZw)
- `part.Touched:Connect(fn)` runs `fn` each time. Pass the name without brackets. With brackets you call it at once and connect nothing. [4:30](https://youtu.be/Cyjus9EQf48?t=270)
- `Touched` gives you the part that hit. The Humanoid is in its parent. [8:47](https://youtu.be/V9NxvxndAZw?t=527)
- Use `FindFirstChild("Humanoid")` so other parts do not cause an error. [10:48](https://youtu.be/V9NxvxndAZw?t=648)
- A new event runs again even while an old one is still waiting.
- Feeds: [events and signals](../concepts/events-and-signals.md)

## 11. Built-in functions
[Watch](https://youtu.be/QiEsMfkTauw)
- `WaitForChild` waits for an object. A wrong name gives the "infinite yield possible" warning. [2:24](https://youtu.be/QiEsMfkTauw?t=144)
- `FindFirstChild` returns `nil` instead of an error, and works with a name stored in a variable. [4:30](https://youtu.be/QiEsMfkTauw?t=270)
- Feeds: [Luau basics](../concepts/luau-basics.md), [debugging](../concepts/debugging.md)

## 12 and 15. Loops and break
[Watch 12](https://youtu.be/Hpki7i3xDOM), [Watch 15](https://youtu.be/PIg1PCfg1Z4)
- `while` checks first. `repeat ... until` checks at the end, so it runs at least once. [6:38](https://youtu.be/Hpki7i3xDOM?t=398)
- An endless loop without a wait freezes Studio. [0:22](https://youtu.be/Hpki7i3xDOM?t=22)
- `break` leaves the loop, for example after 250 raindrops. [2:29](https://youtu.be/PIg1PCfg1Z4?t=149)
- To practise, copy a small game yourself, such as an obby. [4:34](https://youtu.be/PIg1PCfg1Z4?t=274)
- Feeds: [tables and loops](../concepts/tables-and-loops.md)

## 14. Instances
[Watch](https://youtu.be/dt6KkNXOeEs)
- Keep the new object in a variable, so you can change it. [2:25](https://youtu.be/dt6KkNXOeEs?t=145)
- **Check:** the rain makes parts forever. Remove them with `Debris:AddItem`, or use a ParticleEmitter, which is much cheaper.
- Feeds: [Luau basics](../concepts/luau-basics.md), [performance](../concepts/performance.md)

## 16. Random
[Watch](https://youtu.be/4LwJ9tsyYhY)
- `math.random(1, 30)` gives a whole number. With no arguments you get a decimal from 0 to 1. [0:23](https://youtu.be/4LwJ9tsyYhY?t=23)
- Use a separate number for X and Z, or everything falls on one line. [6:36](https://youtu.be/4LwJ9tsyYhY?t=396)
- **Check:** you do not need to set a seed. Use `Random.new(seed)` only when you want the same result again.
- Feeds: [Luau basics](../concepts/luau-basics.md)

## 17. Leaderboards
[Watch](https://youtu.be/2fX5DRjLMuQ)
- A Folder named exactly `leaderstats` in the player, with IntValues inside, shows on the leaderboard. [2:30](https://youtu.be/2fX5DRjLMuQ?t=150)
- A ClickDetector's `MouseClick` gives you the player, so you can add points. [8:40](https://youtu.be/2fX5DRjLMuQ?t=520)
- Feeds: [data stores](../concepts/data-stores.md), [events and signals](../concepts/events-and-signals.md)

## 18. Tables
[Watch](https://youtu.be/1xuECUHqxf8)
- A table holds many values. The first index is 1. [2:26](https://youtu.be/1xuECUHqxf8?t=146)
- `table.insert`, `table.remove`, `table.sort` and `table.concat`. [4:32](https://youtu.be/1xuECUHqxf8?t=272)
- **Check:** the video first says that `sort` and `concat` fail on text. Both work on text, and the video shows this for `concat` at the end.
- Feeds: [tables and loops](../concepts/tables-and-loops.md)

## 19. Pairs loop
[Watch](https://youtu.be/rYn-H6L8GUI)
- It visits every key and value. The example destroys a house piece by piece. [2:23](https://youtu.be/rYn-H6L8GUI?t=143)
- `..` joins text. [4:27](https://youtu.be/rYn-H6L8GUI?t=267)
- Feeds: [tables and loops](../concepts/tables-and-loops.md)
