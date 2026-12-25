import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_motion.dart';

/// Decorative journey: a dashed route that draws itself across layered hills
/// until it reaches a map pin. Static when "reduce motion" is on.
class RouteIllustration extends StatelessWidget {
  const RouteIllustration({super.key, this.height = 132});

  final double height;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: reduceMotion ? 1 : 0, end: 1),
          // Ambient entrance, longer than the UI motion tokens on purpose.
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 1400),
          curve: AppMotion.curve,
          builder: (context, progress, _) =>
              CustomPaint(painter: _RoutePainter(progress)),
        ),
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  const _RoutePainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Sun with a halo.
    final sun = Offset(w * 0.24, h * 0.30);
    canvas
      ..drawCircle(sun, h * 0.24, Paint()..color = const Color(0x26FFFFFF))
      ..drawCircle(sun, h * 0.14, Paint()..color = AppColors.accent);

    // Hills, back to front. They bleed past the header padding to the screen
    // edges and fade out at the bottom, so no straight edge is visible.
    const bleed = AppSpacing.lg;
    final back = Path()
      ..moveTo(-bleed, h * 0.72)
      ..quadraticBezierTo(w * 0.22, h * 0.36, w * 0.48, h * 0.68)
      ..quadraticBezierTo(w * 0.74, h * 0.30, w + bleed, h * 0.62)
      ..lineTo(w + bleed, h)
      ..lineTo(-bleed, h)
      ..close();
    final front = Path()
      ..moveTo(-bleed, h * 0.90)
      ..quadraticBezierTo(w * 0.30, h * 0.62, w * 0.60, h * 0.86)
      ..quadraticBezierTo(w * 0.82, h * 1.02, w + bleed, h * 0.80)
      ..lineTo(w + bleed, h)
      ..lineTo(-bleed, h)
      ..close();
    canvas
      ..drawPath(back, _hillPaint(size, const Color(0x33FFFFFF)))
      ..drawPath(front, _hillPaint(size, const Color(0x4DFFFFFF)));

    // Route.
    final start = Offset(w * 0.08, h * 0.88);
    final end = Offset(w * 0.84, h * 0.46);
    final route = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(w * 0.36, h * 0.40, w * 0.44, h * 1.10, w * 0.62, h * 0.72)
      ..quadraticBezierTo(w * 0.70, h * 0.52, end.dx, end.dy);
    final stroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (final PathMetric metric in route.computeMetrics()) {
      final drawn = metric.length * progress;
      for (var d = 0.0; d < drawn; d += 14) {
        canvas.drawPath(
          metric.extractPath(d, (d + 7).clamp(0, drawn).toDouble()),
          stroke,
        );
      }
    }
    canvas.drawCircle(start, 6, Paint()..color = Colors.white);

    // The pin drops in during the last 30 % of the animation.
    final pin = ((progress - 0.7) / 0.3).clamp(0.0, 1.0);
    if (pin > 0) _paintPin(canvas, end.translate(0, -12 * (1 - pin)), pin);
  }

  Paint _hillPaint(Size size, Color color) => Paint()
    ..shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [color, color.withValues(alpha: 0)],
      stops: const [0.4, 1],
    ).createShader(Offset.zero & size);

  void _paintPin(Canvas canvas, Offset tip, double opacity) {
    const r = 15.0;
    final center = tip.translate(0, -r * 1.7);
    final body = Path()
      ..moveTo(tip.dx, tip.dy)
      ..quadraticBezierTo(
        center.dx - r * 1.1,
        center.dy + r,
        center.dx - r,
        center.dy,
      )
      ..arcToPoint(
        Offset(center.dx + r, center.dy),
        radius: const Radius.circular(r),
      )
      ..quadraticBezierTo(center.dx + r * 1.1, center.dy + r, tip.dx, tip.dy);
    canvas
      ..drawPath(body, Paint()..color = Colors.white.withValues(alpha: opacity))
      ..drawCircle(
        center,
        r * 0.42,
        Paint()..color = AppColors.primary.withValues(alpha: opacity),
      );
  }

  @override
  bool shouldRepaint(_RoutePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
