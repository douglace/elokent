import 'package:flutter/material.dart';

import '../theme/elokent_theme.dart';

/// Expressions recommandées pour Élo (`docs/CHARTE_GRAPHIQUE.md` §3).
enum EloExpression {
  neutral,
  encouraging,
  calm,
}

/// Symbole vectoriel natif de la mascotte Élo, fidèle au master `docs/elo-logo.svg`.
class EloMascot extends StatelessWidget {
  const EloMascot({
    super.key,
    this.size = 48,
    this.expression = EloExpression.neutral,
    this.semanticLabel = 'Élo, mascotte Elokent',
  });

  final double size;
  final EloExpression expression;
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
          painter: _EloPainter(expression: expression),
        ),
      ),
    );
  }
}

/// Verrouillage horizontal officiel : Élo à gauche + logotype `elokent` en Fredoka 700.
class ElokentLogoLockup extends StatelessWidget {
  const ElokentLogoLockup({
    super.key,
    this.symbolSize = 40,
  });

  final double symbolSize;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = context.elokentColors;
    final wordmarkColor = isDark ? palette.text : ElokentColors.lightBrandStrong;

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
  const _EloPainter({required this.expression});

  final EloExpression expression;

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

    if (expression == EloExpression.calm) {
      final calmEye = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5
        ..strokeCap = StrokeCap.round;
      final leftArc = Path()
        ..moveTo(49, 78)
        ..quadraticBezierTo(61, 68, 73, 78);
      final rightArc = Path()
        ..moveTo(88, 78)
        ..quadraticBezierTo(100, 68, 112, 78);
      canvas.drawPath(leftArc, calmEye);
      canvas.drawPath(rightArc, calmEye);
    } else {
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(61, 77), width: 22, height: 30),
        whiteFill,
      );
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(100, 77), width: 22, height: 30),
        whiteFill,
      );
      final dy = expression == EloExpression.encouraging ? -2.0 : 0.0;
      canvas.drawCircle(Offset(63, 79 + dy), 5, pupilFill);
      canvas.drawCircle(Offset(98, 79 + dy), 5, pupilFill);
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
    canvas.drawPath(smilePath, smilePaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _EloPainter oldDelegate) =>
      oldDelegate.expression != expression;
}
