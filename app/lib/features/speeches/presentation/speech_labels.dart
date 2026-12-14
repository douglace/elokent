import 'package:flutter/material.dart';

import '../../../core/domain/models.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/catalog.dart';

String capitalize(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

String levelLabel(AppLocalizations l10n, Level level) => switch (level) {
  Level.beginner => l10n.levelBeginner,
  Level.intermediate => l10n.levelIntermediate,
  Level.advanced => l10n.levelAdvanced,
  Level.expert => l10n.levelExpert,
};

String levelHint(AppLocalizations l10n, Level level) => switch (level) {
  Level.beginner => l10n.levelHintBeginner,
  Level.intermediate => l10n.levelHintIntermediate,
  Level.advanced => l10n.levelHintAdvanced,
  Level.expert => l10n.levelHintExpert,
};

String eraLabel(AppLocalizations l10n, Era era) => switch (era) {
  Era.before1789 => l10n.eraBefore1789,
  Era.revolution => l10n.eraRevolution,
  Era.nineteenth => l10n.eraNineteenth,
  Era.earlyTwentieth => l10n.eraEarlyTwentieth,
  Era.after1945 => l10n.eraAfter1945,
};

String durationLabel(AppLocalizations l10n, int seconds) => seconds < 90
    ? l10n.speechSeconds((seconds / 10).round() * 10)
    : l10n.speechMinutes((seconds / 60).round());

const _months = [
  'janvier',
  'février',
  'mars',
  'avril',
  'mai',
  'juin',
  'juillet',
  'août',
  'septembre',
  'octobre',
  'novembre',
  'décembre',
];

/// « 1849-07-09 » → « 9 juillet 1849 » ; accepte aussi « 1849-07 » et « 1849 ».
String formatSpeechDate(String date) {
  final parts = date.split('-').map(int.tryParse).toList();
  if (parts.contains(null) || parts.isEmpty) return date;
  final year = parts[0]!;
  if (parts.length == 1 || parts[1]! < 1 || parts[1]! > 12) return '$year';
  final month = _months[parts[1]! - 1];
  if (parts.length == 2) return '$month $year';
  final day = parts[2]!;
  return '${day == 1 ? '1er' : day} $month $year';
}

const _regionColors = {
  'Europe': Color(0xFF1679D5),
  'Afrique': Color(0xFFC2551F),
  'Amériques': Color(0xFF16835F),
  'Asie': Color(0xFF7C3AED),
  'Océanie': Color(0xFF0E7490),
};

/// Couleur d'accent d'une région, éclaircie en thème sombre.
Color regionColor(BuildContext context, String region) {
  final color = _regionColors[region] ?? _regionColors['Europe']!;
  return Theme.of(context).brightness == Brightness.dark
      ? Color.lerp(color, Colors.white, 0.45)!
      : color;
}

String categoryLabel(AppLocalizations l10n, String category) =>
    switch (category) {
      'ia' => l10n.categoryIa,
      'classique' => l10n.categoryClassique,
      'plaidoyer' => l10n.categoryPlaidoyer,
      'inspiration' => l10n.categoryInspiration,
      'storytelling' => l10n.categoryStorytelling,
      'professionnel' => l10n.categoryProfessionnel,
      'esprit' => l10n.categoryEsprit,
      _ => capitalize(category),
    };

const _categoryIcons = {
  'ia': Icons.auto_awesome_rounded,
  'manga': Icons.menu_book_rounded,
  'classique': Icons.account_balance_outlined,
  'plaidoyer': Icons.gavel_outlined,
  'inspiration': Icons.wb_sunny_outlined,
  'storytelling': Icons.auto_stories_outlined,
  'professionnel': Icons.business_center_outlined,
  'esprit': Icons.psychology_outlined,
};

IconData categoryIcon(String category) =>
    _categoryIcons[category] ?? Icons.category_outlined;

const _themeIcons = {
  'liberté': Icons.flag_outlined,
  'justice': Icons.balance_outlined,
  'paix': Icons.spa_outlined,
  'égalité': Icons.drag_handle_rounded,
  'éducation': Icons.school_outlined,
  'indépendance': Icons.bolt_outlined,
  'courage': Icons.local_fire_department_outlined,
  'démocratie': Icons.how_to_vote_outlined,
  'droits des femmes': Icons.female_rounded,
  'abolition': Icons.link_off_rounded,
  'science et progrès': Icons.lightbulb_outline_rounded,
  'humanité': Icons.favorite_border_rounded,
  'écologie': Icons.eco_outlined,
  'leadership': Icons.groups_outlined,
  'travail et vocation': Icons.work_outline_rounded,
  'numérique et IA': Icons.memory_rounded,
  'résilience': Icons.terrain_outlined,
  'liens et société': Icons.diversity_3_outlined,
};

IconData themeIcon(String theme) => _themeIcons[theme] ?? Icons.label_outline;

/// Minuscules sans accents, pour la recherche.
String foldForSearch(String text) {
  const from = 'àâäáãçéèêëíîïñóôöõúùûüÿœæ';
  const to = 'aaaaaceeeeiiinoooouuuuyoa';
  final buffer = StringBuffer();
  for (final char in text.toLowerCase().split('')) {
    final index = from.indexOf(char);
    buffer.write(index < 0 ? char : to[index]);
  }
  return buffer.toString();
}
