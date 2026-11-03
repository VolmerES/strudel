// ═══════════════════════════════════════════════════════════════════════
//  EN FASE
//  Techno melódico · Fa# menor · 132 BPM · unos 6 minutos
//  Va suelto: no es una partida del búnker, aunque toca con sus
//  instrumentos (bunker.scd).
//
//  Lo que gusta hoy en una pista grande: el arpegio en pluck del techno
//  melódico, bajo rodante, kit 909, una 303 en la parte oscura, un coro
//  de «aah» en la ruptura y un lead de siete sierras que canta la melodía
//  en el drop.
//
//  El truco es el arpegio. Durante 56 compases suena un solo acorde y el
//  arpegio da vueltas en ciclos de 3, 5, 7 y 6 notas sobre compases de 16
//  semicorcheas: como no encajan, cada vuelta cae en un sitio distinto y
//  el ritmo se desplaza solo. En la ruptura, por primera vez, se mueven
//  los acordes (Fa#m · Re · La · Mi), el arpegio encuentra sus 8 notas y
//  entra EN FASE con el compás, y aparece la melodía. En el drop la canta
//  el himno.
//
//  Luego la noche se pone oscura: vuelve el acorde solo, entra la 303 y
//  el arpegio se desfasa otra vez. Último drop, con todo. La melodía
//  acaba en Mi, y el Mi ya no vuelve a Fa# menor sino a Fa# MAYOR: amanece.
//
//  La melodía son ocho compases: la misma frase sobre Fa#m, sobre Re y
//  sobre La, cada vez más arriba, y sobre Mi llega a lo más alto y vuelve.
//
//  CÓMO SE TOCA
//    Ctrl+A y Ctrl+Enter. Tiene que estar en la misma carpeta que
//    bunker.scd, y usa los samples de SuperDirt (la 909).
//    Para parar, ~parar.() o Ctrl + .
// ═══════════════════════════════════════════════════════════════════════

(
// ─── Ajustes ───────────────────────────────────────────────────────────
var modo    = \tocar;   // \tocar = suena en directo · \exportar = genera un WAV
var tempo   = 132;      // BPM
var semilla = nil;      // nil = cada vez un poco distinto · un número = siempre igual
var salida  = 0;        // primer canal de salida (0 = altavoces)
var volumen = 0.9;      // volumen general, de 0 a 1

// ─── Internas ──────────────────────────────────────────────────────────
var dir, bk, h, spb, archivo, nota, texto, activo, interp, minseg;
var dirt, muestras, muestra, swing;
var acordes, mayor, progresion, gradoDe, acordeDe, silencio;
var ciclo, fases, corteArp, ampArp;
var melodia, melodiaMayor, cantar;
var acido, corteAcido;
var redoble, bloques, relleno, rellenos;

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
archivo = dir +/+ "en_fase.wav";
if (semilla.notNil) { thisThread.randSeed = semilla };


// ═══ MUESTRAS: una 909 ═════════════════════════════════════════════════

dirt = Platform.userAppSupportDir +/+ "downloaded-quarks" +/+ "Dirt-Samples";
muestras = (
    bombo909: dirt +/+ "909/BT0A0A7.WAV",
    hat: dirt +/+ "ho/HHOD0.wav",
    hatA: dirt +/+ "ho/HHOD4.wav",
    palmas: dirt +/+ "cp/HANDCLP0.wav",
    caja: dirt +/+ "sn/ST0T3S7.wav",
    ride: dirt +/+ "cr/RIDED2.wav",
    crash: dirt +/+ "cc/CSHD4.wav",
    rim: dirt +/+ "rm/RIM0.wav",
    tomA: dirt +/+ "ht/HT3D7.wav",
    tomM: dirt +/+ "mt/MT3D7.wav",
    tomB: dirt +/+ "lt/LT3D7.wav",
    maracas: dirt +/+ "808/MA.WAV"
);
muestra = { |beat, nombre, args| nota.(beat, \bk_muestra, [\buf, nombre] ++ (args ? [])) };
// las semicorcheas pares van un pelo tarde: el swing de la percusión
swing = { |p| if (p.odd) { 0.03 } { 0 } };


// ═══ ESTRUCTURA ════════════════════════════════════════════════════════
//   0–7     el bombo y el aire
//   8–15    llega el arpegio, en ciclos de 3: desfasado
//  16–31    groove I: bajo rodante en Fa#, palmas; ciclos de 5
//  32–47    groove II: ride, rim; ciclos de 7; la melodía asoma de lejos
//  48–55    el bajo se va y el arpegio sube solo; ciclos de 6
//  56–87    ruptura: sin bombo, los acordes se mueven y el arpegio entra en
//           fase (8). La melodía en el pluck, luego en el coro y luego en
//           el himno, que sube con el redoble. Silencio y un «oh».
//  88–119   drop: la melodía en el himno
// 120–151   la parte oscura: vuelve el acorde solo, entra la 303 y el
//           arpegio se desfasa (5, luego 7). Dos compases sin bombo.
// 152–183   drop final, con todo
// 184–199   amanece: Fa# mayor, y se va todo menos el arpegio

[
    [0,   "EN FASE · el bombo y el aire"],
    [8,   "el arpegio, de tres en tres: no encaja"],
    [16,  "GROOVE I · bajo rodante, de cinco en cinco"],
    [32,  "GROOVE II · de siete en siete"],
    [40,  "  algo asoma, muy lejos"],
    [48,  "el arpegio sube solo, de seis en seis"],
    [56,  "RUPTURA · por primera vez, el acorde cambia. Ocho notas: en fase"],
    [64,  "  la melodía"],
    [72,  "  la canta el coro"],
    [80,  "  y sube"],
    [88,  "DROP"],
    [120, "LA PARTE OSCURA · un solo acorde, una 303, y otra vez desfasado"],
    [136, "  la 303 se abre"],
    [150, "  ..."],
    [152, "DROP FINAL"],
    [184, "AMANECE · Fa# mayor"],
    [196, "  y solo queda el arpegio"]
].do { |sec| texto.(sec[0] * 4, "\n[%]  %".format(minseg.(sec[0] * 4), sec[1])) };


// ═══ ARMONÍA ═══════════════════════════════════════════════════════════
// Fa#m · Re · La · Mi, dos compases cada uno. El Mi primero va con la
// cuarta suspendida (el La) y en su segundo compás resuelve al Sol#.
//   arp   las seis notas del arpegio, de grave a agudo
//   coro  las cinco voces del coro
//   bajo  la raíz del bajo
acordes = [
    (arp: [54, 61, 66, 69, 73, 78], coro: [54, 61, 66, 69, 73], bajo: 30),   // Fa#m
    (arp: [50, 57, 62, 66, 69, 74], coro: [50, 57, 62, 66, 69], bajo: 26),   // Re
    (arp: [57, 64, 69, 73, 76, 81], coro: [52, 57, 61, 64, 69], bajo: 33),   // La
    (arp: [52, 59, 64, 69, 71, 76], coro: [52, 59, 64, 69, 71], bajo: 28),   // Mi sus4
    (arp: [52, 59, 64, 68, 71, 76], coro: [52, 59, 64, 68, 71], bajo: 28)    // Mi
];
// el amanecer: Fa# mayor (el La se vuelve La#)
mayor = (arp: [54, 61, 66, 70, 73, 78], coro: [54, 61, 66, 70, 73], bajo: 30);
progresion = [0, 0, 1, 1, 2, 2, 3, 4];

// Los acordes solo se mueven en la ruptura y en los drops. El resto del
// tema es Fa#m solo, y el final, Fa# mayor.
gradoDe = { |c|
    case
    { activo.(c, [[56, 119], [152, 183]]) } { progresion[c % 8] }
    { c >= 184 } { 5 }
    { true } { 0 }
};
acordeDe = { |c| (acordes ++ [mayor])[gradoDe.(c)] };

// En la segunda mitad de los compases 87 y 151 se calla casi todo.
silencio = { |c, p = 0| ((c == 87) or: { c == 151 }) and: { p >= 8 } };


// ═══ EL ARPEGIO ════════════════════════════════════════════════════════
// Un ciclo de hasta 8 notas sobre las del acorde. Con ciclos de 3, 5, 6 o
// 7 notas el arpegio no cuadra con las 16 semicorcheas del compás y su
// primera nota (la acentuada) cae cada vez en otro sitio. Con 8, cuadra.
ciclo = [0, 2, 4, 2, 3, 1, 5, 2];
// [desde, hasta, notas del ciclo]
fases = [[8, 15, 3], [16, 31, 5], [32, 47, 7], [48, 55, 6], [56, 119, 8],
    [120, 135, 5], [136, 151, 7], [152, 199, 8]];
// Los pares casi repetidos (55.99 y 56) son saltos: el filtro llega arriba
// y se cierra de golpe al entrar la sección siguiente.
corteArp = [[8, 220], [15, 650], [16, 480], [31, 1150], [32, 850], [47, 2300], [48, 1600], [55.99, 5000],
    [56, 550], [71, 1300], [79, 2100], [87.5, 6500], [88, 2000], [103, 3300], [119, 4600],
    [120, 520], [135, 1000], [136, 800], [151.5, 4500], [152, 2300], [167, 3600], [183, 5500],
    [184, 3200], [199, 260]];
ampArp = [[8, 0.09], [15, 0.19], [55, 0.2], [56, 0.18], [87, 0.19], [88, 0.2], [119, 0.2],
    [120, 0.16], [151, 0.19], [152, 0.2], [191, 0.2], [199, 0.12]];

fases.do { |f|
    (f[0]..f[1]).do { |c|
        var acorde = acordeDe.(c)[\arp];
        var amp = interp.(c, ampArp);
        16.do { |p|
            var k = ((c - f[0]) * 16) + p;
            var paso = k % f[2];
            var x = c + (p / 16);
            var corte = interp.(x, corteArp) * (1 + ((x / 4 * 2pi).sin * 0.15));
            var fuerza = case { paso == 0 } { 1 } { (p % 4) == 0 } { 0.8 } { true } { 0.62 };
            if (silencio.(c, p).not) {
                nota.((c * 4) + (p * 0.25), \bk_pluck, [
                    \freq, acorde[ciclo[paso]].midicps, \amp, amp * fuerza,
                    \dur, if (paso == 0) { 0.1 } { 0.06 }, \decay, if (paso == 0) { 0.16 } { 0.11 },
                    \corte, corte, \envf, if (paso == 0) { 4.5 } { 3 }, \res, 0.3, \brillo, 0.1, \ancho, 0.7,
                    \pan, (k * 0.37).sin * 0.3, \rev, 0.12, \dly, 0.16
                ]);
            };
        };
    };
};


// ═══ LA MELODÍA ════════════════════════════════════════════════════════
// [semicorchea de inicio, semicorcheas, nota MIDI], en ocho compases.
melodia = [
    // Fa#m: la pregunta. Acaba colgada en un Si, que no es del acorde
    [0, 3, 73], [3, 3, 78], [6, 2, 76], [8, 3, 73], [11, 3, 71], [14, 2, 69],
    [16, 10, 71], [28, 2, 69], [30, 2, 71],
    // Re: la misma frase, un paso más arriba
    [32, 3, 74], [35, 3, 78], [38, 2, 76], [40, 3, 74], [43, 3, 73], [46, 2, 71],
    [48, 10, 69], [60, 2, 73], [62, 2, 76],
    // La: la misma, y sube hasta el La
    [64, 3, 76], [67, 3, 81], [70, 2, 80], [72, 3, 76], [75, 3, 73], [78, 2, 76],
    [80, 10, 78], [92, 2, 76], [94, 2, 80],
    // Mi: lo más alto, el Si; el La resuelve al Sol# con el acorde, y vuelve
    [96, 6, 83], [102, 2, 81], [104, 3, 83], [107, 3, 81], [110, 2, 76],
    [112, 12, 80], [124, 2, 78], [126, 2, 76]
];
// Sus dos primeros compases en Fa# mayor, para el amanecer.
melodiaMayor = melodia.select { |m| m[0] < 32 }.collect { |m| [m[0], m[1], if (m[2] == 69) { 70 } { m[2] }] };

// Toca la melodía (o un trozo: de las semicorcheas  desde  a  hasta) a
// partir del compás c0 con el instrumento que toque:
//   \himno  el lead de los drops      \pluck  suave, con mucho eco
//   \coro   cantada                    corte  el filtro, fijo o [[compás, valor]...]
cantar = { |c0, como, amp, corte = 5000, octava = 0, desde = 0, hasta = 128, frase|
    var notas = (frase ? melodia).select { |m| (m[0] >= desde) and: { m[0] < hasta } };
    notas.do { |m, i|
        var b = (c0 * 4) + (m[0] * 0.25);
        var c = b / 4;
        var previa = if (i > 0) { notas[i - 1] };
        var ligada = previa.notNil and: { (previa[0] + previa[1]) == m[0] };
        var largo = m[1] * 0.25 * spb;
        var f = (m[2] + octava).midicps;
        var de = if (ligada) { (previa[2] + octava).midicps } { 0 };
        var cf = if (corte.isArray) { interp.(c, corte) } { corte };
        // si cae en uno de los silencios, la nota se corta ahí
        if ((c.floor == 87) or: { c.floor == 151 }) { largo = min(largo, ((c.floor * 4) + 2 - b) * spb) };
        if (largo > 0.02) {
            switch (como)
            { \himno } {
                nota.(b, \bk_himno, [\freq, f, \desde, de, \amp, amp, \dur, (largo * 0.9) - 0.004, \rel, 0.22,
                    \corte, cf, \rev, 0.2, \dly, 0.16]);
            }
            { \pluck } {
                nota.(b, \bk_pluck, [\freq, f, \amp, amp, \dur, largo * 0.5, \decay, 0.25 + (m[1] * 0.03),
                    \corte, cf, \envf, 3, \res, 0.25, \brillo, 0.35, \ancho, 1, \rev, 0.35, \dly, 0.3]);
            }
            { \coro } {
                nota.(b, \bk_coro, [\freq, f, \desde, de, \deslizar, 0.07, \amp, amp, \dur, largo * 0.85,
                    \ataque, 0.03, \rel, 0.3, \vocal, 0.15, \vibrato, 1.3, \aire, 0.3, \rev, 0.4, \dly, 0.2]);
            };
        };
    };
};

// Asoma de lejos: su primer compás, sordo y con mucho eco.
[40, 44].do { |c| cantar.(c, \pluck, 0.1, 1300, 0, 0, 16) };
// En la ruptura: suave, luego cantada, luego el himno subiendo con el redoble.
cantar.(64, \pluck, 0.2, 2600);
cantar.(72, \coro, 0.28);
cantar.(72, \pluck, 0.07, 1800, 12);
cantar.(80, \himno, 0.1, [[80, 600], [87.5, 7000]]);
// Drop: el himno; con la segunda vuelta, el pluck una octava arriba;
// con la cuarta, el coro una octava abajo. La última no vuelve al principio.
[88, 96, 104, 112].do { |c, i|
    cantar.(c, \himno, 0.12, if (i == 0) { 3800 } { 5200 }, 0, 0, if (c == 112) { 124 } { 128 });
    if (i >= 1) { cantar.(c, \pluck, 0.08, 4500, 12, 0, if (c == 112) { 124 } { 128 }) };
    if (i == 3) { cantar.(c, \coro, 0.18, 5000, -12, 0, 124) };
};
// Drop final: todo, y en las dos últimas vueltas el coro canta con el himno.
[152, 160, 168, 176].do { |c, i|
    cantar.(c, \himno, 0.125, 5500);
    cantar.(c, \pluck, 0.09, 5000, 12);
    if (i >= 2) { cantar.(c, \coro, 0.2, 5000, -12) };
};
// Amanece: la pregunta del principio, ahora en mayor.
cantar.(184, \pluck, 0.18, 3000, 0, 0, 32, melodiaMayor);
cantar.(188, \coro, 0.22, 5000, 0, 0, 32, melodiaMayor);
cantar.(192, \pluck, 0.11, 1600, 0, 0, 32, melodiaMayor);


// ═══ EL CORO Y EL PAD ══════════════════════════════════════════════════
// Bloques de acordes: un bloque dura lo que dura el acorde.
bloques = { |desde, hasta, func|
    var inicio = desde;
    (desde..hasta).do { |c|
        if ((c == hasta) or: { gradoDe.(c + 1) != gradoDe.(inicio) }) {
            func.(inicio, c - inicio + 1, acordeDe.(inicio));
            inicio = c + 1;
        };
    };
};
// [desde, hasta, amp del coro, amp del pad]
[[56, 87, 0.15, 0.05], [104, 119, 0.08, 0.032], [152, 183, 0.09, 0.035]].do { |t|
    bloques.(t[0], t[1], { |c, largo, acorde|
        var ataque = if (c == t[0]) { 2.5 } { 0.25 };
        var fin = if (activo.(87, [[c, c + largo - 1]]) or: { activo.(151, [[c, c + largo - 1]]) }) { 2 } { 0 };
        var tiempo = ((largo * 4) - fin) * spb;
        var rel = if ((c + largo) > t[1]) { if (fin > 0) { 0.15 } { 1.5 } } { 0.6 };
        acorde[\coro].do { |n, i|
            nota.(c * 4, \bk_coro, [\freq, n.midicps, \amp, t[2], \dur, tiempo - ataque, \ataque, ataque, \rel, rel,
                \vocal, 0, \hasta, 0.6, \vibrato, 0.7, \pan, (i - 2) * 0.3, \rev, 0.45, \dly, 0.06]);
        };
        acorde[\coro].drop(1).do { |n|
            nota.(c * 4, \bk_pad_calido, [\freq, n.midicps, \amp, t[3], \dur, tiempo - ataque, \ataque, ataque,
                \rel, rel, \corte, 2200, \rev, 0.35]);
        };
    });
};
// Antes de la ruptura, el Fa#m se va colando muy bajito.
acordes[0][\coro].do { |n, i|
    nota.(48 * 4, \bk_coro, [\freq, n.midicps, \amp, 0.06, \dur, (8 * 4 * spb) - 6, \ataque, 6, \rel, 0.1,
        \vocal, 1, \hasta, 0, \pan, (i - 2) * 0.3, \rev, 0.5]);
};
// La parte oscura: el mismo acorde, en «o», casi sin oírse.
acordes[0][\coro].drop(-1).do { |n, i|
    nota.(120 * 4, \bk_coro, [\freq, (n - 12).midicps, \amp, 0.07, \dur, (31.5 * 4 * spb) - 8, \ataque, 8, \rel, 0.1,
        \vocal, 1, \vibrato, 0.3, \pan, (i - 1.5) * 0.4, \rev, 0.5]);
};
// El amanecer: Fa# mayor, largo, hasta el final.
mayor[\coro].do { |n, i|
    nota.(184 * 4, \bk_coro, [\freq, n.midicps, \amp, 0.12, \dur, (14 * 4 * spb) - 1.2, \ataque, 1.2, \rel, 7,
        \vocal, 0, \hasta, 0.4, \vibrato, 0.8, \pan, (i - 2) * 0.3, \rev, 0.5, \dly, 0.06]);
};
mayor[\coro].drop(1).do { |n|
    nota.(184 * 4, \bk_pad_calido, [\freq, n.midicps, \amp, 0.04, \dur, (14 * 4 * spb) - 1.2, \ataque, 1.2, \rel, 7,
        \corte, 2500, \rev, 0.4]);
};
// El aire de la intro: un dron grave en Fa# con polvo, que se va al entrar el bajo.
nota.(0, \bk_dron, [\freq, 30.midicps, \amp, 0.12, \ataque, 4, \dur, (16 * 4 * spb) - 6, \rel, 2, \corte, 300,
    \polvo, 0.2, \rev, 0.3]);


// ═══ BAJO ══════════════════════════════════════════════════════════════
// Rodante: tres semicorcheas por tiempo, saltándose la del bombo, sobre
// la raíz del acorde. Cada ocho compases, un adorno que sube.
[[16, 51, [[16, 220], [31, 650], [32, 600], [51, 1300]]],
 [88, 149, [[88, 900], [119, 1400], [120, 700], [149, 1500]]],
 [152, 191, [[152, 1000], [183, 1600], [191, 400]]]].do { |t|
    (t[0]..t[1]).do { |c|
        var raiz = acordeDe.(c)[\bajo];
        var corte = interp.(c, t[2]);
        16.do { |p|
            var pos = p % 4;
            var n = raiz;
            if ((pos != 0) and: { silencio.(c, p).not }) {
                if (((c % 8) == 7) and: { p >= 13 }) { n = raiz + [7, 10, 12][p - 13] };
                nota.((c * 4) + (p * 0.25), \bk_bajo, [
                    \freq, n.midicps, \amp, [0, 0.3, 0.4, 0.32][pos], \dur, [0, 0.06, 0.09, 0.05][pos],
                    \corte, corte * [1, 0.9, 1.15, 0.95][pos], \drive, 2.2
                ]);
            };
        };
    };
};
// En la ruptura, cuando entra el coro cantando, un subgrave largo bajo cada acorde.
bloques.(72, 87, { |c, largo, acorde|
    var tiempo = ((largo * 4) - (if ((c + largo) > 87) { 2 } { 0 })) * spb;
    nota.(c * 4, \bk_bajo, [\freq, acorde[\bajo].midicps, \amp, 0.22, \dur, tiempo - 0.05, \corte, 170, \res, 0.1, \drive, 1.2]);
});
// Al final, la raíz sola, larga.
nota.(192 * 4, \bk_bajo, [\freq, 30.midicps, \amp, 0.3, \dur, 8 * spb, \corte, 150, \res, 0.1, \drive, 1.2]);


// ═══ LA 303 ════════════════════════════════════════════════════════════
// Un compás de semicorcheas sobre Fa#2: [semicorchea, nota, acento, liga].
// Todas sus notas son del Fa#m7 (Fa# La Do# Mi), así que en el drop final
// puede seguir sonando aunque los acordes se muevan. Cada cuatro compases
// la mano que toca la 303 cambia un par de notas.
acido = [
    [0, 0, 1, 0], [1, 0, 0, 0], [2, 12, 0, 1], [3, 0, 0, 0],
    [4, 3, 1, 0], [6, 0, 0, 0], [7, 10, 0, 1], [8, 12, 1, 0],
    [9, 0, 0, 0], [10, 7, 0, 0], [11, 0, 0, 1], [12, 15, 1, 0],
    [13, 12, 0, 1], [14, 0, 0, 0], [15, 10, 0, 0]
];
corteAcido = [[120, 170], [127, 330], [135, 650], [136, 480], [143, 1150], [149, 2500], [151.5, 4200],
    [152, 550], [183, 1000]];
{
    var frase = acido.deepCopy;
    (120..183).do { |c|
        var amp = if (c < 152) { 0.4 } { 0.2 };
        if ((c > 120) and: { (c % 4) == 0 }) {
            frase = acido.deepCopy;
            2.do { var i = rrand(1, frase.size - 1); frase[i][1] = [0, 3, 7, 10, 12, 15].choose; frase[i][2] = 2.rand };
        };
        frase.do { |a, i|
            var x = c + (a[0] / 16);
            var previa = frase.wrapAt(i - 1);
            var siguiente = frase.wrapAt(i + 1);
            var liga = siguiente[3] == 1;
            if (silencio.(c, a[0]).not or: { c == 151 }) {
                nota.((c * 4) + (a[0] * 0.25), \bk_acido, [
                    \freq, (42 + a[1]).midicps, \desde, if (a[3] == 1) { (42 + previa[1]).midicps } { 0 },
                    \amp, amp, \dur, 0.25 * spb * (if (liga) { 1.05 } { 0.6 }), \acento, a[2],
                    \corte, interp.(x, corteAcido), \res, 3.1, \envf, 4, \decay, 0.2, \drive, 2.4,
                    \pan, -0.1, \rev, 0.06, \dly, if (c >= 136) { 0.14 } { 0.06 }
                ]);
            };
        };
    };
}.value;


// ═══ BATERÍA ═══════════════════════════════════════════════════════════

// El bombo, afinado en Fa#. En los grooves el último tiempo de cada frase
// de 16 se calla.
200.do { |c|
    if (activo.(c, [[0, 55], [88, 149], [152, 195]])) {
        var tiempos = if (((c % 16) == 15) and: { activo.(c, [[0, 47], [120, 149]]) }) { [0, 1, 2] } { [0, 1, 2, 3] };
        var drive = case { c < 16 } { 1.5 } { c < 56 } { 1.7 } { c < 120 } { 2.0 } { c < 152 } { 2.4 } { true } { 2.1 };
        var amp = case { c < 4 } { c.linlin(0, 3, 0.55, 0.74) } { c > 191 } { c.linlin(192, 195, 0.74, 0.5) } { true } { 0.76 };
        tiempos.do { |q|
            var b = (c * 4) + q;
            nota.(b, \bk_bombo, [\freq, 46.25, \amp, amp, \drive, drive, \decay, 0.42, \clic, 0.45]);
            muestra.(b, \bombo909, [\amp, 0.26, \dur, 0.05, \rel, 0.02, \graves, 200]);
        };
    };
};
// Rumble en la intro, en la parte oscura y al final.
200.do { |c|
    if (activo.(c, [[0, 15], [120, 149], [184, 195]])) {
        4.do { |q|
            if (((c % 16) != 15) or: { q != 3 }) {
                nota.((c * 4) + q + 0.125, \bk_rumble, [\freq, 46.25, \amp, if (c < 120) { 0.22 } { 0.28 },
                    \dur, spb * 0.75, \rev, 0.1]);
            };
        };
    };
};

200.do { |c|
    var b0 = c * 4;
    // hats cortos en semicorcheas, con swing y acentos que cambian cada compás
    if (activo.(c, [[8, 55], [76, 87], [88, 149], [152, 191]])) {
        var acentos = [[0.27, 0.12, 0.36, 0.15], [0.27, 0.15, 0.36, 0.18], [0.3, 0.12, 0.39, 0.21], [0.24, 0.18, 0.36, 0.15]][c % 4];
        var suave = case { c < 16 } { c.linlin(8, 15, 0.4, 0.85) } { activo.(c, [[76, 87]]) } { 0.45 } { true } { 1 };
        16.do { |p|
            if (((p % 4) != 2) and: { silencio.(c, p).not }) {
                muestra.(b0 + (p * 0.25) + swing.(p), \hat, [\amp, acentos[p % 4] * suave * rrand(0.8, 1.1),
                    \dur, 0.035, \rel, 0.015, \pan, -0.2, \graves, 600]);
            };
        };
    };
    // hat abierto a contratiempo
    if (activo.(c, [[16, 55], [88, 149], [152, 187]])) {
        4.do { |q| muestra.(b0 + q + 0.5, \hatA, [\amp, 0.28, \dur, 0.3, \rel, 0.05, \pan, 0.15, \graves, 400]) };
    };
    // palmas 909 en el 2 y el 4; en los drops, con la caja debajo
    if (activo.(c, [[16, 51], [88, 149], [152, 187]])) {
        [1, 3].do { |q|
            muestra.(b0 + q, \palmas, [\amp, 1.3, \rev, 0.2]);
            if (activo.(c, [[88, 119], [152, 183]])) { muestra.(b0 + q, \caja, [\amp, 0.32, \rev, 0.15, \graves, 180]) };
        };
    };
    // maracas con swing
    if (activo.(c, [[24, 55], [88, 191]])) {
        16.do { |p| if (p.odd) { muestra.(b0 + (p * 0.25) + swing.(p), \maracas, [\amp, 0.09 * rrand(0.8, 1.2), \pan, 0.35]) } };
    };
    // ride a corcheas
    if (activo.(c, [[32, 55], [96, 149], [160, 183]])) {
        8.do { |i| muestra.(b0 + (i * 0.5), \ride, [\amp, if (i.odd) { 0.19 } { 0.11 }, \dur, 0.6, \rel, 0.1, \pan, 0.3]) };
    };
    // rim a contrapié, con eco
    if (activo.(c, [[40, 55], [120, 149]])) {
        [3, 6, 11, 14].do { |p| muestra.(b0 + (p * 0.25), \rim, [\amp, 0.2, \pan, -0.35, \dly, 0.3]) };
    };
    // toms en la parte oscura, en dos compases que se contestan
    if (activo.(c, [[124, 149]])) {
        var golpes = if (c.even) { [[3, \tomB], [6, \tomM], [11, \tomB]] } { [[3, \tomB], [9, \tomA], [14, \tomM]] };
        golpes.do { |g| muestra.(b0 + (g[0] * 0.25), g[1], [\amp, 0.32, \pan, (g[1] == \tomA).if(0.4, -0.3), \rev, 0.15]) };
    };
};

// Un remate cada ocho compases, a suertes.
rellenos = [
    [[3, \tomA, 0.35], [3.25, \tomA, 0.3], [3.5, \tomM, 0.35], [3.75, \tomB, 0.4]],
    [[3.5, \palmas, 0.8], [3.75, \palmas, 1.1]],
    [[3, \caja, 0.2], [3.25, \caja, 0.25], [3.5, \caja, 0.3], [3.75, \caja, 0.38]],
    [[2.75, \tomM, 0.3], [3.25, \tomB, 0.35], [3.75, \tomB, 0.4]],
    []
];
200.do { |c|
    if (((c % 8) == 7) and: { activo.(c, [[16, 47], [88, 117], [120, 143], [152, 181]]) }) {
        rellenos.choose.do { |g| muestra.((c * 4) + g[0], g[1], [\amp, g[2], \rev, 0.18, \pan, rrand(-0.3, 0.3)]) };
    };
};
// platos al principio de cada sección
[[16, 0.4], [32, 0.4], [56, 0.45], [88, 0.6], [104, 0.4], [120, 0.5], [136, 0.4], [152, 0.65], [168, 0.45], [184, 0.5]].do { |p|
    muestra.(p[0] * 4, \crash, [\amp, p[1], \dur, 1.5, \rel, 0.5, \rev, 0.3]);
};


// ═══ LAS SUBIDAS ═══════════════════════════════════════════════════════

// Redoble de caja 909: [compases, subdivisión en negras] por tramo.
redoble = { |desde, tramos|
    var b = desde * 4;
    var inicio = b;
    var largo = tramos.sum { |t| t[0] } * 4;
    tramos.do { |t|
        var fin = b + (t[0] * 4);
        while { b < (fin - 0.001) } {
            var prog = (b - inicio) / largo;
            muestra.(b, \caja, [\amp, prog.linexp(0, 1, 0.08, 0.55), \velocidad, prog.linlin(0, 1, 0.95, 1.35),
                \rev, prog * 0.35, \graves, prog.linlin(0, 1, 150, 700)]);
            b = b + t[1];
        };
    };
};
redoble.(82, [[2, 1], [2, 0.5], [1, 0.25], [0.5, 0.125]]);
redoble.(146, [[2, 0.5], [2, 0.25], [1, 0.125], [0.5, 0.0625]]);

nota.(48 * 4, \bk_subida, [\amp, 0.12, \dur, 8 * 4 * spb, \desde, 300, \hasta, 7000, \rev, 0.25]);
nota.(80 * 4, \bk_subida, [\amp, 0.2, \dur, 7.5 * 4 * spb, \desde, 250, \hasta, 11000, \rev, 0.3]);
nota.(144 * 4, \bk_subida, [\amp, 0.2, \dur, 7.5 * 4 * spb, \desde, 300, \hasta, 11000, \rev, 0.3]);
// la nota que sube dos octavas, de Fa#3 a Fa#5, con el trémolo acelerando
nota.(80 * 4, \bk_tension, [\freq, 54.midicps, \hasta, 4, \amp, 0.1, \ataque, 3, \dur, (7.5 * 4 * spb) - 3, \rel, 0.05,
    \corte, 500, \abre, 14, \drive, 2.2, \trem, 4 / spb, \tremHasta, 16 / spb, \rev, 0.2, \dly, 0.1]);
nota.(144 * 4, \bk_tension, [\freq, 54.midicps, \hasta, 4, \amp, 0.09, \ataque, 3, \dur, (7.5 * 4 * spb) - 3, \rel, 0.05,
    \corte, 500, \abre, 14, \drive, 2.5, \trem, 4 / spb, \tremHasta, 16 / spb, \rev, 0.2, \dly, 0.1]);

// Platos al revés hacia cada entrada, impactos y el «oh» de los silencios.
[[55, 2, 0.1], [87, 2, 0.17], [119, 2, 0.1], [151, 2, 0.17]].do { |r|
    nota.((r[0] * 4) + r[1], \bk_reverso, [\amp, r[2], \dur, (4 - r[1]) * spb, \rev, 0.2]);
};
[[56, 0.3], [88, 0.55], [120, 0.3], [152, 0.6], [184, 0.3]].do { |p| nota.(p[0] * 4, \bk_impacto, [\amp, p[1], \rev, 0.3]) };
[[87, 61, 73], [151, 66, 78]].do { |o|
    nota.((o[0] * 4) + 2, \bk_coro, [\freq, o[2].midicps, \desde, o[1].midicps, \deslizar, 0.3, \amp, 0.35,
        \dur, 0.55, \ataque, 0.04, \rel, 0.45, \vocal, 1, \hasta, 0, \vibrato, 1.5, \rev, 0.55, \dly, 0.35]);
};
// en la parte oscura, un «ah» suelto cada cuatro compases, que se queda en el eco
(123, 127 .. 147).do { |c|
    nota.((c * 4) + 3.5, \bk_coro, [\freq, [73, 76, 73, 78, 73, 81, 76][(c - 123) div: 4].midicps, \amp, 0.18,
        \dur, 0.12, \ataque, 0.01, \rel, 0.15, \vocal, 0.2, \vibrato, 0, \rev, 0.3, \dly, 0.5]);
};


// ═══ A SONAR ═══════════════════════════════════════════════════════════

bk[\sonar].((
    nombre: "EN FASE", modo: modo, tempo: tempo, salida: salida, volumen: volumen,
    archivo: archivo, compases: 200, cola: 10, bombeo: 0.75, muestras: muestras, ev: h[\ev]
));
)
