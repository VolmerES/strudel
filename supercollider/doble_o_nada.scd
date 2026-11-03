// ═══════════════════════════════════════════════════════════════════════
//  DOBLE O NADA
//  Acid techno en Do frigio · 134 BPM · unos 5 minutos y cuarto
//  Segunda partida del búnker: va después de cartucho_vivo.scd.
//
//  Empieza donde acabó el primero, en la línea plana. Ese pitido es un Do,
//  y aquí ese Do es la tónica: de Fa menor a Do menor, un paso arriba en
//  la rueda de Camelot (4A → 5A), que sube la energía sin chocar. El
//  desfibrilador te devuelve a la mesa en el modo Doble o nada.
//
//  La forma es la apuesta. Cada ronda dobla el bote y dura la mitad que
//  la anterior: 32 compases, 16, 8, 4, 2 y 1, con la ruleta cada vez más
//  deprisa y algo nuevo en cada una. Al final el dealer te da a ti: NADA.
//  Vuelve la línea plana, y solo queda el acid, tocando el tema de
//  Cartucho vivo. «¿Doble o nada?». Otra descarga, y ahora las rondas
//  crecen al doble: 2, 4, 8, 16 y 32 compases, hasta el último cartucho.
//  Y amanece.
//
//  Los objetos del juego son efectos musicales. Te tocan dos por ronda,
//  los usas a veces antes de disparar, y la ventana de post lo cuenta:
//    SIERRA    el disparo hace el doble y el bombo se satura dos compases
//    LUPA      ves el cartucho antes de disparar, con un barrido de filtro
//    INVERSOR  cambia el cartucho y le da la vuelta a la línea de acid
//    ESPOSAS   el dealer pierde el turno: un compás sin bombo
//    CERVEZA   sale un cartucho sin disparar
//
//  Al final amanece en La bemol mayor, que es la relativa de Fa menor: el
//  tono del primer tema, ya en luz. Parece que se acabó... hasta que
//  llegas a la puerta (sin_salida.scd).
//
//  CÓMO SE TOCA
//    Igual que el primero: Ctrl+A y Ctrl+Enter. Tiene que estar en la
//    misma carpeta que bunker.scd y la carpeta voces/. Para parar,
//    ~parar.() o Ctrl + .  Para oír el set entero, abre sesion.scd.
// ═══════════════════════════════════════════════════════════════════════

(
// ─── Ajustes ───────────────────────────────────────────────────────────
var modo    = \tocar;   // \tocar = suena en directo · \exportar = genera un WAV
var tempo   = 134;      // BPM
var semilla = nil;      // nil = partida nueva cada vez · un número = siempre la misma
var salida  = 0;        // primer canal de salida (0 = altavoces)
var volumen = 1.0;      // volumen general, de 0 a 1 (1.0 lo iguala con Cartucho vivo a 0.9)

// ─── Internas ──────────────────────────────────────────────────────────
var dir, bk, h, spb, archivo;
var nota, texto, activo, interp, minseg;
var raiz, objetos, nombres, cargador, inventario, ronda, cargar, jugar;
var sinBombo, sierraEn, invertidoEn;
var rondas, bote, nada, patronMetal, patronToms, patrones, acidTramos, corteAcid, resAcid, driveAcid;
var stabs, tema, acordes, amanecer, melodiaMayor, demonio;

// Los instrumentos y el motor están en bunker.scd, en esta misma carpeta.
dir = thisProcess.nowExecutingPath ?? { \Document.asClass !? { |k| k.current !? { |d| d.path } } };
dir = (dir ? "").dirname;
if (File.exists(dir +/+ "bunker.scd").not) {
    "No encuentro bunker.scd en «%». Guarda este archivo en la misma carpeta.".format(dir).error;
};
bk = (dir +/+ "bunker.scd").load;
h = bk[\herramientas].(tempo);
spb = h[\spb];
nota = h[\nota];
texto = h[\texto];
activo = h[\activo];
interp = h[\interp];
minseg = h[\minseg];
archivo = dir +/+ "doble_o_nada.wav";
if (semilla.notNil) { thisThread.randSeed = semilla };

raiz = 36;   // Do2


// ═══ LA APUESTA ════════════════════════════════════════════════════════
//   0–7     reanimación: línea plana, dos descargas, vuelve el pulso
//   8–39    ronda 1 (32 compases): el bombo y el acid, nada más
//  40–55    ronda 2 (16): toms, metal y ride; el acid cambia de patrón
//  56–63    ronda 3 (8): stabs y un segundo acid una octava arriba
//  64–67    ronda 4 (4): la ruleta, en cada compás
//  68–69    ronda 5 (2): el bombo a corcheas
//  70       ronda 6 (1): el bombo a semicorcheas
//  71       te apuntan a ti
//  72–87    NADA: la línea plana, y el acid solo tocando el tema
//  88–89    ¿doble o nada? · ronda 1 (2 compases)
//  90–93    ronda 2 (4)
//  94–101   ronda 3 (8)
// 102–117   ronda 4 (16)
// 118–149   ronda 5 (32): todo, y la ruleta ya no para
// 150–159   el último cartucho y outro
// 160–175   amanecer en La bemol mayor

// [compás de inicio, compás final, bote]
rondas = [
    [8, 39, "17.500"], [40, 55, "35.000"], [56, 63, "70.000"], [64, 67, "140.000"], [68, 69, "280.000"], [70, 70, "560.000"],
    [88, 89, "17.500"], [90, 93, "35.000"], [94, 101, "70.000"], [102, 117, "140.000"], [118, 149, "280.000"]
];
rondas.do { |r, i|
    var largo = r[1] - r[0] + 1;
    texto.(r[0] * 4, "\n[%]  RONDA % · % · bote: % €".format(minseg.(r[0] * 4), (i % 6) + 1,
        if (largo == 1) { "1 compás" } { "% compases".format(largo) }, r[2]));
};
texto.(0, "\n[0:00]  REANIMACIÓN · línea plana");
texto.(72 * 4, "\n[%]  NADA".format(minseg.(72 * 4)));
texto.(150 * 4, "\n[%]  TODO O NADA: 560.000 €".format(minseg.(150 * 4)));
texto.(160 * 4, "\n[%]  AMANECER · ¿se acabó?".format(minseg.(160 * 4)));
nada = [[71, 87]];


// ═══ LA PARTIDA ════════════════════════════════════════════════════════
// Se juega antes de escribir la música, porque los objetos cambian el
// bombo y el acid de los compases que vienen después.

objetos = [\sierra, \lupa, \inversor, \esposas, \cerveza];
nombres = (sierra: "SIERRA", lupa: "LUPA", inversor: "INVERSOR", esposas: "ESPOSAS", cerveza: "CERVEZA");
cargador = List.new;
inventario = List.new;
ronda = 0;
sinBombo = Set.new;      // compases sin bombo (esposas)
sierraEn = Set.new;      // compases con el bombo y el acid saturados (sierra)
invertidoEn = Set.new;   // compases con el acid del revés (inversor)

// Cada carga: de 2 a 8 cartuchos barajados, al menos uno vivo y uno de
// fogueo, y dos objetos nuevos (se guardan cuatro como mucho).
cargar = { |beat|
    var cuantos = rrand(2, 8);
    var vivos, nuevos;
    vivos = rrand(1, cuantos - 1);
    nuevos = { objetos.choose } ! 2;
    ronda = ronda + 1;
    cargador = ((\vivo ! vivos) ++ (\fogueo ! (cuantos - vivos))).scramble.asList;
    inventario.addAll(nuevos);
    while { inventario.size > 4 } { inventario.removeAt(0) };
    texto.(beat, "CARGA %: % viv% y % de fogueo. Te tocan: % y %.".format(
        ronda, vivos, if (vivos == 1) { "o" } { "os" }, cuantos - vivos, nombres[nuevos[0]], nombres[nuevos[1]]));
    cuantos.do { |k|
        nota.(beat + (k * 0.25), \bk_metal, [\freq, 1900, \amp, 0.06, \decay, 0.05, \pan, rrand(-0.4, 0.4)]);
    };
};

// Una jugada en el compás c: a veces un objeto, montar la escopeta en el
// tiempo  montaje  y disparar en el primer tiempo del compás siguiente.
// Con  forzado  el cartucho es vivo y no sale del cargador.
jugar = { |c, forzado = false, montaje = 3.0, final = false|
    var b = c * 4;
    var golpe = (c + 1) * 4;
    var potencia = if (forzado) { 1.6 } { 1 };
    var objeto = nil;
    var bala, dice, sierra, extra;

    if (forzado.not and: { cargador.isEmpty }) { cargar.(b) };
    if (forzado.not and: { inventario.notEmpty and: { 0.55.coin } }) {
        objeto = inventario.removeAt(inventario.size.rand);
    };
    bala = if (forzado) { \vivo } { cargador.pop };
    dice = { |x| if (x == \vivo) { "VIVO" } { "de fogueo" } };
    sierra = objeto == \sierra;

    // ── el objeto, antes de montar ──
    case
    { objeto == \lupa } {
        texto.(b + 1, "  LUPA: miras la recámara... es %".format(dice.(bala)));
        nota.(b + 1, \bk_subida, [\amp, 0.08, \dur, 2 * spb, \desde, 600, \hasta, 5000, \rev, 0.2]);
    }
    { objeto == \inversor } {
        bala = if (bala == \vivo) { \fogueo } { \vivo };
        texto.(b + 1, "  INVERSOR: el cartucho cambia, y el acid se da la vuelta");
        nota.(b + 1, \bk_carga, [\amp, 0.05, \dur, 0.35, \desde, 3000, \hasta, 250, \rev, 0.3]);
        ((c + 1)..(c + 8)).do { |x| invertidoEn.add(x) };
    }
    { sierra } {
        texto.(b + 1, "  SIERRA: le recortas el cañón");
        4.do { |k|
            nota.(b + 1 + (k * 0.5), \bk_sierra, [
                \amp, 0.12, \dur, 0.18, \pan, 0.2,
                \desde, if (k.even) { 1800 } { 3200 }, \hasta, if (k.even) { 3200 } { 1800 }
            ]);
        };
    }
    { objeto == \esposas } {
        texto.(b + 1, "  ESPOSAS: el dealer pierde el próximo turno");
        [2.0, 2.25].do { |d| nota.(b + d, \bk_metal, [\freq, 1400, \amp, 0.08, \decay, 0.07, \pan, -0.2]) };
        sinBombo.add(c + 1);
    }
    { objeto == \cerveza } {
        texto.(b + 1, "  CERVEZA: un trago y fuera el cartucho");
    };

    // ── monta ──
    nota.(b + montaje, \bk_corredera, [\amp, 0.32 * potencia, \tono, 1, \pan, -0.1]);
    nota.(b + montaje + 0.5, \bk_corredera, [\amp, 0.38 * potencia, \tono, 0.82, \pan, 0.1]);

    // ── y dispara ──
    case
    { objeto == \cerveza } {
        [0.0, 0.25, 0.375].do { |d, i|
            nota.(golpe + d, \bk_metal, [\freq, 2600, \amp, 0.06 / (i + 1), \decay, 0.08, \pan, -0.3]);
        };
        texto.(golpe, "  compás %: sale un cartucho % sin disparar".format(c + 2, dice.(bala)));
    }
    { bala == \vivo } {
        nota.(golpe, \bk_disparo, [
            \amp, (if (forzado) { 0.85 } { 0.5 }) * (if (sierra) { 1.3 } { 1 }),
            \tono, if (sierra) { 0.75 } { 1 }, \drive, if (sierra) { 5 } { 2.5 }, \rev, 0.35
        ]);
        // el casquillo rebota en el suelo
        [0.75, 1.0, 1.125].do { |d, i|
            nota.(golpe + d, \bk_metal, [\freq, 2600, \amp, 0.05 / (i + 1), \decay, 0.08, \pan, 0.4]);
        };
        if (sierra) { sierraEn.add(c + 1); sierraEn.add(c + 2) };
        extra = case
            { final } { ". El dealer cae. GANAS 560.000 €." }
            { sierra } { " ×2 (sierra)" }
            { forzado } { "  (el dealer no falla)" }
            { true } { "" };
        texto.(golpe, "  compás %: VIVO%".format(c + 2, extra));
    }
    { true } {
        nota.(golpe, \bk_clic, [\amp, 0.3]);
        texto.(golpe, "  compás %: de fogueo%".format(c + 2, if (sierra) { " (sierra desperdiciada)" } { "" }));
    };
};

cargar.(10 * 4);   // el dealer carga mientras vuelves a la mesa
// La ruleta al final de cada ronda y, en las largas, cada 8 compases.
[15, 23, 31, 39, 47, 55, 59, 63, 64, 65, 66, 67, 68, 69, 70,
    89, 93, 101, 109, 117, 125, 133, 141].do { |c| jugar.(c) };
jugar.(149, true, 3.0, true);   // el último cartucho

// El compás 71: el dealer te apunta a ti. Y el 72 es la nada.
nota.((71 * 4) + 1, \bk_corredera, [\amp, 0.55, \tono, 1, \pan, -0.1]);
nota.((71 * 4) + 1.5, \bk_corredera, [\amp, 0.65, \tono, 0.82, \pan, 0.1]);
texto.((71 * 4) + 1, "  El dealer gira la escopeta hacia ti.");
nota.(72 * 4, \bk_disparo, [\amp, 0.8, \tono, 0.8, \drive, 4, \rev, 0.5]);
texto.(72 * 4, "  VIVO. Lo pierdes todo.");


// ═══ REANIMACIÓN ═══════════════════════════════════════════════════════

// La línea plana: la misma nota con la que acaba Cartucho vivo (Do6).
nota.(0, \bk_pitido, [\amp, 0.05, \ataque, 1.0, \dur, (6 * 4 * spb) - 1.0, \rel, 0.03, \rev, 0.2]);
// Dos descargas: la primera no basta.
nota.(2 * 4, \bk_carga, [\amp, 0.05, \dur, 8 * spb, \desde, 261.63, \hasta, 2093, \rev, 0.2]);
nota.(4 * 4, \bk_choque, [\amp, 0.6, \rev, 0.4]);
texto.(4 * 4, "  ¡descarga!");
nota.(5 * 4, \bk_carga, [\amp, 0.06, \dur, 4 * spb, \desde, 523.25, \hasta, 4186, \rev, 0.2]);
nota.(6 * 4, \bk_choque, [\amp, 0.75, \rev, 0.45]);
texto.(6 * 4, "  ¡descarga! ...hay pulso.");
// El corazón vuelve, a trompicones, y el monitor con él.
[1.5, 2.75].do { |d| nota.((6 * 4) + d, \bk_latido, [\amp, 0.35, \freq, 50]) };
[7, 9, 11, 13, 15].do { |c| [0, 2].do { |q| nota.((c * 4) + q, \bk_pitido, [\amp, 0.03, \rev, 0.15]) } };


// ═══ NADA, Y ¿DOBLE O NADA? ════════════════════════════════════════════

// La línea plana otra vez, dieciséis compases.
nota.(72 * 4, \bk_pitido, [\amp, 0.04, \ataque, 0.01, \dur, (15 * 4 * spb) + (2 * spb), \rel, 0.03, \rev, 0.2]);
// «¿Doble o nada?»... y la descarga.
demonio = [\inicio, 0.08, \tono, 0.62, \velocidad, 0.95, \graves, 60, \drive, 3.5, \rev, 0.35, \dly, 0.1];
nota.((87 * 4) + 1, \bk_muestra, [\buf, \vDoble, \amp, 1.6, \dur, 2] ++ demonio);
texto.((87 * 4) + 1, "  «¿Doble o nada?»");
nota.((86 * 4), \bk_carga, [\amp, 0.06, \dur, 8 * spb, \desde, 261.63, \hasta, 2093, \rev, 0.2]);
nota.(88 * 4, \bk_choque, [\amp, 0.75, \rev, 0.45]);
texto.(88 * 4, "  ¡descarga! Doble.");


// ═══ BATERÍA ═══════════════════════════════════════════════════════════

// ─── Bombo: a negras; en las rondas cortas, a corcheas y a semicorcheas ─
176.do { |c|
    var drive = case
        { c < 40 } { 1.6 }
        { c < 64 } { 2.0 }
        { c < 71 } { 2.6 }
        { c < 102 } { 1.8 }
        { c < 118 } { 2.4 }
        { c < 150 } { 3.0 }
        { true } { 1.8 };
    var pasos = case
        { activo.(c, [[68, 69]]) } { (0, 0.5 .. 3.5) }
        { c == 70 } { (0, 0.25 .. 3.75) }
        { true } { [0, 1, 2, 3] };
    if (sierraEn.includes(c)) { drive = drive + 2.5 };
    if (activo.(c, [[8, 70], [88, 157]]) and: { sinBombo.includes(c).not }) {
        pasos.do { |q|
            var f = if (c == 70) { q.linexp(0, 3.75, 1, 1.6) } { 1 };
            nota.((c * 4) + q, \bk_bombo, [\amp, if (c == 70) { 0.55 } { 0.65 }, \drive, drive, \freq, 49 * f,
                \decay, if (activo.(c, [[68, 70]])) { 0.2 } { 0.42 }]);
        };
    };
};

// ─── Rumble ────────────────────────────────────────────────────────────
176.do { |c|
    if (activo.(c, [[8, 39], [94, 157]]) and: { sinBombo.includes(c).not }) {
        4.do { |q| nota.((c * 4) + q + 0.125, \bk_rumble, [\amp, 0.32, \freq, 32.7, \rev, 0.1]) };
    };
};

// ─── Hi-hats: en la ronda 4, todos abiertos ────────────────────────────
176.do { |c|
    var cerrados = activo.(c, [[16, 70], [90, 155]]);
    var abiertos = activo.(c, [[12, 70], [90, 157]]);
    16.do { |p|
        var b = (c * 4) + (p * 0.25);
        if (abiertos and: { ((p % 4) == 2) or: { activo.(c, [[64, 67]]) and: { p.odd } } }) {
            nota.(b, \bk_hat, [\amp, 0.1, \decay, 0.2, \tono, 8500, \pan, 0.1]);
        } {
            if (cerrados) {
                nota.(b, \bk_hat, [
                    \amp, [0.05, 0.03, 0.07, 0.035][p % 4] * rrand(0.85, 1.15),
                    \decay, [0.04, 0.03, 0.05, 0.03][p % 4],
                    \tono, 10000, \pan, -0.15
                ]);
            };
        };
    };
};

// ─── Palmas ────────────────────────────────────────────────────────────
176.do { |c|
    if (activo.(c, [[24, 70], [90, 151]])) {
        [4, 12].do { |p| nota.((c * 4) + (p * 0.25), \bk_palmas, [\amp, 0.3, \rev, 0.18]) };
        if (activo.(c, [[118, 149]]) and: { c.odd }) {
            nota.((c * 4) + 3.75, \bk_palmas, [\amp, 0.1, \rev, 0.3, \pan, 0.3]);
        };
    };
};

// ─── Ride ──────────────────────────────────────────────────────────────
176.do { |c|
    if (activo.(c, [[40, 70], [102, 149]])) {
        8.do { |i| nota.((c * 4) + (i * 0.5), \bk_ride, [\amp, if (i.odd) { 0.05 } { 0.03 }, \rev, 0.1, \pan, 0.3]) };
    };
};

// ─── Toms (3-3-2 repartido en dos compases) ────────────────────────────
patronToms = [[2, 160], [7, 125], [10, 100], [18, 160], [23, 140], [26, 110], [29, 95]];
[[40, 67], [94, 149]].do { |r|
    (r[0]..r[1]).do { |c|
        patronToms.do { |t|
            if ((t[0] div: 16) == (c % 2)) {
                nota.((c * 4) + ((t[0] % 16) * 0.25), \bk_tom, [
                    \freq, t[1], \amp, 0.12, \decay, 0.22,
                    \pan, t[1].linlin(90, 160, 0.5, -0.5), \rev, 0.15
                ]);
            };
        };
    };
};

// ─── Metal oxidado ─────────────────────────────────────────────────────
// Cada ronda saca su propio patrón de dos compases al azar y lo repite.
patronMetal = { |densidad, sucio|
    Array.fill(32, { |i|
        if (((i % 4) != 0) and: { densidad.coin }) {
            [[310, 420, 560, 760, 990].choose, rrand(0.06, 0.12), sucio]
        } { nil }
    })
};
[
    [40, 55, patronMetal.(0.18, 0.2)],
    [56, 70, patronMetal.(0.3, 0.5)],
    [94, 117, patronMetal.(0.25, 0.4)],
    [118, 149, patronMetal.(0.38, 0.8)],
    [150, 157, patronMetal.(0.1, 0.2)]
].do { |tramo|
    (tramo[0]..tramo[1]).do { |c|
        16.do { |p|
            var golpe = tramo[2][((c % 2) * 16) + p];
            if (golpe.notNil) {
                nota.((c * 4) + (p * 0.25), \bk_metal, [
                    \freq, golpe[0], \amp, golpe[1], \sucio, golpe[2],
                    \decay, 0.22, \pan, golpe[0].linlin(300, 1000, -0.6, 0.6), \rev, 0.12
                ]);
            };
        };
    };
};


// ═══ ACID ══════════════════════════════════════════════════════════════
// Patrones de 16 pasos a lo 303: [nota sobre Do2, acento, desliza hacia la
// siguiente]. nil es silencio. Notas: 0 Do · 1 Reb · 3 Mib · 6 Solb ·
// 7 Sol · 10 Sib · 12 Do · 13 Reb · 15 Mib.
patrones = (
    a: [[0, 1, 0], [0, 0, 0], [12, 0, 1], [0, 0, 0], nil, [3, 0, 0], [0, 1, 0], [13, 0, 1],
        [12, 0, 0], [0, 0, 0], [7, 1, 0], [0, 0, 0], [1, 0, 1], [0, 0, 0], [15, 1, 0], [12, 0, 1]],
    b: [[0, 1, 0], [12, 0, 1], [0, 0, 0], [0, 0, 0], [3, 1, 0], [0, 0, 1], [15, 0, 0], [0, 0, 0],
        [13, 1, 1], [12, 0, 0], [0, 0, 0], [7, 0, 1], [6, 1, 0], [0, 0, 0], [10, 0, 1], [12, 1, 0]]
);
acidTramos = [[8, 39, \a], [40, 70, \b], [88, 117, \a], [118, 149, \b], [150, 157, \a]];

// Automatización. Los pares casi repetidos marcan un salto brusco.
corteAcid = [[8, 110], [16, 140], [31, 380], [39, 650], [40, 500], [55, 1100], [63, 1700], [70, 3500],
    [88, 300], [89, 600], [93, 900], [101, 1400], [117, 2400], [118, 1200], [149, 4500], [150, 1500], [157, 160]];
resAcid = [[8, 2.6], [39, 3.0], [70, 3.6], [88, 3.0], [117, 3.4], [149, 3.7], [157, 2.8]];
driveAcid = [[8, 1.5], [39, 2.0], [63, 3.0], [70, 5.0], [88, 2.0], [117, 4.0], [149, 7.0], [150, 2.5], [157, 1.5]];

acidTramos.do { |t|
    var pat = patrones[t[2]];
    (t[0]..t[1]).do { |c|
        var invertido = invertidoEn.includes(c);
        // el inversor sube lo grave y baja lo agudo
        var gira = { |n| if (invertido) { if (n >= 12) { n - 12 } { n + 12 } } { n } };
        16.do { |p|
            var paso = pat[p];
            var hueco = 1;
            var atras = 1;
            var previo, desde, dur, x, lfo, amp;
            if (paso.notNil) {
                // cuánto dura: hasta la siguiente nota
                while { pat.wrapAt(p + hueco).isNil and: { hueco < 16 } } { hueco = hueco + 1 };
                // de dónde viene: si la nota anterior desliza, esta empieza en su altura
                while { pat.wrapAt(p - atras).isNil and: { atras < 16 } } { atras = atras + 1 };
                previo = pat.wrapAt(p - atras);
                desde = if (previo[2] > 0) { (raiz + gira.(previo[0])).midicps } { 0 };
                dur = if (paso[2] > 0) { hueco * 0.25 * spb } { hueco.min(2) * 0.25 * spb * 0.5 };
                x = c + (p / 16);
                lfo = 1 + ((x / 2 * 2pi).sin * (if (c >= 88) { 0.35 } { 0.15 }));
                // la cuadrada de la ronda larga ya suena más fuerte que la sierra
                amp = if (activo.(c, [[118, 149]])) { 0.25 } { 0.45 };
                amp = amp * (if (c >= 150) { (157 - c).linlin(0, 7, 0.25, 1) } { 1 });
                nota.((c * 4) + (p * 0.25), \bk_acido, [
                    \freq, (raiz + gira.(paso[0])).midicps, \desde, desde, \deslizar, 0.07,
                    \dur, dur, \acento, paso[1], \amp, amp,
                    \corte, interp.(x, corteAcid) * lfo, \res, interp.(x, resAcid),
                    \envf, if (paso[1] > 0) { 5 } { 3 }, \decay, 0.2,
                    \drive, interp.(x, driveAcid) * (if (sierraEn.includes(c)) { 1.6 } { 1 }),
                    \onda, if (activo.(c, [[118, 149]])) { 1 } { 0 },
                    \rev, 0.06, \dly, 0.08
                ]);
                // desde la ronda 3, un segundo acid una octava arriba, cuadrado y a contratiempo
                if (activo.(c, [[56, 70], [118, 149]]) and: { p.odd }) {
                    nota.((c * 4) + (p * 0.25), \bk_acido, [
                        \freq, (raiz + 12 + gira.(paso[0])).midicps, \dur, 0.05, \acento, paso[1], \amp, 0.12,
                        \corte, interp.(x, corteAcid) * 1.5, \res, 3.2, \envf, 4, \decay, 0.12, \drive, 3,
                        \onda, 1, \pan, if (p % 4 == 1) { -0.4 } { 0.4 }, \rev, 0.1, \dly, 0.25
                    ]);
                };
            };
        };
    };
};

// En la nada, el acid se queda solo y toca el tema de Cartucho vivo, en Do,
// ligando las notas seguidas, con el filtro abriéndose poco a poco.
tema = bk[\tema].collect { |m| [m[0], m[1], m[2] - 17] };
[72, 80].do { |desde|
    tema.do { |m, i|
        var previa = if (i > 0) { tema[i - 1] } { nil };
        var liga = previa.notNil and: { (previa[0] + previa[1]) == m[0] };
        var x = desde + (m[0] / 8);
        nota.((desde * 4) + (m[0] * 0.5), \bk_acido, [
            \freq, m[2].midicps, \desde, if (liga) { previa[2].midicps } { 0 }, \deslizar, 0.12,
            \dur, m[1] * 0.5 * spb * 0.95, \acento, if (m[1] >= 6) { 1 } { 0 }, \amp, 0.34,
            \corte, x.linexp(72, 88, 250, 2200), \res, 3.6, \envf, 3, \decay, 0.35, \drive, 2.5,
            \rev, 0.25, \dly, 0.3
        ]);
    };
};
texto.(72 * 4, "  Solo queda el acid, y el tema de la primera partida.");


// ═══ ARMONÍA ═══════════════════════════════════════════════════════════

// ─── Stabs a contratiempo: Dom7, y Rebmaj7 (la segunda frigia) en la
//     ronda larga, alternando cada dos compases ────────────────────────
stabs = (cm: [48, 51, 55, 58], db: [49, 53, 56, 60]);
[[56, 70, [3, 10, 19, 26, 30]], [102, 117, [10, 26]], [118, 149, [3, 10, 19, 26, 30]]].do { |t|
    (t[0]..t[1]).do { |c|
        16.do { |p|
            var acorde, corte;
            if (t[2].includes(((c % 2) * 16) + p)) {
                acorde = if ((c >= 118) and: { (c div: 2).odd }) { stabs[\db] } { stabs[\cm] };
                corte = interp.(c, [[56, 1500], [70, 3000], [102, 1800], [117, 3000], [149, 5000]]);
                acorde.do { |n, i|
                    nota.((c * 4) + (p * 0.25), \bk_stab, [
                        \freq, n.midicps, \amp, 0.11, \dur, 0.1, \corte, corte,
                        \pan, [-0.3, -0.1, 0.1, 0.3][i], \rev, 0.25, \dly, 0.3
                    ]);
                };
            };
        };
    };
};

// ─── El amanecer: La bemol mayor ───────────────────────────────────────
// Lab · Mib · Fam · Reb. El último acorde se queda sonando.
amanecer = bk[\acordesMayor];
160.forBy(175, 2) { |c|
    var ultimo = c == 174;
    amanecer[((c - 160) div: 2) % 4].do { |n|
        nota.(c * 4, \bk_pad, [
            \freq, n.midicps, \amp, 0.04,
            \dur, (2 * 4 * spb) - (if (c == 160) { 2.5 } { 0.3 }), \ataque, if (c == 160) { 2.5 } { 0.3 },
            \rel, if (ultimo) { 7.0 } { 2.0 }, \corte, 2200, \rev, 0.45, \dly, 0.05
        ]);
    };
};
// Y el mismo ritmo 3-3-2 en La bemol mayor, en el acid, ya tranquilo.
melodiaMayor = bk[\temaMayor];
melodiaMayor.do { |m, i|
    var previa = if (i > 0) { melodiaMayor[i - 1] } { nil };
    var liga = previa.notNil and: { (previa[0] + previa[1]) == m[0] };
    nota.((168 * 4) + (m[0] * 0.5), \bk_acido, [
        \freq, (m[2] - 12).midicps, \desde, if (liga) { (previa[2] - 12).midicps } { 0 }, \deslizar, 0.1,
        \dur, m[1] * 0.5 * spb * 0.9, \amp, 0.25, \corte, 1100, \res, 2.2, \envf, 2, \decay, 0.4, \drive, 1.5,
        \rev, 0.35, \dly, 0.3
    ]);
};


// ═══ ATMÓSFERA ═════════════════════════════════════════════════════════

// ─── Dron ──────────────────────────────────────────────────────────────
// [compás, compases, ataque, release, amp, corte]
[[0, 16, 8, 4, 0.14, 260], [72, 15.5, 1, 0.3, 0.12, 300], [160, 16, 4, 6, 0.1, 400]].do { |d|
    nota.(d[0] * 4, \bk_dron, [
        \freq, 65.41, \amp, d[4], \corte, d[5],
        \ataque, d[2], \rel, d[3], \dur, (d[1] * 4 * spb) - d[2],
        \rev, 0.3
    ]);
};
// Golpes de metal sueltos y graves, con mucha reverb, en la reanimación y la nada.
[[0, 7], [72, 86]].do { |r|
    (r[0]..r[1]).do { |c|
        rrand(0, 1).do {
            nota.((c * 4) + (rrand(0, 15) * 0.25), \bk_metal, [
                \freq, rrand(110, 260), \amp, 0.05, \decay, 1.4, \sucio, 0.15,
                \pan, rrand(-0.7, 0.7), \rev, 0.5
            ]);
        };
    };
};
// Al amanecer, el corazón en calma.
(164..175).do { |c| if (c.even) {
    nota.(c * 4, \bk_latido, [\amp, 0.3, \freq, 50]);
    nota.((c * 4) + 0.5, \bk_latido, [\amp, 0.18, \freq, 58]);
} };


// ═══ A SONAR ═══════════════════════════════════════════════════════════

// Si se toca como sesión, mientras se apaga el último Reb arranca Sin
// salida, que empieza sobre ese mismo Reb y lo vuelve oscuro (Do# frigio).
h[\encadenar].(176 * 4);

bk[\sonar].((
    nombre: "DOBLE O NADA", modo: modo, tempo: tempo, salida: salida, volumen: volumen,
    archivo: archivo, compases: 176, cola: 10,
    muestras: (vDoble: dir +/+ "voces/doble_o_nada.wav"), ev: h[\ev]
));
)
