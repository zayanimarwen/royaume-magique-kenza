// The castle Kenza restores, piece by piece. Drawn in a 400x300 unit space.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../graphics/asset_registry.dart';
import 'art_common.dart';

part 'castle_illustrated.dart';

/// Colors of the castle (recolorable by theme).
@immutable
class CastlePalette {
  const CastlePalette({required this.stone, required this.roof, required this.accent, required this.window});

  final Color stone;
  final Color roof;
  final Color accent;
  final Color window;

  static const CastlePalette pink = CastlePalette(
    stone: Color(0xFFFBE7F1),
    roof: Color(0xFFB98CF5),
    accent: Color(0xFFFF7EB6),
    window: Color(0xFFFFE08A),
  );
  static const CastlePalette lilac = CastlePalette(
    stone: Color(0xFFEDE5FF),
    roof: Color(0xFFFF8FC4),
    accent: Color(0xFF8C6BF0),
    window: Color(0xFFFFE9A8),
  );
  static const CastlePalette sea = CastlePalette(
    stone: Color(0xFFE2F6F6),
    roof: Color(0xFF5EC4D6),
    accent: Color(0xFFB98CF5),
    window: Color(0xFFFFF0B0),
  );
  static const CastlePalette snow = CastlePalette(
    stone: Color(0xFFF2F7FF),
    roof: Color(0xFF8DB8FF),
    accent: Color(0xFFB0E0FF),
    window: Color(0xFFFFE7A0),
  );
  static const CastlePalette candy = CastlePalette(
    stone: Color(0xFFFFF0E0),
    roof: Color(0xFFFF9BB0),
    accent: Color(0xFF7FD8C8),
    window: Color(0xFFFFE07A),
  );

  static const List<CastlePalette> presets = [pink, lilac, sea, snow, candy];

  @override
  bool operator ==(Object other) =>
      other is CastlePalette &&
      other.stone == stone &&
      other.roof == roof &&
      other.accent == accent &&
      other.window == window;

  @override
  int get hashCode => Object.hash(stone, roof, accent, window);
}

/// Total number of restorable parts.
const int castlePartCount = 12;

/// French names of the restoration steps, in order (index 0 = part 1).
const List<String> castlePartLabels = [
  'La grande porte',
  'Le mur de gauche',
  'Le mur de droite',
  'La tour de gauche',
  'La tour de droite',
  'Le donjon',
  'Les toits colorés',
  'Les fenêtres lumineuses',
  'Le pont-levis',
  'Les drapeaux',
  'La fontaine du jardin',
  "L'arc-en-ciel",
];

/// All decoration keys accepted by [CastleView.decorations].
const List<String> castleDecorationKeys = [
  'flags_hearts',
  'flags_stars',
  'lanterns',
  'flower_boxes',
  'fountain',
  'rainbow',
  'fireworks',
  'balloons',
  'garland',
  'topiary',
  'statue_unicorn',
  'pond_swans',
];

/// French labels of the decorations.
const Map<String, String> castleDecorationLabels = {
  'flags_hearts': 'Drapeaux cœurs',
  'flags_stars': 'Drapeaux étoiles',
  'lanterns': 'Lanternes',
  'flower_boxes': 'Jardinières fleuries',
  'fountain': 'Fontaine',
  'rainbow': 'Arc-en-ciel',
  'fireworks': "Feux d'artifice",
  'balloons': 'Ballons',
  'garland': 'Guirlande de fanions',
  'topiary': 'Buissons taillés',
  'statue_unicorn': 'Statue de licorne',
  'pond_swans': 'Étang aux cygnes',
};

/// The castle, from ruined (0) to fully restored (12), with decorations.
class CastleView extends StatefulWidget {
  const CastleView({
    super.key,
    required this.restoredParts,
    required this.decorations,
    this.palette = CastlePalette.pink,
    this.animate = true,
  });

  final int restoredParts;
  final Set<String> decorations;
  final CastlePalette palette;
  final bool animate;

  @override
  State<CastleView> createState() => _CastleViewState();
}

class _CastleViewState extends State<CastleView> with SingleTickerProviderStateMixin {
  late final ArtClock _clock = ArtClock(this, running: widget.animate);

  @override
  void didUpdateWidget(covariant CastleView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _clock.setRunning(widget.animate);
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (IllustratedCastle.available()) {
      return RepaintBoundary(
        child: IllustratedCastle(
          restoredParts: widget.restoredParts.clamp(0, castlePartCount),
          decorations: widget.decorations,
          palette: widget.palette,
          clock: widget.animate ? _clock : null,
        ),
      );
    }
    return RepaintBoundary(
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: AnimatedBuilder(
          animation: _clock.controller,
          builder: (context, _) => CustomPaint(
            painter: CastlePainter(
              restored: widget.restoredParts.clamp(0, castlePartCount),
              decorations: widget.decorations,
              palette: widget.palette,
              t: widget.animate ? _clock.seconds : null,
            ),
          ),
        ),
      ),
    );
  }
}

class CastlePainter extends CustomPainter {
  CastlePainter({
    required this.restored,
    required this.decorations,
    required this.palette,
    this.t,
    this.illustrated = false,
  });

  /// Ne dessine que les décorations, placées sur le château illustré
  /// (toile 1536×1024, voir [IllustratedCastle]).
  final bool illustrated;
  final int restored;
  final Set<String> decorations;
  final CastlePalette palette;
  final double? t;

  static const _grey = Color(0xFFB4AEBB);
  static const _greyRoof = Color(0xFF948DA0);
  static const _darkWindow = Color(0xFF4D4560);
  static const _wood = Color(0xFFC08A5A);
  static const _water = Color(0xFF8FD6F2);
  static const _leaf = Color(0xFF8FD69A);

  bool _ok(int part) => restored >= part;
  bool _has(String k) => decorations.contains(k);
  double get _t => t ?? 0;
  double _wave(double period, [double phase = 0]) => t == null ? 0 : math.sin(2 * math.pi * (_t / period) + phase);

  bool get _roofsColored => _ok(7);
  bool get _lit => _ok(8);
  bool get _flags => _ok(10) || _has('flags_hearts') || _has('flags_stars');
  bool get _fountain => _ok(11) || _has('fountain');
  bool get _rainbow => _ok(12) || _has('rainbow');

  @override
  void paint(Canvas canvas, Size size) {
    if (illustrated) {
      canvas.save();
      canvas.scale(size.width / IllustratedCastle.canvas.width);
      _illustratedDecor(canvas);
      canvas.restore();
      return;
    }
    final s = math.min(size.width / 400, size.height / 300);
    canvas.save();
    canvas.translate((size.width - 400 * s) / 2, (size.height - 300 * s) / 2);
    canvas.scale(s);
    canvas.clipRect(const Rect.fromLTWH(0, 0, 400, 300));

    if (_has('fireworks')) _fireworks(canvas);
    _ground(canvas);
    // keep some head-room for the flags
    canvas.translate(200, 290);
    canvas.scale(0.94);
    canvas.translate(-200, -290);
    if (_rainbow) _rainbowArc(canvas);

    // back to front
    _tower(canvas, 76, 4, seed: 1);
    _tower(canvas, 324, 5, seed: 2);
    _wall(canvas, 104, 152, 2, seed: 3);
    _wall(canvas, 248, 296, 3, seed: 4);
    _keep(canvas);
    if (_has('garland')) _garland(canvas);
    if (_has('lanterns')) _lanterns(canvas);
    _moat(canvas);
    _door(canvas);
    _bridge(canvas);
    if (_has('topiary')) _topiary(canvas);
    if (_fountain) {
      _fountainDraw(canvas);
    } else {
      _brokenFountain(canvas);
    }
    if (_has('statue_unicorn')) _statue(canvas);
    if (_has('pond_swans')) _pond(canvas);
    if (_has('balloons')) _balloons(canvas);
    if (restored < 3) _rubble(canvas);

    canvas.restore();
  }

  // --------------------------------------------------------------------------
  Color _stone(bool ok) => ok ? palette.stone : _grey;

  void _stoneFill(Canvas canvas, Path p, bool ok, {int seed = 0, bool cracks = false}) {
    final c = _stone(ok);
    final r = p.getBounds();
    artFillStroke(
      canvas,
      p,
      c,
      outline: ok ? Color.lerp(artOutline(palette.stone), const Color(0xFF8A7AA0), 0.5)! : const Color(0xFF7C7486),
      stroke: 2.6,
      shader: LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [artLighten(c, 0.04), c, artDarken(c, 0.08)],
        stops: const [0, 0.55, 1],
      ).createShader(r),
    );
    canvas.save();
    canvas.clipPath(p);
    // bricks
    final brick = artStrokePaint(artAlpha(artDarken(c, 0.22), ok ? 0.28 : 0.35), 1.4);
    var row = 0;
    for (var y = r.top + 14; y < r.bottom; y += 14, row++) {
      for (var x = r.left + (row.isEven ? 6 : 16); x < r.right - 4; x += 22) {
        if (artRand(seed * 97 + row * 13 + x.toInt()) < 0.55) {
          canvas.drawLine(Offset(x, y), Offset(x + 10, y), brick);
          canvas.drawLine(Offset(x + 10, y), Offset(x + 10, y - 7), brick);
        }
      }
    }
    if (cracks) {
      final cp = artStrokePaint(const Color(0xFF5E566A), 2);
      for (var i = 0; i < 2; i++) {
        final x0 = r.left + r.width * (0.25 + 0.5 * artRand(seed * 7 + i));
        final y0 = r.top + r.height * (0.15 + 0.4 * artRand(seed * 11 + i));
        final path = Path()..moveTo(x0, y0);
        var x = x0, y = y0;
        for (var k = 0; k < 4; k++) {
          x += (artRand(seed * 31 + i * 5 + k) - 0.5) * 16;
          y += 9 + artRand(seed * 17 + k) * 6;
          path.lineTo(x, y);
          if (k == 1) {
            canvas.drawLine(Offset(x, y), Offset(x + 8, y + 5), cp);
          }
        }
        canvas.drawPath(path, cp);
      }
    }
    canvas.restore();
  }

  /// Rectangle whose top edge is jagged (broken masonry).
  Path _brokenRect(double x0, double x1, double top, double bottom, int seed) {
    final p = Path()..moveTo(x0, bottom);
    p.lineTo(x0, top + 8);
    final n = ((x1 - x0) / 9).round();
    for (var i = 1; i <= n; i++) {
      final x = x0 + (x1 - x0) * i / n;
      final y = top + artRand(seed * 13 + i) * 18;
      p.lineTo(x, y);
    }
    p.lineTo(x1, bottom);
    p.close();
    return p;
  }

  void _ground(Canvas canvas) {
    final lush = _ok(11);
    final g = lush ? const Color(0xFF9FDE9A) : const Color(0xFFB9CFA5);
    final hill = Path()
      ..moveTo(0, 252)
      ..quadraticBezierTo(200, 232, 400, 252)
      ..lineTo(400, 300)
      ..lineTo(0, 300)
      ..close();
    artFillStroke(canvas, hill, g, stroke: 0, shader: artVGrad(hill.getBounds(), g, light: 0.06, dark: 0.08));
    canvas.drawPath(
      Path()
        ..moveTo(0, 252)
        ..quadraticBezierTo(200, 232, 400, 252),
      artStrokePaint(artDarken(g, 0.12), 2.4),
    );
    // grass tufts / tiny flowers
    for (var i = 0; i < 14; i++) {
      final x = 12 + i * 28.0 + artRand(i) * 10;
      final y = 268 + artRand(i + 40) * 26;
      if (x > 140 && x < 262 && y < 285) continue;
      final tuft = artStrokePaint(artDarken(g, 0.15), 1.6);
      canvas.drawLine(Offset(x, y), Offset(x - 3, y - 6), tuft);
      canvas.drawLine(Offset(x, y), Offset(x + 3, y - 6), tuft);
      if (lush && i.isEven) {
        canvas.drawCircle(
          Offset(x + 6, y - 4),
          2.6,
          artFillPaint(i % 4 == 0 ? palette.accent : const Color(0xFFFFFFFF)),
        );
        canvas.drawCircle(Offset(x + 6, y - 4), 1, artFillPaint(const Color(0xFFFFD34D)));
      }
    }
  }

  void _moat(Canvas canvas) {
    final water = _ok(9) ? _water : const Color(0xFFA9C4CC);
    final m = Path()
      ..moveTo(140, 250)
      ..quadraticBezierTo(200, 244, 260, 250)
      ..quadraticBezierTo(270, 262, 258, 274)
      ..quadraticBezierTo(200, 282, 142, 274)
      ..quadraticBezierTo(130, 262, 140, 250)
      ..close();
    artFillStroke(canvas, m, water, stroke: 2.2, shader: artVGrad(m.getBounds(), water, light: 0.08, dark: 0.06));
    final wv = artStrokePaint(artAlpha(const Color(0xFFFFFFFF), 0.7), 1.8);
    final o = _wave(2.5) * 3;
    canvas.drawLine(Offset(150 + o, 262), Offset(164 + o, 262), wv);
    canvas.drawLine(Offset(236 - o, 266), Offset(250 - o, 266), wv);
  }

  // --------------------------------------------------------------------------
  void _tower(Canvas canvas, double cx, int part, {required int seed}) {
    const w = 60.0;
    const top = 96.0;
    const base = 252.0;
    final ok = _ok(part);
    final x0 = cx - w / 2, x1 = cx + w / 2;
    if (ok) {
      _stoneFill(canvas, Path()..addRect(Rect.fromLTRB(x0, top, x1, base)), true, seed: seed);
      // ledge
      final ledge = RRect.fromRectAndRadius(Rect.fromLTRB(x0 - 6, top - 6, x1 + 6, top + 6), const Radius.circular(3));
      _stoneFill(canvas, Path()..addRRect(ledge), true, seed: seed + 50);
      _towerRoof(canvas, cx, top - 6, 72, 64);
      _flagPole(canvas, Offset(cx, top - 6 - 64), seed);
      _window(canvas, Offset(cx, top + 42), 16, 26, seed);
      _window(canvas, Offset(cx, top + 100), 16, 26, seed + 1);
    } else {
      _stoneFill(canvas, _brokenRect(x0, x1, top + 34, base, seed), false, seed: seed, cracks: true);
      _window(canvas, Offset(cx, top + 100), 16, 26, seed + 1, forceDark: true);
      // fallen roof lying next to the tower
      canvas.save();
      final fx = cx < 200 ? cx - 30 : cx + 30;
      canvas.translate(fx, 254);
      canvas.rotate(cx < 200 ? -1.75 : 1.75);
      final roof = Path()
        ..moveTo(-26, 0)
        ..quadraticBezierTo(-8, -18, 0, -44)
        ..quadraticBezierTo(8, -18, 26, 0)
        ..close();
      artFillStroke(canvas, roof, _greyRoof, stroke: 2.2);
      canvas.drawLine(const Offset(-6, -10), const Offset(4, -22), artStrokePaint(const Color(0xFF5E566A), 1.8));
      canvas.restore();
    }
    if (_has('flower_boxes') && ok) _flowerBox(canvas, Offset(cx, top + 116), 24);
  }

  void _towerRoof(Canvas canvas, double cx, double baseY, double width, double height) {
    final c = _roofsColored ? palette.roof : _greyRoof;
    final roof = Path()
      ..moveTo(cx - width / 2, baseY)
      ..quadraticBezierTo(cx - width * 0.12, baseY - height * 0.35, cx, baseY - height)
      ..quadraticBezierTo(cx + width * 0.12, baseY - height * 0.35, cx + width / 2, baseY)
      ..quadraticBezierTo(cx, baseY + 6, cx - width / 2, baseY)
      ..close();
    final r = roof.getBounds();
    artFillStroke(
      canvas,
      roof,
      c,
      stroke: 2.6,
      shader: LinearGradient(
        colors: [artLighten(c, 0.1), c, artDarken(c, 0.1)],
        stops: const [0, 0.45, 1],
      ).createShader(r),
    );
    canvas.save();
    canvas.clipPath(roof);
    final sh = artStrokePaint(artAlpha(artDarken(c, 0.15), 0.5), 1.6);
    for (var row = 0; row < 6; row++) {
      final y = baseY - 6 - row * (height / 6.5);
      final step = 10.0;
      for (var x = cx - width / 2 + (row.isEven ? 0 : step / 2); x < cx + width / 2; x += step) {
        canvas.drawArc(Rect.fromLTWH(x, y - 5, step, 9), 0, math.pi, false, sh);
      }
    }
    canvas.drawPath(
      Path()
        ..moveTo(cx - width * 0.28, baseY - 4)
        ..quadraticBezierTo(cx - width * 0.08, baseY - height * 0.4, cx - 2, baseY - height + 8),
      artStrokePaint(artAlpha(const Color(0xFFFFFFFF), 0.45), 3),
    );
    canvas.restore();
    // golden ball on top
    canvas.drawCircle(Offset(cx, baseY - height), 3.5, artFillPaint(_roofsColored ? const Color(0xFFFFD34D) : _grey));
  }

  void _flagPole(Canvas canvas, Offset top, int seed) {
    final poleTop = top + const Offset(0, -24);
    canvas.drawLine(top, poleTop, artStrokePaint(const Color(0xFF8A7A90), 2.4));
    if (!_flags) return;
    final c = seed.isEven ? palette.accent : Color.lerp(palette.accent, palette.roof, 0.5)!;
    final w = _wave(1.4, seed.toDouble());
    final flag = Path()
      ..moveTo(poleTop.dx + 1, poleTop.dy)
      ..quadraticBezierTo(poleTop.dx + 14, poleTop.dy - 3 + w * 3, poleTop.dx + 30, poleTop.dy + 5 + w * 2)
      ..quadraticBezierTo(poleTop.dx + 15, poleTop.dy + 13 - w * 2, poleTop.dx + 1, poleTop.dy + 14)
      ..close();
    artFillStroke(canvas, flag, c, stroke: 1.8);
    final emblem = poleTop + Offset(11, 6.5 + w);
    if (_has('flags_hearts')) {
      canvas.drawPath(artHeartPath(emblem, 8), artFillPaint(const Color(0xFFFFFFFF)));
    } else if (_has('flags_stars')) {
      canvas.drawPath(artStarPath(emblem, 4.5), artFillPaint(const Color(0xFFFFE27A)));
    }
    canvas.drawCircle(poleTop, 2.2, artFillPaint(const Color(0xFFFFD34D)));
  }

  void _window(Canvas canvas, Offset c, double w, double h, int seed, {bool forceDark = false, bool round = false}) {
    final lit = _lit && !forceDark;
    final glow = palette.window;
    final p = round
        ? (Path()..addOval(Rect.fromCircle(center: c, radius: w / 2)))
        : (Path()
            ..moveTo(c.dx - w / 2, c.dy + h / 2)
            ..lineTo(c.dx - w / 2, c.dy - h / 2 + w / 2)
            ..arcToPoint(Offset(c.dx + w / 2, c.dy - h / 2 + w / 2), radius: Radius.circular(w / 2))
            ..lineTo(c.dx + w / 2, c.dy + h / 2)
            ..close());
    if (lit) {
      final flick = t == null ? 1.0 : 0.85 + 0.15 * math.sin(_t * 3 + seed * 1.7);
      canvas.drawCircle(
        c,
        w * 1.3,
        Paint()
          ..shader = RadialGradient(colors: [artAlpha(glow, 0.45 * flick), artAlpha(glow, 0)])
              .createShader(Rect.fromCircle(center: c, radius: w * 1.3)),
      );
      artFillStroke(
        canvas,
        p,
        glow,
        outline: const Color(0xFF7A6A8A),
        stroke: 2.2,
        shader: RadialGradient(colors: [artLighten(glow, 0.12), glow, artDarken(glow, 0.08)])
            .createShader(p.getBounds()),
      );
    } else {
      artFillStroke(canvas, p, _darkWindow, outline: const Color(0xFF6A6078), stroke: 2.2);
    }
    final bar = artStrokePaint(artAlpha(const Color(0xFF7A6A8A), 0.7), 1.6);
    if (!round) {
      canvas.drawLine(Offset(c.dx, c.dy - h / 2 + 2), Offset(c.dx, c.dy + h / 2), bar);
      canvas.drawLine(Offset(c.dx - w / 2, c.dy + 2), Offset(c.dx + w / 2, c.dy + 2), bar);
    } else {
      for (var i = 0; i < 4; i++) {
        final a = i * math.pi / 4;
        canvas.drawLine(
          c + Offset(math.cos(a), math.sin(a)) * (w / 2),
          c - Offset(math.cos(a), math.sin(a)) * (w / 2),
          bar,
        );
      }
    }
  }

  void _flowerBox(Canvas canvas, Offset c, double w) {
    final box = RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: w, height: 7), const Radius.circular(2));
    artFillStroke(canvas, Path()..addRRect(box), _wood, stroke: 1.6);
    for (var i = 0; i < 4; i++) {
      final fx = c.dx - w / 2 + 4 + i * (w - 8) / 3;
      canvas.drawCircle(Offset(fx, c.dy - 5), 3.4, artFillPaint(_leaf));
      canvas.drawCircle(Offset(fx, c.dy - 6), 2.6, artFillPaint(i.isEven ? palette.accent : const Color(0xFFFFE07A)));
    }
  }

  void _wall(Canvas canvas, double x0, double x1, int part, {required int seed}) {
    const top = 156.0;
    const base = 252.0;
    final ok = _ok(part);
    if (ok) {
      final p = Path()..moveTo(x0, base);
      p.lineTo(x0, top);
      const mw = 10.0;
      var x = x0;
      var up = true;
      while (x < x1 - 0.1) {
        final nx = math.min(x + mw, x1);
        if (up) {
          p.lineTo(x, top - 10);
          p.lineTo(nx, top - 10);
          p.lineTo(nx, top);
        } else {
          p.lineTo(nx, top);
        }
        up = !up;
        x = nx;
      }
      p.lineTo(x1, base);
      p.close();
      _stoneFill(canvas, p, true, seed: seed);
      _window(canvas, Offset((x0 + x1) / 2, top + 34), 12, 20, seed);
      if (_has('flower_boxes')) _flowerBox(canvas, Offset((x0 + x1) / 2, top + 48), 20);
    } else {
      _stoneFill(canvas, _brokenRect(x0, x1, top + 6, base, seed), false, seed: seed, cracks: true);
      // hole
      final hole = Path()
        ..moveTo((x0 + x1) / 2 - 8, top + 40)
        ..lineTo((x0 + x1) / 2 + 2, top + 32)
        ..lineTo((x0 + x1) / 2 + 10, top + 44)
        ..lineTo((x0 + x1) / 2 + 4, top + 56)
        ..lineTo((x0 + x1) / 2 - 9, top + 52)
        ..close();
      artFillStroke(canvas, hole, const Color(0xFF6C6478), stroke: 1.8);
    }
  }

  void _keep(Canvas canvas) {
    final ok = _ok(6);
    const x0 = 150.0, x1 = 250.0, top = 112.0, base = 252.0;
    if (ok) {
      _stoneFill(canvas, Path()..addRect(const Rect.fromLTRB(x0, top, x1, base)), true, seed: 9);
      final ledge = RRect.fromRectAndRadius(
        const Rect.fromLTRB(x0 - 8, top - 6, x1 + 8, top + 6),
        const Radius.circular(3),
      );
      _stoneFill(canvas, Path()..addRRect(ledge), true, seed: 59);
      _towerRoof(canvas, 200, top - 6, 128, 74);
      _flagPole(canvas, const Offset(200, top - 6 - 74), 3);
    } else {
      _stoneFill(canvas, _brokenRect(x0, x1, top + 16, base, 9), false, seed: 9, cracks: true);
      // half of a broken roof
      final c = _greyRoof;
      final roof = Path()
        ..moveTo(150, top + 22)
        ..lineTo(176, top - 26)
        ..lineTo(184, top - 10)
        ..lineTo(192, top - 20)
        ..lineTo(198, top + 4)
        ..lineTo(212, top + 14)
        ..lineTo(206, top + 26)
        ..close();
      artFillStroke(canvas, roof, c, stroke: 2.2);
    }
    _window(canvas, const Offset(200, 150), 26, 26, 21, round: true, forceDark: !ok);
    _window(canvas, const Offset(172, 182), 14, 24, 22);
    _window(canvas, const Offset(228, 182), 14, 24, 23, forceDark: !ok);
    if (_has('flower_boxes') && ok) {
      _flowerBox(canvas, const Offset(172, 197), 22);
      _flowerBox(canvas, const Offset(228, 197), 22);
    }
  }

  void _door(Canvas canvas) {
    const c = Offset(200, 226);
    const w = 40.0, h = 52.0;
    final arch = Path()
      ..moveTo(c.dx - w / 2, c.dy + h / 2)
      ..lineTo(c.dx - w / 2, c.dy - h / 2 + w / 2)
      ..arcToPoint(Offset(c.dx + w / 2, c.dy - h / 2 + w / 2), radius: const Radius.circular(w / 2))
      ..lineTo(c.dx + w / 2, c.dy + h / 2)
      ..close();
    // stone frame
    final frame = Path()
      ..moveTo(c.dx - w / 2 - 6, c.dy + h / 2)
      ..lineTo(c.dx - w / 2 - 6, c.dy - h / 2 + w / 2)
      ..arcToPoint(Offset(c.dx + w / 2 + 6, c.dy - h / 2 + w / 2), radius: const Radius.circular(w / 2 + 6))
      ..lineTo(c.dx + w / 2 + 6, c.dy + h / 2)
      ..close();
    _stoneFill(canvas, frame, _ok(1), seed: 77);
    if (_ok(1)) {
      final wood = Color.lerp(_wood, palette.accent, 0.25)!;
      artFillStroke(canvas, arch, wood, stroke: 2.4, shader: artVGrad(arch.getBounds(), wood));
      canvas.save();
      canvas.clipPath(arch);
      final pl = artStrokePaint(artAlpha(artDarken(wood, 0.2), 0.6), 1.6);
      for (var x = c.dx - w / 2 + 10; x < c.dx + w / 2; x += 10) {
        canvas.drawLine(Offset(x, c.dy - h / 2), Offset(x, c.dy + h / 2), pl);
      }
      final hinge = artStrokePaint(const Color(0xFF7A6070), 3);
      canvas.drawLine(Offset(c.dx - w / 2, c.dy - 6), Offset(c.dx - 4, c.dy - 6), hinge);
      canvas.drawLine(Offset(c.dx - w / 2, c.dy + 14), Offset(c.dx - 4, c.dy + 14), hinge);
      canvas.restore();
      canvas.drawCircle(Offset(c.dx + 8, c.dy + 4), 3, artFillPaint(const Color(0xFFFFD34D)));
      canvas.drawPath(artHeartPath(Offset(c.dx, c.dy - h / 2 + 12), 10), artFillPaint(palette.accent));
    } else {
      artFillStroke(canvas, arch, const Color(0xFF453E52), stroke: 2.4);
      // broken planks hanging
      final wood = artDesaturate(_wood, 0.6);
      canvas.save();
      canvas.translate(c.dx - 12, c.dy - 8);
      canvas.rotate(0.35);
      artFillStroke(canvas, Path()..addRect(const Rect.fromLTWH(-5, -16, 10, 36)), wood, stroke: 1.8);
      canvas.restore();
      canvas.save();
      canvas.translate(c.dx + 10, c.dy + 10);
      canvas.rotate(-0.5);
      artFillStroke(canvas, Path()..addRect(const Rect.fromLTWH(-5, -14, 10, 28)), wood, stroke: 1.8);
      canvas.restore();
    }
  }

  void _bridge(Canvas canvas) {
    final wood = _ok(9) ? _wood : artDesaturate(_wood, 0.6);
    if (_ok(9)) {
      final p = Path()
        ..moveTo(180, 252)
        ..lineTo(220, 252)
        ..lineTo(228, 284)
        ..lineTo(172, 284)
        ..close();
      artFillStroke(canvas, p, wood, stroke: 2.4, shader: artVGrad(p.getBounds(), wood));
      canvas.save();
      canvas.clipPath(p);
      final pl = artStrokePaint(artAlpha(artDarken(wood, 0.2), 0.7), 1.6);
      for (var y = 258.0; y < 284; y += 6) {
        canvas.drawLine(Offset(160, y), Offset(240, y), pl);
      }
      canvas.restore();
      final chain = artStrokePaint(const Color(0xFF8A8098), 1.8);
      canvas.drawLine(const Offset(176, 204), const Offset(174, 282), chain);
      canvas.drawLine(const Offset(224, 204), const Offset(226, 282), chain);
    } else {
      final a = Path()
        ..moveTo(180, 252)
        ..lineTo(220, 252)
        ..lineTo(222, 262)
        ..lineTo(210, 266)
        ..lineTo(196, 261)
        ..lineTo(178, 264)
        ..close();
      artFillStroke(canvas, a, wood, stroke: 2.2);
      canvas.save();
      canvas.translate(200, 280);
      canvas.rotate(0.22);
      final b = Path()
        ..moveTo(-26, -6)
        ..lineTo(-10, -9)
        ..lineTo(6, -5)
        ..lineTo(26, -8)
        ..lineTo(28, 6)
        ..lineTo(-28, 6)
        ..close();
      artFillStroke(canvas, b, wood, stroke: 2.2);
      canvas.restore();
    }
  }

  void _rubble(Canvas canvas) {
    for (var i = 0; i < 7; i++) {
      final x = 110 + i * 30.0 + artRand(i + 5) * 12;
      if (x > 168 && x < 232) continue;
      final r = 4 + artRand(i + 9) * 4;
      final rr = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x, 256 - r / 2), width: r * 2.2, height: r * 1.5),
        Radius.circular(r * 0.5),
      );
      artFillStroke(canvas, Path()..addRRect(rr), _grey, stroke: 1.8, outline: const Color(0xFF7C7486));
    }
  }

  void _brokenFountain(Canvas canvas) {
    const c = Offset(60, 276);
    final basin = Path()
      ..moveTo(c.dx - 30, c.dy - 8)
      ..lineTo(c.dx - 8, c.dy - 8)
      ..lineTo(c.dx - 2, c.dy - 2)
      ..lineTo(c.dx + 6, c.dy - 8)
      ..lineTo(c.dx + 30, c.dy - 8)
      ..quadraticBezierTo(c.dx + 30, c.dy + 10, c.dx, c.dy + 10)
      ..quadraticBezierTo(c.dx - 30, c.dy + 10, c.dx - 30, c.dy - 8)
      ..close();
    artFillStroke(canvas, basin, _grey, stroke: 2.2, outline: const Color(0xFF7C7486));
    final piece = RRect.fromRectAndRadius(
      Rect.fromCenter(center: c + const Offset(-12, -16), width: 8, height: 16),
      const Radius.circular(2),
    );
    canvas.save();
    canvas.translate(c.dx + 22, c.dy + 2);
    canvas.rotate(1.2);
    canvas.translate(-(c.dx + 22), -(c.dy + 2));
    artFillStroke(
      canvas,
      Path()..addRRect(piece.shift(const Offset(34, 18))),
      _grey,
      stroke: 1.8,
      outline: const Color(0xFF7C7486),
    );
    canvas.restore();
  }

  void _fountainDraw(Canvas canvas) {
    const c = Offset(60, 276);
    final stone = palette.stone;
    // water jets
    final jet = artStrokePaint(artAlpha(_water, 0.9), 3);
    final ph = t == null ? 0.0 : (_t % 1.0);
    for (final s in [-1.0, 1.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(c.dx, c.dy - 34)
          ..quadraticBezierTo(c.dx + s * 14, c.dy - 50, c.dx + s * 22, c.dy - 12),
        jet,
      );
    }
    canvas.drawLine(Offset(c.dx, c.dy - 34), Offset(c.dx, c.dy - 46), jet);
    for (var i = 0; i < 4; i++) {
      final p = (ph + i / 4) % 1.0;
      final s = i.isEven ? 1.0 : -1.0;
      canvas.drawCircle(
        Offset(c.dx + s * (4 + p * 18), c.dy - 44 + p * 32 - math.sin(p * math.pi) * 8),
        2,
        artFillPaint(artAlpha(_water, 1 - p * 0.6)),
      );
    }
    // pillar + top bowl
    artFillStroke(
      canvas,
      Path()..addRect(Rect.fromCenter(center: c + const Offset(0, -18), width: 8, height: 22)),
      stone,
      stroke: 2,
    );
    final top = Path()
      ..moveTo(c.dx - 12, c.dy - 34)
      ..lineTo(c.dx + 12, c.dy - 34)
      ..quadraticBezierTo(c.dx + 10, c.dy - 26, c.dx, c.dy - 26)
      ..quadraticBezierTo(c.dx - 10, c.dy - 26, c.dx - 12, c.dy - 34)
      ..close();
    _stoneFill(canvas, top, true, seed: 33);
    // basin
    final basin = Path()
      ..moveTo(c.dx - 32, c.dy - 8)
      ..lineTo(c.dx + 32, c.dy - 8)
      ..quadraticBezierTo(c.dx + 32, c.dy + 12, c.dx, c.dy + 12)
      ..quadraticBezierTo(c.dx - 32, c.dy + 12, c.dx - 32, c.dy - 8)
      ..close();
    _stoneFill(canvas, basin, true, seed: 34);
    canvas.drawOval(Rect.fromCenter(center: c + const Offset(0, -8), width: 60, height: 8), artFillPaint(_water));
    canvas.drawOval(
      Rect.fromCenter(center: c + const Offset(0, -8), width: 60, height: 8),
      artStrokePaint(artOutline(stone), 1.6),
    );
  }

  // --------------------------------------------------------------------------
  void _rainbowArc(Canvas canvas) {
    const colors = [
      Color(0xFFFF9AA8),
      Color(0xFFFFC48A),
      Color(0xFFFFE68A),
      Color(0xFFA8E6A3),
      Color(0xFF9FD3FF),
      Color(0xFFC6A8FF),
    ];
    const c = Offset(200, 262);
    for (var i = 0; i < colors.length; i++) {
      final r = 236.0 - i * 11;
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        math.pi,
        math.pi,
        false,
        artStrokePaint(artAlpha(colors[i], 0.75), 11.5)..strokeCap = StrokeCap.butt,
      );
    }
    // cloud feet
    for (final x in [-30.0, 346.0]) {
      artFillStroke(
        canvas,
        artCloudPath(Offset(x, 262), 90),
        const Color(0xFFFFFFFF),
        outline: const Color(0xFFD9D0EE),
        stroke: 2,
      );
    }
  }

  void _fireworks(Canvas canvas) {
    const spots = [Offset(58, 40), Offset(340, 36), Offset(262, 18), Offset(130, 22)];
    final cols = [palette.accent, const Color(0xFFFFD34D), const Color(0xFF7FD8E0), palette.roof];
    for (var i = 0; i < spots.length; i++) {
      final ph = t == null ? 0.75 : ((_t / 2.2) + i * 0.27) % 1.0;
      final rad = 6 + 22 * Curves.easeOut.transform(ph);
      final alpha = ph < 0.7 ? 1.0 : (1 - ph) / 0.3;
      final col = cols[i % cols.length];
      for (var k = 0; k < 10; k++) {
        final a = k * math.pi / 5;
        final p1 = spots[i] + Offset(math.cos(a), math.sin(a)) * rad * 0.45;
        final p2 = spots[i] + Offset(math.cos(a), math.sin(a)) * rad;
        canvas.drawLine(p1, p2, artStrokePaint(artAlpha(col, alpha), 2.6));
        canvas.drawCircle(p2, 2, artFillPaint(artAlpha(const Color(0xFFFFFFFF), alpha)));
      }
      canvas.drawPath(artSparklePath(spots[i], 4), artFillPaint(artAlpha(col, alpha)));
    }
  }

  void _garland(Canvas canvas, {int? only}) {
    final cols = [palette.accent, const Color(0xFFFFE07A), const Color(0xFF8FDCE6), palette.roof];
    const segs = [(Offset(100, 112), Offset(150, 126)), (Offset(250, 126), Offset(300, 112))];
    for (final seg in only == null ? segs : [segs[only]]) {
      final a = seg.$1, b = seg.$2;
      final mid = Offset((a.dx + b.dx) / 2, math.max(a.dy, b.dy) + 18);
      canvas.drawPath(
        Path()
          ..moveTo(a.dx, a.dy)
          ..quadraticBezierTo(mid.dx, mid.dy, b.dx, b.dy),
        artStrokePaint(const Color(0xFF9A88B0), 1.4),
      );
      for (var i = 1; i < 6; i++) {
        final tt = i / 6;
        final x = (1 - tt) * (1 - tt) * a.dx + 2 * (1 - tt) * tt * mid.dx + tt * tt * b.dx;
        final y = (1 - tt) * (1 - tt) * a.dy + 2 * (1 - tt) * tt * mid.dy + tt * tt * b.dy;
        final f = Path()
          ..moveTo(x - 4, y)
          ..lineTo(x + 4, y)
          ..lineTo(x, y + 9)
          ..close();
        artFillStroke(canvas, f, cols[i % cols.length], stroke: 1.2);
      }
    }
  }

  void _lanterns(Canvas canvas) {
    for (final x in const [162.0, 238.0]) {
      const y = 214.0;
      canvas.drawLine(
        Offset(x, y - 14),
        Offset(x + (x < 200 ? 10 : -10), y - 14),
        artStrokePaint(const Color(0xFF6A5A78), 2),
      );
      canvas.drawLine(Offset(x, y - 14), Offset(x, y - 8), artStrokePaint(const Color(0xFF6A5A78), 1.6));
      final flick = t == null ? 1.0 : 0.8 + 0.2 * math.sin(_t * 5 + x);
      canvas.drawCircle(
        Offset(x, y),
        16,
        Paint()
          ..shader = RadialGradient(colors: [artAlpha(palette.window, 0.55 * flick), artAlpha(palette.window, 0)])
              .createShader(Rect.fromCircle(center: Offset(x, y), radius: 16)),
      );
      final body = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x, y), width: 10, height: 14),
        const Radius.circular(4),
      );
      artFillStroke(canvas, Path()..addRRect(body), palette.window, outline: const Color(0xFF6A5A78), stroke: 1.6);
      canvas.drawRect(
        Rect.fromCenter(center: Offset(x, y - 8), width: 12, height: 3),
        artFillPaint(const Color(0xFF6A5A78)),
      );
    }
  }

  void _topiary(Canvas canvas, {List<double> xs = const [136.0, 264.0]}) {
    for (final x in xs) {
      final pot = Path()
        ..moveTo(x - 7, 258)
        ..lineTo(x + 7, 258)
        ..lineTo(x + 5, 268)
        ..lineTo(x - 5, 268)
        ..close();
      artFillStroke(canvas, pot, const Color(0xFFE59A7A), stroke: 1.6);
      canvas.drawLine(Offset(x, 258), Offset(x, 240), artStrokePaint(const Color(0xFF9A6A4A), 2));
      for (final b in [(Offset(x, 248), 7.0), (Offset(x, 234), 9.0)]) {
        final r = Rect.fromCircle(center: b.$1, radius: b.$2);
        artFillStroke(canvas, Path()..addOval(r), _leaf, stroke: 1.8, shader: artBallGrad(r, _leaf));
      }
    }
  }

  void _statue(Canvas canvas) {
    canvas.save();
    canvas.translate(112, 282);
    canvas.scale(1.35);
    canvas.translate(-112, -282);
    _statueInner(canvas);
    canvas.restore();
  }

  void _statueInner(Canvas canvas) {
    const c = Offset(112, 276);
    final ped = RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: 22, height: 14), const Radius.circular(2));
    _stoneFill(canvas, Path()..addRRect(ped), true, seed: 41);
    const m = Color(0xFFF4F0FA);
    // tiny unicorn silhouette (side view)
    final body = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: c + const Offset(-1, -15), width: 16, height: 9),
          const Radius.circular(4.5),
        ),
      );
    final head = Path()
      ..moveTo(c.dx + 4, c.dy - 18)
      ..lineTo(c.dx + 8, c.dy - 28)
      ..quadraticBezierTo(c.dx + 14, c.dy - 28, c.dx + 13, c.dy - 23)
      ..lineTo(c.dx + 8, c.dy - 17)
      ..close();
    final all = Path.combine(PathOperation.union, body, head);
    for (final lx in [-7.0, -3.0, 3.0, 6.0]) {
      all.addRect(Rect.fromLTWH(c.dx + lx - 1, c.dy - 12, 2.4, 5));
    }
    artFillStroke(canvas, all, m, outline: const Color(0xFFA89CBE), stroke: 1.6);
    canvas.drawLine(
      Offset(c.dx + 10, c.dy - 28),
      Offset(c.dx + 13, c.dy - 35),
      artStrokePaint(const Color(0xFFFFD34D), 2),
    );
    canvas.drawLine(Offset(c.dx - 9, c.dy - 16), Offset(c.dx - 13, c.dy - 10), artStrokePaint(palette.accent, 2.4));
  }

  void _pond(Canvas canvas, {bool water = true}) {
    const c = Offset(336, 280);
    final pond = Rect.fromCenter(center: c, width: 92, height: 26);
    if (water) {
      artFillStroke(canvas, Path()..addOval(pond), _water, stroke: 2, shader: artVGrad(pond, _water));
    }
    for (var i = 0; i < 2; i++) {
      final x = c.dx - 18 + i * 30 + _wave(6, i * 2.0) * 6;
      final y = c.dy - 2;
      final dir = i.isEven ? 1.0 : -1.0;
      final swan = Path()
        ..moveTo(x - 9 * dir, y)
        ..quadraticBezierTo(x - 10 * dir, y - 8, x, y - 6)
        ..lineTo(x + 4 * dir, y - 6)
        ..quadraticBezierTo(x + 6 * dir, y - 12, x + 4 * dir, y - 17)
        ..quadraticBezierTo(x + 6 * dir, y - 21, x + 9 * dir, y - 17)
        ..quadraticBezierTo(x + 9 * dir, y - 12, x + 9 * dir, y - 4)
        ..quadraticBezierTo(x + 8 * dir, y + 1, x - 9 * dir, y)
        ..close();
      artFillStroke(canvas, swan, const Color(0xFFFFFFFF), outline: const Color(0xFFA9A0C0), stroke: 1.5);
      canvas.drawLine(
        Offset(x + 9 * dir, y - 17.5),
        Offset(x + 12.5 * dir, y - 16.5),
        artStrokePaint(const Color(0xFFFFA64D), 2),
      );
      canvas.drawCircle(Offset(x + 6.8 * dir, y - 17.5), 0.9, artFillPaint(const Color(0xFF3A2A4A)));
    }
  }

  void _balloons(Canvas canvas) {
    final cols = [palette.accent, const Color(0xFFFFD34D), const Color(0xFF7FD8E0), palette.roof];
    const anchor = Offset(372, 250);
    for (var i = 0; i < 4; i++) {
      final b = Offset(356 + i * 11.0 + _wave(3, i.toDouble()) * 2, 172 - (i.isEven ? 0 : 18) - i * 3.0);
      canvas.drawPath(
        Path()
          ..moveTo(anchor.dx, anchor.dy)
          ..quadraticBezierTo(anchor.dx + (b.dx - anchor.dx) * 0.3 - 6, (anchor.dy + b.dy) / 2, b.dx, b.dy + 13),
        artStrokePaint(const Color(0xFF8A7A9A), 1.1),
      );
      final r = Rect.fromCenter(center: b, width: 18, height: 23);
      artFillStroke(canvas, Path()..addOval(r), cols[i], stroke: 1.8, shader: artBallGrad(r, cols[i]));
      canvas.drawOval(
        Rect.fromCenter(center: b + const Offset(-3.5, -5), width: 4, height: 6),
        artFillPaint(artAlpha(const Color(0xFFFFFFFF), 0.7)),
      );
    }
  }

  // --------------------------------------------------------------------------
  // Décorations posées sur le château illustré : chaque dessin vectoriel est
  // transporté (translation + échelle) à son emplacement dans la toile 1536×1024.

  void _at(Canvas canvas, Offset to, double k, Offset from, void Function() draw) {
    canvas.save();
    canvas.translate(to.dx, to.dy);
    canvas.scale(k);
    canvas.translate(-from.dx, -from.dy);
    draw();
    canvas.restore();
  }

  /// Rebords des fenêtres du château illustré (centre, bas de l'appui).
  static const _sills = [
    Offset(337, 542), Offset(337, 653), Offset(458, 674), Offset(528, 674), Offset(648, 519), //
    Offset(892, 519), Offset(1003, 674), Offset(1063, 674), Offset(1171, 543), Offset(1171, 653),
  ];

  /// Emblème de chaque drapeau illustré (sur le tissu, près du mât).
  static const _flagCloths = [Offset(392, 186), Offset(818, 167), Offset(1204, 186)];

  void _illustratedDecor(Canvas canvas) {
    if (_has('fireworks')) _at(canvas, const Offset(96, 10), 3.29, Offset.zero, () => _fireworks(canvas));
    final emblem = _has('flags_hearts') || _has('flags_stars');
    if (emblem) {
      if (IllustratedCastle.flagsVisible(restored, decorations)) {
        for (final c in _flagCloths) {
          if (_has('flags_hearts')) {
            canvas.drawPath(artHeartPath(c, 24), artFillPaint(const Color(0xFFFFFFFF)));
          } else {
            canvas.drawPath(artStarPath(c, 13), artFillPaint(const Color(0xFFFFE27A)));
          }
        }
      } else {
        // Pas encore de toits : petits mâts sur le haut des tours et du donjon.
        for (final (i, top) in const [Offset(346, 396), Offset(769, 300), Offset(1157, 396)].indexed) {
          _at(canvas, top, 3.0, Offset.zero, () => _flagPole(canvas, Offset.zero, i));
        }
      }
    }
    if (_has('garland')) {
      _at(canvas, const Offset(497, 500), 3.0, const Offset(125, 119), () => _garland(canvas, only: 0));
      _at(canvas, const Offset(1027, 500), 3.0, const Offset(275, 119), () => _garland(canvas, only: 1));
    }
    if (_has('flower_boxes')) {
      for (final s in _sills) {
        _at(canvas, s + const Offset(0, 6), 2.6, Offset.zero, () => _flowerBox(canvas, Offset.zero, 21));
      }
    }
    if (_has('lanterns')) _at(canvas, const Offset(769, 575), 4.2, const Offset(200, 214), () => _lanterns(canvas));
    if (_has('topiary')) {
      _at(canvas, const Offset(520, 772), 2.6, const Offset(136, 268), () => _topiary(canvas, xs: const [136]));
      _at(canvas, const Offset(1025, 772), 2.6, const Offset(264, 268), () => _topiary(canvas, xs: const [264]));
    }
    if (_has('statue_unicorn')) _at(canvas, const Offset(212, 806), 3.4, const Offset(112, 282), () => _statue(canvas));
    if (_has('pond_swans')) {
      _at(canvas, const Offset(390, 842), 3.2, const Offset(336, 280), () => _pond(canvas, water: false));
    }
    if (_has('balloons')) _at(canvas, const Offset(1335, 745), 2.8, const Offset(372, 250), () => _balloons(canvas));
  }

  @override
  bool shouldRepaint(covariant CastlePainter old) =>
      old.illustrated != illustrated ||
      old.t != t ||
      old.restored != restored ||
      old.palette != palette ||
      !_setEq(old.decorations, decorations);
}

bool _setEq<T>(Set<T> a, Set<T> b) => a.length == b.length && a.containsAll(b);
