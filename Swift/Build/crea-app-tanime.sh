#!/bin/bash
# Crea Tanime.app dal pacchetto Swift (macOS 10.15+, Xcode 12.4).
set -e
cd "$(dirname "$0")/.."

swift build -c release

BIN="$(swift build -c release --show-bin-path)/TanimeApp"
APP="Tanime.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/"
cp Resources/Info.plist "$APP/Contents/"
cp scripts/argos_bridge.py "$APP/Contents/Resources/"

# Impacchetta whisper-cli se già compilato (altrimenti: scripts/setup-whisper.sh).
if [ -x "scripts/whisper.cpp/build/bin/whisper-cli" ]; then
  cp "scripts/whisper.cpp/build/bin/whisper-cli" "$APP/Contents/MacOS/"
  echo "whisper-cli impacchettato nella app."
else
  echo "NOTA: whisper-cli non trovato — la trascrizione chiederà di compilare"
  echo "con bash scripts/setup-whisper.sh (vedi README.md)."
fi

echo "Creata $APP — trascinala in Applicazioni (primo avvio: click destro → Apri)."
