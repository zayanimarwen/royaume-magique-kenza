/// Dessins de repli de la carte (tant que les illustrations du lot 02 ne
/// sont pas livrées) : terrain, ciel, lieux, tour de Zakaria.
///
/// Même vue que les illustrations demandées (de haut en perspective douce,
/// lumière en haut à gauche), mêmes couleurs : le remplacement par les
/// images ne change ni la mise en page ni les interactions.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/story/story.dart';
import '../../../ui/art/art_common.dart';
import '../../../ui/design/fairy.dart';
import 'map_data.dart';

// ------------------------------------------------------------------ ciel

class SkyPainter extends CustomPainter {
  const SkyPainter();

  @override
  void paint(Canvas canvas, Size s) {
    final r = Offset.zero & s;
    canvas.drawRect(
      r,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF9FD3FF), Color(0xFFC9E6FF), Color(0xFFFFE9F3)],
          stops: [0, 0.6, 1],
        ).createShader(r),
    );
    // Soleil doux en haut à gauche.
    final sun = Offset(s.width * 0.12, s.height * 0.12);
    canvas.drawCircle(
      sun,
      s.shortestSide * 0.35,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                Fairy.creme.withValues(alpha: 0.9),
                Fairy.creme.withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromCircle(center: sun, radius: s.shortestSide * 0.35),
            ),
    );
  }

  @override
  bool shouldRepaint(SkyPainter oldDelegate) => false;
}

/// Nuage rond et moelleux (crème et lavande).
void drawCloud(Canvas canvas, Offset c, double w, {double alpha = 1}) {
  final h = w * 0.42;
  final p = Path()
    ..addOval(
      Rect.fromCenter(
        center: c + Offset(-w * 0.26, h * 0.10),
        width: w * 0.46,
        height: h * 0.80,
      ),
    )
    ..addOval(
      Rect.fromCenter(
        center: c + Offset(w * 0.02, -h * 0.12),
        width: w * 0.52,
        height: h * 1.05,
      ),
    )
    ..addOval(
      Rect.fromCenter(
        center: c + Offset(w * 0.28, h * 0.08),
        width: w * 0.44,
        height: h * 0.78,
      ),
    )
    ..addRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: c + Offset(0, h * 0.24),
          width: w * 0.92,
          height: h * 0.46,
        ),
        Radius.circular(h),
      ),
    );
  canvas.drawPath(
    p.shift(Offset(w * 0.02, h * 0.10)),
    Paint()..color = Fairy.lavande.withValues(alpha: 0.28 * alpha),
  );
  final r = Rect.fromCenter(center: c, width: w, height: h * 1.4);
  canvas.drawPath(
    p,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: alpha),
          Color.lerp(
            Fairy.creme,
            Fairy.lavande,
            0.18,
          )!.withValues(alpha: alpha),
        ],
      ).createShader(r),
  );
}

// ------------------------------------------------------------------ terrain

/// Terrain complet de la carte (repli des trois tuiles), dessiné une fois.
class TerrainPainter extends CustomPainter {
  TerrainPainter({required this.theme});

  /// Teinte de saison du thème (neige, bonbons…), mélangée légèrement.
  final Color theme;

  @override
  void paint(Canvas canvas, Size s) {
    final h = s.height;
    Offset p(double x, double y) => Offset(x * h, y * h);
    final grass = Color.lerp(const Color(0xFF9BD88A), theme, 0.10)!;
    final r = Offset.zero & s;

    // Fond : herbe plus claire au loin.
    canvas.drawRect(
      r,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Fairy.light(grass, 0.10), grass, Fairy.dark(grass, 0.06)],
        ).createShader(r),
    );

    // Collines douces (volumes).
    final rnd = math.Random(7);
    for (var i = 0; i < 26; i++) {
      final x = rnd.nextDouble() * kMapAspect, y = 0.1 + rnd.nextDouble() * 0.9;
      final w = 0.35 + rnd.nextDouble() * 0.5;
      final rect = Rect.fromCenter(
        center: p(x, y),
        width: w * h,
        height: w * h * 0.42,
      );
      canvas.drawOval(
        rect,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.3, -0.5),
            colors: [
              Fairy.light(grass, 0.07).withValues(alpha: 0.75),
              grass.withValues(alpha: 0),
            ],
          ).createShader(rect),
      );
    }

    // Colline de la tour.
    final hill = Rect.fromCenter(
      center: p(2.36, 0.46),
      width: 0.70 * h,
      height: 0.30 * h,
    );
    canvas.drawOval(
      hill.shift(Offset(0, 0.03 * h)),
      Paint()..color = Fairy.dark(grass, 0.12).withValues(alpha: 0.5),
    );
    canvas.drawOval(
      hill,
      Paint()..shader = artBallGrad(hill, Fairy.light(grass, 0.04)),
    );

    _river(canvas, h, p);
    _sea(canvas, s, p);
    _rails(canvas, h, p);
    _path(canvas, h);
    _bridge(canvas, h, p);
    _rocks(canvas, h, p);
    _trees(canvas, h, p);
    _flowers(canvas, h, p);
  }

  void _river(Canvas canvas, double h, Offset Function(double, double) p) {
    // Rivière : descend du haut de la première tuile, passe sous le pont.
    final river = Path()
      ..moveTo(p(1.02, -0.02).dx, p(1.02, -0.02).dy)
      ..cubicTo(
        p(0.96, 0.18).dx,
        p(0.96, 0.18).dy,
        p(1.30, 0.30).dx,
        p(1.30, 0.30).dy,
        p(1.24, 0.52).dx,
        p(1.24, 0.52).dy,
      )
      ..cubicTo(
        p(1.18, 0.74).dx,
        p(1.18, 0.74).dy,
        p(1.42, 0.86).dx,
        p(1.42, 0.86).dy,
        p(1.40, 1.04).dx,
        p(1.40, 1.04).dy,
      );
    final bank = artStrokePaint(const Color(0xFFE9D9A8), 0.10 * h);
    canvas.drawPath(river, bank);
    canvas.drawPath(river, artStrokePaint(const Color(0xFF4FC7D9), 0.075 * h));
    canvas.drawPath(river, artStrokePaint(const Color(0xFF8BE3E6), 0.04 * h));
    // Cascade près du haut.
    final fall = Rect.fromCenter(
      center: p(1.0, 0.10),
      width: 0.08 * h,
      height: 0.12 * h,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(fall, Radius.circular(0.02 * h)),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE6FBFF), Color(0xFF8BE3E6)],
        ).createShader(fall),
    );
    for (final dx in [-0.03, 0.0, 0.03]) {
      canvas.drawCircle(
        p(1.0 + dx, 0.17),
        0.018 * h,
        artFillPaint(Colors.white.withValues(alpha: 0.85)),
      );
    }
    final rocks = [p(0.95, 0.06), p(1.06, 0.07)];
    for (final c in rocks) {
      final rr = Rect.fromCenter(center: c, width: 0.07 * h, height: 0.06 * h);
      canvas.drawOval(
        rr,
        Paint()..shader = artBallGrad(rr, const Color(0xFFB9A9D6)),
      );
    }
  }

  void _sea(Canvas canvas, Size s, Offset Function(double, double) p) {
    final h = s.height;
    final beach = Path()
      ..moveTo(p(4.32, -0.02).dx, 0)
      ..cubicTo(
        p(4.18, 0.30).dx,
        p(4.18, 0.30).dy,
        p(4.42, 0.55).dx,
        p(4.42, 0.55).dy,
        p(4.02, 1.02).dx,
        p(4.02, 1.02).dy,
      )
      ..lineTo(s.width, h)
      ..lineTo(s.width, 0)
      ..close();
    canvas.drawPath(beach, artFillPaint(const Color(0xFFFBE3A6)));
    final sea = Path()
      ..moveTo(p(4.42, -0.02).dx, 0)
      ..cubicTo(
        p(4.30, 0.30).dx,
        p(4.30, 0.30).dy,
        p(4.52, 0.55).dx,
        p(4.52, 0.55).dy,
        p(4.14, 1.02).dx,
        p(4.14, 1.02).dy,
      )
      ..lineTo(s.width, h)
      ..lineTo(s.width, 0)
      ..close();
    final rr = Offset.zero & s;
    canvas.drawPath(
      sea,
      Paint()
        ..shader = LinearGradient(
          colors: const [
            Color(0xFF8BE3E6),
            Color(0xFF4FC7D9),
            Color(0xFF3FA9D1),
          ],
          stops: const [0, 0.4, 1],
          begin: Alignment(0.9, 0),
          end: const Alignment(1, 0),
        ).createShader(rr),
    );
    canvas.drawPath(
      sea,
      artStrokePaint(Colors.white.withValues(alpha: 0.8), 0.012 * h),
    );
  }

  void _rails(Canvas canvas, double h, Offset Function(double, double) p) {
    final y = 0.965;
    final a = p(1.58, y), b = p(2.46, y);
    for (var x = a.dx; x < b.dx; x += 0.035 * h) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x, a.dy),
            width: 0.012 * h,
            height: 0.05 * h,
          ),
          Radius.circular(0.004 * h),
        ),
        artFillPaint(const Color(0xFFB98A5E)),
      );
    }
    for (final dy in [-0.016, 0.016]) {
      canvas.drawLine(
        a + Offset(0, dy * h),
        b + Offset(0, dy * h),
        artStrokePaint(Fairy.orFonce, 0.008 * h),
      );
      canvas.drawLine(
        a + Offset(0, (dy - 0.003) * h),
        b + Offset(0, (dy - 0.003) * h),
        artStrokePaint(Fairy.orClair, 0.003 * h),
      );
    }
  }

  void _path(Canvas canvas, double h) {
    final pts = mapPath.points;
    final path = Path()..moveTo(pts.first.dx * h, pts.first.dy * h);
    for (final q in pts.skip(1)) {
      path.lineTo(q.dx * h, q.dy * h);
    }
    canvas.drawPath(
      path.shift(Offset(0, 0.008 * h)),
      artStrokePaint(Fairy.shadow(0.14), 0.062 * h),
    );
    canvas.drawPath(path, artStrokePaint(const Color(0xFFE7CF9A), 0.06 * h));
    canvas.drawPath(path, artStrokePaint(const Color(0xFFFFF1CF), 0.045 * h));
    // Pavés.
    final rnd = math.Random(3);
    for (var s = 0.0; s < mapPath.length; s += 0.045) {
      final q = mapPath.at(s);
      final off = Offset(
        (rnd.nextDouble() - 0.5) * 0.02,
        (rnd.nextDouble() - 0.5) * 0.014,
      );
      final c = (q + off) * h;
      canvas.drawOval(
        Rect.fromCenter(center: c, width: 0.016 * h, height: 0.010 * h),
        artFillPaint(const Color(0xFFEAD7AC)),
      );
    }
  }

  void _bridge(Canvas canvas, double h, Offset Function(double, double) p) {
    // Le chemin franchit la rivière vers x ≈ 1.24.
    final s0 = mapPath.nearest(const Offset(1.25, 0.56));
    final c = mapPath.at(s0) * h;
    final w = 0.16 * h, hh = 0.09 * h;
    final arch = Path()
      ..moveTo(c.dx - w / 2, c.dy + hh * 0.35)
      ..quadraticBezierTo(
        c.dx,
        c.dy - hh * 0.65,
        c.dx + w / 2,
        c.dy + hh * 0.35,
      )
      ..lineTo(c.dx + w / 2, c.dy + hh * 0.55)
      ..quadraticBezierTo(
        c.dx,
        c.dy - hh * 0.40,
        c.dx - w / 2,
        c.dy + hh * 0.55,
      )
      ..close();
    canvas.drawPath(
      arch.shift(Offset(0, 0.012 * h)),
      artFillPaint(Fairy.shadow(0.2)),
    );
    artFillStroke(
      canvas,
      arch,
      const Color(0xFFE5D6F2),
      stroke: 0.004 * h,
      outline: const Color(0xFFA894C9),
    );
    final deck = RRect.fromRectAndRadius(
      Rect.fromCenter(center: c, width: w * 0.9, height: 0.05 * h),
      Radius.circular(0.02 * h),
    );
    canvas.drawRRect(deck, artFillPaint(const Color(0xFFFFF1CF)));
    for (final side in [-1.0, 1.0]) {
      final post = c + Offset(side * w * 0.42, -0.035 * h);
      canvas.drawCircle(
        post,
        0.014 * h,
        Paint()
          ..shader = artBallGrad(
            Rect.fromCircle(center: post, radius: 0.014 * h),
            Fairy.or,
          ),
      );
    }
  }

  void _rocks(Canvas canvas, double h, Offset Function(double, double) p) {
    final rnd = math.Random(11);
    for (var i = 0; i < 9; i++) {
      final c = p(
        3.98 + rnd.nextDouble() * 0.32,
        0.12 + rnd.nextDouble() * 0.22,
      );
      final w = (0.06 + rnd.nextDouble() * 0.07) * h;
      final rr = Rect.fromCenter(center: c, width: w, height: w * 0.75);
      canvas.drawOval(
        rr.shift(Offset(0, w * 0.12)),
        artFillPaint(Fairy.shadow(0.16)),
      );
      canvas.drawOval(
        rr,
        Paint()..shader = artBallGrad(rr, const Color(0xFFC3B4E0)),
      );
    }
  }

  bool _free(Offset q) {
    for (final pl in mapPlaces) {
      final w = pl.size * 0.62, hh = pl.size * pl.heightFactor * 0.85;
      if ((q.dx - pl.ground.dx).abs() < w &&
          q.dy < pl.ground.dy + 0.06 &&
          q.dy > pl.ground.dy - hh) {
        return false;
      }
      if ((q - pl.stand).distance < 0.12) return false;
    }
    if ((mapPath.at(mapPath.nearest(q)) - q).distance < 0.06) return false;
    if (q.dx > 4.1) return false;
    if (q.dx > 0.92 &&
        q.dx < 1.48 &&
        (q.dy < 0.25 || (q.dx - 1.25).abs() < 0.1)) {
      return false;
    }
    return true;
  }

  void _trees(Canvas canvas, double h, Offset Function(double, double) p) {
    final rnd = math.Random(21);
    final trees = <Offset>[];
    var guard = 0;
    while (trees.length < 46 && guard++ < 2000) {
      final q = Offset(
        0.05 + rnd.nextDouble() * 4.1,
        0.08 + rnd.nextDouble() * 0.9,
      );
      if (!_free(q)) continue;
      if (trees.any((t) => (t - q).distance < 0.09)) continue;
      trees.add(q);
    }
    trees.sort((a, b) => a.dy.compareTo(b.dy));
    const crowns = [
      Color(0xFF7CCB7A),
      Color(0xFF8FD6A0),
      Color(0xFFF7A8C8),
      Color(0xFF6FD3C2),
      Color(0xFFB9A2EE),
    ];
    for (final t in trees) {
      final scale = 0.75 + 0.45 * t.dy;
      final c = t * h;
      final r = 0.045 * h * scale;
      canvas.drawOval(
        Rect.fromCenter(
          center: c + Offset(r * 0.3, r * 0.15),
          width: r * 2.2,
          height: r * 0.7,
        ),
        artFillPaint(Fairy.shadow(0.16)),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: c + Offset(0, -r * 0.45),
            width: r * 0.32,
            height: r * 1.0,
          ),
          Radius.circular(r * 0.15),
        ),
        artFillPaint(const Color(0xFFB98A5E)),
      );
      final col = crowns[rnd.nextInt(crowns.length)];
      final crown = Rect.fromCircle(
        center: c + Offset(0, -r * 1.35),
        radius: r,
      );
      canvas.drawCircle(
        crown.center,
        r,
        Paint()..shader = artBallGrad(crown, col),
      );
      if (col == crowns[2]) {
        for (var k = 0; k < 4; k++) {
          final a = k * 1.7;
          canvas.drawCircle(
            crown.center + Offset(math.cos(a), math.sin(a)) * r * 0.55,
            r * 0.10,
            artFillPaint(Colors.white.withValues(alpha: 0.85)),
          );
        }
      }
    }
  }

  void _flowers(Canvas canvas, double h, Offset Function(double, double) p) {
    final rnd = math.Random(5);
    const cols = [
      Color(0xFFFFFFFF),
      Color(0xFFF49AC2),
      Color(0xFFFFC94A),
      Color(0xFFB49AEB),
    ];
    for (var i = 0; i < 220; i++) {
      final q = Offset(rnd.nextDouble() * 4.15, 0.05 + rnd.nextDouble() * 0.95);
      if (!_free(q)) continue;
      final c = q * h;
      final r = (0.006 + rnd.nextDouble() * 0.005) * h;
      final col = cols[rnd.nextInt(cols.length)];
      for (var k = 0; k < 5; k++) {
        final a = k * math.pi * 2 / 5;
        canvas.drawCircle(
          c + Offset(math.cos(a), math.sin(a)) * r,
          r * 0.75,
          artFillPaint(col),
        );
      }
      canvas.drawCircle(c, r * 0.6, artFillPaint(Fairy.or));
    }
  }

  @override
  bool shouldRepaint(TerrainPainter o) => o.theme != theme;
}

// ------------------------------------------------------------------ socle

/// Socle de terrain arrondi sous un lieu (ombre de contact).
class MoundPainter extends CustomPainter {
  MoundPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size s) {
    final rect = Rect.fromLTWH(
      s.width * 0.04,
      s.height * 0.70,
      s.width * 0.92,
      s.height * 0.26,
    );
    canvas.drawOval(
      rect.shift(Offset(0, s.height * 0.035)),
      Paint()
        ..color = Fairy.shadow(0.24)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s.width * 0.02),
    );
    canvas.drawOval(
      rect.shift(Offset(0, s.height * 0.02)),
      artFillPaint(const Color(0xFFB98A5E)),
    );
    canvas.drawOval(
      rect,
      Paint()
        ..shader = artBallGrad(
          rect,
          Color.lerp(const Color(0xFF9BD88A), color, 0.12)!,
        ),
    );
  }

  @override
  bool shouldRepaint(MoundPainter o) => o.color != color;
}

// ------------------------------------------------------------------ tour

/// Tour de Zakaria : brume et lianes de cristal qui se dissipent avec les
/// clés (T0 → éveillé).
class TowerPainter extends CustomPainter {
  TowerPainter({required this.stage, required this.t});
  final TowerStage stage;

  /// Temps (s) pour la brume et les cristaux.
  final double t;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final level = stage.index / (TowerStage.values.length - 1); // 0 → 1
    // Socle.
    final base = Rect.fromLTWH(w * 0.05, h * 0.86, w * 0.9, h * 0.12);
    canvas.drawOval(
      base.shift(Offset(0, h * 0.012)),
      artFillPaint(Fairy.shadow(0.22)),
    );
    canvas.drawOval(
      base,
      Paint()..shader = artBallGrad(base, const Color(0xFF9BD88A)),
    );
    // Fût.
    final body = Path()
      ..moveTo(w * 0.28, h * 0.92)
      ..lineTo(w * 0.34, h * 0.30)
      ..lineTo(w * 0.66, h * 0.30)
      ..lineTo(w * 0.72, h * 0.92)
      ..close();
    final br = Rect.fromLTWH(w * 0.28, h * 0.3, w * 0.44, h * 0.62);
    canvas.drawPath(
      body,
      Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFFFFFFFF),
            const Color(0xFFE9DEFA),
            Color.lerp(const Color(0xFFCDBDF0), Fairy.lavande, 0.4)!,
          ],
          stops: const [0, 0.55, 1],
        ).createShader(br),
    );
    // Pierres.
    for (var y = 0.36; y < 0.9; y += 0.07) {
      canvas.drawLine(
        Offset(w * (0.33 - (y - 0.3) * 0.08), h * y),
        Offset(w * (0.67 + (y - 0.3) * 0.08), h * y),
        artStrokePaint(const Color(0xFFD8CBF2), 1.2),
      );
    }
    // Porte et fenêtres.
    final door = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.43, h * 0.78, w * 0.14, h * 0.14),
      topLeft: Radius.circular(w * 0.07),
      topRight: Radius.circular(w * 0.07),
    );
    canvas.drawRRect(door, artFillPaint(const Color(0xFF8A6BC7)));
    for (final y in [0.50, 0.64]) {
      final win = RRect.fromRectAndCorners(
        Rect.fromLTWH(w * 0.45, h * y, w * 0.10, h * 0.07),
        topLeft: Radius.circular(w * 0.05),
        topRight: Radius.circular(w * 0.05),
      );
      canvas.drawRRect(
        win,
        artFillPaint(Color.lerp(const Color(0xFF7C67B8), Fairy.or, level)!),
      );
    }
    // Balcon et toit.
    final balcony = Rect.fromLTWH(w * 0.24, h * 0.26, w * 0.52, h * 0.05);
    canvas.drawRRect(
      RRect.fromRectAndRadius(balcony, Radius.circular(h * 0.02)),
      Paint()..shader = Fairy.goldGradient.createShader(balcony),
    );
    // Bulle de cristal au sommet.
    final bubbleC = Offset(w * 0.5, h * 0.15);
    final br2 = w * 0.30;
    final bubbleRect = Rect.fromCircle(center: bubbleC, radius: br2);
    final glow = 0.5 + 0.5 * math.sin(t * 2);
    canvas.drawCircle(
      bubbleC,
      br2 * 1.25,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Fairy.lavande.withValues(alpha: 0.35 + 0.15 * glow),
            Fairy.lavande.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: bubbleC, radius: br2 * 1.25)),
    );
    canvas.drawCircle(
      bubbleC,
      br2,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.4),
          colors: [
            Colors.white.withValues(alpha: 0.85),
            const Color(0xFFD9CCFF).withValues(alpha: 0.55),
            const Color(0xFFB49AEB).withValues(alpha: 0.65),
          ],
          stops: const [0, 0.5, 1],
        ).createShader(bubbleRect),
    );
    canvas.drawCircle(
      bubbleC,
      br2,
      artStrokePaint(Colors.white.withValues(alpha: 0.9), 2),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: bubbleC + Offset(-br2 * 0.35, -br2 * 0.45),
        width: br2 * 0.5,
        height: br2 * 0.25,
      ),
      artFillPaint(Colors.white.withValues(alpha: 0.8)),
    );
    // Lianes de cristal endormies : disparaissent avec les clés.
    final vines = 1 - level;
    if (vines > 0) {
      final vp = artStrokePaint(
        const Color(0xFFB9A2EE).withValues(alpha: 0.85 * vines),
        w * 0.025,
      );
      for (final side in [-1.0, 1.0]) {
        final v = Path()..moveTo(w * (0.5 + side * 0.2), h * 0.92);
        for (var k = 0; k < 5; k++) {
          final y0 = 0.92 - k * 0.13;
          v.quadraticBezierTo(
            w * (0.5 + side * (0.28 - k * 0.01)),
            h * (y0 - 0.065),
            w * (0.5 + side * 0.16),
            h * (y0 - 0.13),
          );
        }
        canvas.drawPath(v, vp);
        for (var k = 0; k < 5; k++) {
          final c = Offset(w * (0.5 + side * 0.24), h * (0.85 - k * 0.13));
          final cr = Path()
            ..moveTo(c.dx, c.dy - w * 0.04)
            ..lineTo(c.dx + w * 0.022, c.dy)
            ..lineTo(c.dx, c.dy + w * 0.04)
            ..lineTo(c.dx - w * 0.022, c.dy)
            ..close();
          canvas.drawPath(
            cr,
            artFillPaint(
              Color.lerp(
                const Color(0xFFE4D9FF),
                Fairy.turquoise,
                0.3,
              )!.withValues(alpha: vines),
            ),
          );
        }
      }
    }
    // Brume violette douce qui ondule.
    final mist = 0.75 * (1 - level);
    if (mist > 0) {
      for (var k = 0; k < 4; k++) {
        final c = Offset(
          w * (0.2 + 0.2 * k + 0.04 * math.sin(t + k)),
          h * (0.72 + 0.05 * math.cos(t * 0.8 + k)),
        );
        canvas.drawOval(
          Rect.fromCenter(center: c, width: w * 0.55, height: h * 0.10),
          Paint()
            ..color = Fairy.lavande.withValues(alpha: 0.30 * mist)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.05),
        );
      }
    }
    // Éveil : petites étoiles dorées.
    if (level > 0) {
      for (var k = 0; k < (level * 8).round(); k++) {
        final a = k * 0.8 + t;
        final c = bubbleC + Offset(math.cos(a), math.sin(a)) * br2 * 1.3;
        canvas.drawCircle(
          c,
          w * 0.018,
          artFillPaint(
            Fairy.or.withValues(alpha: 0.6 + 0.4 * math.sin(t * 3 + k)),
          ),
        );
      }
    }
  }

  @override
  bool shouldRepaint(TowerPainter o) => o.stage != stage || o.t != t;
}

// ------------------------------------------------------------------ grotte et île

/// Entrée de grotte claire et accueillante, cristaux autour.
class CavePainter extends CustomPainter {
  const CavePainter();

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final rock = Path()
      ..moveTo(w * 0.06, h * 0.86)
      ..cubicTo(w * 0.02, h * 0.40, w * 0.30, h * 0.16, w * 0.52, h * 0.18)
      ..cubicTo(w * 0.80, h * 0.20, w * 0.98, h * 0.45, w * 0.94, h * 0.86)
      ..close();
    final rr = Rect.fromLTWH(0, h * 0.16, w, h * 0.7);
    canvas.drawPath(
      rock.shift(Offset(0, h * 0.02)),
      artFillPaint(Fairy.shadow(0.2)),
    );
    canvas.drawPath(
      rock,
      Paint()..shader = artBallGrad(rr, const Color(0xFFC9BCE6)),
    );
    final mouth = Path()
      ..moveTo(w * 0.32, h * 0.86)
      ..cubicTo(w * 0.32, h * 0.50, w * 0.68, h * 0.50, w * 0.68, h * 0.86)
      ..close();
    canvas.drawPath(
      mouth,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0, 0.6),
          colors: [Color(0xFFFFE7A3), Color(0xFF9C86D9)],
        ).createShader(Rect.fromLTWH(w * 0.32, h * 0.5, w * 0.36, h * 0.36)),
    );
    void crystal(Offset c, double size, Color col) {
      final p = Path()
        ..moveTo(c.dx, c.dy - size)
        ..lineTo(c.dx + size * 0.38, c.dy - size * 0.2)
        ..lineTo(c.dx + size * 0.25, c.dy + size * 0.3)
        ..lineTo(c.dx - size * 0.25, c.dy + size * 0.3)
        ..lineTo(c.dx - size * 0.38, c.dy - size * 0.2)
        ..close();
      artFillStroke(
        canvas,
        p,
        col,
        stroke: 1.2,
        outline: Colors.white.withValues(alpha: 0.8),
        shader: artBallGrad(p.getBounds(), col),
      );
    }

    crystal(Offset(w * 0.24, h * 0.80), w * 0.12, Fairy.lavande);
    crystal(Offset(w * 0.16, h * 0.84), w * 0.08, Fairy.turquoise);
    crystal(Offset(w * 0.78, h * 0.80), w * 0.13, Fairy.turquoise);
    crystal(Offset(w * 0.86, h * 0.85), w * 0.07, Fairy.rose);
    crystal(Offset(w * 0.52, h * 0.30), w * 0.08, Fairy.rose);
    // Lanterne.
    final l = Offset(w * 0.70, h * 0.56);
    canvas.drawCircle(
      l,
      w * 0.06,
      Paint()
        ..shader = RadialGradient(
          colors: [Fairy.orClair, Fairy.or.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: l, radius: w * 0.09)),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: l, width: w * 0.06, height: w * 0.08),
        Radius.circular(w * 0.015),
      ),
      artFillPaint(Fairy.or),
    );
  }

  @override
  bool shouldRepaint(CavePainter oldDelegate) => false;
}

class IslandPainter extends CustomPainter {
  const IslandPainter();

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final water = Rect.fromLTWH(0, h * 0.66, w, h * 0.30);
    canvas.drawOval(
      water,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFF8BE3E6), Color(0x004FC7D9)],
        ).createShader(water),
    );
    final sand = Rect.fromLTWH(w * 0.12, h * 0.68, w * 0.76, h * 0.2);
    canvas.drawOval(
      sand,
      Paint()..shader = artBallGrad(sand, const Color(0xFFFBE3A6)),
    );
    for (final x in [0.28, 0.70]) {
      final trunk = Path()
        ..moveTo(w * x, h * 0.76)
        ..quadraticBezierTo(w * (x + 0.06), h * 0.55, w * (x + 0.02), h * 0.36);
      canvas.drawPath(
        trunk,
        artStrokePaint(const Color(0xFFC79A6A), w * 0.035),
      );
      for (var k = 0; k < 5; k++) {
        final a = -math.pi / 2 + (k - 2) * 0.62;
        final tip =
            Offset(w * (x + 0.02), h * 0.36) +
            Offset(math.cos(a), math.sin(a) + 0.9) * w * 0.14;
        final leaf = Path()
          ..moveTo(w * (x + 0.02), h * 0.36)
          ..quadraticBezierTo(
            (w * (x + 0.02) + tip.dx) / 2,
            h * 0.30,
            tip.dx,
            tip.dy,
          );
        canvas.drawPath(
          leaf,
          artStrokePaint(const Color(0xFF6CCB8A), w * 0.04),
        );
      }
    }
  }

  @override
  bool shouldRepaint(IslandPainter oldDelegate) => false;
}
