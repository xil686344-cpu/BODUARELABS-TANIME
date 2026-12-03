[🇬🇧 English](README.md) · [🇮🇹 Italiano](README.it.md) · [🇪🇸 Español](README.es.md) · [🇫🇷 Français](README.fr.md) · 🇩🇪 **Deutsch**

# TANIME

![TANIME-Demo: Anime-Szene mit übersetzten Untertiteln](docs/demo-tanime-de.gif)

Local-first-Desktop-App zur Erzeugung übersetzter Untertitel aus Videos,
mit Zeitstempeln synchron zu den gesprochenen Originalsegmenten.

![TANIME-Vorschau mit Untertiteln](docs/screenshot-tanime-de.png)

## Vorgesehener Ablauf

1. Video vom Gerät laden.
2. Gesprochene Sprache erkennen oder manuell wählen.
3. Audio mit Zeitstempeln transkribieren.
4. Segmente übersetzen, gleiche Zeiten beibehalten.
5. Untertitel und Synchronisation prüfen und bearbeiten.
6. SRT-Datei und/oder Videokopie mit eingebrannten Untertiteln exportieren.

_Überlappende Stimmen (Flashbacks, Gemurmel) werden getrennt: Protagonist
oben, Hintergrund unten — Rollen bleiben bearbeitbar._

## Datenschutz und Grenzen

Lokale Verarbeitung per Design. Video, Audio und Texte dürfen niemals an
Cloud-Dienste gesendet werden. ASR- und Übersetzungs-Engines sind noch nicht
integriert: das Repo enthält Schnittstellen und Pipeline, keinen fertigen
Übersetzer.

Lizenzen, Größen und Leistung der Modelle vor der Verteilung prüfen.
Die Erkennungsqualität kann bei Musik, Soundeffekten, überlappenden
Dialogen oder stark komprimiertem Audio sinken.

## Externe Abhängigkeiten

FFmpeg muss installiert sein; Lizenz je nach Vertriebsart prüfen.

## Entwicklungsstart

    python -m venv .venv
    source .venv/bin/activate
    pip install -e ".[dev]"
    pytest
    tanime

## Erste Plattform

Erste Priorität: Intel-macOS. Zeiten, RAM und Qualität an Videos
verschiedener Längen messen, bevor voller Support erklärt wird.

## Varianten

- **Python** (dieser Ordner, root): Local-first-Desktop-Basis, PySide6 + FFmpeg.
- **Swift** (`Swift/`): native macOS-10.15+-App (AppKit, Swift 5.3, Xcode 12.4),
  echte Zeitstempel via whisper.cpp, MP4-Burn-in, `.srt`-Export.
  Bauen mit `Swift/Build/crea-app-tanime.sh`, CI in `.github/workflows/swift.yml`.

## Monterey auf Mac Pro 2013 (Trashcan): TIPPS und WORKAROUNDS

Gedacht für diesen Mac: **Mac Pro 2013 (MacPro6,1, Trashcan) — 6-Kern-Xeon, 64 GB RAM, doppelte AMD FirePro D500 — mit macOS Monterey (12.x)**, dem letzten offiziellen macOS für dieses Gerät. Catalina wird weiterhin unterstützt: unten zusätzliche Hinweise für Monterey.

- **Xcode auf Monterey**: Das neueste installierbare Xcode ist **14.2** (14.3 braucht Ventura). Baut Intel-nativ: Skripte in `Build/` und `scripts/` laufen unverändert.
- **Erster Start**: Rechtsklick auf die App → Öffnen; dann **Mikrofon** und **Bedienungshilfen** in Systemeinstellungen → Datenschutz & Sicherheit erlauben.
- **CPU, nicht GPU**: Whisper und lokale Engines laufen auf der 6-Kern-CPU — `tiny/base` fast Echtzeit, größere langsamer, aber mit 64 GB OK.
- **WORKAROUND Engines**: Python-Variante (`python -m venv .venv`, PySide6 + Intel-FFmpeg via `brew install ffmpeg`) und **Swift/**-Variante 10.15+, die auch mit Xcode 14.2 baut (`Swift/Build/crea-app-tanime.sh`).

## Lizenz

MIT — siehe `LICENSE`.

<p align="center">BoduareLabs ©</p>
