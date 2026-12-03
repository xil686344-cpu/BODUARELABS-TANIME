🇬🇧 **English** · [🇮🇹 Italiano](README.it.md) · [🇪🇸 Español](README.es.md) · [🇫🇷 Français](README.fr.md) · [🇩🇪 Deutsch](README.de.md)

# TANIME

![TANIME demo: anime scene with translated subtitles](docs/demo-tanime-en.gif)

Desktop app, local-first, that generates translated subtitles from video,
with timestamps synced to the original speech segments.

![TANIME preview with subtitles](docs/screenshot-tanime-en.png)

## Planned flow

1. Load a video from your device.
2. Detect the spoken language, or select it manually.
3. Transcribe the audio with timestamps.
4. Translate the segments keeping the same timing.
5. Review and edit subtitles and sync.
6. Export an SRT file and/or a copy of the video with hardcoded subtitles.

_Overlapping voices (flashbacks, crowd murmur) are layered: protagonist on top,
background chatter below — roles remain editable._

## Privacy and limits

Local processing by design. Video, audio and text must never be sent to
cloud services. ASR and translation engines are not integrated yet: the
tree holds interfaces and pipeline, not a working translator.

Check model licenses, sizes and performance before distributing.
Recognition quality can drop with music, sound effects, overlapping
dialogue or heavily compressed audio.

## External dependencies

FFmpeg must be installed; check its license for your distribution mode.

## Dev start

    python -m venv .venv
    source .venv/bin/activate
    pip install -e ".[dev]"
    pytest
    tanime

## First platform

Initial priority: Intel macOS. Measure time, RAM and quality on videos of
different lengths before declaring full support.

## Variants

- **Python** (this folder, root): local-first desktop base, PySide6 + FFmpeg.
- **Swift** (`Swift/`): native macOS 10.15+ app (AppKit, Swift 5.3, Xcode 12.4),
  real transcription timestamps via whisper.cpp, MP4 burn-in, `.srt` export.
  Build with `Swift/Build/crea-app-tanime.sh`, CI in `.github/workflows/swift.yml`.

## Monterey on Mac Pro 2013 (Trashcan): TIPS and WORKAROUNDS

Written for this Mac: **Mac Pro 2013 (MacPro6,1, Trashcan) — 6-core Xeon, 64 GB RAM, dual AMD FirePro D500 — running macOS Monterey (12.x)**, the last official macOS for this machine. Catalina is still supported: below are extra notes for Monterey.

- **Xcode on Monterey**: the newest installable Xcode is **14.2** (14.3 needs Ventura). Builds Intel-native: scripts in `Build/` and `scripts/` work as-is.
- **First launch**: right-click the app → Open; then allow **Microphone** and **Accessibility** in System Settings → Privacy & Security.
- **CPU, not GPU**: whisper and local engines run on the 6-core CPU — `tiny/base` models are near real-time, bigger ones slower but fine with 64 GB.
- **WORKAROUND engines**: Python variant (`python -m venv .venv`, PySide6 + Intel FFmpeg via `brew install ffmpeg`) and **Swift/** 10.15+ variant that also builds with Xcode 14.2 (`Swift/Build/crea-app-tanime.sh`).

## License

MIT — see `LICENSE`.

<p align="center">BoduareLabs ©</p>
