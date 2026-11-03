// ═══════════════════════════════════════════════════════════════════════
//  TEMBLOR
//  Hard techno · Do menor · 150 BPM · unos 4 minutos y 20
//  Va entre arranque_en_frio.scd y la_salida.scd.
//
//  A lo Trepidation de Stan Christ: hard techno holandés con el hardcore
//  de los 90 dentro. Un bombo duro y distorsionado, afinado en Do, con el
//  retumbo rodando detrás; un hoover de rave, acid que chilla, stabs y el
//  kit del hardcore de SuperDirt.
//
//  El ordenador ha muerto y queda la última ronda, la de verdad. Aquí no
//  hay intro ni ruptura: el bombo entra en el primer tiempo y no para, y
//  el arreglo lo decide la ruleta. El tema va por rondas de 8 compases y
//  al final de casi todas sale un cartucho:
//    · vivo: la pared se raja y el búnker sube un nivel (entra la capa
//      siguiente: palmas, hoover, ride, acid, stabs, redobles de bombo...)
//      y el bombo se ensucia un poco más;
//    · de fogueo: solo suena el clic, y la ronda siguiente va a ciegas:
//      la última capa calla y el bombo se tambalea, cada vez de una
//      manera (sordo, a medio tiempo o fuera dos compases).
//  Aunque no salga ningún vivo, el búnker tiembla más cada tres rondas.
//  Tres veces el suelo da una sacudida y se para todo dos compases. En el
//  centro, el tema de Cartucho vivo vuelve entero por última vez, en Do,
//  cantado por el hoover encima del bombo. El último cartucho siempre es
//  vivo, y con él cede la cerradura de la puerta.
//
//  CÓMO SE TOCA
//    Ctrl+A y Ctrl+Enter. Tiene que estar en la misma carpeta que
//    bunker.scd, y usa los samples de SuperDirt y las voces de voces/.
//    Para parar, ~parar.() o Ctrl + .  Para oír el set entero, abre
//    sesion.scd.
// ═══════════════════════════════════════════════════════════════════════

(
// ─── Ajustes ───────────────────────────────────────────────────────────
var modo    = \tocar;   // \tocar = suena en directo · \exportar = genera un WAV
var tempo   = 150;      // BPM
var semilla = nil;      // nil = cada partida es distinta · un número = siempre la misma
var salida  = 0;        // primer canal de salida (0 = altavoces)
var volumen = 1.0;      // volumen general, de 0 a 1

// ─── Internas ──────────────────────────────────────────────────────────
var dir, bk, h, spb, archivo, nota, texto, activo, interp, minseg;
var dirt, muestras, muestra, demonio, dice;
var acordes, cual, tema, riff, acido;
var rondas, disparos, cargador, vivos, ciego, nivel, capa, sacudidas, himno, quieto, tambaleo;
var bombo, hoover, chillar;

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
archivo = dir +/+ "temblor.wav";
if (semilla.notNil) { thisThread.randSeed = semilla };


// ═══ MUESTRAS ══════════════════════════════════════════════════════════

dirt = Platform.userAppSupportDir +/+ "downloaded-quarks" +/+ "Dirt-Samples";
muestras = (
    duro: dirt +/+ "hardkick/VEC1 BD Distortion 06.wav",   // solo el golpe: la cola es sintética
    hatA: dirt +/+ "hardcore/006_hcopenhh.wav",
    ride: dirt +/+ "hardcore/009_hcride.wav",
    crash: dirt +/+ "hardcore/002_hccrash.wav",
    caja: dirt +/+ "hardcore/010_hcsnare1.wav",
    palmas: dirt +/+ "realclaps/2.wav",
    golpe: dirt +/+ "hardcore/001_hchit1.wav",           // en Do#: a 0,944 suena en Do
    perc1: dirt +/+ "hardcore/007_hcperc1.wav",
    perc2: dirt +/+ "hardcore/008_hcperc2.wav",
    stab: dirt +/+ "stab/005_stab14.wav",                // en Do#: a 0,944 suena en Do
    vMiedo: dir +/+ "voces/tienes_miedo.wav",
    vUltima: dir +/+ "voces/ultima_ronda.wav"
);
muestra = { |beat, nombre, args| nota.(beat, \bk_muestra, [\buf, nombre] ++ (args ? [])) };

// El crupier habla con la voz de Pablo, de demonio (una sexta más abajo).
demonio = [\inicio, 0.08, \tono, 0.62, \velocidad, 0.95, \graves, 60, \drive, 3.5, \rev, 0.35, \dly, 0.1];
dice = { |beat, nombre, amp = 1, rotulo|
    muestra.(beat, nombre, [\amp, amp, \dur, 2] ++ demonio);
    if (rotulo.notNil) { texto.(beat, "  «%»".format(rotulo)) };
};


// ═══ ARMONÍA, TEMA Y RIFF ══════════════════════════════════════════════

// Los acordes y el tema de Cartucho vivo, una cuarta abajo: en Do.
// Dom · Lab · Sibm · Reb, dos compases cada uno.
acordes = bk[\acordes].collect { |a| a - 5 };
cual = { |c| acordes[(c div: 2) % 4] };
tema = bk[\tema].collect { |m| [m[0], m[1], m[2] - 5] };

// El riff del hoover, dos compases en 3-3-2 como el tema:
// [semicorchea, semicorcheas, nota]. Siempre sobre Do.
riff = [
    [0, 2, 48], [3, 2, 48], [6, 2, 60], [8, 2, 48], [11, 2, 55], [14, 2, 51],
    [16, 2, 48], [19, 2, 48], [22, 2, 60], [24, 2, 63], [27, 2, 58], [30, 2, 55]
];

// El acid que chilla, un compás: [nota, acento, desliza]
acido = [
    [60, 1, 0], [72, 0, 1], [60, 0, 0], [63, 1, 0], [60, 0, 0], [72, 0, 1], [67, 1, 0], [60, 0, 0],
    [72, 0, 0], [75, 1, 1], [60, 0, 0], [70, 0, 0], [60, 1, 0], [72, 0, 1], [63, 0, 0], [67, 0, 0]
];


// ═══ LA RULETA, QUE LLEVA EL ARREGLO ═══════════════════════════════════
// 20 rondas de 8 compases. Estas acaban con un cartucho (en las rondas 5,
// 11 y 17 hay sacudida, y en la 19 se acaba todo).

rondas = 20;
disparos = [1, 2, 3, 4, 6, 7, 8, 9, 10, 12, 13, 14, 15, 16, 18];
cargador = ((\vivo ! 7) ++ (\fogueo ! 7)).scramble ++ [\vivo];
sacudidas = [[46, 47], [94, 95], [142, 143]];
himno = [[96, 111]];

// Cuántos vivos van al empezar cada ronda, y qué rondas van a ciegas.
// En las rondas a ciegas, el bombo se tambalea de una de tres maneras, por turnos:
// 0 = sordo cuatro compases, 1 = a medio tiempo cuatro compases, 2 = fuera dos compases.
vivos = 0 ! (rondas + 1);
ciego = false ! (rondas + 1);
tambaleo = 0 ! (rondas + 1);
disparos.do { |r, i|
    if (cargador[i] == \vivo) {
        ((r + 1)..rondas).do { |x| vivos[x] = vivos[x] + 1 };
    } {
        ciego[r + 1] = true;
        tambaleo[r + 1] = ciego.occurrencesOf(true) - 1 % 3;
    };
};
// El nivel del búnker: los vivos, pero al menos uno más cada tres rondas.
nivel = { |r| if (r >= 19) { 7 } { max(vivos[r], r div: 3).min(7) } };
// ¿Suena la capa n en el compás c? En una ronda a ciegas, la última capa calla.
capa = { |c, n|
    var r = c div: 8;
    (nivel.(r) >= n) and: { (ciego[r] and: { nivel.(r) == n }).not } and: { activo.(c, sacudidas).not }
};
// los primeros compases de una ronda a ciegas, en los que el bombo se tambalea
quieto = { |c, tipo| ciego[c div: 8] and: { tambaleo[c div: 8] == tipo } and: { (c % 8) < (if (tipo == 2) { 2 } { 4 }) } };

disparos.do { |r, i|
    var c = (r * 8) + 7;
    var golpe = (c + 1) * 4;
    var ultimo = i == (disparos.size - 1);
    nota.((c * 4) + 2.5, \bk_corredera, [\amp, 0.32, \tono, 1.05, \pan, -0.1]);
    nota.((c * 4) + 3, \bk_corredera, [\amp, 0.38, \tono, 0.85, \pan, 0.1]);
    if (cargador[i] == \vivo) {
        nota.(golpe, \bk_disparo, [\amp, if (ultimo) { 0.75 } { 0.55 }, \drive, 3, \rev, 0.35]);
        nota.(golpe + 0.25, \bk_metal, [\freq, 140, \amp, 0.14, \decay, 0.9, \sucio, 0.35, \rev, 0.3]);
        nota.(golpe, \bk_temblor, [\amp, 0.16, \ataque, 0.02, \dur, 2 * 4 * spb, \rel, 2, \fuerza, 0.9]);
        texto.(golpe, if (ultimo) {
            "  compás %: el último cartucho. VIVO. Todo a la vez.".format(c + 2)
        } {
            "  compás %: VIVO · la pared se raja · nivel %".format(c + 2, nivel.(r + 1))
        });
    } {
        nota.(golpe, \bk_clic, [\amp, 0.4]);
        texto.(golpe, "  compás %: de fogueo · ocho compases a ciegas".format(c + 2));
    };
};


// ═══ BOMBO DURO Y RETUMBO ══════════════════════════════════════════════

// El golpe del sample y la cola sintética, afinada en Do. Cuantos más
// vivos, más satura y más se pliega.
bombo = { |b, c, amp = 1, corte = 6000, f = 1|
    var v = vivos[c div: 8] + (if (c >= 152) { 1 } { 0 });
    nota.(b, \bk_bombo_duro, [\amp, 0.37 * amp, \freq, 65.4 * f, \corte, corte,
        \drive, 5 + (v * 0.6), \pliegue, 0.1 + (v * 0.03)]);
    muestra.(b, \duro, [\amp, 0.3 * amp, \dur, 0.03, \rel, 0.02, \corte, corte.max(1500), \velocidad, f]);
};
160.do { |c|
    var r = c div: 8;
    var final = (c % 8) == 7;
    if (activo.(c, sacudidas).not) {
        4.do { |q|
            var b = (c * 4) + q;
            var calla = (final and: { disparos.includes(r) } and: { q >= 2 })
                or: { ((c % 8) == 0) and: { q == 0 } and: { ciego[r] } }
                or: { quieto.(c, 2) }
                or: { quieto.(c, 1) and: { q.odd } };
            // con nivel 6, redoble de bombo en el último tiempo de cada cuatro compases
            var redoble = capa.(c, 6) and: { (c % 4) == 1 } and: { q == 3 };
            if (calla.not) {
                if (redoble) {
                    4.do { |k| bombo.(b + (k * 0.25), c, k.linlin(0, 3, 0.6, 1), 6000, k.linexp(0, 3, 1, 1.26)) };
                } {
                    bombo.(b, c, 1, if (quieto.(c, 0)) { 450 } { 6000 });
                };
                nota.(b, \bk_retumbo, [\freq, 65.4, \amp, 0.18, \drive, 4 + (vivos[r] * 0.3), \dur, spb * 0.85]);
            };
        };
    };
};


// ═══ EL KIT DEL HARDCORE ═══════════════════════════════════════════════

160.do { |c|
    var b0 = c * 4;
    var r = c div: 8;
    // capa 0: hats cerrados en semicorcheas y abierto a contratiempo
    if ((c >= 4) and: { activo.(c, sacudidas).not } and: { quieto.(c, 0).not }) {
        16.do { |p|
            if ((p % 4) != 0) {
                nota.(b0 + (p * 0.25), \bk_hat_ind, [\amp, [0, 0.1, 0.15, 0.1][p % 4] * rrand(0.8, 1.2),
                    \decay, 0.035, \triturar, 0.2, \pan, rrand(-0.25, 0.25)]);
            };
        };
        4.do { |q| muestra.(b0 + q + 0.5, \hatA, [\amp, 3, \dur, 0.18, \rel, 0.05, \pan, 0.1]) };
    };
    // capa 1: palmas en el 2 y el 4; con nivel 3, también la caja
    if (capa.(c, 1)) {
        [1, 3].do { |q|
            muestra.(b0 + q, \palmas, [\amp, 0.7, \rev, 0.25]);
            nota.(b0 + q, \bk_palmas, [\amp, 0.25, \rev, 0.2]);
            if (nivel.(r) >= 3) { muestra.(b0 + q, \caja, [\amp, 3.1, \dur, 0.2]) };
        };
    };
    // capa 3: ride a contratiempo
    if (capa.(c, 3)) {
        4.do { |q| muestra.(b0 + q + 0.5, \ride, [\amp, 2.1, \dur, 0.4, \rel, 0.1, \pan, -0.2]) };
    };
    // capa 7: percusión del hardcore, a destiempo
    if (capa.(c, 7)) {
        [[3, \perc1, -0.4], [6, \perc2, 0.4], [11, \perc1, 0.3], [14, \perc2, -0.3]].do { |p|
            muestra.(b0 + (p[0] * 0.25), p[1], [\amp, 2.4, \pan, p[2], \dly, 0.15]);
        };
    };
};


// ═══ EL HOOVER ═════════════════════════════════════════════════════════

// Un compás del riff (cada compás toca su mitad). En los saltos grandes
// la nota llega deslizando, como los hoovers de rave.
hoover = { |c, corte, amp = 0.23, octava = 0|
    var mitad = (c % 2) * 16;
    riff.do { |r, i|
        if ((r[0] >= mitad) and: { r[0] < (mitad + 16) }) {
            var previo = riff.wrapAt(i - 1);
            var salta = (r[2] - previo[2]).abs >= 7;
            nota.((c * 4) + ((r[0] - mitad) * 0.25), \bk_hoover, [
                \freq, (r[2] + octava).midicps, \desde, if (salta) { (previo[2] + octava).midicps } { 0 },
                \deslizar, 0.06, \amp, amp, \dur, r[1] * 0.25 * spb * 0.8, \corte, corte, \rev, 0.1, \dly, 0.08
            ]);
        };
    };
};
// capa 2: el riff filtrado, que se abre a lo largo de la ronda; capa 3:
// abierto del todo. Capa 7: también una octava arriba. En el himno, calla.
160.do { |c|
    var enRonda = (c % 8) / 8;
    if (capa.(c, 2) and: { activo.(c, himno).not }) {
        var corte = if (nivel.(c div: 8) >= 3) { 3500 * (1 + (enRonda * 0.4)) } { 600 * (1 + (enRonda * 1.5)) };
        hoover.(c, corte, if (nivel.(c div: 8) >= 3) { 0.23 } { 0.2 });
        if (capa.(c, 7)) { hoover.(c, 5000, 0.1, 12) };
    };
};


// ═══ EL ACID QUE CHILLA ════════════════════════════════════════════════

chillar = { |c, corte, amp = 0.17|
    acido.do { |a, p|
        var previo = acido.wrapAt(p - 1);
        nota.((c * 4) + (p * 0.25), \bk_acido, [
            \freq, a[0].midicps, \desde, if (a[2] == 1) { previo[0].midicps } { 0 }, \deslizar, 0.06,
            \amp, amp, \dur, if (a[2] == 1) { 0.12 } { 0.07 }, \corte, corte, \res, 3.3, \envf, 4, \decay, 0.15,
            \acento, a[1], \drive, 4, \pan, (p * 0.7).sin * 0.3, \rev, 0.1, \dly, 0.15
        ]);
    };
};
// capa 4: el acid, que se abre a lo largo de cada ronda
160.do { |c|
    if (capa.(c, 4) and: { activo.(c, himno).not }) {
        chillar.(c, ((c % 8) / 7).linexp(0, 1, 300, 2200));
    };
};


// ═══ STABS ═════════════════════════════════════════════════════════════
// capa 5: el stab de rave cada dos compases y acordes a contratiempo.
// En el himno siguen los acordes del tema.
160.do { |c|
    var b0 = c * 4;
    var enHimno = activo.(c, himno);
    if (capa.(c, 5) or: { enHimno }) {
        if ((c % 2) == 0) { muestra.(b0, \stab, [\amp, 1.2, \velocidad, 0.944, \dur, 0.8, \rev, 0.3, \dly, 0.25]) };
        [0.5, 1.5, 2.5, 3.5].do { |q|
            (if (enHimno) { cual.(c)[1..3] } { [60, 63, 67] }).do { |n|
                nota.(b0 + q, \bk_stab, [\freq, (n + (if (enHimno) { 12 } { 0 })).midicps, \amp, 0.08, \dur, 0.06,
                    \corte, 3500, \pan, rrand(-0.3, 0.3), \rev, 0.15]);
            };
        };
    };
};


// ═══ EL HIMNO: EL TEMA, POR ÚLTIMA VEZ ═════════════════════════════════
// Dieciséis compases en el centro: el hoover canta el tema de Cartucho
// vivo en Do, con una octava abajo, y el bombo no para.
[96, 104].do { |desde|
    tema.do { |m|
        [[0, 0.2, 3500], [-12, 0.15, 2200]].do { |o|
            nota.((desde * 4) + (m[0] * 0.5), \bk_hoover, [\freq, (m[2] + o[0]).midicps, \amp, o[1],
                \dur, m[1] * 0.5 * spb * 0.9, \corte, o[2], \drive, 2.2, \rev, 0.2, \dly, 0.15]);
        };
    };
};
texto.(96 * 4, "  El tema de la primera partida, por última vez.");


// ═══ LAS SACUDIDAS ═════════════════════════════════════════════════════
// Dos compases en los que se para todo menos el suelo. Al volver, crash y
// golpe.
sacudidas.do { |s, k|
    nota.(s[0] * 4, \bk_temblor, [\amp, 0.2, \ataque, 0.01, \dur, 2 * 4 * spb, \rel, 0.3, \fuerza, 1]);
    nota.(s[0] * 4, \bk_portazo, [\amp, 0.35, \rev, 0.3]);
    muestra.((s[1] + 1) * 4, \crash, [\amp, 2, \dur, 1.4, \rel, 0.3, \rev, 0.2]);
    muestra.((s[1] + 1) * 4, \golpe, [\amp, 2.2, \velocidad, 0.944, \dur, 0.9, \rev, 0.3]);
    texto.(s[0] * 4, "  SACUDIDA.");
};
dice.((46 * 4) + 4, \vMiedo, 1.5, "¿Tienes miedo?");
// «¿Tie-tie-tie-tienes miedo?»
3.do { |k| muestra.((142 * 4) + 4 + (k * 0.25), \vMiedo, [\amp, 1.5, \dur, 0.1, \rel, 0.01] ++ demonio) };
dice.((142 * 4) + 4.75, \vMiedo, 1.5, "¿Tie-tie-tie-tienes miedo?");


// ═══ EMPIEZA: EL BOMBO, SIN AVISAR ═════════════════════════════════════

texto.(0, "\n[0:00]  TEMBLOR");
texto.(0, "ÚLTIMA RONDA: % vivos y % de fogueo. El búnker tiembla.".format(
    cargador.occurrencesOf(\vivo), cargador.occurrencesOf(\fogueo)));
dice.(4, \vUltima, 1.5, "Última ronda.");


// ═══ LA CERRADURA ══════════════════════════════════════════════════════

// En la última ronda, el temblor más fuerte; cuando se para el bombo, la
// cerradura salta.
nota.(152 * 4, \bk_temblor, [\amp, 0.15, \ataque, 2, \dur, 8 * 4 * spb, \rel, 4, \fuerza, 1]);
nota.(160 * 4, \bk_portazo, [\amp, 0.5, \rev, 0.4]);
nota.((160 * 4) + 0.15, \bk_metal, [\freq, 620, \amp, 0.16, \decay, 0.5, \rev, 0.35]);
nota.((160 * 4) + 0.3, \bk_metal, [\freq, 240, \amp, 0.18, \decay, 1.2, \sucio, 0.2, \rev, 0.4]);
nota.((160 * 4) + 0.3, \bk_corredera, [\amp, 0.3, \tono, 0.55, \rev, 0.3]);
texto.(160 * 4, "  La cerradura de la puerta cede.");
texto.(163 * 4, "  El polvo cae. Silencio.");


// ═══ A SONAR ═══════════════════════════════════════════════════════════

// Si se toca como sesión, aquí arranca La salida: la cerradura ya ha cedido.
h[\encadenar].(164 * 4);

bk[\sonar].((
    nombre: "TEMBLOR", modo: modo, tempo: tempo, salida: salida, volumen: volumen,
    archivo: archivo, compases: 164, cola: 5, bombeo: 0.8, saturacion: 0.15,
    muestras: muestras, ev: h[\ev]
));
)
