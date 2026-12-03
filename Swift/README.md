# TANIME — Auto Sub

App macOS che carica un video, ne rileva la lingua, lo trascrive con timestamp
e genera sottotitoli **nella lingua di destinazione con gli stessi timestamp**:
sovraimpressione reale nel video (MP4) + file `.srt`. Pensata per gli anime
(giapponese per primo), funziona con qualsiasi video.

![Tanime: dal video ai sottotitoli](../docs/demo-tanime-it.gif)

## Come funziona (pipeline)

1. **Apri video** (mp4/mov/mkv/avi): l'app estrae l'audio in WAV 16 kHz.
2. **whisper.cpp** trascrive con `-oj`: ogni segmento ha `inizio → fine` ORIGINALI.
3. **Traduzione** segmento per segmento, **timestamp invariati**:
   - destinazione **inglese** → passo singolo whisper `--translate` (veloce);
   - altre coppie → **Argos Translate** offline (coppie installate con `install-argos.sh`).
4. **Export**: `.srt` originale + `.srt` tradotti + **MP4 con sottotitoli impressi**
   (composition AVFoundation + overlay ai timestamp, audio originale invariato).

Dettagli: `docs/PIPELINE.md`.

## Stato attuale

- Trascrizione reale con timestamp (whisper JSON), export SRT/VTT, burn-in MP4 reale.
- Traduzione reale: inglese diretto via whisper; altre lingue via Argos (da installare).
- Niente risultati inventati: senza pacchetto installato l'app dice cosa manca e come metterlo.

## Requisiti

- Mac con Catalina 10.15+ e Xcode 12.4 (o CLT 12.4) + cmake + python3.
- `swift --version` → 5.3.x.

## Installazione motori (una volta sola)

```bash
bash scripts/setup-whisper.sh          # compila whisper.cpp
bash scripts/download-model.sh small   # ~466 MB, consigliato per il giapponese (oppure tiny/base)
bash scripts/install-argos.sh          # traduttore offline + coppie ja_en en_it en_es en_fr en_de
swift test
bash Build/crea-app-tanime.sh          # -> Tanime.app
```

Trascina `Tanime.app` in Applicazioni. Primo avvio: click destro → Apri.

## Struttura

```
Package.swift                    swift-tools 5.3, macOS 10.15
Sources/TanimeCore/              modelli, SRT/VTT, parse whisper JSON, protocolli pipeline
Sources/TanimeApp/               AppKit, estrazione audio, whisper, argos, burn-in, orchestratore
Tests/                           XCTest (SRT, JSON, errori)
scripts/                         whisper, modelli, argos + bridge python
Build/crea-app-tanime.sh         compila + impacchetta la .app
docs/PIPELINE.md                 pipeline, flag whisper, burn-in, licenze
```

## Voci sovrapposte

Quando due voci parlano insieme (flashback, scene affollate, brusio registrato
da una sola fonte), i segmenti con tempi sovrapposti si separano: il
protagonista va in alto, il fondo in basso. I ruoli automatici vanno sempre
rivisti a mano prima dell'export.

## Licenza

MIT — vedi `../LICENSE`.
