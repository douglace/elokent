# Backend Elokent — décision Laravel

> Décision validée le 9 décembre 2026. Remplace Supabase comme backend cible. Le MVP 1.0 sort **sans backend** (local-first) ; ce backend est construit ensuite.

## Intention

Elokent est une application local-first : tout fonctionne hors ligne, sans compte (SQLite, `app/lib/core/data/local_store.dart`). Le serveur n'apporte aucune fonctionnalité essentielle au MVP. Il devient indispensable pour la suite : compte facultatif et synchronisation multi-appareils, puis coaching IA, abonnements, back-office éditorial et communauté.

Le choix de la technologie backend dépend donc moins du MVP que de ce périmètre futur, riche en logique serveur, et de qui va le construire.

## Cadrage

| Sujet | Décision |
|---|---|
| Hébergement | Une instance officielle, sur un VPS existant (≥ 8 Go RAM). L'auto-hébergement par des tiers reste possible (code MIT) mais n'est pas outillé ni prioritaire. |
| Équipe | Un développeur, expérimenté en Laravel/PHP. |
| Périmètre à 12-18 mois | Compte + sync, coaching IA, abonnements payants, back-office éditorial, communauté. |
| Audio | Reste sur le téléphone par défaut. Pour le coaching IA : envoi **opt-in explicite**, enregistrement par enregistrement, supprimé après analyse. |
| Paiement | Non décidé (stores, Stripe, mobile money). Le backend expose un modèle de droits neutre. |
| Échéance | Après la sortie du MVP. |

## Approches considérées

| Approche | Avantages | Inconvénients | Verdict |
|---|---|---|---|
| **Laravel seul + PostgreSQL** | Stack maîtrisée par le mainteneur ; Queues/Horizon, Sanctum, Policies, Filament, Cashier couvrent nativement IA, droits, back-office ; ~1 Go RAM | Auth et sync à écrire (pas d'API générée) ; réécriture du schéma existant | **Retenue** |
| Hybride Supabase + Laravel | Garde l'existant (schéma, RLS) | Deux systèmes à maintenir, double autorisation (RLS + Policies), ~10 conteneurs Supabase | Écartée : complexité sans bénéfice pour un mainteneur seul |
| Supabase seul | Très peu de code serveur au départ | Logique métier en Edge Functions Deno/TS et SQL, hors compétence principale ; devient lourd avec le périmètre futur | Écartée |
| Firebase | Rapide à démarrer | Propriétaire, non auto-hébergeable, verrouillage fournisseur, contraire au positionnement open source | Exclue |

## Architecture cible

```text
VPS (Docker compose)
├─ nginx + PHP-FPM → Laravel 12 (dossier backend/ du monorepo)
│    ├─ Sanctum        tokens d'API pour l'app mobile
│    ├─ /api/sync      push/pull idempotent des données utilisateur
│    ├─ Policies       autorisation (propriété des données, droits)
│    ├─ Filament       back-office éditorial (leçons, discours, citations)
│    └─ entitlements   droits d'accès, indépendants du moyen de paiement
├─ PostgreSQL
├─ Redis + Horizon     files : analyses IA, e-mails, purges
└─ Stockage temporaire audio (opt-in), purgé après traitement
```

Côté Flutter, `local_store.dart` reste la source de vérité. Un `SyncService` HTTP (à créer) pousse et tire les changements quand l'utilisateur a un compte.

### Principes

- **Local-first conservé** : l'app ne dépend jamais du réseau pour fonctionner. Le serveur est une copie synchronisée.
- **Idempotence** : chaque enregistrement porte un identifiant stable généré sur l'appareil (UUID). Cela répond à l'exigence MVP « aucune double récompense après reprise ou synchronisation ».
- **Droits neutres** : une table `entitlements` (utilisateur, droit, source, expiration). Les intégrations de paiement, quand elles seront choisies, ne font qu'écrire dans cette table.
- **Audio** : aucun upload implicite. Un upload est une action explicite de l'utilisateur, pour un enregistrement donné. Il est traité par un job puis supprimé.
- **Contenus** : `content/` (JSON versionnés, CC BY-SA) reste la source éditoriale. Un seeder Laravel les importe ; Filament permet ensuite l'édition et la publication sans nouvelle version de l'app.
- **Référence** : l'ancien schéma Supabase (`supabase/migrations/0001_initial_schema.sql`, supprimé du dépôt le 9 décembre 2026 et consultable dans l'historique git) sert de base aux migrations Laravel.

## Non-objectifs

- Multi-tenant ou instances par organisation.
- Outillage d'auto-hébergement tiers (installeur, documentation d'exploitation dédiée).
- Choix du moyen de paiement.
- Temps réel (WebSockets). À reconsidérer pour la communauté (Laravel Reverb).

## Laissé au plan d'implémentation

- Format exact du protocole de sync (curseur par horodatage serveur ou par version, granularité par entité).
- Stratégie de fusion par entité : progression et XP (union idempotente), textes du Studio (dernière écriture ou conflit présenté à l'utilisateur).
- Fournisseur IA et format des retours de coaching.
- Sauvegardes et supervision du VPS.
