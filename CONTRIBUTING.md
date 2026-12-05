# Contribuer à Elokent

Merci de votre intérêt pour **Elokent** ! Ce projet open source est conçu pour être accessible aussi bien aux développeurs qu'aux passionnés d'éloquence, de théâtre, d'enseignement et de développement personnel.

---

## Façons de contribuer

1. **Enrichir le contenu éditorial (`content/fr/`)** — Aucune compétence en programmation requise !
   - Proposer un discours libre de droits (domaine public) ou une création originale annotée.
   - Ajouter des citations vérifiées, des fiches d'astuces, des virelangues ou des sujets d'improvisation.
   - Relire et améliorer les balises `[pause]`, `[silence]`, `[respire]` et `**emphase**`.
2. **Développer l'application (`app/` & `supabase/`)**
   - Corriger un bug, améliorer le téléprompteur, ajouter des tests ou travailler sur un jalon de la roadmap.
3. **Traduire l'application**
   - Ajouter un nouveau fichier `app/lib/l10n/app_<lang>.arb` et un dossier `content/<lang>/`.

---

## Workflow Git

1. Forkez le dépôt et créez une branche dédiée :
   - `feat/nom-fonctionnalite`
   - `fix/description-bug`
   - `content/nom-du-discours`
   - `docs/sujet`
2. Vérifiez vos modifications localement :
   - Pour le contenu : `python3 supabase/seed/validate_and_seed.py --validate-only`
   - Pour l'application Flutter :
     ```bash
     cd app
     flutter analyze
     flutter test
     ```
3. Ouvrez une Pull Request claire expliquant votre changement.

---

## Règles pour le contenu éditorial

- Respectez scrupuleusement le format décrit dans [docs/CONTENT_FORMAT.md](docs/CONTENT_FORMAT.md).
- **Droits d'auteur** : n'ajoutez jamais de texte encore protégé par le droit d'auteur. Privilégiez les œuvres du domaine public (auteur décédé depuis plus de 70 ans) ou vos créations originales sous licence `CC BY-SA 4.0`.
- Vérifiez toujours l'attribution exacte des citations.

---

## Code de conduite

En participant à ce projet, vous acceptez de respecter notre [Code de conduite](CODE_OF_CONDUCT.md).
