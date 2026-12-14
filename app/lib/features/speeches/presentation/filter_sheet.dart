import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/models.dart';
import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elokent_button.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../pedagogy/domain/pedagogy_models.dart';
import '../data/catalog_providers.dart';
import '../domain/catalog.dart';
import 'speech_labels.dart';

Future<void> showFilterSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      // Par-dessus la barre de navigation flottante, pas dessous.
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const _FilterSheet(),
    );

class _FilterSheet extends ConsumerWidget {
  const _FilterSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final catalog = ref.watch(catalogProvider).valueOrNull;
    final filters = ref.watch(speechFiltersProvider);
    if (catalog == null) return const SizedBox.shrink();

    void apply(SpeechFilters value) =>
        ref.read(speechFiltersProvider.notifier).state = value;

    /// Une option montre le nombre de discours qu'elle donnerait, les autres
    /// critères restant en place.
    Widget option({
      required String label,
      required bool selected,
      required SpeechFilters whenTapped,
      IconData? icon,
      bool wide = false,
    }) {
      final count = selected
          ? catalog.filter(filters).length
          : catalog.filter(whenTapped).length;
      return _Option(
        label: label,
        count: count,
        icon: icon,
        selected: selected,
        wide: wide,
        onTap: selected || count > 0 ? () => apply(whenTapped) : null,
      );
    }

    Widget group(String title, List<Widget> options, {bool column = false}) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            if (column)
              for (final item in options)
                Padding(padding: const EdgeInsets.only(bottom: 6), child: item)
            else
              Wrap(spacing: 8, runSpacing: 8, children: options),
          ],
        ),
      );
    }

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.86,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.filtersTitle,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: l10n.filtersClose,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  group(l10n.filtersCategory, [
                    for (final value in Catalog.categories)
                      option(
                        label: categoryLabel(l10n, value),
                        icon: categoryIcon(value),
                        selected: filters.category == value,
                        whenTapped: filters.toggleCategory(value),
                      ),
                  ]),
                  group(l10n.filtersTheme, [
                    for (final value in Catalog.themes)
                      option(
                        label: capitalize(value),
                        icon: themeIcon(value),
                        selected: filters.theme == value,
                        whenTapped: filters.toggleTheme(value),
                      ),
                  ]),
                  group('Compétence travaillée', [
                    for (final value in Skill.values)
                      if (value != Skill.improvisation)
                        option(
                          label: skillLabel(value),
                          icon: skillIcon(value),
                          selected: filters.skill == value,
                          whenTapped: filters.toggleSkill(value),
                        ),
                  ]),
                  group(l10n.filtersEra, column: true, [
                    for (final value in Era.values)
                      option(
                        label: eraLabel(l10n, value),
                        selected: filters.era == value,
                        whenTapped: filters.toggleEra(value),
                        wide: true,
                      ),
                  ]),
                  group(l10n.filtersRegion, [
                    for (final value in Catalog.regions)
                      option(
                        label: value,
                        selected: filters.region == value,
                        whenTapped: filters.toggleRegion(value),
                      ),
                  ]),
                  group(l10n.filtersRole, [
                    for (final value in Catalog.roles)
                      option(
                        label: capitalize(value),
                        selected: filters.role == value,
                        whenTapped: filters.toggleRole(value),
                      ),
                  ]),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Row(
              children: [
                TextButton(
                  onPressed: filters.activeCount == 0
                      ? null
                      : () => apply(filters.cleared()),
                  child: Text(l10n.filtersReset),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElokentPrimaryButton(
                    label: l10n.filtersShow(catalog.filter(filters).length),
                    expand: true,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
    this.icon,
    this.wide = false,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    final theme = Theme.of(context);
    final enabled = onTap != null;
    final foreground = selected ? Colors.white : palette.text;

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: '$label, $count',
      excludeSemantics: true,
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: Material(
          color: selected ? palette.brandStrong : palette.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: selected ? palette.brandStrong : palette.border,
              width: 1.5,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisSize: wide ? MainAxisSize.max : MainAxisSize.min,
                children: [
                  if (selected || icon != null) ...[
                    Icon(
                      selected ? Icons.check_rounded : icon,
                      size: 17,
                      color: selected ? Colors.white : palette.brand,
                    ),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    fit: wide ? FlexFit.tight : FlexFit.loose,
                    child: Text(
                      label,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: foreground,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$count',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: selected
                          ? Colors.white.withValues(alpha: 0.85)
                          : palette.textSecondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
