---
tags: [source, video, engine, ai]
---
# Roblox staff sessions and explainers

Engine and platform talks by Roblox employees. Anything called "beta" or "coming soon" was true when the video was recorded, so check the docs before relying on it.

## What's a core loop on Roblox?
[Watch](https://youtu.be/gkFKF9A-snY)
- Three layers: the minute-to-minute action, the most repeated action, and the engine that moves the player forward. In an RPG that is explore, fight, upgrade. In Jailbreak both teams share one engine: buying better weapons and vehicles.
- Feeds: [Core loop](../concepts/core-loop.md)

## How the "Recommended for You" algorithm works
[Watch](https://youtu.be/K7jsk3bzmvE)
- Step one, retrieval: millions of games become thousands, using engagement, retention and monetization from **all** players, including those from ads.
- Step two, ranking: a personal order for each user. This step only uses players who found the game **organically on Home**, and it looks at staying, returning, spending and co-playing with friends.
- Feeds: [Discovery and growth](../concepts/discovery-and-growth.md)

## Recommended for You: Q&A
[Watch](https://youtu.be/B3R1ybI3yzs)
- Most important signals, in funnel order: play-through rate, first-play bounce rate (leaving within 60 s, or 60 to 180 s), play days, play time. Then co-play, spend days and Robux spent.
- Each is measured for day 1, days 2 to 7 and days 8 to 28. New games do not wait 28 days. The later windows only add more reach once you have them.
- There is no permanent penalty for a weak launch. The windows move, so a fixed game is tested again, even an old one with few players ([17:03](https://youtu.be/B3R1ybI3yzs?t=1023)).
- Genre tags are not a ranking lever. A misleading tag or thumbnail brings players who bounce, which hurts.
- Impressions also depend on rivals and season, so judge your change with an A/B test, not with impressions.
- Feeds: [Discovery and growth](../concepts/discovery-and-growth.md), [Experiments and configs](../concepts/experiments-and-configs.md)

## Next-gen workflows on Roblox
[Watch](https://youtu.be/ZlXA6QwJrHM)
- **Procedural models**: one Luau function that turns parameters into instances, so a bookshelf can grow shelves when you stretch it. Written by hand or with `/generate procedural model`.
- **Planning mode** in Assistant: use it for vague or large tasks, not for "make this part red". It asks questions, then writes a task list you can change before it builds.
- **Scene Analysis**: memory by audio, animation, script and unparented instances, plus triangles. The unparented view finds instances that a script still holds ([12:42](https://youtu.be/ZlXA6QwJrHM?t=762)).
- Feeds: [AI workflows](../concepts/ai-workflows.md), [Performance](../concepts/performance.md), [Memory leaks](../concepts/memory-leaks.md)

## Next-gen workflows: Q&A
[Watch](https://youtu.be/nY9tDhsaH8o)
- Planning mode is read-only and first searches your existing data model, so it also works in the middle of a project.
- A procedural model costs nothing at rest. It only costs when its parameters change and it regenerates.
- Images given to Assistant go through the same moderation as an uploaded image.
- You can bring your own API key for Gemini, OpenAI or Anthropic. The Studio MCP server gives outside tools the same features.
- Feeds: [AI workflows](../concepts/ai-workflows.md)

## Assistant, MCP server, and more: staff Q&A
[Watch](https://youtu.be/4jd-Yo-hFow)
- Assistant and the Studio MCP server can now write scripts, playtest, read the output, click the UI and take screenshots, so the loop is plan, build, test, fix.
- Solid modelling works on meshes, but only watertight ones. `Fragment` breaks things, `Sweep` cuts smooth slices ([10:44](https://youtu.be/4jd-Yo-hFow?t=644)).
- Data model content sits between assets and editable meshes: bake an `EditableMesh` or `EditableImage` when you finish editing so it replicates and leaves the small editable memory budget. It disappears with the session.
- Experiments: about 1 in 4 found a significant playtime lift, averaging 5%. Start with a hypothesis, choose the metric first, and wait for numbers to settle ([21:02](https://youtu.be/4jd-Yo-hFow?t=1262)).
- Surprises creators found: the easiest block pool won on session length and conversion; level-gated unlocks beat a fully open shop on D1.
- Experiment values are per player and live on the server. Copy them to the client with player attributes.
- Feeds: [Experiments and configs](../concepts/experiments-and-configs.md), [AI workflows](../concepts/ai-workflows.md), [Analytics and KPIs](../concepts/analytics-and-kpis.md)

## How Server Authority works on Roblox
[Watch](https://youtu.be/hb14MxhZiOU)
- Classic Roblox trusts the client about its own character position, which is why speed and fly hacks work. With server authority the client sends only inputs and the server simulates.
- Client-side prediction hides the delay: your own jump shows at once, and the server confirms it later. Other players can never be predicted, so you always see them slightly in the past.
- When the server disagrees, the object jumps. Smooth that jump by interpolating the visual toward the true position ([12:44](https://youtu.be/hb14MxhZiOU?t=764)).
- It also lets two players push the same physics object smoothly, which network ownership could not do.
- It removes movement cheats. It does not check your own remotes for you.
- Feeds: [Server authority](../concepts/server-authority.md), [Security](../concepts/security.md), [Physics](../concepts/physics.md)
