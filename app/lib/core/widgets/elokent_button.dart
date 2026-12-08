import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/elokent_theme.dart';

/// Bouton primaire officiel d'Elokent (`docs/CHARTE_GRAPHIQUE.md` §6) :
/// bleu profond, texte blanc, léger relief inférieur de 3 dp s'enfonçant au toucher,
/// sans relief en état désactivé, zone tactile minimale >= 48 dp.
class ElokentPrimaryButton extends StatefulWidget {
  const ElokentPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;

  @override
  State<ElokentPrimaryButton> createState() => _ElokentPrimaryButtonState();
}

class _ElokentPrimaryButtonState extends State<ElokentPrimaryButton> {
  static const double _reliefDepth = 3.0;
  bool _isPressed = false;

  bool get _isEnabled => widget.onPressed != null;

  void _setPressed(bool value) {
    if (!_isEnabled || _isPressed == value) return;
    setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    final backgroundColor =
        _isEnabled ? palette.brandStrong : palette.border;
    final foregroundColor =
        _isEnabled ? Colors.white : palette.textSecondary;
    final shadowHeight = (!_isEnabled || _isPressed) ? 0.0 : _reliefDepth;
    final topOffset = (!_isEnabled || !_isPressed) ? 0.0 : _reliefDepth;

    final content = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, size: 20, color: foregroundColor),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            widget.label,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: foregroundColor,
                ),
          ),
        ),
      ],
    );

    return Semantics(
      button: true,
      enabled: _isEnabled,
      label: widget.label,
      child: GestureDetector(
        onTapDown: (_) => _setPressed(true),
        onTapCancel: () => _setPressed(false),
        onTapUp: (_) => _setPressed(false),
        onTap: _isEnabled
            ? () {
                HapticFeedback.lightImpact();
                widget.onPressed?.call();
              }
            : null,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: 50 + _reliefDepth,
            minWidth: widget.expand ? double.infinity : 48,
          ),
          child: AnimatedPadding(
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 80),
            padding: EdgeInsets.only(
              top: topOffset,
              bottom: _reliefDepth - topOffset,
            ),
            child: AnimatedContainer(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 80),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: shadowHeight > 0
                    ? [
                        BoxShadow(
                          color: palette.brandStrongShadow,
                          offset: Offset(0, shadowHeight),
                          blurRadius: 0,
                        ),
                      ]
                    : null,
              ),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
