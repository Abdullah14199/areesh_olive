import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// What sits behind the mark.
enum BrandBackground {
  /// Transparent — just the drop and leaves.
  none,

  /// Olive disc (in-app logo).
  circle,

  /// Full-bleed olive square (app icons; the OS applies its own mask).
  square,
}

/// The Areesh Olive mark: a golden drop of oil sprouting two olive leaves.
///
/// Drawn in code so it stays crisp at every size. The same painter renders the
/// in-app logo and, via `tool/render_brand_icons_test.dart`, the app icons and
/// favicon, so they always match.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 38, this.background = BrandBackground.circle});
  final double size;
  final BrandBackground background;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: BrandMarkPainter(background: background)),
      );
}

class BrandMarkPainter extends CustomPainter {
  const BrandMarkPainter({this.background = BrandBackground.circle, this.scale = 1});

  final BrandBackground background;

  /// Size of the drop + leaves relative to the canvas (for icon safe zones).
  final double scale;

  static const _dropTop = Color(0xFFF3DC8C);
  static const _dropBottom = Color(0xFFB98F18);
  static const _leafLight = Color(0xFFD3E39A);
  static const _leafDark = Color(0xFF9DB55A);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final rect = Offset.zero & Size.square(s);

    // ---- background ----
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.oliveDark, AppColors.olive],
      ).createShader(rect);
    switch (background) {
      case BrandBackground.none:
        break;
      case BrandBackground.circle:
        canvas.drawCircle(rect.center, s / 2, bgPaint);
      case BrandBackground.square:
        canvas.drawRect(rect, bgPaint);
        // Soft glow behind the drop.
        canvas.drawCircle(
          rect.center.translate(0, s * .06),
          s * .42,
          Paint()
            ..shader = RadialGradient(colors: [
              AppColors.goldLight.withValues(alpha: .18),
              AppColors.goldLight.withValues(alpha: 0),
            ]).createShader(Rect.fromCircle(center: rect.center, radius: s * .42)),
        );
    }

    // Everything below is drawn in a 0..1 box, scaled around the centre.
    canvas
      ..save()
      ..translate(s / 2, s / 2)
      ..scale(s * scale)
      // The artwork spans x .10–.77 / y .07–.86: shift it to the optical centre.
      ..translate(-.435, -.47);

    // ---- olive branch curving up the left side ----
    const p0 = Offset(.30, .86), c = Offset(.07, .52), p2 = Offset(.36, .14);
    Offset at(double t) => p0 * ((1 - t) * (1 - t)) + c * (2 * (1 - t) * t) + p2 * (t * t);
    Offset tangent(double t) {
      final d = (c - p0) * (2 * (1 - t)) + (p2 - c) * (2 * t);
      return d / d.distance;
    }

    canvas.drawPath(
      Path()
        ..moveTo(p0.dx, p0.dy)
        ..quadraticBezierTo(c.dx, c.dy, p2.dx, p2.dy),
      Paint()
        ..color = _leafDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = .016
        ..strokeCap = StrokeCap.round,
    );
    // Narrow olive leaves, alternating sides, pointing towards the tip.
    const leaves = [(.14, 1.0), (.30, -1.0), (.46, 1.0), (.62, -1.0), (.78, 1.0)];
    for (final (t, side) in leaves) {
      final base = at(t);
      final dir = tangent(t);
      final out = Offset(-dir.dy, dir.dx) * side;
      final tipDir = (dir * .55 + out * .85);
      _leaf(canvas, base: base, tip: base + tipDir / tipDir.distance * .17, width: .032);
    }
    // Final leaf at the end of the branch.
    _leaf(canvas, base: p2, tip: p2 + tangent(1) * .16, width: .032);
    // Two olives on the inner side, between the branch and the drop.
    for (final t in const [.22, .70]) {
      final dir = tangent(t);
      final pos = at(t) + Offset(-dir.dy, dir.dx) * .05;
      _olive(canvas, pos, math.atan2(dir.dy, dir.dx));
    }

    // ---- drop ----
    final drop = Path()
      ..moveTo(.58, .17)
      ..cubicTo(.64, .32, .77, .45, .77, .61)
      ..arcToPoint(const Offset(.39, .61), radius: const Radius.circular(.19))
      ..cubicTo(.39, .45, .52, .32, .58, .17)
      ..close();
    final dropRect = drop.getBounds();
    canvas
      ..drawShadow(drop, Colors.black, .02, false)
      ..drawPath(
        drop,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_dropTop, AppColors.gold, _dropBottom],
            stops: [0, .55, 1],
          ).createShader(dropRect),
      );

    // Highlight.
    canvas
      ..save()
      ..translate(.495, .57)
      ..rotate(-.35)
      ..drawOval(
        Rect.fromCenter(center: Offset.zero, width: .06, height: .14),
        Paint()..color = Colors.white.withValues(alpha: .38),
      )
      ..restore()
      ..drawCircle(const Offset(.51, .70), .015, Paint()..color = Colors.white.withValues(alpha: .3));

    canvas.restore();
  }

  void _olive(Canvas canvas, Offset center, double angle) {
    final r = Rect.fromCenter(center: Offset.zero, width: .082, height: .056);
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(angle)
      ..drawOval(
        r,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-.4, -.5),
            colors: [Color(0xFFB6CB5A), Color(0xFF66801F)],
          ).createShader(r),
      )
      ..drawCircle(const Offset(-.012, -.01), .007, Paint()..color = Colors.white.withValues(alpha: .45))
      ..restore();
  }

  void _leaf(Canvas canvas, {required Offset base, required Offset tip, required double width}) {
    final mid = Offset.lerp(base, tip, .5)!;
    final dir = tip - base;
    final len = dir.distance;
    final normal = Offset(-dir.dy / len, dir.dx / len) * width;
    final path = Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(mid.dx + normal.dx, mid.dy + normal.dy, tip.dx, tip.dy)
      ..quadraticBezierTo(mid.dx - normal.dx, mid.dy - normal.dy, base.dx, base.dy)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          colors: const [_leafDark, _leafLight],
          begin: Alignment(math.cos(0), 0),
          end: const Alignment(-1, 0),
        ).createShader(path.getBounds()),
    );
    // Midrib.
    canvas.drawLine(
      Offset.lerp(base, tip, .08)!,
      Offset.lerp(base, tip, .85)!,
      Paint()
        ..color = AppColors.oliveDark.withValues(alpha: .45)
        ..strokeWidth = .008
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(BrandMarkPainter old) => old.background != background || old.scale != scale;
}
