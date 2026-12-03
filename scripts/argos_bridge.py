#!/usr/bin/env python3
"""Ponte Argos Translate per TANIME: JSON su stdin -> JSON su stdout.
in:  {"from": "en", "to": "it", "texts": ["Hello.", ...]}
out: {"texts": ["Ciao.", ...]}  oppure  {"error": "..."}
I timestamp NON si toccano: restano quelli del parlato originale.
"""
import json
import sys


def main() -> int:
    try:
        req = json.load(sys.stdin)
    except Exception as exc:
        print(json.dumps({"error": "input non valido: %s" % exc}))
        return 0
    try:
        from_code = req["from"]
        to_code = req["to"]
        texts = req["texts"]
    except KeyError as exc:
        print(json.dumps({"error": "campo mancante: %s" % exc}))
        return 0
    try:
        import argostranslate.translate as T
    except ImportError:
        print(json.dumps({"error": "argostranslate non installato: esegui scripts/install-argos.sh"}))
        return 0
    installed = T.get_installed_languages()
    src = next((lang for lang in installed if lang.code == from_code), None)
    tgt = next((lang for lang in installed if lang.code == to_code), None)
    if src is None or tgt is None:
        print(json.dumps({"error": "coppia %s->%s non installata: vedi scripts/install-argos.sh"
                                    % (from_code, to_code)}))
        return 0
    try:
        translator = src.get_translation(tgt)
        out = [translator.translate(t) for t in texts]
    except Exception as exc:
        print(json.dumps({"error": "traduzione fallita: %s" % exc}))
        return 0
    print(json.dumps({"texts": out}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
