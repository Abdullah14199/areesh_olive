import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Hand-drawn olive-oil bottle used as product artwork until real
/// photos are uploaded (set `imageUrl` on the product in Firestore).
class BottleArt extends StatelessWidget {
  const BottleArt({super.key, required this.oilColor, this.label, this.fill = .72});

  final Color oilColor;
  final String? label;

  /// 0..1 — how full the bottle looks.
  final double fill;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: .42,
      child: CustomPaint(
        painter: _BottlePainter(oilColor: oilColor, fill: fill),
        child: label == null
            ? null
            : Align(
                alignment: const Alignment(0, .35),
                child: FractionallySizedBox(
                  widthFactor: .62,
                  child: FittedBox(
                    child: Text(
                      label!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.oliveDark,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .5,
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _BottlePainter extends CustomPainter {
  _BottlePainter({required this.oilColor, required this.fill});
  final Color oilColor;
  final double fill;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;

    // Bottle silhouette: cap, neck, shoulders, body.
    final body = Path()
      ..moveTo(w * .38, h * .12)
      ..lineTo(w * .38, h * .26)
      ..cubicTo(w * .38, h * .32, w * .08, h * .34, w * .08, h * .42)
      ..lineTo(w * .08, h * .94)
      ..quadraticBezierTo(w * .08, h, w * .16, h)
      ..lineTo(w * .84, h)
      ..quadraticBezierTo(w * .92, h, w * .92, h * .94)
      ..lineTo(w * .92, h * .42)
      ..cubicTo(w * .92, h * .34, w * .62, h * .32, w * .62, h * .26)
      ..lineTo(w * .62, h * .12)
      ..close();

    // Soft shadow
    canvas.drawPath(
      body.shift(Offset(w * .03, h * .012)),
      Paint()
        ..color = Colors.black.withValues(alpha: .18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // Dark glass
    canvas.drawPath(
      body,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Color.lerp(AppColors.oliveDark, Colors.black, .35)!,
            AppColors.oliveDark,
            Color.lerp(AppColors.oliveDark, Colors.black, .5)!,
          ],
          stops: const [0, .45, 1],
        ).createShader(Offset.zero & size),
    );

    // Oil inside
    canvas.save();
    canvas.clipPath(body);
    final oilTop = h * (1 - fill);
    canvas.drawRect(
      Rect.fromLTRB(0, oilTop, w, h),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [oilColor.withValues(alpha: .95), Color.lerp(oilColor, AppColors.oliveDark, .45)!],
        ).createShader(Rect.fromLTRB(0, oilTop, w, h)),
    );
    // Glass highlight
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .16, h * .44, w * .07, h * .48),
        Radius.circular(w * .04),
      ),
      Paint()..color = Colors.white.withValues(alpha: .28),
    );
    canvas.restore();

    // Label
    final label = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * .14, h * .56, w * .72, h * .26),
      Radius.circular(w * .05),
    );
    canvas.drawRRect(label, Paint()..color = AppColors.sand);
    canvas.drawRRect(
      label.deflate(w * .025),
      Paint()
        ..color = AppColors.gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * .012,
    );
    // Olive leaf on label
    final leaf = Path()
      ..moveTo(w * .42, h * .615)
      ..quadraticBezierTo(w * .5, h * .585, w * .58, h * .615)
      ..quadraticBezierTo(w * .5, h * .645, w * .42, h * .615);
    canvas.drawPath(leaf, Paint()..color = AppColors.olive);

    // Cap
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .34, 0, w * .32, h * .13),
        Radius.circular(w * .04),
      ),
      Paint()
        ..shader = const LinearGradient(colors: [AppColors.gold, AppColors.goldLight, AppColors.gold])
            .createShader(Rect.fromLTWH(w * .34, 0, w * .32, h * .13)),
    );
  }

  @override
  bool shouldRepaint(_BottlePainter old) => old.oilColor != oilColor || old.fill != fill;
}

/// Decorative olive branch drawn behind hero sections.
class OliveBranchPainter extends CustomPainter {
  OliveBranchPainter({required this.color, this.leaves = 7});
  final Color color;
  final int leaves;

  @override
  void paint(Canvas canvas, Size size) {
    final stem = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    final p = Path()
      ..moveTo(0, size.height)
      ..quadraticBezierTo(size.width * .45, size.height * .55, size.width, 0);
    canvas.drawPath(p, stem);

    final leafPaint = Paint()..color = color;
    for (final metric in p.computeMetrics()) {
      for (var i = 1; i <= leaves; i++) {
        final tan = metric.getTangentForOffset(metric.length * i / (leaves + 1));
        if (tan == null) continue;
        canvas.save();
        canvas.translate(tan.position.dx, tan.position.dy);
        canvas.rotate(-tan.angle + (i.isEven ? .9 : -.9));
        final len = size.shortestSide * .16;
        final leaf = Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(len * .5, -len * .22, len, 0)
          ..quadraticBezierTo(len * .5, len * .22, 0, 0);
        canvas.drawPath(leaf, leafPaint);
        canvas.restore();
      }
    }
    // A few olives
    final olive = Paint()..color = color.withValues(alpha: .9);
    canvas.drawOval(
        Rect.fromCenter(center: Offset(size.width * .55, size.height * .5), width: 14, height: 18), olive);
    canvas.drawOval(
        Rect.fromCenter(center: Offset(size.width * .3, size.height * .78), width: 12, height: 16), olive);
  }

  @override
  bool shouldRepaint(OliveBranchPainter old) => old.color != color;
}
