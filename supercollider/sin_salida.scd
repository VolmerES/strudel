// ═══════════════════════════════════════════════════════════════════════
//  SIN SALIDA
//  Techno industrial en Do# frigio · 142 BPM · unos 5 minutos y medio
//  Tercera partida del búnker: va después de doble_o_nada.scd.
//
//  Doble o nada acaba amaneciendo: has ganado, el dealer ha caído y vas
//  hacia la puerta. Pero la puerta no abre. Cierre de emergencia, salta
//  la alarma y las máquinas del búnker arrancan. Ahora reparte la máquina.
//
//  La fábrica trabaja por turnos, y en cada turno el bombo pisa distinto:
//    TURNO 1    recto, a negras
//    TURNO 2    quebrado, a destiempo, con los toms
//    LA PRENSA  a medio tiempo: un pisotón lento en mitad del tema
//    TURNO 3    recto otra vez, con golpes de más y el acid de Doble o nada
//    FUSIÓN     todas las máquinas a la vez
//  Entre turno y turno, la bocina de la fábrica y un portazo. Sin
//  redobles ni subidas: la fábrica no avisa.
//
//  La ruleta mueve la fábrica: cada cartucho vivo arranca una máquina al
//  azar durante 16 compases, y cada cartucho de fogueo atasca una de las
//  que estén en marcha. El arreglo cambia en cada partida, y la ventana de
//  post lo va contando:
//    PRENSA           el bombo se satura y cada golpe lleva chapa
//    CINTA            una cinta transportadora en 3 contra el 4 del bombo
//    PISTONES         «pssh-CLANK» a contratiempo
//    SIERRA CIRCULAR  un chirrido que se acelera cada dos compases
//    HORNO            un rugido que late a corcheas
//    SIRENA           la alarma, cada cuatro compases
//
//  Lo que vuelve de los otros temas: el monitor cardíaco (que pide SOS en
//  morse en la avería), el tema de Cartucho vivo corrompido, el acid de
//  Doble o nada mutado, la escopeta, y la línea plana convertida en
//  tónica: Doble o nada acaba en Reb, que aquí es Do#.
//
//  CÓMO SE TOCA
//    Ctrl+A y Ctrl+Enter. Tiene que estar en la misma carpeta que
//    bunker.scd. Para parar, ~parar.() o Ctrl + .
//    Para oír el set entero, abre sesion.scd.
// ═══════════════════════════════════════════════════════════════════════

(
// ─── Ajustes ───────────────────────────────────────────────────────────
var modo    = \tocar;   // \tocar = suena en directo · \exportar = genera un WAV
var tempo   = 142;      // BPM
var semilla = nil;      // nil = partida nueva cada vez · un número = siempre la misma
var salida  = 0;        // primer canal de salida (0 = altavoces)
var volumen = 1.0;      // volumen general, de 0 a 1

// ─── Internas ──────────────────────────────────────────────────────────
var dir, bk, h, spb, archivo;
var nota, texto, activo, interp, minseg;
var raiz, maquinas, nombres, turnos, enciende, apaga, enMarcha, zonaMaquinas, suena;
var cargador, ronda, cargar, jugar, golpeDePuerta, conjuga, cambioDeTurno;
var turno1, turno2, averia, prensa, turno3, fusion, trabajo, pisada, intensidad, acid, tema;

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
archivo = dir +/+ "sin_salida.wav";
if (semilla.notNil) { thisThread.randSeed = semilla };

raiz = 37;   // Do#2: el Reb con el que acaba Doble o nada


// ═══ LOS TURNOS ════════════════════════════════════════════════════════
//   0–7     la puerta: amanece, la puerta no abre, alarma
//   8–39    turno 1: las máquinas despiertan; bombo recto
//  40–71    turno 2: bombo quebrado y toms
//  72–79    avería: el monitor pide SOS, el tema corrompido
//  80–111   la prensa: a medio tiempo
// 112–143   turno 3: recto, con golpes de más y el acid
// 144–175   fusión: todas las máquinas a la vez
// 176–183   última vuelta: las máquinas se paran
// 184–191   apagón
// 192–197   otra ronda

turno1 = [[8, 39]];
turno2 = [[40, 71]];
averia = [[72, 79]];
prensa = [[80, 111]];
turno3 = [[112, 143]];
fusion = [[144, 175]];
trabajo = turno1 ++ turno2 ++ prensa ++ turno3 ++ fusion;

[
    [0,   "LA PUERTA"],
    [3,   "ALARMA · cierre de emergencia"],
    [8,   "TURNO 1 · las máquinas despiertan"],
    [40,  "TURNO 2"],
    [72,  "AVERÍA"],
    [80,  "LA PRENSA"],
    [112, "TURNO 3 · sobrecarga"],
    [144, "FUSIÓN · todas las máquinas a la vez"],
    [184, "APAGÓN"],
    [192, "OTRA RONDA"]
].do { |sec| texto.(sec[0] * 4, "\n[%]  %".format(minseg.(sec[0] * 4), sec[1])) };

// Dónde pisa el bombo en cada turno (semicorcheas del compás).
pisada = { |c|
    case
    { activo.(c, turno1) } { if ((c % 16) == 15) { [0, 4, 8] } { [0, 4, 8, 12] } }
    { activo.(c, turno2) } { if (c.even) { [0, 6, 8, 11, 14] } { [0, 3, 8, 12, 14] } }
    { activo.(c, averia) } { [0, 8] }
    { activo.(c, prensa) } { if ((c % 4) == 3) { [0, 10, 14] } { [0, 10] } }
    { activo.(c, turno3) } { [0, 4, 8, 12] ++ (if (c.odd) { [15] } { [] }) ++ (if ((c % 4) == 2) { [10] } { [] }) }
    { activo.(c, fusion) } { [0, 4, 8, 12] ++ (if (c.odd) { [15] } { [] }) ++ (if ((c % 4) == 2) { [10, 11] } { [] }) }
    { activo.(c, [[176, 183]]) } { [0, 4, 8, 12] }
    { true } { [] }
};

// Intensidad de cada turno:
// [drive del bombo, pliegue, drive del retumbo, amp del bombo, amp del retumbo, cola del bombo]
intensidad = { |c|
    case
    { c < 24 }               { [4.0, 0.10, 3, c.linlin(8, 23, 0.35, 0.5), c.linlin(12, 23, 0.06, 0.1), 0.28] }
    { activo.(c, turno1) }   { [5.0, 0.15, 4, 0.52, 0.11, 0.28] }
    { activo.(c, turno2) }   { [5.5, 0.20, 4, 0.55, 0.12, 0.24] }
    { activo.(c, averia) }   { [4.0, 0.10, 3, 0.45, 0.1, 0.5] }
    { activo.(c, prensa) }   { [7.0, 0.25, 6, 0.62, 0.15, 0.55] }
    { activo.(c, turno3) }   { [7.0, 0.35, 6, 0.6, 0.14, 0.28] }
    { activo.(c, fusion) }   { [8.0, 0.30, 7, 0.66, 0.15, 0.28] }   // con más pliegue el bombo pierde cuerpo
    { true }                 { [6.0, 0.25, 5, 0.6, 0.12, 0.28] }
};


// ═══ LA PARTIDA: LA RULETA MUEVE LA FÁBRICA ════════════════════════════
// Se juega antes de escribir la música, porque decide qué máquinas suenan.

maquinas = [\prensa, \cinta, \pistones, \sierra, \horno, \sirena];
nombres = (
    prensa: "la PRENSA", cinta: "la CINTA", pistones: "los PISTONES",
    sierra: "la SIERRA CIRCULAR", horno: "el HORNO", sirena: "la SIRENA"
);
// «arranca la cinta», pero «arrancan los pistones»
conjuga = { |m, verbo| if (m == \pistones) { verbo ++ "n" } { verbo } };
turnos = ();
maquinas.do { |m| turnos[m] = Set.new };
enciende = { |m, desde, compases| (desde..(desde + compases - 1)).do { |x| turnos[m].add(x) } };
apaga = { |m, desde| turnos[m] = turnos[m].reject { |x| x >= desde } };
enMarcha = { |m, c| turnos[m].includes(c) };
zonaMaquinas = [[16, 71], [80, 183]];   // en la avería, nada

// Cada ronda: de 2 a 8 cartuchos barajados, al menos uno vivo y uno de fogueo.
cargador = List.new;
ronda = 0;
cargar = { |beat|
    var cuantos = rrand(2, 8);
    var vivos = rrand(1, cuantos - 1);
    ronda = ronda + 1;
    cargador = ((\vivo ! vivos) ++ (\fogueo ! (cuantos - vivos))).scramble.asList;
    texto.(beat, "RONDA %: % viv% y % de fogueo. La máquina carga la escopeta.".format(
        ronda, vivos, if (vivos == 1) { "o" } { "os" }, cuantos - vivos));
    cuantos.do { |k|
        nota.(beat + (k * 0.25), \bk_metal, [\freq, 1900, \amp, 0.06, \decay, 0.05, \pan, rrand(-0.4, 0.4)]);
    };
};

// Una jugada en el compás c: monta en el tiempo 3 y dispara en el 1 del
// compás siguiente. Vivo: arranca una máquina parada (como mucho tres a la
// vez). De fogueo: se atasca una de las que van.
jugar = { |c|
    var b = c * 4;
    var golpe = (c + 1) * 4;
    var bala, paradas, enFuncionamiento, m;
    if (cargador.isEmpty) { cargar.(b) };
    bala = cargador.pop;
    paradas = maquinas.reject { |x| enMarcha.(x, c + 1) };
    enFuncionamiento = maquinas.select { |x| enMarcha.(x, c + 1) };
    nota.(b + 3, \bk_corredera, [\amp, 0.32, \tono, 1, \pan, -0.1]);
    nota.(b + 3.5, \bk_corredera, [\amp, 0.38, \tono, 0.82, \pan, 0.1]);
    if (bala == \vivo) {
        nota.(golpe, \bk_disparo, [\amp, 0.5, \rev, 0.35]);
        [0.75, 1.0, 1.125].do { |d, i|
            nota.(golpe + d, \bk_metal, [\freq, 2600, \amp, 0.05 / (i + 1), \decay, 0.08, \pan, 0.4]);
        };
        if (paradas.notEmpty and: { enFuncionamiento.size < 3 }) {
            m = paradas.choose;
            enciende.(m, c + 1, 16);
            texto.(golpe, "  compás %: VIVO · % %".format(c + 2, conjuga.(m, "arranca"), nombres[m]));
        } {
            texto.(golpe, "  compás %: VIVO · todo está en marcha".format(c + 2));
        };
    } {
        nota.(golpe, \bk_clic, [\amp, 0.3]);
        if (enFuncionamiento.notEmpty) {
            m = enFuncionamiento.choose;
            apaga.(m, c + 1);
            texto.(golpe, "  compás %: de fogueo · se % %".format(c + 2, conjuga.(m, "atasca"), nombres[m]));
        } {
            texto.(golpe, "  compás %: de fogueo".format(c + 2));
        };
    };
};

// La ruleta juega en los turnos 1, 2 y 3 (en la prensa manda la prensa).
[15, 23, 31, 47, 55, 63, 119, 127, 135].do { |c| jugar.(c) };

// La prensa: con el portazo arranca la prensa y otra máquina al azar.
enciende.(\prensa, 80, 32);
enciende.(maquinas.reject { |m| m == \prensa }.choose, 80, 16);
// En la fusión ya no hay ruleta: todas las máquinas a la vez. En la última
// vuelta se van parando, una por compás.
maquinas.do { |m, i| enciende.(m, 144, 33 + i) };

// Monta en el tiempo 1 y, en el 1 del compás siguiente, el disparo y el
// portazo de la puerta.
golpeDePuerta = { |c|
    nota.((c * 4) + 1, \bk_corredera, [\amp, 0.5, \tono, 1, \pan, -0.1]);
    nota.((c * 4) + 1.5, \bk_corredera, [\amp, 0.6, \tono, 0.82, \pan, 0.1]);
    nota.((c + 1) * 4, \bk_disparo, [\amp, 0.7, \tono, 0.75, \drive, 5, \rev, 0.4]);
    nota.((c + 1) * 4, \bk_portazo, [\amp, 0.6, \rev, 0.35]);
};
// Entre turno y turno: la bocina de la fábrica, un compás.
cambioDeTurno = { |c|
    nota.(c * 4, \bk_sirena, [\amp, 0.06, \dur, 3.5 * spb, \desde, 277, \hasta, 300, \ciclo, 8, \rev, 0.3]);
    texto.(c * 4, "  Bocina: cambio de turno.");
};
cambioDeTurno.(39);
cambioDeTurno.(111);
cambioDeTurno.(143);
golpeDePuerta.(79);
texto.(80 * 4, "  PORTAZO. Arranca la prensa, y con ella %.".format(
    nombres[maquinas.reject { |m| m == \prensa }.detect { |m| enMarcha.(m, 80) }]));
golpeDePuerta.(143);
texto.(144 * 4, "  PORTAZO.");


// ═══ LA PUERTA ═════════════════════════════════════════════════════════

// El último acorde de Doble o nada, todavía sonando...
[37, 53, 56, 60].do { |n|
    nota.(0, \bk_pad, [\freq, n.midicps, \amp, 0.035, \ataque, 0.5, \dur, (10 * spb) - 0.5, \rel, 0.05, \corte, 2200, \rev, 0.45]);
};
texto.(0, "  Amanece. Vas hacia la puerta con 560.000 € en el bolsillo.");
nota.(1 * 4, \bk_puerta, [\amp, 0.25, \dur, 2.0, \rev, 0.4]);
texto.(1 * 4, "  Empujas...");
nota.((2 * 4) + 2, \bk_portazo, [\amp, 0.7, \rev, 0.5]);
texto.((2 * 4) + 2, "  No abre.");
nota.(3 * 4, \bk_sirena, [\amp, 0.05, \dur, 20 * spb, \desde, 554, \hasta, 1109, \ciclo, 1.4, \rev, 0.3]);
nota.(3 * 4, \bk_maquina, [\amp, 0.12, \ataque, 4, \dur, 70 * spb, \rel, 3, \red, 69.3, \rev, 0.2]);
nota.(3 * 4, \bk_dron, [\freq, 34.65, \amp, 0.12, \ataque, 6, \dur, (48 * spb) - 6, \rel, 4, \corte, 300, \rev, 0.3]);
// el pánico de la alarma
(3..7).do { |c| 4.do { |q|
    nota.((c * 4) + q, \bk_latido, [\amp, 0.35, \freq, 50]);
    nota.((c * 4) + q + 0.5, \bk_latido, [\amp, 0.21, \freq, 58]);
} };


// ═══ BATERÍA ═══════════════════════════════════════════════════════════

// ─── Bombo industrial, y su retumbo: cada turno pisa distinto ──────────
198.do { |c|
    var s = intensidad.(c);
    var conPrensa = enMarcha.(\prensa, c);
    var drive = s[0] + (if (conPrensa) { 1.5 } { 0 });
    var pliegue = s[1] + (if (conPrensa) { 0.15 } { 0 });
    pisada.(c).do { |p|
        var b = (c * 4) + (p * 0.25);
        nota.(b, \bk_bombo_ind, [\amp, s[3], \drive, drive, \pliegue, pliegue, \decay, s[5]]);
        if (c >= 12) { nota.(b, \bk_retumbo, [\amp, s[4], \drive, s[2], \dur, if (activo.(c, prensa)) { 0.7 } { 0.36 }]) };
    };
};

// ─── Hi-hats triturados ────────────────────────────────────────────────
198.do { |c|
    var triturar = interp.(c, [[16, 0.15], [71, 0.4], [80, 0.3], [143, 0.6], [144, 0.7], [183, 0.8]]);
    var abiertos = activo.(c, [[16, 71], [112, 183]]);
    var cerrados = activo.(c, [[24, 71], [80, 111], [112, 175]]);
    16.do { |p|
        var b = (c * 4) + (p * 0.25);
        if (abiertos and: { (p % 4) == 2 }) {
            nota.(b, \bk_hat_ind, [\amp, 0.2, \decay, 0.17, \triturar, triturar, \pan, 0.1]);
        } {
            // en la prensa, solo corcheas: el medio tiempo respira
            if (cerrados and: { activo.(c, prensa).not or: { p.even } }) {
                nota.(b, \bk_hat_ind, [
                    \amp, [0.08, 0.05, 0.11, 0.055][p % 4] * rrand(0.8, 1.2),
                    \decay, [0.03, 0.025, 0.04, 0.025][p % 4], \triturar, triturar, \pan, -0.15
                ]);
            };
        };
    };
};

// ─── Caja: suelta con mucha sala en el turno 1, en el 2 y el 4 después;
//     en la prensa, en el 3, como un mazazo ───────────────────────────────
198.do { |c|
    if (activo.(c, [[24, 39]]) and: { c.odd }) {
        nota.((c * 4) + 2, \bk_caja_ind, [\amp, 0.28, \decay, 0.5, \triturar, 0.3, \rev, 0.45]);
    };
    if (activo.(c, turno2 ++ turno3 ++ fusion)) {
        [4, 12].do { |p| nota.((c * 4) + (p * 0.25), \bk_caja_ind, [\amp, if (c < 112) { 0.26 } { 0.32 }, \decay, 0.18, \triturar, 0.5, \rev, 0.2]) };
        if (activo.(c, fusion) and: { c.even }) {
            nota.((c * 4) + 3.5, \bk_caja_ind, [\amp, 0.12, \decay, 0.1, \triturar, 0.8, \rev, 0.2]);
        };
    };
    if (activo.(c, prensa)) {
        nota.((c * 4) + 2, \bk_caja_ind, [\amp, 0.4, \decay, 0.4, \tono, 150, \triturar, 0.4, \rev, 0.35]);
        nota.((c * 4) + 2, \bk_portazo, [\amp, 0.12, \rev, 0.2]);
    };
};

// ─── Toms tribales y saturados (dos compases): en el turno 2 y la fusión
198.do { |c|
    if (activo.(c, turno2 ++ fusion)) {
        [[3, 90], [6, 75], [11, 110], [14, 90], [19, 75], [22, 90], [27, 110], [30, 65]].do { |t|
            if ((t[0] div: 16) == (c % 2)) {
                nota.((c * 4) + ((t[0] % 16) * 0.25), \bk_tom, [
                    \freq, t[1], \amp, 0.12, \decay, 0.2, \drive, 4,
                    \pan, t[1].linlin(65, 110, 0.5, -0.5), \rev, 0.15
                ]);
            };
        };
    };
};

// ─── Pistones del arranque (antes de que empiece la ruleta) ────────────
(5..15).do { |c|
    [2, 6, 10, 14].do { |p, i|
        nota.((c * 4) + (p * 0.25), \bk_piston, [\amp, c.linlin(5, 15, 0.05, 0.12), \silbido, 0.1, \pan, if (i.even) { -0.4 } { 0.4 }]);
    };
};


// ═══ LAS MÁQUINAS ══════════════════════════════════════════════════════

suena = { |m, c|
    case
    { m == \prensa } {
        // en la prensa, a medio tiempo, golpea en el 1 y el 3; si no, en cada tiempo
        (if (activo.(c, prensa)) { [0, 2] } { [0, 1, 2, 3] }).do { |q|
            nota.((c * 4) + q, \bk_metal, [\freq, 175, \amp, if (activo.(c, prensa)) { 0.15 } { 0.11 }, \decay, 0.35, \sucio, 0.5, \rev, 0.1]);
        };
    }
    { m == \cinta } {
        // cada tres semicorcheas: 3 contra 4, la cinta nunca cuadra con el bombo
        16.do { |p|
            var k = (c * 16) + p;
            if ((k % 3) == 0) {
                nota.((c * 4) + (p * 0.25), \bk_metal, [
                    \freq, 2100, \amp, 0.065, \decay, 0.05, \sucio, 0.6, \pan, ((k % 6) / 6) - 0.4
                ]);
            };
        };
    }
    { m == \pistones } {
        [2, 6, 10, 14].do { |p, i|
            nota.((c * 4) + (p * 0.25), \bk_piston, [\amp, 0.15, \silbido, 0.1, \pan, if (i.even) { -0.4 } { 0.4 }]);
        };
    }
    { m == \sierra } {
        if (c.even) {
            nota.(c * 4, \bk_fm, [
                \freq, 1200, \ratio, 3.7, \indice, 10, \dur, 4 * spb * 0.9, \desliza, 0.5,
                \amp, 0.04, \drive, 5, \corte, 7000, \pan, rrand(-0.5, 0.5), \rev, 0.2
            ]);
        };
    }
    { m == \horno } {
        nota.(c * 4, \bk_horno, [\amp, 0.1, \dur, 4 * spb, \pulso, 2 / spb, \rev, 0.1]);
    }
    { m == \sirena } {
        if ((c % 4) == 0) {
            nota.(c * 4, \bk_sirena, [\amp, 0.05, \dur, 8 * spb, \desde, 554, \hasta, 1109, \ciclo, 4 * spb, \rev, 0.25]);
        };
    };
};
198.do { |c|
    if (activo.(c, zonaMaquinas)) {
        maquinas.do { |m| if (enMarcha.(m, c)) { suena.(m, c) } };
    };
};
(176..181).do { |c, i|
    nota.((c * 4) + 3, \bk_apagon, [\amp, 0.06, \dur, 0.8, \rev, 0.2]);
    texto.((c * 4) + 3, "  Se % %.".format(conjuga.(maquinas[i], "para"), nombres[maquinas[i]]));
};


// ═══ BAJO Y METAL AFINADO ══════════════════════════════════════════════

// ─── Bajo galopando a contratiempo, con la segunda menor al final;
//     en la prensa, largo y a medio tiempo ─────────────────────────────────
198.do { |c|
    var corte = interp.(c, [[40, 300], [71, 700], [80, 500], [111, 900], [112, 700], [143, 1100], [144, 900], [175, 1400]]);
    var n0 = raiz;
    if (activo.(c, turno2 ++ turno3 ++ fusion)) {
        16.do { |p|
            var n = if (((c % 4) == 3) and: { p >= 12 }) { n0 + 1 } { n0 };
            case
            { (p % 4) == 2 } { nota.((c * 4) + (p * 0.25), \bk_bajo_ind, [\freq, n.midicps, \amp, 0.2, \dur, 0.09, \corte, corte]) }
            { (p % 4) == 3 } { nota.((c * 4) + (p * 0.25), \bk_bajo_ind, [\freq, n.midicps, \amp, 0.13, \dur, 0.05, \corte, corte * 0.8]) };
        };
    };
    if (activo.(c, prensa)) {
        [[1, 0.6, raiz], [3, 0.35, raiz], [3.5, 0.3, if ((c % 4) == 3) { raiz + 1 } { raiz }]].do { |g|
            nota.((c * 4) + g[0], \bk_bajo_ind, [\freq, g[2].midicps, \amp, 0.24, \dur, g[1] * spb, \corte, corte, \drive, 7]);
        };
    };
};

// ─── Stab de FM en 3-3-2, el ritmo del búnker ──────────────────────────
// Do# con la segunda menor (Re) y el salto de octava.
198.do { |c|
    var corte = interp.(c, [[24, 800], [39, 2500], [71, 4000], [112, 3500], [143, 6000], [144, 5000], [175, 7000]]);
    var indice = interp.(c, [[24, 2], [71, 6], [112, 6], [143, 9], [144, 9], [175, 12]]);
    if (activo.(c, [[24, 71], [112, 175]])) {
        [[0, 49], [3, 49], [6, 49], [9, 49], [12, if (c.odd) { 50 } { 49 }], [14, 61]].do { |g|
            nota.((c * 4) + (g[0] * 0.25), \bk_fm, [
                \freq, g[1].midicps, \amp, 0.14, \dur, 0.09, \ratio, 1.41, \indice, indice,
                \drive, 3, \corte, corte, \pan, if (g[0] == 14) { 0.3 } { -0.1 }, \rev, 0.12, \dly, 0.18
            ]);
        };
    };
};


// ═══ LO QUE VUELVE DE LOS OTROS TEMAS ══════════════════════════════════

// ─── El acid de Doble o nada (su patrón principal), ahora en Do# y roto ─
acid = [[0, 1, 0], [0, 0, 0], [12, 0, 1], [0, 0, 0], nil, [3, 0, 0], [0, 1, 0], [13, 0, 1],
    [12, 0, 0], [0, 0, 0], [7, 1, 0], [0, 0, 0], [1, 0, 1], [0, 0, 0], [15, 1, 0], [12, 0, 1]];
[[120, 143], [160, 175]].do { |r|
    (r[0]..r[1]).do { |c|
        16.do { |p|
            var paso = acid[p];
            var previo = acid.wrapAt(p - 1);
            var x = c + (p / 16);
            if (paso.notNil) {
                nota.((c * 4) + (p * 0.25), \bk_acido, [
                    \freq, (raiz + paso[0]).midicps,
                    \desde, if (previo.notNil and: { previo[2] > 0 }) { (raiz + previo[0]).midicps } { 0 },
                    \dur, if (paso[2] > 0) { 0.25 * spb } { 0.12 * spb }, \acento, paso[1],
                    \corte, interp.(x, [[120, 300], [143, 3000], [160, 1500], [175, 5000]]) * (1 + ((x * pi).sin * 0.4)),
                    \res, 3.6, \envf, 5, \decay, 0.18, \drive, 9, \onda, 1, \amp, 0.15, \rev, 0.05, \dly, 0.1
                ]);
            };
        };
    };
};

// ─── El tema de Cartucho vivo, corrompido ──────────────────────────────
// En la avería suena metálico y sucio; en la fusión, chillando una
// octava más arriba. Una tercera mayor abajo: de Fa menor a Do# menor.
tema = bk[\tema].collect { |m| [m[0], m[1], m[2] - 4] };
[[72, 0, 0.07, 2.5, 2500], [160, 12, 0.035, 6, 6000]].do { |pasada|
    tema.do { |m|
        nota.((pasada[0] * 4) + (m[0] * 0.5), \bk_fm, [
            \freq, (m[2] + pasada[1]).midicps, \amp, pasada[2], \dur, m[1] * 0.5 * spb * 0.8,
            \ratio, 1.0, \indice, pasada[3], \drive, 4, \corte, pasada[4], \desliza, 1.03,
            \rev, 0.35, \dly, 0.25
        ]);
    };
};


// ═══ LA AVERÍA ═════════════════════════════════════════════════════════
// Ocho compases y sin build: el bombo a medio tiempo, el tema corrompido y
// el monitor pidiendo socorro. Luego, el portazo y la prensa.

nota.(72 * 4, \bk_dron, [\freq, 34.65, \amp, 0.13, \ataque, 1, \dur, (8 * 4 * spb) - 1, \rel, 0.3, \corte, 350, \rev, 0.3]);
nota.(72 * 4, \bk_maquina, [\amp, 0.1, \ataque, 1, \dur, 7 * 4 * spb, \rel, 1, \red, 69.3, \traqueteo, 0.6, \rev, 0.2]);
(72..79).do { |c|
    rrand(1, 2).do {
        nota.((c * 4) + (rrand(0, 15) * 0.25), \bk_metal, [
            \freq, rrand(110, 260), \amp, 0.05, \decay, 1.4, \sucio, 0.3, \pan, rrand(-0.7, 0.7), \rev, 0.5
        ]);
    };
};
// El monitor pide socorro: SOS en morse (· · ·  — — —  · · ·), dos veces.
[74, 76].do { |c|
    var t = 0;
    ["...", "---", "..."].do { |letra|
        letra.do { |signo|
            var largo = if (signo == $.) { 1 } { 3 };
            nota.((c * 4) + (t * 0.25), \bk_pitido, [
                \freq, 1108.7, \amp, 0.05, \dur, (largo * 0.25 * spb) - 0.02, \rel, 0.01, \rev, 0.25
            ]);
            t = t + largo + 1;
        };
        t = t + 2;
    };
};
texto.(74 * 4, "  El monitor pita: · · ·  — — —  · · ·");


// ═══ APAGÓN Y OTRA RONDA ═══════════════════════════════════════════════

nota.(176 * 4, \bk_maquina, [\amp, 0.1, \ataque, 3, \dur, (8 * 4 * spb) - 3, \rel, 0.1, \red, 69.3, \rev, 0.2]);
nota.(184 * 4, \bk_apagon, [\amp, 0.35, \dur, 2 * 4 * spb, \rev, 0.3]);
texto.(184 * 4, "  Se va la luz.");
// En la oscuridad, solo el corazón...
(186..191).do { |c| nota.(c * 4, \bk_latido, [\amp, c.linlin(186, 191, 0.4, 0.2), \freq, 48]) };
// ...y alguien que carga la escopeta.
texto.(192 * 4, "  En la oscuridad, alguien mete cartuchos en la escopeta.");
6.do { |k| nota.((192 * 4) + (k * 1.5), \bk_metal, [\freq, 1900, \amp, 0.07, \decay, 0.06, \pan, rrand(-0.3, 0.3), \rev, 0.3]) };
nota.((195 * 4) + 1, \bk_corredera, [\amp, 0.45, \tono, 1, \pan, -0.1]);
nota.((195 * 4) + 1.5, \bk_corredera, [\amp, 0.55, \tono, 0.82, \pan, 0.1]);
texto.((195 * 4) + 2, "  RONDA 1. Nadie sale del búnker.");


// ═══ A SONAR ═══════════════════════════════════════════════════════════

// Si se toca como sesión, en la oscuridad arranca el generador de
// emergencia: Arranque en frío.
h[\encadenar].(197 * 4);

bk[\sonar].((
    nombre: "SIN SALIDA", modo: modo, tempo: tempo, salida: salida, volumen: volumen,
    archivo: archivo, compases: 198, cola: 5, ev: h[\ev]
));
)
