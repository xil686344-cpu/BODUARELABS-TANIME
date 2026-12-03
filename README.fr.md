[🇬🇧 English](README.md) · [🇮🇹 Italiano](README.it.md) · [🇪🇸 Español](README.es.md) · 🇫🇷 **Français** · [🇩🇪 Deutsch](README.de.md)

# TANIME

![Démo de TANIME : scène d'anime avec sous-titres traduits](docs/demo-tanime-fr.gif)

Application de bureau local-first pour générer des sous-titres traduits
de vidéos, avec horodatage synchronisé sur les segments parlés d'origine.

![Aperçu de TANIME avec sous-titres](docs/screenshot-tanime-fr.png)

## Parcours prévu

1. Charger une vidéo depuis l'appareil.
2. Détecter la langue parlée ou la sélectionner manuellement.
3. Transcrire l'audio avec horodatage.
4. Traduire les segments en conservant les mêmes temps.
5. Relire et corriger sous-titres et synchronisation.
6. Exporter un fichier SRT et/ou une copie de la vidéo sous-titrée en dur.

_Les voix superposées (flashbacks, brouhaha) sont séparées : protagoniste
en haut, fond en bas — les rôles restent modifiables._

## Confidentialité et limites

Traitement local par conception. La vidéo, l'audio et les textes ne doivent
jamais être envoyés vers des services cloud. Les moteurs ASR et de traduction
ne sont pas encore intégrés : le dépôt contient interfaces et pipeline,
pas un traducteur fonctionnel.

Vérifier licences, tailles et performances des modèles avant distribution.
La qualité de reconnaissance peut baisser avec musique, effets sonores,
dialogues superposés ou audio très compressé.

## Dépendances externes

FFmpeg doit être installé ; vérifier sa licence selon le mode de distribution.

## Démarrage du développement

    python -m venv .venv
    source .venv/bin/activate
    pip install -e ".[dev]"
    pytest
    tanime

## Première plateforme

Priorité initiale : macOS Intel. Mesurer temps, RAM et qualité sur des vidéos
de durées variées avant de déclarer le support complet.

## Variantes

- **Python** (ce dossier, root) : base bureau local-first, PySide6 + FFmpeg.
- **Swift** (`Swift/`) : app native macOS 10.15+ (AppKit, Swift 5.3, Xcode 12.4),
  horodatage réel via whisper.cpp, burn-in MP4, export `.srt`.
  Compiler avec `Swift/Build/crea-app-tanime.sh`, CI dans `.github/workflows/swift.yml`.

## Monterey sur Mac Pro 2013 (Trashcan) : TIPS et SOLUTIONS

Pensé pour ce Mac : **Mac Pro 2013 (MacPro6,1, Trashcan) — Xeon 6 cœurs, 64 Go de RAM, double AMD FirePro D500 — sous macOS Monterey (12.x)**, le dernier macOS officiel pour cette machine. Catalina reste pris en charge : ci-dessous des notes pour Monterey.

- **Xcode sur Monterey** : le plus récent installable est **14.2** (14.3 exige Ventura). Compile en Intel natif : les scripts de `Build/` et `scripts/` marchent tels quels.
- **Premier lancement** : clic droit sur l'app → Ouvrir ; puis autorise **Micro** et **Accessibilité** dans Réglages Système → Confidentialité et Sécurité.
- **CPU, pas GPU** : whisper et les moteurs locaux tournent sur le CPU 6 cœurs — modèles `tiny/base` quasi temps réel, les gros plus lents mais OK avec 64 Go.
- **WORKAROUND moteurs** : variante Python (`python -m venv .venv`, PySide6 + FFmpeg Intel via `brew install ffmpeg`) et variante **Swift/** 10.15+ qui compile aussi avec Xcode 14.2 (`Swift/Build/crea-app-tanime.sh`).

## Licence

MIT — voir `LICENSE`.

<p align="center">BoduareLabs ©</p>
