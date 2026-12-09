# Cahier des Charges (CDC) — Elokent (archive V1)

> **Note (9 décembre 2026)** : le backend cible n'est plus Supabase mais Laravel + PostgreSQL, construit après le MVP local-first. Voir la [décision backend](superpowers/specs/2026-12-09-backend-laravel-design.md). Les mentions de Supabase ci-dessous sont historiques.

> **Version** : 1.0  
> **Statut** : Validé — Phase 0 (Fondations)  
> **Licence** : MIT (Code source) / CC BY-SA 4.0 (Contenus éditoriaux originaux)

---

## 1. Vision & Objectifs

**Elokent** est une application mobile **open source** de développement personnel dédiée à la pratique quotidienne de l'éloquence à voix haute.

L'application accompagne l'utilisateur dans une progression structurée du niveau **Débutant** à **Expert** grâce à :
- un **téléprompteur pédagogique** à défilement fluide (bas → haut) enrichi de repères de rythme, pauses, respirations et accentuations ;
- un **enregistrement audio 100 % local** permettant de se réécouter en toute confidentialité et de s'auto-évaluer ;
- un espace **Mes discours** pour rédiger ou importer ses propres textes (oraux, pitchs, soutenances, discours) ;
- une section **Citations** active (avec mode *Déclamer* pour travailler l'intention) ;
- une section **Astuces** sous forme de micro-fiches reliées directement à des discours d'application ;
- des **exercices ciblés** (virelangues/diction, respiration animée, improvisation chronométrée) ;
- une **routine 5 minutes/jour** et un suivi de progression bienveillant (streaks, temps parlé, avancement par niveau).

---

## 2. Choix structurants validés

| Dimension | Décision |
| :--- | :--- |
| **Application mobile** | Flutter (Dart, iOS & Android) |
| **Backend & Auth** | Supabase (PostgreSQL + Auth + Row Level Security, open source) |
| **Langue V1** | Français, avec architecture `i18n` (`.arb` + champ `language` en BDD) prête pour le multilingue |
| **Direction artistique** | *Scène & Édition* — sobre et élégante, mode sombre par défaut pensé pour la lecture confortable, mode clair papier crème optionnel |
| **Confidentialité audio** | Enregistrements vocaux stockés exclusivement en local sur l'appareil (jamais uploadés par défaut) |
| **Gouvernance Open Source** | Code sous licence **MIT**, contenus originaux sous **CC BY-SA 4.0**, textes classiques strictement dans le domaine public |

---

## 3. Utilisateurs cibles

1. **Débutant timide ou stressé à l'oral** : cherche un cadre bienveillant et privé pour poser sa voix, ralentir son débit et mieux articuler.
2. **Étudiant / Professionnel** : souhaite répéter un oral, une soutenance, un pitch ou un discours grâce au téléprompteur et à l'improvisation chronométrée.
3. **Passionné de rhétorique & développement personnel** : veut enrichir son répertoire oratoire, travailler les silences et les figures de style.
4. **Contributeur Open Source** : souhaite enrichir le code Flutter/Supabase ou proposer de nouveaux discours, citations, astuces et traductions.

---

## 4. Architecture fonctionnelle

### 4.1 Navigation principale (5 onglets)
1. **Accueil** : Routine 5 minutes du jour (échauffement → citation → discours), citation du jour, accès rapide au dernier discours.
2. **Discours** : Bibliothèque filtrable (Débutant → Expert) + onglet *Mes discours* (création / édition / import `.txt`/`.md`).
3. **S'entraîner** : Virelangues & diction, Respiration & échauffement vocal, Improvisation chronométrée.
4. **Culture** : Citations (+ mode *Déclamer*) et Astuces d'éloquence reliées aux discours.
5. **Profil & Progrès** : Streaks, temps parlé à voix haute, avancement par niveau, historique des sessions, préférences prompteur & compte.

### 4.2 Module 1 — Authentification & Compte
- Création de compte, connexion, réinitialisation du mot de passe via **Supabase Auth** (Email + mot de passe ; architecture prête pour OAuth Google/Apple).
- Onboarding rapide : pseudo, niveau initial (*Débutant*, *Intermédiaire*, *Avancé*, *Expert*), objectif quotidien (5 / 10 / 15 min).
- Préférences persistantes du téléprompteur (vitesse MPM, taille texte, police Serif/Sans-serif, affichage des balises, thème sombre/clair).
- Gestion du compte : modification du profil et suppression du compte (conformité RGPD).

### 4.3 Module 2 — Bibliothèque de discours (Débutant → Expert)
- **4 niveaux pédagogiques** :
  - `beginner` (**Débutant**, 30 s – 1 min) : phrases courtes, diction, souffle, débit posé.
  - `intermediate` (**Intermédiaire**, 1 – 2 min 30) : storytelling, variations de ton, questions rhétoriques.
  - `advanced` (**Avancé**, 2 – 4 min) : argumentation, plaidoyers, contrastes d'intensité, longs silences.
  - `expert` (**Expert**, 3 – 6 min+) : grands discours historiques/littéraires du domaine public, textes denses.
- Filtres : niveau, catégorie (*Inspiration*, *Plaidoyer*, *Storytelling*, *Classique*, *Professionnel*, *Esprit*), durée, favoris, statut de pratique.
- Support du balisage d'éloquence défini dans `docs/CONTENT_FORMAT.md` (`[pause]`, `[silence]`, `[respire]`, `**emphase**`, `> [Ton : ...]`).

### 4.4 Module 3 — Téléprompteur pédagogique
- Défilement vertical bas → haut piloté par `Ticker` Flutter (60/120 fps), calibré en **Mots Par Minute (MPM)** de 80 à 200 MPM (presets : *Posé 110*, *Naturel 135*, *Dynamique 160*).
- Zone de focus dans le tiers supérieur de l'écran avec léger estompage des lignes éloignées.
- Décompte préparatoire `3 · 2 · 1` avec micro-rappel de posture/respiration.
- Contrôles en temps réel masquables : Play/Pause, vitesse, taille de texte, police (Serif/Sans), affichage/masquage des balises, retour arrière (-5 s), redémarrage.
- Maintien de l'écran allumé (`wakelock_plus`).

### 4.5 Module 4 — Audio local & Débrief post-session
- Option d'enregistrement vocal local (format `.m4a`) pendant la lecture au prompteur.
- Écran de débrief : lecteur de réécoute (±5 s, conservation ou suppression), comparaison durée réelle / cible, auto-évaluation optionnelle sur 3 critères (*Articulation*, *Rythme & Silences*, *Présence*) et note personnelle.

### 4.6 Module 5 — Mes discours personnels
- Création et édition avec boutons d'insertion rapide des balises (`[pause]`, `[silence]`, `[respire]`, `**mot**`).
- Import par copier-coller ou fichier `.txt` / `.md`.
- Stockage privé synchronisé dans Supabase (`user_speeches` protégé par RLS).

### 4.7 Module 6 — Citations (avec mode « Déclamer »)
- Citation du jour + catalogue filtrable par thème et auteur + favoris.
- Mode **« Déclamer »** : affiche la citation en plein écran avec une intention proposée (*Solennel*, *Chaleureux*, *Convaincant*, *Intime*, *Ironique*) pour un exercice d'intonation de 15–30 s.

### 4.8 Module 7 — Astuces & Fiches d'éloquence
- 5 piliers : *Voix & Souffle*, *Diction & Articulation*, *Rythme & Silences*, *Rhétorique & Structure*, *Posture & Gestion du trac*.
- Chaque fiche contient : résumé, erreur classique vs bon réflexe, explication structurée en Markdown, et liens directs vers des discours/exercices associés.

### 4.9 Module 8 — Exercices pratiques
- **Virelangues & Diction** : classés par difficulté et phonèmes travaillés, avec compteur de répétitions.
- **Respiration & Échauffement** : guide visuel animé (ex. 4-4-6 pour le trac, 4-2-8 pour le soutien vocal).
- **Improvisation chronométrée** : sujet aléatoire, 15 s de préparation (guide *Accroche → 3 points → Chute*), puis 60 s ou 2 min de prise de parole avec enregistrement local optionnel.

### 4.10 Module 9 — Routine & Suivi de progression
- Routine quotidienne de 5 minutes sur l'Accueil.
- Suivi bienveillant : série quotidienne (*streak*), meilleure série, temps total parlé à voix haute, discours complétés par niveau, historique des sessions.

---

## 5. Direction artistique (*Scène & Édition*)

| Token | Mode Sombre (défaut) | Mode Clair (optionnel) | Usage |
| :--- | :--- | :--- | :--- |
| `background` | `#0F1115` | `#FAF7F2` | Fond principal / scène de lecture |
| `surface` | `#171A21` | `#FFFFFF` | Cartes, barres, feuilles modales |
| `border` | `#262B36` | `#E6E0D4` | Séparateurs discrets |
| `textPrimary` | `#F3EFE6` | `#1C1F26` | Texte principal (ivoire chaud / encre) |
| `textSecondary` | `#9DA5B4` | `#5C6270` | Métadonnées, labels secondaires |
| `accentGold` | `#D4A853` | `#A87B28` | Actions principales, mots à accentuer |
| `accentBreath` | `#6FA3B8` | `#3D738A` | Balises `[pause]`, `[silence]`, `[respire]` |
| `successSage` | `#6BA37A` | `#3E7A50` | Streaks, validation, progression |

- **Typographie** : *Newsreader* (Serif éditoriale pour titres, citations et discours littéraires) + *Plus Jakarta Sans* (interface et mode prompteur haute lisibilité).

---

## 6. Feuille de route (Roadmap)

- **Phase 0 — Fondations** : Documentation, dépôt open source, schéma SQL + RLS Supabase, contenus initiaux `content/fr/`, socle Flutter (thème, i18n, routeur, Riverpod, parser de balises).
- **Phase 1 — Cœur MVP** : Auth + Onboarding, Bibliothèque de discours, Téléprompteur enrichi 60 fps, Audio local + Débrief.
- **Phase 2 — Contenu & Perso** : Mes discours (éditeur + import), Citations + mode *Déclamer*, Astuces reliées aux discours, Favoris.
- **Phase 3 — Exercices & Progrès** : Virelangues, Respiration animée, Improvisation chronométrée, Routine 5 min/jour, Statistiques & Streaks.
- **Phase 4 — Qualité & Ouverture** : Cache hors-ligne complet, accessibilité, tests d'intégration, CI GitHub Actions, builds Android/iOS.
