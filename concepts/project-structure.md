---
tags: [concept, scripting, workflow]
---
# Project structure

Where a thing sits decides who can see it and if it runs.

| Container | Who sees it | Put here |
|---|---|---|
| `ServerScriptService` | server | server scripts and server modules |
| `ServerStorage` | server | maps and items to clone later |
| `ReplicatedStorage` | both | shared modules, remotes, effects |
| `ReplicatedFirst` | client, first | loading screen |
| `StarterPlayerScripts` | client, once per join | long-living client code |
| `StarterCharacterScripts` | client, every spawn | code for one character |
| `StarterGui` | client, copied to `PlayerGui` | UI |
| `Workspace` | both | the 3D world |

**Everything in a replicated container can be read by exploiters**, including code. Keep secrets and drop tables on the server.

## Layout the docs recommend
- One client entry: a `Script` with `RunContext = Client` in `ReplicatedStorage`.
- One server entry: a `Script` in `ServerScriptService`.
- Everything else is a [module](module-scripts.md) with a `start()` function. The entry requires all, then starts all.
- No scripts inside parts. Tag the parts and handle them in one place. See [tags and attributes](collection-service-and-attributes.md).

The older layout with a `LocalScript` in `StarterPlayerScripts` is still fine and is what most tutorials show.

## Loading order on the client
`ReplicatedFirst` runs first. Other scripts run after `game.Loaded`. So `ReplicatedStorage` is safe there without `WaitForChild`, but `Workspace` is not, because of [instance streaming](instance-streaming.md).

## Working from files
| Way | Truth for code | Truth for the map | Best for |
|---|---|---|---|
| **Script Sync** (built in) | Studio, copied to disk | Studio | one person or a small team |
| **Rojo, partly managed** | Git | Studio | several coders, several places |
| **Rojo, fully managed** | Git | Git | big teams that review everything |

Start with Script Sync. File endings: `name.server.luau`, `name.client.luau`, `name.local.luau`, `name.luau` for a module, `init.luau` for a script with children. It ignores attributes and tags on scripts, so do not put them there.

Useful tools: Rokit (tool versions), Wally (packages), StyLua (format), selene (lint), Luau LSP (autocomplete).

## Connects to
- [Module scripts](module-scripts.md), [Client-server model](client-server-model.md), [Security](security.md), [Luau types](luau-types.md), [AI workflows](ai-workflows.md)

## Sources
- [Script types and locations](https://create.roblox.com/docs/scripting/locations), [Data model](https://create.roblox.com/docs/projects/data-model), [Script Sync](https://create.roblox.com/docs/scripting/sync), [Compare file-based workflows](https://create.roblox.com/docs/projects/file-based-workflows)
