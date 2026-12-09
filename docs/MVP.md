# Elokent — MVP 1.0

> Décisions produit validées le 6 décembre 2026. Périmètre de lancement, non état d'avancement. Ce document prévaut pour le périmètre MVP sur la vision cible du CDC.

## Promesse et positionnement

**Le Duolingo de l'éloquence : progresser à l'oral en cinq minutes par jour.**

L'académie guidée constitue l'expérience principale (A), le coach personnel l'ambition à long terme (B), et le studio un outil intégré utilisable indépendamment (C). Le studio seul ne crée pas suffisamment d'habitude ; le coach IA complet retarderait la sortie et introduirait une dépendance réseau.

Public initial : francophones souhaitant mieux s'exprimer, notamment débutants, étudiants, professionnels et entrepreneurs. Android/iOS, français, identité Élo et charte officielle conservées. Application gratuite, sans publicité ni abonnement obligatoire, code MIT, contenus originaux CC BY-SA 4.0, backend auto-hébergeable. Les futurs services hébergés de coaching/IA pourront être payants.

## Navigation et parcours

| Onglet | Fonctionnalités de lancement |
| --- | --- |
| Aujourd'hui | Parcours principal, leçon recommandée, reprise, objectif quotidien 5/10/15 min |
| Académie | Discours, citations, fiches, recherche et favoris |
| Studio | Création, import, édition, annotations, prompteur, audio, répétitions |
| Entraînement | Accès libre par compétence et type d'exercice |
| Profil | XP, badges, séries, statistiques, historique, paramètres et compte facultatif |

Parcours hybride : leçons ordonnées et progression guidée, avec entraînement libre sur six compétences (diction, voix, rythme, rhétorique, improvisation, présence). Les chapitres et leçons terminés restent rejouables ; aucun blocage de l'entraînement libre. L'onboarding permet de choisir niveau initial, objectif et durée quotidienne ; le niveau intermédiaire peut être choisi directement.

## Contenu : 30 leçons, 10 chapitres, 2 niveaux

Les titres détaillés ci-dessous sont une proposition éditoriale pour réaliser le périmètre validé.

| Niveau | Chapitre | Trois leçons |
| --- | --- | --- |
| Débutant | Articulation et diction | Articuler les syllabes ; consonnes et fins de mots ; virelangue progressif |
| Débutant | Respiration et souffle | Respirer naturellement ; parler par groupes de souffle ; projection sans forcer |
| Débutant | Débit de parole | Ralentir ; varier le débit ; lecture régulière |
| Débutant | Intonation et voix | Accentuer un mot ; varier l'intention ; déclamer une citation |
| Débutant | Confiance à l'oral | Préparer son entrée ; parler malgré le trac ; se présenter en 60 s |
| Intermédiaire | L'art du silence | Pause de sens ; silence expressif ; ponctuer un discours |
| Intermédiaire | Richesse du vocabulaire | Choisir le mot juste ; reformuler ; éviter les répétitions |
| Intermédiaire | Structuration des idées | Accroche ; arguments et transitions ; conclusion |
| Intermédiaire | Storytelling | Situation et enjeu ; tension et détails ; récit complet |
| Intermédiaire | Improvisation | Organiser trois points ; sujet surprise ; répondre à une objection |

Structure d'une leçon : objectif → micro-explication → exemple (texte, audio facultatif) → pratique active → correction ou auto-évaluation → bilan. Budget indicatif cinq minutes, sans minuterie punitive. Chaque leçon référence des exercices réutilisables et comporte au moins une pratique orale. Catalogue éditorial : cible 24 discours (6 par niveau du catalogue, indépendamment des deux niveaux de cours), 30 citations, 20 fiches et 30 exercices réutilisables ; contenus embarqués, sources et licences vérifiées.

## Exercices et évaluation

| Type | Validation MVP |
| --- | --- |
| Virelangue | Répétitions, auto-évaluation |
| Respiration guidée | Fin volontaire, arrêt possible sans sanction |
| Lecture au prompteur | Durée et auto-évaluation |
| Citation à déclamer | Intention, réécoute facultative |
| Reformulation | Exemple de réponse et auto-évaluation |
| Sujet surprise | Préparation 15 s, parole 60/120 s |
| Discours argumentatif | Grille de structure et auto-évaluation |
| Prise de parole enregistrée | Réécoute, articulation/rythme/présence |

Les quiz et remises en ordre à réponse objective sont corrigés automatiquement avec explication et possibilité de réessayer. La parole libre n'est pas notée automatiquement. Auto-évaluation facultative (1–5), microphone facultatif, aucun jugement d'accent. Sans IA, l'application reste complète.

## Motivation

Barème initial proposé : 20 XP par leçon, 10 par exercice libre, 15 par répétition studio, 25 par objectif quotidien, 50 par chapitre terminé. Un identifiant stable empêche le double crédit d'une même session ; une leçon/un chapitre donne son bonus de première validation une seule fois, l'objectif une fois par date locale. Les étapes internes d'une leçon ne cumulent pas les XP d'exercices libres. Les XP mesurent la participation, pas la compétence. Badges de jalons, séries actuelle/meilleure, historique et encouragements Élo ; ni vies, ni sanctions, ni classement imposé.

## Studio et données

Studio intermédiaire : éditeur avec sauvegarde automatique, duplication, suppression, import copier-coller/.txt/.md, export texte/Markdown, annotations de pause/silence/souffle/emphase/ton, estimation MPM, téléprompteur ajustable de 80 à 200 MPM, décompte, navigation manuelle, pause/reprise, miroir, plein écran et écran éveillé. Enregistrement audio local facultatif, réécoute, notes, export/suppression et historique lié au texte. Aucun audio ni vidéo envoyé au serveur. Le futur coaching IA ne transmettra un enregistrement qu'à la demande explicite de l'utilisateur, enregistrement par enregistrement, et le supprimera après analyse.

Mode invité dès installation, toutes les leçons utilisables en mode avion ; persistance locale des textes, sessions, préférences et progression. Compte facultatif (backend Laravel, livré après le MVP — voir la [décision backend](superpowers/specs/2026-12-09-backend-laravel-design.md)) avec synchronisation explicite des métadonnées et textes autorisés, fusion sans doublon ni écrasement silencieux, export et suppression du compte séparés des données locales.

## Hors périmètre MVP

Cours avancés/expert, IA d'analyse vocale, transcription automatique, coaching conversationnel, vidéo, défilement vocal, assistance IA rédactionnelle, communauté, classements, packs, multilingue, synchronisation des médias et paiement. Les recommandations MVP reposent sur l'ordre des leçons et l'historique local, sans prétendre détecter les lacunes vocales.

## Critères de sortie

- 30 leçons réelles et terminables, huit familles d'exercice, catalogue validé ; une leçon et un entraînement libre de bout en bout sans compte ni Internet.
- Un discours importé ou choisi ouvre le bon texte ; débit chronométré ±10 % hors manipulation, défilement fluide à 60 Hz sur appareil intermédiaire ; refus micro sans blocage.
- Historique, progression, XP et textes retrouvés après redémarrage ; aucune double récompense après reprise ou synchronisation ; fusion et suppression testées.
- Audio privé, supprimable et exportable à la demande ; aucune transmission implicite de contenu personnel.
- Android et iOS testés sur appareils physiques ; interface accessible, build reproductible, validation éditoriale et CI verte.

Indicateur principal : jours de pratique orale par semaine. Mesures complémentaires : première leçon terminée, retour J7/J30 (si consentement), temps de pratique et achèvement du parcours. Seuils de rétention à fixer après bêta.

Plan : [plan technique](superpowers/plans/2026-12-06-mvp.md). Vision cible : [CDC](CDC.md).
