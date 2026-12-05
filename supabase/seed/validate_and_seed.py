#!/usr/bin/env python3
"""
Valide les contenus éditoriaux de content/<lang>/ et génère un fichier SQL
idempotent pour Supabase.

Usage :
  python3 supabase/seed/validate_and_seed.py --validate-only
  python3 supabase/seed/validate_and_seed.py --output supabase/seed/seed.sql
"""

from __future__ import annotations

import argparse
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


def sql_str(value: str) -> str:
    return "'" + value.replace("'", "''") + "'"


def sql_text_array(values: list[str]) -> str:
    if not values:
        return "'{}'::text[]"
    escaped = ", ".join(sql_str(v) for v in values)
    return f"ARRAY[{escaped}]::text[]"


def sql_jsonb(value: dict[str, Any]) -> str:
    return sql_str(json.dumps(value, ensure_ascii=False)) + "::jsonb"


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


def generate_seed_sql(all_data: dict[str, dict[str, list[dict[str, Any]]]]) -> str:
    lines: list[str] = [
        "-- Fichier généré automatiquement par supabase/seed/validate_and_seed.py",
        "-- Ne pas éditer manuellement : modifiez content/<lang>/*.json puis régénérez.",
        "",
        "begin;",
        "",
    ]

    for lang, dataset in sorted(all_data.items()):
        lines.append(f"-- ==================== LANGUE : {lang} ====================")

        for s in dataset["speeches"]:
            lines.append(
                "insert into public.speeches "
                "(slug, language, title, author, context, level, category, content, word_count, estimated_seconds, focus_skills, license, is_published)\n"
                f"values ({sql_str(s['slug'])}, {sql_str(s['language'])}, {sql_str(s['title'])}, "
                f"{sql_str(s['author'])}, {sql_str(s['context'])}, {sql_str(s['level'])}, "
                f"{sql_str(s['category'])}, {sql_str(s['content'])}, {s['_word_count']}, "
                f"{s['_estimated_seconds']}, {sql_text_array(s['focus_skills'])}, "
                f"{sql_str(s['license'])}, true)\n"
                "on conflict (language, slug) do update set\n"
                "  title = excluded.title,\n"
                "  author = excluded.author,\n"
                "  context = excluded.context,\n"
                "  level = excluded.level,\n"
                "  category = excluded.category,\n"
                "  content = excluded.content,\n"
                "  word_count = excluded.word_count,\n"
                "  estimated_seconds = excluded.estimated_seconds,\n"
                "  focus_skills = excluded.focus_skills,\n"
                "  license = excluded.license,\n"
                "  is_published = true;\n"
            )

        for q in dataset["quotes"]:
            lines.append(
                "insert into public.quotes (slug, language, text, author, theme, default_tone, is_published)\n"
                f"values ({sql_str(q['slug'])}, {sql_str(q['language'])}, {sql_str(q['text'])}, "
                f"{sql_str(q['author'])}, {sql_str(q['theme'])}, {sql_str(q['default_tone'])}, true)\n"
                "on conflict (language, slug) do update set\n"
                "  text = excluded.text,\n"
                "  author = excluded.author,\n"
                "  theme = excluded.theme,\n"
                "  default_tone = excluded.default_tone,\n"
                "  is_published = true;\n"
            )

        for t in dataset["tips"]:
            lines.append(
                "insert into public.tips "
                "(slug, language, title, pillar, summary, body_markdown, read_minutes, related_speech_slugs, is_published)\n"
                f"values ({sql_str(t['slug'])}, {sql_str(t['language'])}, {sql_str(t['title'])}, "
                f"{sql_str(t['pillar'])}, {sql_str(t['summary'])}, {sql_str(t['body_markdown'])}, "
                f"{t['read_minutes']}, {sql_text_array(t.get('related_speech_slugs', []))}, true)\n"
                "on conflict (language, slug) do update set\n"
                "  title = excluded.title,\n"
                "  pillar = excluded.pillar,\n"
                "  summary = excluded.summary,\n"
                "  body_markdown = excluded.body_markdown,\n"
                "  read_minutes = excluded.read_minutes,\n"
                "  related_speech_slugs = excluded.related_speech_slugs,\n"
                "  is_published = true;\n"
            )

        for e in dataset["exercises"]:
            lines.append(
                "insert into public.exercises "
                "(slug, language, type, title, difficulty, prompt_content, config, is_published)\n"
                f"values ({sql_str(e['slug'])}, {sql_str(e['language'])}, {sql_str(e['type'])}, "
                f"{sql_str(e['title'])}, {sql_str(e['difficulty'])}, {sql_str(e['prompt_content'])}, "
                f"{sql_jsonb(e['config'])}, true)\n"
                "on conflict (language, slug) do update set\n"
                "  type = excluded.type,\n"
                "  title = excluded.title,\n"
                "  difficulty = excluded.difficulty,\n"
                "  prompt_content = excluded.prompt_content,\n"
                "  config = excluded.config,\n"
                "  is_published = true;\n"
            )

    lines.append("commit;")
    return "\n".join(lines) + "\n"


def main() -> int:
    parser = argparse.ArgumentParser(description="Valide et génère le seed SQL d'Elokent.")
    parser.add_argument(
        "--validate-only",
        action="store_true",
        help="Valide uniquement les fichiers JSON sans générer de SQL.",
    )
    parser.add_argument(
        "--output",
        type=Path,
        default=ROOT_DIR / "supabase" / "seed" / "seed.sql",
        help="Chemin de sortie du fichier SQL généré.",
    )
    args = parser.parse_args()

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

    if not args.validate_only:
        sql = generate_seed_sql(all_data)
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(sql, encoding="utf-8")
        print(f"Fichier SQL généré : {args.output}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
