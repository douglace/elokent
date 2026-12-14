/// Assistant 100 % local et déterministe qui suggère des repères d'éloquence
/// (`[respire]`, `[pause]`, `[silence]`) sur un texte brut, sans dénaturer
/// les mots ni dupliquer les balises déjà présentes.
String autoAnnotateSpeech(String raw) {
  final normalized = raw.replaceAll('\r\n', '\n').trim();
  if (normalized.isEmpty) return raw;

  final paragraphs = normalized.split(RegExp(r'\n\s*\n'));
  final out = <String>[];

  // Repère le dernier paragraphe parlé (hors note de ton) pour y poser la chute.
  var lastSpokenIndex = -1;
  for (var i = 0; i < paragraphs.length; i++) {
    final trimmed = paragraphs[i].trim();
    if (trimmed.isNotEmpty && !trimmed.startsWith('> [Ton')) {
      lastSpokenIndex = i;
    }
  }

  for (var i = 0; i < paragraphs.length; i++) {
    var block = paragraphs[i].trim();
    if (block.isEmpty) continue;
    if (block.startsWith('> [Ton')) {
      out.add(block);
      continue;
    }

    // 1. Pauses sur la ponctuation forte interne (; et —) si aucune balise juste après.
    block = block.replaceAllMapped(
      RegExp(r'([;—])(?!\s*\[(?:pause|silence|respire)\])(\s+)'),
      (m) => '${m.group(1)} [pause] ',
    );

    // 2. Silence après une question rhétorique en fin de phrase.
    block = block.replaceAllMapped(
      RegExp(r'(\?)(?!\s*\[(?:pause|silence|respire)\])(?=\s|$)'),
      (m) => '? [silence]',
    );

    // 3. Pause douce sur les phrases très longues (> 18 mots sans marqueur).
    final words = block.split(RegExp(r'\s+'));
    if (words.length >= 16 && !block.contains('[pause]') && !block.contains('[silence]')) {
      final mid = words.length ~/ 2;
      for (var w = mid; w < words.length - 3; w++) {
        if (words[w].endsWith(',') || words[w].endsWith('.')) {
          words[w] = '${words[w]} [pause]';
          break;
        }
      }
      block = words.join(' ');
    }

    // 4. Repère [respire] en début de paragraphe dès qu'il dépasse 10 mots.
    final wordCount = block
        .replaceAll(RegExp(r'\[(?:pause|silence|respire)\]'), '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;
    if (wordCount >= 10 && !block.startsWith('[respire]')) {
      block = '[respire] $block';
    }

    // 5. Silence appuyé à la chute du discours.
    if (i == lastSpokenIndex &&
        !block.endsWith('[silence]') &&
        !block.endsWith('[pause]')) {
      block = '$block [silence]';
    }

    out.add(block);
  }

  return out.join('\n\n');
}

/// Retire les balises inline (`[pause]`, `[silence]`, `[respire]`) tout en
/// conservant le texte brut intact.
String stripInlineEloquenceMarks(String annotated) {
  return annotated
      .replaceAll(RegExp(r'\s*\[(?:pause|silence|respire)\]\s*'), ' ')
      .replaceAll(RegExp(r' {2,}'), ' ')
      .replaceAll(RegExp(r' \n'), '\n')
      .replaceAll(RegExp(r'\n '), '\n')
      .trim();
}
