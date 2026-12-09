# Cahier des charges — Elokent

> **Note (9 décembre 2026)** : le backend cible n'est plus Supabase mais Laravel + PostgreSQL, construit après le MVP local-first. Voir la [décision backend](superpowers/specs/2026-12-09-backend-laravel-design.md). Les mentions de Supabase ci-dessous sont historiques.

> **Version :** 2.1 — 6 décembre 2026
> **Statut :** vision produit validée ; spécifications cibles à implémenter progressivement  
> **Licences :** MIT (code), CC BY-SA 4.0 (contenus originaux), domaine public (œuvres classiques vérifiées)  
> **Historique :** [CDC V1](CDC_V1.md)

> **Périmètre de lancement validé :** [MVP 1.0](MVP.md). L'expérience principale est le « Duolingo de l'éloquence », avec parcours hybride, 30 leçons sur deux niveaux, gamification équilibrée, évaluation hybride, studio intermédiaire et compte facultatif. Le MVP prévaut sur les spécifications cibles en cas de divergence. L'application est gratuite et open source ; les futurs services hébergés pourront être payants.

## 1. Vision et positionnement

Elokent est un coach personnel d'expression orale open source qui aide chacun à mieux parler, structurer sa pensée, convaincre avec intégrité et prendre confiance en sa voix.

**Promesse : progresser à l'oral en pratiquant cinq minutes par jour.** Elokent associe une académie pédagogique, un coach d'entraînement personnalisé et un studio professionnel de préparation de discours.

Principes non négociables :

- La pratique active prime sur la consommation passive de cours.
- Le cœur de l'application fonctionne hors connexion, sans compte obligatoire.
- Les médias vocaux et vidéo sont privés et locaux par défaut.
- L'intelligence artificielle enrichit le coaching sans devenir indispensable.
- L'amélioration individuelle est valorisée sans jugement sur l'accent, l'identité ou la personnalité.
- Le code est ouvert, documenté et le backend auto-hébergeable.

## 2. Publics cibles

| Public | Objectif |
| --- | --- |
| Débutant ou personne timide | Prendre confiance et s'exprimer clairement |
| Étudiant | Préparer un oral, un exposé ou une soutenance |
| Professionnel | Présenter une proposition, réussir un entretien |
| Entrepreneur | Convaincre et présenter un pitch |
| Créateur de contenu | Captiver une audience face caméra |
| Passionné de rhétorique | Argumenter, improviser et raconter |
| Formateur/contributeur | Créer et partager des ressources pédagogiques ouvertes |

## 3. Référentiel pédagogique

### 3.1 Six compétences

| Compétence | Capacités | Pratiques |
| --- | --- | --- |
| Diction | Articulation, intelligibilité | Virelangues, lecture lente |
| Voix | Souffle, projection, volume, intonation | Échauffements, citations |
| Rythme | Débit, silences, pauses | Lecture annotée, chronométrage |
| Rhétorique | Argumentation, structure, figures | Plaidoyers, storytelling |
| Improvisation | Organisation rapide des idées | Sujet surprise, objections |
| Présence | Posture, intention, assurance | Simulations, auto-observation |

### 3.2 Quatre niveaux

| Niveau | Durée indicative des discours | Objectifs |
| --- | --- | --- |
| Débutant (`beginner`) | 30 s–1 min | Souffle, phrases courtes et articulation |
| Intermédiaire (`intermediate`) | 1–2 min 30 | Narration, variations de ton et questions rhétoriques |
| Avancé (`advanced`) | 2–4 min | Argumentation, contrastes et objections |
| Expert (`expert`) | 3–6 min et plus | Textes denses, improvisation et adaptation au public |

Chaque compétence possède sa progression propre. Le niveau général est indicatif et modifiable. Aucun contenu n'est bloqué par une évaluation vocale.

### 3.3 Boucle d'apprentissage

Diagnostic facultatif → objectifs → programme quotidien → découverte d'une technique → pratique à voix haute → débrief → recommandation suivante.

Le coach sélectionne les activités selon le niveau, les objectifs, les compétences peu pratiquées et les sessions précédentes. Une logique déterministe garantit ce fonctionnement sans IA. Chaque recommandation explique son objectif.

## 4. Architecture fonctionnelle et navigation

| Onglet | Contenu |
| --- | --- |
| Aujourd'hui | Programme quotidien, reprise, objectif et défi |
| Académie | Cours, bibliothèque de discours, citations et fiches |
| Studio | Mes discours, téléprompteur, répétitions et médias |
| Entraînement | Exercices, improvisation et simulations |
| Progression | Historique, compétences, bilans et paramètres |

L'accueil met en avant une action principale : commencer sa séance. Toutes les activités convergent vers un moteur de session commun, puis vers un débrief. Les paramètres pertinents sont également disponibles dans chaque contexte.

## 5. Exigences fonctionnelles

Les identifiants servent au suivi du développement. P1 = MVP ; P2 = enrichissement ; P3 = coaching avancé ; P4 = simulations avancées ; P5 = communauté. Les exigences P1 sont complétées par les règles de parcours, contenu et récompenses de [MVP.md](MVP.md). Les exigences mixtes P1/P2 précisent leur découpage.

### 5.1 Compte et onboarding — ACC

- **ACC-01 (P1)** : mode invité local, sans compte obligatoire ; onboarding court avec objectif, niveau initial et durée quotidienne (5/10/15 min).
- **ACC-02 (P1)** : préférences persistantes : niveau, objectif, vitesse MPM, taille et police, balises, thème, langue et rappels.
- **ACC-03 (P1)** : compte facultatif Supabase Auth (email, mot de passe, confirmation, récupération, déconnexion). Fusion explicite des données invité, sans doublons ni écrasement silencieux.
- **ACC-04 (P1)** : export et suppression du compte ; choix distinct de conserver ou effacer les données locales.
- **ACC-05 (P3)** : OAuth Google/Apple facultatif selon le déploiement.

### 5.2 Coach personnel et Aujourd'hui — COA

- **COA-01 (P1)** : accès rapide à la pratique et reprise du dernier discours.
- **COA-02 (P1/P2)** : P1, leçon quotidienne guidée d'environ 5 min et reprise ; P2, composition de routines adaptatives multi-exercices.
- **COA-03 (P2)** : diagnostic facultatif : auto-évaluation, lecture courte et improvisation optionnelle. Recommandations par compétence, remplacement ou passage libre d'un exercice.
- **COA-04 (P2)** : programme hebdomadaire, rappel local facultatif, reprise d'une routine interrompue, bilan hebdomadaire.
- **COA-05 (P3)** : recommandations enrichies à partir des observations vocales consenties, sans dépendance obligatoire à un service externe.

### 5.3 Académie et bibliothèque — ACA

- **ACA-01 (P1)** : catalogue réel, recherche et filtres par niveau, catégorie (inspiration, plaidoyer, storytelling, classique, professionnel, esprit), durée, compétence, favoris et statut. Fiche avec contexte, auteur, source, objectif et durée. Ouvrir le texte sélectionné dans le téléprompteur.
- **ACA-02 (P1/P2)** : P1, 30 leçons en 10 chapitres débutant/intermédiaire selon MVP.md ; P2, niveaux avancé/expert et enrichissement. Chaque leçon combine explication, exemple et pratique orale ; quiz objectifs corrigés, parole libre auto-évaluée.
- **ACA-03 (P1)** : citations filtrables par thème/auteur, citation du jour hors ligne, favoris et mode Déclamer (15–30 s avec intention proposée : solennelle, chaleureuse, convaincante, intime ou ironique).
- **ACA-04 (P1)** : fiches pratiques : erreur classique, bon réflexe, explication Markdown et liens vers exercices et discours.
- **ACA-05 (P2)** : exemples audio facultatifs avec transcription et provenance/licence, pour écouter puis reproduire une intention.

### 5.4 Studio de discours — STD

- **STD-01 (P1)** : créer, modifier, dupliquer, supprimer et autosauvegarder ses discours ; importer par copier-coller ou fichier `.txt`/`.md` ; signaler les erreurs d'import.
- **STD-02 (P1)** : éditeur avec insertion rapide de `[pause]`, `[silence]`, `[respire]`, `**emphase**`, `> [Ton : ...]`, aperçu, comptage des mots prononcés et estimation de durée selon les MPM et les pauses.
- **STD-03 (P1)** : associer les répétitions à leurs textes ; favoris, export texte/Markdown, synchronisation facultative des textes.
- **STD-04 (P2)** : modèles de structure (pitch, récit, plaidoyer, soutenance, cérémonie), dossiers, tags, historique de versions et export PDF.
- **STD-05 (P3)** : aide facultative à la reformulation, suggestion de structure et d'annotations ; validation des changements par l'utilisateur.

### 5.5 Téléprompteur pédagogique intelligent — PRO

- **PRO-01 (P1)** : défilement bas vers haut piloté par Ticker, 80–200 MPM, presets Posé 110/Naturel 135/Dynamique 160. Calcul fondé sur les mots prononcés, les pauses et la disposition réelle du texte, non sur la seule taille de police.
- **PRO-02 (P1)** : zone de focus dans le tiers supérieur, estompage réglable, taille du texte, police serif/sans, balises facultatives, portrait/paysage.
- **PRO-03 (P1)** : décompte 3·2·1, rappel postural, lecture/pause, retour de 5 s, redémarrage, déplacement manuel, temps écoulé/restant, contrôles masquables, plein écran, mode miroir, maintien de l'écran éveillé.
- **PRO-04 (P1)** : gestion des interruptions, restauration de la position, distinction entre fin et annulation, passage au débrief.
- **PRO-05 (P2)** : répétition en boucle d'un paragraphe, mode mémorisation progressive par masquage de passages et marquage des difficultés.
- **PRO-06 (P3)** : défilement synchronisé avec la voix via reconnaissance locale lorsque disponible, commande manuelle et retour au défilement classique en cas d'incertitude.

### 5.6 Enregistrement et débrief — REC

- **REC-01 (P1)** : audio local `.m4a` ; permission à la demande, indicateur visible, démarrage/arrêt explicites, gestion des interruptions. Le prompteur reste utilisable sans microphone.
- **REC-02 (P1)** : lecteur local, avance/retour 5 s, durée réelle et cible, auto-évaluation facultative de l'articulation, du rythme et de la présence (1–5), notes personnelles, conserver/supprimer/exporter.
- **REC-03 (P1)** : historique lié au texte/exercice, gestion de l'espace disponible, erreurs et nettoyage des fichiers temporaires. Les médias ne sont pas synchronisés par défaut.
- **REC-04 (P2)** : vidéo locale facultative, aperçu caméra, indicateur visible et débrief sur la posture et le cadrage.
- **REC-05 (P3)** : comparaison de répétitions, écoute des passages signalés et recommandations ciblées.

### 5.7 Exercices interactifs — EXE

- **EXE-01 (P1)** : virelangues par difficulté et phonème, consignes, répétitions, chronomètre, audio facultatif.
- **EXE-02 (P1)** : respiration et échauffement guidés, animations optionnelles, arrêt à tout moment, rappel de respirer naturellement en cas d'inconfort.
- **EXE-03 (P1)** : improvisation avec sujet choisi ou aléatoire, préparation 15 s, guide Accroche → points clés → conclusion, prise de parole 60 s ou 2 min.
- **EXE-04 (P1/P2)** : P1, huit familles de MVP.md ; P2, variantes de description, concision et approfondissement.
- **EXE-05 (P1)** : chaque exercice définit une compétence, un niveau, une durée, une consigne, un objectif concret et un débrief adapté.

### 5.8 Analyse vocale et coaching avancé — ANA

L'analyse accompagne la pratique ; elle ne prétend pas déterminer la valeur, la personnalité ou l'intelligence de l'orateur.

- **ANA-01 (P3)** : transcription locale optionnelle, indication de langue et d'incertitude ; possibilité de corriger et supprimer.
- **ANA-02 (P3)** : débit réel (mots transcrits/durée explicitement définie), durée totale et pauses, fréquence indicative des mots parasites, variations relatives de volume. Distinguer MPM réglés et MPM réellement parlés.
- **ANA-03 (P3)** : un point fort, une priorité, un exercice recommandé, des extraits temporels vérifiables.
- **ANA-04 (P3)** : comparaison sur des exercices comparables ; aucune pénalité d'accent, inférence d'émotion ou note automatique de confiance.
- **ANA-05 (P3)** : fournisseurs de transcription/analyse interchangeables. Tout envoi externe exige un consentement spécifique, le détail des données envoyées et une alternative locale/manuelle.

### 5.9 Simulations — SIM

- **SIM-01 (P2)** : scénarios prédéfinis offline avec consigne, préparation, questions, temps imparti et grille d'auto-évaluation.
- **SIM-02 (P4)** : scénarios adaptatifs avec objections, relances, interlocuteur et difficulté réglable.
- **SIM-03 (P4)** : conversation vocale simulée facultative avec alternative texte et débrief sur la structure, la pertinence et la clarté.
- **SIM-04 (P4)** : contextes et publics personnalisés, objectifs et historique des répétitions.

| Situation | Exemple d'exercice |
| --- | --- |
| Entretien | Répondre à une question difficile |
| Réunion | Défendre une proposition |
| Entrepreneuriat | Présenter son entreprise en 60 secondes |
| Débat | Répondre à une objection |
| Mariage | Prononcer un discours touchant |
| Soutenance | Présenter et défendre un projet |
| Création de contenu | Captiver une audience face caméra |

### 5.10 Progression et motivation — PRG

- **PRG-01 (P1)** : historique local, durée de pratique, sessions terminées, discours répétés et objectif quotidien. Distinguer durée écoulée, enregistrée et réellement parlée si mesurée.
- **PRG-02 (P1/P2)** : P1, séries actuelle/meilleure, statistiques par compétence/niveau et calcul des journées selon le fuseau utilisateur, réconciliation des sessions tardives, modifiées ou supprimées ; P2, calendrier détaillé et bilan hebdomadaire.
- **PRG-03 (P1/P2)** : P1, XP, badges, jalons et reprise bienveillante selon MVP.md, aucun classement public imposé ; P2, défis facultatifs.
- **PRG-04 (P3)** : tendances de débit, pauses et auto-évaluations ; signaler les données insuffisantes et comparer l'utilisateur à sa propre progression.

### 5.11 Communauté open source — COM

- **COM-01 (P1)** : guide de contribution, format de contenu documenté, validation CI des JSON et licences ; catalogue de base embarqué.
- **COM-02 (P2)** : mises à jour de contenu versionnées et facultatives, favoris et historique conservés.
- **COM-03 (P5)** : import/export de packs avec manifeste (version, langue, attribution, licence), aperçu, validation et désinstallation sans perte d'historique.
- **COM-04 (P5)** : revue éditoriale, traductions, signalement d'erreurs et provenance vérifiable. Aucun partage automatique des enregistrements personnels.

## 6. Architecture technique cible

| Couche | Choix |
| --- | --- |
| Mobile | Flutter/Dart — Android et iOS prioritaires |
| Organisation | Feature-first, séparation présentation/domaine/données, Riverpod, GoRouter |
| Persistance | Base locale structurée avec migrations ; médias dans le répertoire privé |
| Synchronisation | Supabase PostgreSQL + Auth + RLS, auto-hébergeable |
| Contenus | JSON versionnés embarqués, seed Supabase idempotent |
| IA et médias | Interfaces de fournisseurs abstraites, implémentations locales privilégiées |
| Langues | ARB, langue UI distincte de la langue du contenu ; français initial |

Entités cibles : profils, préférences, objectifs, compétences, modules/leçons, discours et versions, citations, astuces, exercices, scénarios, favoris, sessions et étapes, évaluations, références locales des médias, analyses et packs.

Une file persistante de mutations et des identifiants stables garantissent une synchronisation idempotente. Les conflits de texte conservent les deux versions ; les statistiques sont recalculables depuis les sessions. Par défaut, seuls les textes et métadonnées explicitement autorisés peuvent être synchronisés, jamais les médias et transcriptions privées. Les suppressions synchronisées se propagent.

## 7. Confidentialité, sécurité et accessibilité

- RLS par propriétaire/publication, intégrité des relations, validation des entrées et tests d'isolation entre comptes.
- Aucun secret serveur dans le client ; compteurs dérivés des sessions plutôt que champs libres modifiables.
- Permissions caméra/microphone à la demande, solution alternative en cas de refus, aucun enregistrement en arrière-plan dans le MVP.
- Contrôler les sauvegardes système des médias privés, leur conservation et leur suppression ; aucune télémétrie personnelle par défaut.
- Aucun texte personnel ou média envoyé à un tiers sans consentement spécifique.
- Zones tactiles d'au moins 48 dp, libellés accessibles, lecteur d'écran, taille de texte dynamique, contraste cible WCAG AA, réduction des animations, alternatives visuelles/textuelles aux consignes audio.

## 8. Direction artistique — Élo, bleu azur

Identité validée : mascotte Élo, logotype Fredoka 700, interface Nunito, bleu azur `#1679D5`, bleu profond `#0752A4`, bleu pastel `#E1F2FF` et orange `#FF9855`. Signature : « Parle. Ose. Progresse. »

Le thème clair est privilégié pour l'apprentissage, le thème sombre pour la concentration et le téléprompteur. Formes arrondies, boutons en relief et encouragements bienveillants ; Élo ne doit pas distraire de la lecture. Polices et licences embarquées, contrastes effectifs vérifiés et informations essentielles jamais portées uniquement par la couleur.

La [charte graphique officielle](CHARTE_GRAPHIQUE.md) précise les règles de marque, tokens, composants et écrans de référence. Elle remplace la direction artistique précédente.

## 9. Politique éditoriale

Chaque discours possède un identifiant stable, langue, titre, auteur, contexte, catégorie, niveau, compétences, texte annoté, source, licence et durée estimée. Pour les citations historiques, source vérifiable ou attribution incertaine explicitement mentionnée. Traductions et adaptations ont leur propre provenance/licence.

Les ressources couvrent différents contextes francophones, notamment africains, sans imposer un accent normatif. Préserver le format de balisage existant et harmoniser les calculs de durée Python/Dart.

Objectifs P1 : 30 leçons, 10 chapitres, 24 discours (6 par niveau du catalogue, distinct du parcours de cours), 30 exercices, 30 citations et 20 fiches, avec revue éditoriale. P2 enrichit ce fonds et ajoute les cours avancé/expert.

## 10. Feuille de route et critères de sortie

| Phase | Périmètre | Critère de sortie |
| --- | --- | --- |
| P0 — Fondations existantes | Flutter, thème, navigation, parser, schéma Supabase, contenus et CI | Build reproductible, tests et validation de contenu exécutables |
| P1 — MVP apprentissage + studio | Parcours hybride 30 leçons, exercices libres, académie, gamification, invité offline, studio audio et compte optionnel | Leçon complète et discours répété hors réseau ; progression et sessions persistantes sans doublons |
| P2 — Enrichissement | Cours avancé/expert, routine adaptative, diagnostic, simulations statiques, vidéo | Routine adaptative complète offline et suivi des compétences sans doublons |
| P3 — Coaching avancé | Analyse locale, défilement vocal, comparaison et recommandations | Résultats vérifiables et mode manuel indépendant de l'IA |
| P4 — Simulation | Interlocuteurs et relances adaptatives | Scénario terminable avec alternative texte et débrief explicable |
| P5 — Communauté | Packs, contributions et multilingue | Pack valide importable/exportable, attribution visible, progression préservée |

La confidentialité, le hors-ligne, l'accessibilité et la qualité demeurent transversaux dès P1. Aucun module avancé ne bloque la livraison du noyau. Les charges et dates seront estimées après découpage technique et essais sur appareils.

## 11. Recette et qualité

| ID | Critère mesurable |
| --- | --- |
| QA-01 | Mode avion dès installation : catalogue, éditeur, prompteur, capture audio et historique utilisables. |
| QA-02 | Chaque discours ouvre son propre texte ; filtres et recherche traitent aussi les résultats vides. |
| QA-03 | Temps de lecture automatique à vitesse constante à ±10 % de la durée calculée, hors interventions manuelles, sur plusieurs tailles et orientations. |
| QA-04 | Défilement fluide à 60 Hz sur appareil Android intermédiaire de référence ; viser 120 Hz en vérifiant les images manquées sur appareil compatible. |
| QA-05 | Refus de permission, interruption et erreur disque gérés sans crash ni perte du brouillon. |
| QA-06 | Aucun média privé ne quitte l'appareil dans les parcours standards ; suppression retire référence et fichier. |
| QA-07 | Deux synchronisations identiques ne doublonnent aucune session ; conflit de texte sans perte de version. |
| QA-08 | Données retrouvées après redémarrage ; export et suppression testés en mode invité et connecté. |
| QA-09 | Parcours principal réalisable sans compte, IA ni caméra. |
| QA-10 | Tests unitaires parser/temps/progression/recommandations ; tests widget et intégration parcours principal, synchronisation et isolation RLS. |

CI : analyse et tests Flutter, validation des contenus et références, tests de migrations, builds Android/iOS reproductibles. Tester sur appareils physiques, réseau intermittent, ressources modestes et tailles de texte élevées. Ne pas présenter une fonctionnalité comme livrée avant sa recette.

## 12. Indicateurs de réussite

Indicateur principal : nombre de jours de pratique orale volontaire par semaine. Compléments : premières séances terminées, rétention à 7/30 jours (si mesure consentie), temps de pratique, routines achevées, répétitions et évolution des auto-évaluations. Mesure locale privilégiée ; objectifs chiffrés de rétention déterminés après une bêta.

## 13. État initial et priorités

Le dépôt actuel contient cinq onglets, un prompteur de démonstration, un parser de balises, un thème, un schéma Supabase/RLS, une CI et 29 contenus (8 discours, 8 citations, 5 astuces, 8 exercices). Il ne s'agit pas encore des modules complets décrits ici ; toutes les entrées de niveau renvoient au même discours de démonstration.

Ordre de réalisation P1 : stockage local/onboarding, contenu et moteur pédagogique, exercices interactifs, studio et audio, académie, gamification, compte/synchronisation, recette. Voir le [plan technique détaillé](superpowers/plans/2026-12-06-mvp.md) pour les dépendances et critères de chaque lot.

Mettre à jour `docs/ARCHITECTURE.md`, `docs/CONTENT_FORMAT.md` et le README au rythme de l'implémentation ; toutes les fonctionnalités nouvelles restent des objectifs jusqu'à leur validation.
