import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Shopping-bag illustration: a bazaar bag full of vegetables
/// (আলু, বেগুন, টমেটো, গাজর, শাক) drawn with shapes, no image asset needed.
class BazaarBagArt extends StatelessWidget {
  const BazaarBagArt({super.key, this.size = 120});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _BazaarBagPainter()),
    );
  }
}

/// Header card with the bazaar bag art and a short line of text.
class BazaarBagHeader extends StatelessWidget {
  const BazaarBagHeader({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            scheme.primaryContainer,
            scheme.tertiaryContainer,
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: compact ? 8 : 12,
      ),
      child: Row(
        children: [
          BazaarBagArt(size: compact ? 84 : 112),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'bazaar_bag_title'.tr,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text('bazaar_bag_sub'.tr),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BazaarBagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    Paint fill(Color c) => Paint()..color = c;

    // ---- Vegetables peeking out of the bag ----
    // Leafy greens (শাক) behind.
    final leaf = fill(const Color(0xFF43A047));
    for (final (cx, cy, r, tilt) in [
      (0.30, 0.30, 0.13, -0.5),
      (0.50, 0.24, 0.15, 0.0),
      (0.70, 0.30, 0.13, 0.5),
    ]) {
      canvas.save();
      canvas.translate(w * cx, h * cy);
      canvas.rotate(tilt);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: w * r,
          height: h * r * 1.9,
        ),
        leaf,
      );
      canvas.restore();
    }
    // Carrot (গাজর) on the right.
    canvas.save();
    canvas.translate(w * 0.74, h * 0.38);
    canvas.rotate(0.45);
    final carrot = Path()
      ..moveTo(-w * 0.045, 0)
      ..lineTo(w * 0.045, 0)
      ..lineTo(0, h * 0.24)
      ..close();
    canvas.drawPath(carrot, fill(const Color(0xFFEF6C00)));
    canvas.restore();
    // Brinjal (বেগুন) purple body with green cap, left.
    canvas.save();
    canvas.translate(w * 0.27, h * 0.42);
    canvas.rotate(-0.35);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: w * 0.17, height: h * 0.30),
      fill(const Color(0xFF6A1B9A)),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, -h * 0.14),
        width: w * 0.15,
        height: h * 0.09,
      ),
      fill(const Color(0xFF2E7D32)),
    );
    canvas.restore();
    // Tomato (টমেটো) centre.
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.40),
      w * 0.095,
      fill(const Color(0xFFE53935)),
    );
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.325),
      w * 0.035,
      fill(const Color(0xFF2E7D32)),
    );
    // Potato (আলু) right of tomato.
    canvas.save();
    canvas.translate(w * 0.65, h * 0.44);
    canvas.rotate(0.3);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: w * 0.16, height: h * 0.13),
      fill(const Color(0xFFC89B5A)),
    );
    canvas.restore();

    // ---- Bag ----
    final bagTop = h * 0.48;
    final bag = Path()
      ..moveTo(w * 0.16, bagTop)
      ..lineTo(w * 0.84, bagTop)
      ..lineTo(w * 0.78, h * 0.94)
      ..quadraticBezierTo(w * 0.50, h * 0.99, w * 0.22, h * 0.94)
      ..close();
    canvas.drawPath(bag, fill(const Color(0xFF00897B)));
    // Bag rim stripe.
    canvas.drawRect(
      Rect.fromLTRB(w * 0.16, bagTop, w * 0.84, bagTop + h * 0.055),
      fill(const Color(0xFF00695C)),
    );
    // Handles.
    final handle = Paint()
      ..color = const Color(0xFF004D40)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2.5, w * 0.035)
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.50, bagTop + h * 0.02),
        width: w * 0.42,
        height: h * 0.30,
      ),
      math.pi,
      math.pi,
      false,
      handle,
    );
    // Bag pocket label with a leaf.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.74),
          width: w * 0.34,
          height: h * 0.20,
        ),
        Radius.circular(w * 0.05),
      ),
      fill(Colors.white.withValues(alpha: 0.92)),
    );
    canvas.save();
    canvas.translate(w * 0.50, h * 0.74);
    canvas.rotate(-0.6);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: w * 0.10, height: h * 0.16),
      fill(const Color(0xFF43A047)),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
