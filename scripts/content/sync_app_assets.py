#!/usr/bin/env python3
"""Copie le contenu embarqué (discours, orateurs, diction) de `content/` vers `app/assets/content/`.

Flutter n'embarque que des fichiers situés sous `app/`. `content/` reste la
source de vérité ; ce script en produit la copie embarquée.

    python3 scripts/content/sync_app_assets.py          # met la copie à jour
    python3 scripts/content/sync_app_assets.py --check  # échoue si elle diffère (CI)
"""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "content"
TARGET = ROOT / "app" / "assets" / "content"
FILES = (
    "orators.json",
    "fr/speeches.json",
    "fr/tongue_twisters.json",
    "fr/tips.json",
    "fr/quotes.json",
    "fr/exercises.json",
    "en/speeches.json",
)


def main() -> int:
    check = "--check" in sys.argv[1:]
    stale = []
    for name in FILES:
        data = (SOURCE / name).read_bytes()
        target = TARGET / name
        if target.exists() and target.read_bytes() == data:
            continue
        stale.append(name)
        if not check:
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(data)
    if check and stale:
        print("Copie embarquée périmée : " + ", ".join(stale))
        print("Lancer : python3 scripts/content/sync_app_assets.py")
        return 1
    print(f"Contenu embarqué à jour ({len(stale)} fichier(s) {'à copier' if check else 'copié(s)'}).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
