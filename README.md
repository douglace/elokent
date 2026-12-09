# Elokent

**Application mobile open source pour apprendre et pratiquer l'éloquence à voix haute.**

Entraînez-vous au quotidien grâce à un téléprompteur pédagogique, des discours progressifs (de Débutant à Expert), des citations à déclamer, des fiches d'astuces concrètes, des exercices de diction/souffle/improvisation et un suivi de progression personnel.

---

## Fonctionnalités clés

- **Téléprompteur pédagogique** : défilement fluide de bas en haut, vitesse calibrée en mots/minute (MPM), zone de focus, et repères visuels d'éloquence (`[pause]`, `[silence]`, `[respire]`, `**accentuation**`).
- **Discours progressifs (Débutant → Expert)** : textes libres de droits et créations originales classés par niveau, durée et compétences travaillées.
- **Enregistrement audio 100 % local** : réécoutez-vous en toute confidentialité et auto-évaluez votre clarté, votre rythme et votre présence.
- **Mes discours** : rédigez ou importez (`.txt` / `.md`) vos propres discours (oral, soutenance, pitch, mariage) pour les répéter au prompteur.
- **Citations & mode « Déclamer »** : travaillez l'intention et la musicalité de votre voix en 15 secondes.
- **Astuces d'éloquence** : micro-fiches actionnables reliées directement à des discours d'application.
- **Exercices pratiques** : virelangues, guide de respiration animé, improvisation chronométrée.
- **Routine 5 min/jour & Progrès** : séries quotidiennes (*streaks*), temps parlé et historique de sessions.

---

## Stack technique

- **Mobile** : Flutter (Dart) — iOS & Android
- **Données** : local-first (SQLite sur l'appareil), aucun compte requis
- **Backend (après le MVP)** : Laravel + PostgreSQL pour le compte facultatif, la synchronisation et les services hébergés — voir la [décision backend](docs/superpowers/specs/2026-12-09-backend-laravel-design.md)
- **Internationalisation** : Français en V1 (`app_fr.arb`), architecture prête pour d'autres langues
- **Direction visuelle** : Charte officielle *Élo / Fredoka & Nunito / Bleu azur* (mode clair par défaut, téléprompteur en mode sombre confortable — voir [CHARTE_GRAPHIQUE.md](docs/CHARTE_GRAPHIQUE.md))

---

## Structure du projet

```text
elokent/
├── app/                # Application mobile Flutter
├── content/fr/         # Discours, citations, astuces et exercices (JSON)
├── docs/               # Cahier des Charges (CDC), architecture et format de contenu
└── scripts/content/    # Validation des contenus éditoriaux
```

Documentation détaillée :
- [Périmètre MVP validé](docs/MVP.md)
- [Plan technique du MVP](docs/superpowers/plans/2026-12-06-mvp.md)
- [Cahier des Charges complet](docs/CDC.md)
- [Charte graphique officielle](docs/CHARTE_GRAPHIQUE.md) ([planche interactive](docs/elokent-charte-officielle.html))
- [Architecture technique](docs/ARCHITECTURE.md)
- [Décision backend (Laravel)](docs/superpowers/specs/2026-12-09-backend-laravel-design.md)
- [Format des contenus & balises d'éloquence](docs/CONTENT_FORMAT.md)
- [Guide de contribution](CONTRIBUTING.md)

---

## Démarrage rapide (Développement)

### Prérequis
- Flutter 3.38+ / Dart 3.10+
- Python 3 (pour la validation des contenus)

Aucun serveur n'est nécessaire : l'application fonctionne entièrement en local.

### 1. Valider les contenus éditoriaux
```bash
python3 scripts/content/validate_content.py
```

### 2. Lancer l'application Flutter
```bash
cd app
flutter pub get
flutter gen-l10n
flutter run
```

---

### Tester le premier lancement dans Chrome

Depuis la racine du dépôt, lancez l’application en mode invité :

```bash
cd app
flutter pub get
flutter run -d chrome --no-web-resources-cdn
```

Choisissez un objectif, un niveau et une durée, puis sélectionnez **Continuer sans compte**.
Rechargez la page à la même adresse pour vérifier que l’application rouvre **Aujourd’hui** avec la durée enregistrée.
Les données web sont stockées dans SQLite via IndexedDB, par origine. Gardez un seul onglet Elokent ouvert par origine.
Le module `app/web/sqlite3.wasm` provient du bundle DevTools de Drift 2.28.2 et fonctionne avec `sqlite3` 2.9.4.

## Contribuer

Les contributions sont les bienvenues — aussi bien en **code** (Flutter, tests, puis backend Laravel) qu'en **contenu éditorial** (discours du domaine public ou originaux, citations, astuces, virelangues, traductions).

Consultez [CONTRIBUTING.md](CONTRIBUTING.md) pour commencer.

---

## Licences

- **Code source** : licence [MIT](LICENSE)
- **Contenus éditoriaux originaux** (`content/`) : licence Creative Commons Attribution - Partage dans les Mêmes Conditions 4.0 International (**CC BY-SA 4.0**), sauf mention `Public Domain` pour les textes du domaine public.
