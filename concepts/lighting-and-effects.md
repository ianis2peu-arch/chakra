---
tags: [design, art, performance]
---
# Lighting and effects

Light sets the mood faster than any model does.

## Lighting service

- `LightingStyle`: **Realistic** for modern shadows, **Soft** for the flat old Roblox look.
- `ClockTime` is the time of day, 0 to 24. It does not move by itself. For a day and night cycle a script adds a little each frame.
- `OutdoorAmbient` colours the shadows outside. `Brightness` is the strength of the sun.
- Add an **Atmosphere** for haze and a feeling of distance, and a **Sky** for the background.

## Filters

Bloom, Blur, ColorCorrection, DepthOfField, SunRays.

- In **Lighting**: everyone sees it. In the player's **Camera**: only that player.
- Examples: blur behind an open menu, a red tint when health is low.

## Effects in the world

- **ParticleEmitter**: fire, smoke, sparks. `:Emit(20)` gives one burst for a hit.
- **Trail** follows a moving sword. **Beam** connects two points.
- **Highlight** shows an outline, also through walls. At most 255 at a time.
- **PointLight, SpotLight, SurfaceLight**: turn off `Shadows` on the small ones.

## Keep it fast

- Many see-through particles over each other are slow on phones. Use fewer and bigger ones.
- Start effects on the client. The server only says that something happened.
- Look at the lowest graphics level too. Many players see your game like that.
- Do not hide needed information in the dark.

## Connects to
- [Performance](performance.md), [UI and UX design](ui-ux-design.md), [Sound](sound.md), [Tweening](tweening.md)

## Sources
- Videos: [BrawlDev Advanced](../sources/brawldev-advanced.md)
- Docs: [Environment](https://create.roblox.com/docs/environment), [Lighting](https://create.roblox.com/docs/environment/lighting), [Post-processing](https://create.roblox.com/docs/environment/post-processing-effects), [Particles](https://create.roblox.com/docs/effects/particle-emitters), [Highlights](https://create.roblox.com/docs/effects/highlighting)
