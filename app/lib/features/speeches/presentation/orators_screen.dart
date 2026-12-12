import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elokent_surface_card.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/catalog.dart';
import 'speech_labels.dart';
import 'speech_widgets.dart';

enum _Sort { era, alphabetical }

class OratorsScreen extends StatefulWidget {
  const OratorsScreen({super.key});

  @override
  State<OratorsScreen> createState() => _OratorsScreenState();
}

class _OratorsScreenState extends State<OratorsScreen> {
  String _query = '';
  String? _region;
  _Sort _sort = _Sort.era;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: CatalogBuilder(builder: _list),
          ),
        ),
      ),
    );
  }

  String _generation(AppLocalizations l10n, Orator orator) {
    final born = orator.born;
    if (born < 1700) return l10n.oratorsGenBefore1700;
    if (born < 1800) return l10n.oratorsGen18;
    if (born < 1850) return l10n.oratorsGenEarly19;
    if (born < 1900) return l10n.oratorsGenLate19;
    return l10n.oratorsGen20;
  }

  Widget _list(BuildContext context, Catalog catalog) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;

    final query = foldForSearch(_query.trim());
    final orators =
        catalog.orators
            .where((o) => _region == null || o.region == _region)
            .where(
              (o) =>
                  query.isEmpty ||
                  foldForSearch(
                    '${o.name} ${o.country} ${o.role}',
                  ).contains(query),
            )
            .toList()
          ..sort(
            _sort == _Sort.era
                ? (a, b) => a.born.compareTo(b.born)
                : (a, b) =>
                      foldForSearch(a.name).compareTo(foldForSearch(b.name)),
          );
    final speechCount = <String, int>{};
    for (final speech in catalog.speeches) {
      final slug = speech.orator;
      if (slug != null) speechCount[slug] = (speechCount[slug] ?? 0) + 1;
    }

    // Lignes de la liste : en-tête fixe, puis titres de génération et paires
    // de fiches, construites à la demande pour tenir des centaines d'orateurs.
    final rows = <WidgetBuilder>[];
    String? group;
    for (var i = 0; i < orators.length;) {
      final current = _sort == _Sort.era ? _generation(l10n, orators[i]) : null;
      if (current != group) {
        group = current;
        rows.add(
          (_) => Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 8),
            child: Text(
              current!.toUpperCase(),
              style: theme.textTheme.bodySmall?.copyWith(
                color: palette.brand,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.1,
              ),
            ),
          ),
        );
      }
      final first = orators[i];
      final second =
          i + 1 < orators.length &&
              (_sort != _Sort.era ||
                  _generation(l10n, orators[i + 1]) == current)
          ? orators[i + 1]
          : null;
      i += second == null ? 1 : 2;
      rows.add(
        (_) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _OratorCard(
                    orator: first,
                    speeches: speechCount[first.slug] ?? 0,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: second == null
                      ? const SizedBox.shrink()
                      : _OratorCard(
                          orator: second,
                          speeches: speechCount[second.slug] ?? 0,
                        ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.oratorsKicker.toUpperCase(),
          style: theme.textTheme.bodySmall?.copyWith(
            color: palette.brand,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 4),
        WaveHeadline(
          start: l10n.oratorsHeadlineStart,
          word: l10n.oratorsHeadlineWord,
          end: l10n.oratorsHeadlineEnd,
        ),
        const SizedBox(height: 10),
        Text(
          l10n.oratorsSummary(
            catalog.orators.length,
            speechCount.values.fold(0, (a, b) => a + b),
          ),
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        TextField(
          onChanged: (value) => setState(() => _query = value),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: l10n.oratorsSearchHint,
            prefixIcon: const Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            children: [
              for (final region in [null, ...Catalog.regions])
                if (region == null ||
                    catalog.orators.any((o) => o.region == region))
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      selected: _region == region,
                      onSelected: (_) => setState(() => _region = region),
                      label: Text(
                        '${region ?? l10n.oratorsRegionAll} · ${region == null ? catalog.orators.length : catalog.orators.where((o) => o.region == region).length}',
                      ),
                    ),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.oratorsCount(orators.length),
                style: theme.textTheme.bodySmall,
              ),
            ),
            SegmentedPill<_Sort>(
              semanticLabel: l10n.oratorsSortLabel,
              selected: _sort,
              onSelected: (value) => setState(() => _sort = value),
              options: [
                (_Sort.era, l10n.oratorsSortEra),
                (_Sort.alphabetical, l10n.oratorsSortAz),
              ],
            ),
          ],
        ),
        if (_sort == _Sort.alphabetical) const SizedBox(height: 12),
      ],
    );

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, floatingNavClearance),
      itemCount: rows.length + 2,
      itemBuilder: (context, index) {
        if (index == 0) return header;
        if (index <= rows.length) return rows[index - 1](context);
        return orators.isEmpty
            ? EmptyState(
                icon: Icons.search_off_rounded,
                title: l10n.oratorsEmptyTitle,
                body: l10n.oratorsEmptyBody,
              )
            : const SizedBox.shrink();
      },
    );
  }
}

class _OratorCard extends StatelessWidget {
  const _OratorCard({required this.orator, required this.speeches});

  final Orator orator;
  final int speeches;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    return ElokentSurfaceCard(
      padding: const EdgeInsets.all(14),
      onTap: () => context.push('/orators/${orator.slug}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OratorAvatar(orator: orator, size: 52),
          const SizedBox(height: 10),
          Text(
            orator.name,
            style: theme.textTheme.titleMedium?.copyWith(
              fontFamily: ElokentTheme.displayFontFamily,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 2),
          Text(orator.lifespan, style: theme.textTheme.bodySmall),
          Text(capitalize(orator.role), style: theme.textTheme.bodySmall),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: palette.brandSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              l10n.speechesCount(speeches),
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: Theme.of(context).brightness == Brightness.dark
                    ? palette.text
                    : palette.brandStrong,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
