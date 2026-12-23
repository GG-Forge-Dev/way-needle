# WayNeedle

[English](README.md)

Addon para WoW Forever (cliente 1.60, Interface 16001), hecho por [GG Forge](https://gg-forge.com/?ref=wayneedle). En inglés, español y portugués.

Escribe `/way 50 50` o haz Ctrl+clic en el mapa y sigue una flecha pequeña con la distancia. Al llegar, desaparece.

## Uso
- `/way 42.5 61.3 nombre`, `/way Zona 42.5 61.3` y `/way #1429 42.5 61.3` (también `/wn`).
- `/way clear` o clic derecho en la flecha: la quita. Arrástrala para moverla.
- `/way` solo: opciones (quitar al llegar, sonido y fijar).
- Usa el punto del mapa del propio juego, así que también valen los que pongan otros addons. Con TomTom cargado, `/way` es de TomTom y WayNeedle responde a `/wn`.

El botón del minimapa abre las opciones; ahí mismo se puede quitar.

## Ligero
Sin datos de mapas. La flecha se crea con tu primer punto y solo calcula mientras hay uno. La ventana de opciones se crea la primera vez que se abre.

## Desarrollo
```
cd tools && npm ci && cd ..
node tools/check.js
node tools/test.js
```
Se publica subiendo un tag `vX.Y.Z` (ver `docs/publicar.md`).
