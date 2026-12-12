import 'package:elokent/app.dart';
import 'package:elokent/core/domain/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'memory_store.dart';

/// Lance l'app sur un écran de téléphone, onboarding déjà passé.
Future<MemoryStore> launchApp(
  WidgetTester tester, {
  List<Override> extraOverrides = const [],
  Set<String> favorites = const {},
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final store = MemoryStore(preferences: const Preferences())
    ..favorites.addAll(favorites);
  final overrides = (await tester.runAsync(() => testOverrides(store)))!;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [...overrides, ...extraOverrides],
      child: const ElokentApp(),
    ),
  );
  await tester.pumpAndSettle();
  return store;
}

/// Amène l'élément au milieu de l'écran (hors de la barre flottante), puis
/// le touche.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  // Une liste ne construit que ce qui est proche de l'écran.
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(find.bySemanticsLabel(label).last);
  await tester.pumpAndSettle();
}
