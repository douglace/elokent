import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/local_providers.dart';
import '../../../core/domain/models.dart';
import '../domain/tongue_twister.dart';

Future<List<TongueTwister>> loadTongueTwisters(AssetBundle bundle) async {
  final raw = await bundle.loadString('assets/content/fr/tongue_twisters.json');
  return (jsonDecode(raw) as List)
      .cast<Map<String, dynamic>>()
      .map(TongueTwister.fromJson)
      .toList();
}

final tongueTwistersProvider = FutureProvider<List<TongueTwister>>(
  (ref) => loadTongueTwisters(rootBundle),
);

/// Niveau affiché dans Diction ; nul tant que rien n'est choisi.
final dictionLevelProvider = StateProvider<Level?>((ref) => null);

final guidedSpeedProvider = StateProvider<GuidedSpeed>(
  (ref) => GuidedSpeed.normal,
);

/// Phrases dont la lecture guidée a été menée jusqu'au bout.
final workedSlugsProvider = FutureProvider<Set<String>>((ref) async {
  final sessions = await ref.watch(sessionsProvider.future);
  return {
    for (final session in sessions)
      if (session.kind == SessionKind.exercise &&
          session.status == SessionStatus.completed &&
          !session.sourceId.contains(':'))
        session.sourceId,
  };
});

Future<void> markTwisterWorked(WidgetRef ref, TongueTwister twister) async {
  final now = DateTime.now();
  await ref
      .read(localStoreProvider)
      .saveSession(
        PracticeSession(
          id: 'twister-${twister.slug}',
          kind: SessionKind.exercise,
          sourceId: twister.slug,
          status: SessionStatus.completed,
          startedAt: now,
          completedAt: now,
          localDate: now.toIso8601String().substring(0, 10),
          activeSeconds: 20,
          skills: const [Skill.diction],
        ),
      );
  ref.invalidate(sessionsProvider);
}
