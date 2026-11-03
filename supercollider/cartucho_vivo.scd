// ═══════════════════════════════════════════════════════════════════════
//  CARTUCHO VIVO
//  Techno en Fa frigio · 130 BPM · unos 6 minutos
//  Primera partida del búnker. La segunda es doble_o_nada.scd.
//
//  Producción a lo Enrico Sangiuliano: arpegio hipnótico que se va
//  abriendo, bajo rodante, ruptura épica con build y drop. Todo metido
//  en el búnker de Buckshot Roulette: escopeta, cartuchos vivos y de
//  fogueo, monitor cardíaco, desfibrilador, metal oxidado y distorsión.
//
//  La ruleta va en serio: cada 8 compases se monta la escopeta y sale un
//  cartucho del cargador. Si es vivo, suena el disparo; si es de fogueo,
//  un clic. El cargador se baraja en cada partida, así que no suena igual
//  dos veces. La ventana de post va narrando la partida.
//
//  CÓMO SE TOCA
//    1. Abre este archivo en SuperCollider. Tiene que estar en la misma
//       carpeta que bunker.scd, que es donde viven los instrumentos.
//    2. Ctrl+A para seleccionarlo todo y Ctrl+Enter para tocarlo. Si el
//       servidor no está arrancado, lo arranca él.
//    3. Para parar con fundido, escribe  ~parar.()  en una línea y pulsa
//       Shift+Enter. Para cortar en seco, Ctrl + .
//
//  Para oír las dos partidas seguidas, abre sesion.scd.
//
//  Para sacar un WAV en vez de tocarlo, cambia  modo  a  \exportar .
//  Se renderiza sin tiempo real (tarda menos que escucharlo) y queda al
//  lado de este archivo.
// ═══════════════════════════════════════════════════════════════════════

(
// ─── Ajustes ───────────────────────────────────────────────────────────
var modo    = \tocar;   // \tocar = suena en directo · \exportar = genera un WAV
var tempo   = 130;      // BPM
var semilla = nil;      // nil = partida nueva cada vez · un número = siempre la misma
var salida  = 0;        // primer canal de salida (0 = altavoces)
var volumen = 0.9;      // volumen general, de 0 a 1

// ─── Internas ──────────────────────────────────────────────────────────
var dir, bk, h, spb, archivo;
var nota, texto, llamada, activo, interp, minseg;
var patronMetal, patronToms, ciclos, arpSecciones, corteArp;
var melodia, acordes, latidos, cargador, ronda, cargar, ruleta, redoble;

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
llamada = h[\llamada];
activo = h[\activo];
interp = h[\interp];
minseg = h[\minseg];
archivo = dir +/+ "cartucho_vivo.wav";
if (semilla.notNil) { thisThread.randSeed = semilla };


// ═══ ESTRUCTURA ════════════════════════════════════════════════════════
//   0–15    intro: el búnker, el dealer carga, entra el bombo
//  16–47    groove I: bajo rodante, palmas, llega el arpegio
//  48–79    groove II: ride, toms, el filtro se abre
//  80–110   ruptura: pads, corazón, melodía y build con desfibrilador
//  111      el dealer apunta (silencio)
// 112–143   drop
// 144–159   clímax industrial
// 160–167   pausa con build
// 168–175   drop final
// 176–191   outro y línea plana

[
    [0,   "INTRO · el búnker"],
    [8,   "INTRO · entra el bombo"],
    [16,  "GROOVE I · bajo rodante"],
    [32,  "GROOVE I · llega el arpegio"],
    [48,  "GROOVE II · se abre el filtro"],
    [80,  "RUPTURA · el corazón"],
    [96,  "RUPTURA · vuelve el arpegio"],
    [104, "BUILD · el desfibrilador carga"],
    [111, "...el dealer te apunta"],
    [112, "DROP"],
    [128, "DROP II"],
    [144, "CLÍMAX · metal oxidado"],
    [160, "PAUSA · respira"],
    [168, "DROP FINAL"],
    [176, "OUTRO"],
    [190, "FIN DE LA PARTIDA"]
].do { |sec| texto.(sec[0] * 4, "\n[%]  %".format(minseg.(sec[0] * 4), sec[1])) };


// ─── Bombo ─────────────────────────────────────────────────────────────
192.do { |c|
    var drive = case
        { c < 16 } { 1.4 }
        { c < 48 } { 1.6 }
        { c < 80 } { 1.8 }
        { c < 144 } { 2.2 }
        { c < 176 } { 3.0 }
        { true } { 1.6 };
    if (activo.(c, [[8, 79], [112, 159], [168, 187]])) {
        4.do { |q|
            // al final de cada frase de 16 compases el último tiempo es de la escopeta
            if (((c % 16) != 15) or: { q != 3 }) {
                nota.((c * 4) + q, \bk_bombo, [\amp, 0.75, \drive, drive]);
            };
        };
    };
};

// ─── Rumble ────────────────────────────────────────────────────────────
192.do { |c|
    if (activo.(c, [[8, 15], [184, 187]])) {
        4.do { |q|
            if (((c % 16) != 15) or: { q != 3 }) {
                nota.((c * 4) + q + 0.125, \bk_rumble, [\amp, 0.32, \rev, 0.1]);
            };
        };
    };
};

// ─── Bajo rodante ──────────────────────────────────────────────────────
// Tres semicorcheas por tiempo, saltándose la del bombo. Pedal de Fa con
// la segunda menor (Solb) al final de cada frase, que es lo que da miedo.
192.do { |c|
    if (activo.(c, [[16, 79], [112, 159], [168, 183]])) {
        var corte = interp.(c, [[16, 220], [32, 600], [48, 800], [79, 1300], [112, 1100],
            [143, 1500], [159, 2200], [168, 1400], [183, 380]]);
        var drive = if ((c >= 144) and: { c < 176 }) { 3 } { 2 };
        16.do { |p|
            var pos = p % 4;
            var n = 29;
            if (pos != 0) {
                if (((c % 4) == 3) and: { p >= 13 }) { n = [30, 32, 41][p - 13] };
                if ((c >= 112) and: { (p == 6) and: { c.odd } }) { n = 41 };
                nota.((c * 4) + (p * 0.25), \bk_bajo, [
                    \freq, n.midicps,
                    \amp, [0, 0.3, 0.4, 0.32][pos],
                    \dur, [0, 0.06, 0.09, 0.05][pos],
                    \corte, corte * [1, 0.9, 1.15, 0.95][pos],
                    \drive, drive
                ]);
            };
        };
    };
};

// ─── Hi-hats ───────────────────────────────────────────────────────────
192.do { |c|
    var cerrados = activo.(c, [[16, 79], [112, 159], [168, 187]]);
    var abiertos = activo.(c, [[12, 79], [112, 159], [168, 189]]);
    16.do { |p|
        var b = (c * 4) + (p * 0.25);
        if (abiertos and: { (p % 4) == 2 }) {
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
192.do { |c|
    if (activo.(c, [[24, 79], [112, 159], [168, 183]])) {
        [4, 12].do { |p| nota.((c * 4) + (p * 0.25), \bk_palmas, [\amp, 0.3, \rev, 0.18]) };
        if ((c >= 144) and: { (c < 160) and: { c.odd } }) {
            nota.((c * 4) + 3.75, \bk_palmas, [\amp, 0.1, \rev, 0.3, \pan, 0.3]);
        };
    };
};

// ─── Ride ──────────────────────────────────────────────────────────────
192.do { |c|
    if (activo.(c, [[48, 79], [112, 159], [168, 175]])) {
        8.do { |i|
            var amp = if (i.odd) { 0.05 } { 0.03 };
            nota.((c * 4) + (i * 0.5), \bk_ride, [\amp, amp, \rev, 0.1, \pan, 0.3]);
        };
    };
};

// ─── Toms (3-3-2 repartido en dos compases) ────────────────────────────
patronToms = [[2, 160], [7, 125], [10, 100], [18, 160], [23, 140], [26, 110], [29, 95]];
[[56, 79], [128, 159], [168, 175]].do { |r|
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
// Cada tramo saca su propio patrón de dos compases al azar y lo repite:
// hipnótico dentro de la partida, distinto en cada partida.
patronMetal = { |densidad, sucio|
    Array.fill(32, { |i|
        if (((i % 4) != 0) and: { densidad.coin }) {
            [[310, 420, 560, 760, 990].choose, rrand(0.06, 0.12), sucio]
        } { nil }
    })
};
[
    [16, 47, patronMetal.(0.12, 0.0)],
    [48, 79, patronMetal.(0.2, 0.25)],
    [112, 143, patronMetal.(0.22, 0.3)],
    [144, 175, patronMetal.(0.35, 0.7)],
    [176, 187, patronMetal.(0.12, 0.3)]
].do { |tramo|
    (tramo[0]..tramo[1]).do { |c|
        if ((c < 160) or: { c > 167 }) {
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
};

// Golpes de metal sueltos y graves, con mucha reverb, para el ambiente.
[[0, 7], [80, 95], [160, 163]].do { |r|
    (r[0]..r[1]).do { |c|
        rrand(1, 2).do {
            nota.((c * 4) + (rrand(0, 15) * 0.25), \bk_metal, [
                \freq, rrand(110, 260), \amp, 0.05, \decay, 1.4, \sucio, 0.15,
                \pan, rrand(-0.7, 0.7), \rev, 0.5
            ]);
        };
    };
};

// ─── Arpegio ───────────────────────────────────────────────────────────
// Ciclos de 6, 5 y 7 notas sobre semicorcheas: como no encajan con los 16
// pasos del compás, la frase se desplaza sola. Acentos en 3-3-3-3-2-2.
// Grados sobre Fa3: 0 Fa · 3 Lab · 6 Si (tritono) · 7 Do · 12 Fa · 13 Solb · 15 Lab
ciclos = (
    a: [0, 12, 7, 13, 12, 3],
    b: [0, 12, 15, 13, 7],
    c: [0, 12, 6, 13, 15, 12, 7]
);
arpSecciones = [[32, 63, \a], [64, 79, \b], [96, 110, \a], [112, 127, \a], [128, 143, \b], [144, 183, \c]];
// Los pares casi repetidos (111 y 111.01...) marcan un salto brusco: el filtro
// llega arriba justo antes del drop y cae de golpe al entrar.
corteArp = [[32, 220], [47, 700], [63, 1500], [79, 2600], [96, 300], [104, 1100],
    [111, 7000], [111.01, 3000], [127, 4200], [143, 2400], [160, 4500], [160.01, 1100],
    [168, 7000], [168.01, 3500], [175, 2600], [183, 350]];

arpSecciones.do { |sec|
    var ciclo = ciclos[sec[2]];
    (sec[0]..sec[1]).do { |c|
        var amp = case
            { c < 80 } { 0.09 }
            { c < 112 } { (c - 96).linlin(0, 14, 0.04, 0.1) }
            { true } { 0.1 };
        16.do { |p|
            var k = ((c - sec[0]) * 16) + p;
            var acento = [0, 3, 6, 9, 12, 14].includes(p);
            var x = c + (p / 16);
            var corte = interp.(x, corteArp) * (1 + ((x / 4 * 2pi).sin * 0.2));
            var fuerza = if (acento) { 1 } { 0.6 };
            nota.((c * 4) + (p * 0.25), \bk_arp, [
                \freq, (53 + ciclo[k % ciclo.size]).midicps,
                \amp, amp * fuerza,
                \dur, if (acento) { 0.13 } { 0.07 },
                \corte, corte,
                \envf, if (acento) { 2.6 } { 1.5 },
                \pan, (k * 0.37).sin * 0.35,
                \rev, 0.12, \dly, 0.22
            ]);
        };
    };
};

// ─── Pads: Fam · Reb · Mibm · Solb (todo dentro de Fa frigio) ──────────
acordes = bk[\acordes];
[[80, 110, 0.045], [112, 127, 0.03], [160, 175, 0.04]].do { |t|
    t[0].forBy(t[1], 2) { |c|
        var largo = min(2, t[1] - c + 1);
        var acorde = acordes[((c - t[0]) div: 2) % 4];
        var ataque = if (c == t[0]) { 2.0 } { 0.3 };
        var rel = if ((c + largo) > t[1]) { 0.4 } { 2.0 };
        if (t[0] >= 112) { acorde = acorde.drop(1) };   // en el drop, sin la nota grave
        acorde.do { |n|
            nota.(c * 4, \bk_pad, [
                \freq, n.midicps, \amp, t[2],
                \dur, (largo * 4 * spb) - ataque, \ataque, ataque, \rel, rel,
                \corte, 1400, \rev, 0.45, \dly, 0.05
            ]);
        };
    };
};

// ─── Melodía (8 compases, frases en 3-3-2) ─────────────────────────────
// [corchea de inicio, duración en corcheas, nota MIDI]
melodia = bk[\tema];
// [compás de inicio, amp, corte, ataque]
[[88, 0.06, 1800, 0.08], [96, 0.075, 3200, 0.03], [112, 0.085, 5000, 0.01],
 [120, 0.085, 5500, 0.01], [168, 0.09, 5500, 0.01]].do { |pasada|
    melodia.do { |m|
        nota.((pasada[0] * 4) + (m[0] * 0.5), \bk_lead, [
            \freq, m[2].midicps, \amp, pasada[1], \corte, pasada[2], \ataque, pasada[3],
            \dur, m[1] * 0.5 * spb * 0.85, \rev, 0.3, \dly, 0.2
        ]);
    };
};

// ─── Dron ──────────────────────────────────────────────────────────────
// [compás, compases, ataque, release, amp, corte]
[[0, 16, 5, 4, 0.16, 280], [80, 31.75, 4, 0.3, 0.14, 350], [160, 8, 2, 0.5, 0.12, 400],
 [184, 8, 4, 6, 0.15, 300]].do { |d|
    nota.(d[0] * 4, \bk_dron, [
        \freq, 29.midicps, \amp, d[4], \corte, d[5],
        \ataque, d[2], \rel, d[3], \dur, (d[1] * 4 * spb) - d[2],
        \rev, 0.3
    ]);
};

// ─── Corazón y monitor ─────────────────────────────────────────────────
// Un latido (lub-dub) cada  cada  tiempos, con su pitido en el monitor.
latidos = { |desde, hasta, cada, ampL, ampB|
    var b = desde * 4;
    while { b < ((hasta + 1) * 4) } {
        if (ampL > 0) {
            nota.(b, \bk_latido, [\amp, ampL, \freq, 50]);
            nota.(b + 0.5, \bk_latido, [\amp, ampL * 0.6, \freq, 58]);
        };
        if (ampB > 0) { nota.(b, \bk_pitido, [\amp, ampB, \rev, 0.15]) };
        b = b + cada;
    };
};
latidos.(0, 7, 2, 0.45, 0.05);       // en reposo
latidos.(8, 15, 2, 0, 0.03);
latidos.(80, 95, 2, 0.45, 0.05);
latidos.(96, 107, 1, 0.4, 0.045);    // se acelera antes del build
latidos.(160, 167, 1, 0.4, 0.04);
latidos.(184, 187, 2, 0, 0.04);
latidos.(188, 189, 2, 0.4, 0.05);
nota.((111 * 4) + 2.5, \bk_latido, [\amp, 0.45, \freq, 50]);   // un latido en el silencio
nota.((111 * 4) + 3, \bk_latido, [\amp, 0.27, \freq, 58]);
nota.(190 * 4, \bk_latido, [\amp, 0.35, \freq, 50]);           // el último...
nota.(190 * 4, \bk_pitido, [\amp, 0.05, \dur, 6, \rel, 3, \rev, 0.2]);   // ...y línea plana

// ─── Builds ────────────────────────────────────────────────────────────
// Redoble de caja: [compases, subdivisión en negras] por tramo.
redoble = { |desde, tramos|
    var b = desde * 4;
    var inicio = b;
    var largo = tramos.sum { |t| t[0] } * 4;
    tramos.do { |t|
        var fin = b + (t[0] * 4);
        while { b < fin } {
            var prog = (b - inicio) / largo;
            nota.(b, \bk_caja, [
                \amp, prog.linexp(0, 1, 0.05, 0.3), \tono, prog.linlin(0, 1, 170, 330),
                \rev, prog * 0.4
            ]);
            b = b + t[1];
        };
    };
};
redoble.(104, [[2, 1], [2, 0.5], [2, 0.25], [1, 0.125]]);
redoble.(164, [[1, 0.5], [2, 0.25], [1, 0.125]]);

nota.(44 * 4, \bk_subida, [\amp, 0.1, \dur, 16 * spb, \desde, 400, \hasta, 6000, \rev, 0.2]);
nota.(104 * 4, \bk_subida, [\amp, 0.22, \dur, 28 * spb, \desde, 250, \hasta, 11000, \rev, 0.3]);
nota.(164 * 4, \bk_subida, [\amp, 0.2, \dur, 16 * spb, \desde, 300, \hasta, 11000, \rev, 0.3]);
nota.(107 * 4, \bk_carga, [\amp, 0.05, \dur, 16 * spb, \rev, 0.2]);
nota.(165 * 4, \bk_carga, [\amp, 0.05, \dur, 12 * spb, \rev, 0.2]);

// ─── La ruleta ─────────────────────────────────────────────────────────
// Como en el juego: cada ronda se cargan entre 2 y 6 cartuchos, con al
// menos uno vivo y uno de fogueo, y se barajan. Cuando se vacía, recarga.
cargador = List.new;
ronda = 0;
cargar = { |beat, espaciado|
    var cuantos = rrand(2, 6);
    var vivos = rrand(1, cuantos - 1);
    ronda = ronda + 1;
    cargador = ((\vivo ! vivos) ++ (\fogueo ! (cuantos - vivos))).scramble.asList;
    texto.(beat, "RONDA %: % viv% y % de fogueo. El dealer carga...".format(ronda, vivos, if (vivos == 1) { "o" } { "os" }, cuantos - vivos));
    cuantos.do { |k|
        nota.(beat + (k * espaciado), \bk_metal, [\freq, 1900, \amp, 0.06, \decay, 0.05, \pan, rrand(-0.4, 0.4)]);
    };
};

// Monta la escopeta en el compás c y dispara en el primer tiempo del
// siguiente. Con  forzado  el cartucho es vivo y no sale del cargador.
ruleta = { |c, forzado = false, montaje = 3.0|
    var b = c * 4;
    var potencia = if (forzado) { 1.6 } { 1 };   // la escopeta del drop suena más
    var bala;
    if (forzado.not and: { cargador.isEmpty }) { cargar.(b, 0.25) };
    nota.(b + montaje, \bk_corredera, [\amp, 0.32 * potencia, \tono, 1, \pan, -0.1]);
    nota.(b + montaje + 0.5, \bk_corredera, [\amp, 0.38 * potencia, \tono, 0.82, \pan, 0.1]);
    bala = if (forzado) { \vivo } { cargador.pop };
    b = (c + 1) * 4;
    if (bala == \vivo) {
        nota.(b, \bk_disparo, [\amp, if (forzado) { 0.85 } { 0.5 }, \rev, 0.35]);
        // el casquillo rebota en el suelo
        [0.75, 1.0, 1.125].do { |d, i|
            nota.(b + d, \bk_metal, [\freq, 2600, \amp, 0.05 / (i + 1), \decay, 0.08, \pan, 0.4]);
        };
        texto.(b, "  compás %: VIVO%".format(c + 2, if (forzado) { "  (el dealer no falla)" } { "" }));
    } {
        nota.(b, \bk_clic, [\amp, 0.3]);
        texto.(b, "  compás %: de fogueo".format(c + 2));
    };
};

cargar.(4 * 4, 1.0);   // en la intro el dealer carga despacio, un cartucho por tiempo
(7, 15 .. 183).do { |c|
    case
    { c == 111 } { ruleta.(c, true, 1.0) }     // monta pronto y deja un silencio
    { c == 167 } { ruleta.(c, true) }
    { activo.(c, [[80, 110]]) } { }           // en la ruptura no se juega
    { true } { ruleta.(c) };
};


// ═══ A SONAR ═══════════════════════════════════════════════════════════

// Si se toca como sesión (sesion.scd), en la línea plana arranca el
// siguiente tema, que empieza justo con esa misma nota.
h[\encadenar].((190 * 4) + 2);

bk[\sonar].((
    nombre: "CARTUCHO VIVO", modo: modo, tempo: tempo, salida: salida, volumen: volumen,
    archivo: archivo, compases: 192, cola: 12, ev: h[\ev]
));
)
