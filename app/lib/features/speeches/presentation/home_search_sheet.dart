import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/elokent_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/catalog.dart';
import 'speech_labels.dart';
import 'speech_widgets.dart';

/// Ouvre une feuille de recherche instantanée sur les discours et les orateurs.
Future<void> showHomeSearchSheet(BuildContext context, Catalog catalog) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.elokentColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => _HomeSearchSheet(catalog: catalog),
  );
}

class _HomeSearchSheet extends StatefulWidget {
  const _HomeSearchSheet({required this.catalog});

  final Catalog catalog;

  @override
  State<_HomeSearchSheet> createState() => _HomeSearchSheetState();
}

class _HomeSearchSheetState extends State<_HomeSearchSheet> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final folded = foldForSearch(_query.trim());

    final matchedOrators = folded.isEmpty
        ? widget.catalog.orators.take(5).toList()
        : widget.catalog.orators
              .where(
                (o) =>
                    foldForSearch(o.name).contains(folded) ||
                    foldForSearch(o.country).contains(folded) ||
                    foldForSearch(o.role).contains(folded),
              )
              .take(6)
              .toList();

    final matchedSpeeches = folded.isEmpty
        ? widget.catalog.speeches.take(8).toList()
        : widget.catalog.speeches
              .where(
                (s) =>
                    foldForSearch(s.title).contains(folded) ||
                    (s.titleFr != null &&
                        foldForSearch(s.titleFr!).contains(folded)) ||
                    foldForSearch(s.author).contains(folded) ||
                    foldForSearch(s.category).contains(folded) ||
                    s.themes.any((t) => foldForSearch(t).contains(folded)),
              )
              .take(15)
              .toList();

    return FractionallySizedBox(
      heightFactor: 0.86,
      child: Column(
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 10, bottom: 12),
              decoration: BoxDecoration(
                color: palette.border,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 12, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    autofocus: true,
                    textInputAction: TextInputAction.search,
                    onChanged: (value) => setState(() => _query = value),
                    decoration: InputDecoration(
                      hintText: l10n.speechesSearchHint,
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                _controller.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.close_rounded, size: 18),
                            ),
                      filled: true,
                      fillColor: palette.background,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: palette.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: palette.border),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: palette.border.withValues(alpha: 0.7)),
          Expanded(
            child: matchedOrators.isEmpty && matchedSpeeches.isEmpty
                ? EmptyState(
                    icon: Icons.search_off_rounded,
                    title: l10n.speechesSearchEmpty,
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    children: [
                      if (matchedOrators.isNotEmpty) ...[
                        Text(
                          l10n.speechesOratorsTitle,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (final orator in matchedOrators)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: OratorAvatar(orator: orator, size: 42),
                            title: Text(
                              orator.name,
                              style: theme.textTheme.titleMedium,
                            ),
                            subtitle: Text(
                              '${capitalize(orator.role)} · ${orator.lifespan}',
                              style: theme.textTheme.bodySmall,
                            ),
                            trailing: Icon(
                              Icons.chevron_right_rounded,
                              color: palette.textSecondary,
                            ),
                            onTap: () {
                              Navigator.of(context).pop();
                              context.push('/orators/${orator.slug}');
                            },
                          ),
                        const SizedBox(height: 12),
                      ],
                      if (matchedSpeeches.isNotEmpty) ...[
                        Text(
                          l10n.navSpeeches,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (final speech in matchedSpeeches)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: switch (widget.catalog.orator(
                              speech.orator,
                            )) {
                              final orator? => OratorAvatar(
                                orator: orator,
                                size: 42,
                              ),
                              null => Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: palette.brandSoft,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.auto_awesome_rounded,
                                  size: 20,
                                  color: palette.brand,
                                ),
                              ),
                            },
                            title: Text(
                              speech.title,
                              style: theme.textTheme.titleMedium,
                            ),
                            subtitle: Text(
                              '${speech.author} · ${levelLabel(l10n, speech.level)}',
                              style: theme.textTheme.bodySmall,
                            ),
                            trailing: Icon(
                              Icons.chevron_right_rounded,
                              color: palette.textSecondary,
                            ),
                            onTap: () {
                              Navigator.of(context).pop();
                              context.push('/speeches/${speech.slug}');
                            },
                          ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
