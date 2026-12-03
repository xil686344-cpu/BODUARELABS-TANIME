#!/bin/bash
# Compila whisper.cpp (CPU) per macOS 10.15+. Serve Xcode CLT + cmake.
# Uso: bash scripts/setup-whisper.sh
set -e
cd "$(dirname "$0")"

command -v cmake >/dev/null || { echo "Serve cmake: brew install cmake (poi rilancia)."; exit 1; }
command -v git >/dev/null || { echo "Serve git (Xcode CLT)."; exit 1; }

if [ ! -d whisper.cpp ]; then
  git clone --depth 1 --branch v1.7.4 https://github.com/ggerganov/whisper.cpp.git
fi
cd whisper.cpp
cmake -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j --config Release

BIN="$PWD/build/bin/whisper-cli"
if [ -x "$BIN" ]; then
  echo "OK: $BIN"
  echo "Prossimo passo: bash scripts/download-model.sh small   (oppure tiny/base)"
else
  echo "Build fallita: $BIN non trovato."
  exit 1
fi
