import 'package:flutter/material.dart';

import '../../../core/domain/models.dart';
import '../../speeches/domain/catalog.dart';
import '../../teleprompter/domain/eloquence_markup_parser.dart';

/// Libellé français concis pour chacune des 6 compétences d'éloquence.
String skillLabel(Skill skill) => switch (skill) {
  Skill.diction => 'Diction',
  Skill.voice => 'Voix & souffle',
  Skill.rhythm => 'Rythme & silences',
  Skill.rhetoric => 'Rhétorique',
  Skill.improvisation => 'Improvisation',
  Skill.presence => 'Présence',
};

/// Icône associée à chacune des 6 compétences.
IconData skillIcon(Skill skill) => switch (skill) {
  Skill.diction => Icons.record_voice_over_rounded,
  Skill.voice => Icons.air_rounded,
  Skill.rhythm => Icons.graphic_eq_rounded,
  Skill.rhetoric => Icons.auto_stories_rounded,
  Skill.improvisation => Icons.bolt_rounded,
  Skill.presence => Icons.visibility_rounded,
};

/// Fiche pédagogique actionnable (`content/fr/tips.json`).
class Tip {
  const Tip({
    required this.slug,
    required this.language,
    required this.title,
    required this.pillar,
    required this.summary,
    required this.bodyMarkdown,
    required this.readMinutes,
    this.relatedSpeechSlugs = const [],
  });

  final String slug;
  final String language;
  final String title;
  final String pillar;
  final String summary;
  final String bodyMarkdown;
  final int readMinutes;
  final List<String> relatedSpeechSlugs;

  Skill get skill => switch (pillar) {
    'voix_souffle' => Skill.voice,
    'diction' => Skill.diction,
    'rythme_silences' => Skill.rhythm,
    'rhetorique' => Skill.rhetoric,
    'posture_trac' => Skill.presence,
    _ => Skill.rhetoric,
  };

  /// Découpe le corps Markdown simple en sections (`### Titre` + paragraphes).
  List<({String? heading, String body})> get sections {
    final result = <({String? heading, String body})>[];
    String? currentHeading;
    final buffer = <String>[];

    void flush() {
      final text = buffer.join('\n').trim();
      buffer.clear();
      if (text.isNotEmpty) {
        result.add((heading: currentHeading, body: text));
      }
    }

    for (final rawLine in bodyMarkdown.split('\n')) {
      final line = rawLine.trim();
      if (line.startsWith('### ')) {
        flush();
        currentHeading = line.substring(4).trim();
      } else {
        buffer.add(line);
      }
    }
    flush();
    return result;
  }

  factory Tip.fromJson(Map<String, dynamic> json) => Tip(
    slug: json['slug'] as String,
    language: json['language'] as String,
    title: json['title'] as String,
    pillar: json['pillar'] as String,
    summary: json['summary'] as String,
    bodyMarkdown: json['body_markdown'] as String,
    readMinutes: json['read_minutes'] as int? ?? 2,
    relatedSpeechSlugs: ((json['related_speech_slugs'] as List?) ?? const [])
        .cast<String>(),
  );
}

/// Citation à déclamer (`content/fr/quotes.json`).
class Quote {
  const Quote({
    required this.slug,
    required this.language,
    required this.text,
    required this.author,
    required this.theme,
    required this.defaultTone,
  });

  final String slug;
  final String language;
  final String text;
  final String author;
  final String theme;
  final String defaultTone;

  /// Intention contrastée proposée pour le défi des 2 intentions.
  String get contrastTone {
    final lower = defaultTone.toLowerCase();
    if (lower.contains('solennel') || lower.contains('ferme')) {
      return 'Chaleureux et complice';
    }
    if (lower.contains('chaleureux') || lower.contains('complice')) {
      return 'Solennel et grave';
    }
    if (lower.contains('ironique') || lower.contains('malicieux')) {
      return 'Sincère et posé';
    }
    if (lower.contains('posé') || lower.contains('limpide')) {
      return 'Énergique et urgent';
    }
    return 'Intime, presque chuchoté';
  }

  factory Quote.fromJson(Map<String, dynamic> json) => Quote(
    slug: json['slug'] as String,
    language: json['language'] as String,
    text: json['text'] as String,
    author: json['author'] as String,
    theme: json['theme'] as String,
    defaultTone: json['default_tone'] as String,
  );
}

/// Exercice pratique issu de `content/fr/exercises.json` (respiration, improvisation…).
class PracticeExercise {
  const PracticeExercise({
    required this.slug,
    required this.language,
    required this.type,
    required this.title,
    required this.difficulty,
    required this.promptContent,
    required this.config,
  });

  final String slug;
  final String language;
  final String type;
  final String title;
  final Level difficulty;
  final String promptContent;
  final Map<String, dynamic> config;

  bool get isBreathing => type == 'breathing';
  bool get isImprovisation => type == 'improvisation';

  int get inhaleSeconds => (config['inhale_seconds'] as num?)?.toInt() ?? 4;
  int get holdSeconds => (config['hold_seconds'] as num?)?.toInt() ?? 4;
  int get exhaleSeconds => (config['exhale_seconds'] as num?)?.toInt() ?? 6;
  int get cycles => (config['cycles'] as num?)?.toInt() ?? 4;

  int get prepSeconds => (config['prep_seconds'] as num?)?.toInt() ?? 15;
  int get speakSeconds => (config['speak_seconds'] as num?)?.toInt() ?? 60;
  String get structureHint =>
      (config['structure_hint'] as String?) ??
      '1. Accroche • 2. Idée + exemple • 3. Chute mémorable';

  factory PracticeExercise.fromJson(Map<String, dynamic> json) =>
      PracticeExercise(
        slug: json['slug'] as String,
        language: json['language'] as String,
        type: json['type'] as String,
        title: json['title'] as String,
        difficulty: Level.values.byName(json['difficulty'] as String),
        promptContent: json['prompt_content'] as String,
        config: Map<String, dynamic>.from(json['config'] as Map),
      );
}

/// Explication pédagogique d'une technique oratoire (`focus_skills`).
class TechniqueGuide {
  const TechniqueGuide({
    required this.label,
    required this.skill,
    required this.definition,
    required this.howToSpeak,
    required this.debriefCheck,
  });

  final String label;
  final Skill skill;
  final String definition;
  final String howToSpeak;
  final String debriefCheck;
}

/// Résout une explication pédagogique claire pour n'importe quel tag `focus_skills`.
TechniqueGuide guideForFocusSkill(String rawTag) {
  final lower = rawTag.toLowerCase();

  if (lower.contains('anaphore')) {
    return TechniqueGuide(
      label: rawTag,
      skill: Skill.rhetoric,
      definition:
          'Répétition d’un même début de phrase pour installer une pulsation et renforcer l’adhésion.',
      howToSpeak:
          'Marque une micro-pause avant chaque reprise et monte légèrement d’un cran en intensité.',
      debriefCheck: 'Reprises d’anaphore assumées et progressives',
    );
  }
  if (lower.contains('silence')) {
    return TechniqueGuide(
      label: rawTag,
      skill: Skill.rhythm,
      definition:
          'Arrêt volontaire de 1 à 2 secondes qui donne du poids aux mots et remplace les « euh ».',
      howToSpeak:
          'Ferme la bouche tranquillement sur chaque marque Silence : laisse l’idée résonner avant de repartir.',
      debriefCheck: 'Silences vraiment tenus sans précipitation',
    );
  }
  if (lower.contains('souffle')) {
    return TechniqueGuide(
      label: rawTag,
      skill: Skill.voice,
      definition:
          'Gestion d’une inspiration basse pour porter une phrase longue jusqu’au point final sans faiblir.',
      howToSpeak:
          'Recharge tranquillement sur chaque repère Respire avant de manquer d’air, épaules relâchées.',
      debriefCheck: 'Souffle stable jusqu’au bout des phrases longues',
    );
  }
  if (lower.contains('gradation')) {
    return TechniqueGuide(
      label: rawTag,
      skill: Skill.rhetoric,
      definition:
          'Enchaînement de termes de plus en plus forts qui conduit l’auditoire vers un point culminant.',
      howToSpeak:
          'Détache chaque palier avec un léger ralentissement et appuie nettement le dernier terme.',
      debriefCheck: 'Montée progressive sentie sur les gradations',
    );
  }
  if (lower.contains('question')) {
    return TechniqueGuide(
      label: rawTag,
      skill: Skill.rhetoric,
      definition:
          'Question adressée au public pour éveiller son attention sans attendre de réponse immédiate.',
      howToSpeak:
          'Laisse la voix monter légèrement en fin de question, puis tiens un court silence complice.',
      debriefCheck: 'Questions posées avec un vrai silence d’écoute',
    );
  }
  if (lower.contains('règle de trois') || lower.contains('regle de trois')) {
    return TechniqueGuide(
      label: rawTag,
      skill: Skill.rhetoric,
      definition:
          'Regroupement de trois idées ou trois mots qui crée un rythme naturel, musical et mémorable.',
      howToSpeak:
          'Sépare nettement les trois temps (élan, confirmation, chute) en posant la voix sur le troisième.',
      debriefCheck: 'Rythme ternaire clairement détaché en 3 temps',
    );
  }
  if (lower.contains('crescendo')) {
    return TechniqueGuide(
      label: rawTag,
      skill: Skill.voice,
      definition:
          'Montée progressive d’énergie, de présence et d’ampleur vocale jusqu’à l’idée centrale.',
      howToSpeak:
          'Démarre volontairement un peu plus calme et plus bas pour garder de la marge dans la montée.',
      debriefCheck: 'Départ posé laissant de la place au crescendo',
    );
  }
  if (lower.contains('antithèse') || lower.contains('antithese') || lower.contains('contraste')) {
    return TechniqueGuide(
      label: rawTag,
      skill: Skill.rhetoric,
      definition:
          'Opposition de deux idées fortes dans une même phrase pour rendre un enjeu immédiatement limpide.',
      howToSpeak:
          'Marque une micro-pause au milieu et différencie nettement la couleur vocale des deux pôles.',
      debriefCheck: 'Oppositions et contrastes bien détachés',
    );
  }
  if (lower.contains('nuance') || lower.contains('variation') || lower.contains('émotion')) {
    return TechniqueGuide(
      label: rawTag,
      skill: Skill.voice,
      definition:
          'Changement de couleur vocale, de débit ou d’intensité pour éviter la monotonie et habiter le sens.',
      howToSpeak:
          'Change d’énergie à chaque bandeau de Ton : un ton plus intime demande une voix plus proche.',
      debriefCheck: 'Changements de ton perceptibles au fil du texte',
    );
  }
  if (lower.contains('articulation') || lower.contains('précision') || lower.contains('precision') || lower.contains('clarté')) {
    return TechniqueGuide(
      label: rawTag,
      skill: Skill.diction,
      definition:
          'Netteté des consonnes et des fins de phrases pour être compris sans effort même sans parler fort.',
      howToSpeak:
          'Maintiens ton énergie sur les trois derniers mots de chaque phrase et ouvre bien les voyelles.',
      debriefCheck: 'Fins de phrases nettes et consonnes audibles',
    );
  }
  if (lower.contains('débit') || lower.contains('debit') || lower.contains('découper') || lower.contains('decouper')) {
    return TechniqueGuide(
      label: rawTag,
      skill: Skill.rhythm,
      definition:
          'Maîtrise d’une vitesse confortable et découpage des longues phrases en groupes de sens digestes.',
      howToSpeak:
          'Ne cours pas après le prompteur : appuie-toi sur la ponctuation pour respirer entre deux idées.',
      debriefCheck: 'Débit régulier et phrases longues bien découpées',
    );
  }
  if (lower.contains('chute')) {
    return TechniqueGuide(
      label: rawTag,
      skill: Skill.rhythm,
      definition:
          'Dernière phrase du discours, plus lente et plus grave, qui laisse une empreinte durable.',
      howToSpeak:
          'Ralentis franchement sur la dernière phrase et tiens deux secondes de silence après le dernier mot.',
      debriefCheck: 'Chute finale ralentie et posée dans le silence',
    );
  }
  if (lower.contains('storytelling') || lower.contains('récit') || lower.contains('accroche')) {
    return TechniqueGuide(
      label: rawTag,
      skill: Skill.rhetoric,
      definition:
          'Art de faire voir une scène vécue avant d’en tirer une idée universelle pour l’auditoire.',
      howToSpeak:
          'Parle comme si tu racontais la scène à une personne en face de toi, sans réciter.',
      debriefCheck: 'Ton vivant et narratif, pas récité',
    );
  }
  if (lower.contains('respiration')) {
    return TechniqueGuide(
      label: rawTag,
      skill: Skill.voice,
      definition:
          'Respiration abdominale calme qui libère la gorge, stabilise le timbre et apaise le trac.',
      howToSpeak:
          'Prends une inspiration basse par le nez avant le premier mot et sur chaque marque Respire.',
      debriefCheck: 'Respiration calme avant d’attaquer les phrases',
    );
  }
  if (lower.contains('projection') || lower.contains('autorité') || lower.contains('solenn') || lower.contains('gravité')) {
    return TechniqueGuide(
      label: rawTag,
      skill: Skill.presence,
      definition:
          'Posture ancrée et voix portée vers le fond de la pièce, sans crier ni forcer la gorge.',
      howToSpeak:
          'Tiens-toi droit, relâche la mâchoire et adresse tes mots en face de toi avec calme.',
      debriefCheck: 'Voix posée et présence assurée sans forcer',
    );
  }

  final mapped = skillForFocusTag(rawTag);
  return TechniqueGuide(
    label: rawTag,
    skill: mapped,
    definition: switch (mapped) {
      Skill.diction =>
        'Travail d’articulation et de précision vocale pour rendre chaque mot limpide.',
      Skill.voice =>
        'Travail d’appui du souffle, de timbre et de nuances pour donner du relief au discours.',
      Skill.rhythm =>
        'Travail de cadence, de pauses et de silences pour laisser respirer chaque idée.',
      Skill.rhetoric =>
        'Procédé de construction oratoire qui clarifie l’argumentation et renforce la mémorisation.',
      Skill.improvisation =>
        'Capacité à organiser rapidement ses idées à l’oral autour d’un fil clair.',
      Skill.presence =>
        'Ancrage, calme et intention sincère qui installent la confiance face à l’auditoire.',
    },
    howToSpeak:
        'Appuie-toi sur les mots mis en valeur et prends le temps de marquer chaque pause.',
    debriefCheck: 'Point travaillé maîtrisé : $rawTag',
  );
}

/// Retourne 2 à 3 critères concrets d'auto-observation pour le débrief d'un discours.
List<String> debriefChecksForSkills(List<String> focusSkills) {
  final checks = <String>[];
  for (final tag in focusSkills.take(3)) {
    final check = guideForFocusSkill(tag).debriefCheck;
    if (!checks.contains(check)) checks.add(check);
  }
  if (checks.length < 2) {
    for (final fallback in const [
      'Silences et pauses respectés',
      'Fins de phrases nettes et audibles',
      'Mots clés mis en valeur par la voix',
    ]) {
      if (checks.length >= 3) break;
      if (!checks.contains(fallback)) checks.add(fallback);
    }
  }
  return checks;
}

/// Mouvement rhétorique d'un paragraphe pour le mode « Décryptage ».
class RhetoricMovement {
  const RhetoricMovement({
    required this.paragraphIndex,
    required this.label,
    required this.explanation,
    this.devices = const [],
  });

  final int paragraphIndex;
  final String label;
  final String explanation;
  final List<String> devices;
}

/// Analyse rhétorique locale et déterministe d'un discours pour le mode
/// « Décryptage » sur la fiche discours.
List<RhetoricMovement> analyzeSpeechRhetoric(Speech speech) {
  final blocks = EloquenceMarkupParser.parse(speech.content);
  final paragraphs = <ParagraphBlock>[
    for (final block in blocks)
      if (block is ParagraphBlock) block,
  ];
  final total = paragraphs.length;
  if (total == 0) return const [];

  String plainText(ParagraphBlock block) => block.tokens
      .where(
        (t) =>
            t.type == EloquenceTokenType.text ||
            t.type == EloquenceTokenType.emphasis,
      )
      .map((t) => t.text)
      .join();

  List<String> detectDevices(ParagraphBlock block) {
    final text = plainText(block);
    final devices = <String>[];
    final silences = block.tokens
        .where((t) => t.type == EloquenceTokenType.silence)
        .length;
    final emphases = block.tokens
        .where((t) => t.type == EloquenceTokenType.emphasis)
        .length;

    if (text.contains('?')) {
      devices.add('Question oratoire');
    }
    // Anaphore simple : deux phrases ou lignes qui démarrent par les mêmes 2 mots.
    final lines = text
        .split(RegExp(r'[\n.!?]+'))
        .map((s) => s.trim())
        .where((s) => s.split(RegExp(r'\s+')).length >= 3)
        .toList();
    final starts = <String, int>{};
    for (final line in lines) {
      final words = line.toLowerCase().split(RegExp(r'\s+'));
      final key = '${words[0]} ${words[1]}';
      starts[key] = (starts[key] ?? 0) + 1;
    }
    if (starts.values.any((c) => c >= 2)) {
      devices.add('Anaphore');
    }
    if (emphases >= 3) {
      devices.add('Rythme ternaire / appuis');
    }
    if (RegExp(
      r'\b(mais|pourtant|non pas|ce n’est pas|ce n\x27est pas|au lieu de|plutôt que)\b',
      caseSensitive: false,
    ).hasMatch(text)) {
      devices.add('Contraste / antithèse');
    }
    if (silences >= 1) {
      devices.add(silences > 1 ? '$silences silences forts' : 'Silence fort');
    }
    return devices;
  }

  final movements = <RhetoricMovement>[];
  for (var i = 0; i < total; i++) {
    final paragraph = paragraphs[i];
    final text = plainText(paragraph);
    final devices = detectDevices(paragraph);

    final (String label, String explanation) = switch (i) {
      0 => (
        'Exorde · Accroche',
        'Installe la présence dès les premiers mots et ouvre l’enjeu du discours.',
      ),
      _ when i == total - 1 => (
        'Péroraison · Chute',
        'Rassemble l’essentiel et laisse résonner l’idée finale dans le silence.',
      ),
      _
          when RegExp(
            r'\b(on nous dit|certains|objection|peut-être|mais on|pourtant|dira-t-on)\b',
            caseSensitive: false,
          ).hasMatch(text) &&
              i >= total ~/ 2 =>
        (
          'Réfutation · Nuance',
          'Anticipe une objection ou renverse une idée reçue pour renforcer la crédibilité.',
        ),
      1 when total >= 4 => (
        'Narration · Constat',
        'Ancre le propos dans un fait vécu ou une situation concrète partagée avec l’auditoire.',
      ),
      _ => (
        'Confirmation · Développement',
        'Déploie la preuve et fait progresser la tension oratoire vers la conclusion.',
      ),
    };

    movements.add(
      RhetoricMovement(
        paragraphIndex: i,
        label: label,
        explanation: explanation,
        devices: devices,
      ),
    );
  }
  return movements;
}
