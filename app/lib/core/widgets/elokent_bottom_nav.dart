import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/elokent_theme.dart';

/// Élément de la barre de navigation inférieure d'Elokent.
@immutable
class ElokentNavItem {
  const ElokentNavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Barre de navigation inférieure sur-mesure d'Elokent :
/// - 5 libellés toujours sur une seule ligne (aucun retour à la ligne ni troncature),
/// - dégagement propre au-dessus de la barre d'accueil iOS / Android,
/// - séparateur fin et ombre ascendante douce,
/// - pastille active animée respectant `MediaQuery.disableAnimations`.
class ElokentBottomNavBar extends StatelessWidget {
  const ElokentBottomNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<ElokentNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final bottomPadding = bottomInset > 0
        ? math.max(bottomInset - 4.0, 12.0)
        : 14.0;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(
          top: BorderSide(
            color: palette.border.withValues(alpha: isDark ? 0.6 : 0.85),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.28)
                : const Color(0xFF172B40).withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(8, 8, 8, bottomPadding),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Row(
              children: [
                for (var index = 0; index < items.length; index++)
                  Expanded(
                    child: _NavDestinationTile(
                      item: items[index],
                      isSelected: index == selectedIndex,
                      isDark: isDark,
                      palette: palette,
                      reduceMotion: reduceMotion,
                      onTap: () {
                        if (index != selectedIndex) {
                          HapticFeedback.selectionClick();
                        }
                        onSelected(index);
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavDestinationTile extends StatelessWidget {
  const _NavDestinationTile({
    required this.item,
    required this.isSelected,
    required this.isDark,
    required this.palette,
    required this.reduceMotion,
    required this.onTap,
  });

  final ElokentNavItem item;
  final bool isSelected;
  final bool isDark;
  final ElokentPalette palette;
  final bool reduceMotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final activeColor = isDark ? palette.brand : palette.brandStrong;
    final inactiveColor = palette.textSecondary;
    final pillColor = isSelected
        ? (isDark
              ? palette.brand.withValues(alpha: 0.16)
              : palette.brandSoft)
        : Colors.transparent;
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 180);

    return Semantics(
      button: true,
      selected: isSelected,
      label: item.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          splashColor: palette.brand.withValues(alpha: 0.08),
          highlightColor: palette.brand.withValues(alpha: 0.05),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 50),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: duration,
                    curve: Curves.easeOutCubic,
                    width: isSelected ? 44 : 36,
                    height: 30,
                    decoration: BoxDecoration(
                      color: pillColor,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      isSelected ? item.selectedIcon : item.icon,
                      size: 22,
                      color: isSelected ? activeColor : inactiveColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 14,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.bottomCenter,
                      child: AnimatedDefaultTextStyle(
                        duration: duration,
                        curve: Curves.easeOutCubic,
                        style: TextStyle(
                          fontFamily: ElokentTheme.bodyFontFamily,
                          fontSize: 10.5,
                          height: 1.15,
                          letterSpacing: -0.2,
                          fontWeight: isSelected
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: isSelected ? activeColor : inactiveColor,
                        ),
                        child: Text(
                          item.label,
                          maxLines: 1,
                          softWrap: false,
                          textAlign: TextAlign.center,
                        ),
                      ),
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
