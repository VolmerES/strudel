# Genera las frases del búnker con una voz de Windows (sin instalar nada).
# Uso:  pwsh -File generar_voces.ps1
# Para añadir una frase, añade una línea a $frases y vuelve a ejecutarlo.
# Las voces en castellano que trae Windows: Microsoft Pablo, Helena y Laura.
# Ojo: Pablo solo lo ve PowerShell 7 (pwsh). El PowerShell antiguo (5.1)
# solo ve las voces «Desktop», y entonces se usa la primera en castellano.

Add-Type -AssemblyName System.Speech

$voz = "Microsoft Pablo"
$carpeta = $PSScriptRoot

# archivo = frase
$frases = [ordered]@{
    "repitiendo_ronda_uno" = "Repitiendo la ronda uno."
    "vivo"                 = "Vivo."
    "fogueo"               = "De fogueo."
    "memoria_corrupta"     = "Memoria corrupta."
    "nadie_sale"           = "Nadie sale del búnker."
    "error_sistema"        = "Error del sistema."
    "doble_o_nada"         = "¿Doble o nada?"
    "reiniciando"          = "Reiniciando."
    "fin_partida"          = "Fin de la partida."
    "tienes_miedo"         = "¿Tienes miedo?"
    "ultima_ronda"         = "Última ronda."
}

$sintetizador = New-Object System.Speech.Synthesis.SpeechSynthesizer
try {
    $sintetizador.SelectVoice($voz)
} catch {
    $otra = $sintetizador.GetInstalledVoices() | Where-Object { $_.VoiceInfo.Culture.Name -eq "es-ES" } | Select-Object -First 1
    $sintetizador.SelectVoice($otra.VoiceInfo.Name)
}
"Voz: " + $sintetizador.Voice.Name
$sintetizador.Rate = -1   # un pelo más despacio que lo normal
$formato = New-Object System.Speech.AudioFormat.SpeechAudioFormatInfo(
    22050, [System.Speech.AudioFormat.AudioBitsPerSample]::Sixteen, [System.Speech.AudioFormat.AudioChannel]::Mono)

foreach ($nombre in $frases.Keys) {
    $ruta = Join-Path $carpeta "$nombre.wav"
    $sintetizador.SetOutputToWaveFile($ruta, $formato)
    $sintetizador.Speak($frases[$nombre])
    $sintetizador.SetOutputToNull()
    "{0,-22} {1}" -f "$nombre.wav", $frases[$nombre]
}
$sintetizador.Dispose()
