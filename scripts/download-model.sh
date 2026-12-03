#!/bin/bash
# Scarica il modello whisper multilingue.
# tiny ~75 MB (veloce) | base ~142 MB (equilibrato) | small ~466 MB (consigliato per anime/giapponese)
# Uso: bash scripts/download-model.sh [tiny|base|small]
set -e
VARIANT="${1:-base}"
case "$VARIANT" in
  tiny|base|small) ;;
  *) echo "Uso: $0 [tiny|base|small]"; exit 1 ;;
esac

DEST="$HOME/Library/Application Support/Tanime/models"
mkdir -p "$DEST"
FILE="ggml-$VARIANT.bin"
URL="https://huggingface.co/ggerganov/whisper.cpp/resolve/main/$FILE"

if [ -f "$DEST/$FILE" ]; then
  echo "Già presente: $DEST/$FILE"
  exit 0
fi
echo "Scarico $FILE in $DEST ..."
curl -L --fail -o "$DEST/$FILE" "$URL"
echo "OK: $DEST/$FILE ($(du -h "$DEST/$FILE" | cut -f1))"
echo "Verifica licenza/uso del modello sulla model card prima di ridistribuirlo."
