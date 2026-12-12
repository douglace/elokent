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
| Discours | Catalogue des grands orateurs et textes Elokent : niveau, orateur, thème, époque, région, type, langue → fiche → prompteur |
| Diction | Phrases difficiles par niveau → lecture guidée |
| Moi | Favoris, discours lus, phrases travaillées, enregistrements, réglages |

**Onboarding** (premier lancement uniquement, 3 écrans courts, « Passer » toujours visible) : bienvenue autour des grands orateurs ; choix du niveau en lisant une vraie phrase de chaque niveau ; thèmes préférés et option « discours en anglais (VO) ». Le niveau présélectionne Discours et Diction ; tout se change dans Moi.

## Niveaux de lecture

| Niveau | Discours | Vitesse conseillée | Phrases difficiles |
| --- | --- | --- | --- |
| Débutant | Textes courts (30 s – 1 min), phrases simples | 110 MPM | Un son travaillé, phrase courte |
| Intermédiaire | 1 – 2 min, silences et variations de ton | 125 MPM | Deux sons qui alternent |
| Avancé | 2 – 3 min, rhétorique (anaphore, crescendo) | 140 MPM | Enchaînements rapides, consonnes explosives |
| Expert | Grands textes classiques, phrases longues | 155 MPM | Phrases longues et pièges sonores |

## Discours et prompteur

**Catalogue** : carte « À lire maintenant » ou « Continuer » ; carrousel **Grands orateurs** (fiche orateur : dates, rôle, bio courte, ses discours) ; filtres combinables **Thème**, **Époque** (Révolution, XIXe, 1900–1945, après 1945, calculée depuis la date), **Région**, **Type d'orateur** et **Langue** (FR / VO) ; parcours de niveaux ; cartes avec titre, orateur, durée, coche « lu », favori et pastille « VO » pour l'anglais.

**Fiche** : orateur, date et lieu, contexte, thèmes, compétences travaillées, durée, vitesse conseillée, aperçu du texte annoté, mention « Extrait » et lien **Texte intégral**, licence ; un bouton **Lire**.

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

- **Discours** : 66 au catalogue, dont 60 extraits de **grands orateurs** du domaine public (33 en français, 27 en anglais VO, 1588–1960, 51 orateurs : chefs d'État, parlementaires, militantes et militants, penseurs et scientifiques) et 6 textes Elokent. Français : `content/fr/speeches.json` ; anglais : `content/en/speeches.json` ; orateurs : `content/orators.json`. Sources, fondement juridique et textes écartés : [registre des grands orateurs](content/recherche-grands-orateurs.md).
- **Droits** : domaine public strict (auteur mort avant 1956, ou durée plus courte du pays d'origine hors UE). Les grands discours encore protégés (King, Churchill, de Gaulle, Mandela, Kennedy…) sont listés à part pour une demande de licence ultérieure ; relecture juridique avant la publication sur les stores.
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
