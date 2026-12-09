# Architecture technique — Elokent

## Vue d'ensemble

Elokent repose sur une séparation claire entre :
1. **L'application mobile (`app/`)** développée en **Flutter** avec une organisation **feature-first**.
2. **Le stockage local** (SQLite sur l'appareil) : source de vérité, l'application fonctionne entièrement hors ligne et sans compte.
3. **Le patrimoine éditorial (`content/`)** versionné en JSON, validé par `scripts/content/validate_content.py`.
4. **Le backend (après le MVP)** : **Laravel + PostgreSQL** (dossier `backend/` à venir) pour le compte facultatif, la synchronisation et les services hébergés. Voir la [décision backend](superpowers/specs/2026-12-09-backend-laravel-design.md).

---

## 1. Architecture Flutter (`app/lib/`)

```text
app/lib/
├── main.dart                      # Point d'entrée, ProviderScope
├── app.dart                       # MaterialApp.router, thème officiel Élo (clair/sombre), i18n
├── l10n/                          # Fichiers ARB (app_fr.arb, prêt pour app_en.arb...)
├── core/
│   ├── data/                      # Stockage local SQLite (natif + web), providers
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

## 2. Backend Laravel (cible post-MVP)

- **Instance officielle unique** sur VPS (Docker compose) : nginx + PHP-FPM (Laravel), PostgreSQL, Redis + Horizon.
- **Authentification** : Laravel Sanctum (tokens d'API pour l'app mobile). Le compte reste facultatif.
- **Synchronisation** : endpoint `/api/sync` push/pull idempotent ; chaque enregistrement porte un UUID généré sur l'appareil, ce qui empêche toute double récompense.
- **Autorisation** : Policies Laravel ; droits d'accès aux services payants dans une table `entitlements`, indépendante du moyen de paiement.
- **Back-office éditorial** : Filament ; les contenus de `content/` sont importés par un seeder.
- **Audio** : jamais envoyé implicitement. Le coaching IA traite uniquement les enregistrements que l'utilisateur choisit d'envoyer, puis les supprime.

Détails, approches écartées (Supabase, hybride, Firebase) et points ouverts : [décision backend](superpowers/specs/2026-12-09-backend-laravel-design.md).
