# Elokent — MVP 1.0 (recentré)

> Périmètre recentré le 11 décembre 2026 : il remplace la version du 6 décembre (académie de 30 leçons, huit familles d'exercices, Studio, XP). Les fonctions retirées ne sont pas abandonnées, elles sont reportées (voir « Après le MVP »). Ce document prévaut sur la vision cible du [CDC](CDC.md) pour le lancement.

## Promesse

**Lis à voix haute, à ton rythme.**

Elokent fait deux choses, et les fait bien :

1. **Lire des discours au prompteur** : le texte défile à la bonne vitesse pendant que tu lis à voix haute.
2. **Prononcer des phrases difficiles** : des virelangues guidés, syllabe par syllabe, pour muscler la diction.

Expérience simple, épurée, sans distraction. Gratuit, sans publicité, sans compte obligatoire, utilisable hors ligne. Android/iOS, français, identité Élo et [charte officielle](CHARTE_GRAPHIQUE.md) conservées. Code MIT, contenus originaux CC BY-SA 4.0 ou domaine public.

## Principes d'expérience

- **Un écran, une action.** Chaque écran a un bouton principal évident (Lire, Écouter le rythme, Suivante).
- **Le texte d'abord.** Pendant la lecture, rien d'autre que le texte et trois commandes ; Élo n'apparaît ni au prompteur ni pendant l'enregistrement.
- **Aucune pression.** Ni XP, ni série, ni score : on lit, on se réécoute, on recommence.
- **Hors ligne par défaut.** Tous les contenus sont embarqués ; le micro est facultatif et l'audio ne quitte jamais l'appareil.

## Navigation

| Onglet | Rôle |
| --- | --- |
| Discours | Catalogue par niveau → fiche du discours → prompteur |
| Diction | Phrases difficiles par niveau → lecture guidée |
| Moi | Favoris, discours lus, phrases travaillées, enregistrements, réglages |

**Onboarding** (premier lancement uniquement) : une seule question, « Quel lecteur es-tu ? », avec les quatre niveaux. Le choix présélectionne le niveau affiché dans Discours et Diction ; il se change à tout moment.

## Niveaux de lecture

| Niveau | Discours | Vitesse conseillée | Phrases difficiles |
| --- | --- | --- | --- |
| Débutant | Textes courts (30 s – 1 min), phrases simples | 110 MPM | Un son travaillé, phrase courte |
| Intermédiaire | 1 – 2 min, silences et variations de ton | 125 MPM | Deux sons qui alternent |
| Avancé | 2 – 3 min, rhétorique (anaphore, crescendo) | 140 MPM | Enchaînements rapides, consonnes explosives |
| Expert | Grands textes classiques, phrases longues | 155 MPM | Phrases longues et pièges sonores |

## Discours et prompteur

**Catalogue** : filtre de niveau, cartes avec titre, auteur, durée estimée, coche « lu » et favori. Une carte « Continuer » permet de reprendre une lecture interrompue.

**Fiche** : contexte, compétences travaillées, durée, vitesse conseillée, aperçu du texte annoté, un bouton **Lire**.

**Prompteur** :
- Fond sombre, texte centré, bande de focus ; décompte de 3 s au lancement.
- Barre principale : lecture/pause, retour 5 s, vitesse (80 – 200 MPM, démarre à la vitesse conseillée du niveau).
- Panneau de réglages : taille du texte, affichage des marques (pause, silence, souffle, emphase, ton), miroir, plein écran ; écran maintenu éveillé.
- Défilement manuel possible (glisser) quand la lecture est en pause.
- Enregistrement facultatif pendant la lecture.
- Fin de lecture : réécoute de l'enregistrement, **Marquer comme lu**, relire.

## Phrases difficiles (diction)

- Liste par niveau ; chaque phrase indique le son travaillé (S/CH, R, T/K…).
- **Lecture guidée** : la phrase en très grand, découpée en segments (syllabes ou groupes) ; **Écouter le rythme** surligne les segments un à un à la vitesse choisie : Lent, Normal, Rapide.
- Astuce de prononciation, enregistrement et réécoute facultatifs.
- Précédente / Suivante, progression dans le niveau ; une phrase est « travaillée » après une lecture guidée complète ou un enregistrement.

## Données

Persistance locale uniquement : niveau choisi, favoris, discours lus, phrases travaillées, lecture en cours, préférences (taille, marques, thème) et derniers enregistrements. Export des préférences et effacement des données depuis Moi. Le compte facultatif et la synchronisation (backend Laravel, voir la [décision backend](superpowers/specs/2026-12-09-backend-laravel-design.md)) arrivent après le MVP.

## Contenu de lancement

- **Discours** : au moins 12 (3 par niveau). Existants : 8 dans `content/fr/speeches.json` (2 par niveau) ; 4 à rédiger ou à sourcer dans le domaine public.
- **Phrases difficiles** : au moins 24 (6 par niveau), dans `content/fr/tongue_twisters.json` (format : [CONTENT_FORMAT.md](CONTENT_FORMAT.md)). Les 3 virelangues de `exercises.json` y migrent.
- Sources et licences vérifiées pour chaque contenu.

## Après le MVP

Reportés, dans cet ordre indicatif : Studio (textes personnels, import, annotations), Académie (citations, fiches), parcours de leçons, autres exercices (respiration, improvisation…), motivation (XP, séries, badges), compte et synchronisation, coaching IA. Hors périmètre durable : publicité, classements imposés.

## Critères de sortie

- Un discours de chaque niveau se lit de bout en bout sans compte ni Internet ; débit chronométré ±10 % de la vitesse affichée, défilement fluide à 60 Hz sur appareil intermédiaire.
- Une phrase de chaque niveau se travaille en lecture guidée aux trois vitesses.
- Refus du micro sans blocage ; enregistrements privés et supprimables.
- Favoris, lus, réglages et lecture en cours retrouvés après redémarrage.
- Android et iOS testés sur appareils physiques ; interface accessible (tailles de texte, contrastes, lecteur d'écran), CI verte.

Indicateur principal : nombre de lectures à voix haute par semaine et par utilisateur.
