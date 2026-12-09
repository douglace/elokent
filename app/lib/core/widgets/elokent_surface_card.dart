import 'package:flutter/material.dart';

import '../theme/elokent_theme.dart';

/// Carte de surface raffinée conforme à la charte Elokent :
/// bordure fine de 1 dp, ombre douce diffuse et rayon 20 dp.
class ElokentSurfaceCard extends StatelessWidget {
  const ElokentSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = 20,
    this.backgroundColor,
    this.borderColor,
    this.gradient,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;
  final Gradient? gradient;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(borderRadius);

    final decoration = BoxDecoration(
      color: gradient == null ? (backgroundColor ?? palette.surface) : null,
      gradient: gradient,
      borderRadius: radius,
      border: Border.all(
        color: borderColor ?? palette.border.withValues(alpha: isDark ? 0.7 : 0.9),
        width: 1,
      ),
      boxShadow: isDark
          ? [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.22),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ]
          : [
              BoxShadow(
                color: const Color(0xFF172B40).withValues(alpha: 0.045),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
    );

    if (onTap == null) {
      return Container(
        decoration: decoration,
        padding: padding,
        child: child,
      );
    }

    return DecoratedBox(
      decoration: decoration,
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          splashColor: palette.brand.withValues(alpha: 0.08),
          highlightColor: palette.brand.withValues(alpha: 0.04),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
