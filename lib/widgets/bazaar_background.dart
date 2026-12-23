import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/bazaar_theme.dart';

/// Animated bazaar background: the selected market item (আলু, বেগুন, মাছ…)
/// drawn large and recognisable, gently floating behind every screen.
/// Shapes stay soft so text on cards remains easy to read.
class BazaarBackground extends StatefulWidget {
  const BazaarBackground({super.key, required this.theme, required this.child});

  final BazaarTheme theme;
  final Widget child;

  @override
  State<BazaarBackground> createState() => _BazaarBackgroundState();
}

class _BazaarBackgroundState extends State<BazaarBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final theme = widget.theme;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: dark
              ? [theme.darkTop, theme.darkBottom]
              : [theme.lightTop, theme.lightBottom],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => CustomPaint(
          painter: BazaarThemePainter(
            theme: theme,
            dark: dark,
            progress: _controller.value,
          ),
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}

/// Paints one bazaar item in a floating pattern. Also used (progress 0)
/// for the Settings picker previews, so the preview shows the real theme.
class BazaarThemePainter extends CustomPainter {
  const BazaarThemePainter({
    required this.theme,
    required this.dark,
    this.progress = 0,
    this.preview = false,
  });

  final BazaarTheme theme;
  final bool dark;
  final double progress;
  final bool preview;

  @override
  void paint(Canvas canvas, Size size) {
    final alpha = preview ? 0.85 : (dark ? 0.20 : 0.17);
    final spacing = preview ? 64.0 : 148.0;
    final scale = preview ? 0.62 : 1.0;
    var row = 0;
    for (var y = spacing * 0.45; y < size.height + spacing; y += spacing, row++) {
      var col = 0;
      for (var x = (row.isOdd ? spacing * 0.75 : spacing * 0.3);
          x < size.width + spacing;
          x += spacing, col++) {
        final phase = (row * 1.7 + col * 2.3) % (math.pi * 2);
        final float = preview
            ? 0.0
            : math.sin(progress * math.pi * 2 + phase) * 9;
        final sway = preview
            ? 0.0
            : math.cos(progress * math.pi * 2 + phase) * 5;
        canvas.save();
        canvas.translate(x + sway, y + float);
        canvas.scale(scale);
        canvas.rotate(preview ? -0.12 : math.sin(phase) * 0.22);
        _drawItem(canvas, alpha);
        canvas.restore();
      }
    }
  }

  Paint _fill(Color c, double alpha) =>
      Paint()..color = c.withValues(alpha: alpha);
  Paint _stroke(Color c, double alpha, double width) => Paint()
    ..color = c.withValues(alpha: alpha)
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round;

  void _drawItem(Canvas canvas, double a) {
    final main = _fill(theme.color, a);
    final accent = _fill(theme.accent, a);
    switch (theme.id) {
      case 'alu': // potato with spots
        canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: 74, height: 56), main);
        for (final p in const [Offset(-18, -8), Offset(10, 6), Offset(20, -14), Offset(-4, 16)]) {
          canvas.drawCircle(p, 4, accent);
        }
      case 'begun': // brinjal
        canvas.drawOval(
            Rect.fromCenter(center: const Offset(0, 8), width: 48, height: 84), main);
        canvas.drawOval(
            Rect.fromCenter(center: const Offset(0, -34), width: 44, height: 24), accent);
        canvas.drawRect(Rect.fromLTWH(-3, -52, 6, 16), accent);
      case 'tomato':
        canvas.drawCircle(Offset.zero, 34, main);
        canvas.drawOval(
            Rect.fromCenter(center: const Offset(0, -32), width: 34, height: 16), accent);
        canvas.drawRect(Rect.fromLTWH(-3, -48, 6, 14), accent);
      case 'gajor': // carrot
        final carrot = Path()
          ..moveTo(-18, -24)
          ..lineTo(18, -24)
          ..lineTo(0, 48)
          ..close();
        canvas.drawPath(carrot, main);
        for (final dx in const [-12.0, 0.0, 12.0]) {
          canvas.drawOval(
              Rect.fromCenter(center: Offset(dx, -38), width: 13, height: 30), accent);
        }
      case 'morich': // chili curve
        final chili = Path()
          ..moveTo(-8, -34)
          ..quadraticBezierTo(34, -6, 22, 34)
          ..quadraticBezierTo(18, 48, 4, 44)
          ..quadraticBezierTo(16, 6, -20, -20)
          ..close();
        canvas.drawPath(chili, main);
        canvas.drawOval(
            Rect.fromCenter(center: const Offset(-12, -34), width: 30, height: 16), accent);
      case 'peyaj': // onion rings
        canvas.drawCircle(const Offset(0, 6), 34, main);
        canvas.drawCircle(const Offset(0, 6), 23, _stroke(theme.accent, a, 4));
        canvas.drawCircle(const Offset(0, 6), 12, _stroke(theme.accent, a, 4));
        final sprout = Path()
          ..moveTo(0, -28)
          ..quadraticBezierTo(4, -46, 14, -52);
        canvas.drawPath(sprout, _stroke(theme.accent, a, 6));
      case 'mach': // fish
        final body = Path()
          ..moveTo(-42, 0)
          ..quadraticBezierTo(-8, -30, 26, 0)
          ..quadraticBezierTo(-8, 30, -42, 0)
          ..close();
        canvas.drawPath(body, main);
        final tail = Path()
          ..moveTo(24, 0)
          ..lineTo(46, -22)
          ..lineTo(46, 22)
          ..close();
        canvas.drawPath(tail, accent);
        canvas.drawCircle(const Offset(-24, -6), 5, _fill(Colors.white, a));
      case 'dim': // egg with yolk
        canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: 56, height: 72),
            _fill(Colors.white, a));
        canvas.drawCircle(const Offset(0, 6), 17, main);
      case 'dudh': // milk bottle
        final bottle = Path()
          ..moveTo(-14, -44)
          ..lineTo(14, -44)
          ..lineTo(14, -26)
          ..quadraticBezierTo(26, -14, 26, 4)
          ..lineTo(26, 44)
          ..lineTo(-26, 44)
          ..lineTo(-26, 4)
          ..quadraticBezierTo(-26, -14, -14, -26)
          ..close();
        canvas.drawPath(bottle, _fill(Colors.white, a));
        canvas.drawRect(Rect.fromLTWH(-16, -52, 32, 12), main);
        canvas.drawRect(Rect.fromLTWH(-26, 8, 52, 20), main);
      case 'fol': // apple
        canvas.drawCircle(const Offset(-15, 8), 26, main);
        canvas.drawCircle(const Offset(15, 8), 26, main);
        canvas.drawRect(Rect.fromLTWH(-3, -34, 6, 20), _fill(const Color(0xFF6D4C2F), a));
        canvas.drawOval(
            Rect.fromCenter(center: const Offset(16, -32), width: 30, height: 15), accent);
      case 'bag': // bazaar bag with vegetables
        canvas.drawCircle(const Offset(-18, -30), 16, _fill(const Color(0xFFE53935), a));
        canvas.drawOval(
            Rect.fromCenter(center: const Offset(14, -34), width: 24, height: 38),
            _fill(const Color(0xFF6A1B9A), a));
        canvas.drawOval(
            Rect.fromCenter(center: const Offset(-2, -40), width: 20, height: 34),
            _fill(const Color(0xFF43A047), a));
        final bag = Path()
          ..moveTo(-38, -16)
          ..lineTo(38, -16)
          ..lineTo(30, 46)
          ..lineTo(-30, 46)
          ..close();
        canvas.drawPath(bag, main);
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(0, -14), width: 44, height: 36),
          math.pi, math.pi, false, _stroke(theme.color, a, 7),
        );
      case 'shak': // leafy greens bunch
        for (final dx in const [-22.0, 0.0, 22.0]) {
          canvas.save();
          canvas.translate(dx, 0);
          canvas.rotate(dx / 90);
          canvas.drawOval(
              Rect.fromCenter(center: const Offset(0, -8), width: 30, height: 72), main);
          canvas.restore();
        }
        canvas.drawRect(Rect.fromLTWH(-24, 26, 48, 10), accent);
      case 'lebu': // lemon slice
        canvas.drawCircle(Offset.zero, 34, main);
        canvas.drawCircle(Offset.zero, 27, _fill(Colors.white, a));
        for (var i = 0; i < 6; i++) {
          final angle = i * math.pi / 3;
          canvas.drawLine(Offset.zero,
              Offset(math.cos(angle) * 26, math.sin(angle) * 26),
              _stroke(theme.color, a, 5));
        }
        canvas.drawOval(
            Rect.fromCenter(center: const Offset(24, -34), width: 28, height: 14), accent);
      case 'ruti': // bread loaf
        final loaf = Path()
          ..moveTo(-40, 30)
          ..lineTo(-40, -2)
          ..quadraticBezierTo(-40, -36, 0, -36)
          ..quadraticBezierTo(40, -36, 40, -2)
          ..lineTo(40, 30)
          ..close();
        canvas.drawPath(loaf, main);
        for (final dx in const [-20.0, 0.0, 20.0]) {
          canvas.drawLine(Offset(dx - 7, -22), Offset(dx + 7, -12),
              _stroke(theme.accent, a, 6));
        }
      default: // cha tea cup
        final cup = Path()
          ..moveTo(-34, -14)
          ..lineTo(30, -14)
          ..lineTo(24, 30)
          ..lineTo(-28, 30)
          ..close();
        canvas.drawPath(cup, _fill(Colors.white, a));
        canvas.drawRect(Rect.fromLTWH(-34, -14, 64, 12), main);
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(38, 6), width: 30, height: 34),
          -math.pi / 2, math.pi, false, _stroke(Colors.white, a, 7),
        );
        for (final dx in const [-16.0, 4.0]) {
          final steam = Path()
            ..moveTo(dx, -26)
            ..quadraticBezierTo(dx + 8, -38, dx, -50);
          canvas.drawPath(steam, _stroke(theme.accent, a, 5));
        }
    }
  }

  @override
  bool shouldRepaint(covariant BazaarThemePainter oldDelegate) =>
      oldDelegate.theme != theme ||
      oldDelegate.dark != dark ||
      oldDelegate.progress != progress ||
      oldDelegate.preview != preview;
}
