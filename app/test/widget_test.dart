import 'package:elokent/core/domain/models.dart';
import 'package:elokent/core/widgets/elokent_floating_nav.dart';
import 'package:elokent/features/speeches/presentation/speech_widgets.dart';
import 'package:elokent/features/teleprompter/presentation/teleprompter_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/app_harness.dart';

void main() {
  testWidgets('trois onglets, catalogue en français par défaut', (
    tester,
  ) async {
    await launchApp(tester);

    expect(find.byType(ElokentFloatingNav), findsOneWidget);
    expect(find.bySemanticsLabel('Discours'), findsWidgets);
    expect(find.bySemanticsLabel('Diction'), findsOneWidget);
    expect(find.bySemanticsLabel('Orateurs'), findsOneWidget);
    expect(find.bySemanticsLabel('Moi'), findsOneWidget);
    expect(find.text('Grands orateurs'), findsOneWidget);
    expect(find.text('À LIRE MAINTENANT'), findsOneWidget);
    expect(find.text('73 discours'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Diction'));
    await tester.pumpAndSettle();
    expect(find.text('DICTION'), findsOneWidget);
  });

  testWidgets('langue et filtres réduisent la liste', (tester) async {
    await launchApp(tester);

    await tapVisible(tester, find.text('Tout'));
    expect(find.text('100 discours'), findsOneWidget);

    await tapVisible(tester, find.text('Filtres'));
    await tapVisible(tester, find.text('Abolition'));
    final button = find.textContaining('Voir ');
    final shown = tester.widget<Text>(button).data!;
    expect(shown, isNot('Voir 100 discours'));
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(find.text(shown.replaceFirst('Voir ', '')), findsOneWidget);
    expect(find.text('Filtres · 1'), findsOneWidget);
    await tapVisible(tester, find.text('Tout effacer'));
    expect(find.text('100 discours'), findsOneWidget);
  });

  testWidgets('le raccourci Discours IA filtre la catégorie IA', (
    tester,
  ) async {
    await launchApp(tester);

    await tapVisible(tester, find.text('Discours IA'));
    expect(find.text('24 discours'), findsOneWidget);
    expect(find.text('Grands orateurs'), findsNothing);
    expect(find.text('Filtres · 1'), findsOneWidget);

    await tapVisible(tester, find.text('Discours IA'));
    expect(find.text('73 discours'), findsOneWidget);
  });

  testWidgets('du catalogue au prompteur, puis discours marqué lu', (
    tester,
  ) async {
    final store = await launchApp(tester);

    await tester.tap(find.bySemanticsLabel('Lire maintenant').first);
    await tester.pumpAndSettle();
    expect(find.text('Oser poser sa voix'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Licence : CC BY-SA 4.0'),
      300,
      scrollable: find.byType(Scrollable).last,
    );

    await tester.tap(find.text('Lire'));
    await tester.pumpAndSettle();
    final teleprompter = tester.widget<TeleprompterScreen>(
      find.byType(TeleprompterScreen),
    );
    expect(teleprompter.initialWpm, 110);

    teleprompter.onFinished!(42);
    await tester.pumpAndSettle();
    expect(store.sessions.values.single.sourceId, 'oser-poser-sa-voix');
    expect(store.sessions.values.single.status, SessionStatus.completed);
  });

  testWidgets('page Orateurs : recherche, puis fiche et ses discours', (
    tester,
  ) async {
    await launchApp(tester);

    await tapVisible(tester, find.text('Tout voir'));
    expect(find.text('51 orateurs'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'hugo');
    await tester.pumpAndSettle();
    expect(find.text('1 orateur'), findsOneWidget);

    await tester.tap(find.text('Victor Hugo'));
    await tester.pumpAndSettle();
    expect(find.text('Ses discours'), findsOneWidget);
    expect(find.byType(SpeechCard), findsWidgets);
  });

  testWidgets('favori enregistré depuis une carte', (tester) async {
    final store = await launchApp(tester);

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -700));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Ajouter aux favoris').first);
    await tester.pumpAndSettle();
    expect(store.favorites, hasLength(1));
    expect(find.byTooltip('Retirer des favoris'), findsOneWidget);
  });

  testWidgets('recherche globale depuis l’en-tête trouve discours et orateurs', (
    tester,
  ) async {
    await launchApp(tester);

    await tester.tap(find.byTooltip('Rechercher'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'jaures');
    await tester.pumpAndSettle();

    expect(find.text('Jean Jaurès'), findsWidgets);
    expect(find.text('Contre la peine de mort'), findsOneWidget);
  });
}
