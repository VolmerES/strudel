# Strudel

Patrones de música en vivo escritos para [Strudel](https://strudel.cc), el port en
JavaScript de TidalCycles. Cada archivo es un track completo: pégalo en el
[REPL](https://strudel.cc) y dale a play.

## Tracks

| Archivo | Estilo | Tempo | Duración |
|---|---|---|---|
| [`acid.js`](acid.js) | Acid techno en Do menor — bajo 303 con filtro resonante, pads y lead con delay | 132 BPM | ~102 ciclos |
| [`solo.js`](solo.js) | House melódico en Do menor — bajo con filtro que respira, pluck con pan y build de ruptura | 124 BPM | ~101 ciclos |

## Cómo se usa

1. Abre [strudel.cc](https://strudel.cc).
2. Copia el contenido de un archivo `.js` en el editor.
3. `Ctrl + Enter` para arrancar, `Ctrl + .` para parar.

También sirve en un proyecto local con `@strudel/web`.

## Estructura de los patrones

Los dos tracks siguen el mismo esqueleto:

- **Instrumentos como constantes** — `kick`, `hats`, `bass`, `pad`, `lead`…, cada
  uno un patrón independiente con su propia ganancia y efectos.
- **Arreglo con `arrange()`** — pares `[ciclos, stack(...)]` que definen la
  progresión: intro, capas que van entrando, breakdown, drop y outro.
- **Variación** — `sometimesBy()` para cambios aleatorios, `iter()` para rotar
  frases, y patrones LFO (`sine.range()`) en filtros y paneo para que nada suene
  estático.

Para remezclar, lo más rápido es tocar el bloque `arrange()` y reordenar las
secciones sin tocar los instrumentos.
