[🇬🇧 English](README.md) · 🇮🇹 **Italiano** · [🇪🇸 Español](README.es.md) · [🇫🇷 Français](README.fr.md) · [🇩🇪 Deutsch](README.de.md)

# TANIME

![Demo di TANIME: scena anime con sottotitoli tradotti](docs/demo-tanime-it.gif)

App desktop local-first per generare sottotitoli tradotti da video,
con timestamp sincronizzati ai segmenti del parlato originale.

![Anteprima di TANIME con sottotitoli](docs/screenshot-tanime-it.png)

## Flusso previsto

1. Caricare un video dal dispositivo.
2. Rilevare la lingua parlata oppure selezionarla manualmente.
3. Trascrivere l'audio con timestamp.
4. Tradurre i segmenti nella lingua scelta mantenendo gli stessi tempi.
5. Rivedere e modificare sottotitoli e sincronizzazione.
6. Esportare un file SRT e/o una copia del video con sottotitoli impressi.

_Le voci sovrapposte (flashback, brusio) si separano: protagonista in alto,
fondo in basso — i ruoli restano modificabili._

## Privacy e limiti

Il progetto è pensato per elaborazione locale. Video, audio e testi non devono
essere inviati a servizi cloud. I motori ASR e traduzione non sono ancora
integrati: la struttura contiene interfacce e pipeline, non un traduttore
funzionante.

Verificare licenza, dimensioni e prestazioni dei modelli prima di distribuirli.
La qualità del riconoscimento può diminuire con musica, effetti sonori,
dialoghi sovrapposti o audio molto compresso.

## Dipendenze esterne

FFmpeg deve essere installato e la sua licenza va verificata per la modalità
di distribuzione scelta.

## Avvio sviluppo

    python -m venv .venv
    source .venv/bin/activate
    pip install -e ".[dev]"
    pytest
    tanime

## Prima piattaforma

Priorità iniziale: macOS Intel. Misurare tempi, RAM e qualità con video di
durate diverse prima di dichiarare il supporto completo.

## Varianti

- **Python** (questa cartella, root): base desktop local-first, PySide6 + FFmpeg.
- **Swift** (`Swift/`): app nativa macOS 10.15+ (AppKit, Swift 5.3, Xcode 12.4),
  timestamp reali di trascrizione via whisper.cpp, burn-in MP4, export `.srt`.
  Compila con `Swift/Build/crea-app-tanime.sh`, CI in `.github/workflows/swift.yml`.

## Monterey su Mac Pro 2013 (Trashcan): TIPS e WORKAROUND

Pensato per questo Mac: **Mac Pro 2013 (MacPro6,1, Trashcan) — Xeon 6-core, 64 GB di RAM, doppia AMD FirePro D500 — con macOS Monterey (12.x)**, l'ultimo macOS ufficiale per questa macchina. Catalina resta supportata: sotto trovi note aggiuntive per Monterey.

- **Xcode su Monterey**: l'ultimo installabile è il **14.2** (dal 14.3 serve Ventura). Compila Intel nativo: gli script in `Build/` e `scripts/` funzionano così come sono.
- **Primo avvio**: tasto destro sull'app → Apri; poi consenti **Microfono** e **Accessibilità** in Impostazioni di Sistema → Privacy e Sicurezza.
- **CPU, non GPU**: whisper e i motori locali girano sul 6-core — i modelli `tiny/base` sono quasi in tempo reale, quelli grandi più lenti ma gestibili con 64 GB.
- **WORKAROUND motori**: variante Python (`python -m venv .venv`, PySide6 + FFmpeg Intel via `brew install ffmpeg`) e variante **Swift/** 10.15+ che compila anche con Xcode 14.2 (`Swift/Build/crea-app-tanime.sh`).

## Licenza

MIT — vedi `LICENSE`.

<p align="center">BoduareLabs ©</p>
