# WayNeedle

[Español](README.es.md)

Addon for WoW Forever (client 1.60, Interface 16001), made by [GG Forge](https://gg-forge.com/en/?ref=wayneedle). In English, Spanish and Portuguese.

Type `/way 50 50` or Ctrl+click the map and follow a small arrow with the distance. When you arrive, it goes away.

## Usage
- `/way 42.5 61.3 name`, `/way Zone 42.5 61.3` and `/way #1429 42.5 61.3` (also `/wn`).
- `/way clear` or right-click the arrow: remove it. Drag it to move it.
- `/way` alone: options (remove on arrival, sound, lock).
- It uses the game's own map pin, so pins set by other addons work too. If TomTom is loaded, `/way` stays with TomTom and WayNeedle answers to `/wn`.

The minimap button opens the options; you can hide it there.

## Lightweight
No map data. The arrow is created with your first pin and only calculates while there is one. The options window is created the first time you open it.

## Development
```
cd tools && npm ci && cd ..
node tools/check.js
node tools/test.js
```
Releases are published to CurseForge and Wago by pushing a `vX.Y.Z` tag (see `docs/publicar.md`).
