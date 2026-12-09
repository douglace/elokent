import 'package:elokent/app.dart';
import 'package:elokent/core/data/local_providers.dart';
import 'package:elokent/core/domain/models.dart';
import 'package:elokent/core/widgets/elokent_bottom_nav.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'ElokentApp renders 5 V2 navigation tabs and opens teleprompter',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            preferencesProvider.overrideWith((_) async => const Preferences()),
          ],
          child: const ElokentApp(),
        ),
      );
      expect(find.text('Parle. Ose. Progresse.'), findsOneWidget);
      expect(find.text("Aujourd'hui"), findsNothing);
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text("Aujourd'hui"), findsNothing);
      await tester.pumpAndSettle();

      expect(find.text('elokent'), findsOneWidget);
      expect(find.text('Parle. Ose. Progresse.'), findsOneWidget);
      expect(find.text("Aujourd'hui"), findsOneWidget);
      expect(find.text('Académie'), findsOneWidget);
      expect(find.text('Studio'), findsOneWidget);
      expect(find.text('Entraînement'), findsOneWidget);
      expect(find.text('Progression'), findsOneWidget);

      await tester.tap(find.text('Commencer ma séance'));
      await tester.pumpAndSettle();

      expect(find.text('Oser poser sa voix'), findsOneWidget);
      expect(find.text('Lecture'), findsOneWidget);
    },
  );

  testWidgets(
    'Bottom navigation keeps all 5 French labels single-line and inside bounds on narrow mobile screens',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      tester.view.viewPadding = const FakeViewPadding(top: 47, bottom: 34);
      tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            preferencesProvider.overrideWith((_) async => const Preferences()),
          ],
          child: const ElokentApp(),
        ),
      );
      await tester.pumpAndSettle();

      final navRect = tester.getRect(find.byType(ElokentBottomNavBar));
      expect(navRect.left, 0);
      expect(navRect.right, 375);

      const labels = [
        "Aujourd'hui",
        'Académie',
        'Studio',
        'Entraînement',
        'Progression',
      ];
      final bottoms = <double>[];
      for (final label in labels) {
        final labelRect = tester.getRect(find.text(label));
        expect(labelRect.left, greaterThanOrEqualTo(navRect.left));
        expect(labelRect.right, lessThanOrEqualTo(navRect.right));
        expect(labelRect.height, lessThanOrEqualTo(16));
        expect(labelRect.bottom, lessThanOrEqualTo(navRect.bottom - 24));
        bottoms.add(labelRect.bottom);
      }
      // Every label sits on the same baseline within 1 px.
      expect(
        bottoms.reduce((a, b) => a > b ? a : b) -
            bottoms.reduce((a, b) => a < b ? a : b),
        lessThanOrEqualTo(1.0),
      );

      // Switching tabs works cleanly.
      await tester.tap(find.text('Entraînement'));
      await tester.pumpAndSettle();
      expect(find.text('Virelangues & Diction'), findsOneWidget);
    },
  );
}
