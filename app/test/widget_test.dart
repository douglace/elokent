import 'package:elokent/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ElokentApp renders 5 V2 navigation tabs and opens teleprompter',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: ElokentApp()));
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
  });
}
