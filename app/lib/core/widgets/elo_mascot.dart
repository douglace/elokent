import 'package:flutter/material.dart';

import '../theme/elokent_theme.dart';

/// Expressions recommandées pour Élo (`docs/CHARTE_GRAPHIQUE.md` §3).
enum EloExpression { neutral, encouraging, calm, wink, celebrating }

/// Symbole vectoriel natif de la mascotte Élo, fidèle au master `docs/elo-logo.svg`.
class EloMascot extends StatelessWidget {
  const EloMascot({
    super.key,
    this.size = 48,
    this.expression = EloExpression.neutral,
    this.blinkProgress = 0.0,
    this.semanticLabel = 'Élo, mascotte Elokent',
  });

  final double size;
  final EloExpression expression;
  final double blinkProgress;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      image: true,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _EloPainter(
            expression: expression,
            blinkProgress: blinkProgress.clamp(0.0, 1.0),
          ),
        ),
      ),
    );
  }
}

/// Verrouillage horizontal officiel : Élo à gauche + logotype `elokent` en Fredoka 700.
class ElokentLogoLockup extends StatelessWidget {
  const ElokentLogoLockup({super.key, this.symbolSize = 40});

  final double symbolSize;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = context.elokentColors;
    final wordmarkColor = isDark
        ? palette.text
        : ElokentColors.lightBrandStrong;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        EloMascot(size: symbolSize),
        SizedBox(width: symbolSize * 0.25),
        Text(
          'elokent',
          style: TextStyle(
            fontFamily: ElokentTheme.displayFontFamily,
            fontSize: symbolSize * 0.62,
            height: 1.0,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.04 * (symbolSize * 0.62),
            color: wordmarkColor,
          ),
        ),
      ],
    );
  }
}

class _EloPainter extends CustomPainter {
  const _EloPainter({
    required this.expression,
    required this.blinkProgress,
  });

  final EloExpression expression;
  final double blinkProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 160.0;
    canvas.save();
    canvas.scale(scale, scale);

    final fillBlue = Paint()
      ..color = ElokentColors.lightBrand
      ..style = PaintingStyle.fill;

    final strokeDeep = Paint()
      ..color = ElokentColors.lightBrandStrong
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    // Queue de bulle de conversation
    final tailPath = Path()
      ..moveTo(32, 131)
      ..lineTo(24, 148)
      ..lineTo(52, 141)
      ..close();
    canvas.drawPath(tailPath, fillBlue);
    canvas.drawPath(tailPath, strokeDeep);

    // Oreilles arrondies
    final leftEar = Path()
      ..moveTo(51, 38)
      ..quadraticBezierTo(32, 14, 23, 31)
      ..quadraticBezierTo(16, 45, 32, 53);
    final rightEar = Path()
      ..moveTo(110, 38)
      ..quadraticBezierTo(130, 14, 139, 31)
      ..quadraticBezierTo(146, 45, 128, 53);
    canvas.drawPath(leftEar, fillBlue);
    canvas.drawPath(leftEar, strokeDeep);
    canvas.drawPath(rightEar, fillBlue);
    canvas.drawPath(rightEar, strokeDeep);

    // Corps bulle
    final bodyPath = Path()
      ..moveTo(39, 37)
      ..quadraticBezierTo(79, 8, 121, 37)
      ..quadraticBezierTo(147, 55, 144, 91)
      ..quadraticBezierTo(142, 120, 113, 135)
      ..quadraticBezierTo(81, 150, 47, 132)
      ..quadraticBezierTo(21, 117, 20, 84)
      ..quadraticBezierTo(20, 55, 39, 37)
      ..close();
    canvas.drawPath(bodyPath, fillBlue);
    canvas.drawPath(bodyPath, strokeDeep);

    // Yeux expressifs
    final whiteFill = Paint()..color = Colors.white;
    final pupilFill = Paint()..color = const Color(0xFF26253B);

    final closedEye = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.5
      ..strokeCap = StrokeCap.round;
    for (final (center, pupil, right) in [
      (61.0, 63.0, false),
      (100.0, 98.0, true),
    ]) {
      final closed =
          expression == EloExpression.calm ||
          expression == EloExpression.celebrating ||
          (expression == EloExpression.wink && right);
      if (closed) {
        final curve = expression == EloExpression.calm ? 88.0 : 68.0;
        canvas.drawPath(
          Path()
            ..moveTo(center - 12, 78)
            ..quadraticBezierTo(center, curve, center + 12, 78),
          closedEye,
        );
      } else if (blinkProgress >= 0.72) {
        canvas.drawPath(
          Path()
            ..moveTo(center - 11, 78)
            ..quadraticBezierTo(center, 83, center + 11, 78),
          closedEye,
        );
      } else {
        final eyeOpen = (1.0 - blinkProgress * 0.85).clamp(0.18, 1.0);
        final eyeHeight = 30.0 * eyeOpen;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(center, 77),
            width: 22,
            height: eyeHeight,
          ),
          whiteFill,
        );
        final dy = expression == EloExpression.encouraging ? -2.0 : 0.0;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(pupil, 79 + dy * eyeOpen),
            width: 10,
            height: (10 * eyeOpen).clamp(3.0, 10.0),
          ),
          pupilFill,
        );
      }
    }

    // Joues orange chaleureuses
    final cheekPaint = Paint()..color = ElokentColors.lightAccent;
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(48, 99), width: 16, height: 8),
      cheekPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(113, 99), width: 16, height: 8),
      cheekPaint,
    );

    // Sourire blanc
    final smilePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round;
    final smilePath = Path()
      ..moveTo(63, 105)
      ..quadraticBezierTo(
        80,
        expression == EloExpression.encouraging ? 125 : 121,
        97,
        105,
      );
    if (expression == EloExpression.celebrating) {
      canvas.drawPath(
        Path()
          ..moveTo(63, 100)
          ..lineTo(97, 100)
          ..quadraticBezierTo(80, 139, 63, 100)
          ..close(),
        pupilFill,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(70, 100, 20, 5),
          const Radius.circular(2),
        ),
        whiteFill,
      );
    } else {
      canvas.drawPath(smilePath, smilePaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _EloPainter oldDelegate) =>
      oldDelegate.expression != expression ||
      oldDelegate.blinkProgress != blinkProgress;
}
