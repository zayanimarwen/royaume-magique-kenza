// Geometric shapes for the geometry puzzle (drop targets, silhouettes).
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'art_common.dart';

enum GeoShape { circle, square, triangle, rectangle, star, heart, hexagon, oval, diamond, semicircle }

/// French names of the shapes.
const Map<GeoShape, String> geoShapeLabels = {
  GeoShape.circle: 'cercle',
  GeoShape.square: 'carré',
  GeoShape.triangle: 'triangle',
  GeoShape.rectangle: 'rectangle',
  GeoShape.star: 'étoile',
  GeoShape.heart: 'cœur',
  GeoShape.hexagon: 'hexagone',
  GeoShape.oval: 'ovale',
  GeoShape.diamond: 'losange',
  GeoShape.semicircle: 'demi-cercle',
};

/// The outline of [shape] fitted (centered, with aspect preserved where the
/// shape has a natural aspect) inside a box of [size].
Path geoShapePath(GeoShape shape, Size size) {
  final w = size.width;
  final h = size.height;
  final m = math.min(w, h);
  final c = Offset(w / 2, h / 2);
  switch (shape) {
    case GeoShape.circle:
      return Path()..addOval(Rect.fromCircle(center: c, radius: m / 2));
    case GeoShape.square:
      return Path()..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: c, width: m * 0.92, height: m * 0.92),
          Radius.circular(m * 0.06),
        ),
      );
    case GeoShape.triangle:
      final side = m;
      final th = side * math.sqrt(3) / 2;
      final top = c.dy - th / 2;
      return Path()
        ..moveTo(c.dx, top)
        ..lineTo(c.dx + side / 2, top + th)
        ..lineTo(c.dx - side / 2, top + th)
        ..close();
    case GeoShape.rectangle:
      final rw = math.min(w, h * 1.6);
      final rh = rw / 1.6;
      return Path()..addRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: rw, height: rh), Radius.circular(m * 0.05)),
      );
    case GeoShape.star:
      return artStarPath(c + Offset(0, m * 0.04), m * 0.52, innerRatio: 0.46);
    case GeoShape.heart:
      return artHeartPath(c, m * 0.98);
    case GeoShape.hexagon:
      final r = m / 2;
      final pts = [for (var i = 0; i < 6; i++) c + Offset(math.cos(i * math.pi / 3), math.sin(i * math.pi / 3)) * r];
      return Path()..addPolygon(pts, true);
    case GeoShape.oval:
      final ow = math.min(w, h * 1.5);
      return Path()..addOval(Rect.fromCenter(center: c, width: ow, height: ow / 1.5));
    case GeoShape.diamond:
      final dh = math.min(h, w * 1.4);
      final dw = dh / 1.4;
      return Path()
        ..moveTo(c.dx, c.dy - dh / 2)
        ..lineTo(c.dx + dw / 2, c.dy)
        ..lineTo(c.dx, c.dy + dh / 2)
        ..lineTo(c.dx - dw / 2, c.dy)
        ..close();
    case GeoShape.semicircle:
      final r = math.min(w / 2, h);
      final base = c.dy + r / 2;
      return Path()
        ..moveTo(c.dx - r, base)
        ..arcTo(Rect.fromCircle(center: Offset(c.dx, base), radius: r), math.pi, math.pi, false)
        ..close();
  }
}

/// A filled (soft 3D) or outlined (dashed silhouette) geometric shape.
class GeoShapeWidget extends StatelessWidget {
  const GeoShapeWidget(this.shape, this.color, this.size, {super.key, this.outlineOnly = false});

  final GeoShape shape;
  final Color color;
  final double size;

  /// When true, draws only a dashed outline over a faint fill (drop target).
  final bool outlineOnly;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: GeoShapePainter(shape, color, outlineOnly: outlineOnly)),
    );
  }
}

class GeoShapePainter extends CustomPainter {
  GeoShapePainter(this.shape, this.color, {this.outlineOnly = false});

  final GeoShape shape;
  final Color color;
  final bool outlineOnly;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.shortestSide * 0.045;
    final inset = stroke;
    final inner = Size(size.width - inset * 2, size.height - inset * 2);
    final path = geoShapePath(shape, inner).shift(Offset(inset, inset));
    if (outlineOnly) {
      canvas.drawPath(path, artFillPaint(artAlpha(color, 0.12)));
      _dashed(canvas, path, artStrokePaint(artAlpha(artOutline(color), 0.85), stroke), stroke * 2.2, stroke * 1.6);
      return;
    }
    // soft drop shadow
    canvas.drawPath(path.shift(Offset(0, stroke * 0.8)), artFillPaint(artAlpha(artDarken(color, 0.35), 0.25)));
    artFillStroke(
      canvas,
      path,
      color,
      stroke: stroke,
      shader: artBallGrad(path.getBounds(), color, light: 0.18, dark: 0.06),
    );
    // glossy highlight
    final b = path.getBounds();
    canvas.save();
    canvas.clipPath(path);
    canvas.drawOval(
      Rect.fromLTWH(b.left + b.width * 0.16, b.top + b.height * 0.12, b.width * 0.32, b.height * 0.16),
      artFillPaint(artAlpha(const Color(0xFFFFFFFF), 0.45)),
    );
    canvas.restore();
  }

  void _dashed(Canvas canvas, Path path, Paint paint, double dash, double gap) {
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        final next = math.min(d + dash, metric.length);
        canvas.drawPath(metric.extractPath(d, next), paint);
        d = next + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant GeoShapePainter old) =>
      old.shape != shape || old.color != color || old.outlineOnly != outlineOnly;
}
