import 'package:elokent/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('ElokentApp renders 5 navigation tabs and opens teleprompter',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: ElokentApp()));
    await tester.pumpAndSettle();

    expect(find.text('Elokent'), findsOneWidget);
    expect(find.text('Accueil'), findsOneWidget);
    expect(find.text('Discours'), findsOneWidget);
    expect(find.text("S'entraîner"), findsOneWidget);
    expect(find.text('Culture'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);

    await tester.tap(find.text('Tester le téléprompteur'));
    await tester.pumpAndSettle();

    expect(find.text('Oser poser sa voix'), findsOneWidget);
    expect(find.text('Lecture'), findsOneWidget);
  });
}
