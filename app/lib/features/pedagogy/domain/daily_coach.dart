import '../../../core/domain/models.dart';
import '../../diction/domain/tongue_twister.dart';
import '../../speeches/domain/catalog.dart';
import '../data/pedagogy_providers.dart';
import 'pedagogy_models.dart';

/// Compte les séances terminées pour chacune des 6 compétences d'Elokent.
/// Assure la rétrocompatibilité avec les séances antérieures dont `skills`
/// était vide en les déduisant depuis le catalogue.
Map<Skill, int> computeSkillCounts(
  List<PracticeSession> sessions, {
  Catalog? catalog,
}) {
  final counts = {for (final skill in Skill.values) skill: 0};

  for (final session in sessions) {
    if (session.status != SessionStatus.completed) continue;
    var sessionSkills = session.skills;

    if (sessionSkills.isEmpty) {
      if (session.kind == SessionKind.lesson && catalog != null) {
        sessionSkills =
            catalog.speech(session.sourceId)?.skills ?? const [Skill.rhetoric];
      } else if (session.kind == SessionKind.studio) {
        sessionSkills = const [Skill.voice, Skill.rhythm, Skill.presence];
      } else if (session.kind == SessionKind.exercise) {
        if (session.sourceId.startsWith('breathing:')) {
          sessionSkills = const [Skill.voice, Skill.presence];
        } else if (session.sourceId.startsWith('declaim:')) {
          sessionSkills = const [Skill.voice, Skill.presence];
        } else if (session.sourceId.startsWith('impro:')) {
          sessionSkills = const [Skill.improvisation, Skill.rhetoric];
        } else if (session.sourceId.startsWith('sim:')) {
          sessionSkills = const [Skill.presence, Skill.improvisation];
        } else {
          sessionSkills = const [Skill.diction];
        }
      }
    }

    for (final skill in sessionSkills) {
      counts[skill] = (counts[skill] ?? 0) + 1;
    }
  }
  return counts;
}

/// Proposition déterministe d'une séance guidée d'environ 5 minutes.
class DailySessionPlan {
  const DailySessionPlan({
    required this.targetSkill,
    required this.reason,
    required this.warmupRoute,
    required this.warmupTitle,
    required this.warmupSubtitle,
    required this.speech,
    this.tip,
  });

  final Skill targetSkill;
  final String reason;
  final String warmupRoute;
  final String warmupTitle;
  final String warmupSubtitle;
  final Speech speech;
  final Tip? tip;
}

/// Compose une séance guidée cohérente (~5 min) 100 % hors ligne, selon le
/// niveau, les thèmes préférés, les compétences les moins pratiquées et
/// l'historique local.
DailySessionPlan? buildDailySessionPlan({
  required Catalog catalog,
  required List<TongueTwister> twisters,
  required List<Tip> tips,
  required List<PracticeSession> sessions,
  required Preferences preferences,
}) {
  final language = preferences.originalVersion
      ? SpeechLanguage.all
      : SpeechLanguage.fr;
  final pool = catalog.filter(SpeechFilters(language: language));
  if (pool.isEmpty) return null;

  final counts = computeSkillCounts(sessions, catalog: catalog);

  // Compétences couvertes par les discours (ordre pédagogique naturel au départ).
  const speechSkillOrder = [
    Skill.rhythm,
    Skill.voice,
    Skill.diction,
    Skill.rhetoric,
    Skill.presence,
  ];

  // Choisit la compétence la moins pratiquée.
  var targetSkill = speechSkillOrder.first;
  var minCount = counts[targetSkill] ?? 0;
  for (final skill in speechSkillOrder) {
    final c = counts[skill] ?? 0;
    if (c < minCount) {
      minCount = c;
      targetSkill = skill;
    }
  }

  final completedIds = {
    for (final s in sessions)
      if (s.kind == SessionKind.lesson && s.status == SessionStatus.completed)
        s.sourceId,
  };
  final toRetryIds = {
    for (final s in sessions)
      if (s.kind == SessionKind.lesson &&
          s.status == SessionStatus.completed &&
          s.optionalRating == 1)
        s.sourceId,
  };

  final levelPool = pool
      .where((s) => s.level == preferences.initialLevel)
      .toList();
  final candidates = levelPool.isNotEmpty ? levelPool : pool;

  Speech pickSpeech() {
    // 1. Discours du niveau non lu travaillant la compétence cible (+ thème préféré si dispo)
    final matchingSkill = candidates
        .where((s) => s.skills.contains(targetSkill))
        .toList();
    final unreadSkill = matchingSkill
        .where((s) => !completedIds.contains(s.slug))
        .toList();

    final preferredUnreadSkill = unreadSkill
        .where((s) => s.themes.any(preferences.themes.contains))
        .firstOrNull;
    if (preferredUnreadSkill != null) return preferredUnreadSkill;
    if (unreadSkill.isNotEmpty) return unreadSkill.first;

    // 2. Discours marqué « À retravailler »
    final retry = candidates
        .where((s) => toRetryIds.contains(s.slug))
        .firstOrNull;
    if (retry != null) return retry;

    // 3. N'importe quel discours non lu du niveau
    final anyUnread = candidates
        .where((s) => !completedIds.contains(s.slug))
        .firstOrNull;
    if (anyUnread != null) return anyUnread;

    return matchingSkill.isNotEmpty ? matchingSkill.first : candidates.first;
  }

  final chosenSpeech = pickSpeech();
  final chosenTip = tipForSpeech(chosenSpeech, tips);

  // Échauffement adapté à la compétence cible.
  final levelTwisters = twisters
      .where((t) => t.level == preferences.initialLevel)
      .toList();
  final fallbackTwister = levelTwisters.isNotEmpty
      ? levelTwisters.first
      : (twisters.isNotEmpty ? twisters.first : null);

  final useDictionWarmup =
      (targetSkill == Skill.diction || targetSkill == Skill.rhetoric) &&
      fallbackTwister != null;

  final reason = minCount == 0
      ? 'Cap du jour : ${skillLabel(targetSkill)} — idéal pour équilibrer ton entraînement.'
      : toRetryIds.contains(chosenSpeech.slug)
      ? 'Tu avais noté ce discours « À retravailler » : une seconde lecture ancre le progrès.'
      : 'Cap du jour : ${skillLabel(targetSkill)} (ta compétence la moins pratiquée récemment).';

  return DailySessionPlan(
    targetSkill: targetSkill,
    reason: reason,
    warmupRoute: useDictionWarmup
        ? '/diction/${fallbackTwister.slug}'
        : '/practice/breathing',
    warmupTitle: useDictionWarmup
        ? 'Échauffement diction (${fallbackTwister.focus})'
        : 'Échauffement souffle (4-4-6)',
    warmupSubtitle: useDictionWarmup
        ? fallbackTwister.text
        : '1 minute pour poser ta voix et calmer le débit',
    speech: chosenSpeech,
    tip: chosenTip,
  );
}
