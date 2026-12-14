import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/models.dart';
import '../../speeches/domain/catalog.dart';
import '../domain/pedagogy_models.dart';

const _root = 'assets/content/fr';

Future<List<Tip>> loadTips(AssetBundle bundle) async {
  final raw = await bundle.loadString('$_root/tips.json');
  final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  return list.map(Tip.fromJson).toList(growable: false);
}

Future<List<Quote>> loadQuotes(AssetBundle bundle) async {
  final raw = await bundle.loadString('$_root/quotes.json');
  final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  return list.map(Quote.fromJson).toList(growable: false);
}

Future<List<PracticeExercise>> loadExercises(AssetBundle bundle) async {
  final raw = await bundle.loadString('$_root/exercises.json');
  final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  return list.map(PracticeExercise.fromJson).toList(growable: false);
}

final tipsProvider = FutureProvider<List<Tip>>((ref) => loadTips(rootBundle));

final quotesProvider = FutureProvider<List<Quote>>(
  (ref) => loadQuotes(rootBundle),
);

final exercisesProvider = FutureProvider<List<PracticeExercise>>(
  (ref) => loadExercises(rootBundle),
);

/// Trouve la fiche conseil la plus pertinente pour un discours donné :
/// 1. Lien explicite `related_speech_slugs`,
/// 2. Correspondance de compétence (`Skill`) avec les `focus_skills` du discours,
/// 3. Première fiche disponible en repli.
Tip? tipForSpeech(Speech speech, List<Tip> tips) {
  if (tips.isEmpty) return null;
  final direct = tips
      .where((tip) => tip.relatedSpeechSlugs.contains(speech.slug))
      .firstOrNull;
  if (direct != null) return direct;

  for (final skill in speech.skills) {
    final bySkill = tips.where((tip) => tip.skill == skill).firstOrNull;
    if (bySkill != null) return bySkill;
  }

  // Repli selon le niveau (débutant → souffle, sinon rythme/silences).
  final preferredSkill = speech.level == Level.beginner
      ? Skill.voice
      : Skill.rhythm;
  return tips.where((tip) => tip.skill == preferredSkill).firstOrNull ??
      tips.first;
}
