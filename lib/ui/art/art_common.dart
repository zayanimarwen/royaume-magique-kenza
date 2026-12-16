// Shared drawing helpers for the storybook illustrations.
//
// All art in lib/ui/art is drawn in a fixed "unit" coordinate space and
// scaled to the requested size, so shapes stay crisp at any resolution.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Darkens a color (HSL lightness) by [amount] (0..1).
Color artDarken(Color c, [double amount = 0.18]) {
  final hsl = HSLColor.fromColor(c);
  return hsl
      .withLightness((hsl.lightness - amount).clamp(0.0, 1.0))
      .toColor()
      .withValues(alpha: c.a);
}

/// Lightens a color (HSL lightness) by [amount] (0..1).
Color artLighten(Color c, [double amount = 0.18]) {
  final hsl = HSLColor.fromColor(c);
  return hsl
      .withLightness((hsl.lightness + amount).clamp(0.0, 1.0))
      .toColor()
      .withValues(alpha: c.a);
}

/// Desaturates a color toward grey by [amount] (0..1).
Color artDesaturate(Color c, [double amount = 0.85]) {
  final hsl = HSLColor.fromColor(c);
  return hsl
      .withSaturation((hsl.saturation * (1 - amount)).clamp(0.0, 1.0))
      .toColor()
      .withValues(alpha: c.a);
}

/// Returns [c] with the given opacity.
Color artAlpha(Color c, double a) => c.withValues(alpha: a.clamp(0.0, 1.0));

/// Standard outline color for a fill: a slightly darker, more saturated shade.
Color artOutline(Color fill) {
  final hsl = HSLColor.fromColor(fill);
  return hsl
      .withLightness((hsl.lightness * 0.68).clamp(0.0, 1.0))
      .withSaturation((hsl.saturation * 1.05 + 0.05).clamp(0.0, 1.0))
      .toColor()
      .withValues(alpha: fill.a);
}

/// Fills a path then strokes it with a darker outline.
void artFillStroke(
  Canvas canvas,
  Path path,
  Color fill, {
  double stroke = 2.5,
  Color? outline,
  Shader? shader,
}) {
  final p = Paint()
    ..isAntiAlias = true
    ..style = PaintingStyle.fill;
  if (shader != null) {
    p.shader = shader;
  } else {
    p.color = fill;
  }
  canvas.drawPath(path, p);
  if (stroke > 0) {
    canvas.drawPath(
      path,
      Paint()
        ..isAntiAlias = true
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = outline ?? artOutline(fill),
    );
  }
}

/// Vertical linear gradient shader over [rect] from lighter to darker [c].
Shader artVGrad(Rect rect, Color c, {double light = 0.10, double dark = 0.06}) {
  return LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [artLighten(c, light), artDarken(c, dark)],
  ).createShader(rect);
}

/// Radial "soft 3D" shader: light spot top-left.
Shader artBallGrad(Rect rect, Color c, {double light = 0.16, double dark = 0.08}) {
  return RadialGradient(
    center: const Alignment(-0.35, -0.45),
    radius: 0.95,
    colors: [artLighten(c, light), c, artDarken(c, dark)],
    stops: const [0.0, 0.55, 1.0],
  ).createShader(rect);
}

Paint artStrokePaint(Color c, double w) => Paint()
  ..isAntiAlias = true
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..color = c;

Paint artFillPaint(Color c) => Paint()
  ..isAntiAlias = true
  ..color = c;

/// A five (or n) pointed star path centered at [c].
Path artStarPath(Offset c, double outer,
    {double innerRatio = 0.48, int points = 5, double rotation = 0, bool rounded = true}) {
  final path = Path();
  final inner = outer * innerRatio;
  final pts = <Offset>[];
  for (var i = 0; i < points * 2; i++) {
    final r = i.isEven ? outer : inner;
    final a = -math.pi / 2 + rotation + i * math.pi / points;
    pts.add(Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a)));
  }
  if (!rounded) {
    path.addPolygon(pts, true);
    return path;
  }
  // Slightly rounded corners: cut each corner and curve through the vertex.
  final n = pts.length;
  const k = 0.16;
  for (var i = 0; i < n; i++) {
    final p = pts[i];
    final prev = pts[(i - 1 + n) % n];
    final next = pts[(i + 1) % n];
    final a = p + (prev - p) * k;
    final b = p + (next - p) * k;
    if (i == 0) {
      path.moveTo(a.dx, a.dy);
    } else {
      path.lineTo(a.dx, a.dy);
    }
    path.quadraticBezierTo(p.dx, p.dy, b.dx, b.dy);
  }
  path.close();
  return path;
}

/// Font-independent digit glyph (stroke path) for '0'..'9', drawn in a box
/// of height [h] centered at [c]. Stroke it with round caps.
Path artDigitPath(String digit, Offset c, double h) {
  final w = h * 0.62;
  final o = Offset(c.dx - w / 2, c.dy - h / 2);
  Offset q(double x, double y) => o + Offset(x * w, y * h);
  final p = Path();
  void m(double x, double y) => p.moveTo(q(x, y).dx, q(x, y).dy);
  void l(double x, double y) => p.lineTo(q(x, y).dx, q(x, y).dy);
  void cb(double x1, double y1, double x2, double y2, double x, double y) =>
      p.cubicTo(q(x1, y1).dx, q(x1, y1).dy, q(x2, y2).dx, q(x2, y2).dy, q(x, y).dx, q(x, y).dy);
  switch (digit) {
    case '0':
      p.addOval(Rect.fromLTWH(o.dx, o.dy, w, h));
    case '1':
      m(0.15, 0.25);
      l(0.6, 0.0);
      l(0.6, 1.0);
    case '2':
      m(0.02, 0.26);
      cb(0.08, -0.06, 0.98, -0.08, 0.96, 0.3);
      cb(0.94, 0.52, 0.3, 0.7, 0.0, 1.0);
      l(1.0, 1.0);
    case '3':
      m(0.05, 0.1);
      cb(0.4, -0.08, 1.0, 0.0, 0.9, 0.25);
      cb(0.85, 0.42, 0.5, 0.46, 0.35, 0.46);
      cb(1.15, 0.46, 1.0, 1.1, 0.05, 0.92);
    case '4':
      m(0.7, 1.0);
      l(0.7, 0.0);
      l(0.0, 0.7);
      l(1.0, 0.7);
    case '5':
      m(0.92, 0.0);
      l(0.14, 0.0);
      l(0.06, 0.44);
      cb(0.3, 0.32, 1.04, 0.3, 0.98, 0.68);
      cb(0.94, 1.04, 0.24, 1.08, 0.0, 0.84);
    case '6':
      m(0.85, 0.05);
      cb(0.1, -0.1, -0.1, 0.7, 0.2, 0.92);
      cb(0.5, 1.12, 1.05, 0.9, 0.9, 0.62);
      cb(0.75, 0.38, 0.2, 0.4, 0.05, 0.62);
    case '7':
      m(0.0, 0.0);
      l(1.0, 0.0);
      l(0.35, 1.0);
    case '8':
      p.addOval(Rect.fromLTWH(o.dx + w * 0.1, o.dy, w * 0.8, h * 0.46));
      p.addOval(Rect.fromLTWH(o.dx, o.dy + h * 0.44, w, h * 0.56));
    case '9':
      m(0.15, 0.95);
      cb(0.9, 1.1, 1.1, 0.3, 0.8, 0.08);
      cb(0.5, -0.12, -0.05, 0.1, 0.1, 0.38);
      cb(0.25, 0.62, 0.8, 0.6, 0.95, 0.38);
  }
  return p;
}

/// A heart path fitting in a box of width [w] centered at [c].
Path artHeartPath(Offset c, double w) {
  final h = w * 0.92;
  final x = c.dx - w / 2;
  final y = c.dy - h / 2;
  final path = Path()
    ..moveTo(x + w / 2, y + h * 0.28)
    ..cubicTo(x + w * 0.5, y + h * 0.02, x + w * 0.08, y - h * 0.04, x + w * 0.03, y + h * 0.3)
    ..cubicTo(x - w * 0.02, y + h * 0.58, x + w * 0.3, y + h * 0.78, x + w / 2, y + h)
    ..cubicTo(x + w * 0.7, y + h * 0.78, x + w * 1.02, y + h * 0.58, x + w * 0.97, y + h * 0.3)
    ..cubicTo(x + w * 0.92, y - h * 0.04, x + w * 0.5, y + h * 0.02, x + w / 2, y + h * 0.28)
    ..close();
  return path;
}

/// A 4-point sparkle (twinkle) path.
Path artSparklePath(Offset c, double r, {double waist = 0.22}) {
  final w = r * waist;
  return Path()
    ..moveTo(c.dx, c.dy - r)
    ..quadraticBezierTo(c.dx + w, c.dy - w, c.dx + r, c.dy)
    ..quadraticBezierTo(c.dx + w, c.dy + w, c.dx, c.dy + r)
    ..quadraticBezierTo(c.dx - w, c.dy + w, c.dx - r, c.dy)
    ..quadraticBezierTo(c.dx - w, c.dy - w, c.dx, c.dy - r)
    ..close();
}

/// A fluffy cloud path, [w] wide, bottom-left anchored at [origin].
Path artCloudPath(Offset origin, double w) {
  final h = w * 0.5;
  final x = origin.dx;
  final y = origin.dy;
  final p = Path()
    ..addOval(Rect.fromCircle(center: Offset(x + w * 0.25, y - h * 0.35), radius: h * 0.35))
    ..addOval(Rect.fromCircle(center: Offset(x + w * 0.48, y - h * 0.58), radius: h * 0.48))
    ..addOval(Rect.fromCircle(center: Offset(x + w * 0.74, y - h * 0.4), radius: h * 0.38))
    ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(x + w * 0.05, y - h * 0.42, w * 0.9, h * 0.42), Radius.circular(h * 0.21)));
  return Path.combine(PathOperation.union, p, Path());
}

/// Simple deterministic pseudo random in [0,1) from an integer seed.
double artRand(int seed) {
  final x = math.sin(seed * 12.9898 + 78.233) * 43758.5453;
  return x - x.floorToDouble();
}

/// Draws a text label centered at [c] (used for coin numbers, "z", etc).
void artText(Canvas canvas, String text, Offset c, double fontSize, Color color,
    {FontWeight weight = FontWeight.w900, Color? outline, double outlineWidth = 0}) {
  if (outline != null && outlineWidth > 0) {
    final tpO = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: weight,
          height: 1.0,
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = outlineWidth
            ..strokeJoin = StrokeJoin.round
            ..color = outline,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tpO.paint(canvas, c - Offset(tpO.width / 2, tpO.height / 2));
  }
  final tp = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(fontSize: fontSize, fontWeight: weight, color: color, height: 1.0),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
}

/// A drawn letter "z" as a path (font independent), centered at [c].
Path artZPath(Offset c, double s) {
  final h = s / 2;
  return Path()
    ..moveTo(c.dx - h, c.dy - h)
    ..lineTo(c.dx + h, c.dy - h)
    ..lineTo(c.dx - h, c.dy + h)
    ..lineTo(c.dx + h, c.dy + h);
}

/// Mixin-free helper: a ticking "seconds since start" value driven by a
/// single long AnimationController. Returns 0 when not animating.
class ArtClock {
  ArtClock(TickerProvider vsync, {required bool running})
      : controller = AnimationController(
          vsync: vsync,
          duration: const Duration(seconds: 3600),
        ) {
    if (running) controller.repeat();
  }

  final AnimationController controller;

  double get seconds => controller.value * 3600.0;

  void setRunning(bool running) {
    if (running && !controller.isAnimating) {
      controller.repeat();
    } else if (!running && controller.isAnimating) {
      controller.stop();
    }
  }

  void dispose() => controller.dispose();
}
