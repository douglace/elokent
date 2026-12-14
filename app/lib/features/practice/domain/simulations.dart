import '../../../core/domain/models.dart';

/// Scénario de mise en situation réelle (100 % hors ligne) avec objection ou
/// relance surprise à mi-parcours.
class SimulationScenario {
  const SimulationScenario({
    required this.id,
    required this.shortLabel,
    required this.title,
    required this.audience,
    required this.difficulty,
    required this.speakSeconds,
    required this.prompt,
    required this.structureSteps,
    required this.surpriseObjection,
    required this.calmTip,
  });

  final String id;
  final String shortLabel;
  final String title;
  final String audience;
  final Level difficulty;
  final int speakSeconds;
  final String prompt;
  final List<String> structureSteps;
  final String surpriseObjection;
  final String calmTip;
}

/// Sept situations réelles issues du référentiel Elokent.
const curatedSimulations = <SimulationScenario>[
  SimulationScenario(
    id: 'entretien',
    shortLabel: 'Entretien',
    title: 'Répondre à une question d’entretien exigeante',
    audience: 'Recruteur / Responsable d’équipe',
    difficulty: Level.beginner,
    speakSeconds: 75,
    prompt:
        'Raconte une difficulté ou un échec professionnel (ou d’étude) et montre concrètement ce que tu en as appris.',
    structureSteps: [
      '1. Contexte bref et factuel (sans te dévaloriser)',
      '2. Ce que tu as corrigé concrètement',
      '3. Le réflexe durable que tu en gardes aujourd’hui',
    ],
    surpriseObjection:
        '« Qu’est-ce qui nous prouve que cette erreur ne se reproduira pas dans notre équipe ? »',
    calmTip: 'Respire 2 s, reformule la question calmement, puis cite un fait précis.',
  ),
  SimulationScenario(
    id: 'reunion',
    shortLabel: 'Réunion',
    title: 'Défendre une proposition en réunion',
    audience: 'Collègues pressés et sceptiques',
    difficulty: Level.intermediate,
    speakSeconds: 75,
    prompt:
        'Propose une amélioration simple dans l’organisation de ton équipe ou projet et demande un test concret de 2 semaines.',
    structureSteps: [
      '1. Constat partagé par tous',
      '2. Proposition en une phrase claire',
      '3. Petit pas concret à tester sans risque',
    ],
    surpriseObjection:
        '« On n’a vraiment pas le temps de changer nos habitudes cette semaine. »',
    calmTip: 'Valide la contrainte de temps avant de montrer que le test en fait gagner.',
  ),
  SimulationScenario(
    id: 'pitch',
    shortLabel: 'Pitch 60 s',
    title: 'Convaincre en 60 secondes chrono',
    audience: 'Client, partenaire ou investisseur',
    difficulty: Level.intermediate,
    speakSeconds: 60,
    prompt:
        'Présente un projet, un produit ou une idée qui te tient à cœur à quelqu’un qui n’a qu’une minute.',
    structureSteps: [
      '1. Problème vécu en une image forte',
      '2. Ta solution et son bénéfice concret',
      '3. Une question ouverte pour poursuivre l’échange',
    ],
    surpriseObjection:
        '« Concrètement, qu’est-ce qui vous distingue de ce qui existe déjà ? »',
    calmTip: 'Ne parle pas plus vite : ralentis et donne UNE différence nette.',
  ),
  SimulationScenario(
    id: 'soutenance',
    shortLabel: 'Soutenance',
    title: 'Défendre un projet devant un jury',
    audience: 'Jury académique ou comité technique',
    difficulty: Level.advanced,
    speakSeconds: 90,
    prompt:
        'Présente l’enjeu principal de ton sujet, ta démarche et le résultat dont tu es le plus fier.',
    structureSteps: [
      '1. Question centrale et pourquoi elle compte',
      '2. Démarche en 3 étapes limpides',
      '3. Résultat clé et ouverture',
    ],
    surpriseObjection:
        '« Quelle est, selon vous, la principale limite de votre approche ? »',
    calmTip: 'Accueillir une limite avec lucidité renforce immédiatement ta crédibilité.',
  ),
  SimulationScenario(
    id: 'debat',
    shortLabel: 'Débat',
    title: 'Répondre à un désaccord sans hausser le ton',
    audience: 'Interlocuteur en désaccord',
    difficulty: Level.advanced,
    speakSeconds: 90,
    prompt:
        'Défends une position nuancée sur un sujet de société ou d’actualité en prouvant d’abord que tu as compris l’autre point de vue.',
    structureSteps: [
      '1. Nommer le terrain commun',
      '2. Exposer ton argument principal avec un exemple',
      '3. Ouvrir sur une piste constructive',
    ],
    surpriseObjection:
        '« C’est facile en théorie, mais vous minimisez complètement les risques ! »',
    calmTip: 'Baisse légèrement le volume et ralentis : le calme désamorce la tension.',
  ),
  SimulationScenario(
    id: 'ceremonie',
    shortLabel: 'Toast',
    title: 'Prononcer un toast sincère et mémorable',
    audience: 'Proches, famille ou amis réunis',
    difficulty: Level.beginner,
    speakSeconds: 60,
    prompt:
        'Remercie ou célèbre une personne chère autour d’un souvenir vrai et de ce qu’elle t’apporte.',
    structureSteps: [
      '1. Sourire et adresse directe à la salle',
      '2. Un souvenir précis qui fait sourire',
      '3. Un vœu simple, posé dans le silence',
    ],
    surpriseObjection:
        'Consigne présence : marque 2 secondes de vrai silence et souris avant ta toute dernière phrase.',
    calmTip: 'N’essaie pas d’être parfait : une voix sincère touche toujours juste.',
  ),
  SimulationScenario(
    id: 'camera',
    shortLabel: 'Face caméra',
    title: 'Captiver en visioconférence ou vidéo courte',
    audience: 'Audience à distance derrière l’écran',
    difficulty: Level.intermediate,
    speakSeconds: 60,
    prompt:
        'Partage un conseil utile ou une leçon apprise récemment comme si tu parlais à une seule personne derrière la caméra.',
    structureSteps: [
      '1. Accroche directe dès les 3 premières secondes',
      '2. Un exemple concret et visuel',
      '3. Phrase de conclusion courte et mémorable',
    ],
    surpriseObjection:
        'Relance : résume maintenant ton idée centrale en UNE seule phrase courte, regard fixe.',
    calmTip: 'Imagine un ami bienveillant juste derrière l’objectif et articule tes fins de phrases.',
  ),
];
