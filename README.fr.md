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

## Licence

MIT — voir `LICENSE`.

<p align="center">BoduareLabs ©</p>
