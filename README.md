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

## SuperCollider: el búnker

En `supercollider/` hay un set de techno escrito directamente en SuperCollider,
con los sintes hechos a mano (solo UGens del núcleo, sin sc3-plugins).
Mezcla la producción de Enrico Sangiuliano con el mundo de Buckshot Roulette: cada
tema es una partida, y la escopeta, el monitor cardíaco y el desfibrilador son
parte de la percusión.

| Archivo | Qué es | Forma | Tono | Tempo | Duración |
|---|---|---|---|---|---|
| [`cartucho_vivo.scd`](supercollider/cartucho_vivo.scd) | Techno hipnótico: arpegio que se abre, bajo rodante. Acaba en una línea plana | La clásica: grooves, ruptura con build, silencio y drop | Fa frigio | 130 BPM | ~6 min |
| [`doble_o_nada.scd`](supercollider/doble_o_nada.scd) | Acid techno: sale de esa línea plana con el desfibrilador. Acaba amaneciendo | La apuesta: rondas de 32, 16, 8, 4, 2 y 1 compás; la nada (solo el acid, con el tema); y otra vez de 2 a 32 | Do frigio | 134 BPM | ~5:25 |
| [`sin_salida.scd`](supercollider/sin_salida.scd) | Techno industrial: la puerta del búnker no abre y arrancan las máquinas. Acaba con alguien cargando la escopeta otra vez | Por turnos de fábrica: en cada uno el bombo pisa distinto (recto, quebrado, a medio tiempo, con golpes de más) | Do# frigio | 142 BPM | ~5:40 |
| [`arranque_en_frio.scd`](supercollider/arranque_en_frio.scd) | Techno con samples y voz: tras el apagón arranca el ordenador del búnker (BIOS, módem marcando 560000) y rejuega *Cartucho vivo* digitalizado. 909 y 808, stabs y hoover de rave, Commodore 64, Speak & Spell y la voz de Pablo | Cinco programas y cuatro cuelgues: cada cuelgue repite el último trozo cada vez más deprisa y más grave, como una cinta que se para | Fa menor | 136 BPM | ~5:45 |
| [`temblor.scd`](supercollider/temblor.scd) | Hard techno a lo *Trepidation* de Stan Christ: la última ronda, la de verdad, y el búnker tiembla. Bombo duro afinado en Do, hoover de rave, acid que chilla y el kit del hardcore de los 90 | Sin intro ni ruptura: la ruleta lleva el arreglo, ronda a ronda; tres sacudidas; el tema en el centro, sobre el bombo | Do menor | 150 BPM | ~4:25 |
| [`la_salida.scd`](supercollider/la_salida.scd) | Techno melódico para cerrar, a lo Bodzin: dejas la escopeta, se abre la puerta y sales. El tema se rompe: sus tres primeras notas, al revés, abren una melodía nueva | Un Bolero: la melodía vuelve cada ocho compases con algo más, sube un tono y se corta en seco | Fa dórico | 124 BPM | ~5:50 |
| [`pista_oculta.scd`](supercollider/pista_oculta.scd) | La pista escondida, tras el silencio del final, a lo *Hidden T* de Enrico Sangiuliano: techno peak time de Drumcode con un riff grave y saturado que da vueltas, kit 909 y stabs | Empieza en frío con el riff solo; sin ruptura: una nota sube dos octavas en 32 compases y revienta en cuatro sin bombo | Sol menor | 126 BPM | ~5:50 |
| [`sesion.scd`](supercollider/sesion.scd) | Los seis seguidos, fundidos en sus puntos de enlace, y la pista oculta | | | | ~39 min |
| [`bunker.scd`](supercollider/bunker.scd) | Los instrumentos y el motor que comparten los temas. No se toca para tocar | | | | |
| [`voces/`](supercollider/voces) | Las frases del ordenador y del crupier, con la voz de Pablo de Windows. `generar_voces.ps1` las vuelve a crear (con `pwsh`); para añadir una, se añade a su lista | | | | |

**Cómo se toca:** abre el `.scd` en SuperCollider, `Ctrl + A` y `Ctrl + Enter`.
Si el servidor no está arrancado, lo arranca él. Para parar con fundido,
`~parar.()`. Los temas cargan `bunker.scd`, así que tienen que estar en su carpeta.
Los cuatro últimos usan además los samples de SuperDirt (los que se instalan con
Tidal, en `Dirt-Samples`), y *Doble o nada*, *Arranque en frío*, *Temblor* y la
pista oculta, las voces de `voces/`.

**Cada tema tiene su forma.** *Cartucho vivo* es la de siempre, y los demás se
apartan de ella: ninguno repite el esquema de intro, ruptura con redoble y drop.

**La ruleta va de verdad.** Cada pocos compases sale un cartucho de un cargador
barajado (vivo = disparo, de fogueo = clic), así que cada partida suena distinta,
y la ventana de post la va narrando. En *Doble o nada* además te tocan objetos
que cambian la música (la sierra satura el bombo, el inversor da la vuelta a la
línea de acid...), y en *Sin salida* cada cartucho vivo arranca una máquina de la
fábrica (prensa, cinta, pistones, sierra circular, horno, sirena) y cada uno de
fogueo atasca otra. En *Arranque en frío* juega el ordenador y lo dice con la voz de
Pablo; cada cartucho vivo corrompe su arpegio de 8 bits durante 8 compases. En
*Temblor* la ruleta decide el arreglo: cada vivo sube un nivel al búnker (entra la
capa siguiente y el bombo se ensucia) y cada uno de fogueo deja la ronda siguiente a
ciegas. Con `semilla` se puede repetir una partida.

**Cómo encajan.** La línea plana con la que acaba *Cartucho vivo* es un Do, y ese
Do es la tónica de *Doble o nada*: de Fa menor a Do menor, un paso arriba en la
rueda de Camelot (4A → 5A). En la nada del segundo, el acid toca el tema del
primero transportado a Do, y el final amanece en La bemol mayor. *Sin salida*
empieza sobre el último acorde de ese amanecer, un Reb, y lo vuelve oscuro: Do#
frigio. Trae de vuelta el tema del primero, corrompido, y el acid del segundo,
mutado; el monitor pide SOS en morse, y acaba con un apagón y alguien cargando la
escopeta. En esa oscuridad arranca *Arranque en frío*: el ordenador del búnker
vuelve a la ronda 1 y rejuega *Cartucho vivo* digitalizado, en su tono, con su
bombo, su bajo, su arpegio y su tema, hasta que se cuelga del todo. Cuando el
ordenador muere, *Temblor* juega la última ronda, la de verdad, a 150: el tema
vuelve entero por última vez, en Do (4A → 5A), y el búnker tiembla hasta que cede la
cerradura de la puerta. Y *La salida* cierra el set rompiendo el tema: sus tres
primeras notas, al revés (subiendo en vez de caer), abren una melodía nueva en Fa
dórico que llega a un Re natural que el set no había tocado nunca. El tempo va
130 → 134 → 142 → 136 → 150 → 124 BPM.

Y después del «Fin del set», unos segundos de silencio y la **pista oculta**: bajo
tus pies el búnker sigue en marcha, y vuelves a bajar. La T de *Hidden T* es aquí la
del tema: el riff empieza con sus tres primeras notas (Re–Si bemol–Sol, en 3-3-2), y
cuando todo se para, el bombo toca el ritmo del tema. El Fa mayor con el que acaba
*La salida* es el séptimo grado de Sol menor. Al final, abajo, alguien carga la
escopeta y el ordenador repite la ronda uno.

**Para exportar**, `modo = \exportar`: renderiza un WAV sin tiempo real al lado
del `.scd`. Los `.wav` no se suben al repo.

## SuperCollider: temas sueltos

Fuera del set: sin escopeta ni historia del búnker, pero con sus instrumentos y
su motor (`bunker.scd`), así que se tocan igual (`Ctrl + A`, `Ctrl + Enter`,
`~parar.()`). No entran en `sesion.scd`. La batería es la 909 de los samples de
SuperDirt.

| Archivo | Qué es | Forma | Tono | Tempo | Duración |
|---|---|---|---|---|---|
| [`en_fase.scd`](supercollider/en_fase.scd) | Techno melódico de pista grande, con melodía propia: arpegio en pluck, bajo rodante, kit 909, un coro de «aah» en la ruptura, un lead de siete sierras en los drops y una 303 en la parte oscura | El arpegio gira en ciclos de 3, 5, 7 y 6 notas que no cuadran con el compás, así que se desplaza solo. En la ruptura los acordes se mueven por primera vez y el arpegio entra en fase (8 notas). Drop; parte oscura con la 303 y otra vez desfasado; drop final, y amanece: el último Mi resuelve a Fa# **mayor** | Fa# menor | 132 BPM | ~6:15 |

**La melodía** son ocho compases sobre Fa#m · Re · La · Mi: la misma frase tres
veces, cada vez más arriba, y en el Mi llega a lo más alto (un Si) y vuelve. Sale
cuatro veces: asoma de lejos en el groove, el pluck la toca en la ruptura, la
canta el coro y en el drop la lleva el himno, doblado por el pluck una octava
arriba y por el coro una octava abajo.
