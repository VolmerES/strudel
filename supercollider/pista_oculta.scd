// ═══════════════════════════════════════════════════════════════════════
//  PISTA OCULTA
//  Techno peak time · Sol menor · 126 BPM · unos 5 minutos y 40
//  La pista escondida del set: suena después de La salida, tras el
//  silencio del final, como las de los discos.
//
//  A lo Hidden T de Enrico Sangiuliano (Drumcode, 2018): un riff grave y
//  saturado, con el filtro resonante abriéndose y un flanger que lo hace
//  dar vueltas; kit 909, bajo rodante y rumble. Sin ruptura larga: la
//  tensión es una sola nota que sube dos octavas durante 32 compases
//  sin que pare el bombo, y revienta en cuatro compases sin bombo.
//
//  La T es de tema. Bajo tus pies el búnker sigue en marcha, y vuelves a
//  bajar. El riff empieza con las tres primeras notas del tema de
//  Cartucho vivo (Re–Si bemol–Sol, en 3-3-2), y cuando todo se para, el
//  bombo toca el ritmo del tema. Al final, abajo, alguien carga la
//  escopeta para la partida siguiente.
//
//  Empieza en frío, con el riff solo, y el bajo no entra hasta el
//  compás 40 (y es lo primero que se va).
//
//  CÓMO SE TOCA
//    Ctrl+A y Ctrl+Enter. Tiene que estar en la misma carpeta que
//    bunker.scd, y usa los samples de SuperDirt y las voces de voces/.
//    Para parar, ~parar.() o Ctrl + .  En sesion.scd suena al final.
// ═══════════════════════════════════════════════════════════════════════

(
// ─── Ajustes ───────────────────────────────────────────────────────────
var modo    = \tocar;   // \tocar = suena en directo · \exportar = genera un WAV
var tempo   = 126;      // BPM
var semilla = nil;      // nil = cada vez un poco distinto · un número = siempre igual
var salida  = 0;        // primer canal de salida (0 = altavoces)
var volumen = 1.0;      // volumen general, de 0 a 1

// ─── Internas ──────────────────────────────────────────────────────────
var dir, bk, h, spb, archivo, nota, texto, activo, interp, minseg;
var dirt, muestras, muestra, ordenador, swing;
var riffA, riffB, acordes, riff, tresillo, stab;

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
archivo = dir +/+ "pista_oculta.wav";
if (semilla.notNil) { thisThread.randSeed = semilla };


// ═══ MUESTRAS ══════════════════════════════════════════════════════════
// El kit es una 909: bombo, hats abiertos (cortados hacen de cerrados),
// palmas, ride, crash y rimshot.

dirt = Platform.userAppSupportDir +/+ "downloaded-quarks" +/+ "Dirt-Samples";
muestras = (
    bombo909: dirt +/+ "909/BT0A0A7.WAV",
    hat: dirt +/+ "ho/HHOD0.wav",
    hatA: dirt +/+ "ho/HHOD4.wav",
    palmas: dirt +/+ "cp/HANDCLP0.wav",
    ride: dirt +/+ "cr/RIDED2.wav",
    crash: dirt +/+ "cc/CSHD4.wav",
    rim: dirt +/+ "rm/RIM0.wav",
    maracas: dirt +/+ "808/MA.WAV",
    vRepitiendo: dir +/+ "voces/repitiendo_ronda_uno.wav"
);
muestra = { |beat, nombre, args| nota.(beat, \bk_muestra, [\buf, nombre] ++ (args ? [])) };
// la voz del ordenador, como en Arranque en frío
ordenador = [\inicio, 0.08, \tono, 0.88, \triturar, 0.25, \srate, 11025, \graves, 150, \drive, 4.5, \rev, 0.15, \dly, 0.12];
// las semicorcheas pares van un pelo tarde: el swing de la percusión
swing = { |p| if (p.odd) { 0.035 } { 0 } };


// ═══ EL RIFF ═══════════════════════════════════════════════════════════
// Un compás de semicorcheas: [semicorchea, semicorcheas, nota, liga].
// Empieza con Re–Si bemol–Sol en 3-3-2, las tres primeras notas del tema.
// Va A A A B.
riffA = [[0, 2, 50, 0], [3, 2, 46, 0], [6, 2, 43, 0], [8, 1, 43, 0], [10, 1, 55, 0], [11, 2, 53, 1], [14, 1, 50, 0], [15, 1, 46, 0]];
riffB = [[0, 2, 50, 0], [3, 2, 46, 0], [6, 2, 43, 0], [8, 1, 43, 0], [10, 2, 58, 0], [12, 1, 55, 0], [13, 2, 53, 1], [15, 1, 48, 0]];

riff = { |c, corte, amp = 0.3, octava = 0, remolino = 0.35, drive = 3|
    var frase = if ((c % 4) == 3) { riffB } { riffA };
    frase.do { |r, i|
        var b = (c * 4) + (r[0] * 0.25);
        var previa = frase.wrapAt(i - 1);
        nota.(b, \bk_rasgo, [
            \freq, (r[2] + octava).midicps, \desde, if (r[3] == 1) { (previa[2] + octava).midicps } { 0 },
            \amp, amp * (if (r[0] == 0) { 1.15 } { 1 }), \dur, r[1] * 0.25 * spb * 0.8,
            \corte, corte, \res, 2.4, \envf, if (r[0] == 0) { 5 } { 3 }, \decay, 0.16, \drive, drive,
            \remolino, remolino, \vel, 0.13, \fase, (b * spb * 0.13 * 2pi) % 2pi,
            \rev, 0.12, \dly, 0.1
        ]);
    };
};


// ═══ ESTRUCTURA ════════════════════════════════════════════════════════
//   0–3     en frío: el riff solo, sordo, como a través del suelo
//   4–35    entra el bombo y la 909 se va montando; sin bajo
//  36–39    el ritmo del tema: el bombo toca 3-3-2 y se va todo lo demás
//  40–71    el bajo rodante, por fin; ride y percusión
//  72–103   la tensión: una nota sube dos octavas en 32 compases
// 104–107   revienta: sin bombo, el riff abierto del todo y un acorde
// 108–155   arriba: stabs en 3-3-2, el riff dando vueltas
// 156–175   se van yendo: primero el bajo; el bombo vuelve al 3-3-2
// 176–179   la partida siguiente

texto.(0, "\n[0:00]  PISTA OCULTA");
texto.(0, "  Bajo tus pies, algo sigue sonando.");
texto.(4 * 4, "  El búnker sigue en marcha. Vuelves a bajar.");
texto.(36 * 4, "  Re, Si bemol, Sol... ¿de qué te suena?");
texto.(72 * 4, "  Algo sube.");
texto.(176 * 4, "  Abajo, alguien carga la escopeta.");


// ═══ EL RIFF, DE PRINCIPIO A FIN ═══════════════════════════════════════

180.do { |c|
    var corte = interp.(c, [[0, 180], [3, 450], [4, 500], [35, 900], [40, 700], [71, 1300],
        [103, 2600], [104, 5000], [107, 5000], [108, 1600], [155, 3200], [171, 900], [179, 150]]);
    var remolino = interp.(c, [[0, 0.15], [71, 0.3], [103, 0.6], [108, 0.4], [155, 0.75], [179, 0.2]]);
    var amp = case
        { c < 4 } { c.linlin(0, 3, 0.2, 0.28) }
        { c >= 176 } { c.linlin(176, 179, 0.28, 0.1) }
        { activo.(c, [[104, 107]]) } { 0.32 }
        { true } { 0.3 };
    // en los dos últimos compases de la tensión, el riff sube una octava
    riff.(c, corte, amp, if (activo.(c, [[102, 103]])) { 12 } { 0 }, remolino,
        if (activo.(c, [[104, 107]])) { 4.5 } { 3 });
    // y en lo alto, una octava arriba también, fino
    if (activo.(c, [[132, 147]])) { riff.(c, 4000, 0.1, 12, 0.6, 2) };
};
// En el compás 104, el riff con toda la sala, y un acorde enorme del mismo
// sinte, dando vueltas, que se corta en seco cuando vuelve el bombo.
[43, 55, 58, 62, 65].do { |n, i|
    nota.(104 * 4, \bk_rasgo, [\freq, n.midicps, \amp, 0.09, \dur, (4 * 4 * spb) - 0.05, \corte, 2500, \res, 1.2, \envf, 1,
        \decay, 2, \drive, 2.5, \remolino, 0.8, \vel, 0.5, \fase, i, \pan, (i - 2) * 0.3, \rev, 0.4, \dly, 0.15]);
};
(104..107).do { |c| muestra.(c * 4, \crash, [\amp, if (c == 104) { 0.5 } { 0.15 }, \dur, 1.5, \rel, 0.4, \rev, 0.4]) };


// ═══ BATERÍA ═══════════════════════════════════════════════════════════

// El bombo, en Sol: a negras, salvo en los compases del tema (3-3-2) y en
// el último tiempo de cada frase de 16, que se calla.
tresillo = [[36, 39], [172, 175]];
180.do { |c|
    var tiempos = case
        { activo.(c, tresillo) } { [0, 1.5, 3] }
        { activo.(c, [[4, 35], [40, 103], [108, 171]]) } { if ((c % 16) == 15) { [0, 1, 2] } { [0, 1, 2, 3] } }
        { true } { [] };
    tiempos.do { |q|
        var b = (c * 4) + q;
        var amp = if (c < 8) { c.linlin(4, 7, 0.55, 0.76) } { 0.76 };
        nota.(b, \bk_bombo, [\freq, 49, \amp, amp, \drive, 1.8, \decay, 0.45, \clic, 0.45]);
        muestra.(b, \bombo909, [\amp, 0.27, \dur, 0.05, \rel, 0.02, \graves, 200]);
        if (activo.(c, tresillo).not) {
            nota.(b + 0.125, \bk_rumble, [\freq, 49, \amp, 0.24, \dur, spb * 0.75, \rev, 0.08]);
        };
    };
};

180.do { |c|
    var b0 = c * 4;
    // hats cortos en semicorcheas, con swing y acentos que cambian cada compás
    if (activo.(c, [[8, 35], [40, 103], [108, 167]])) {
        var acentos = [[0.27, 0.12, 0.36, 0.15], [0.27, 0.15, 0.36, 0.18], [0.3, 0.12, 0.39, 0.21], [0.24, 0.18, 0.36, 0.15]][c % 4];
        16.do { |p|
            if (((p % 4) != 2) or: { activo.(c, [[8, 15]]) }) {
                muestra.(b0 + (p * 0.25) + swing.(p), \hat, [\amp, acentos[p % 4] * rrand(0.8, 1.1),
                    \dur, 0.035, \rel, 0.015, \pan, -0.2, \graves, 600]);
            };
        };
    };
    // hat abierto a contratiempo
    if (activo.(c, [[16, 35], [40, 103], [108, 163]])) {
        4.do { |q| muestra.(b0 + q + 0.5, \hatA, [\amp, 0.3, \dur, 0.3, \rel, 0.05, \pan, 0.15, \graves, 400]) };
    };
    // palmas 909 en el 2 y el 4, con un fantasma de vez en cuando
    if (activo.(c, [[20, 35], [44, 103], [108, 159]])) {
        [1, 3].do { |q| muestra.(b0 + q, \palmas, [\amp, 1.4, \rev, 0.18]) };
        if ((c % 4) == 3) { muestra.(b0 + 3.75, \palmas, [\amp, 0.5, \rev, 0.3, \pan, 0.3]) };
    };
    // maracas con swing
    if (activo.(c, [[28, 35], [48, 103], [108, 163]])) {
        16.do { |p| if (p.odd) { muestra.(b0 + (p * 0.25) + swing.(p), \maracas, [\amp, 0.1 * rrand(0.8, 1.2), \pan, 0.35]) } };
    };
    // ride a corcheas
    if (activo.(c, [[56, 103], [116, 155]])) {
        8.do { |i| muestra.(b0 + (i * 0.5), \ride, [\amp, if (i.odd) { 0.2 } { 0.12 }, \dur, 0.6, \rel, 0.1, \pan, 0.3]) };
    };
    // rimshot en 3-3-2, con eco
    if (activo.(c, [[60, 103], [124, 155]])) {
        [0, 3, 6, 10, 13].do { |p| muestra.(b0 + (p * 0.25) + 0.5, \rim, [\amp, 0.22, \pan, -0.35, \dly, 0.3]) };
    };
};
[[4, 0.5], [40, 0.4], [108, 0.6], [132, 0.35]].do { |p|
    muestra.(p[0] * 4, \crash, [\amp, p[1], \dur, 1.5, \rel, 0.4, \rev, 0.25]);
};


// ═══ BAJO RODANTE ══════════════════════════════════════════════════════
// Tres semicorcheas por tiempo, saltándose la del bombo. Entra tarde y es
// lo primero que se va.
180.do { |c|
    var corte = interp.(c, [[40, 300], [71, 900], [103, 1400], [108, 1100], [155, 1700]]);
    if (activo.(c, [[40, 103], [108, 155]])) {
        16.do { |p|
            var pos = p % 4;
            var n = 31;
            if ((pos != 0) and: { ((c % 16) != 15) or: { p < 12 } }) {
                if (((c % 8) == 7) and: { p >= 13 }) { n = [34, 36, 38][p - 13] };
                nota.((c * 4) + (p * 0.25), \bk_bajo, [
                    \freq, n.midicps, \amp, [0, 0.3, 0.4, 0.32][pos], \dur, [0, 0.06, 0.09, 0.05][pos],
                    \corte, corte * [1, 0.9, 1.15, 0.95][pos], \drive, 2.2
                ]);
            };
        };
    };
};


// ═══ LA TENSIÓN ════════════════════════════════════════════════════════
// Una sola nota, de Sol3 a Sol5, durante 32 compases. El trémolo va de
// semicorcheas a fusas.
nota.(72 * 4, \bk_tension, [\freq, 55.midicps, \hasta, 4, \amp, 0.19, \ataque, 6, \dur, (32 * 4 * spb) - 6, \rel, 0.05,
    \corte, 400, \abre, 18, \drive, 2.5, \trem, 4 / spb, \tremHasta, 8 / spb, \rev, 0.15, \dly, 0.1]);


// ═══ STABS ═════════════════════════════════════════════════════════════
// Acordes cortos en 3-3-2: Solm9 · Mib7M · Dom9 · Fa, dos compases cada uno.
acordes = [[55, 58, 62, 65, 69], [51, 55, 58, 62], [48, 51, 55, 58, 62], [53, 57, 60, 67]];
stab = { |b, acorde, amp = 0.05, corte = 2200, rev = 0.3|
    acorde.do { |n, i|
        nota.(b, \bk_stab_duro, [\freq, n.midicps, \amp, amp, \dur, 0.12, \corte, corte, \pan, (i - 2) * 0.2,
            \rev, rev, \dly, 0.2]);
    };
};
// en el compás 104, un solo acorde con toda la sala
stab.(104 * 4, acordes[0], 0.3, 3000, 0.7);
180.do { |c|
    if (activo.(c, [[108, 155]])) {
        var acorde = acordes[((c - 108) div: 2) % 4];
        var corte = interp.(c, [[108, 1400], [131, 2600], [155, 3500]]);
        [0, 1.5, 3].do { |q| stab.((c * 4) + q, acorde, 0.18, corte) };
    };
};


// ═══ LA PARTIDA SIGUIENTE ══════════════════════════════════════════════

nota.((177 * 4) + 2, \bk_corredera, [\amp, 0.3, \tono, 1.05, \pan, -0.1, \rev, 0.2]);
nota.((177 * 4) + 3, \bk_corredera, [\amp, 0.36, \tono, 0.85, \pan, 0.1, \rev, 0.2]);
muestra.(178 * 4, \vRepitiendo, [\amp, 1.4, \dur, 2.5] ++ ordenador);
texto.(178 * 4, "  «Repitiendo la ronda uno.»");
nota.((179 * 4) + 3, \bk_clic, [\amp, 0.3]);
texto.((179 * 4) + 3, "  Clic.");


// ═══ A SONAR ═══════════════════════════════════════════════════════════

bk[\sonar].((
    nombre: "PISTA OCULTA", modo: modo, tempo: tempo, salida: salida, volumen: volumen,
    archivo: archivo, compases: 180, cola: 5, bombeo: 0.7, muestras: muestras, ev: h[\ev]
));
)
