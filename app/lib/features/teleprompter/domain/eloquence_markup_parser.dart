/// Niveaux d'accompagnement pédagogique au téléprompteur.
enum PromptAidLevel {
  /// Tous les repères : ton actif, souffle, pauses, silences et emphase.
  guided,

  /// Autonomie progressive : ton actif et mots mis en valeur uniquement.
  minimal,

  /// Conditions réelles de scène : texte nu sans aucun repère.
  stage,

  /// Mémorisation progressive : garde les débuts de phrases et les mots forts.
  keywords,
}

/// Types de segments issus du balisage d'éloquence défini dans `docs/CONTENT_FORMAT.md`.
enum EloquenceTokenType {
  text,
  emphasis,
  pause,
  silence,
  breath,
}

/// Position normalisée (0..1) d'un marqueur de rythme à l'intérieur d'un paragraphe.
final class EloquenceCuePoint {
  const EloquenceCuePoint({
    required this.type,
    required this.fraction,
  });

  final EloquenceTokenType type;
  final double fraction;

  /// Facteur de vitesse minimal pendant la respiration sur ce marqueur.
  double get slowdownFactor => switch (type) {
        EloquenceTokenType.silence => 0.10,
        EloquenceTokenType.pause => 0.22,
        EloquenceTokenType.breath => 0.35,
        EloquenceTokenType.text || EloquenceTokenType.emphasis => 1.0,
      };

  /// Durée effective (en secondes) de la respiration / pause rythmique.
  double get dwellSeconds => switch (type) {
        EloquenceTokenType.silence => 1.8,
        EloquenceTokenType.pause => 0.95,
        EloquenceTokenType.breath => 0.65,
        EloquenceTokenType.text || EloquenceTokenType.emphasis => 0.0,
      };
}

/// Métadonnées rythmiques et tonales d'un bloc du discours.
final class EloquenceBlockPlan {
  const EloquenceBlockPlan({
    required this.blockIndex,
    required this.block,
    required this.activeTone,
    required this.spokenWords,
    required this.pauseSeconds,
    required this.cues,
  });

  final int blockIndex;
  final EloquenceBlock block;
  final String? activeTone;
  final int spokenWords;
  final double pauseSeconds;
  final List<EloquenceCuePoint> cues;

  bool get isParagraph => block is ParagraphBlock;

  double estimatedSeconds(int wpm) {
    final safeWpm = wpm.clamp(60, 260);
    if (!isParagraph) return 0;
    return (spokenWords / safeWpm) * 60.0 + pauseSeconds;
  }

  /// Facteur de vitesse instantané (<= 1.0) à une position normalisée [fraction]
  /// (0..1) dans le paragraphe, créant un ralentissement doux sur les silences.
  double speedMultiplierAt(double fraction) {
    if (cues.isEmpty) return 1.0;
    var factor = 1.0;
    const halfWindow = 0.085;
    for (final cue in cues) {
      final distance = (fraction - cue.fraction).abs();
      if (distance < halfWindow) {
        // Courbe cosinus/quadratique douce centrée sur le marqueur.
        final proximity = 1.0 - (distance / halfWindow);
        final smooth = proximity * proximity * (3.0 - 2.0 * proximity);
        final candidate = 1.0 - (1.0 - cue.slowdownFactor) * smooth;
        if (candidate < factor) factor = candidate;
      }
    }
    return factor;
  }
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

  /// Compte les repères de pause et de silence (`[pause]` + `[silence]`).
  static int countPauseCues(String rawContent) {
    var count = 0;
    for (final block in parse(rawContent)) {
      if (block is! ParagraphBlock) continue;
      for (final token in block.tokens) {
        if (token.type == EloquenceTokenType.pause ||
            token.type == EloquenceTokenType.silence) {
          count++;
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

  /// Construit le plan rythmique et tonal de chaque bloc pour piloter
  /// le ton actif (sticky) et le ralentissement dynamique sur les silences.
  static List<EloquenceBlockPlan> buildPlan(List<EloquenceBlock> blocks) {
    final plans = <EloquenceBlockPlan>[];
    String? currentTone;

    for (var i = 0; i < blocks.length; i++) {
      final block = blocks[i];
      if (block is ToneNoteBlock) {
        currentTone = block.note;
        plans.add(
          EloquenceBlockPlan(
            blockIndex: i,
            block: block,
            activeTone: currentTone,
            spokenWords: 0,
            pauseSeconds: 0,
            cues: const [],
          ),
        );
        continue;
      }

      final paragraph = block as ParagraphBlock;
      var words = 0;
      var extraSeconds = 0.0;
      var totalChars = 0;
      for (final token in paragraph.tokens) {
        if (token.type == EloquenceTokenType.text ||
            token.type == EloquenceTokenType.emphasis) {
          totalChars += token.text.length;
        } else {
          totalChars += 6;
        }
      }
      final safeTotal = totalChars == 0 ? 1 : totalChars;
      var seenChars = 0;
      final cues = <EloquenceCuePoint>[];

      for (final token in paragraph.tokens) {
        switch (token.type) {
          case EloquenceTokenType.text:
          case EloquenceTokenType.emphasis:
            words += _wordRegex.allMatches(token.text).length;
            seenChars += token.text.length;
          case EloquenceTokenType.pause:
            extraSeconds += 1.0;
            cues.add(
              EloquenceCuePoint(
                type: EloquenceTokenType.pause,
                fraction: (seenChars / safeTotal).clamp(0.0, 1.0),
              ),
            );
            seenChars += 6;
          case EloquenceTokenType.silence:
            extraSeconds += 2.0;
            cues.add(
              EloquenceCuePoint(
                type: EloquenceTokenType.silence,
                fraction: (seenChars / safeTotal).clamp(0.0, 1.0),
              ),
            );
            seenChars += 6;
          case EloquenceTokenType.breath:
            extraSeconds += 0.8;
            cues.add(
              EloquenceCuePoint(
                type: EloquenceTokenType.breath,
                fraction: (seenChars / safeTotal).clamp(0.0, 1.0),
              ),
            );
            seenChars += 6;
        }
      }

      plans.add(
        EloquenceBlockPlan(
          blockIndex: i,
          block: paragraph,
          activeTone: currentTone,
          spokenWords: words,
          pauseSeconds: extraSeconds,
          cues: cues,
        ),
      );
    }

    return plans;
  }
}
