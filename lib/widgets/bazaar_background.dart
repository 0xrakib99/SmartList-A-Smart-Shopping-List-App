import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Decorative bazaar background: a faint repeating pattern of আলু, বেগুন,
/// টমেটো, গাজর, শাক and shopping bags behind every screen.
/// Kept very light so text stays easy to read.
class BazaarBackground extends StatelessWidget {
  const BazaarBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: dark
              ? const [Color(0xFF0E1512), Color(0xFF122019)]
              : const [Color(0xFFF4FAF3), Color(0xFFEAF5EC)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: CustomPaint(
        painter: _BazaarPatternPainter(dark: dark),
        child: child,
      ),
    );
  }
}

class _BazaarPatternPainter extends CustomPainter {
  const _BazaarPatternPainter({required this.dark});

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final alpha = dark ? 0.10 : 0.08;
    Paint fill(Color c) => Paint()..color = c.withValues(alpha: alpha);

    const spacing = 132.0;
    var row = 0;
    for (var y = 36.0; y < size.height + spacing; y += spacing, row++) {
      var col = 0;
      for (var x = (row.isOdd ? spacing / 2 : 24.0);
          x < size.width + spacing;
          x += spacing, col++) {
        final center = Offset(x, y);
        switch ((row * 3 + col) % 6) {
          case 0: // আলু potato
            canvas.save();
            canvas.translate(center.dx, center.dy);
            canvas.rotate(0.4);
            canvas.drawOval(
              Rect.fromCenter(center: Offset.zero, width: 44, height: 34),
              fill(const Color(0xFFB07D3C)),
            );
            canvas.restore();
          case 1: // বেগুন brinjal
            canvas.save();
            canvas.translate(center.dx, center.dy);
            canvas.rotate(-0.35);
            canvas.drawOval(
              Rect.fromCenter(center: Offset.zero, width: 30, height: 52),
              fill(const Color(0xFF6A1B9A)),
            );
            canvas.drawOval(
              Rect.fromCenter(
                center: const Offset(0, -24),
                width: 28,
                height: 16,
              ),
              fill(const Color(0xFF2E7D32)),
            );
            canvas.restore();
          case 2: // টমেটো tomato
            canvas.drawCircle(center, 21, fill(const Color(0xFFE53935)));
            canvas.drawCircle(
              center + const Offset(0, -19),
              8,
              fill(const Color(0xFF2E7D32)),
            );
          case 3: // গাজর carrot
            canvas.save();
            canvas.translate(center.dx, center.dy);
            canvas.rotate(0.5);
            final carrot = Path()
              ..moveTo(-11, -22)
              ..lineTo(11, -22)
              ..lineTo(0, 30)
              ..close();
            canvas.drawPath(carrot, fill(const Color(0xFFEF6C00)));
            canvas.drawOval(
              Rect.fromCenter(
                center: const Offset(0, -28),
                width: 14,
                height: 20,
              ),
              fill(const Color(0xFF43A047)),
            );
            canvas.restore();
          case 4: // শাক leaf
            canvas.save();
            canvas.translate(center.dx, center.dy);
            canvas.rotate(-0.6);
            canvas.drawOval(
              Rect.fromCenter(center: Offset.zero, width: 26, height: 52),
              fill(const Color(0xFF43A047)),
            );
            canvas.restore();
          default: // shopping bag outline
            final bag = Path()
              ..moveTo(center.dx - 24, center.dy - 12)
              ..lineTo(center.dx + 24, center.dy - 12)
              ..lineTo(center.dx + 19, center.dy + 28)
              ..lineTo(center.dx - 19, center.dy + 28)
              ..close();
            canvas.drawPath(bag, fill(const Color(0xFF00897B)));
            final handle = Paint()
              ..color = const Color(0xFF00897B).withValues(alpha: alpha)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 5
              ..strokeCap = StrokeCap.round;
            canvas.drawArc(
              Rect.fromCenter(
                center: center + const Offset(0, -10),
                width: 30,
                height: 26,
              ),
              math.pi,
              math.pi,
              false,
              handle,
            );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BazaarPatternPainter oldDelegate) =>
      oldDelegate.dark != dark;
}
