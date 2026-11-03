// ═══════════════════════════════════════════════════════════════════════
//  EL BÚNKER · instrumentos y motor compartidos
//
//  Este archivo no se toca para tocar: lo cargan los temas
//  (cartucho_vivo.scd, doble_o_nada.scd...) y también los sueltos, que no
//  son del set (en_fase.scd). Así todos suenan como el mismo set, y si
//  cambias aquí un instrumento cambia en todos los temas.
//
//  Devuelve un Event con:
//    defs          los SynthDefs (todo UGens del núcleo: sin sc3-plugins)
//    tema          el leitmotiv del búnker, en Fa menor, frases en 3-3-2
//    acordes       Fam · Reb · Mibm · Solb, los acordes del leitmotiv
//    temaMayor     el leitmotiv en La bemol mayor
//    acordesMayor  Lab · Mib · Fam · Reb
//    herramientas  .(tempo) → funciones para escribir un tema
//    sonar         .(cfg)   → lo toca en directo o lo exporta a WAV
// ═══════════════════════════════════════════════════════════════════════

(
var envios, defs, destino, mensaje, herramientas, sonar, siguienteTema;

// Envíos a reverb y delay, compartidos por todos los instrumentos.
envios = { |sig|
    Out.ar(\revBus.kr(0), sig * \rev.kr(0));
    Out.ar(\dlyBus.kr(0), sig * \dly.kr(0));
};

defs = [

    // ── Percusión ──────────────────────────────────────────────────────

    // Bombo: seno con barrido de tono, clic de ataque y saturación.
    // Además escribe una envolvente en el bus de sidechain para que el
    // resto de la mezcla se agache con cada golpe.
    SynthDef(\bk_bombo, { |out = 0, sc = 0, amp = 0.8, drive = 1.6, decay = 0.42, freq = 47, clic = 0.4|
        var env = EnvGen.ar(Env.perc(0.001, decay, 1, -6), doneAction: 2);
        var tono = freq * EnvGen.ar(Env([3.6, 1.45, 1], [0.012, 0.09], \exp));
        var cuerpo = SinOsc.ar(tono, 0.5pi) * env;
        var chasquido = HPF.ar(WhiteNoise.ar, 2500) * EnvGen.ar(Env.perc(0.0003, 0.007)) * clic;
        var sig = ((cuerpo + chasquido) * drive).tanh * amp;
        Out.ar(out, sig ! 2);
        Out.ar(sc, EnvGen.ar(Env([0, 1, 1, 0], [0.002, 0.04, 0.22], [0, 0, -3])));
    }),

    // Rumble: la cola grave que rueda detrás del bombo.
    SynthDef(\bk_rumble, { |out = 0, freq = 43.65, amp = 0.3, dur = 0.28|
        var env = EnvGen.ar(Env([0, 1, 0], [0.05, dur], [2, -3]), doneAction: 2);
        var sig = SinOsc.ar(freq) + (BPF.ar(BrownNoise.ar, freq * 2, 0.4) * 4);
        sig = LPF.ar((sig * 1.5).tanh, 150) * env * amp;
        sig = sig ! 2;
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Hi-hat metálico, a lo 808: seis pulsos inarmónicos más ruido.
    SynthDef(\bk_hat, { |out = 0, amp = 0.08, decay = 0.05, tono = 9000, pan = 0|
        var metal = Mix(Pulse.ar([205.3, 304.4, 369.6, 522.7, 540.0, 800.0] * 1.6, 0.5)) * 0.2;
        var sig = BPF.ar(metal + WhiteNoise.ar(0.4), tono, 0.7);
        sig = HPF.ar(sig, 6500) * EnvGen.ar(Env.perc(0.001, decay, 1, -8), doneAction: 2);
        sig = Pan2.ar(sig * amp * 13, pan);
        Out.ar(out, sig);
    }),

    // Ride con campana.
    SynthDef(\bk_ride, { |out = 0, amp = 0.05, decay = 0.7, pan = 0.25|
        var metal = Mix(Pulse.ar([328.4, 487.1, 591.3, 836.3, 864.0, 1280.0] * 2.1, 0.5)) * 0.2;
        var campana = Ringz.ar(Impulse.ar(0), [3220, 4710, 6130], 0.5).sum * 0.08;
        var sig = HPF.ar(BPF.ar(metal, 7500, 1.2) + campana, 4000);
        sig = sig * EnvGen.ar(Env.perc(0.002, decay, 1, -5), doneAction: 2);
        sig = Pan2.ar(sig * amp * 9, pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Palmas: cuatro ráfagas de ruido y una cola.
    SynthDef(\bk_palmas, { |out = 0, amp = 0.3, pan = 0|
        var env = EnvGen.ar(Env(
            [0, 1, 0, 0.8, 0, 0.6, 0, 0.45, 0],
            [0.001, 0.008, 0.001, 0.008, 0.001, 0.008, 0.001, 0.2], -4), doneAction: 2);
        var sig = (BPF.ar(WhiteNoise.ar, 1250, 0.7) * 2.5) + (HPF.ar(WhiteNoise.ar, 3000) * 0.3);
        sig = Pan2.ar((sig * env * amp * 3.5).tanh, pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Caja, para los redobles de los builds.
    SynthDef(\bk_caja, { |out = 0, amp = 0.2, tono = 190, decay = 0.14, pan = 0|
        var cuerpo = SinOsc.ar(tono * EnvGen.ar(Env([1.5, 1], [0.03]))) * EnvGen.ar(Env.perc(0.001, 0.07));
        var ruido = BPF.ar(WhiteNoise.ar, 3800, 1.3) * EnvGen.ar(Env.perc(0.001, decay, 1, -5), doneAction: 2);
        var sig = Pan2.ar(((cuerpo * 0.6) + ruido) * amp * 3, pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Tom tribal.
    SynthDef(\bk_tom, { |out = 0, freq = 140, amp = 0.2, decay = 0.25, pan = 0, drive = 1.3|
        var env = EnvGen.ar(Env.perc(0.001, decay, 1, -5), doneAction: 2);
        var golpe = BPF.ar(WhiteNoise.ar, freq * 3, 0.5) * EnvGen.ar(Env.perc(0.001, 0.02));
        var sig = SinOsc.ar(freq * EnvGen.ar(Env([1.8, 1], [0.05], -4))) + golpe;
        sig = Pan2.ar((sig * drive).tanh * env * amp * 3, pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Metal oxidado: resonadores inarmónicos golpeados. Con  sucio  se
    // trituran (baja resolución y frecuencia de muestreo).
    SynthDef(\bk_metal, { |out = 0, freq = 500, amp = 0.1, decay = 0.25, pan = 0, sucio = 0, srate = 5000|
        var sig = Klank.ar(`[
            [1, 2.31, 3.87, 5.13, 6.92, 9.41],
            [1, 0.7, 0.55, 0.4, 0.3, 0.2],
            [1, 0.8, 0.6, 0.5, 0.35, 0.2]
        ], Impulse.ar(0), freq, 0, decay);
        var triturado = Latch.ar(sig, Impulse.ar(srate)).round(0.1);
        sig = (sig * (1 - sucio)) + (triturado * sucio);
        sig = (sig * 2).tanh * EnvGen.ar(Env.perc(0.001, (decay * 1.3) + 0.05), doneAction: 2);
        sig = Pan2.ar(sig * amp * 3, pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // ── Bajos y sintes ─────────────────────────────────────────────────

    // Bajo rodante: seno para el peso y sierras para el mordisco.
    SynthDef(\bk_bajo, { |out = 0, freq = 43.65, amp = 0.4, dur = 0.09, corte = 700, res = 0.35, drive = 2|
        var env = EnvGen.ar(Env([0, 1, 0.8, 0], [0.002, dur, 0.03], -3), doneAction: 2);
        var fenv = EnvGen.ar(Env([3, 1], [0.07], -4));
        var sig = (SinOsc.ar(freq) * 0.9) + (Saw.ar(freq * [1, 1.007]).sum * 0.35);
        sig = RLPF.ar(sig, (corte * fenv).clip(40, 16000), res);
        sig = ((sig * drive).tanh * env * amp) ! 2;
        Out.ar(out, sig);
    }),

    // Acid a lo 303: sierra o cuadrada por un filtro Moog de 4 polos con
    // resonancia, envolvente de filtro, acentos y portamento (desde).
    SynthDef(\bk_acido, { |out = 0, freq = 65.4, desde = 0, deslizar = 0.07, amp = 0.2, dur = 0.1,
            corte = 400, res = 3.2, envf = 4, decay = 0.2, acento = 0, drive = 2, onda = 0, pan = 0|
        var f = Select.kr(desde > 0, [freq, XLine.kr(desde.max(20), freq, deslizar)]);
        var osc = XFade2.ar(Saw.ar(f), Pulse.ar(f, 0.5), (onda * 2) - 1);
        var fenv = EnvGen.ar(Env.perc(0.003, decay, 1, -4));
        var env = EnvGen.ar(Env([0, 1, 1, 0], [0.003, dur, 0.015]), doneAction: 2);
        var cf = (corte * (1 + (fenv * envf * (1 + acento)))).clip(30, 16000);
        var sig = MoogFF.ar(osc, cf, res);
        sig = (sig * drive * (1 + (acento * 0.6))).tanh;
        sig = LPF.ar(sig, 9000);
        sig = Pan2.ar(sig * env * amp * (1 + (acento * 0.3)), pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Arpegio hipnótico: dos sierras y un pulso por un paso bajo resonante
    // con envolvente de filtro.
    SynthDef(\bk_arp, { |out = 0, freq = 349, amp = 0.1, dur = 0.12, corte = 1200, res = 0.22, envf = 2.5, pan = 0|
        var env = EnvGen.ar(Env.perc(0.002, dur + 0.06, 1, -4), doneAction: 2);
        var fenv = EnvGen.ar(Env([envf, 1], [0.08], -3));
        var osc = (Saw.ar(freq * [1, 1.005]).sum * 0.4) + Pulse.ar(freq, 0.3, 0.25);
        var sig = RLPF.ar(osc, (corte * fenv).clip(60, 16000), res);
        sig = Pan2.ar((sig * 1.6).tanh * env * amp * 5, pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Stab de acorde: tres sierras por nota con un filtro que se cierra.
    SynthDef(\bk_stab, { |out = 0, freq = 261.6, amp = 0.1, dur = 0.12, corte = 3000, pan = 0|
        var env = EnvGen.ar(Env.perc(0.003, dur + 0.15, 1, -6), doneAction: 2);
        var fenv = EnvGen.ar(Env([2.5, 1], [0.1], -4));
        var sig = Saw.ar(freq * [-0.1, 0, 0.1].midiratio).sum * 0.4;
        sig = RLPF.ar(sig, (corte * fenv).clip(80, 16000), 0.3);
        sig = Pan2.ar((sig * 1.5).tanh * env * amp * 3, pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Lead grande: siete sierras desafinadas abiertas en estéreo.
    SynthDef(\bk_lead, { |out = 0, freq = 523, amp = 0.08, dur = 0.5, corte = 4000, ataque = 0.01|
        var env = EnvGen.ar(Env([0, 1, 0.75, 0], [ataque, dur, 0.4], [2, -1, -4]), doneAction: 2);
        var desafine = [-0.14, -0.08, -0.03, 0, 0.03, 0.08, 0.14].midiratio;
        var sig = Saw.ar(freq * desafine * LFNoise1.kr(2 ! 7).range(0.998, 1.002));
        sig = Splay.ar(sig, 0.9) + (Pulse.ar(freq * 0.5, 0.5, 0.15) ! 2);
        sig = LPF.ar(sig, corte.clip(100, 16000)) * env * amp * 4.5;
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Pad oscuro, una nota por sinte.
    SynthDef(\bk_pad, { |out = 0, freq = 220, amp = 0.05, dur = 3, ataque = 1, rel = 2, corte = 1400|
        var env = EnvGen.ar(Env([0, 1, 1, 0], [ataque, dur, rel], [1, 0, -3]), doneAction: 2);
        var sig = Saw.ar(freq * [-0.11, -0.05, 0, 0.04, 0.1].midiratio);
        sig = Splay.ar(sig, 1);
        sig = LPF.ar(sig, corte * SinOsc.kr(0.13, Rand(0, 6.28)).range(0.6, 1.3));
        sig = sig * env * amp * 3;
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Dron del búnker: sierras graves que baten, filtro que respira y polvo.
    SynthDef(\bk_dron, { |out = 0, freq = 43.65, amp = 0.15, dur = 10, ataque = 4, rel = 4, corte = 320, polvo = 0.15|
        var env = EnvGen.ar(Env([0, 1, 1, 0], [ataque, dur, rel], \sin), doneAction: 2);
        var sig = Saw.ar(freq * [1, 1.004, 2.003, 2.996]) * [1, 1, 0.5, 0.25];
        sig = Splay.ar(sig, 0.7);
        sig = RLPF.ar(sig, corte * LFNoise2.kr(0.15 ! 2).exprange(0.6, 1.8), 0.5);
        sig = (sig * 2).tanh * 0.6;
        sig = sig + (HPF.ar(Dust2.ar([6, 8]), 1500) * polvo);
        sig = sig * env * amp;
        Out.ar(out, sig);
        envios.(sig);
    }),

    // ── El hospital ────────────────────────────────────────────────────

    // Pitido del monitor cardíaco. Con un  dur  largo es la línea plana.
    SynthDef(\bk_pitido, { |out = 0, freq = 1046.5, amp = 0.05, dur = 0.09, ataque = 0.003, rel = 0.02, pan = 0|
        var env = EnvGen.ar(Env([0, 1, 1, 0], [ataque, dur, rel]), doneAction: 2);
        var sig = LPF.ar(SinOsc.ar(freq) + Pulse.ar(freq, 0.5, 0.08), 5000);
        sig = Pan2.ar(sig * env * amp, pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Latido: un golpe sordo y grave.
    SynthDef(\bk_latido, { |out = 0, amp = 0.4, freq = 52|
        var env = EnvGen.ar(Env.perc(0.004, 0.2, 1, -5), doneAction: 2);
        var sig = SinOsc.ar(freq * EnvGen.ar(Env([2, 1], [0.04], -4))) + (LPF.ar(BrownNoise.ar, 180) * 0.4);
        sig = ((sig * 1.4).tanh * env * amp) ! 2;
        Out.ar(out, sig);
    }),

    // Desfibrilador cargando: un silbido que sube y tiembla cada vez más rápido.
    SynthDef(\bk_carga, { |out = 0, amp = 0.05, dur = 6, desde = 349.2, hasta = 2793.8|
        var f = EnvGen.ar(Env([desde, hasta], [dur], \exp));
        var temblor = SinOsc.ar(EnvGen.ar(Env([5, 28], [dur], \exp))).range(0.4, 1);
        var vol = EnvGen.ar(Env([0, 1, 0], [dur, 0.02], [3, -4]), doneAction: 2);
        var sig = (SinOsc.ar(f) + (Saw.ar(f * 1.002) * 0.15)) * temblor * vol * amp;
        sig = LPF.ar(sig, 7000) ! 2;
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Descarga del desfibrilador: zumbido eléctrico y golpe en el pecho.
    SynthDef(\bk_choque, { |out = 0, amp = 0.6|
        var zumbido = Pulse.ar([97, 103] * EnvGen.ar(Env([3, 1], [0.15], \exp)), 0.3)
            + (BPF.ar(WhiteNoise.ar([1, 1]), 3500, 0.8) * 1.5);
        var golpe = SinOsc.ar(EnvGen.ar(Env([140, 45], [0.12], \exp))) * EnvGen.ar(Env.perc(0.001, 0.4, 1, -4));
        var sig = (zumbido * EnvGen.ar(Env.perc(0.001, 0.22, 1, -3)) * 0.6) + (golpe ! 2);
        sig = (sig * 2.5).tanh * amp;
        sig = sig * EnvGen.ar(Env([1, 1, 0], [0.45, 0.05]), doneAction: 2);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // ── La escopeta ────────────────────────────────────────────────────

    // Corredera: un «chk». Dos seguidos montan el arma.
    SynthDef(\bk_corredera, { |out = 0, amp = 0.35, tono = 1, pan = 0|
        var metal = Klank.ar(`[[1150, 2380, 3720, 5210], [1, 0.6, 0.5, 0.3], [0.07, 0.05, 0.04, 0.03]], Impulse.ar(0), tono);
        var ruido = BPF.ar(WhiteNoise.ar, 2600 * tono, 0.9) * EnvGen.ar(Env.perc(0.001, 0.045, 1, -6));
        var golpe = SinOsc.ar(170 * tono) * EnvGen.ar(Env.perc(0.001, 0.035));
        var sig = ((metal * 0.5) + (ruido * 1.2) + (golpe * 0.5)) * amp;
        sig = sig * EnvGen.ar(Env([1, 1, 0], [0.12, 0.02]), doneAction: 2);
        sig = Pan2.ar((sig * 1.5).tanh, pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Disparo: chasquido, cuerpo de ruido y un bum que cae de tono.
    // Con la sierra:  tono  más grave y  drive  más alto.
    SynthDef(\bk_disparo, { |out = 0, amp = 0.6, pan = 0, tono = 1, drive = 2.5|
        var grieta = HPF.ar(WhiteNoise.ar, 900) * EnvGen.ar(Env.perc(0.0005, 0.11, 1, -8));
        var cuerpo = LPF.ar(WhiteNoise.ar, 1800) * EnvGen.ar(Env.perc(0.001, 0.45, 1, -5));
        var bum = SinOsc.ar(EnvGen.ar(Env([160, 62, 34] * tono, [0.03, 0.45], \exp))) * EnvGen.ar(Env.perc(0.001, 0.9, 1, -4));
        var sig = (grieta * 0.9) + (cuerpo * 0.7) + (bum * 1.1);
        sig = (sig * drive).tanh * amp;
        sig = sig * EnvGen.ar(Env([1, 1, 0], [1.0, 0.05]), doneAction: 2);
        sig = Pan2.ar(sig, pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Clic en seco: el cartucho era de fogueo.
    SynthDef(\bk_clic, { |out = 0, amp = 0.25, pan = 0|
        var metal = Klank.ar(`[[2900, 4100, 6300], [1, 0.6, 0.4], [0.025, 0.02, 0.015]], Impulse.ar(0));
        var sig = metal + (HPF.ar(WhiteNoise.ar, 4000) * EnvGen.ar(Env.perc(0.0005, 0.008)));
        sig = sig * EnvGen.ar(Env([1, 1, 0], [0.06, 0.01]), doneAction: 2);
        sig = Pan2.ar(sig * amp, pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Sierra de mano: una pasada (de ida o de vuelta) sobre el cañón.
    SynthDef(\bk_sierra, { |out = 0, amp = 0.15, dur = 0.2, desde = 1800, hasta = 3200, pan = 0|
        var env = EnvGen.ar(Env([0, 1, 1, 0], [0.02, dur, 0.03], [2, 0, -2]), doneAction: 2);
        var f = Line.ar(desde, hasta, dur);
        var dientes = LFPulse.ar(Line.ar(90, 140, dur), 0, 0.3);
        var sig = BPF.ar(WhiteNoise.ar, f, 0.4) * (0.5 + (dientes * 0.8));
        sig = sig + (CombC.ar(sig, 0.01, 4 / f, 0.05) * 0.3);
        sig = Pan2.ar(sig * env * amp * 3, pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // ── La fábrica: el búnker industrial ──────────────────────────────

    // La puerta del búnker: chapa que cruje al abrirse y un golpe al final.
    SynthDef(\bk_puerta, { |out = 0, amp = 0.2, dur = 2.5|
        var crujido = EnvGen.kr(Env([0.9, 1.15, 1.0], [dur * 0.6, dur * 0.4], \sin));
        var roce = BPF.ar(PinkNoise.ar([1, 1]), 600, 0.8) * LFNoise1.kr(18).range(0.2, 1)
            * EnvGen.ar(Env([0, 1, 1, 0], [0.2, dur, 0.3]));
        var chapa = Klank.ar(`[[183, 377, 512, 799, 1203], [1, 0.6, 0.4, 0.3, 0.2], [0.8, 0.6, 0.5, 0.4, 0.3]],
            roce * 0.02, crujido);
        var golpe = SinOsc.ar(58) * EnvGen.ar(Env([0, 0, 1, 0], [dur, 0.005, 0.7], [0, 0, -4]));
        var sig = ((chapa * 2).tanh * 0.6) + (golpe ! 2);
        sig = sig * EnvGen.ar(Env([1, 1, 0], [dur + 0.8, 0.05]), doneAction: 2) * amp;
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Portazo: la puerta blindada cerrándose. Golpe grave, chapa que
    // resuena mucho rato y polvo. Es el impacto de los drops industriales.
    SynthDef(\bk_portazo, { |out = 0, amp = 0.7|
        var golpe = SinOsc.ar(EnvGen.ar(Env([120, 40], [0.25], \exp))) * EnvGen.ar(Env.perc(0.001, 1.2, 1, -4));
        var chapa = Klank.ar(`[[97, 211, 343, 512, 788, 1123], [1, 0.8, 0.6, 0.5, 0.3, 0.2], [2.5, 2, 1.6, 1.2, 0.9, 0.6]],
            Impulse.ar(0) * 0.3);
        var polvo = LPF.ar(WhiteNoise.ar([1, 1]), 2500) * EnvGen.ar(Env.perc(0.001, 0.3, 1, -6));
        var sig = (golpe ! 2) + ((chapa * 0.6) ! 2) + (polvo * 0.6);
        sig = (sig * 2.5).tanh * amp;
        sig = sig * EnvGen.ar(Env([1, 1, 0], [2.5, 0.1]), doneAction: 2);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Bombo industrial: barrido de tono muy rápido, saturación y plegado
    // de onda (pliegue) para que raspe.
    SynthDef(\bk_bombo_ind, { |out = 0, sc = 0, amp = 0.7, freq = 51.9, decay = 0.28, drive = 5, pliegue = 0.2|
        var tono = freq * EnvGen.ar(Env([7, 2, 1], [0.008, 0.05], [-5, -3]));
        var env = EnvGen.ar(Env([0, 1, 0.7, 0], [0.0005, 0.04, decay], [0, -2, -5]), doneAction: 2);
        var cuerpo = SinOsc.ar(tono, 0.5pi) * env;
        var golpe = HPF.ar(WhiteNoise.ar, 1500) * EnvGen.ar(Env.perc(0.0005, 0.012)) * 0.6;
        var sig = ((cuerpo + golpe) * drive).tanh;
        sig = ((sig * (1 + (pliegue * 3))).fold2(1) * pliegue) + (sig * (1 - pliegue));
        sig = LPF.ar(sig, 9000) * amp;
        Out.ar(out, sig ! 2);
        Out.ar(sc, EnvGen.ar(Env([0, 1, 1, 0], [0.002, 0.03, 0.2], [0, 0, -3])));
    }),

    // Retumbo: el bombo pasado por una sala enorme, saturado y filtrado.
    // Se agacha con el siguiente bombo, así que rueda.
    SynthDef(\bk_retumbo, { |out = 0, freq = 69.3, amp = 0.4, drive = 4, dur = 0.42|
        var golpe = (SinOsc.ar(freq * EnvGen.ar(Env([3, 1], [0.03], -4))) * EnvGen.ar(Env.perc(0.001, 0.12)))
            + (LPF.ar(WhiteNoise.ar, 400) * EnvGen.ar(Env.perc(0.001, 0.05)) * 0.5);
        var sala = FreeVerb.ar(golpe, 1, 0.95, 0.2);
        var sig = LPF.ar((sala * drive * 8).tanh, 180);
        sig = HPF.ar(sig, 28) * EnvGen.ar(Env([0, 1, 1, 0], [0.02, dur, 0.08]), doneAction: 2) * amp;
        Out.ar(out, sig ! 2);
    }),

    // Caja industrial: ruido saturado y triturado.
    SynthDef(\bk_caja_ind, { |out = 0, amp = 0.3, decay = 0.25, tono = 180, triturar = 0.5, pan = 0|
        var ruido = WhiteNoise.ar * EnvGen.ar(Env.perc(0.001, decay, 1, -4));
        var cuerpo = SinOsc.ar(tono * EnvGen.ar(Env([2, 1], [0.02]))) * EnvGen.ar(Env.perc(0.001, 0.06));
        var sig = (BPF.ar(ruido, 2500, 1.5) * 2) + (cuerpo * 0.8);
        sig = (sig * 4).tanh;
        sig = (sig * (1 - triturar)) + (Latch.ar(sig, Impulse.ar(6000)).round(0.15) * triturar);
        sig = HPF.ar(sig, 150) * EnvGen.ar(Env([1, 1, 0], [decay, 0.02]), doneAction: 2);
        sig = Pan2.ar(sig * amp, pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Hi-hat industrial: ruido y metal, triturados.
    SynthDef(\bk_hat_ind, { |out = 0, amp = 0.1, decay = 0.05, triturar = 0.3, pan = 0|
        var metal = Mix(Pulse.ar([310, 457, 593, 811, 1057, 1393] * 2.3, 0.5)) * 0.15;
        var sig = HPF.ar(WhiteNoise.ar + metal, 6000);
        sig = (sig * (1 - triturar)) + (Latch.ar(sig, Impulse.ar(9000)).round(0.25) * triturar);
        sig = HPF.ar(sig, 5000) * EnvGen.ar(Env.perc(0.0008, decay, 1, -6), doneAction: 2);
        sig = Pan2.ar((sig * 2).tanh * amp * 2, pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Pistón hidráulico: «pssh-CLANK». Primero el silbido y luego el golpe.
    SynthDef(\bk_piston, { |out = 0, amp = 0.2, silbido = 0.12, pan = 0|
        var aire = HPF.ar(WhiteNoise.ar, 3000) * EnvGen.ar(Env([0, 1, 0], [0.01, silbido], [2, -3]));
        var chapa = Klank.ar(`[[420, 1130, 1870, 2650], [1, 0.6, 0.4, 0.3], [0.15, 0.1, 0.08, 0.05]], Impulse.ar(0) * 0.5);
        var golpe = DelayN.ar((chapa * 0.5) + (SinOsc.ar(80) * EnvGen.ar(Env.perc(0.001, 0.08)) * 0.6), 0.5, silbido);
        var sig = ((aire * 0.4) + golpe) * 2;
        sig = sig.tanh * amp * EnvGen.ar(Env([1, 1, 0], [silbido + 0.25, 0.02]), doneAction: 2);
        sig = Pan2.ar(sig, pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // FM metálica: una portadora modulada con una relación inarmónica.
    // El índice cae con el tiempo: empieza chirriando y se apaga en metal.
    // Sirve para stabs, para la sierra circular y para el tema corrompido.
    SynthDef(\bk_fm, { |out = 0, freq = 138.6, amp = 0.1, dur = 0.15, ratio = 1.41, indice = 6,
            drive = 3, corte = 4000, desliza = 1, pan = 0|
        var f = freq * EnvGen.kr(Env([desliza, 1], [dur], \exp));
        var ienv = EnvGen.ar(Env([indice, indice * 0.15], [dur + 0.1], -4));
        var mod = SinOsc.ar(f * ratio) * f * ratio * ienv;
        var car = SinOsc.ar(f + mod) + (SinOsc.ar((f * 1.007) + (mod * 0.9)) * 0.7);
        var env = EnvGen.ar(Env([0, 1, 0.6, 0], [0.002, dur, 0.15], [0, -2, -4]), doneAction: 2);
        var sig = LPF.ar((car * drive).tanh, corte) * env * amp;
        sig = Pan2.ar(sig, pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Sirena de alarma: sube y baja, y da vueltas por el estéreo.
    SynthDef(\bk_sirena, { |out = 0, amp = 0.06, dur = 4, desde = 600, hasta = 1200, ciclo = 1.2|
        var f = LFTri.kr(1 / ciclo, -1).range(desde, hasta);
        var vol = EnvGen.ar(Env([0, 1, 1, 0], [0.3, dur, 0.5]), doneAction: 2);
        var sig = LPF.ar((Saw.ar(f) * 0.4) + (Pulse.ar(f * 1.005, 0.4) * 0.4), 3500);
        sig = Pan2.ar((sig * 2).tanh * vol * amp, SinOsc.kr(0.3) * 0.4);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Zumbido de máquina: la red eléctrica, un motor y un traqueteo.
    SynthDef(\bk_maquina, { |out = 0, amp = 0.1, dur = 8, ataque = 2, rel = 2, red = 69.3, traqueteo = 0.3|
        var zumbido = Mix(SinOsc.ar(red * [1, 2, 3, 4, 6], 0, [1, 0.5, 0.35, 0.2, 0.1]));
        var motor = LPF.ar(Saw.ar(red * 0.5 * LFNoise1.kr(0.5).range(0.98, 1.02)), 300) * 0.4;
        var ruido = BPF.ar(WhiteNoise.ar, 2500, 0.3) * LFPulse.ar(red / 4, 0, 0.2) * traqueteo;
        var env = EnvGen.ar(Env([0, 1, 1, 0], [ataque, dur, rel], [2, 0, -2]), doneAction: 2);
        var sig = (((zumbido * 0.3) + motor + ruido) * 1.5).tanh * env * amp;
        sig = Pan2.ar(sig, 0);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Horno: un rugido de ruido que late a corcheas, con un grave debajo.
    SynthDef(\bk_horno, { |out = 0, amp = 0.1, dur = 1.7, pulso = 4.73|
        var llama = LPF.ar(BrownNoise.ar([1, 1]), LFNoise2.kr(3).range(400, 1200)) * 2;
        var latido = LFPulse.kr(pulso, 0, 0.5).lag(0.01).range(0.4, 1);
        var grave = SinOsc.ar(55) * 0.3;
        var env = EnvGen.ar(Env([0, 1, 1, 0], [0.05, dur, 0.1]), doneAction: 2);
        var sig = ((llama + grave) * latido * 1.5).tanh * env * amp;
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Bajo industrial: pulsos saturados con un paso bajo que se cierra.
    SynthDef(\bk_bajo_ind, { |out = 0, freq = 69.3, amp = 0.3, dur = 0.08, corte = 400, drive = 6|
        var env = EnvGen.ar(Env([0, 1, 0.6, 0], [0.002, dur, 0.04], [0, -2, -4]), doneAction: 2);
        var sig = (Pulse.ar(freq * [1, 1.01], 0.4).sum * 0.5) + (SinOsc.ar(freq) * 0.8);
        sig = RLPF.ar((sig * drive).tanh, (corte * EnvGen.ar(Env([3, 1], [0.05]))).clip(40, 16000), 0.4);
        sig = ((sig * 1.5).tanh * env * amp) ! 2;
        Out.ar(out, sig);
    }),

    // Apagón: todo cae de tono hasta pararse, y salta el diferencial.
    SynthDef(\bk_apagon, { |out = 0, amp = 0.3, dur = 3.5|
        var caida = EnvGen.ar(Env([1, 0.05], [dur], \exp));
        var sig = (Saw.ar([69.3, 69.7, 138.6, 207.9] * caida).sum * 0.25) + (LPF.ar(WhiteNoise.ar, 2000 * caida) * 0.3);
        var clonc = DelayN.ar(Klank.ar(`[[90, 230, 470], [1, 0.5, 0.3], [0.4, 0.3, 0.2]], Impulse.ar(0) * 0.4), dur + 0.2, dur);
        sig = LPF.ar(sig, (4000 * caida) + 60);
        sig = ((sig * 2).tanh * EnvGen.ar(Env([1, 1, 0], [dur, 0.2]))) + clonc;
        sig = (sig * amp * EnvGen.ar(Env([1, 1, 0], [dur + 1, 0.05]), doneAction: 2)) ! 2;
        Out.ar(out, sig);
        envios.(sig);
    }),

    // ── El ordenador: electro, 808 y cosas raras ──────────────────────

    // Bombo 808: un seno largo afinado, con barrido y saturación grosera.
    SynthDef(\bk_808bombo, { |out = 0, sc = 0, amp = 0.7, freq = 43.65, decay = 0.9, drive = 2, tono = 1|
        var penv = EnvGen.ar(Env([4 * tono, 1.3, 1], [0.005, 0.06], [-4, -3]));
        var env = EnvGen.ar(Env([0, 1, 0.8, 0], [0.001, 0.05, decay], [0, -1, -4]), doneAction: 2);
        var sig = SinOsc.ar(freq * penv, 0.5pi) * env;
        sig = sig + (HPF.ar(WhiteNoise.ar, 3000) * EnvGen.ar(Env.perc(0.0003, 0.004)) * 0.3);
        sig = (sig * drive).tanh * amp;
        Out.ar(out, sig ! 2);
        Out.ar(sc, EnvGen.ar(Env([0, 1, 1, 0], [0.002, 0.04, 0.2], [0, 0, -3])));
    }),

    // Caja 808: dos senos y un siseo de ruido.
    SynthDef(\bk_808caja, { |out = 0, amp = 0.3, tono = 1, decay = 0.2, ruido = 0.6, pan = 0|
        var cuerpo = (SinOsc.ar(185 * tono) + (SinOsc.ar(330 * tono) * 0.6)) * EnvGen.ar(Env.perc(0.001, 0.09, 1, -4));
        var siseo = HPF.ar(WhiteNoise.ar, 1800) * EnvGen.ar(Env.perc(0.001, decay, 1, -4)) * ruido;
        var sig = ((cuerpo * 0.7) + siseo) * 1.8;
        sig = sig.tanh * EnvGen.ar(Env([1, 1, 0], [decay + 0.05, 0.01]), doneAction: 2);
        sig = Pan2.ar(sig * amp, pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Cencerro 808: dos pulsos desafinados entre sí, por un paso banda.
    SynthDef(\bk_cencerro, { |out = 0, amp = 0.12, tono = 1, pan = 0|
        var env = EnvGen.ar(Env([0, 1, 0.3, 0], [0.001, 0.03, 0.25], [0, -3, -4]), doneAction: 2);
        var osc = Pulse.ar([540, 800] * tono, 0.5).sum * 0.5;
        var sig = (BPF.ar(osc, 2640 * tono, 1.2) * 3) + BPF.ar(osc, 800 * tono, 0.8);
        sig = Pan2.ar((sig * 1.5).tanh * env * amp, pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Bajo de goma: cada nota cae una octava (salto) en 35 ms, «boing».
    SynthDef(\bk_goma, { |out = 0, freq = 87.3, amp = 0.3, dur = 0.12, salto = 12, corte = 900, res = 0.3, drive = 3|
        var f = freq * EnvGen.kr(Env([salto.midiratio, 1], [0.035], -6));
        var env = EnvGen.ar(Env([0, 1, 0.7, 0], [0.002, dur, 0.03], [0, -2, -4]), doneAction: 2);
        var osc = (Pulse.ar(f, 0.3) * 0.6) + (Saw.ar(f * 1.005) * 0.4) + (SinOsc.ar(f) * 0.6);
        var sig = RLPF.ar(osc, (corte * EnvGen.ar(Env([4, 1], [0.08], -4))).clip(40, 16000), res);
        sig = ((sig * drive).tanh * env * amp) ! 2;
        Out.ar(out, sig);
    }),

    // Lead de sincronía dura: un diente de sierra esclavo que barre por
    // encima del maestro. Chilla.
    SynthDef(\bk_sync, { |out = 0, freq = 349, amp = 0.1, dur = 0.2, barrido = 3, velocidad = 0.15, corte = 6000, drive = 3, pan = 0|
        var esclavo = freq * EnvGen.kr(Env([barrido, 1.2, barrido * 0.7], [velocidad, dur], [-3, 2]));
        var env = EnvGen.ar(Env([0, 1, 0.8, 0], [0.003, dur, 0.06]), doneAction: 2);
        var sig = SyncSaw.ar(freq, esclavo) + (SyncSaw.ar(freq * 1.006, esclavo * 1.01) * 0.7);
        sig = LPF.ar((sig * drive).tanh, corte) * env * amp;
        sig = Pan2.ar(sig, pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Stab en anillo: una sierra multiplicada por un seno inarmónico.
    // Acordes que suenan a metal roto.
    SynthDef(\bk_anillo, { |out = 0, freq = 174.6, amp = 0.1, dur = 0.15, ratio = 2.37, corte = 5000, pan = 0|
        var env = EnvGen.ar(Env.perc(0.002, dur + 0.1, 1, -4), doneAction: 2);
        var sig = Saw.ar(freq * [1, 1.003]) * SinOsc.ar(freq * ratio);
        sig = LPF.ar((sig * 3).tanh, corte) * env * amp;
        sig = Balance2.ar(sig[0], sig[1], pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // La voz del ordenador: un zumbido por tres formantes (una vocal),
    // con consonante opcional (1 = «s», 2 = «t/d/k») y triturada a 7 kHz,
    // como un Speak & Spell.
    SynthDef(\bk_robot, { |out = 0, freq = 87.3, amp = 0.15, dur = 0.2, f1 = 700, f2 = 1200, f3 = 2600,
            consonante = 0, triturar = 0.6, desliza = 1, pan = 0|
        var f = freq * EnvGen.kr(Env([desliza, 1], [dur * 0.5]));
        var zumbido = Blip.ar(f, 60);
        var vocal = BPF.ar(zumbido, f1, 0.1) + (BPF.ar(zumbido, f2, 0.08) * 0.7) + (BPF.ar(zumbido, f3, 0.06) * 0.4);
        var hueco = (consonante > 0) * 0.04;
        var envVocal = EnvGen.ar(Env([0, 0, 1, 1, 0], [hueco, 0.01, dur, 0.02]));
        var cons = Select.ar(consonante.clip(0, 2), [
            DC.ar(0),
            HPF.ar(WhiteNoise.ar, 3500) * EnvGen.ar(Env.perc(0.005, 0.06)),
            HPF.ar(WhiteNoise.ar, 1000) * EnvGen.ar(Env.perc(0.001, 0.015)) * 2
        ]);
        var sig = ((vocal * 10).tanh * envVocal) + (cons * 0.5);
        sig = (sig * (1 - triturar)) + (Latch.ar(sig, Impulse.ar(7000)).round(1 / 12) * triturar);
        sig = sig * EnvGen.ar(Env([1, 1, 0], [dur + hueco + 0.05, 0.01]), doneAction: 2);
        sig = Pan2.ar(sig * amp, pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Datos: el ordenador pensando. Notas cuadradas al azar, muy rápidas.
    SynthDef(\bk_datos, { |out = 0, amp = 0.06, dur = 1, velocidad = 30, desde = 400, hasta = 4000|
        var paso = Impulse.kr(velocidad);
        var f = TExpRand.kr(desde, hasta, paso).round(50);
        var puerta = Trig1.kr(paso, TRand.kr(0.3, 0.9, paso) / velocidad).lag(0.002);
        var env = EnvGen.ar(Env([0, 1, 1, 0], [0.005, dur, 0.02]), doneAction: 2);
        var sig = (Pulse.ar(f, 0.5) * 0.5) + (SinOsc.ar(f * 2) * 0.2);
        sig = Pan2.ar(LPF.ar(sig, 8000) * puerta * env * amp, LFNoise0.kr(velocidad / 4) * 0.6);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Láser: un «piu» que cae de tono.
    SynthDef(\bk_laser, { |out = 0, amp = 0.1, desde = 4000, hasta = 150, dur = 0.12, pan = 0|
        var f = EnvGen.ar(Env([desde, hasta], [dur], \exp));
        var sig = (SinOsc.ar(f) + (Pulse.ar(f * 0.5, 0.3) * 0.3)) * EnvGen.ar(Env.perc(0.001, dur, 1, -2), doneAction: 2);
        sig = Pan2.ar((sig * 2).tanh * amp, pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Caos: ráfagas de un sistema caótico tocado a frecuencia de audio
    // (tipo 0 = Gingerbreadman, 1 = cúspide, 2 = mapa estándar).
    SynthDef(\bk_caos, { |out = 0, amp = 0.1, dur = 0.2, freq = 8000, tipo = 0, pan = 0|
        var fuentes = [
            GbmanN.ar(freq),
            CuspN.ar(freq, 1.0, 1.9),
            StandardN.ar(freq, LFNoise1.kr(4).range(0.9, 1.6)) * 0.4
        ];
        var sig = Sanitize.ar(Select.ar(tipo.clip(0, 2), fuentes));
        var env = EnvGen.ar(Env([0, 1, 1, 0], [0.001, dur, 0.01]), doneAction: 2);
        sig = HPF.ar(LeakDC.ar(sig), 80);
        sig = Pan2.ar((sig * 2).tanh * env * amp, pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Bytebeat: fórmulas de 8 bits hechas con operaciones de bits sobre un
    // contador, a 8 kHz. Suenan a ordenador de los 80 roto.
    SynthDef(\bk_bytebeat, { |out = 0, amp = 0.1, dur = 4, frec = 8000, formula = 0, pan = 0|
        var t = PulseCount.ar(Impulse.ar(frec));
        var formulas = [
            (t * t.rightShift(12).bitOr(t.rightShift(8))).bitAnd(63).bitAnd(t.rightShift(4)),
            (t * 5).bitAnd(t.rightShift(7)).bitOr((t * 3).bitAnd(t.rightShift(10))),
            (t * 9).bitAnd(t.rightShift(4)).bitOr((t * 5).bitAnd(t.rightShift(7))).bitOr((t * 3).bitAnd(t.rightShift(10)))
        ];
        var byte = Select.ar(formula.clip(0, 2), formulas) % 256;
        var sig = Sanitize.ar(LeakDC.ar((byte / 128) - 1));
        var env = EnvGen.ar(Env([0, 1, 1, 0], [0.01, dur, 0.05]), doneAction: 2);
        sig = Pan2.ar(LPF.ar(sig, 6000) * env * amp, pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Tono doble (DTMF): una tecla del teléfono.
    SynthDef(\bk_dtmf, { |out = 0, amp = 0.05, f1 = 697, f2 = 1209, dur = 0.08|
        var env = EnvGen.ar(Env([0, 1, 1, 0], [0.003, dur, 0.003]), doneAction: 2);
        var sig = (SinOsc.ar(f1) + SinOsc.ar(f2)) * 0.5 * env * amp;
        Out.ar(out, sig ! 2);
        envios.(sig ! 2);
    }),

    // El chirrido del módem al conectar: trinos, portadora que salta y ruido.
    SynthDef(\bk_chirrido, { |out = 0, amp = 0.08, dur = 2.5|
        var t = Line.kr(0, 1, dur);
        var portadora = 1800 + (LFNoise0.kr(40) * 600);
        var fm = SinOsc.ar(portadora + (SinOsc.ar(LFNoise0.kr(8).range(50, 1200)) * 400));
        var trinos = SinOsc.ar(LFSaw.kr(6).range(600, 3200)) * (t < 0.3);
        var ruido = BPF.ar(WhiteNoise.ar, 1800, 0.8) * (t > 0.5) * LFPulse.kr(25, 0, 0.7);
        var env = EnvGen.ar(Env([0, 1, 1, 0], [0.01, dur, 0.05]), doneAction: 2);
        var sig = (fm * 0.5 * (t > 0.25)) + (trinos * 0.5) + (ruido * 2);
        sig = Pan2.ar(LPF.ar(sig, 4000) * env * amp, 0);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // ── Muestras ───────────────────────────────────────────────────────
    // Los temas piden las muestras por nombre ([\buf, \nombre]); el motor
    // las carga y elige la versión mono o estéreo (\bk_muestra).
    //   inicio     segundos desde los que empieza (las voces traen silencio)
    //   velocidad  cambia tono y tiempo a la vez (negativa = al revés)
    //   tono       cambia el tono sin cambiar el tiempo
    //   triturar   0..1, con  srate  como frecuencia de muestreo falsa
    //   lado       > 0 para que un bombo sampleado mande el sidechain

    SynthDef(\bk_muestra1, { |out = 0, sc = 0, buf = 0, amp = 0.5, velocidad = 1, inicio = 0, dur = 1,
            ataque = 0.002, rel = 0.03, tono = 1, triturar = 0, srate = 8000, corte = 18000, graves = 20,
            drive = 1, lado = 0, pan = 0|
        var sig = PlayBuf.ar(1, buf, velocidad * BufRateScale.kr(buf), 1, inicio * BufSampleRate.kr(buf), 0, 0);
        var env = EnvGen.ar(Env([0, 1, 1, 0], [ataque, dur, rel]), doneAction: 2);
        sig = Select.ar((tono - 1).abs > 0.001, [sig, PitchShift.ar(sig, 0.1, tono, 0, 0.005)]);
        sig = Select.ar(drive > 1.001, [sig, (sig * drive).tanh]);
        sig = (sig * (1 - triturar)) + (Latch.ar(sig, Impulse.ar(srate)).round(0.08) * triturar);
        sig = HPF.ar(LPF.ar(sig, corte), graves);
        sig = Pan2.ar(sig * env * amp, pan);
        Out.ar(out, sig);
        Out.ar(sc, EnvGen.ar(Env([0, 1, 1, 0], [0.002, 0.04, 0.22], [0, 0, -3])) * lado);
        envios.(sig);
    }),

    SynthDef(\bk_muestra2, { |out = 0, sc = 0, buf = 0, amp = 0.5, velocidad = 1, inicio = 0, dur = 1,
            ataque = 0.002, rel = 0.03, tono = 1, triturar = 0, srate = 8000, corte = 18000, graves = 20,
            drive = 1, lado = 0, pan = 0|
        var sig = PlayBuf.ar(2, buf, velocidad * BufRateScale.kr(buf), 1, inicio * BufSampleRate.kr(buf), 0, 0);
        var env = EnvGen.ar(Env([0, 1, 1, 0], [ataque, dur, rel]), doneAction: 2);
        var cambiado = PitchShift.ar(sig, 0.1, tono, 0, 0.005);
        sig = [0, 1].collect { |i| Select.ar((tono - 1).abs > 0.001, [sig[i], cambiado[i]]) };
        sig = [0, 1].collect { |i| Select.ar(drive > 1.001, [sig[i], (sig[i] * drive).tanh]) };
        sig = (sig * (1 - triturar)) + (Latch.ar(sig, Impulse.ar(srate)).round(0.08) * triturar);
        sig = HPF.ar(LPF.ar(sig, corte), graves);
        sig = Balance2.ar(sig[0], sig[1], pan) * env * amp;
        Out.ar(out, sig);
        Out.ar(sc, EnvGen.ar(Env([0, 1, 1, 0], [0.002, 0.04, 0.22], [0, 0, -3])) * lado);
        envios.(sig);
    }),

    // Granos: estira una muestra mono (una voz) hasta hacerla textura.
    // Recorre la muestra de  desde  a  hasta  (0..1) durante  dur.
    SynthDef(\bk_granos, { |out = 0, buf = 0, amp = 0.3, dur = 4, desde = 0, hasta = 1, velocidad = 1,
            tam = 0.12, densidad = 20, dispersion = 0.01, pan = 0|
        var pos = (Line.kr(desde, hasta, dur) + LFNoise1.kr(10, dispersion)).clip(0, 1);
        var sig = GrainBuf.ar(2, Impulse.kr(densidad), tam, buf, velocidad, pos, 2, LFNoise1.kr(3, 0.5) + pan);
        var env = EnvGen.ar(Env([0, 1, 1, 0], [0.05, dur, 0.3]), doneAction: 2);
        sig = sig * env * amp;
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Arpegio de 8 bits: pulsos por un paso bajo, y luego reducido de
    // resolución (bits) y de frecuencia de muestreo (srate). Con  desafino
    // la afinación tiembla: así suena cuando la ruleta lo corrompe.
    SynthDef(\bk_arp8, { |out = 0, freq = 349, amp = 0.1, dur = 0.12, corte = 3000, envf = 2, ancho = 0.5,
            bits = 7, srate = 16000, desafino = 0, pan = 0|
        var f = freq * (1 + (LFNoise0.kr(16) * desafino));
        var env = EnvGen.ar(Env.perc(0.001, dur + 0.04, 1, -4), doneAction: 2);
        var fenv = EnvGen.ar(Env([envf, 1], [0.06], -3));
        var sig = Pulse.ar(f, ancho) + (Pulse.ar(f * 0.5, 0.5) * 0.4);
        sig = LPF.ar(sig, (corte * fenv).clip(100, 16000));
        sig = Latch.ar(sig, Impulse.ar(srate)).round(2 ** (1 - bits));
        sig = Pan2.ar(sig * env * amp * 2, pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // ── La salida: techno melódico ─────────────────────────────────────

    // Sinte analógico: dos sierras y un pulso que respira (PWM) por un
    // filtro Moog, con portamento (desde) y un sub opcional. Sirve de bajo
    // y de arpegio a lo Bodzin.
    SynthDef(\bk_analogico, { |out = 0, freq = 110, desde = 0, deslizar = 0.06, amp = 0.2, dur = 0.12,
            corte = 800, res = 1.2, envf = 3, decay = 0.25, ancho = 0.4, sub = 0, pan = 0|
        var f = Select.kr(desde > 0, [freq, XLine.kr(desde.max(20), freq, deslizar)]);
        var pwm = ancho + (SinOsc.kr(0.3, Rand(0, 6.28)) * 0.1);
        var osc = (Saw.ar(f * [1, 1.004]).sum * 0.35) + (Pulse.ar(f * 0.998, pwm) * 0.3) + (SinOsc.ar(f * 0.5) * sub);
        var fenv = EnvGen.ar(Env.perc(0.004, decay, 1, -4));
        var env = EnvGen.ar(Env([0, 1, 0.8, 0], [0.004, dur, 0.06], [0, -1, -4]), doneAction: 2);
        var sig = MoogFF.ar(osc, (corte * (1 + (fenv * envf))).clip(40, 16000), res);
        sig = Pan2.ar((sig * 1.5).tanh * env * amp * 2, pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Pad cálido: cinco sierras abiertas y un triángulo una octava abajo,
    // con el filtro respirando muy despacio.
    SynthDef(\bk_pad_calido, { |out = 0, freq = 220, amp = 0.05, dur = 4, ataque = 1.5, rel = 3, corte = 2500, pan = 0|
        var env = EnvGen.ar(Env([0, 1, 1, 0], [ataque, dur, rel], [2, 0, -3]), doneAction: 2);
        var voces = Saw.ar(freq * [-0.12, -0.05, 0, 0.05, 0.12].midiratio * LFNoise1.kr(0.2 ! 5).range(0.998, 1.002));
        var sig = Splay.ar(voces, 1, 1, pan) + ((LFTri.ar(freq * 0.5) * 0.3) ! 2);
        sig = LPF.ar(sig, corte * SinOsc.kr(0.07, Rand(0, 6.28)).range(0.6, 1.2));
        sig = HPF.ar(sig, 90) * env * amp;
        Out.ar(out, sig);
        envios.(sig);
    }),

    // ── Temblor: hard techno ───────────────────────────────────────────

    // Bombo duro, el del hard techno: clic, un barrido de tono rapidísimo y
    // una cola afinada (freq) tan saturada que zumba, plegada (pliegue) y
    // cortada con  cola. Debajo, el seno limpio para que pese.
    SynthDef(\bk_bombo_duro, { |out = 0, sc = 0, amp = 0.7, freq = 65.4, cola = 0.26, drive = 6, pliegue = 0.15, corte = 6000|
        var tono = freq * EnvGen.ar(Env([8, 2.2, 1.12, 1], [0.004, 0.035, 0.12], [-4, -3, -2]));
        var env = EnvGen.ar(Env([0, 1, 0.85, 0], [0.0005, 0.05, cola], [0, -1, -4]), doneAction: 2);
        var cuerpo = SinOsc.ar(tono, 0.5pi) * env;
        var clic = (HPF.ar(WhiteNoise.ar, 3000) * EnvGen.ar(Env.perc(0.0002, 0.006)) * 0.5)
            + (SinOsc.ar(1800) * EnvGen.ar(Env.perc(0.0002, 0.004)) * 0.4);
        var sig = ((cuerpo + clic) * drive).tanh;
        sig = ((sig * (1 + (pliegue * 4))).fold2(1) * pliegue) + (sig * (1 - pliegue));
        sig = LPF.ar((sig * 1.5).tanh, corte) + (SinOsc.ar(tono, 0.5pi) * env * 0.35);
        sig = HPF.ar(sig, 28) * amp;
        Out.ar(out, sig ! 2);
        Out.ar(sc, EnvGen.ar(Env([0, 1, 1, 0], [0.002, 0.03, 0.17], [0, 0, -3])));
    }),

    // Hoover: el sinte del hardcore de los 90. Pulsos y sierras desafinados
    // con PWM, una octava abajo, y al atacar la nota cae un poco y vuelve
    // (la «aspiradora»). Con  desde  llega deslizando desde otra nota.
    SynthDef(\bk_hoover, { |out = 0, freq = 130.8, desde = 0, deslizar = 0.12, amp = 0.15, dur = 0.4,
            corte = 3500, drive = 2, pan = 0|
        var f0 = Select.kr(desde > 0, [freq, XLine.kr(desde.max(20), freq, deslizar)]);
        var f = f0 * EnvGen.kr(Env([1, 0.93, 1], [0.04, 0.2], [-2, 2]));
        var pwm = SinOsc.kr([0.7, 0.9, 1.1], [0, 2, 4]).range(0.12, 0.5);
        var izq = (Pulse.ar(f * [0.996, 1.004, 0.5], [pwm[0], pwm[1], 0.5]) * [0.35, 0.35, 0.45]).sum + (Saw.ar(f * 1.01) * 0.3);
        var der = (Pulse.ar(f * [1.002, 0.998, 0.501], [pwm[1], pwm[2], 0.5]) * [0.35, 0.35, 0.45]).sum + (Saw.ar(f * 0.99) * 0.3);
        var env = EnvGen.ar(Env([0, 1, 0.9, 0], [0.008, dur, 0.15], [1, 0, -3]), doneAction: 2);
        var sig = (RLPF.ar([izq, der], corte, 0.6) * drive).tanh;
        sig = sig + (DelayC.ar(sig.reverse, 0.03, SinOsc.kr(0.4, [0, 1.5]).range(0.008, 0.02)) * 0.4);
        sig = Balance2.ar(sig[0], sig[1], pan) * env * amp;
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Temblor de tierra: un retumbo grave que va y viene, la estructura que
    // cruje y cascotes que caen. Con  fuerza  (0..1) tiembla más.
    SynthDef(\bk_temblor, { |out = 0, amp = 0.3, dur = 8, ataque = 2, rel = 2, fuerza = 0.5|
        var env = EnvGen.ar(Env([0, 1, 1, 0], [ataque, dur, rel], [2, 0, -3]), doneAction: 2);
        var sacudida = LFNoise2.kr(4 + (fuerza * 10)).range(0.25, 1);
        var grave = LPF.ar(BrownNoise.ar([1, 1]), 80 + (fuerza * 70)) * 5 * sacudida;
        var sub = SinOsc.ar(31 + LFNoise1.kr(3, 2)) * 0.5 * sacudida;
        var cascotes = Klank.ar(`[[220, 431, 677, 1310, 2207], [1, 0.7, 0.5, 0.4, 0.2], [0.06, 0.05, 0.04, 0.03, 0.02]],
            Dust.ar([3, 4] * (0.3 + fuerza)) * 0.4);
        var crujido = BPF.ar(PinkNoise.ar([1, 1]), LFNoise1.kr(0.7).range(300, 900), 0.15) * LFNoise1.kr(2).max(0) * 0.6;
        var sig = ((grave + sub) * 1.5).tanh + ((cascotes + crujido) * fuerza);
        sig = HPF.ar(sig, 22) * env * amp;
        Out.ar(out, sig);
        envios.(sig);
    }),

    // ── Pista oculta: peak time a lo Drumcode ──────────────────────────

    // Rasgo: el sinte principal del techno de Drumcode. Tres sierras
    // desafinadas y un cuadrado una octava abajo, saturados antes y después
    // de un filtro Moog con resonancia y envolvente. Luego un flanger que da
    // vueltas (remolino; vel en vueltas por segundo y fase para que el giro
    // siga de una nota a otra) y algo de anchura. Con  desde  liga.
    SynthDef(\bk_rasgo, { |out = 0, freq = 98, desde = 0, deslizar = 0.05, amp = 0.1, dur = 0.15,
            corte = 900, res = 2.2, envf = 3, decay = 0.18, drive = 3, remolino = 0.4, vel = 0.15, fase = 0, pan = 0|
        var f = Select.kr(desde > 0, [freq, XLine.kr(desde.max(20), freq, deslizar)]);
        var osc = (Saw.ar(f * [1, 1.007, 0.993]).sum * 0.3) + (Pulse.ar(f * 0.5, 0.45) * 0.35);
        var fenv = EnvGen.ar(Env.perc(0.002, decay, 1, -5));
        var env = EnvGen.ar(Env([0, 1, 0.85, 0], [0.002, dur, 0.04], [0, -1, -4]), doneAction: 2);
        var sig = MoogFF.ar((osc * 1.8).tanh, (corte * (1 + (fenv * envf))).clip(40, 14000), res) * 3;   // la resonancia se come volumen
        var giro;
        sig = (sig * drive).tanh;
        giro = CombC.ar(sig, 0.02, SinOsc.kr(vel, fase).range(0.0015, 0.009), 0.08);
        sig = HPF.ar(sig + (giro * remolino), 90) * env * amp;
        sig = Balance2.ar(sig, DelayN.ar(sig, 0.02, 0.011), pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Stab duro: dos sierras y un pulso por un paso bajo resonante que se
    // cierra de golpe, saturado. Para acordes cortos con mucha sala.
    SynthDef(\bk_stab_duro, { |out = 0, freq = 196, amp = 0.1, dur = 0.08, corte = 2200, res = 0.35, decay = 0.12,
            drive = 3, pan = 0|
        var osc = (Saw.ar(freq * [1, 1.006]).sum * 0.4) + (Pulse.ar(freq * 0.996, 0.3) * 0.3);
        var fenv = EnvGen.ar(Env.perc(0.001, decay, 1, -6));
        var env = EnvGen.ar(Env([0, 1, 0.6, 0], [0.001, dur, 0.08], [0, -3, -4]), doneAction: 2);
        var sig = RLPF.ar(osc, (corte * (0.25 + (fenv * 1.75))).clip(80, 14000), res);
        sig = HPF.ar((sig * drive).tanh, 160);
        sig = Pan2.ar(sig * env * amp, pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Tensión: una nota que sube (hasta = cuántas veces su frecuencia) cada
    // vez más deprisa, con el filtro abriéndose (abre = cuántas veces) y un
    // trémolo que se acelera (de trem a tremHasta golpes por segundo).
    SynthDef(\bk_tension, { |out = 0, freq = 196, hasta = 2, amp = 0.08, dur = 8, ataque = 0.5, rel = 0.3,
            corte = 600, abre = 10, drive = 2.5, trem = 4, tremHasta = 16|
        var t = EnvGen.kr(Env([0, 1], [dur], 2));
        var f = freq * (hasta ** t);
        var osc = (Saw.ar(f * [1, 1.008, 0.992]).sum * 0.3) + (Pulse.ar(f * 2.004, 0.3) * 0.15);
        var golpes = LFPulse.kr(trem * ((tremHasta / trem) ** t), 0, 0.5).lag(0.004).range(0.25, 1);
        var env = EnvGen.ar(Env([0, 1, 1, 0], [ataque, dur, rel], [2, 0, -4]), doneAction: 2);
        var sig = RLPF.ar(osc, (corte * (abre ** t)).clip(60, 15000), 0.35);
        sig = (sig * drive).tanh * golpes * env * amp;
        sig = HPF.ar(sig, 120);
        Out.ar(out, [sig, DelayN.ar(sig, 0.02, 0.013)]);
        envios.([sig, sig]);
    }),

    // ── En fase: techno melódico ───────────────────────────────────────

    // Pluck: el arpegio del techno melódico. Una sierra y un pulso por lado,
    // desafinados entre sí (ancho), por un paso bajo resonante que se cierra
    // enseguida, y una campanita FM encima (brillo) que brilla en el ataque.
    SynthDef(\bk_pluck, { |out = 0, freq = 440, amp = 0.1, dur = 0.1, corte = 2000, envf = 5, decay = 0.15,
            res = 0.3, brillo = 0.2, ancho = 0.5, pan = 0|
        var abre = [1 - (ancho * 0.004), 1 + (ancho * 0.004)];
        var osc = (Saw.ar(freq * abre) * 0.45) + (Pulse.ar(freq * abre.reverse, 0.35) * 0.3);
        var fenv = EnvGen.ar(Env([envf, 1], [decay], -5));
        var env = EnvGen.ar(Env([0, 1, 0], [0.0015, dur + decay + 0.1], [0, -5]), doneAction: 2);
        var tin = SinOsc.ar((freq * 2) + (SinOsc.ar(freq * 3.5) * freq * 2 * EnvGen.ar(Env.perc(0.001, 0.06))))
            * EnvGen.ar(Env.perc(0.001, 0.1 + (decay * 0.5), 1, -6)) * brillo;
        var sig = RLPF.ar(osc, (corte * fenv).clip(80, 16000), res) + (tin ! 2);
        sig = (sig * 1.4).tanh * env * amp * 3;
        sig = Balance2.ar(sig[0], sig[1], pan);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Coro: cuatro voces de sierra desafinadas, con un vibrato que llega
    // tarde, por los tres formantes de una vocal (vocal: 0 = «a», 1 = «o»;
    // con  hasta  la vocal cambia durante la nota) y un poco de aire. Con
    // desde  canta deslizando desde otra nota: así salen los «oh» cortados.
    // Los formantes se ensanchan con la nota: en las agudas los armónicos
    // quedan muy separados y, con un formante estrecho, unas notas sonarían
    // y otras casi no.
    SynthDef(\bk_coro, { |out = 0, freq = 220, desde = 0, deslizar = 0.12, amp = 0.05, dur = 4, ataque = 1, rel = 2,
            vocal = 0, hasta = -1, vibrato = 1, aire = 0.2, pan = 0|
        var env = EnvGen.ar(Env([0, 1, 1, 0], [ataque, dur, rel], [2, 0, -3]), doneAction: 2);
        var v = Select.kr(hasta >= 0, [vocal, EnvGen.kr(Env([vocal, hasta.max(0)], [ataque + dur], \sin))]);
        var f0 = Select.kr(desde > 0, [freq, XLine.kr(desde.max(20), freq, deslizar)]);
        var vib = 1 + (SinOsc.kr(LFNoise1.kr(0.3 ! 4).range(4.6, 5.6), Rand(0, 6.28)) * 0.007 * vibrato
            * EnvGen.kr(Env([0, 0, 1], [0.25, 0.8], [0, 2])));
        var voces = Saw.ar(f0 * [-0.1, -0.035, 0.035, 0.1].midiratio * vib);
        var f1 = v.linlin(0, 1, 800, 450), f2 = v.linlin(0, 1, 1150, 800), f3 = v.linlin(0, 1, 2900, 2830);
        var ancho = f0 * 0.7;
        var sig = BPF.ar(voces, f1, ancho.max(f1 * 0.12) / f1)
            + (BPF.ar(voces, f2, ancho.max(f2 * 0.1) / f2) * 0.55)
            + (BPF.ar(voces, f3, ancho.max(f3 * 0.08) / f3) * 0.3)
            + (LPF.ar(voces, 500) * 0.08);
        sig = Splay.ar(sig, 0.8, 1, pan) * 2.2;
        sig = sig + (BPF.ar(PinkNoise.ar([1, 1]), f2 * 2, 0.6) * aire * 0.1);
        sig = HPF.ar(sig, 120) * env * amp;
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Himno: el lead de los drops. Siete sierras desafinadas abiertas en
    // estéreo y un cuadrado una octava abajo (sub), por un paso bajo que se
    // abre al atacar; vibrato que llega tarde y saturación suave. Con  desde
    // liga con la nota anterior.
    SynthDef(\bk_himno, { |out = 0, freq = 440, desde = 0, deslizar = 0.04, amp = 0.08, dur = 0.3, ataque = 0.004,
            rel = 0.25, corte = 5000, envf = 1.6, drive = 1.6, vibrato = 1, sub = 0.35, pan = 0|
        var f0 = Select.kr(desde > 0, [freq, XLine.kr(desde.max(20), freq, deslizar)]);
        var f = f0 * (1 + (SinOsc.kr(5.4) * 0.006 * vibrato * EnvGen.kr(Env([0, 0, 1], [0.22, 0.35], [0, 2]))));
        var desafine = [-0.18, -0.11, -0.05, 0, 0.05, 0.11, 0.18].midiratio;
        var env = EnvGen.ar(Env([0, 1, 0.85, 0], [ataque, dur, rel], [2, -1, -4]), doneAction: 2);
        var fenv = EnvGen.ar(Env([envf, 1], [0.3], -3));
        var sig = Splay.ar(Saw.ar(f * desafine * LFNoise1.kr(1.5 ! 7).range(0.999, 1.001)), 1, 1, pan)
            + (Pulse.ar(f * 0.5, 0.5) * sub ! 2);
        sig = LPF.ar(sig, (corte * fenv).clip(200, 16000));
        sig = HPF.ar((sig * drive).tanh, 140) * env * amp * 2.5;
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Impacto: el golpe con el que entra un drop. Un bum que cae hasta el
    // subgrave y un soplo de ruido que se va cerrando.
    SynthDef(\bk_impacto, { |out = 0, amp = 0.5, dur = 2.5|
        var bum = SinOsc.ar(EnvGen.ar(Env([160, 48, 30], [0.07, dur], \exp))) * EnvGen.ar(Env.perc(0.001, dur * 0.7, 1, -4));
        var soplo = LPF.ar(WhiteNoise.ar([1, 1]), EnvGen.ar(Env([14000, 250], [dur * 0.6], \exp)))
            * EnvGen.ar(Env.perc(0.002, dur * 0.5, 1, -5));
        var sig = ((bum * 1.3) ! 2) + (soplo * 0.5);
        sig = (sig * 1.6).tanh * amp * EnvGen.ar(Env([1, 1, 0], [dur, 0.05]), doneAction: 2);
        Out.ar(out, sig);
        envios.(sig);
    }),

    // Plato al revés: crece hacia el golpe, como una muestra dada la vuelta,
    // y se corta en seco al llegar a  dur.
    SynthDef(\bk_reverso, { |out = 0, amp = 0.15, dur = 1.8|
        var env = EnvGen.ar(Env([0, 1, 0], [dur, 0.008], [5, -4]), doneAction: 2);
        var metal = Mix(Pulse.ar([328.4, 487.1, 591.3, 836.3, 864.0, 1280.0] * 2.7, 0.5)) * 0.12;
        var sig = (WhiteNoise.ar([1, 1]) * 0.5) + metal;
        sig = HPF.ar(sig, EnvGen.ar(Env([9000, 1800], [dur], \exp))) * env * amp;
        Out.ar(out, sig);
        envios.(sig);
    }),

    // ── Transiciones ───────────────────────────────────────────────────

    // Subida de ruido para los builds.
    SynthDef(\bk_subida, { |out = 0, amp = 0.2, dur = 8, desde = 300, hasta = 9000|
        var f = EnvGen.ar(Env([desde, hasta], [dur], \exp));
        var vol = EnvGen.ar(Env([0, 1, 0], [dur, 0.03], [4, -4]), doneAction: 2);
        var sig = BPF.ar(WhiteNoise.ar([1, 1]), f, 0.6) + (HPF.ar(WhiteNoise.ar([1, 1]), f) * 0.15);
        sig = sig * vol * amp * 2;
        Out.ar(out, sig);
        envios.(sig);
    }),

    // ── Efectos y máster ───────────────────────────────────────────────

    SynthDef(\bk_reverb, { |in = 0, out = 0|
        var sig = HPF.ar(In.ar(in, 2), 220);
        sig = FreeVerb2.ar(sig[0], sig[1], 1, 0.88, 0.45);
        Out.ar(out, LPF.ar(sig, 8000));
    }),

    // Delay ping-pong con filtro dentro del bucle.
    SynthDef(\bk_delay, { |in = 0, out = 0, tiempo = 0.346, fb = 0.42|
        var sig = In.ar(in, 2);
        var bucle = LocalIn.ar(2);
        var eco = DelayC.ar(sig + (bucle.reverse * fb), 1.5, tiempo);
        eco = LPF.ar(HPF.ar(eco, 350), 4500);
        LocalOut.ar(eco);
        Out.ar(out, eco);
    }),

    // Máster: lo de  duck  se agacha con el bombo (sidechain), lo de  seco
    // pasa tal cual, y al final un limitador.
    SynthDef(\bk_master, { |out = 0, duck = 0, seco = 0, sc = 0, prof = 0.7, vol = 0.9, sat = 0|
        var agacha = 1 - (In.ar(sc, 1) * prof);
        var sig = (In.ar(duck, 2) * agacha) + In.ar(seco, 2);
        sig = LeakDC.ar(HPF.ar(sig, 25));
        // saturación de toda la mezcla (0 = limpia), para los temas más guarros
        sig = XFade2.ar(sig, (sig * (1 + (sat * 3))).tanh * 0.8, (sat * 2) - 1);
        sig = Limiter.ar(sig * vol.lag(1.5) * 1.3, 0.9, 0.008);   // +2 dB contra el limitador
        Out.ar(out, sig);
    })
];

// Qué instrumentos se agachan con el bombo. El resto va en seco.
destino = (
    bk_bajo: \duck, bk_rumble: \duck, bk_acido: \duck, bk_arp: \duck, bk_stab: \duck,
    bk_lead: \duck, bk_pad: \duck, bk_dron: \duck,
    bk_goma: \duck, bk_anillo: \duck,
    bk_analogico: \duck, bk_pad_calido: \duck,
    bk_retumbo: \duck, bk_bajo_ind: \duck, bk_fm: \duck, bk_maquina: \duck, bk_horno: \duck,
    bk_hoover: \duck, bk_temblor: \duck,
    bk_rasgo: \duck, bk_stab_duro: \duck, bk_tension: \duck,
    bk_pluck: \duck, bk_coro: \duck, bk_himno: \duck, bk_reverso: \duck
);

// Sesiones: ~bunkerCola es la lista de temas que faltan. Cuando un tema
// llega a su punto de enlace, arranca el siguiente de la cola.
siguienteTema = {
    var ruta = ~bunkerCola !? { |cola| if (cola.notEmpty) { cola.removeAt(0) } };
    if (ruta.notNil) { ~bunkerEncadenado = true; ruta.load };
};

// Convierte un evento [tiempo, sinte, args] en un mensaje /s_new.
// Si lleva [\buf, \nombre], cambia el nombre por el número de buffer, y
// \bk_muestra por la versión mono o estéreo. Con [\agacha, 1] va al bus
// que se agacha con el bombo aunque el sinte vaya en seco.
mensaje = { |e, b, grupo, bufs, canales|
    var def = e[1];
    var args = e[2];
    var i = args.indexOf(\buf);
    var agacha = args.indexOf(\agacha);
    var nombre, via;
    if (i.notNil and: { args[i + 1].isKindOf(Symbol) }) {
        nombre = args[i + 1];
        args = args.copy;
        args[i + 1] = (bufs ? ())[nombre] ? 0;
        if (def == \bk_muestra) {
            def = if (((canales ? ())[nombre] ? 1) == 2) { \bk_muestra2 } { \bk_muestra1 };
        };
    };
    via = if (agacha.notNil and: { args[agacha + 1] == 1 }) { \duck } { destino[def] ? \seco };
    [\s_new, def, -1, 1, grupo] ++ args ++ [
        \out, b[via],
        \sc, b[\sc], \revBus, b[\rev], \dlyBus, b[\dly]
    ]
};


// ═══ HERRAMIENTAS DE COMPOSICIÓN ═══════════════════════════════════════
// Los tiempos van en negras desde el principio: el compás c empieza en c * 4.
herramientas = { |tempo|
    var spb = 60 / tempo;
    var ev = List.new;
    (
        spb: spb,
        ev: ev,
        nota: { |beat, def, args| ev.add([beat, def, args ? []]) },
        texto: { |beat, str| ev.add([beat, \texto, str]) },
        // ejecuta una función en ese instante (solo en directo)
        llamada: { |beat, func| ev.add([beat, \llamada, func]) },
        // en una sesión, aquí arranca el tema siguiente
        encadenar: { |beat| ev.add([beat, \llamada, siguienteTema]) },
        // ¿está el compás c dentro de alguno de los tramos [desde, hasta]?
        activo: { |c, tramos| tramos.any { |r| (c >= r[0]) and: { c <= r[1] } } },
        // automatización: interpolación exponencial entre puntos [compás, valor]
        interp: { |x, puntos|
            var i = puntos.detectIndex { |pt| pt[0] > x };
            if (i.isNil) { puntos.last[1] } {
                if (i == 0) { puntos.first[1] } {
                    x.linexp(puntos[i - 1][0], puntos[i][0], puntos[i - 1][1], puntos[i][1])
                }
            }
        },
        minseg: { |beat|
            var t = (beat * spb).round.asInteger;
            "%:%".format(t div: 60, (t % 60).asString.padLeft(2, "0"))
        }
    )
};


// ═══ A SONAR ═══════════════════════════════════════════════════════════
// cfg: (nombre, modo, tempo, salida, volumen, archivo, compases, cola, ev)
//      y opcionales  bombeo : cuánto se agacha la mezcla con el bombo (0.7)
//                    saturacion : cuánto se ensucia la mezcla entera (0)
//                    muestras : (nombre: ruta del WAV, ...) para \bk_muestra y \bk_granos
//                    pulsos : pulsos por compás (4; un 6/8 contado en corcheas, 6)
//                    eco : el tiempo del delay, en pulsos (0.75)
sonar = { |cfg|
    var spb, total, eventos, grupos, minseg, muestras, canales;
    spb = 60 / cfg[\tempo];
    // Las muestras: se mira cuántos canales tiene cada una antes de cargarlas.
    muestras = cfg[\muestras] ? ();
    canales = ();
    muestras.keysValuesDo { |k, ruta|
        var sf = SoundFile.openRead(ruta);
        if (sf.isNil) {
            "No encuentro la muestra «%»: %".format(k, ruta).warn;
            canales[k] = 1;
        } {
            canales[k] = sf.numChannels;
            sf.close;
        };
    };
    total = (cfg[\compases] * (cfg[\pulsos] ? 4) * spb) + cfg[\cola];
    minseg = herramientas.(cfg[\tempo])[\minseg];

    eventos = cfg[\ev].asArray.sort { |a, b| a[0] <= b[0] };

    // Agrupa los eventos que caen en el mismo instante: van en un solo bundle.
    grupos = List.new;
    eventos.do { |e|
        if (grupos.isEmpty or: { grupos.last[0] != e[0] }) { grupos.add([e[0], List.new]) };
        grupos.last[1].add(e);
    };

    if (cfg[\modo] == \tocar) {
        // Si este tema lo ha arrancado una sesión, la sesión sigue. Si lo ha
        // arrancado alguien a mano, la sesión que hubiera se acaba aquí.
        var encadenado = ~bunkerEncadenado == true;
        ~bunkerEncadenado = nil;
        if (encadenado.not) { ~bunkerCola = nil };

        s.waitForBoot {
            var b, idx, gF, gX, gM, master, reloj, rutina, limpiar, bufs, bufIdx;
            var sonando = true;

            defs.do { |d| d.add };
            bufs = ();
            muestras.keysValuesDo { |k, ruta| bufs[k] = Buffer.read(s, ruta) };
            s.sync;
            bufIdx = ();
            bufs.keysValuesDo { |k, bf| bufIdx[k] = bf.bufnum };

            // si ya sonaba algo del búnker, se funde justo cuando entra esto
            ~parar.value(true, false);

            b = (
                duck: Bus.audio(s, 2), seco: Bus.audio(s, 2), sc: Bus.audio(s, 1),
                rev: Bus.audio(s, 2), dly: Bus.audio(s, 2)
            );
            idx = (
                duck: b[\duck].index, seco: b[\seco].index, sc: b[\sc].index,
                rev: b[\rev].index, dly: b[\dly].index
            );

            // fuentes → efectos → máster, en ese orden dentro del servidor
            gF = Group.tail(s.defaultGroup);
            gX = Group.after(gF);
            gM = Group.after(gX);
            Synth(\bk_reverb, [\in, idx[\rev], \out, idx[\duck]], gX);
            Synth(\bk_delay, [\in, idx[\dly], \out, idx[\duck], \tiempo, (cfg[\eco] ? 0.75) * spb], gX);
            master = Synth(\bk_master, [
                \out, cfg[\salida], \duck, idx[\duck], \seco, idx[\seco], \sc, idx[\sc],
                \vol, cfg[\volumen], \prof, cfg[\bombeo] ? 0.7, \sat, cfg[\saturacion] ? 0
            ], gM);
            s.sync;

            // ~parar.() a mano también corta la sesión; cuando entra el tema
            // siguiente de una sesión, para este sin cortarla.
            limpiar = { |pararRutina = true, cortarSesion = true|
                if (sonando) {
                    sonando = false;
                    if (cortarSesion) { ~bunkerCola = nil };
                    master.set(\vol, 0);
                    SystemClock.sched(2, { [gF, gX, gM].do(_.free); b.do(_.free); bufs.do(_.free); reloj.stop; nil });
                    if (pararRutina) { rutina.stop };
                };
            };
            ~parar = limpiar;
            CmdPeriod.doOnce { if (sonando) { sonando = false; ~bunkerCola = nil; b.do(_.free); bufs.do(_.free) } };

            reloj = TempoClock(cfg[\tempo] / 60);
            rutina = Routine {
                var ahora = 0;
                grupos.do { |g|
                    var msgs = g[1].reject { |e| [\texto, \llamada].includes(e[1]) }.collect { |e| mensaje.(e, idx, gF.nodeID, bufIdx, canales) };
                    var avisos = g[1].select { |e| [\texto, \llamada].includes(e[1]) };
                    (g[0] - ahora).wait;
                    ahora = g[0];
                    if (msgs.notEmpty) { s.sendBundle(s.latency, *msgs) };
                    avisos.do { |e|
                        SystemClock.sched(s.latency ? 0, {
                            if (e[1] == \texto) { e[2].postln } { e[2].value };
                            nil
                        })
                    };
                };
                (cfg[\cola] / spb).wait;   // deja sonar las colas
                limpiar.(false);
                "\nFin. Vuelve a evaluar el bloque para jugar otra partida.".postln;
            }.play(reloj);

            "\n% · % BPM · % de partida. ~parar.() para salir.".format(
                cfg[\nombre], cfg[\tempo], minseg.(total / spb)
            ).postln;
        };
    } {
        var b = (duck: 4, seco: 6, sc: 8, rev: 10, dly: 12);   // buses privados en NRT
        var lista = List.new;
        var opciones = ServerOptions.new;
        var bufIdx = ();

        defs.do { |d| lista.add([0.0, [\d_recv, d.asBytes]]) };
        muestras.keys.asArray.sort.do { |k, n|
            bufIdx[k] = n;
            lista.add([0.0, [\b_allocRead, n, muestras[k]]]);
        };
        lista.add([0.0, [\g_new, 1000, 0, 0], [\g_new, 1001, 3, 1000], [\g_new, 1002, 3, 1001]]);
        lista.add([0.01,
            [\s_new, \bk_reverb, 1100, 0, 1001, \in, b[\rev], \out, b[\duck]],
            [\s_new, \bk_delay, 1101, 1, 1001, \in, b[\dly], \out, b[\duck], \tiempo, (cfg[\eco] ? 0.75) * spb],
            [\s_new, \bk_master, 1102, 0, 1002, \out, 0, \duck, b[\duck], \seco, b[\seco], \sc, b[\sc],
                \vol, cfg[\volumen], \prof, cfg[\bombeo] ? 0.7, \sat, cfg[\saturacion] ? 0]
        ]);
        eventos.do { |e|
            if ([\texto, \llamada].includes(e[1]).not) { lista.add([0.05 + (e[0] * spb), mensaje.(e, b, 1000, bufIdx, canales)]) };
        };

        opciones.numOutputBusChannels = 2;
        opciones.numInputBusChannels = 2;
        opciones.memSize = 8192 * 16;
        opciones.maxNodes = 1024 * 16;
        opciones.numWireBufs = 128;

        "Exportando % a %...".format(cfg[\nombre], cfg[\archivo]).postln;
        Score(lista.asArray).recordNRT(
            PathName.tmp +/+ cfg[\archivo].basename.splitext[0] ++ ".osc", cfg[\archivo], nil, 48000, "WAV", "int24",
            opciones, "", total, {
                "Exportado: %".format(cfg[\archivo]).postln;
            }
        );
    };
};


(
    defs: defs,
    // El leitmotiv del búnker en Fa menor: [corchea de inicio, corcheas, nota MIDI].
    // Ocho compases, frases en 3-3-2, sobre Fam · Reb · Mibm · Solb (dos compases cada uno).
    tema: [
        [0, 3, 72], [3, 3, 68], [6, 2, 65],
        [8, 6, 72], [14, 2, 75],
        [16, 3, 73], [19, 3, 72], [22, 2, 68],
        [24, 8, 77],
        [32, 3, 75], [35, 3, 73], [38, 2, 70],
        [40, 6, 78], [46, 2, 77],
        [48, 3, 73], [51, 3, 70], [54, 2, 73],
        [56, 8, 72]
    ],
    acordes: [[41, 53, 56, 60], [37, 49, 53, 56], [39, 51, 54, 58], [42, 54, 58, 61]],
    // El mismo leitmotiv en La bemol mayor (el amanecer de Doble o nada),
    // sobre Lab · Mib · Fam · Reb.
    temaMayor: [
        [0, 3, 72], [3, 3, 68], [6, 2, 63], [8, 6, 72], [14, 2, 75],
        [16, 3, 70], [19, 3, 67], [22, 2, 63], [24, 8, 70],
        [32, 3, 68], [35, 3, 72], [38, 2, 77], [40, 6, 75], [46, 2, 73],
        [48, 3, 72], [51, 3, 68], [54, 2, 65], [56, 8, 68]
    ],
    acordesMayor: [[44, 56, 60, 63], [39, 55, 58, 63], [41, 56, 60, 65], [37, 53, 56, 60]],
    herramientas: herramientas,
    sonar: sonar
)
)
