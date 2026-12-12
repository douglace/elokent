import 'package:flutter/material.dart';

import '../theme/elokent_theme.dart';
import 'elo_mascot.dart';

class LaunchSplash extends StatefulWidget {
  const LaunchSplash({super.key, required this.child});

  final Widget child;

  @override
  State<LaunchSplash> createState() => _LaunchSplashState();
}

class _LaunchSplashState extends State<LaunchSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  static final _bounce = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 0,
        end: -20.0,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 30,
    ),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: -20.0,
        end: 0,
      ).chain(CurveTween(curve: Curves.easeIn)),
      weight: 27,
    ),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 0,
        end: -7.0,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 16,
    ),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: -7.0,
        end: 0,
      ).chain(CurveTween(curve: Curves.easeIn)),
      weight: 27,
    ),
  ]);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _animation.value = 1;
    } else if (_animation.isDismissed) {
      _animation.forward();
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      child: widget.child,
      builder: (context, child) {
        final showing = !_animation.isCompleted;
        final progress = _animation.value;
        final bounce = _bounce.transform(progress);
        return Stack(
          fit: StackFit.expand,
          children: [
            Offstage(
              offstage: showing,
              child: ExcludeFocus(excluding: showing, child: child!),
            ),
            if (showing)
              Material(
                type: MaterialType.transparency,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(0, -.22),
                      radius: .92,
                      colors: [
                        ElokentColors.lightSurface,
                        ElokentColors.lightBackground,
                        ElokentColors.lightBrandSoft,
                      ],
                      stops: [0, .45, 1],
                    ),
                  ),
                  child: SafeArea(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final size = (constraints.biggest.shortestSide * .44)
                            .clamp(0.0, 196.0);
                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox.square(
                                    dimension: size,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        Transform.scale(
                                          scale: 1 - bounce / 170,
                                          child: Container(
                                            width: size * .92,
                                            height: size * .92,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color:
                                                  ElokentColors.lightBrandSoft,
                                              border: Border.all(
                                                color: ElokentColors
                                                    .lightBackground,
                                                width: 2,
                                              ),
                                            ),
                                          ),
                                        ),
                                        Transform.translate(
                                          offset: Offset(0, bounce),
                                          child: EloMascot(size: size * .72),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'elokent',
                                    style: TextStyle(
                                      fontFamily:
                                          ElokentTheme.displayFontFamily,
                                      fontSize: size * .4,
                                      fontWeight: FontWeight.w700,
                                      height: 1,
                                      letterSpacing: -size * .018,
                                      color: ElokentColors.lightBrandStrong,
                                      decoration: TextDecoration.none,
                                    ),
                                  ),
                                  const SizedBox(height: 13),
                                  const Text(
                                    'Parle. Ose. Progresse.',
                                    style: TextStyle(
                                      fontFamily: ElokentTheme.bodyFontFamily,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: ElokentColors.lightTextSecondary,
                                      decoration: TextDecoration.none,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Align(
                              alignment: const Alignment(0, .8),
                              child: ExcludeSemantics(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    for (var index = 0; index < 3; index++)
                                      Transform.translate(
                                        offset: Offset(
                                          0,
                                          _bounce.transform(
                                                (progress - index * .12).clamp(
                                                  0.0,
                                                  1.0,
                                                ),
                                              ) *
                                              .35,
                                        ),
                                        child: Container(
                                          width: 6,
                                          height: 6,
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: index == 1
                                                ? ElokentColors.lightBrandStrong
                                                : ElokentColors.lightBrand,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
