import '../../../core/domain/models.dart';
import '../../teleprompter/domain/eloquence_markup_parser.dart';

/// Grandes périodes du catalogue, calculées à partir de la date du discours.
enum Era { before1789, revolution, nineteenth, earlyTwentieth, after1945 }

/// Langues proposées par le sélecteur du catalogue.
enum SpeechLanguage { fr, en, all }

/// Vitesse de lecture conseillée par niveau, en mots par minute.
const levelWpm = {
  Level.beginner: 110,
  Level.intermediate: 125,
  Level.advanced: 140,
  Level.expert: 155,
};

Era? eraOfDate(String? date) {
  if (date == null || date.length < 4) return null;
  final year = int.tryParse(date.substring(0, 4));
  if (year == null) return null;
  if (year < 1789) return Era.before1789;
  if (year < 1800) return Era.revolution;
  if (year < 1900) return Era.nineteenth;
  if (year < 1946) return Era.earlyTwentieth;
  return Era.after1945;
}

class Orator {
  const Orator({
    required this.slug,
    required this.name,
    required this.born,
    required this.died,
    required this.country,
    required this.region,
    required this.role,
    required this.bio,
  });

  final String slug;
  final String name;
  final int born;
  final int? died;
  final String country;
  final String region;
  final String role;
  final String bio;

  String get lifespan => '$born – ${died ?? ''}'.trim();

  /// Initiales du prénom et du nom, sans les précisions entre parenthèses.
  String get initials {
    final words = name
        .replaceAll(RegExp(r'\(.*?\)'), '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty && word[0] == word[0].toUpperCase())
        .where((word) => word[0] != word[0].toLowerCase())
        .toList();
    if (words.isEmpty) return name.isEmpty ? '?' : name[0].toUpperCase();
    final first = words.first[0];
    return words.length == 1 ? first : first + words.last[0];
  }

  factory Orator.fromJson(Map<String, dynamic> json) => Orator(
    slug: json['slug'] as String,
    name: json['name'] as String,
    born: json['born'] as int,
    died: json['died'] as int?,
    country: json['country'] as String,
    region: json['region'] as String,
    role: json['role'] as String,
    bio: json['bio'] as String,
  );
}

class Speech {
  Speech({
    required this.slug,
    required this.language,
    required this.title,
    required this.author,
    required this.context,
    required this.level,
    required this.content,
    required this.license,
    this.titleFr,
    this.orator,
    this.date,
    this.place,
    this.themes = const [],
    this.licenseBasis,
    this.sourceLabel,
    this.fullTextUrl,
    this.excerpt = false,
    int? recommendedWpm,
  }) : wpm = recommendedWpm ?? levelWpm[level]!;

  final String slug;
  final String language;
  final String title;
  final String? titleFr;
  final String author;
  final String? orator;
  final String? date;
  final String? place;
  final String context;
  final Level level;
  final List<String> themes;
  final String content;
  final String license;
  final String? licenseBasis;
  final String? sourceLabel;
  final String? fullTextUrl;
  final bool excerpt;
  final int wpm;

  bool get isOriginalVersion => language != 'fr';
  Era? get era => eraOfDate(date);

  late final int words = EloquenceMarkupParser.countSpokenWords(content);
  late final int durationSeconds =
      EloquenceMarkupParser.estimateDurationSeconds(content, wpm: wpm);

  factory Speech.fromJson(Map<String, dynamic> json) => Speech(
    slug: json['slug'] as String,
    language: json['language'] as String,
    title: json['title'] as String,
    titleFr: json['title_fr'] as String?,
    author: json['author'] as String,
    orator: json['orator'] as String?,
    date: json['date'] as String?,
    place: json['place'] as String?,
    context: json['context'] as String,
    level: Level.values.byName(json['level'] as String),
    themes: ((json['themes'] as List?) ?? const []).cast<String>(),
    content: json['content'] as String,
    license: json['license'] as String,
    licenseBasis: json['license_basis'] as String?,
    sourceLabel: json['source_label'] as String?,
    fullTextUrl: json['full_text_url'] as String?,
    excerpt: json['excerpt'] as bool? ?? false,
    recommendedWpm: json['recommended_wpm'] as int?,
  );
}

/// Critères du catalogue. Un critère nul ne filtre rien.
class SpeechFilters {
  const SpeechFilters({
    this.language = SpeechLanguage.fr,
    this.theme,
    this.era,
    this.region,
    this.role,
  });

  final SpeechLanguage language;
  final String? theme;
  final Era? era;
  final String? region;
  final String? role;

  int get activeCount =>
      [theme, era, region, role].where((value) => value != null).length;

  SpeechFilters withLanguage(SpeechLanguage value) => SpeechFilters(
    language: value,
    theme: theme,
    era: era,
    region: region,
    role: role,
  );

  /// Remplace un critère ; passer la valeur déjà active le retire.
  SpeechFilters toggleTheme(String value) =>
      _copy(theme: () => theme == value ? null : value);
  SpeechFilters toggleEra(Era value) =>
      _copy(era: () => era == value ? null : value);
  SpeechFilters toggleRegion(String value) =>
      _copy(region: () => region == value ? null : value);
  SpeechFilters toggleRole(String value) =>
      _copy(role: () => role == value ? null : value);

  SpeechFilters cleared() => SpeechFilters(language: language);

  SpeechFilters _copy({
    String? Function()? theme,
    Era? Function()? era,
    String? Function()? region,
    String? Function()? role,
  }) => SpeechFilters(
    language: language,
    theme: theme == null ? this.theme : theme(),
    era: era == null ? this.era : era(),
    region: region == null ? this.region : region(),
    role: role == null ? this.role : role(),
  );
}

class Catalog {
  Catalog({required List<Speech> speeches, required List<Orator> orators})
    : speeches = List.unmodifiable(speeches),
      orators = List.unmodifiable(orators),
      _speechBySlug = {for (final speech in speeches) speech.slug: speech},
      _oratorBySlug = {for (final orator in orators) orator.slug: orator};

  static const themes = [
    'liberté',
    'justice',
    'paix',
    'égalité',
    'éducation',
    'indépendance',
    'courage',
    'démocratie',
    'droits des femmes',
    'abolition',
    'science et progrès',
    'humanité',
  ];
  static const regions = ['Europe', 'Afrique', 'Amériques', 'Asie'];
  static const roles = [
    "chef d'État",
    'parlementaire',
    'militant',
    'penseur ou scientifique',
    'chef militaire ou religieux',
  ];

  final List<Speech> speeches;
  final List<Orator> orators;
  final Map<String, Speech> _speechBySlug;
  final Map<String, Orator> _oratorBySlug;

  Speech? speech(String slug) => _speechBySlug[slug];
  Orator? orator(String? slug) => slug == null ? null : _oratorBySlug[slug];

  bool matches(Speech speech, SpeechFilters filters) {
    final language = filters.language;
    if (language != SpeechLanguage.all && speech.language != language.name) {
      return false;
    }
    if (filters.theme != null && !speech.themes.contains(filters.theme)) {
      return false;
    }
    if (filters.era != null && speech.era != filters.era) return false;
    if (filters.region == null && filters.role == null) return true;
    final speaker = orator(speech.orator);
    if (filters.region != null && speaker?.region != filters.region) {
      return false;
    }
    return filters.role == null || speaker?.role == filters.role;
  }

  List<Speech> filter(SpeechFilters filters) =>
      speeches.where((speech) => matches(speech, filters)).toList();

  List<Speech> speechesOf(String oratorSlug) =>
      speeches.where((speech) => speech.orator == oratorSlug).toList();

  /// Orateurs ayant au moins un discours dans [pool], dans l'ordre du catalogue.
  /// Orateurs ayant au moins un discours dans [pool]. Ceux qui traitent un
  /// des thèmes [preferred] passent devant, sans changer l'ordre du reste.
  List<Orator> oratorsIn(
    Iterable<Speech> pool, {
    List<String> preferred = const [],
  }) {
    final slugs = <String?>{};
    final favoured = <String?>{};
    for (final speech in pool) {
      slugs.add(speech.orator);
      if (speech.themes.any(preferred.contains)) favoured.add(speech.orator);
    }
    final found = orators.where((orator) => slugs.contains(orator.slug));
    return [
      ...found.where((orator) => favoured.contains(orator.slug)),
      ...found.where((orator) => !favoured.contains(orator.slug)),
    ];
  }
}

/// Discours mis en avant : le premier non lu sur un thème préféré, sinon le
/// premier non lu, sinon le premier de la liste.
Speech? featuredSpeech(
  List<Speech> speeches, {
  Set<String> read = const {},
  List<String> preferred = const [],
}) {
  if (speeches.isEmpty) return null;
  final unread = speeches.where((speech) => !read.contains(speech.slug));
  return unread
          .where((speech) => speech.themes.any(preferred.contains))
          .firstOrNull ??
      unread.firstOrNull ??
      speeches.first;
}
