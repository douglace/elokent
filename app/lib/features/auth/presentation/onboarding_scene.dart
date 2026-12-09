import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elo_mascot.dart';

class OnboardingScene extends StatefulWidget {
  const OnboardingScene({
    super.key,
    required this.step,
    required this.reaction,
    required this.message,
    required this.compact,
  });

  final int step;
  final int reaction;
  final String message;
  final bool compact;

  @override
  State<OnboardingScene> createState() => _OnboardingSceneState();
}

class _OnboardingSceneState extends State<OnboardingScene>
    with TickerProviderStateMixin {
  late final AnimationController _bounceController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  late final AnimationController _blinkController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 190),
  );

  late final AnimationController _burstController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  );

  Timer? _blinkTimer;
  bool _reducedMotion = false;

  EloExpression get _expression => switch (widget.step) {
    0 => EloExpression.encouraging,
    1 => EloExpression.wink,
    2 => EloExpression.calm,
    _ => EloExpression.celebrating,
  };

  @override
  void initState() {
    super.initState();
    _blinkTimer = Timer.periodic(const Duration(milliseconds: 4200), (_) {
      if (!mounted || _reducedMotion) return;
      final canBlink =
          _expression == EloExpression.encouraging ||
          _expression == EloExpression.wink;
      if (canBlink && !_blinkController.isAnimating) {
        _blinkController.forward(from: 0);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducedMotion = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void didUpdateWidget(covariant OnboardingScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_reducedMotion) return;
    if (oldWidget.reaction != widget.reaction) {
      _bounceController.forward(from: 0);
    }
    if (oldWidget.step != 3 && widget.step == 3) {
      _burstController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _bounceController.dispose();
    _blinkController.dispose();
    _burstController.dispose();
    super.dispose();
  }

  (double dy, double scaleX, double scaleY) _squashStretch(double t) {
    if (t <= 0 || t >= 1) return (0.0, 1.0, 1.0);
    if (t < 0.18) {
      final p = Curves.easeOut.transform(t / 0.18);
      return (2.5 * p, 1.0 + 0.07 * p, 1.0 - 0.07 * p);
    }
    if (t < 0.62) {
      final p = Curves.easeOutCubic.transform((t - 0.18) / 0.44);
      final arc = math.sin(p * math.pi);
      return (-13.0 * arc + 2.5 * (1 - p), 1.0 - 0.05 * arc, 1.0 + 0.06 * arc);
    }
    final p = Curves.easeOutCubic.transform((t - 0.62) / 0.38);
    final settle = math.sin(p * math.pi) * 0.03;
    return (0.0, 1.0 + settle, 1.0 - settle);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final isReady = widget.step >= 3;
    final tilt = switch (widget.step) {
      0 => -0.07,
      1 => 0.07,
      2 => -0.03,
      _ => 0.0,
    };
    final mascotSize = isReady
        ? (widget.compact ? 74.0 : 90.0)
        : (widget.compact ? 58.0 : 68.0);
    final stageSize = mascotSize + 14.0;
    final travel = reduced ? Duration.zero : const Duration(milliseconds: 360);

    final mascotVisual = SizedBox(
      width: stageSize,
      height: stageSize,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          CustomPaint(
            size: Size(stageSize + 18, stageSize * 0.72),
            painter: _OrbitPainter(palette.brand.withValues(alpha: 0.24)),
          ),
          if (isReady && !reduced)
            AnimatedBuilder(
              animation: _burstController,
              builder: (context, _) {
                if (_burstController.value <= 0 ||
                    _burstController.value >= 1) {
                  return const SizedBox.shrink();
                }
                return CustomPaint(
                  size: Size(stageSize + 52, stageSize + 44),
                  painter: _CelebrationBurstPainter(
                    progress: _burstController.value,
                    brand: palette.brand,
                    accent: palette.accent,
                    success: palette.success,
                  ),
                );
              },
            ),
          AnimatedBuilder(
            animation: Listenable.merge([_bounceController, _blinkController]),
            builder: (context, _) {
              final (dy, sx, sy) = reduced
                  ? (0.0, 1.0, 1.0)
                  : _squashStretch(_bounceController.value);
              final blink = reduced
                  ? 0.0
                  : math.sin(_blinkController.value * math.pi);
              return TweenAnimationBuilder<double>(
                tween: Tween(end: tilt),
                duration: travel,
                curve: Curves.easeOutCubic,
                builder: (context, angle, child) => Transform.translate(
                  offset: Offset(0, dy),
                  child: Transform.rotate(
                    angle: angle,
                    child: Transform.scale(scaleX: sx, scaleY: sy, child: child),
                  ),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    EloMascot(
                      size: mascotSize,
                      expression: _expression,
                      blinkProgress: blink,
                    ),
                    if (widget.step >= 2)
                      Positioned(
                        right: -2,
                        top: isReady ? -2 : null,
                        bottom: isReady ? null : 2,
                        child: AnimatedScale(
                          scale: 1.0,
                          duration: travel,
                          curve: Curves.easeOutBack,
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: palette.surface,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: palette.border,
                                width: 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: palette.text.withValues(alpha: 0.08),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Icon(
                              isReady
                                  ? Icons.star_rounded
                                  : Icons.schedule_rounded,
                              size: 16,
                              color: isReady ? palette.accent : palette.brand,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );

    final speechBubble = _EloSpeechBubble(
      message: widget.message,
      centered: isReady,
      reduced: reduced,
    );

    return Padding(
      padding: EdgeInsets.only(
        top: widget.compact ? 2 : 6,
        bottom: widget.compact ? 8 : 12,
      ),
      child: isReady
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(child: mascotVisual),
                const SizedBox(height: 6),
                speechBubble,
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ExcludeSemantics(child: mascotVisual),
                const SizedBox(width: 10),
                Expanded(child: speechBubble),
              ],
            ),
    );
  }
}

class _EloSpeechBubble extends StatelessWidget {
  const _EloSpeechBubble({
    required this.message,
    required this.centered,
    required this.reduced,
  });

  final String message;
  final bool centered;
  final bool reduced;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(centered ? 18 : 6),
          topRight: const Radius.circular(18),
          bottomLeft: const Radius.circular(18),
          bottomRight: const Radius.circular(18),
        ),
        border: Border.all(
          color: palette.border.withValues(alpha: isDark ? 0.8 : 0.95),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : const Color(0xFF172B40))
                .withValues(alpha: isDark ? 0.22 : 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: AnimatedSwitcher(
        duration: reduced ? Duration.zero : const Duration(milliseconds: 220),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.14),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: Text(
          message,
          key: ValueKey(message),
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: theme.textTheme.bodySmall?.copyWith(
            color: palette.text,
            fontWeight: FontWeight.w600,
            height: 1.35,
          ),
        ),
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  const _OrbitPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final center = size.center(Offset.zero);
    for (final (angle, width, height) in [(-0.24, 1.0, 0.66), (0.28, 0.78, 0.5)]) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: size.width * width,
          height: size.height * height,
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _OrbitPainter oldDelegate) =>
      color != oldDelegate.color;
}

class _CelebrationBurstPainter extends CustomPainter {
  const _CelebrationBurstPainter({
    required this.progress,
    required this.brand,
    required this.accent,
    required this.success,
  });

  final double progress;
  final Color brand;
  final Color accent;
  final Color success;

  @override
  void paint(Canvas canvas, Size size) {
    final eased = Curves.easeOutCubic.transform(progress);
    final opacity = progress < 0.7
        ? 1.0
        : (1.0 - (progress - 0.7) / 0.3).clamp(0.0, 1.0);
    final center = size.center(Offset.zero);
    final maxRadius = size.shortestSide * 0.48;
    final colors = [accent, brand, success, accent, brand, accent, success, brand];

    for (var i = 0; i < 8; i++) {
      final angle = (i * math.pi / 4) - math.pi / 8;
      final radius = maxRadius * (0.45 + 0.55 * eased);
      final pos = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      final paint = Paint()
        ..color = colors[i].withValues(alpha: opacity)
        ..style = PaintingStyle.fill;

      if (i.isEven) {
        canvas.drawCircle(pos, 4.2 * (1.0 - 0.35 * eased), paint);
      } else {
        canvas.save();
        canvas.translate(pos.dx, pos.dy);
        canvas.rotate(angle + progress * 1.4);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: 7.5, height: 3.6),
            const Radius.circular(2),
          ),
          paint,
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CelebrationBurstPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      brand != oldDelegate.brand ||
      accent != oldDelegate.accent ||
      success != oldDelegate.success;
}
