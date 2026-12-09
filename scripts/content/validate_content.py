#!/usr/bin/env python3
"""
Valide les contenus éditoriaux de content/<lang>/ (discours, citations,
astuces, exercices). Utilisé par la CI ; l'import en base sera assuré par un
seeder Laravel (voir docs/superpowers/specs/2026-12-09-backend-laravel-design.md).

Usage :
  python3 scripts/content/validate_content.py
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path
from typing import Any

ROOT_DIR = Path(__file__).resolve().parents[2]
CONTENT_DIR = ROOT_DIR / "content"

VALID_LEVELS = {"beginner", "intermediate", "advanced", "expert"}
VALID_CATEGORIES = {
    "inspiration",
    "plaidoyer",
    "storytelling",
    "classique",
    "professionnel",
    "esprit",
}
VALID_PILLARS = {
    "voix_souffle",
    "diction",
    "rythme_silences",
    "rhetorique",
    "posture_trac",
}
VALID_EXERCISE_TYPES = {"tongue_twister", "breathing", "improvisation"}
VALID_EXERCISE_DIFFICULTIES = {"beginner", "intermediate", "advanced"}
VALID_LICENSES = {"Public Domain", "CC BY-SA 4.0"}
SLUG_RE = re.compile(r"^[a-z0-9]+(?:-[a-z0-9]+)*$")
TAG_RE = re.compile(r"\[([a-z]+)\]")
ALLOWED_INLINE_TAGS = {"pause", "silence", "respire"}
DEFAULT_WPM = 135


def count_spoken_words(content: str) -> int:
    """Compte les mots prononcés en excluant les balises d'éloquence et notes de ton."""
    lines = [
        line for line in content.splitlines() if not line.strip().startswith("> [Ton")
    ]
    cleaned = "\n".join(lines)
    cleaned = re.sub(r"\[(pause|silence|respire)\]", " ", cleaned)
    cleaned = cleaned.replace("**", "")
    words = re.findall(r"[A-Za-zÀ-ÖØ-öø-ÿ0-9]+(?:['’][A-Za-zÀ-ÖØ-öø-ÿ0-9]+)?", cleaned)
    return len(words)


def validate_language_dir(lang_dir: Path) -> tuple[list[str], dict[str, list[dict[str, Any]]]]:
    errors: list[str] = []
    lang = lang_dir.name
    data: dict[str, list[dict[str, Any]]] = {}

    for name in ("speeches", "quotes", "tips", "exercises"):
        path = lang_dir / f"{name}.json"
        if not path.exists():
            errors.append(f"[{lang}] Fichier manquant : {path}")
            data[name] = []
            continue
        try:
            loaded = json.loads(path.read_text(encoding="utf-8"))
        except json.JSONDecodeError as exc:
            errors.append(f"[{lang}] JSON invalide dans {path.name} : {exc}")
            data[name] = []
            continue
        if not isinstance(loaded, list):
            errors.append(f"[{lang}] {path.name} doit contenir un tableau JSON.")
            data[name] = []
            continue
        data[name] = loaded

    # 1. Validation des discours
    speech_slugs: set[str] = set()
    for idx, item in enumerate(data["speeches"]):
        prefix = f"[{lang}/speeches.json#{idx}]"
        slug = item.get("slug", "")
        if not SLUG_RE.match(slug):
            errors.append(f"{prefix} slug invalide : {slug!r}")
        elif slug in speech_slugs:
            errors.append(f"{prefix} slug en doublon : {slug!r}")
        speech_slugs.add(slug)

        if item.get("language") != lang:
            errors.append(f"{prefix} language={item.get('language')!r} ne correspond pas à {lang!r}")
        for field in ("title", "author", "context", "content"):
            if not isinstance(item.get(field), str) or not item[field].strip():
                errors.append(f"{prefix} champ obligatoire vide : {field}")
        if item.get("level") not in VALID_LEVELS:
            errors.append(f"{prefix} level invalide : {item.get('level')!r}")
        if item.get("category") not in VALID_CATEGORIES:
            errors.append(f"{prefix} category invalide : {item.get('category')!r}")
        if item.get("license") not in VALID_LICENSES:
            errors.append(f"{prefix} license invalide : {item.get('license')!r}")
        skills = item.get("focus_skills")
        if not isinstance(skills, list) or not (1 <= len(skills) <= 4):
            errors.append(f"{prefix} focus_skills doit contenir 1 à 4 éléments")

        content = item.get("content", "")
        for tag in TAG_RE.findall(content):
            if tag not in ALLOWED_INLINE_TAGS:
                errors.append(f"{prefix} balise inconnue : [{tag}]")

        wc = count_spoken_words(content)
        if wc == 0:
            errors.append(f"{prefix} aucun mot détecté dans content")
        item["_word_count"] = wc
        item["_estimated_seconds"] = max(15, round(wc / DEFAULT_WPM * 60))

    # 2. Validation des citations
    quote_slugs: set[str] = set()
    for idx, item in enumerate(data["quotes"]):
        prefix = f"[{lang}/quotes.json#{idx}]"
        slug = item.get("slug", "")
        if not SLUG_RE.match(slug):
            errors.append(f"{prefix} slug invalide : {slug!r}")
        elif slug in quote_slugs:
            errors.append(f"{prefix} slug en doublon : {slug!r}")
        quote_slugs.add(slug)
        if item.get("language") != lang:
            errors.append(f"{prefix} language incohérent")
        for field in ("text", "author", "theme", "default_tone"):
            if not isinstance(item.get(field), str) or not item[field].strip():
                errors.append(f"{prefix} champ obligatoire vide : {field}")

    # 3. Validation des astuces
    tip_slugs: set[str] = set()
    for idx, item in enumerate(data["tips"]):
        prefix = f"[{lang}/tips.json#{idx}]"
        slug = item.get("slug", "")
        if not SLUG_RE.match(slug):
            errors.append(f"{prefix} slug invalide : {slug!r}")
        elif slug in tip_slugs:
            errors.append(f"{prefix} slug en doublon : {slug!r}")
        tip_slugs.add(slug)
        if item.get("language") != lang:
            errors.append(f"{prefix} language incohérent")
        if item.get("pillar") not in VALID_PILLARS:
            errors.append(f"{prefix} pillar invalide : {item.get('pillar')!r}")
        for field in ("title", "summary", "body_markdown"):
            if not isinstance(item.get(field), str) or not item[field].strip():
                errors.append(f"{prefix} champ obligatoire vide : {field}")
        rm = item.get("read_minutes")
        if not isinstance(rm, int) or not (1 <= rm <= 15):
            errors.append(f"{prefix} read_minutes invalide : {rm!r}")
        for rel in item.get("related_speech_slugs", []):
            if rel not in speech_slugs:
                errors.append(f"{prefix} related_speech_slug introuvable : {rel!r}")

    # 4. Validation des exercices
    ex_slugs: set[str] = set()
    for idx, item in enumerate(data["exercises"]):
        prefix = f"[{lang}/exercises.json#{idx}]"
        slug = item.get("slug", "")
        if not SLUG_RE.match(slug):
            errors.append(f"{prefix} slug invalide : {slug!r}")
        elif slug in ex_slugs:
            errors.append(f"{prefix} slug en doublon : {slug!r}")
        ex_slugs.add(slug)
        if item.get("language") != lang:
            errors.append(f"{prefix} language incohérent")
        if item.get("type") not in VALID_EXERCISE_TYPES:
            errors.append(f"{prefix} type invalide : {item.get('type')!r}")
        if item.get("difficulty") not in VALID_EXERCISE_DIFFICULTIES:
            errors.append(f"{prefix} difficulty invalide : {item.get('difficulty')!r}")
        for field in ("title", "prompt_content"):
            if not isinstance(item.get(field), str) or not item[field].strip():
                errors.append(f"{prefix} champ obligatoire vide : {field}")
        if not isinstance(item.get("config"), dict):
            errors.append(f"{prefix} config doit être un objet JSON")

    return errors, data


def main() -> int:
    lang_dirs = sorted(p for p in CONTENT_DIR.iterdir() if p.is_dir())
    if not lang_dirs:
        print("Erreur : aucun dossier de langue trouvé dans content/", file=sys.stderr)
        return 1

    all_errors: list[str] = []
    all_data: dict[str, dict[str, list[dict[str, Any]]]] = {}

    for lang_dir in lang_dirs:
        errors, dataset = validate_language_dir(lang_dir)
        all_errors.extend(errors)
        all_data[lang_dir.name] = dataset

    if all_errors:
        print("Erreurs de validation détectées :", file=sys.stderr)
        for err in all_errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    total_speeches = sum(len(d["speeches"]) for d in all_data.values())
    total_quotes = sum(len(d["quotes"]) for d in all_data.values())
    total_tips = sum(len(d["tips"]) for d in all_data.values())
    total_exercises = sum(len(d["exercises"]) for d in all_data.values())
    print(
        f"Validation réussie ({len(all_data)} langue(s)) : "
        f"{total_speeches} discours, {total_quotes} citations, "
        f"{total_tips} astuces, {total_exercises} exercices."
    )

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
