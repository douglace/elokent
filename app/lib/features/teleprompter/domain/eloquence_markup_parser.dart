/// Types de segments issus du balisage d'éloquence défini dans `docs/CONTENT_FORMAT.md`.
enum EloquenceTokenType {
  text,
  emphasis,
  pause,
  silence,
  breath,
}

/// Un élément inline à afficher dans un paragraphe du téléprompteur.
final class EloquenceToken {
  const EloquenceToken({
    required this.type,
    this.text = '',
  });

  final EloquenceTokenType type;
  final String text;
}

/// Un bloc de discours (soit une indication de ton, soit un paragraphe parlé).
sealed class EloquenceBlock {
  const EloquenceBlock();
}

final class ToneNoteBlock extends EloquenceBlock {
  const ToneNoteBlock(this.note);

  final String note;
}

final class ParagraphBlock extends EloquenceBlock {
  const ParagraphBlock(this.tokens);

  final List<EloquenceToken> tokens;
}

/// Parseur pur du mini-langage d'éloquence d'Elokent :
/// - `> [Ton : ...]` → indication d'intention
/// - `[pause]` → pause courte (~1 s)
/// - `[silence]` → silence appuyé (~2 s)
/// - `[respire]` → repère de respiration
/// - `**mot**` → emphase vocale
abstract final class EloquenceMarkupParser {
  static final RegExp _toneLineRegex = RegExp(r'^>\s*\[Ton\s*:\s*(.+?)\]\s*$');
  static final RegExp _inlineRegex = RegExp(
    r'(\[pause\]|\[silence\]|\[respire\]|\*\*[^*]+\*\*)',
  );
  static final RegExp _wordRegex = RegExp(
    r"[A-Za-zÀ-ÖØ-öø-ÿ0-9]+(?:['’][A-Za-zÀ-ÖØ-öø-ÿ0-9]+)?",
  );

  static List<EloquenceBlock> parse(String rawContent) {
    final blocks = <EloquenceBlock>[];
    final currentParagraphLines = <String>[];

    void flushParagraph() {
      if (currentParagraphLines.isEmpty) return;
      final joined = currentParagraphLines.join('\n').trim();
      currentParagraphLines.clear();
      if (joined.isEmpty) return;
      blocks.add(ParagraphBlock(_parseInline(joined)));
    }

    for (final rawLine in rawContent.split('\n')) {
      final trimmed = rawLine.trim();
      if (trimmed.isEmpty) {
        flushParagraph();
        continue;
      }
      final toneMatch = _toneLineRegex.firstMatch(trimmed);
      if (toneMatch != null) {
        flushParagraph();
        blocks.add(ToneNoteBlock(toneMatch.group(1)!.trim()));
        continue;
      }
      currentParagraphLines.add(trimmed);
    }
    flushParagraph();

    return blocks;
  }

  static List<EloquenceToken> _parseInline(String paragraph) {
    final tokens = <EloquenceToken>[];
    var cursor = 0;

    for (final match in _inlineRegex.allMatches(paragraph)) {
      if (match.start > cursor) {
        tokens.add(
          EloquenceToken(
            type: EloquenceTokenType.text,
            text: paragraph.substring(cursor, match.start),
          ),
        );
      }

      final tokenText = match.group(0)!;
      if (tokenText == '[pause]') {
        tokens.add(const EloquenceToken(type: EloquenceTokenType.pause));
      } else if (tokenText == '[silence]') {
        tokens.add(const EloquenceToken(type: EloquenceTokenType.silence));
      } else if (tokenText == '[respire]') {
        tokens.add(const EloquenceToken(type: EloquenceTokenType.breath));
      } else if (tokenText.startsWith('**') && tokenText.endsWith('**')) {
        tokens.add(
          EloquenceToken(
            type: EloquenceTokenType.emphasis,
            text: tokenText.substring(2, tokenText.length - 2),
          ),
        );
      }
      cursor = match.end;
    }

    if (cursor < paragraph.length) {
      tokens.add(
        EloquenceToken(
          type: EloquenceTokenType.text,
          text: paragraph.substring(cursor),
        ),
      );
    }

    return tokens;
  }

  /// Compte les mots réellement prononcés (hors balises et notes de ton).
  static int countSpokenWords(String rawContent) {
    var count = 0;
    for (final block in parse(rawContent)) {
      if (block is! ParagraphBlock) continue;
      for (final token in block.tokens) {
        if (token.type == EloquenceTokenType.text ||
            token.type == EloquenceTokenType.emphasis) {
          count += _wordRegex.allMatches(token.text).length;
        }
      }
    }
    return count;
  }

  /// Estime la durée de lecture en secondes selon le débit (MPM) et les pauses.
  static int estimateDurationSeconds(String rawContent, {int wpm = 135}) {
    final safeWpm = wpm.clamp(60, 260);
    final words = countSpokenWords(rawContent);
    var extraSeconds = 0.0;

    for (final block in parse(rawContent)) {
      if (block is! ParagraphBlock) continue;
      for (final token in block.tokens) {
        switch (token.type) {
          case EloquenceTokenType.pause:
            extraSeconds += 1.0;
          case EloquenceTokenType.silence:
            extraSeconds += 2.0;
          case EloquenceTokenType.breath:
            extraSeconds += 0.8;
          case EloquenceTokenType.text:
          case EloquenceTokenType.emphasis:
            break;
        }
      }
    }

    final speechSeconds = (words / safeWpm) * 60.0;
    return (speechSeconds + extraSeconds).round();
  }
}
