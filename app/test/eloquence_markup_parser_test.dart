import 'package:elokent/features/teleprompter/domain/eloquence_markup_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EloquenceMarkupParser', () {
    const sample = '''
> [Ton : calme et posé]

[respire] Avant même le premier mot, [pause] il y a le **silence**. [silence]
''';

    test('parses tone notes, markers, and emphasis tokens', () {
      final blocks = EloquenceMarkupParser.parse(sample);

      expect(blocks, hasLength(2));
      expect(blocks.first, isA<ToneNoteBlock>());
      expect((blocks.first as ToneNoteBlock).note, 'calme et posé');

      final paragraph = blocks.last as ParagraphBlock;
      final types = paragraph.tokens.map((t) => t.type).toList();
      expect(
        types,
        containsAllInOrder([
          EloquenceTokenType.breath,
          EloquenceTokenType.text,
          EloquenceTokenType.pause,
          EloquenceTokenType.text,
          EloquenceTokenType.emphasis,
          EloquenceTokenType.text,
          EloquenceTokenType.silence,
        ]),
      );

      final emphasis = paragraph.tokens.firstWhere(
        (t) => t.type == EloquenceTokenType.emphasis,
      );
      expect(emphasis.text, 'silence');
    });

    test('counts spoken words excluding tags and tone notes', () {
      // Mots parlés : Avant, même, le, premier, mot, il, y, a, le, silence => 10 mots
      expect(EloquenceMarkupParser.countSpokenWords(sample), 10);
    });

    test('estimates reading duration with wpm and pauses', () {
      // 10 mots à 120 MPM = 5 s + breath (0.8) + pause (1.0) + silence (2.0) = 8.8 => 9 s
      expect(
        EloquenceMarkupParser.estimateDurationSeconds(sample, wpm: 120),
        9,
      );
    });
  });
}
