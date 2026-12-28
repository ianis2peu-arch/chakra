---
tags: [design, audio]
---
# Sound

Sound tells the player that something worked. A coin without a sound feels broken.

## Two systems

- **`Sound` objects**: old and simple. They still work, and most videos use them.
- **Audio objects**: the new way the docs recommend. `AudioPlayer` plays the file, a `Wire` carries it, and `AudioDeviceOutput` (headphones) or `AudioEmitter` (a place in the world) lets you hear it. `AudioListener` is the ear.

## Where to put a Sound

| Place | Result |
|---|---|
| SoundService | the same volume everywhere: music, menus |
| In a part | comes from that part and gets quieter with distance |
| In an attachment | comes from one exact point |

- `RollOffMaxDistance` sets how far you can hear it.
- Volume 0 to 10, but above 2 is often too loud.
- Put music and effects in different **SoundGroups**, so players can turn off the music alone.

## Good habits

- Play menu and hit sounds on the **client**, so there is no delay.
- Change `PlaybackSpeed` a little each time (0.95 to 1.05), so many coins do not sound like a machine.
- Load important sounds early with `ContentProvider:PreloadAsync`.
- Use sounds from the Creator Store, or your own. Music without permission can be removed.
- Never give important information only by sound. Many people play without it. Show it as well.

## Connects to
- [UI and UX design](ui-ux-design.md), [Animation](animation.md), [Lighting and effects](lighting-and-effects.md)

## Sources
- Videos: [BrawlDev Advanced](../sources/brawldev-advanced.md)
- Docs: [Audio](https://create.roblox.com/docs/audio), [Audio objects](https://create.roblox.com/docs/audio/objects), [Sound objects (older)](https://create.roblox.com/docs/sound/objects)
