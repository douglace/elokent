import 'dart:io';
import 'dart:typed_data';

import 'package:elokent/core/data/local_store.dart';
import 'package:elokent/core/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  test('persistsAfterReopen', () async {
    if (Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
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
        dictionVoice: true,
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
    for (var n = 1; n <= 4; n++) {
      await store.addTake('the-toux', Uint8List.fromList([n]));
      if (n == 2) await store.chooseBest((await store.listTakes()).first);
    }
    await store.close();

    final kept = await reopened.listTakes();
    expect(kept.length, 3);
    expect(await reopened.readTake(kept.singleWhere((t) => t.first).id), [1]);
    expect(await reopened.readTake(kept.singleWhere((t) => t.best).id), [2]);
    expect(await reopened.readTake(kept.singleWhere((t) => t.latest).id), [4]);
    await reopened.chooseBest(kept.first);
    expect((await reopened.listTakes()).length, 2);
    await reopened.deleteTake(kept.first.id);
    expect((await reopened.listTakes()).single.first, isTrue);
    final large = Uint8List(1024 * 1024)..last = 32;
    await reopened.addTake('autre', large);
    final other = (await reopened.listTakes()).first;
    expect(other.first && other.latest, isTrue);
    expect((await reopened.readTake(other.id)).last, 32);
    final preferences = (await reopened.loadPreferences())!;
    expect(preferences.initialLevel, Level.intermediate);
    expect(preferences.dailyMinutes, 15);
    expect(preferences.dictionVoice, isTrue);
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
    await reopened.clearUserData();
    expect(await reopened.listTakes(), isEmpty);
    await expectLater(
      reopened.savePreferences(const Preferences(dailyMinutes: 7)),
      throwsArgumentError,
    );
  });
}
