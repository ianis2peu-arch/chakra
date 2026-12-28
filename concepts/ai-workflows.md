---
tags: [concept, tools, ai]
---
# AI workflows in Studio

The loop is **plan, build, test, fix**. Two doors lead to the same tools: Assistant inside Studio, or the Studio MCP server from an outside tool such as Claude Code or Cursor.

## What it can do
- Read the place, write scripts, run Luau, insert or generate models.
- Playtest: move the character, click UI, read the output, take screenshots.
- `/generate procedural model`: a Luau function that rebuilds an object when its parameters change. No cost while it sits still.
- Scene Analysis data: memory by script, sound and animation, and instances that scripts still hold.
- `/rbx-instrument-analytics`: adds analytics events.

## Using it well
- Plan first for vague or large tasks. Skip the plan for one small change.
- Give a picture when looks matter, and say how the result will be tested.
- Review what it writes. A generated remote needs the same [checks](security.md) as one you wrote.
- Keep scripts in Git with Rojo or Script Sync, so you can see and undo changes.
- You are responsible for generated content, the same as for an upload.

## Connects to
- [Project structure](project-structure.md), [Debugging](debugging.md), [Performance](performance.md), [Memory leaks](memory-leaks.md)

## Sources
- [Roblox staff sessions](../sources/roblox-staff-sessions.md)
- [Studio MCP docs](https://create.roblox.com/docs/studio/mcp), [Assistant](https://create.roblox.com/docs/assistant/guide)
