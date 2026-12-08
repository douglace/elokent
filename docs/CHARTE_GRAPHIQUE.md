# Charte graphique officielle — Elokent

Version 1.0 · 5 décembre 2026 · Identité validée : Élo / Fredoka / Bleu azur

## 1. ADN de marque

Elokent est le compagnon d'apprentissage de l'éloquence. Sa promesse : rendre la pratique orale quotidienne simple, accessible et motivante. Sa signature : **Parle. Ose. Progresse.** L'univers visuel emprunte aux applications ludiques leur énergie, sans imiter une marque existante. Il s'adresse aux adultes, étudiants et professionnels autant qu'aux débutants.

Trois principes : chaleureux sans infantiliser, vivant sans distraire, encourageant sans culpabiliser. Tutoiement cohérent dans l'interface ; phrases courtes, consignes concrètes ; le feedback valorise l'effort et propose une prochaine étape.

## 2. Identité et logotype

- **Symbole de marque** : Élo, une mascotte bleue dont la forme rappelle une bulle de conversation, avec des oreilles arrondies, deux yeux expressifs, des joues orange et un sourire blanc. Le contour bleu profond donne du relief.
- **Logotype** : `elokent` en minuscules, Fredoka 700, crénage légèrement serré (-0,04 em), bleu profond sur fond clair ; blanc sur fond sombre.
- **Logo principal** : Élo à gauche, logotype à droite, alignés sur le centre optique. Hauteur du logotype environ 45 % de la hauteur du symbole.
- **Logo secondaire** : composition verticale, symbole au-dessus du logotype. Utiliser sur écran de lancement, affiche ou couverture.
- **Icône** : Élo seul sur fond bleu pastel ou blanc, carré 1024 × 1024 pour le master. Ne pas cuire l'arrondi du cadre système dans les exports destinés aux stores ; conserver le symbole dans la zone centrale (environ 72 % de la largeur).
- **Monochrome** : silhouette simplifiée en bleu profond ou blanc, réservée aux contraintes d'impression et aux petites tailles.

Zone de protection : au moins 25 % de la largeur du symbole autour du logo. Taille minimale : 32 px pour la mascotte détaillée, 120 px pour le logo horizontal ; en dessous, utiliser la silhouette simple. Ne jamais étirer, retourner, incliner, recolorer arbitrairement, ajouter un effet métallique ou superposer à un fond trop chargé. Les déclinaisons vectorielles et le logotype sont présentés dans la planche HTML.

## 3. Mascotte Élo

Élo est un compagnon, non un juge. Son expression neutre et souriante constitue le logo officiel. Les illustrations secondaires peuvent modifier la bouche, les paupières, la pose et ajouter des accessoires tant que les proportions, le bleu et les joues orange restent reconnaissables. Les états recommandés : accueil, concentration, encouragement, réussite, écoute et repos. Ne pas afficher de visage déçu ou menaçant après un échec. Limiter la présence d'Élo dans le téléprompteur et l'enregistrement, où la concentration prime.

## 4. Couleurs et tokens

| Token | Clair | Sombre | Usage |
| --- | --- | --- | --- |
| brand | `#1679D5` | `#64B5FF` | Identité, progression sélectionnée |
| brandStrong | `#0752A4` | `#1679D5` | Bouton principal (texte blanc en clair), liens et contour |
| brandSoft | `#E1F2FF` | `#203D58` | Cartes pédagogiques |
| accent | `#FF9855` | `#FF9855` | Récompense, joues d'Élo, moments d'enthousiasme |
| background | `#F6FAFD` | `#111F2D` | Fond principal |
| surface | `#FFFFFF` | `#1B2B3C` | Cartes et navigation |
| text | `#172B40` | `#F4F8FF` | Texte principal |
| textSecondary | `#536779` | `#B6C6D8` | Texte secondaire |
| border | `#D8E5EF` | `#354B61` | Bordures et séparateurs |
| success | `#16835F` | `#62D5A7` | Succès et validation |
| warning | `#A65B0B` | `#FFB86D` | Attention |
| error | `#B83442` | `#FF8E98` | Erreur et enregistrement actif |

Le bleu azur est la couleur de reconnaissance, le bleu profond garantit le contraste des actions principales. Orange : accents ponctuels et récompenses, jamais texte blanc sur orange. Ne pas transmettre une information uniquement par couleur ; ajouter libellé et/ou icône. Le thème sombre privilégie la scène de lecture, sans perdre l'identité bleue. Tester les couples de couleurs et viser WCAG AA (4,5:1 texte normal, 3:1 grand texte et éléments non textuels).

## 5. Typographie

Fredoka (600–700) : logotype, titres, chapitres, chiffres marquants. Nunito (400–900) : interface, boutons, descriptions, formulaires, lecture et téléprompteur. Les polices sont à embarquer avec leurs licences OFL vérifiées dans l'application afin de fonctionner hors ligne. Les exemples HTML utilisent les polices web si disponibles, avec secours système.

| Style | Taille / interligne | Graisse |
| --- | --- | --- |
| Display | 40 / 44 | Fredoka 700 |
| Titre écran | 32 / 36 | Fredoka 600 |
| Titre section | 24 / 29 | Fredoka 600 |
| Titre carte | 20 / 25 | Fredoka 600 |
| Corps | 16 / 24 | Nunito 500–600 |
| Secondaire | 14 / 20 | Nunito 600 |
| Bouton | 16 / 20 | Nunito 800 |
| Légende | 12 / 16 | Nunito 600 |
| Prompteur | 28 / 40 par défaut | Nunito 600 (réglable 20–48 sp) |

Ne pas employer Fredoka pour de longs paragraphes ; conserver le support des tailles système et des accents français.

## 6. Système d'interface

- Grille 4 dp, espacement 4/8/12/16/24/32/48. Marges écran 20 dp ; largeur de contenu raisonnable sur tablette.
- Rayons : 12 dp (petits contrôles), 16 dp (boutons), 20 dp (cartes), 24 dp (modales), 999 dp (pastilles). Bordure 1–2 dp. Zones tactiles ≥ 48 dp.
- Le bouton primaire est bleu profond avec texte blanc et un léger relief inférieur bleu plus foncé. Enfoncement de 3 dp au toucher ; pas de relief en état désactivé. Secondaire : contour bleu, fond transparent. Tertiaire : texte bleu avec zone tactile suffisante.
- Cartes : surface blanche ou bleu pastel, titre lisible, une action principale maximum. Navigation basse : cinq onglets Aujourd'hui, Académie, Studio, Entraînement, Progression ; icônes arrondies 24 dp et libellés.
- Les repères de discours restent textuels : Respire, Pause, Silence, Ton ; emphase en couleur + graisse. La zone de focus n'est pas encombrée par Élo.
- Progression : barre accompagnée d'une valeur, défis et jalons facultatifs, aucune comparaison culpabilisante.
- Motion : transitions 150–250 ms, micro-rebond de réussite 300–500 ms, animation de respiration désactivable et respect de la réduction des animations.

## 7. Écrans de référence

| Écran | Hiérarchie et éléments clés |
| --- | --- |
| Bienvenue | Élo, promesse, action Commencer, accès sans compte |
| Aujourd'hui | Objectif du jour, routine 5 min, série, action unique |
| Académie | Modules, chemin d'apprentissage explicite, bibliothèque |
| Studio | Discours personnels, recherche, import, première répétition |
| Entraînement | Exercices par compétence, défi d'improvisation |
| Téléprompteur | Fond sombre, texte lisible, zone focus, temps et contrôles |
| Débrief | Résumé, réécoute, auto-évaluation, prochaine pratique |
| Progression | Objectifs, jours pratiqués, tendances et compétences |

Les écrans illustrés sont des maquettes de référence et non des fonctionnalités déjà livrées. La planche HTML officielle fournit des exemples visuels et les exports SVG de la mascotte.

## 8. Livrables et gouvernance

Le fichier `docs/elokent-charte-officielle.html` illustre l'identité et propose le téléchargement des symboles SVG. Le symbole master est `docs/elo-logo.svg`. Le logotype reste typographique dans la planche ; pour un export d'impression, convertir Fredoka 700 en tracés après vérification de la police et de sa licence. Le kit de production devra inclure les masters SVG, exports PNG adaptés aux stores, polices et licences, tokens Flutter et variantes de mascotte.

La présente charte remplace la direction artistique Scène & Édition du CDC V2 et est intégrée dans le thème Flutter (`app/lib/core/theme/elokent_theme.dart`). Les évolutions de marque doivent être validées et versionnées avant intégration.
