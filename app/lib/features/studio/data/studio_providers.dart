import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/local_providers.dart';
import '../../../core/domain/models.dart';

/// Discours personnels enregistrés localement dans le Studio (triés par date de modification).
final userSpeechesProvider = FutureProvider<List<UserSpeech>>((ref) async {
  final list = await ref.watch(localStoreProvider).listSpeeches();
  list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  return list;
});

/// Nombre de répétitions terminées par discours personnel (`userSpeech.id -> count`).
final studioPracticeCountsProvider = FutureProvider<Map<String, int>>((
  ref,
) async {
  final sessions = await ref.watch(sessionsProvider.future);
  final counts = <String, int>{};
  for (final session in sessions) {
    if (session.kind == SessionKind.studio &&
        session.status == SessionStatus.completed &&
        session.sourceId.startsWith('user:')) {
      final id = session.sourceId.substring('user:'.length);
      counts[id] = (counts[id] ?? 0) + 1;
    }
  }
  return counts;
});

Future<void> saveUserSpeech(WidgetRef ref, UserSpeech speech) async {
  await ref.read(localStoreProvider).saveSpeech(speech);
  ref.invalidate(userSpeechesProvider);
}

Future<void> deleteUserSpeech(WidgetRef ref, String id) async {
  await ref.read(localStoreProvider).deleteSpeech(id);
  ref.invalidate(userSpeechesProvider);
}

Future<String> markUserSpeechPracticed(
  WidgetRef ref,
  UserSpeech speech,
  int seconds, {
  int? rating,
  String? sessionId,
}) async {
  final now = DateTime.now();
  final id =
      sessionId ?? 'studio-${speech.id}-${now.millisecondsSinceEpoch}';
  await ref
      .read(localStoreProvider)
      .saveSession(
        PracticeSession(
          id: id,
          kind: SessionKind.studio,
          sourceId: 'user:${speech.id}',
          status: SessionStatus.completed,
          startedAt: now.subtract(Duration(seconds: seconds)),
          completedAt: now,
          localDate: now.toIso8601String().substring(0, 10),
          activeSeconds: seconds,
          skills: const [Skill.voice, Skill.rhythm, Skill.presence],
          optionalRating: rating,
        ),
      );
  ref.invalidate(sessionsProvider);
  return id;
}
