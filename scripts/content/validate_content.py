#!/usr/bin/env python3
"""
Valide les contenus éditoriaux de content/<lang>/ (discours, citations,
astuces, exercices) et le référentiel des orateurs content/orators.json. Utilisé par la CI ; l'import en base sera assuré par un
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
    "ia",
    "manga",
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
MIN_TONGUE_TWISTERS_PER_LEVEL = 6
REFERENCE_LANG = "fr"  # seule langue qui doit fournir tous les fichiers
ORATORS_PATH = CONTENT_DIR / "orators.json"

VALID_THEMES = {
    "liberté", "justice", "paix", "égalité", "éducation", "indépendance",
    "courage", "démocratie", "droits des femmes", "abolition",
    "science et progrès", "humanité",
    "écologie", "leadership", "travail et vocation",
    "numérique et IA", "résilience", "liens et société",
}
VALID_REGIONS = {"Europe", "Afrique", "Amériques", "Asie", "Océanie"}
VALID_ROLES = {
    "chef d'État", "parlementaire", "militant",
    "penseur ou scientifique", "chef militaire ou religieux",
}
# Domaine public strict : 70 ans après la mort (année courante 2026).
# Un orateur mort plus tard n'est accepté que si license_basis le justifie
# explicitement par la « règle de la durée la plus courte » (pays hors UE).
PD_LAST_DEATH_YEAR = 1955
SHORTER_TERM_MARKER = "durée la plus courte"
DATE_RE = re.compile(r"^\d{4}(-\d{2}(-\d{2})?)?$")
# Fourchettes de longueur conseillées par niveau (avertissement seulement).
LEVEL_WORDS = {
    "beginner": (40, 140),
    "intermediate": (120, 260),
    "advanced": (240, 460),
    "expert": (300, 720),
}


def validate_orators() -> tuple[list[str], dict[str, dict[str, Any]]]:
    """Valide content/orators.json (facultatif) et renvoie les orateurs par slug."""
    errors: list[str] = []
    if not ORATORS_PATH.exists():
        return errors, {}
    try:
        loaded = json.loads(ORATORS_PATH.read_text(encoding="utf-8"))
    except json.JSONDecodeError as exc:
        return [f"[orators.json] JSON invalide : {exc}"], {}
    if not isinstance(loaded, list):
        return ["[orators.json] doit contenir un tableau JSON."], {}

    orators: dict[str, dict[str, Any]] = {}
    for idx, item in enumerate(loaded):
        prefix = f"[orators.json#{idx}]"
        slug = item.get("slug", "")
        if not SLUG_RE.match(slug):
            errors.append(f"{prefix} slug invalide : {slug!r}")
        elif slug in orators:
            errors.append(f"{prefix} slug en doublon : {slug!r}")
        for field in ("name", "country", "bio"):
            if not isinstance(item.get(field), str) or not item[field].strip():
                errors.append(f"{prefix} champ obligatoire vide : {field}")
        born, died = item.get("born"), item.get("died")
        if not isinstance(born, int):
            errors.append(f"{prefix} born doit être une année (entier)")
        if died is not None and not isinstance(died, int):
            errors.append(f"{prefix} died doit être une année (entier) ou null")
        if item.get("region") not in VALID_REGIONS:
            errors.append(f"{prefix} region invalide : {item.get('region')!r}")
        if item.get("role") not in VALID_ROLES:
            errors.append(f"{prefix} role invalide : {item.get('role')!r}")
        orators[slug] = item
    return errors, orators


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


def validate_language_dir(
    lang_dir: Path,
    orators: dict[str, dict[str, Any]],
    warnings: list[str],
) -> tuple[list[str], dict[str, list[dict[str, Any]]]]:
    errors: list[str] = []
    lang = lang_dir.name
    data: dict[str, list[dict[str, Any]]] = {}

    for name in ("speeches", "quotes", "tips", "exercises", "tongue_twisters"):
        path = lang_dir / f"{name}.json"
        if not path.exists():
            if name == "speeches" or lang == REFERENCE_LANG:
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

        # Champs « grands orateurs » (facultatifs, contrôlés s'ils sont présents)
        orator_slug = item.get("orator")
        orator = None
        if orator_slug is not None:
            orator = orators.get(orator_slug)
            if orator is None:
                errors.append(f"{prefix} orator introuvable dans orators.json : {orator_slug!r}")
        date = item.get("date")
        if date is not None and (not isinstance(date, str) or not DATE_RE.match(date)):
            errors.append(f"{prefix} date invalide (AAAA, AAAA-MM ou AAAA-MM-JJ) : {date!r}")
        themes = item.get("themes")
        if themes is not None:
            if not isinstance(themes, list) or not (1 <= len(themes) <= 3):
                errors.append(f"{prefix} themes doit contenir 1 à 3 éléments")
            else:
                for theme in themes:
                    if theme not in VALID_THEMES:
                        errors.append(f"{prefix} thème inconnu : {theme!r}")
        if item.get("license") == "Public Domain":
            for field in ("source_url", "license_basis"):
                if not isinstance(item.get(field), str) or not item[field].strip():
                    errors.append(f"{prefix} {field} obligatoire pour un texte du domaine public")
            if orator_slug is None:
                errors.append(f"{prefix} orator obligatoire pour un texte du domaine public")
            died = (orator or {}).get("died")
            basis = item.get("license_basis") or ""
            if isinstance(died, int) and died > PD_LAST_DEATH_YEAR and SHORTER_TERM_MARKER not in basis:
                errors.append(
                    f"{prefix} orateur mort en {died} : pas dans le domaine public en France "
                    f"sans justification « {SHORTER_TERM_MARKER} » dans license_basis"
                )
        low_high = LEVEL_WORDS.get(item.get("level"))
        if low_high and orator_slug is not None and not (low_high[0] <= wc <= low_high[1]):
            warnings.append(
                f"{prefix} {wc} mots, hors de la fourchette conseillée {low_high} pour {item.get('level')}"
            )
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

    # 5. Validation des phrases difficiles (diction)
    tw_slugs: set[str] = set()
    for idx, item in enumerate(data["tongue_twisters"]):
        prefix = f"[{lang}/tongue_twisters.json#{idx}]"
        slug = item.get("slug", "")
        if not SLUG_RE.match(slug):
            errors.append(f"{prefix} slug invalide : {slug!r}")
        elif slug in tw_slugs:
            errors.append(f"{prefix} slug en doublon : {slug!r}")
        tw_slugs.add(slug)
        if item.get("language") != lang:
            errors.append(f"{prefix} language incohérent")
        if item.get("level") not in VALID_LEVELS:
            errors.append(f"{prefix} level invalide : {item.get('level')!r}")
        for field in ("text", "focus", "tip"):
            if not isinstance(item.get(field), str) or not item[field].strip():
                errors.append(f"{prefix} champ obligatoire vide : {field}")
        segments = item.get("segments")
        if (
            not isinstance(segments, list)
            or len(segments) < 2
            or not all(isinstance(seg, str) and seg.strip() for seg in segments)
        ):
            errors.append(f"{prefix} segments doit lister au moins 2 morceaux non vides")
        elif "".join(segments).replace(" ", "") != str(item.get("text", "")).replace(" ", ""):
            # Mis bout à bout, les segments doivent redonner la phrase.
            errors.append(f"{prefix} les segments ne redonnent pas le texte")
    if lang == REFERENCE_LANG:
        for level in sorted(VALID_LEVELS):
            count = sum(1 for item in data["tongue_twisters"] if item.get("level") == level)
            if count < MIN_TONGUE_TWISTERS_PER_LEVEL:
                errors.append(
                    f"[{lang}/tongue_twisters.json] niveau {level} : {count} phrase(s), "
                    f"minimum {MIN_TONGUE_TWISTERS_PER_LEVEL}"
                )

    return errors, data


def main() -> int:
    lang_dirs = sorted(p for p in CONTENT_DIR.iterdir() if p.is_dir())
    if not lang_dirs:
        print("Erreur : aucun dossier de langue trouvé dans content/", file=sys.stderr)
        return 1

    all_errors, orators = validate_orators()
    warnings: list[str] = []
    all_data: dict[str, dict[str, list[dict[str, Any]]]] = {}

    for lang_dir in lang_dirs:
        errors, dataset = validate_language_dir(lang_dir, orators, warnings)
        all_errors.extend(errors)
        all_data[lang_dir.name] = dataset

    for warn in warnings:
        print(f"  ! {warn}")

    if all_errors:
        print("Erreurs de validation détectées :", file=sys.stderr)
        for err in all_errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    total_speeches = sum(len(d["speeches"]) for d in all_data.values())
    total_quotes = sum(len(d["quotes"]) for d in all_data.values())
    total_tips = sum(len(d["tips"]) for d in all_data.values())
    total_exercises = sum(len(d["exercises"]) for d in all_data.values())
    total_twisters = sum(len(d["tongue_twisters"]) for d in all_data.values())
    print(
        f"Validation réussie ({len(all_data)} langue(s)) : "
        f"{total_speeches} discours, {total_quotes} citations, "
        f"{total_tips} astuces, {total_exercises} exercices, "
        f"{total_twisters} phrases difficiles, {len(orators)} orateurs."
    )

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
