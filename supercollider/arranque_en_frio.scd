// ═══════════════════════════════════════════════════════════════════════
//  ARRANQUE EN FRÍO
//  Techno con samples y voz · Fa menor · 136 BPM · unos 5 minutos y medio
//  Cuarta partida del búnker: va después de sin_salida.scd.
//
//  Sin salida acaba con un apagón y alguien cargando la escopeta en la
//  oscuridad. Aquí arranca el generador de emergencia y, con él, el viejo
//  ordenador del búnker: el pitido de la BIOS (con error), el disco duro
//  buscando, el módem marcando 560000 y chirriando al conectar. El
//  ordenador habla: «SIS-TE-MA... RON-DA U-NO». Y rejuega la primera
//  partida: Cartucho vivo, pero digitalizado.
//
//  Lo que vuelve de Cartucho vivo: su bombo a negras, su bajo rodante
//  (aquí con el bajo de goma), sus tres ciclos de arpegio (aquí en 8 bits),
//  sus acordes y su tema (cantado por el ordenador y como gancho).
//
//  Lo que no vuelve es su forma: el ordenador se cuelga. Cada cuelgue
//  repite el último trozo cada vez más deprisa y más grave, como una cinta
//  que se para, y el programa que arranca después es otro. Cinco programas,
//  cuatro cuelgues y ningún redoble.
//
//  Por encima, samples de verdad (vienen con SuperDirt): 909, 808 (caja,
//  palmas, hats, maracas, cencerro, rimshot, toms), stabs y hoover de
//  rave, el Commodore 64, el Speak & Spell, ruidos industriales y el
//  «Are you ready?» de toda la vida. Y la voz del ordenador es la de
//  Pablo, la voz en castellano de Windows (carpeta voces/), procesada.
//
//  La ruleta, cada 8 compases como en Cartucho vivo: el ordenador farfulla
//  con el Speak & Spell, monta la escopeta y dice el resultado. Si sale
//  vivo, el arpegio se corrompe 8 compases (menos bits, menos muestreo y
//  la afinación temblando), pero el ritmo no se para.
//
//  CÓMO SE TOCA
//    Ctrl+A y Ctrl+Enter. Tiene que estar en la misma carpeta que
//    bunker.scd y la carpeta voces/. Los samples son los de SuperDirt,
//    que ya están instalados con Tidal. Para parar, ~parar.() o Ctrl + .
//    Para oír el set entero, abre sesion.scd.
// ═══════════════════════════════════════════════════════════════════════

(
// ─── Ajustes ───────────────────────────────────────────────────────────
var modo    = \tocar;   // \tocar = suena en directo · \exportar = genera un WAV
var tempo   = 136;      // BPM
var semilla = nil;      // nil = partida nueva cada vez · un número = siempre la misma
var salida  = 0;        // primer canal de salida (0 = altavoces)
var volumen = 1.0;      // volumen general, de 0 a 1

// ─── Internas ──────────────────────────────────────────────────────────
var dir, bk, h, spb, archivo;
var nota, texto, activo, interp, minseg;
var raiz, vocales, palabras, rotulos, habla;
var dirt, muestras, muestra, ordenador, demonio, dice;
var cargador, ronda, cargar, jugar, corruptos, ciclos, arpTramos, corteArp;
var golpeBombo, patronToms, gancho;
var p1, p2, p3, p4, p5, todos, cuelgues, colgado, cuelgue;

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
archivo = dir +/+ "arranque_en_frio.wav";
if (semilla.notNil) { thisThread.randSeed = semilla };

raiz = 41;   // Fa2, el tono de Cartucho vivo


// ═══ MUESTRAS ══════════════════════════════════════════════════════════
// Las de SuperDirt (Dirt-Samples, instaladas con Tidal) y las voces de
// Pablo generadas con voces/generar_voces.ps1.

dirt = Platform.userAppSupportDir +/+ "downloaded-quarks" +/+ "Dirt-Samples";
muestras = (
    bombo909: dirt +/+ "909/BT0A0A7.WAV",
    bombo808: dirt +/+ "808bd/BD0050.WAV",
    caja808: dirt +/+ "808sd/SD0010.WAV",
    palmas808: dirt +/+ "808/CP.WAV",
    palmas: dirt +/+ "realclaps/2.wav",
    hatC: dirt +/+ "808/CH.WAV",
    hatA: dirt +/+ "808oh/OH10.WAV",
    cencerro: dirt +/+ "808/CB.WAV",
    rimshot: dirt +/+ "808/RS.WAV",
    maracas: dirt +/+ "808/MA.WAV",
    tomG: dirt +/+ "808lt/LT50.WAV",
    tomM: dirt +/+ "808mt/MT50.WAV",
    tomA: dirt +/+ "808ht/HT50.WAV",
    stab: dirt +/+ "stab/005_stab14.wav",       // en Do#: a 1,26 suena en Fa
    hoover: dirt +/+ "hoover/6.wav",            // casi un Fa4
    blipDo: dirt +/+ "sid/003_blipp01.wav",     // Commodore 64, Do4
    blipMib: dirt +/+ "sid/005_high.wav",       // Commodore 64, Mib4
    spell1: dirt +/+ "speakspell/000_1.wav",
    spell2: dirt +/+ "speakspell/004_2.wav",
    spell3: dirt +/+ "speakspell/005_3.wav",
    ready: dirt +/+ "rave/AREUREADY.wav",
    industrial: dirt +/+ "industrial/000_01.wav",
    glitch: dirt +/+ "glitch/002_FX.wav",
    vRepitiendo: dir +/+ "voces/repitiendo_ronda_uno.wav",
    vVivo: dir +/+ "voces/vivo.wav",
    vFogueo: dir +/+ "voces/fogueo.wav",
    vMemoria: dir +/+ "voces/memoria_corrupta.wav",
    vNadie: dir +/+ "voces/nadie_sale.wav",
    vError: dir +/+ "voces/error_sistema.wav",
    vDoble: dir +/+ "voces/doble_o_nada.wav",
    vReiniciando: dir +/+ "voces/reiniciando.wav",
    vFin: dir +/+ "voces/fin_partida.wav"
);
muestra = { |beat, nombre, args| nota.(beat, \bk_muestra, [\buf, nombre] ++ (args ? [])) };

// Cómo suena Pablo: de ordenador (un pelo más grave y triturado) o de
// demonio (una sexta más abajo). Las voces traen 0,08 s de silencio, y van
// saturadas (drive) para que se oigan encima de la batería.
ordenador = [\inicio, 0.08, \tono, 0.88, \triturar, 0.25, \srate, 11025, \graves, 150, \drive, 4.5, \rev, 0.15, \dly, 0.12];
demonio = [\inicio, 0.08, \tono, 0.62, \velocidad, 0.95, \graves, 60, \drive, 3.5, \rev, 0.35, \dly, 0.1];
dice = { |beat, nombre, estilo, amp = 1, rotulo|
    muestra.(beat, nombre, [\amp, amp, \dur, 2.5] ++ estilo);
    if (rotulo.notNil) { texto.(beat, "  «%»".format(rotulo)) };
};


// ═══ LA FORMA: PROGRAMAS Y CUELGUES ════════════════════════════════════
//   0–15    arranque en frío: generador, BIOS, disco duro, módem, «RONDA UNO»
//  16–39    programa 1 · ronda uno: el bombo, la goma, la 808; el arpegio en el 28
//  40       cuelgue · «Error del sistema»
//  41–64    programa 2 · modo hostil: toms, cencerro, stabs y el tema como gancho
//  65–72    cuelgue largo · memoria corrupta: el ordenador canta el tema
//  73–104   programa 3 · bucle: el ciclo del tritono, y se le traba la voz
// 105–106   cuelgue · «Reiniciando»
// 107–150   programa 4 · sobreescritura: todo, con el gancho una octava arriba
// 151       «¿Doble o nada?»
// 152–175   programa 5 · sobrecarga: el bombo satura y el arpegio se rompe
// 176–183   el sistema se degrada
// 184–191   pantalla azul y comunicando

[
    [0,   "ARRANQUE EN FRÍO"],
    [8,   "SISTEMA EN LÍNEA"],
    [16,  "PROGRAMA 1 · RONDA UNO"],
    [41,  "PROGRAMA 2 · MODO HOSTIL"],
    [65,  "MEMORIA CORRUPTA"],
    [73,  "PROGRAMA 3 · BUCLE INFINITO"],
    [107, "PROGRAMA 4 · SOBREESCRITURA"],
    [152, "PROGRAMA 5 · SOBRECARGA"],
    [176, "APAGADO FORZADO"],
    [184, "PANTALLA AZUL"]
].do { |sec| texto.(sec[0] * 4, "\n[%]  %".format(minseg.(sec[0] * 4), sec[1])) };

p1 = [[16, 39]];
p2 = [[41, 64]];
p3 = [[73, 104]];
p4 = [[107, 150]];
p5 = [[152, 175]];
todos = p1 ++ p2 ++ p3 ++ p4 ++ p5;
// En los dos últimos tiempos de estos compases se cuelga, y ahí no suena lo normal.
cuelgues = [39, 64, 104, 150];
colgado = { |b| cuelgues.any { |c| (b >= ((c * 4) + 2)) and: { b < ((c + 1) * 4) } } };


// ═══ LA VOZ SINTÉTICA ══════════════════════════════════════════════════
// En el arranque, antes de cargar la voz de verdad, el ordenador habla con
// formantes. Cada palabra es una lista de sílabas: [vocal, consonante
// delante] (0 = ninguna, 1 = «s/f», 2 = «t/d/r/g»).

vocales = (a: [800, 1200, 2500], e: [500, 1800, 2500], i: [300, 2200, 2900], o: [500, 900, 2400], u: [320, 800, 2300]);
palabras = (
    ronda_uno: [[\o, 2], [\a, 2], [\u, 0], [\o, 0]],
    sistema:   [[\i, 1], [\e, 2], [\a, 0]]
);
rotulos = (ronda_uno: "RONDA UNO", sistema: "SISTEMA");
habla = { |beat, palabra, altura = 41, paso = 0.5, amp = 0.35, desliza = 1, mostrar = true|
    var silabas = palabras[palabra];
    silabas.do { |s, i|
        var v = vocales[s[0]];
        var baja = if (i == (silabas.size - 1)) { 5 } { 0 };
        nota.(beat + (i * paso), \bk_robot, [
            \freq, (altura - baja).midicps, \amp, amp, \dur, paso * spb * 0.8,
            \f1, v[0], \f2, v[1], \f3, v[2], \consonante, s[1], \triturar, 0.6,
            \desliza, desliza, \rev, 0.2, \dly, 0.15
        ]);
    };
    if (mostrar) { texto.(beat, "  «%»".format(rotulos[palabra])) };
};


// ═══ ARRANQUE EN FRÍO ══════════════════════════════════════════════════

// El generador de emergencia y los relés.
nota.(0, \bk_maquina, [\amp, 0.08, \ataque, 2.5, \dur, 54 * spb, \rel, 2, \red, 50, \traqueteo, 0.5, \rev, 0.15]);
[0.5, 1.0, 1.25].do { |d| nota.(d, \bk_metal, [\freq, 1200, \amp, 0.07, \decay, 0.04, \pan, rrand(-0.5, 0.5)]) };
texto.(0, "  Arranca el generador de emergencia.");
// El pitido agudo del monitor de tubo.
nota.(1 * 4, \bk_pitido, [\freq, 15000, \amp, 0.006, \dur, 56 * spb, \rel, 1]);
// La BIOS: un pitido largo y tres cortos.
nota.(2 * 4, \bk_pitido, [\freq, 880, \amp, 0.05, \dur, 0.9 * spb]);
[1.5, 2.0, 2.5].do { |d| nota.((2 * 4) + d, \bk_pitido, [\freq, 880, \amp, 0.05, \dur, 0.2 * spb]) };
texto.(2 * 4, "  BIOS: un pitido largo y tres cortos. Error de vídeo. Arrancando igualmente...");
// El disco duro buscando.
nota.(3 * 4, \bk_datos, [\amp, 0.1, \dur, 4 * spb, \velocidad, 22, \desde, 80, \hasta, 320]);
// El módem marca 5-6-0-0-0-0 (el bote de Doble o nada)...
[[770, 1336], [770, 1477], [941, 1336], [941, 1336], [941, 1336], [941, 1336]].do { |tecla, k|
    nota.((4 * 4) + (k * 0.35), \bk_dtmf, [\f1, tecla[0], \f2, tecla[1], \amp, 0.05, \dur, 0.09]);
};
texto.(4 * 4, "  Marcando 560000...");
// ...contestan, y chirría al conectar.
nota.((4 * 4) + 3, \bk_pitido, [\freq, 2100, \amp, 0.03, \dur, 1.1]);
nota.((5 * 4) + 2, \bk_chirrido, [\amp, 0.09, \dur, 6 * spb]);
texto.((5 * 4) + 2, "  Conectando...");
habla.(7 * 4, \sistema, 41, 0.5);
habla.((9 * 4) + 1, \ronda_uno, 41, 0.5);
nota.(8 * 4, \bk_dron, [\freq, 43.65, \amp, 0.1, \ataque, 3, \dur, (32 * spb) - 3, \rel, 2, \corte, 260, \rev, 0.3]);

// Del arranque también: los primeros golpes de 808 sintética y los hats,
// antes de que entre la ronda.
(12..15).do { |c|
    [0, 10].do { |p| nota.((c * 4) + (p * 0.25), \bk_808bombo, [\amp, 0.28, \decay, 0.5, \drive, 2]) };
    16.do { |p|
        nota.((c * 4) + (p * 0.25), \bk_hat, [
            \amp, [0.065, 0.032, 0.05, 0.038][p % 4] * rrand(0.7, 1.3),
            \decay, [0.04, 0.025, 0.035, 0.025][p % 4], \tono, 10500, \pan, -0.2
        ]);
    };
};


// ═══ LA PARTIDA, OTRA VEZ ══════════════════════════════════════════════
// Como en Cartucho vivo: cada 8 compases, un cartucho. El ordenador
// farfulla, monta, dispara y lo dice con la voz de Pablo. Si es vivo, el
// arpegio se corrompe los 8 compases siguientes.

cargador = List.new;
ronda = 0;
corruptos = Set.new;
cargar = { |beat|
    var cuantos = rrand(2, 6);
    var vivos = rrand(1, cuantos - 1);
    ronda = ronda + 1;
    cargador = ((\vivo ! vivos) ++ (\fogueo ! (cuantos - vivos))).scramble.asList;
    texto.(beat, "RONDA %: % viv% y % de fogueo. El ordenador carga la escopeta.".format(
        ronda, vivos, if (vivos == 1) { "o" } { "os" }, cuantos - vivos));
    cuantos.do { |k|
        nota.(beat + (k * 0.25), \bk_metal, [\freq, 1900, \amp, 0.06, \decay, 0.05, \pan, rrand(-0.4, 0.4)]);
    };
};
jugar = { |c|
    var b = c * 4;
    var golpe = (c + 1) * 4;
    var bala;
    if (cargador.isEmpty) { cargar.(b) };
    bala = cargador.pop;
    // farfulla con el Speak & Spell
    [\spell1, \spell2, \spell3].do { |m, k| muestra.(b + 2 + (k * 0.25), m, [\amp, 0.5, \triturar, 0.3, \pan, (k - 1) * 0.4]) };
    nota.(b + 3, \bk_corredera, [\amp, 0.3, \tono, 1.05, \pan, -0.1]);
    nota.(b + 3.5, \bk_corredera, [\amp, 0.36, \tono, 0.85, \pan, 0.1]);
    if (bala == \vivo) {
        nota.(golpe, \bk_disparo, [\amp, 0.5, \rev, 0.3]);
        dice.(golpe + 0.5, \vVivo, ordenador, 2.2);
        ((c + 1)..(c + 8)).do { |x| corruptos.add(x) };
        texto.(golpe, "  compás %: VIVO · el arpegio se corrompe".format(c + 2));
    } {
        nota.(golpe, \bk_clic, [\amp, 0.3]);
        dice.(golpe + 0.5, \vFogueo, ordenador, 1.36);
        texto.(golpe, "  compás %: de fogueo".format(c + 2));
    };
};
[23, 31, 48, 56, 80, 88, 96, 114, 122, 130, 138, 159, 167].do { |c| jugar.(c) };


// ═══ LOS CUELGUES ══════════════════════════════════════════════════════
// En los dos últimos tiempos del compás c se repite el último trozo
// (bombo, nota del arpegio y hat) a corcheas, a semicorcheas y a fusas,
// cada vez más grave y más triturado, como una cinta que se para. Luego,
// un chasquido de datos y silencio.
cuelgue = { |c, voz, rotulo, estilo|
    var golpes = [2, 2.5, 3, 3.25, 3.5, 3.625, 3.75, 3.8125, 3.875, 3.9375];
    golpes.do { |d, k|
        var caida = k.linexp(0, golpes.size - 1, 1, 0.45);
        var b = (c * 4) + d;
        muestra.(b, \bombo909, [\amp, 0.45, \velocidad, caida, \dur, 0.1, \drive, 1.5]);
        nota.(b, \bk_arp8, [\freq, (raiz + 12).midicps * caida, \amp, 0.1, \dur, 0.05, \corte, 3000 * caida,
            \bits, k.linlin(0, golpes.size - 1, 7, 2).round, \srate, 16000 * caida, \agacha, 1]);
        muestra.(b, \hatC, [\amp, 0.25, \velocidad, caida, \pan, rrand(-0.4, 0.4)]);
    };
    nota.((c * 4) + 3.9, \bk_caos, [\amp, 0.1, \dur, 0.3, \tipo, 2, \freq, 6000]);
    nota.((c + 1) * 4, \bk_datos, [\amp, 0.08, \dur, 2 * spb, \velocidad, 30, \desde, 200, \hasta, 2000]);
    if (voz.notNil) { dice.(((c + 1) * 4) + 0.5, voz, estilo ? ordenador, 1.6, rotulo) };
};
cuelgue.(39, \vError, "Error del sistema.");
cuelgue.(64, nil);
cuelgue.(104, \vReiniciando, "Reiniciando.");
cuelgue.(150, \vDoble, "¿Doble o nada?", demonio);
// Reiniciando: la BIOS otra vez, deprisa.
nota.(106 * 4, \bk_pitido, [\freq, 880, \amp, 0.05, \dur, 0.4 * spb]);
[0.75, 1.0, 1.25].do { |d| nota.((106 * 4) + d, \bk_pitido, [\freq, 880, \amp, 0.05, \dur, 0.12 * spb]) };
nota.((106 * 4) + 2, \bk_chirrido, [\amp, 0.07, \dur, 2 * spb]);
// Antes de la sobrecarga: el disparo de verdad.
nota.(152 * 4, \bk_disparo, [\amp, 0.6, \rev, 0.35]);
muestra.(152 * 4, \bombo808, [\amp, 0.6, \dur, 1.5, \drive, 2]);


// ═══ BATERÍA ═══════════════════════════════════════════════════════════

// ─── El bombo de Cartucho vivo, a negras, con un 909 encima ────────────
golpeBombo = { |b, drive, amp = 1|
    nota.(b, \bk_bombo, [\amp, 0.5 * amp, \drive, drive, \decay, 0.38]);
    muestra.(b, \bombo909, [\amp, 0.5 * amp, \drive, 1.5]);
};
192.do { |c|
    var drive = case
        { activo.(c, p1) } { 1.6 }
        { activo.(c, p2) } { 1.9 }
        { activo.(c, p3) } { 1.7 }
        { activo.(c, p4) } { 2.2 }
        { activo.(c, p5) } { c.linlin(152, 175, 2.4, 3.4) }
        { true }           { 1.6 };
    if (activo.(c, todos ++ [[176, 183]])) {
        4.do { |q|
            var b = (c * 4) + q;
            if (colgado.(b).not) {
                golpeBombo.(b, drive, if (c > 179) { (183 - c).linlin(0, 3, 0.5, 1) } { 1 });
            };
        };
    };
};

// ─── 808 sampleada ─────────────────────────────────────────────────────
192.do { |c|
    var duro = activo.(c, p4 ++ p5);
    // hats cerrados en semicorcheas y abiertos a contratiempo
    if (activo.(c, todos ++ [[176, 181]]) and: { c >= 18 }) {
        16.do { |p|
            var b = (c * 4) + (p * 0.25);
            if (colgado.(b).not) {
                if (((p % 4) == 2) and: { c >= 20 }) {
                    muestra.(b, \hatA, [\amp, 0.32, \dur, 0.3, \rel, 0.08, \pan, 0.15]);
                } {
                    muestra.(b, \hatC, [\amp, [0.3, 0.14, 0.24, 0.16][p % 4] * rrand(0.85, 1.15), \pan, -0.15]);
                };
            };
        };
    };
    // palmas en el 2 y el 4; en los dos últimos programas, con caja y palmas de verdad
    if (activo.(c, todos) and: { c >= 24 }) {
        [4, 12].do { |p|
            var b = (c * 4) + (p * 0.25);
            if (colgado.(b).not) {
                muestra.(b, \palmas808, [\amp, 0.45, \rev, 0.15]);
                if (duro) {
                    muestra.(b, \palmas, [\amp, 0.35, \rev, 0.2]);
                    muestra.(b, \caja808, [\amp, 0.3, \rev, 0.1]);
                };
            };
        };
    };
    // rimshot sincopado
    if (activo.(c, p2 ++ p3 ++ p4)) {
        [7, 13].do { |p| muestra.((c * 4) + (p * 0.25), \rimshot, [\amp, 0.22, \pan, -0.3, \dly, 0.1]) };
    };
    // maracas a contratiempo y cencerro: lo hostil
    if (activo.(c, p2 ++ p4 ++ p5)) {
        [1, 3, 5, 7, 9, 11, 13, 15].do { |p| muestra.((c * 4) + (p * 0.25), \maracas, [\amp, 0.15, \pan, 0.35]) };
    };
    if (activo.(c, p2 ++ p4)) {
        [3, 11].do { |p| muestra.((c * 4) + (p * 0.25), \cencerro, [\amp, 0.16, \pan, 0.3, \dly, 0.12]) };
    };
};

// ─── Toms 808 en el 3-3-2 de Cartucho vivo ─────────────────────────────
patronToms = [[2, \tomA], [7, \tomM], [10, \tomG], [18, \tomA], [23, \tomA], [26, \tomM], [29, \tomG]];
192.do { |c|
    if (activo.(c, p2 ++ p5)) {
        patronToms.do { |t|
            var b = (c * 4) + ((t[0] % 16) * 0.25);
            if (((t[0] div: 16) == (c % 2)) and: { colgado.(b).not }) {
                muestra.(b, t[1], [\amp, 0.35, \pan, [\tomA, \tomM, \tomG].indexOf(t[1]) - 1 * -0.4, \rev, 0.12]);
            };
        };
    };
};

// ─── Lo raro, de acento: un golpe por frase, en el bucle y la sobreescritura ─
192.do { |c|
    if (((c % 8) == 3) and: { activo.(c, p3 ++ p4) }) {
        case
        { (c div: 8).even } { muestra.((c * 4) + 3.5, \industrial, [\amp, 0.3, \dur, 0.5, \rev, 0.25, \pan, rrand(-0.5, 0.5)]) }
        { (c div: 16).even } { muestra.((c * 4) + 3.5, \glitch, [\amp, 0.35, \pan, rrand(-0.5, 0.5), \dly, 0.2]) }
        { true } { nota.((c * 4) + 3.5, \bk_caos, [\amp, 0.08, \dur, 0.4 * spb, \tipo, 3.rand, \freq, rrand(4000, 10000)]) };
    };
};


// ═══ BAJO RODANTE (el de Cartucho vivo, en goma) ═══════════════════════
192.do { |c|
    var corte = interp.(c, [[20, 250], [39, 700], [41, 900], [64, 1300], [73, 1000], [104, 1500],
        [107, 1300], [150, 2000], [152, 1800], [175, 2400], [181, 400]]);
    var drive = if (activo.(c, p5)) { 3 } { 2.2 };
    if (activo.(c, todos ++ [[176, 181]]) and: { c >= 20 }) {
        16.do { |p|
            var pos = p % 4;
            var n = 29;
            var b = (c * 4) + (p * 0.25);
            if ((pos != 0) and: { colgado.(b).not }) {
                if (((c % 4) == 3) and: { p >= 13 }) { n = [30, 32, 41][p - 13] };
                if (activo.(c, p4 ++ p5) and: { (p == 6) and: { c.odd } }) { n = 41 };
                nota.(b, \bk_goma, [
                    \freq, n.midicps, \amp, [0, 0.16, 0.21, 0.17][pos], \dur, [0, 0.06, 0.09, 0.05][pos],
                    \salto, 5, \corte, corte * [1, 0.9, 1.15, 0.95][pos], \res, 0.35, \drive, drive
                ]);
            };
        };
    };
};


// ═══ EL ARPEGIO DE CARTUCHO VIVO, EN 8 BITS ════════════════════════════
// Los mismos tres ciclos (6, 5 y 7 notas sobre semicorcheas, acentos en
// 3-3-3-3-2-2). Corrupto, pierde bits y muestreo y la afinación tiembla.
// Cada programa usa un ciclo: el bucle se queda en el del tritono.
ciclos = (a: [0, 12, 7, 13, 12, 3], b: [0, 12, 15, 13, 7], c: [0, 12, 6, 13, 15, 12, 7]);
arpTramos = [[28, 39, \a], [41, 64, \b], [73, 104, \c], [107, 150, \a], [152, 163, \a], [164, 175, \c], [176, 181, \a]];
corteArp = [[28, 300], [39, 1500], [41, 1200], [64, 3500], [73, 900], [104, 5000], [107, 3500], [150, 7000],
    [152, 5000], [175, 8000], [181, 400]];
arpTramos.do { |t|
    var ciclo = ciclos[t[2]];
    (t[0]..t[1]).do { |c|
        var roto = corruptos.includes(c) or: { c > 175 };
        16.do { |p|
            var k = ((c - t[0]) * 16) + p;
            var acento = [0, 3, 6, 9, 12, 14].includes(p);
            var x = c + (p / 16);
            var b = (c * 4) + (p * 0.25);
            if (colgado.(b).not) {
                nota.(b, \bk_arp8, [
                    \freq, (53 + ciclo[k % ciclo.size]).midicps,
                    \amp, 0.12 * (if (acento) { 1 } { 0.6 }) * (if (c < 41) { (c - t[0]).linlin(0, 8, 0.5, 1) } { 1 }),
                    \dur, if (acento) { 0.12 } { 0.06 },
                    \corte, interp.(x, corteArp) * (1 + ((x / 4 * 2pi).sin * 0.2)), \envf, if (acento) { 2.5 } { 1.5 },
                    \bits, if (roto) { 3 } { 7 }, \srate, if (roto) { 2500 } { 16000 },
                    \desafino, if (roto) { (c - 175).max(0).linlin(0, 4, 0.04, 0.12) } { 0 },
                    \pan, (k * 0.37).sin * 0.35, \rev, 0.12, \dly, 0.2, \agacha, 1
                ]);
            };
        };
    };
};


// ═══ EL TEMA: COMO GANCHO, Y CANTADO EN EL CUELGUE ═════════════════════

// El gancho: lead de sincronía, y en las notas largas un hoover de rave
// afinado a la nota.
gancho = { |desde, octava, amp|
    bk[\tema].do { |m|
        var b = (desde * 4) + (m[0] * 0.5);
        var n = m[2] + octava;
        if (colgado.(b).not) {
            nota.(b, \bk_sync, [\freq, n.midicps, \amp, amp, \dur, m[1] * 0.5 * spb * 0.85,
                \barrido, 2.2, \velocidad, 0.2, \corte, 7000, \drive, 2.5, \rev, 0.25, \dly, 0.15]);
            if (m[1] >= 6) {
                muestra.(b, \hoover, [\velocidad, 0.98 * (n - 65).midiratio, \amp, 0.3, \dur, 0.6, \rev, 0.25, \agacha, 1]);
            };
        };
    };
};
// En el modo hostil, ya: sin build ni ruptura.
gancho.(49, 0, 0.08);
gancho.(57, 0, 0.08);
// En la sobreescritura, tres vueltas y la última una octava arriba.
gancho.(115, 0, 0.08);
gancho.(123, 0, 0.08);
gancho.(131, 12, 0.07);
gancho.(131, 0, 0.05);
gancho.(160, 0, 0.08);
gancho.(168, 12, 0.07);

// El cuelgue largo: todo se congela en un pad, y el ordenador canta el tema
// con la voz de formantes, doblado por el arpegio de 8 bits.
65.forBy(71, 2) { |c|
    bk[\acordes][((c - 65) div: 2) % 4].do { |n|
        nota.(c * 4, \bk_pad, [\freq, n.midicps, \amp, 0.04, \ataque, if (c == 65) { 0.05 } { 0.3 },
            \dur, (2 * 4 * spb) - 0.3, \rel, if (c == 71) { 0.4 } { 1.5 }, \corte, 900, \rev, 0.4]);
    };
};
bk[\tema].do { |m, i|
    var v = vocales[[\a, \o, \u, \o, \e, \i][i % 6]];
    var b = (65 * 4) + (m[0] * 0.5);
    var dur = m[1] * 0.5 * spb * 0.85;
    nota.(b, \bk_robot, [\freq, (m[2] - 12).midicps, \amp, 0.4, \dur, dur, \f1, v[0], \f2, v[1], \f3, v[2],
        \triturar, 0.6, \desliza, 1.02, \rev, 0.35, \dly, 0.25]);
    nota.(b, \bk_arp8, [\freq, m[2].midicps, \amp, 0.035, \dur, dur, \corte, 2500, \envf, 1, \bits, 5, \srate, 11000, \rev, 0.3]);
};
nota.(65 * 4, \bk_datos, [\amp, 0.05, \dur, 8 * 4 * spb, \velocidad, 6, \desde, 60, \hasta, 200]);
dice.((65 * 4) + 0.5, \vMemoria, ordenador, 1.12, "Memoria corrupta.");
dice.(69 * 4, \vNadie, demonio, 1.44, "Nadie sale del búnker.");
texto.(65 * 4, "  El ordenador canta algo que recuerda...");

// Stabs de rave (afinados a Fa) y blips del Commodore 64.
192.do { |c|
    if (c.odd) {
        if (activo.(c, p2)) { muestra.((c * 4) + 3.5, \stab, [\velocidad, 1.26, \amp, 0.3, \dur, 0.4, \rev, 0.2, \dly, 0.15, \agacha, 1]) };
        if (activo.(c, p4 ++ p5)) {
            [1.5, 3.5].do { |d|
                if (colgado.((c * 4) + d).not) {
                    muestra.((c * 4) + d, \stab, [\velocidad, 1.26, \amp, 0.28, \dur, 0.4, \rev, 0.2, \dly, 0.15, \agacha, 1]);
                };
            };
        };
    };
    if (c.even and: { activo.(c, p3) }) {
        muestra.((c * 4) + 1.75, \blipDo, [\amp, 0.22, \pan, 0.4, \dly, 0.25]);
        muestra.((c * 4) + 2.75, \blipMib, [\amp, 0.2, \pan, -0.4, \dly, 0.25]);
    };
};


// ═══ VOCES ═════════════════════════════════════════════════════════════

dice.(16 * 4, \vRepitiendo, ordenador, 1.6, "Repitiendo la ronda uno.");
// En el bucle, se le traba: «Re-re-re-repitiendo la ronda uno».
[76, 92].do { |c|
    3.do { |k| muestra.((c * 4) + (k * 0.25), \vRepitiendo, [\amp, 1.6, \dur, 0.12, \rel, 0.01] ++ ordenador) };
    dice.((c * 4) + 0.75, \vRepitiendo, ordenador, 1.6, if (c == 76) { "Re-re-re-repitiendo la ronda uno." });
};
// «Are you ready?»... con el ordenador trabándose, al empezar la sobreescritura.
[0, 0.25, 0.5].do { |d| muestra.((107 * 4) + d, \ready, [\amp, 0.7, \dur, 0.1, \rel, 0.01, \triturar, 0.3]) };
muestra.((107 * 4) + 0.75, \ready, [\amp, 0.8, \dur, 2.2, \rev, 0.2, \dly, 0.15]);
texto.(107 * 4, "  «A-a-a-are you ready?»");


// ═══ APAGADO FORZADO Y PANTALLA AZUL ═══════════════════════════════════

nota.(184 * 4, \bk_apagon, [\amp, 0.35, \dur, 2 * 4 * spb, \rev, 0.3]);
nota.(186 * 4, \bk_pitido, [\freq, 880, \amp, 0.05, \dur, 1.5]);
// La voz se le cae: «Fin de la partida», cada vez más despacio y más grave.
muestra.((186 * 4) + 3, \vFin, [\inicio, 0.08, \velocidad, 0.62, \amp, 0.55, \dur, 3.5, \triturar, 0.5, \srate, 6000,
    \graves, 60, \rev, 0.4]);
texto.((186 * 4) + 3, "  «Fin de la partida.»");
// Comunicando: 425 Hz, 0,2 s sí y 0,2 s no, cada vez más flojo.
16.do { |k|
    nota.((188 * 4) + (k * 0.4 / spb), \bk_pitido, [\freq, 425, \amp, k.linlin(0, 15, 0.05, 0.01), \dur, 0.19, \rel, 0.005]);
};
texto.(188 * 4, "  Comunicando...");
nota.((191 * 4) + 3, \bk_clic, [\amp, 0.3]);
texto.((191 * 4) + 3, "  Clic. FIN.");


// ═══ A SONAR ═══════════════════════════════════════════════════════════

// Si se toca como sesión, después del último clic arranca Temblor.
h[\encadenar].(192 * 4);

bk[\sonar].((
    nombre: "ARRANQUE EN FRÍO", modo: modo, tempo: tempo, salida: salida, volumen: volumen,
    archivo: archivo, compases: 192, cola: 4, bombeo: 0.7, saturacion: 0.2,
    muestras: muestras, ev: h[\ev]
));
)
