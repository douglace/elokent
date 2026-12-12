import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elokent_button.dart';
import '../../../core/widgets/elokent_surface_card.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../speeches/presentation/speech_widgets.dart';
import '../data/diction_providers.dart';
import '../domain/tongue_twister.dart';
import 'diction_screen.dart';

/// Lecture guidée d'une phrase difficile : les syllabes s'allument une à une
/// au tempo choisi.
class GuidedReadingScreen extends ConsumerStatefulWidget {
  const GuidedReadingScreen({super.key, required this.slug});

  final String slug;

  @override
  ConsumerState<GuidedReadingScreen> createState() =>
      _GuidedReadingScreenState();
}

class _GuidedReadingScreenState extends ConsumerState<GuidedReadingScreen> {
  Timer? _timer;

  /// Indice de la syllabe allumée ; -1 quand le rythme est à l'arrêt.
  int _current = -1;

  bool get _running => _timer != null;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _stop() {
    _timer?.cancel();
    setState(() {
      _timer = null;
      _current = -1;
    });
  }

  void _start(TongueTwister twister) {
    final step = ref.read(guidedSpeedProvider).step;
    setState(() {
      _current = 0;
      _timer = Timer.periodic(step, (_) {
        if (_current + 1 < twister.segments.length) {
          setState(() => _current++);
          return;
        }
        _stop();
        markTwisterWorked(ref, twister);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final twisters = ref.watch(tongueTwistersProvider).valueOrNull ?? const [];
    final twister = twisters
        .where((item) => item.slug == widget.slug)
        .firstOrNull;
    if (twister == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ref.watch(tongueTwistersProvider).isLoading
            ? const Center(child: CircularProgressIndicator())
            : EmptyState(
                icon: Icons.search_off_rounded,
                title: l10n.speechesNotFound,
              ),
      );
    }
    final sameLevel = twisters
        .where((item) => item.level == twister.level)
        .toList();
    final index = sameLevel.indexOf(twister);
    final worked =
        ref.watch(workedSlugsProvider).valueOrNull?.contains(twister.slug) ??
        false;
    final speed = ref.watch(guidedSpeedProvider);

    void open(int target) =>
        context.pushReplacement('/diction/${sameLevel[target].slug}');

    return Scaffold(
      appBar: AppBar(
        title: Text(
          twisterPosition(l10n, twister, sameLevel),
          style: theme.textTheme.titleMedium,
        ),
        actions: [
          if (worked)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    size: 18,
                    color: palette.success,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    l10n.dictionWorked,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: palette.success,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.background,
          border: Border(top: BorderSide(color: palette.border)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: index > 0 ? () => open(index - 1) : null,
                    icon: const Icon(Icons.chevron_left_rounded),
                    label: Text(l10n.dictionPrevious),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElokentPrimaryButton(
                    expand: true,
                    label: index < sameLevel.length - 1
                        ? l10n.dictionNext
                        : l10n.dictionFinish,
                    trailingIcon: Icons.chevron_right_rounded,
                    onPressed: index < sameLevel.length - 1
                        ? () => open(index + 1)
                        : () => context.pop(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: palette.accent.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    l10n.dictionSound(twister.focus),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: palette.warning,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Semantics(
                label: twister.text,
                excludeSemantics: true,
                child: _SyllableText(twister: twister, current: _current),
              ),
              const SizedBox(height: 24),
              Center(
                child: SegmentedPill<GuidedSpeed>(
                  semanticLabel: l10n.dictionSpeedLabel,
                  selected: speed,
                  onSelected: (value) {
                    if (_running) _stop();
                    ref.read(guidedSpeedProvider.notifier).state = value;
                  },
                  options: [
                    (GuidedSpeed.slow, l10n.dictionSpeedSlow),
                    (GuidedSpeed.normal, l10n.dictionSpeedNormal),
                    (GuidedSpeed.fast, l10n.dictionSpeedFast),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              ElokentPrimaryButton(
                expand: true,
                icon: _running ? Icons.stop_rounded : Icons.play_arrow_rounded,
                label: _running ? l10n.dictionStop : l10n.dictionStart,
                onPressed: _running ? _stop : () => _start(twister),
              ),
              const SizedBox(height: 16),
              ElokentSurfaceCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lightbulb_outline_rounded,
                      size: 20,
                      color: palette.brand,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        twister.tip,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// La phrase en très grand : les syllabes d'un mot restent ensemble, séparées
/// par un point médian discret.
class _SyllableText extends StatelessWidget {
  const _SyllableText({required this.twister, required this.current});

  final TongueTwister twister;
  final int current;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    final style = TextStyle(
      fontFamily: ElokentTheme.displayFontFamily,
      fontWeight: FontWeight.w600,
      fontSize: 34,
      height: 1.25,
    );
    final idle = current < 0;

    return Wrap(
      spacing: 10,
      runSpacing: 8,
      children: [
        for (final word in twister.words)
          Text.rich(
            TextSpan(
              style: style,
              children: [
                for (final (position, segment) in word.indexed) ...[
                  if (position > 0)
                    TextSpan(
                      text: '·',
                      style: TextStyle(
                        color: palette.textSecondary.withValues(alpha: 0.5),
                      ),
                    ),
                  TextSpan(
                    text: twister.segments[segment],
                    style: TextStyle(
                      color: idle || segment < current
                          ? palette.text
                          : segment == current
                          ? palette.accent
                          : palette.textSecondary.withValues(alpha: 0.55),
                      backgroundColor: segment == current
                          ? palette.accent.withValues(alpha: 0.16)
                          : null,
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
