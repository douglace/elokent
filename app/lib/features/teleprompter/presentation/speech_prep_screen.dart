import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elo_mascot.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../pedagogy/domain/pedagogy_models.dart';

/// Courte mise en condition avant le prompteur : Élo s'envole pendant que
/// quatre messages défilent, avec le cap technique du discours. Un toucher la passe.
class SpeechPrepScreen extends StatefulWidget {
  const SpeechPrepScreen({
    super.key,
    required this.title,
    required this.author,
    required this.onDone,
    this.focusSkills = const [],
  });

  final String title;
  final String author;
  final VoidCallback onDone;
  final List<String> focusSkills;

  static const duration = Duration(milliseconds: 2600);
  static const reducedDuration = Duration(milliseconds: 900);

  @override
  State<SpeechPrepScreen> createState() => _SpeechPrepScreenState();
}

class _SpeechPrepScreenState extends State<SpeechPrepScreen>
    with SingleTickerProviderStateMixin {
  static const _expressions = [
    EloExpression.neutral,
    EloExpression.encouraging,
    EloExpression.wink,
    EloExpression.celebrating,
  ];

  // `preserve` : sinon Flutter écourte lui-même l'animation à presque rien
  // quand les animations sont réduites, et les messages seraient illisibles.
  late final _controller =
      AnimationController(
        vsync: this,
        animationBehavior: AnimationBehavior.preserve,
      )..addStatusListener((status) {
        if (status == AnimationStatus.completed) _finish();
      });
  bool _reduced = false;
  bool _done = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = MediaQuery.disableAnimationsOf(context);
    if (_controller.isAnimating || _done) return;
    _controller
      ..duration = _reduced
          ? SpeechPrepScreen.reducedDuration
          : SpeechPrepScreen.duration
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() {
    if (_done) return;
    _done = true;
    _controller.stop();
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final messages = [
      l10n.prepStep1,
      l10n.prepStep2,
      l10n.prepStep3,
      l10n.prepStep4,
    ];

    // Toujours sur fond sombre, comme le prompteur qui suit.
    return Theme(
      data: ElokentTheme.dark(),
      child: Builder(
        builder: (context) {
          final theme = Theme.of(context);
          final palette = context.elokentColors;
          return Scaffold(
            backgroundColor: palette.background,
            body: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _finish,
              child: SafeArea(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, _) {
                        final t = _controller.value;
                        final step = math.min(
                          (t * messages.length).floor(),
                          messages.length - 1,
                        );
                        // Avec les animations réduites, Élo reste immobile.
                        final lift = _reduced
                            ? 0.0
                            : -14 * math.sin(t * math.pi * 5).abs() - 26 * t;
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              height: 190,
                              child: Stack(
                                alignment: Alignment.bottomCenter,
                                children: [
                                  Container(
                                    width: 84 + lift,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(
                                        alpha: 0.35,
                                      ),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 22),
                                    child: Transform.translate(
                                      offset: Offset(0, lift),
                                      child: ExcludeSemantics(
                                        child: EloMascot(
                                          size: 120,
                                          expression: _expressions[step],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                messages[step],
                                textAlign: TextAlign.center,
                                style: theme.textTheme.titleLarge,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ExcludeSemantics(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  for (var i = 0; i < 7; i++)
                                    Container(
                                      width: 5,
                                      height: _reduced
                                          ? 14
                                          : 8 +
                                                16 *
                                                    math
                                                        .sin(
                                                          t * math.pi * 6 +
                                                              i * 0.9,
                                                        )
                                                        .abs(),
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: palette.accent,
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              widget.title,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(
                              widget.author,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall,
                            ),
                            if (widget.focusSkills.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: palette.brandSoft.withValues(
                                    alpha: 0.35,
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: palette.brand.withValues(alpha: 0.4),
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Cap : ${widget.focusSkills.take(2).join(' · ')}',
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(
                                            color: palette.brand,
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      guideForFocusSkill(
                                        widget.focusSkills.first,
                                      ).howToSpeak,
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 20),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: t,
                                minHeight: 6,
                                color: palette.brand,
                                backgroundColor: palette.border,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              l10n.prepSkip,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
