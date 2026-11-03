// ═══════════════════════════════════════════════════════════════════════
//  SESIÓN · las seis partidas del búnker, seguidas
//
//    Cartucho vivo  →  acaba en una línea plana (un Do)
//    Doble o nada   →  empieza en esa línea plana; acaba amaneciendo en Reb
//    Sin salida     →  empieza sobre ese Reb... y la puerta no abre.
//                      Acaba con un apagón y alguien cargando la escopeta.
//    Arranque en frío → en la oscuridad arranca el generador y el
//                      ordenador del búnker, que juega la ronda 1 otra vez.
//    Temblor        →  el ordenador ha muerto y queda la última ronda, la
//                      de verdad: hard techno, y el búnker tiembla hasta
//                      que cede la cerradura.
//    La salida      →  dejas la escopeta, se abre la puerta y sales:
//                      techno melódico, y el tema por fin se rompe.
//    ...            →  y tras el silencio, la pista oculta.
//
//  Cada tema arranca el siguiente en su punto de enlace, así que suenan
//  fundidos y sin cortes. Unos 39 minutos en total.
//
//  Ctrl+A y Ctrl+Enter. Para parar, ~parar.() (y entonces ya no se
//  encadena nada más) o Ctrl + .
// ═══════════════════════════════════════════════════════════════════════

(
var dir = thisProcess.nowExecutingPath ?? { \Document.asClass !? { |k| k.current !? { |d| d.path } } };
dir = (dir ? "").dirname;

~parar.value;   // si sonaba algo, se para antes de preparar la sesión
~bunkerCola = List[dir +/+ "doble_o_nada.scd", dir +/+ "sin_salida.scd", dir +/+ "arranque_en_frio.scd",
    dir +/+ "temblor.scd", dir +/+ "la_salida.scd", dir +/+ "pista_oculta.scd"];
~bunkerEncadenado = true;
(dir +/+ "cartucho_vivo.scd").load;
)
