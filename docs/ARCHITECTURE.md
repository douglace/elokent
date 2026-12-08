# Architecture technique — Elokent

## Vue d'ensemble

Elokent repose sur une séparation claire entre :
1. **L'application mobile (`app/`)** développée en **Flutter** avec une organisation **feature-first**.
2. **Le backend open source (`supabase/`)** basé sur **Supabase** (PostgreSQL + Auth + Row Level Security).
3. **Le patrimoine éditorial (`content/`)** versionné en JSON et importable de façon idempotente dans Supabase.

---

## 1. Architecture Flutter (`app/lib/`)

```text
app/lib/
├── main.dart                      # Point d'entrée, initialisation Supabase & ProviderScope
├── app.dart                       # MaterialApp.router, thème officiel Élo (clair/sombre), i18n
├── l10n/                          # Fichiers ARB (app_fr.arb, prêt pour app_en.arb...)
├── core/
│   ├── config/                    # Variables d'environnement Supabase (via --dart-define)
│   ├── router/                    # GoRouter avec navigation par onglets (StatefulShellRoute)
│   ├── theme/                     # Palette officielle Bleu azur / Élo (clair/sombre), polices Fredoka & Nunito embarquées
│   └── widgets/                   # Composants UI réutilisables (Élo, bouton en relief, cartes...)
└── features/
    ├── auth/                      # Connexion, inscription, onboarding
    ├── home/                      # Accueil, routine 5 min/jour, citation du jour
    ├── speeches/                  # Catalogue 4 niveaux, filtres, fiches, Mes discours
    ├── teleprompter/              # Parser de balises d'éloquence, moteur Ticker 60fps, audio local
    ├── exercises/                 # Virelangues, respiration animée, improvisation chronométrée
    ├── quotes/                    # Citations & mode Déclamer
    ├── tips/                      # Fiches astuces reliées aux discours
    └── progress/                  # Streaks, statistiques, historique, profil
```

### Choix clés
- **État** : `flutter_riverpod` pour isoler la logique métier des widgets et faciliter les tests unitaires.
- **Navigation** : `go_router` avec `StatefulShellRoute.indexedStack` pour préserver l'état de chaque onglet (Accueil, Discours, S'entraîner, Culture, Profil).
- **Moteur du téléprompteur** : défilement piloté par `Ticker` + `ScrollController`, calculé dynamiquement à partir du nombre de mots et du réglage `WPM` (mots par minute), afin d'assurer une fluidité constante sur écrans 60 Hz et 120 Hz.
- **Audio local** : enregistrements sauvegardés dans le répertoire privé de l'application (`getApplicationDocumentsDirectory()/recordings/<session_id>.m4a`), sans jamais quitter le téléphone de l'utilisateur.

---

## 2. Sécurité & Modèle de données Supabase

- **Row Level Security (RLS)** activée sur **toutes** les tables (`supabase/migrations/0001_initial_schema.sql`).
- Création automatique du profil (`profiles`) lors de l'inscription via trigger PostgreSQL `on_auth_user_created`.
- Mise à jour atomique du `streak` lors de l'enregistrement d'une session de pratique.
- Clés Supabase injectées au build via `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...` (aucun secret commité dans Git).
