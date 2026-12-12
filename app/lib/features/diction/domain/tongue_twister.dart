import '../../../core/domain/models.dart';

/// Vitesse de la lecture guidée, en syllabes par seconde.
enum GuidedSpeed {
  slow(2),
  normal(3.4),
  fast(5);

  const GuidedSpeed(this.syllablesPerSecond);

  final double syllablesPerSecond;

  Duration get step =>
      Duration(milliseconds: (1000 / syllablesPerSecond).round());
}

class TongueTwister {
  TongueTwister({
    required this.slug,
    required this.level,
    required this.text,
    required this.segments,
    required this.focus,
    required this.tip,
  });

  final String slug;
  final Level level;
  final String text;

  /// Syllabes ou groupes, dans l'ordre de lecture.
  final List<String> segments;
  final String focus;
  final String tip;

  /// Les segments regroupés par mot, d'après les espaces de [text] : chaque
  /// mot est la liste des indices de ses segments.
  late final List<List<int>> words = _groupByWord();

  List<List<int>> _groupByWord() {
    // Pour chaque caractère hors espace de la phrase : un espace le précède-t-il ?
    final startsWord = <bool>[];
    var afterSpace = true;
    for (final char in text.split('')) {
      if (char == ' ') {
        afterSpace = true;
      } else {
        startsWord.add(afterSpace);
        afterSpace = false;
      }
    }
    final words = <List<int>>[];
    var position = 0;
    for (var index = 0; index < segments.length; index++) {
      final opensWord =
          position >= startsWord.length ||
          startsWord[position] ||
          words.isEmpty;
      if (opensWord) {
        words.add([index]);
      } else {
        words.last.add(index);
      }
      position += segments[index].replaceAll(' ', '').length;
    }
    return words;
  }

  factory TongueTwister.fromJson(Map<String, dynamic> json) => TongueTwister(
    slug: json['slug'] as String,
    level: Level.values.byName(json['level'] as String),
    text: json['text'] as String,
    segments: (json['segments'] as List).cast<String>(),
    focus: json['focus'] as String,
    tip: json['tip'] as String,
  );
}
