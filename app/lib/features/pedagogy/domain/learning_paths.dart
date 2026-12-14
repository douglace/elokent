import '../../../core/domain/models.dart';
import '../../speeches/domain/catalog.dart';

/// Mini-parcours guidé de 4 discours progressifs autour d'un objectif concret.
class LearningPath {
  const LearningPath({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.level,
    required this.focusSkill,
    required this.speechSlugs,
  });

  final String id;
  final String title;
  final String subtitle;
  final Level level;
  final Skill focusSkill;
  final List<String> speechSlugs;

  List<Speech> resolveSpeeches(Catalog catalog) =>
      speechSlugs.map(catalog.speech).whereType<Speech>().toList();
}

/// Quatre mini-parcours éditoriaux construits à partir du catalogue embarqué.
const curatedLearningPaths = <LearningPath>[
  LearningPath(
    id: 'poser-sa-voix',
    title: 'Poser sa voix et ses silences',
    subtitle: 'Ralentir, respirer avant le premier mot et articuler chaque fin de phrase.',
    level: Level.beginner,
    focusSkill: Skill.rhythm,
    speechSlugs: [
      'oser-poser-sa-voix',
      'trois-minutes-pour-se-presenter',
      'ia-commencer-avant-detre-pret',
      'ia-ecouter-avant-de-repondre',
    ],
  ),
  LearningPath(
    id: 'captiver-par-le-recit',
    title: 'Captiver par le récit',
    subtitle: 'Varier les intonations, habiter les blancs et raconter une scène vivante.',
    level: Level.intermediate,
    focusSkill: Skill.voice,
    speechSlugs: [
      'le-pouvoir-du-silence',
      'le-jour-ou-jai-rate-ma-premiere-scene',
      'ia-repartir-apres-lechec',
      'ia-toast-aux-amities-qui-durent',
    ],
  ),
  LearningPath(
    id: 'convaincre-en-debat',
    title: 'Convaincre sans imposer',
    subtitle: 'Structurer un argument, anticiper une objection et conclure avec clarté.',
    level: Level.advanced,
    focusSkill: Skill.rhetoric,
    speechSlugs: [
      'convaincre-sans-imposer',
      'ia-diriger-sans-ecraser',
      'ia-sauver-le-debat-democratique',
      'plaidoyer-pour-la-curiosite',
    ],
  ),
  LearningPath(
    id: 'anaphore-et-grand-souffle',
    title: 'Anaphore & grand souffle',
    subtitle: 'Tenir les périodes amples, bâtir un crescendo et marquer les esprits.',
    level: Level.expert,
    focusSkill: Skill.presence,
    speechSlugs: [
      'victor-hugo-detruire-la-misere',
      'ia-place-des-femmes-dans-la-science',
      'ia-oraison-pour-la-paix-fragile',
      'ia-dernier-rempart-contre-lindifference',
    ],
  ),
];
