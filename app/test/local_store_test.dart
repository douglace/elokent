import 'dart:io';

import 'package:elokent/core/data/local_store.dart';
import 'package:elokent/core/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('persistsAfterReopen', () async {
    final directory = await Directory.systemTemp.createTemp('elokent-store-');
    final path = '${directory.path}/test.db';
    final store = LocalStore(location: path);
    final reopened = LocalStore(location: path);
    addTearDown(() async {
      await store.close();
      await reopened.close();
      await directory.delete(recursive: true);
    });

    await store.open();
    expect(await store.loadPreferences(), isNull);
    await store.savePreferences(
      const Preferences(
        initialLevel: Level.intermediate,
        dailyMinutes: 15,
        goal: PracticeGoal.speech,
      ),
    );
    final now = DateTime.utc(2026, 12, 8);
    const sessionId = '50699360-509c-4bb7-8ba1-09e4a19da96a';
    for (final step in [1, 2]) {
      await store.saveSession(
        PracticeSession(
          id: sessionId,
          kind: SessionKind.lesson,
          sourceId: 'diction',
          startedAt: now,
          stepIndex: step,
        ),
      );
    }
    final speech = UserSpeech(
      id: 'f187a5c8-46e8-4c70-8e0a-21440563ef71',
      title: 'À voix haute',
      content: '[pause] Bonjour',
      updatedAt: now,
    );
    await store.saveSpeech(speech);
    await store.saveDraft(speech);
    await store.addFavorite('diction');
    await store.close();

    final preferences = (await reopened.loadPreferences())!;
    expect(preferences.initialLevel, Level.intermediate);
    expect(preferences.dailyMinutes, 15);
    expect(preferences.goal, PracticeGoal.speech);
    final session = (await reopened.listSessions()).single;
    expect(session.id, sessionId);
    expect(session.stepIndex, 2);
    expect((await reopened.listSpeeches()).single.content, speech.content);
    expect((await reopened.listDrafts()).single.title, speech.title);
    expect(await reopened.listFavorites(), ['diction']);

    await reopened.deleteSession(sessionId);
    await reopened.deleteSpeech(speech.id);
    await reopened.deleteDraft(speech.id);
    await reopened.removeFavorite('diction');
    expect(await reopened.listSessions(), isEmpty);
    expect(await reopened.listSpeeches(), isEmpty);
    expect(await reopened.listDrafts(), isEmpty);
    expect(await reopened.listFavorites(), isEmpty);
    await expectLater(
      reopened.savePreferences(const Preferences(dailyMinutes: 7)),
      throwsArgumentError,
    );
  });
}
