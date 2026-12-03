# Pipeline TANIME

Dal video ai sottotitoli impressi, tutto locale dopo l'installazione.

## Fasi

```
video.mp4
  │  VideoAudioExtractor (AVAssetReader → WAV 16 kHz mono)
  ▼
audio.wav
  │  WhisperTranscriber  (whisper-cli -oj [-tr])
  │  JSON: transcription[].timestamps.from/to + text
  ▼
traccia originale (timestamp ORIGINALI)
  │  SegmentTranslator: stessi segmenti, testo tradotto
  │  - target en → già fatto da whisper --translate (1 passo)
  │  - altre coppie → ArgosTranslator (bridge python, batch)
  ▼
traccia tradotta (timestamp INVARIATI)
  ├─► .srt / .vtt (SrtWriter)
  └─► MP4 burn-in (SubtitleBurner: AVVideoComposition + CATextLayer,
      keyframe discreta "string" ai timestamp, audio originale invariato)
```

## whisper.cpp: flag usati

- `-m modello -l auto|ja|… -f audio.wav -oj -of prefisso` → `prefisso.json`
- `-tr` → traduce in inglese durante la trascrizione (solo en come destinazione)
- `--no-timestamps` NON usato qui: i timestamp servono, eccome.
- Modelli: `tiny` veloce, `base` equilibrato, `small` consigliato per anime/giapponese.
  Licenza whisper MIT; modelli open (leggere la model card prima di ridistribuire).

## Argos: coppie

`scripts/install-argos.sh [coppie...]` (default: `ja_en en_it en_es en_fr en_de`).
Il bridge `argos_bridge.py` traduce in batch e fallisce chiaro se la coppia
manca. Aggiungere coppie = rilanciare lo script con la coppia voluta.

## Burn-in: come funziona

`AVMutableVideoComposition` con `animationTool` CoreAnimation: un `CATextLayer`
in basso (font ~4.5% altezza, ombra) animato da `CAKeyframeAnimation(keyPath:
"string", calculationMode: discrete)` con valori [testo/vuoto] ai keyTimes
normalizzati sui timestamp. Export `AVAssetExportPresetHighestQuality`, `.mp4`.

## Limiti onesti

- Qualità trascrizione = modello whisper (lo `small` sbaglia meno sul giapponese).
- Traduzione Argos = qualità modelli Argos (buona su en↔it/es/fr/de, discreta su ja→en).
- Video senza parlato → errore chiaro, nessun sottotitolo inventato.
- Export lungo su video lunghi: la barra mostra l'avanzamento reale.
