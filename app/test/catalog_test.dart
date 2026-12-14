import 'package:elokent/core/domain/models.dart';
import 'package:elokent/features/speeches/data/catalog_providers.dart';
import 'package:elokent/features/speeches/domain/catalog.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_store.dart';

Speech speech(
  String slug, {
  String language = 'fr',
  String category = 'classique',
  String? orator,
  String? date,
  List<String> themes = const [],
}) => Speech(
  slug: slug,
  language: language,
  title: slug,
  author: slug,
  context: '',
  level: Level.beginner,
  category: category,
  content: 'Un deux trois.',
  license: 'Public Domain',
  orator: orator,
  date: date,
  themes: themes,
);

void main() {
  test('eraOfDate lit les dates complètes et partielles', () {
    expect(eraOfDate('1588-08-09'), Era.before1789);
    expect(eraOfDate('1791-09'), Era.revolution);
    expect(eraOfDate('1879'), Era.nineteenth);
    expect(eraOfDate('1945-12-31'), Era.earlyTwentieth);
    expect(eraOfDate('1946-01-01'), Era.after1945);
    expect(eraOfDate(null), isNull);
    expect(eraOfDate('n.d.'), isNull);
  });

  test('initiales : prénom et nom, parenthèses et particules ignorées', () {
    Orator named(String name) => Orator(
      slug: 's',
      name: name,
      born: 1,
      died: 2,
      country: '',
      region: 'Europe',
      role: 'militant',
      bio: '',
    );
    expect(named('Olympe de Gouges').initials, 'OG');
    expect(named("Élisabeth Ire d'Angleterre").initials, 'ÉI');
    expect(named('Hinmatóowyalahtq̓it (Chef Joseph)').initials, 'H');
  });

  group('filtres', () {
    final catalog = Catalog(
      orators: const [
        Orator(
          slug: 'hugo',
          name: 'Victor Hugo',
          born: 1802,
          died: 1885,
          country: 'France',
          region: 'Europe',
          role: 'parlementaire',
          bio: '',
        ),
        Orator(
          slug: 'truth',
          name: 'Sojourner Truth',
          born: 1797,
          died: 1883,
          country: 'États-Unis',
          region: 'Amériques',
          role: 'militant',
          bio: '',
        ),
      ],
      speeches: [
        speech(
          'misere',
          orator: 'hugo',
          date: '1849-07-09',
          themes: ['justice', 'humanité'],
        ),
        speech(
          'woman',
          language: 'en',
          orator: 'truth',
          date: '1851-05-29',
          themes: ['égalité'],
        ),
        speech('elokent', category: 'ia'),
      ],
    );
    List<String> slugs(SpeechFilters f) =>
        catalog.filter(f).map((s) => s.slug).toList();

    test('la langue par défaut est le français', () {
      expect(slugs(const SpeechFilters()), ['misere', 'elokent']);
      expect(slugs(const SpeechFilters(language: SpeechLanguage.en)), [
        'woman',
      ]);
      expect(
        slugs(const SpeechFilters(language: SpeechLanguage.all)).length,
        3,
      );
    });

    test('les critères se combinent', () {
      const all = SpeechFilters(language: SpeechLanguage.all);
      expect(slugs(all.toggleCategory('ia')), ['elokent']);
      expect(slugs(all.toggleTheme('justice')), ['misere']);
      expect(slugs(all.toggleEra(Era.nineteenth)), ['misere', 'woman']);
      expect(slugs(all.toggleRegion('Amériques')), ['woman']);
      expect(slugs(all.toggleRole('militant').toggleRegion('Europe')), isEmpty);
    });

    test('un texte sans orateur sort dès qu’un critère d’orateur est posé', () {
      expect(slugs(const SpeechFilters().toggleRegion('Europe')), ['misere']);
    });

    test('basculer deux fois retire le critère, effacer garde la langue', () {
      final f = const SpeechFilters(
        language: SpeechLanguage.en,
      ).toggleTheme('paix');
      expect(f.activeCount, 1);
      expect(f.toggleTheme('paix').activeCount, 0);
      expect(f.toggleTheme('justice').theme, 'justice');
      expect(f.cleared().language, SpeechLanguage.en);
      expect(f.cleared().activeCount, 0);
    });

    test('oratorsIn ne garde que les orateurs du lot', () {
      expect(
        catalog
            .oratorsIn(catalog.filter(const SpeechFilters()))
            .map((o) => o.slug),
        ['hugo'],
      );
    });
  });

  test('le contenu embarqué se charge et reste cohérent', () async {
    final catalog = await loadCatalog(DiskBundle());
    expect(catalog.speeches.length, greaterThanOrEqualTo(60));
    expect(
      catalog.speeches.map((s) => s.slug).toSet().length,
      catalog.speeches.length,
    );
    for (final item in catalog.speeches) {
      if (item.orator != null) {
        expect(catalog.orator(item.orator), isNotNull, reason: item.slug);
      }
      expect(Catalog.categories, contains(item.category), reason: item.slug);
      expect(Catalog.themes, containsAll(item.themes), reason: item.slug);
      expect(item.words, greaterThan(20), reason: item.slug);
    }
    final aiSpeeches = catalog.speeches.where((s) => s.isAi).toList();
    expect(aiSpeeches.length, 24);
    final audio = catalog.speeches.where((s) => s.hasAudio);
    expect(audio.length, 30);
    expect(audio.where((s) => s.isAi).length, 10);
    expect(audio.where((s) => s.orator != null).length, 10);
    expect(audio.where((s) => s.category == 'manga').length, 10);
    expect(aiSpeeches.every((s) => !s.excerpt), isTrue);
    expect(aiSpeeches.every((s) => s.words >= 250), isTrue);
    for (final orator in catalog.orators) {
      expect(Catalog.regions, contains(orator.region));
      expect(Catalog.roles, contains(orator.role));
    }
  });
}
