// ═══════════════════════════════════════════════════════════════════════
//  LA SALIDA
//  Techno melódico · Fa dórico · 124 BPM · unos 5 minutos y 40
//  Sexta y última partida del búnker: va después de temblor.scd.
//
//  El búnker ha dejado de temblar y la cerradura ha cedido. Dejas la
//  escopeta sobre la mesa, la puerta se abre y subes. A lo Afterlife /
//  Stephan Bodzin: un sinte analógico con portamento hace de arpegio, de
//  bajo y de melodía.
//
//  La forma es la del Bolero: una sola subida, sin ruptura y sin parar.
//  La melodía nueva (ocho compases) suena desde el compás 16 y cada vez
//  que vuelve entra algo: el bajo, los hats, las palmas, una segunda voz
//  en terceras, el mismo sinte saturado una octava abajo, stabs, el
//  ride... En las dos últimas vueltas todo sube un tono, y en lo más
//  alto se corta en seco: estás fuera. Viento, pájaros y un Fa mayor.
//
//  Aquí se rompe todo lo que llevaban los otros temas:
//    · el tema de Cartucho vivo solo deja sus tres primeras notas, y al
//      revés: no cae (Do–Lab–Fa), sube (Fa–Lab–Do). Desde ahí sale una
//      melodía nueva que aterriza en un Re natural, la sexta dórica, una
//      nota que el set no había tocado nunca: Fa menor, pero con luz;
//    · los acordes ya no son frigios: Fam9 · Sib · Lab7M · Mib/Sol;
//    · sin ruleta y sin disparos. El corazón se calma al principio, y ya
//      no vuelve.
//
//  CÓMO SE TOCA
//    Ctrl+A y Ctrl+Enter. Tiene que estar en la misma carpeta que
//    bunker.scd, y usa los samples de SuperDirt. Para parar, ~parar.()
//    o Ctrl + .  Para oír el set entero, abre sesion.scd.
// ═══════════════════════════════════════════════════════════════════════

(
// ─── Ajustes ───────────────────────────────────────────────────────────
var modo    = \tocar;   // \tocar = suena en directo · \exportar = genera un WAV
var tempo   = 124;      // BPM
var semilla = nil;      // nil = cada vez un poco distinto · un número = siempre igual
var salida  = 0;        // primer canal de salida (0 = altavoces)
var volumen = 1.0;      // volumen general, de 0 a 1

// ─── Internas ──────────────────────────────────────────────────────────
var dir, bk, h, spb, archivo, nota, texto, activo, interp, minseg;
var dirt, muestras, muestra;
var acordes, cual, melodia, escala, tercera, patronArp, vuelta, desde, sube, fin, crece;
var cantar;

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
archivo = dir +/+ "la_salida.wav";
if (semilla.notNil) { thisThread.randSeed = semilla };


// ═══ MUESTRAS ══════════════════════════════════════════════════════════

dirt = Platform.userAppSupportDir +/+ "downloaded-quarks" +/+ "Dirt-Samples";
muestras = (
    hatC: dirt +/+ "808/CH.WAV",
    hatA: dirt +/+ "808oh/OH10.WAV",
    maracas: dirt +/+ "808/MA.WAV",
    rimshot: dirt +/+ "808/RS.WAV",
    palmas: dirt +/+ "realclaps/2.wav",
    platillo: dirt +/+ "808cy/CY0010.WAV",
    viento: dirt +/+ "wind/000_wind1.wav",
    pajaros1: dirt +/+ "birds/002_2.wav",
    pajaros2: dirt +/+ "birds/004_4.wav"
);
muestra = { |beat, nombre, args| nota.(beat, \bk_muestra, [\buf, nombre] ++ (args ? [])) };


// ═══ ARMONÍA Y MELODÍA ═════════════════════════════════════════════════
// Fa dórico (Fa Sol Lab Sib Do Re Mib): dos compases por acorde, y la
// melodía dura lo mismo que una vuelta de acordes: ocho compases.
// [voces del pad, notas del arpegio, bajo]
acordes = [
    [[53, 56, 60, 63, 67], [53, 60, 63, 67, 68], 29],   // Fam9
    [[50, 53, 58, 62, 65], [46, 53, 58, 62, 65], 34],   // Sib: el acorde dórico, el de la luz
    [[51, 56, 60, 63, 67], [44, 51, 56, 60, 63], 32],   // Lab7M
    [[55, 58, 63, 67, 70], [43, 51, 55, 58, 63], 31]    // Mib/Sol
];
cual = { |c| acordes[(c div: 2) % 4] };

// La melodía nueva: [tiempo, duración en tiempos, nota]. Empieza con el
// tema de Cartucho vivo al revés (Fa–Lab–Do, subiendo) y llega al Re dórico.
melodia = [
    [0, 1, 65], [1, 1, 68], [2, 2, 72],
    [4, 3, 74], [7, 1, 72],
    [8, 1, 74], [9, 1, 77], [10, 2, 75],
    [12, 4, 74],
    [16, 1, 72], [17, 1, 75], [18, 2, 80],
    [20, 3, 79], [23, 1, 75],
    [24, 2, 77], [26, 1, 75], [27, 1, 74],
    [28, 2, 70], [30, 2, 72]
];
// La segunda voz: la misma melodía una tercera más abajo, dentro de la escala.
escala = [5, 7, 8, 10, 0, 2, 3];
tercera = { |n| var i = escala.indexOf(n % 12); n - ((n % 12) - escala.wrapAt(i - 2) % 12) };

// En qué vuelta estamos (cada vuelta, ocho compases) y cuándo entra cada cosa.
vuelta = { |c| c div: 8 };
desde = { |c, v| vuelta.(c) >= v };
// En las dos últimas vueltas todo sube un tono; en el 168 se corta.
sube = { |c| if (c >= 152) { 2 } { 0 } };
fin = 168;
// Y todo va creciendo de vuelta en vuelta, como en el Bolero.
crece = { |c| interp.(c, [[16, 0.5], [151, 1.0]]) };


// ═══ LA FORMA: CADA VUELTA, ALGO MÁS ═══════════════════════════════════
//   vuelta  compás  entra
//     0       0     la puerta; el arpegio solo; el corazón se calma
//     1       8     el pad
//     2      16     el bombo, y la melodía, filtrada
//     3      24     el bajo rodante
//     4      32     hats
//     5      40     palmas; la melodía se abre
//     6      48     hat abierto
//     7      56     maracas y rimshot; el sinte saturado una octava abajo
//     8      64     stabs
//     9      72     ride; el arpegio también una octava arriba
//    10      80     la segunda voz, en terceras
//    11–14   88     todo se va abriendo; el bajo aprieta
//    15–17  120     la melodía en tres octavas
//    18     144     algo sube...
//    19–20  152     ...todo un tono arriba
//           168     corte en seco: fuera

texto.(0, "\n[0:00]  LA SALIDA");


// ═══ LA PUERTA Y EL CORAZÓN ════════════════════════════════════════════

nota.(1, \bk_metal, [\freq, 180, \amp, 0.1, \decay, 0.6, \sucio, 0.1, \rev, 0.3]);
nota.(1.25, \bk_metal, [\freq, 420, \amp, 0.06, \decay, 0.3, \rev, 0.3]);
texto.(1, "  Dejas la escopeta sobre la mesa.");
nota.(1 * 4, \bk_puerta, [\amp, 0.22, \dur, 3, \rev, 0.4]);
texto.(1 * 4, "  La puerta se abre.");
// El corazón, cada vez más despacio, hasta que ya no hace falta oírlo.
[0, 1.5, 3.2, 5.1, 7.3, 9.8, 12.6, 15.8, 19.5].do { |d, k|
    nota.(2 + d, \bk_latido, [\amp, k.linlin(0, 8, 0.3, 0.1), \freq, 50]);
};
texto.(2, "  El corazón se calma.");


// ═══ BATERÍA ═══════════════════════════════════════════════════════════

fin.do { |c|
    var b0 = c * 4;
    var t = sube.(c);
    // el bombo redondo de Cartucho vivo, afinado con la tónica
    if (desde.(c, 2)) {
        4.do { |q| nota.(b0 + q, \bk_bombo, [\amp, crece.(c).linlin(0.5, 1, 0.75, 1.05), \drive, 1.2, \decay, 0.45,
            \freq, (29 + t).midicps]) };
    };
    // hats cerrados en semicorcheas
    if (desde.(c, 4)) {
        16.do { |p|
            if (((p % 4) != 2) or: { desde.(c, 6).not }) {
                muestra.(b0 + (p * 0.25), \hatC, [\amp, [0.32, 0.13, 0.24, 0.16][p % 4] * rrand(0.85, 1.15) * crece.(c), \pan, -0.15]);
            } {
                muestra.(b0 + (p * 0.25), \hatA, [\amp, 0.32 * crece.(c), \dur, 0.25, \rel, 0.1, \pan, 0.15]);
            };
        };
    };
    // palmas con sala
    if (desde.(c, 5)) { [1, 3].do { |q| muestra.(b0 + q, \palmas, [\amp, 0.5 * crece.(c), \rev, 0.4]) } };
    // maracas y rimshot con eco
    if (desde.(c, 7)) {
        [1, 3, 5, 7, 9, 11, 13, 15].do { |p| muestra.(b0 + (p * 0.25), \maracas, [\amp, 0.14, \pan, 0.35]) };
        [3, 10].do { |p| muestra.(b0 + (p * 0.25), \rimshot, [\amp, 0.2, \pan, -0.3, \dly, 0.25]) };
    };
    // ride a corcheas
    if (desde.(c, 9)) {
        8.do { |i| nota.(b0 + (i * 0.5), \bk_ride, [\amp, if (i.odd) { 0.05 } { 0.03 }, \rev, 0.1, \pan, 0.3]) };
    };
};
// El único platillo del tema: cuando todo sube un tono.
muestra.(152 * 4, \platillo, [\amp, 0.3, \dur, 3, \rel, 0.6, \rev, 0.3]);


// ═══ BAJO RODANTE ══════════════════════════════════════════════════════
fin.do { |c|
    var corte = interp.(c, [[24, 220], [87, 420], [119, 520], [151, 650], [167, 750]]);
    if (desde.(c, 3)) {
        16.do { |p|
            var pos = p % 4;
            if (pos != 0) {
                nota.((c * 4) + (p * 0.25), \bk_analogico, [
                    \freq, (cual.(c)[2] + sube.(c)).midicps, \amp, [0, 0.3, 0.5, 0.38][pos] * crece.(c).linlin(0.5, 1, 0.7, 1),
                    \dur, [0, 0.05, 0.1, 0.06][pos], \corte, corte, \res, if (desde.(c, 11)) { 1.4 } { 0.8 },
                    \envf, 2.5, \decay, 0.1, \sub, 0.7
                ]);
            };
        };
    };
};


// ═══ EL ARPEGIO, A LO BODZIN ═══════════════════════════════════════════
// Cinco notas del acorde en 16 semicorcheas, con portamento en los
// saltos. El filtro se abre de vuelta en vuelta.
patronArp = [0, 1, 2, 1, 3, 1, 2, 4, 0, 1, 2, 1, 3, 4, 2, 1];
fin.do { |c|
    var notas = cual.(c)[1] + sube.(c);
    var corte = interp.(c, [[0, 200], [15, 500], [47, 1300], [87, 2400], [151, 4500], [167, 6000]]);
    16.do { |p|
        var x = c + (p / 16);
        var n = notas[patronArp[p]];
        var previo = notas[patronArp.wrapAt(p - 1)];
        var salta = (n - previo).abs >= 7;
        nota.((c * 4) + (p * 0.25), \bk_analogico, [
            \freq, n.midicps, \desde, if (salta) { previo.midicps } { 0 }, \deslizar, 0.05,
            \amp, 0.18 * (if ((p % 4) == 0) { 1 } { 0.75 }) * (if (c < 8) { c.linlin(0, 7, 0.4, 0.6) } { crece.(c).max(0.6) }),
            \dur, 0.09, \corte, corte * (1 + ((x / 8 * 2pi).sin * 0.25)),
            \res, 1.6, \envf, 2, \decay, 0.15, \ancho, 0.35,
            \pan, (p * 0.6).sin * 0.3, \rev, 0.15, \dly, 0.22
        ]);
        // una octava arriba también, desde la vuelta 9
        if (desde.(c, 9) and: { p.even }) {
            nota.((c * 4) + (p * 0.25), \bk_analogico, [
                \freq, (n + 12).midicps, \amp, 0.08, \dur, 0.07, \corte, corte * 1.5, \res, 1, \envf, 1.5,
                \decay, 0.1, \pan, (p * 0.6).cos * 0.4, \rev, 0.2, \dly, 0.25
            ]);
        };
    };
};


// ═══ EL PAD ════════════════════════════════════════════════════════════
8.forBy(fin - 2, 2) { |c|
    cual.(c)[0].do { |n, i|
        nota.(c * 4, \bk_pad, [\freq, (n + sube.(c)).midicps, \amp, 0.035 * crece.(c).max(0.7),
            \ataque, if (c == 8) { 4 } { 0.6 }, \dur, (2 * 4 * spb) - 0.6, \rel, 1,
            \corte, interp.(c, [[8, 700], [87, 1400], [166, 2600]])]);
    };
};


// ═══ LA MELODÍA ════════════════════════════════════════════════════════
// Cantada por el mismo sinte analógico, ligando cada nota con la anterior.
// [vuelta, instrumento, octava, voz (0 = melodía, 1 = tercera abajo), amp, corte]
cantar = { |c0, def, octava, voz, amp, corte, extra|
    var notas = melodia.collect { |m| if (voz == 1) { [m[0], m[1], tercera.(m[2])] } { m } };
    notas.do { |m, i|
        var previa = if (i > 0) { notas[i - 1] } { nil };
        var liga = previa.notNil and: { (previa[0] + previa[1]) == m[0] };
        var t = sube.(c0);
        nota.((c0 * 4) + m[0], def, [
            \freq, (m[2] + octava + t).midicps, \desde, if (liga) { (previa[2] + octava + t).midicps } { 0 },
            \deslizar, 0.07, \amp, amp * crece.(c0), \dur, m[1] * spb * 0.9, \corte, corte, \rev, 0.25, \dly, 0.18
        ] ++ (extra ? []));
    };
};
16.forBy(fin - 8, 8) { |c|
    var v = vuelta.(c);
    var corte = interp.(c, [[16, 900], [32, 1300], [40, 2600], [119, 3500], [160, 5000]]);
    // la melodía, en el analógico con su portamento
    cantar.(c, \bk_analogico, 0, 0, 0.2, corte,
        [\res, 1.1, \envf, 1.2, \decay, 0.5, \ancho, 0.3]);
    // el mismo dibujo, saturado y dando vueltas, una octava abajo
    if (v >= 7) {
        cantar.(c, \bk_rasgo, -12, 0, 0.12, corte * 0.8, [\res, 1.6, \envf, 1.5, \decay, 0.4, \drive, 2.5,
            \remolino, 0.5, \vel, 0.2, \fase, v]);
    };
    // la segunda voz, en terceras
    if (v >= 10) {
        cantar.(c, \bk_analogico, 0, 1, 0.09, corte * 0.8, [\res, 1, \envf, 1, \decay, 0.5, \ancho, 0.45, \pan, -0.3]);
    };
    // en lo alto, también una octava arriba
    if (v >= 15) {
        cantar.(c, \bk_analogico, 12, 0, 0.07, 6000, [\res, 0.8, \envf, 1, \decay, 0.3, \pan, 0.3]);
    };
};


// ═══ STABS ═════════════════════════════════════════════════════════════
// Desde la vuelta 8: el acorde en 3-3-2, corto y con mucha sala.
fin.do { |c|
    if (desde.(c, 8)) {
        [0, 1.5, 3].do { |q|
            cual.(c)[0][1..4].do { |n, i|
                nota.((c * 4) + q, \bk_stab_duro, [\freq, (n + sube.(c)).midicps,
                    \amp, 0.15 * crece.(c), \dur, 0.1,
                    \corte, interp.(c, [[64, 1200], [151, 3000], [167, 4500]]), \pan, (i - 1.5) * 0.35,
                    \rev, 0.35, \dly, 0.2]);
            };
        };
    };
};


// ═══ ALGO SUBE, Y TODO UN TONO ARRIBA ══════════════════════════════════
nota.(144 * 4, \bk_tension, [\freq, 65.midicps, \hasta, 2, \amp, 0.12, \ataque, 2, \dur, (8 * 4 * spb) - 2, \rel, 0.05,
    \corte, 500, \abre, 12, \drive, 2, \trem, 2 / spb, \tremHasta, 8 / spb, \rev, 0.2, \dly, 0.1]);
texto.(144 * 4, "  Ya ves la luz.");
texto.(152 * 4, "  Un tono más arriba.");


// ═══ FUERA ═════════════════════════════════════════════════════════════
// En el 168 se corta todo en seco: viento, pájaros y el último acorde,
// en Fa mayor.
texto.(fin * 4, "  Fuera.");
nota.(fin * 4, \bk_granos, [\buf, \viento, \amp, 0.2, \dur, 8 * 4 * spb, \desde, 0, \hasta, 1,
    \velocidad, 0.75, \tam, 0.25, \densidad, 14, \dispersion, 0.05, \rev, 0.3]);
[53, 57, 60, 64, 67].do { |n, i|
    nota.((fin * 4) + 2, \bk_pad_calido, [\freq, n.midicps, \amp, 0.09, \ataque, 3, \dur, 5, \rel, 7, \corte, 2200,
        \pan, (i - 2) * 0.25, \rev, 0.5]);
};
[[fin, \pajaros1, 0.25], [fin + 2, \pajaros2, 0.22], [fin + 4, \pajaros1, 0.2], [fin + 6, \pajaros2, 0.25]].do { |p|
    muestra.((p[0] * 4) + 1, p[1], [\amp, p[2] * 1.6, \dur, 4, \rel, 0.5, \rev, 0.25, \pan, rrand(-0.5, 0.5)]);
};
texto.((fin + 2) * 4, "  Fuera amanece.");
[
    [fin + 5, "\n  CARTUCHO VIVO · DOBLE O NADA · SIN SALIDA · ARRANQUE EN FRÍO · TEMBLOR · LA SALIDA"],
    [fin + 7, "  FIN DEL SET."]
].do { |c| texto.(c[0] * 4, c[1]) };


// ═══ A SONAR ═══════════════════════════════════════════════════════════

// Si se toca como sesión, tras unos segundos de silencio suena la pista oculta.
h[\encadenar].(((fin + 8) * 4) + 24);

bk[\sonar].((
    nombre: "LA SALIDA", modo: modo, tempo: tempo, salida: salida, volumen: volumen,
    archivo: archivo, compases: fin + 8, cola: 10, bombeo: 0.65, muestras: muestras, ev: h[\ev]
));
)
