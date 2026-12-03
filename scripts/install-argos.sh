#!/bin/bash
# Installa Argos Translate (offline) + pacchetti per le coppie più usate.
# Uso: bash scripts/install-argos.sh [en_it] [ja_en] ...
# Se non dai coppie, installa: ja_en en_it en_es en_fr en_de
set -e
PAIRS=("$@")
if [ ${#PAIRS[@]} -eq 0 ]; then
  PAIRS=(ja_en en_it en_es en_fr en_de)
fi

python3 -m pip install --upgrade argostranslate 2>/dev/null || pip3 install --upgrade argostranslate

for P in "${PAIRS[@]}"; do
  FROM="${P%%_*}"
  TO="${P##*_}"
  echo "== Coppia $FROM -> $TO =="
  python3 - "$FROM" "$TO" <<'EOF'
import sys
from argostranslate import package as P
fr, to = sys.argv[1], sys.argv[2]
P.update_package_index()
pkgs = [p for p in P.get_available_packages() if p.from_code == fr and p.to_code == to]
if not pkgs:
    print("Nessun pacchetto %s->%s nel catalogo." % (fr, to))
    sys.exit(1)
P.install_package(pkgs[0])
print("Installato %s->%s." % (fr, to))
EOF
done
echo "OK. Verifica in app: la riga argos deve dire pronto."
