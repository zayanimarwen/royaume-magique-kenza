// Layered full-screen backgrounds for the six worlds of the kingdom.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../design/theme_kit.dart';
import '../graphics/asset_registry.dart';
import '../graphics/graphic_image.dart';
import 'art_common.dart';

enum SceneKind { princess, unicorn, forest, mermaid, snow, candy }

/// French names of the worlds.
const Map<SceneKind, String> sceneKindLabels = {
  SceneKind.princess: 'Royaume des princesses',
  SceneKind.unicorn: 'Monde des licornes',
  SceneKind.forest: 'Forêt enchantée',
  SceneKind.mermaid: 'Royaume des sirènes',
  SceneKind.snow: 'Royaume des neiges',
  SceneKind.candy: 'Monde des bonbons',
};

/// Full-screen illustrated background with an optional child on top.
class SceneryBackground extends StatefulWidget {
  const SceneryBackground({
    super.key,
    required this.kind,
    required this.sky,
    this.ground = const Color(0xFFA6E3A1),
    this.animate = true,
    this.child,
    this.illustration,
  });

  /// Convenience constructor using the default colors of [kind].
  SceneryBackground.themed({
    Key? key,
    required SceneKind kind,
    bool animate = true,
    Widget? child,
    String? illustration,
  }) : this(
         key: key,
         kind: kind,
         sky: defaultSky(kind),
         ground: defaultGround(kind),
         animate: animate,
         child: child,
         illustration: illustration,
       );

  final SceneKind kind;

  /// Sky (or water) gradient colors, top to bottom. At least one color.
  final List<Color> sky;
  final Color ground;
  final bool animate;
  final Widget? child;

  /// Décor illustré (identifiant du registre) utilisé avec le thème des
  /// princesses ; les autres thèmes affichent leur kit (ThemeKit), ou leur
  /// décor dessiné si le kit n'est pas embarqué.
  final String? illustration;

  static List<Color> defaultSky(SceneKind kind) => switch (kind) {
    SceneKind.princess => const [Color(0xFFBFD9FF), Color(0xFFF6DDF6), Color(0xFFFFEDE6)],
    SceneKind.unicorn => const [Color(0xFFB9A8F5), Color(0xFFF2C6EC), Color(0xFFFFE6F2)],
    SceneKind.forest => const [Color(0xFF9FD8D2), Color(0xFFD9F0D8), Color(0xFFF4F7DA)],
    SceneKind.mermaid => const [Color(0xFF8EE3EF), Color(0xFF4FB6D6), Color(0xFF3E7FC0)],
    SceneKind.snow => const [Color(0xFFB8D4FF), Color(0xFFDCE8FF), Color(0xFFF4F0FF)],
    SceneKind.candy => const [Color(0xFFFFC7E1), Color(0xFFFFE3EE), Color(0xFFFFF4E0)],
  };

  static Color defaultGround(SceneKind kind) => switch (kind) {
    SceneKind.princess => const Color(0xFFA6E3A1),
    SceneKind.unicorn => const Color(0xFFC9B8FF),
    SceneKind.forest => const Color(0xFF86CF8E),
    SceneKind.mermaid => const Color(0xFFF6DDB0),
    SceneKind.snow => const Color(0xFFF6FAFF),
    SceneKind.candy => const Color(0xFFFFB3CF),
  };

  @override
  State<SceneryBackground> createState() => _SceneryBackgroundState();
}

class _SceneryBackgroundState extends State<SceneryBackground> with SingleTickerProviderStateMixin {
  late final ArtClock _clock = ArtClock(this, running: widget.animate);

  @override
  void didUpdateWidget(covariant SceneryBackground oldWidget) {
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
    // Thèmes autres que les princesses : kit illustré (ciel, premier plan, particules).
    final kit = ThemeKit.of(widget.kind);
    if (kit != null) return ThemeKitBackdrop(kit: kit, animate: widget.animate, child: widget.child);
    final ill = widget.illustration;
    if (ill != null && widget.kind == SceneKind.princess && AssetRegistry.instance.has(ill)) {
      return Stack(
        fit: StackFit.expand,
        children: [
          GraphicImage(ill, fit: BoxFit.cover, fallback: (_) => const SizedBox()),
          if (widget.child != null) widget.child!,
        ],
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: _clock.controller,
            builder: (context, _) => CustomPaint(
              painter: SceneryPainter(
                kind: widget.kind,
                sky: widget.sky,
                ground: widget.ground,
                t: widget.animate ? _clock.seconds : null,
              ),
            ),
          ),
        ),
        if (widget.child != null) widget.child!,
      ],
    );
  }
}

class SceneryPainter extends CustomPainter {
  SceneryPainter({required this.kind, required this.sky, required this.ground, this.t});

  final SceneKind kind;
  final List<Color> sky;
  final Color ground;
  final double? t;

  double get _t => t ?? 0;
  late double w;
  late double h;

  /// Unit relative to the shortest side, so motifs keep their proportions.
  late double u;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    w = size.width;
    h = size.height;
    u = math.min(w, h) / 100;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final colors = sky.isEmpty ? SceneryBackground.defaultSky(kind) : (sky.length == 1 ? [sky.first, sky.first] : sky);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ).createShader(Offset.zero & size),
    );
    switch (kind) {
      case SceneKind.princess:
        _princess(canvas);
      case SceneKind.unicorn:
        _unicorn(canvas);
      case SceneKind.forest:
        _forest(canvas);
      case SceneKind.mermaid:
        _mermaid(canvas);
      case SceneKind.snow:
        _snow(canvas);
      case SceneKind.candy:
        _candy(canvas);
    }
    canvas.restore();
  }

  Color get _skyMid => sky.isEmpty ? const Color(0xFFE8E0FF) : sky[sky.length ~/ 2];

  /// A far layer color: ground blended toward the sky.
  Color _far(double k) => Color.lerp(ground, _skyMid, k)!;

  // ---- shared motifs --------------------------------------------------------
  Path _hills(double baseY, double amp, double waves, double phase) {
    final p = Path()..moveTo(0, h);
    p.lineTo(0, baseY);
    const steps = 40;
    for (var i = 0; i <= steps; i++) {
      final x = w * i / steps;
      final y = baseY - amp * (0.5 + 0.5 * math.sin(i / steps * math.pi * waves + phase));
      p.lineTo(x, y);
    }
    p.lineTo(w, h);
    p.close();
    return p;
  }

  void _layer(Canvas canvas, Path p, Color c, {bool outline = true}) {
    final r = p.getBounds();
    canvas.drawPath(
      p,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [artLighten(c, 0.05), artDarken(c, 0.05)],
        ).createShader(Rect.fromLTRB(r.left, r.top, r.right, h)),
    );
    if (outline) canvas.drawPath(p, artStrokePaint(artAlpha(artDarken(c, 0.12), 0.6), 0.5 * u));
  }

  void _clouds(
    Canvas canvas, {
    int count = 4,
    double yMax = 0.35,
    Color color = const Color(0xFFFFFFFF),
    double speed = 1,
  }) {
    for (var i = 0; i < count; i++) {
      final cw = (18 + artRand(i * 3 + 1) * 16) * u;
      final span = w + cw * 2;
      final x = ((artRand(i * 7 + 2) * span + _t * (1.5 + i * 0.6) * u * speed) % span) - cw;
      final y = h * (0.08 + artRand(i * 5 + 3) * yMax);
      final p = artCloudPath(Offset(x, y), cw);
      canvas.drawPath(p.shift(Offset(0, 0.8 * u)), artFillPaint(artAlpha(artDarken(color, 0.1), 0.25)));
      canvas.drawPath(p, artFillPaint(artAlpha(color, 0.92)));
    }
  }

  void _sun(Canvas canvas, Offset c, double r, Color col) {
    canvas.drawCircle(
      c,
      r * 2.2,
      Paint()
        ..shader = RadialGradient(colors: [artAlpha(col, 0.5), artAlpha(col, 0)])
            .createShader(Rect.fromCircle(center: c, radius: r * 2.2)),
    );
    canvas.drawCircle(c, r, artFillPaint(col));
  }

  void _flowersDots(Canvas canvas, double yTop, int n, List<Color> cols) {
    for (var i = 0; i < n; i++) {
      final x = artRand(i * 11 + 4) * w;
      final y = yTop + artRand(i * 13 + 5) * (h - yTop);
      final r = (0.7 + artRand(i) * 0.5) * u;
      final c = cols[i % cols.length];
      for (var k = 0; k < 5; k++) {
        final a = k * 2 * math.pi / 5;
        canvas.drawCircle(Offset(x, y) + Offset(math.cos(a), math.sin(a)) * r, r * 0.75, artFillPaint(c));
      }
      canvas.drawCircle(Offset(x, y), r * 0.6, artFillPaint(const Color(0xFFFFD45A)));
    }
  }

  // ---- 1. princess kingdom --------------------------------------------------
  void _princess(Canvas canvas) {
    _sun(canvas, Offset(w * 0.84, h * 0.14), 7 * u, const Color(0xFFFFF0B3));
    _clouds(canvas, count: 4);
    // distant castle, half hidden behind the far hill
    _distantCastle(canvas, Offset(w * 0.68, h * 0.66), 12 * u, Color.lerp(_skyMid, const Color(0xFFE2D2FA), 0.7)!);
    _layer(canvas, _hills(h * 0.62, 10 * u, 2.2, 0.4), _far(0.55));
    _layer(canvas, _hills(h * 0.72, 7 * u, 1.6, 2.2), _far(0.25));
    _layer(canvas, _hills(h * 0.82, 6 * u, 1.3, 4.1), ground);
    _flowersDots(canvas, h * 0.84, 18, const [Color(0xFFFFFFFF), Color(0xFFFF9EC8), Color(0xFFC6A8FF)]);
  }

  void _distantCastle(Canvas canvas, Offset base, double s, Color c) {
    final body = artDarken(c, 0.04);
    final roof = Color.lerp(c, const Color(0xFFB98CF5), 0.55)!;
    void tower(double x, double tw, double th) {
      canvas.drawRect(
        Rect.fromLTWH(base.dx + x * s - tw * s / 2, base.dy - th * s, tw * s, th * s),
        artFillPaint(body),
      );
      final r = Path()
        ..moveTo(base.dx + x * s - tw * s * 0.7, base.dy - th * s)
        ..lineTo(base.dx + x * s, base.dy - th * s - tw * s * 1.4)
        ..lineTo(base.dx + x * s + tw * s * 0.7, base.dy - th * s)
        ..close();
      canvas.drawPath(r, artFillPaint(roof));
      // flag
      final top = Offset(base.dx + x * s, base.dy - th * s - tw * s * 1.4);
      canvas.drawLine(top, top - Offset(0, 0.3 * s), artStrokePaint(artDarken(c, 0.2), 0.12 * s));
      final wv = t == null ? 0.0 : math.sin(_t * 3 + x * 4) * 0.04 * s;
      final f = Path()
        ..moveTo(top.dx, top.dy - 0.3 * s)
        ..lineTo(top.dx + 0.32 * s, top.dy - 0.24 * s + wv)
        ..lineTo(top.dx, top.dy - 0.16 * s)
        ..close();
      canvas.drawPath(f, artFillPaint(const Color(0xFFFF8FC0)));
    }

    canvas.drawRect(Rect.fromLTWH(base.dx - 0.9 * s, base.dy - 0.6 * s, 1.8 * s, 0.6 * s), artFillPaint(body));
    tower(-0.85, 0.42, 1.0);
    tower(0.85, 0.42, 1.0);
    tower(0, 0.6, 1.3);
    canvas.drawCircle(
      Offset(base.dx, base.dy - 0.9 * s),
      0.1 * s,
      artFillPaint(artAlpha(const Color(0xFFFFF2B0), 0.9)),
    );
  }

  // ---- 2. unicorn world -----------------------------------------------------
  void _unicorn(Canvas canvas) {
    // stars
    for (var i = 0; i < 26; i++) {
      final x = artRand(i * 3 + 7) * w;
      final y = artRand(i * 5 + 9) * h * 0.45;
      final tw = t == null ? 0.7 : 0.5 + 0.5 * math.sin(_t * (1.5 + artRand(i) * 2) + i);
      final r = (0.6 + artRand(i * 2) * 1.0) * u * (0.6 + 0.5 * tw);
      canvas.drawPath(
        artSparklePath(Offset(x, y), r * 1.6),
        artFillPaint(artAlpha(const Color(0xFFFFFFFF), 0.5 + 0.5 * tw)),
      );
    }
    // rainbow
    const rb = [
      Color(0xFFFF9AA8),
      Color(0xFFFFC48A),
      Color(0xFFFFE68A),
      Color(0xFFA8E6A3),
      Color(0xFF9FD3FF),
      Color(0xFFC6A8FF),
    ];
    final c = Offset(w * 0.5, h * 0.82);
    final r0 = math.max(w * 0.42, h * 0.5);
    final band = r0 * 0.055;
    for (var i = 0; i < rb.length; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r0 - i * band),
        math.pi,
        math.pi,
        false,
        artStrokePaint(artAlpha(rb[i], 0.8), band * 1.02)..strokeCap = StrokeCap.butt,
      );
    }
    _clouds(canvas, count: 5, yMax: 0.3, speed: 0.8);
    _layer(canvas, _hills(h * 0.78, 6 * u, 1.8, 1.0), _far(0.3));
    _layer(canvas, _hills(h * 0.86, 5 * u, 1.4, 3.0), ground);
    // cloud floor
    for (var i = 0; i < 7; i++) {
      final cw = (24 + artRand(i + 30) * 14) * u;
      final x = w * (i / 6) - cw / 2 + (t == null ? 0 : math.sin(_t * 0.3 + i) * u);
      final p = artCloudPath(Offset(x, h + 2 * u), cw);
      canvas.drawPath(p, artFillPaint(const Color(0xFFFFFFFF)));
      canvas.drawPath(p, artStrokePaint(const Color(0xFFE4DAF7), 0.4 * u));
    }
  }

  // ---- 3. enchanted forest --------------------------------------------------
  void _forest(Canvas canvas) {
    _sun(canvas, Offset(w * 0.2, h * 0.14), 6 * u, const Color(0xFFFFF6C8));
    // far tree line
    final farC = _far(0.5);
    for (var i = 0; i < 12; i++) {
      final x = w * (i / 11);
      final r = (7 + artRand(i + 3) * 5) * u;
      canvas.drawCircle(Offset(x, h * 0.6 - artRand(i) * 4 * u), r, artFillPaint(farC));
    }
    _layer(canvas, _hills(h * 0.66, 3 * u, 2.5, 0.2), farC, outline: false);
    // mid trees
    final mid = _far(0.25);
    for (var i = 0; i < 6; i++) {
      final x = w * (0.08 + i * 0.18) + artRand(i + 10) * 4 * u;
      _tree(
        canvas,
        Offset(x, h * 0.74),
        (13 + artRand(i + 20) * 5) * u,
        mid,
        artDarken(Color.lerp(const Color(0xFFB08868), _skyMid, 0.35)!, 0.0),
      );
    }
    _layer(canvas, _hills(h * 0.8, 4 * u, 1.7, 1.4), ground);
    // big front trees at the sides
    _tree(canvas, Offset(w * 0.04, h * 0.98), 26 * u, artDarken(ground, 0.08), const Color(0xFFA9774F));
    _tree(canvas, Offset(w * 0.97, h * 0.96), 22 * u, artDarken(ground, 0.05), const Color(0xFFA9774F));
    // mushrooms
    _mushroom(canvas, Offset(w * 0.22, h * 0.9), 5 * u, const Color(0xFFFF7E8A));
    _mushroom(canvas, Offset(w * 0.27, h * 0.92), 3.2 * u, const Color(0xFFC6A8FF));
    _mushroom(canvas, Offset(w * 0.74, h * 0.88), 4.2 * u, const Color(0xFFFF9EC8));
    _flowersDots(canvas, h * 0.86, 10, const [Color(0xFFFFFFFF), Color(0xFFFFE07A)]);
    // fireflies
    for (var i = 0; i < 12; i++) {
      final bx = artRand(i * 7 + 1) * w;
      final by = h * (0.35 + artRand(i * 3 + 2) * 0.5);
      final dx = t == null ? 0.0 : math.sin(_t * 0.7 + i * 1.3) * 4 * u;
      final dy = t == null ? 0.0 : math.cos(_t * 0.9 + i * 2.1) * 3 * u;
      final glow = t == null ? 0.8 : 0.4 + 0.6 * (0.5 + 0.5 * math.sin(_t * 2.3 + i * 1.9));
      final p = Offset(bx + dx, by + dy);
      canvas.drawCircle(
        p,
        2.4 * u,
        Paint()
          ..shader = RadialGradient(
            colors: [artAlpha(const Color(0xFFFFF59A), 0.8 * glow), artAlpha(const Color(0xFFFFF59A), 0)],
          ).createShader(Rect.fromCircle(center: p, radius: 2.4 * u)),
      );
      canvas.drawCircle(p, 0.55 * u, artFillPaint(artAlpha(const Color(0xFFFFFFE0), glow)));
    }
  }

  void _tree(Canvas canvas, Offset base, double s, Color leaf, Color trunk) {
    final tr = Path()
      ..moveTo(base.dx - s * 0.1, base.dy)
      ..lineTo(base.dx - s * 0.07, base.dy - s * 0.9)
      ..lineTo(base.dx + s * 0.07, base.dy - s * 0.9)
      ..lineTo(base.dx + s * 0.1, base.dy)
      ..close();
    canvas.drawPath(tr, artFillPaint(trunk));
    canvas.drawPath(tr, artStrokePaint(artAlpha(artDarken(trunk, 0.15), 0.7), s * 0.02));
    var crown = Path();
    for (final b in [
      (const Offset(0, -1.15), 0.42),
      (const Offset(-0.32, -0.92), 0.32),
      (const Offset(0.32, -0.92), 0.32),
      (const Offset(-0.15, -1.45), 0.3),
      (const Offset(0.18, -1.4), 0.3),
    ]) {
      crown = Path.combine(
        PathOperation.union,
        crown,
        Path()..addOval(Rect.fromCircle(center: base + b.$1 * s, radius: b.$2 * s)),
      );
    }
    final r = crown.getBounds();
    canvas.drawPath(crown, Paint()..shader = artBallGrad(r, leaf, light: 0.08, dark: 0.08));
    canvas.drawPath(crown, artStrokePaint(artAlpha(artDarken(leaf, 0.15), 0.6), s * 0.02));
    canvas.drawCircle(base + Offset(-0.15, -1.3) * s, s * 0.06, artFillPaint(artAlpha(const Color(0xFFFFFFFF), 0.35)));
  }

  void _mushroom(Canvas canvas, Offset base, double s, Color cap) {
    final stem = RRect.fromRectAndRadius(
      Rect.fromLTWH(base.dx - s * 0.35, base.dy - s * 1.1, s * 0.7, s * 1.1),
      Radius.circular(s * 0.3),
    );
    artFillStroke(canvas, Path()..addRRect(stem), const Color(0xFFFFF4E4), stroke: s * 0.1);
    final c = Path()
      ..moveTo(base.dx - s, base.dy - s * 0.95)
      ..quadraticBezierTo(base.dx - s, base.dy - s * 2.1, base.dx, base.dy - s * 2.1)
      ..quadraticBezierTo(base.dx + s, base.dy - s * 2.1, base.dx + s, base.dy - s * 0.95)
      ..quadraticBezierTo(base.dx, base.dy - s * 0.75, base.dx - s, base.dy - s * 0.95)
      ..close();
    artFillStroke(canvas, c, cap, stroke: s * 0.1, shader: artBallGrad(c.getBounds(), cap));
    for (final d in const [Offset(-0.45, -1.45), Offset(0.2, -1.75), Offset(0.55, -1.25)]) {
      canvas.drawCircle(base + d * s, s * 0.16, artFillPaint(const Color(0xFFFFFFFF)));
    }
  }

  // ---- 4. mermaid kingdom ---------------------------------------------------
  void _mermaid(Canvas canvas) {
    // light rays
    for (var i = 0; i < 5; i++) {
      final x = w * (0.1 + i * 0.22) + (t == null ? 0 : math.sin(_t * 0.4 + i) * 2 * u);
      final ray = Path()
        ..moveTo(x - 3 * u, 0)
        ..lineTo(x + 4 * u, 0)
        ..lineTo(x + 16 * u, h * 0.8)
        ..lineTo(x + 2 * u, h * 0.8)
        ..close();
      canvas.drawPath(
        ray,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [artAlpha(const Color(0xFFFFFFFF), 0.22), artAlpha(const Color(0xFFFFFFFF), 0)],
          ).createShader(Rect.fromLTWH(0, 0, w, h * 0.8)),
      );
    }
    // far rocks
    _layer(canvas, _hills(h * 0.78, 8 * u, 2.4, 0.5), Color.lerp(ground, _skyMid, 0.6)!, outline: false);
    // seaweed (swaying)
    for (var i = 0; i < 7; i++) {
      final x = w * (0.04 + i * 0.155) + artRand(i + 3) * 3 * u;
      final height = (18 + artRand(i + 8) * 14) * u;
      _seaweed(
        canvas,
        Offset(x, h * 0.9),
        height,
        i.isEven ? const Color(0xFF6FD39A) : const Color(0xFF4FBF9A),
        i.toDouble(),
      );
    }
    // sand
    _layer(canvas, _hills(h * 0.86, 3 * u, 2.0, 1.2), ground);
    // coral
    _coral(canvas, Offset(w * 0.16, h * 0.9), 11 * u, const Color(0xFFFF8FA8));
    _coral(canvas, Offset(w * 0.84, h * 0.92), 13 * u, const Color(0xFFFFA77A));
    _coral(canvas, Offset(w * 0.6, h * 0.93), 7 * u, const Color(0xFFC6A0FF));
    // shells & starfish
    _shell(canvas, Offset(w * 0.32, h * 0.95), 2.8 * u, const Color(0xFFFFD1DC));
    _shell(canvas, Offset(w * 0.7, h * 0.97), 2.2 * u, const Color(0xFFFFE6C4));
    canvas.drawPath(
      artStarPath(Offset(w * 0.45, h * 0.94), 3 * u, innerRatio: 0.45),
      artFillPaint(const Color(0xFFFFA07A)),
    );
    // bubbles rising
    for (var i = 0; i < 14; i++) {
      final speed = (5 + artRand(i * 3) * 6) * u;
      final x0 = artRand(i * 9 + 1) * w;
      final span = h * 1.1;
      final y = h - ((artRand(i * 4) * span + _t * speed) % span);
      final x = x0 + (t == null ? 0 : math.sin(_t * 1.5 + i) * 1.5 * u);
      final r = (0.8 + artRand(i * 5) * 1.6) * u;
      canvas.drawCircle(Offset(x, y), r, artFillPaint(artAlpha(const Color(0xFFFFFFFF), 0.18)));
      canvas.drawCircle(Offset(x, y), r, artStrokePaint(artAlpha(const Color(0xFFFFFFFF), 0.75), r * 0.18));
      canvas.drawCircle(
        Offset(x - r * 0.35, y - r * 0.35),
        r * 0.22,
        artFillPaint(artAlpha(const Color(0xFFFFFFFF), 0.9)),
      );
    }
  }

  void _seaweed(Canvas canvas, Offset base, double height, Color c, double seed) {
    final sway = t == null ? 0.0 : math.sin(_t * 0.9 + seed) * 2.5 * u;
    final p = Path()..moveTo(base.dx, base.dy);
    const n = 24;
    for (var i = 1; i <= n; i++) {
      final k = i / n;
      final x = base.dx + math.sin(k * math.pi * 3 + seed) * 1.8 * u + sway * k * k;
      p.lineTo(x, base.dy - height * k);
    }
    canvas.drawPath(p, artStrokePaint(artOutline(c), 3.4 * u));
    canvas.drawPath(p, artStrokePaint(c, 2.4 * u));
    canvas.drawPath(p, artStrokePaint(artAlpha(artLighten(c, 0.2), 0.6), 0.6 * u));
  }

  void _coral(Canvas canvas, Offset base, double s, Color c) {
    final paint = artStrokePaint(c, s * 0.16);
    final line = artStrokePaint(artOutline(c), s * 0.22);
    final branches = <(Offset, Offset)>[
      (base, base + Offset(0, -s)),
      (base + Offset(0, -s * 0.45), base + Offset(-s * 0.45, -s * 0.85)),
      (base + Offset(0, -s * 0.6), base + Offset(s * 0.42, -s * 1.05)),
      (base + Offset(-s * 0.3, -s * 0.72), base + Offset(-s * 0.62, -s * 0.6)),
      (base + Offset(s * 0.22, -s * 0.8), base + Offset(s * 0.55, -s * 0.7)),
    ];
    for (final b in branches) {
      canvas.drawLine(b.$1, b.$2, line);
    }
    for (final b in branches) {
      canvas.drawLine(b.$1, b.$2, paint);
      canvas.drawCircle(b.$2, s * 0.06, artFillPaint(artLighten(c, 0.15)));
    }
  }

  void _shell(Canvas canvas, Offset c, double s, Color col) {
    final p = Path()
      ..moveTo(c.dx - s, c.dy)
      ..quadraticBezierTo(c.dx - s, c.dy - s * 1.3, c.dx, c.dy - s * 1.3)
      ..quadraticBezierTo(c.dx + s, c.dy - s * 1.3, c.dx + s, c.dy)
      ..lineTo(c.dx, c.dy + s * 0.3)
      ..close();
    artFillStroke(canvas, p, col, stroke: s * 0.12);
    for (final dx in [-0.5, 0.0, 0.5]) {
      canvas.drawLine(
        Offset(c.dx, c.dy + s * 0.2),
        Offset(c.dx + dx * s, c.dy - s * 1.1),
        artStrokePaint(artOutline(col), s * 0.08),
      );
    }
  }

  // ---- 5. snow kingdom ------------------------------------------------------
  void _snow(Canvas canvas) {
    _sun(canvas, Offset(w * 0.8, h * 0.15), 5 * u, const Color(0xFFFFF8E0));
    _clouds(canvas, count: 3, yMax: 0.2, speed: 0.6);
    // mountains
    final mc = Color.lerp(const Color(0xFFB8C6F0), _skyMid, 0.35)!;
    for (final m in [
      (0.18, 0.36, 26.0),
      (0.5, 0.26, 32.0),
      (0.82, 0.34, 28.0),
      (0.35, 0.42, 22.0),
      (0.68, 0.44, 20.0),
    ]) {
      final peak = Offset(w * m.$1, h * m.$2);
      final half = m.$3 * u * 1.3;
      final baseY = h * 0.72;
      final p = Path()
        ..moveTo(peak.dx - half * 1.6, baseY)
        ..lineTo(peak.dx, peak.dy)
        ..lineTo(peak.dx + half * 1.6, baseY)
        ..close();
      canvas.drawPath(
        p,
        Paint()
          ..shader = LinearGradient(colors: [artLighten(mc, 0.06), artDarken(mc, 0.06)]).createShader(p.getBounds()),
      );
      // snow cap
      final capH = (baseY - peak.dy) * 0.32;
      final k = capH / (baseY - peak.dy);
      final cap = Path()
        ..moveTo(peak.dx, peak.dy)
        ..lineTo(peak.dx + half * 1.6 * k, peak.dy + capH)
        ..lineTo(peak.dx + half * 0.5 * k, peak.dy + capH * 0.8)
        ..lineTo(peak.dx, peak.dy + capH * 1.05)
        ..lineTo(peak.dx - half * 0.6 * k, peak.dy + capH * 0.78)
        ..lineTo(peak.dx - half * 1.6 * k, peak.dy + capH)
        ..close();
      canvas.drawPath(cap, artFillPaint(const Color(0xFFFFFFFF)));
    }
    _layer(canvas, _hills(h * 0.76, 4 * u, 1.6, 0.6), Color.lerp(ground, const Color(0xFFDCE6FF), 0.5)!);
    // pines
    for (var i = 0; i < 9; i++) {
      final x = w * (i / 8) + (artRand(i + 4) - 0.5) * 6 * u;
      final y = h * (0.78 + artRand(i + 9) * 0.05);
      _pine(canvas, Offset(x, y), (9 + artRand(i + 2) * 6) * u);
    }
    _layer(canvas, _hills(h * 0.86, 3 * u, 1.3, 2.4), ground);
    // falling snow
    for (var i = 0; i < 40; i++) {
      final speed = (4 + artRand(i * 3) * 5) * u;
      final span = h + 4 * u;
      final y = ((artRand(i * 7) * span + _t * speed) % span) - 2 * u;
      final x = artRand(i * 11 + 3) * w + (t == null ? 0 : math.sin(_t * 0.8 + i) * 2 * u);
      final r = (0.35 + artRand(i * 5) * 0.6) * u;
      canvas.drawCircle(Offset(x, y), r, artFillPaint(artAlpha(const Color(0xFFFFFFFF), 0.9)));
    }
  }

  void _pine(Canvas canvas, Offset base, double s) {
    const g = Color(0xFF6FBFA0);
    canvas.drawRect(
      Rect.fromLTWH(base.dx - s * 0.06, base.dy - s * 0.2, s * 0.12, s * 0.2),
      artFillPaint(const Color(0xFF9A7458)),
    );
    for (var i = 0; i < 3; i++) {
      final y = base.dy - s * 0.15 - i * s * 0.3;
      final hw = s * (0.42 - i * 0.1);
      final tri = Path()
        ..moveTo(base.dx - hw, y)
        ..lineTo(base.dx, y - s * 0.45)
        ..lineTo(base.dx + hw, y)
        ..close();
      canvas.drawPath(tri, artFillPaint(artDarken(g, i * 0.03)));
      final snow = Path()
        ..moveTo(base.dx - hw * 0.45, y - s * 0.25)
        ..lineTo(base.dx, y - s * 0.45)
        ..lineTo(base.dx + hw * 0.45, y - s * 0.25)
        ..quadraticBezierTo(base.dx, y - s * 0.2, base.dx - hw * 0.45, y - s * 0.25)
        ..close();
      canvas.drawPath(snow, artFillPaint(const Color(0xFFFFFFFF)));
    }
  }

  // ---- 6. candy world -------------------------------------------------------
  void _candy(Canvas canvas) {
    _clouds(canvas, count: 4, yMax: 0.25, color: const Color(0xFFFFF0F8), speed: 0.8);
    // far candy hills with stripes
    final far = Path()..addPath(_hills(h * 0.66, 9 * u, 2.6, 0.3), Offset.zero);
    _layer(canvas, far, const Color(0xFFFFD6E8), outline: false);
    canvas.save();
    canvas.clipPath(far);
    for (var x = -h; x < w; x += 6 * u) {
      canvas.drawLine(Offset(x, h), Offset(x + h, 0), artStrokePaint(artAlpha(const Color(0xFFFFFFFF), 0.45), 2 * u));
    }
    canvas.restore();
    // lollipops
    _lollipop(canvas, Offset(w * 0.12, h * 0.8), 7 * u, const Color(0xFFFF8FB8), 0);
    _lollipop(canvas, Offset(w * 0.9, h * 0.78), 8 * u, const Color(0xFF8FD8F0), 1);
    _lollipop(canvas, Offset(w * 0.58, h * 0.74), 5 * u, const Color(0xFFC6A8FF), 2);
    // mid hill with icing drip
    final mid = _hills(h * 0.76, 4 * u, 1.8, 1.7);
    _layer(canvas, mid, Color.lerp(ground, const Color(0xFFFFE6C2), 0.4)!);
    // cupcake houses
    _cupcake(canvas, Offset(w * 0.3, h * 0.82), 9 * u, const Color(0xFFFFB8D6), const Color(0xFFB8E4F0));
    _cupcake(canvas, Offset(w * 0.72, h * 0.84), 11 * u, const Color(0xFFFFF4FA), const Color(0xFFFFD08A));
    // front icing ground
    final front = _hills(h * 0.88, 2.5 * u, 2.2, 0.9);
    _layer(canvas, front, ground);
    // drips
    for (var i = 0; i < 12; i++) {
      final x = w * (i + 0.5) / 12;
      final y = h * 0.885 - 2.5 * u * (0.5 + 0.5 * math.sin((i + 0.5) / 12 * math.pi * 2.2 + 0.9));
      final len = (2 + artRand(i) * 3) * u;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x - 1.1 * u, y, 2.2 * u, len + 1 * u), Radius.circular(1.1 * u)),
        artFillPaint(artDarken(ground, 0.04)),
      );
    }
    // sprinkles
    final cols = [const Color(0xFFFFFFFF), const Color(0xFFFFE07A), const Color(0xFF8FD8F0), const Color(0xFFC6A8FF)];
    for (var i = 0; i < 30; i++) {
      final x = artRand(i * 9) * w;
      final y = h * (0.9 + artRand(i * 7) * 0.1);
      final a = artRand(i * 3) * math.pi;
      final d = Offset(math.cos(a), math.sin(a)) * 0.9 * u;
      canvas.drawLine(Offset(x, y) - d, Offset(x, y) + d, artStrokePaint(cols[i % cols.length], 0.7 * u));
    }
  }

  void _lollipop(Canvas canvas, Offset base, double r, Color c, int seed) {
    canvas.drawLine(base, base - Offset(0, r * 2.6), artStrokePaint(const Color(0xFFFFFFFF), r * 0.2));
    canvas.drawLine(base, base - Offset(0, r * 2.6), artStrokePaint(artAlpha(const Color(0xFFD8C8E8), 0.8), r * 0.05));
    final c0 = base - Offset(0, r * 2.6 + r);
    canvas.drawCircle(c0, r, artFillPaint(c));
    final spin = t == null ? 0.0 : _t * 0.3 + seed;
    final sp = Path();
    for (var i = 0; i <= 60; i++) {
      final a = spin + i * 0.32;
      final rr = r * i / 60;
      final p = c0 + Offset(math.cos(a), math.sin(a)) * rr;
      if (i == 0) {
        sp.moveTo(p.dx, p.dy);
      } else {
        sp.lineTo(p.dx, p.dy);
      }
    }
    canvas.drawPath(sp, artStrokePaint(const Color(0xFFFFFFFF), r * 0.16));
    canvas.drawCircle(c0, r, artStrokePaint(artOutline(c), r * 0.08));
  }

  void _cupcake(Canvas canvas, Offset base, double s, Color frosting, Color wrapper) {
    final wr = Path()
      ..moveTo(base.dx - s, base.dy - s * 1.2)
      ..lineTo(base.dx + s, base.dy - s * 1.2)
      ..lineTo(base.dx + s * 0.8, base.dy)
      ..lineTo(base.dx - s * 0.8, base.dy)
      ..close();
    artFillStroke(canvas, wr, wrapper, stroke: s * 0.06);
    canvas.save();
    canvas.clipPath(wr);
    for (var i = -4; i <= 4; i++) {
      canvas.drawLine(
        Offset(base.dx + i * s * 0.24, base.dy - s * 1.2),
        Offset(base.dx + i * s * 0.2, base.dy),
        artStrokePaint(artAlpha(artDarken(wrapper, 0.12), 0.7), s * 0.05),
      );
    }
    canvas.restore();
    // door + window
    final door = RRect.fromRectAndCorners(
      Rect.fromLTWH(base.dx - s * 0.22, base.dy - s * 0.62, s * 0.44, s * 0.62),
      topLeft: Radius.circular(s * 0.22),
      topRight: Radius.circular(s * 0.22),
    );
    artFillStroke(canvas, Path()..addRRect(door), const Color(0xFFB57A56), stroke: s * 0.05);
    canvas.drawCircle(Offset(base.dx + s * 0.1, base.dy - s * 0.3), s * 0.04, artFillPaint(const Color(0xFFFFD34D)));
    canvas.drawCircle(Offset(base.dx - s * 0.6, base.dy - s * 0.7), s * 0.15, artFillPaint(const Color(0xFFFFF0B0)));
    canvas.drawCircle(Offset(base.dx + s * 0.6, base.dy - s * 0.7), s * 0.15, artFillPaint(const Color(0xFFFFF0B0)));
    // frosting
    var fr = Path();
    for (final b in [
      (const Offset(-0.75, -1.3), 0.42),
      (const Offset(0.75, -1.3), 0.42),
      (const Offset(-0.35, -1.45), 0.48),
      (const Offset(0.35, -1.45), 0.48),
      (const Offset(0, -1.85), 0.5),
      (const Offset(0, -2.3), 0.26),
    ]) {
      fr = Path.combine(
        PathOperation.union,
        fr,
        Path()..addOval(Rect.fromCircle(center: base + b.$1 * s, radius: b.$2 * s)),
      );
    }
    artFillStroke(canvas, fr, frosting, stroke: s * 0.06, shader: artBallGrad(fr.getBounds(), frosting, light: 0.05));
    canvas.drawCircle(base + Offset(0, -2.62) * s, s * 0.18, artFillPaint(const Color(0xFFFF5C7A)));
    canvas.drawCircle(base + Offset(-0.05, -2.68) * s, s * 0.05, artFillPaint(const Color(0xFFFFFFFF)));
    final cols = [const Color(0xFFFF8FB8), const Color(0xFF8FD8F0), const Color(0xFFFFE07A)];
    for (var i = 0; i < 7; i++) {
      final p = base + Offset(-0.7 + artRand(i + 40) * 1.4, -1.3 - artRand(i + 50) * 0.7) * s;
      canvas.drawLine(p, p + Offset(s * 0.1, -s * 0.05), artStrokePaint(cols[i % 3], s * 0.07));
    }
  }

  @override
  bool shouldRepaint(covariant SceneryPainter old) =>
      old.t != t || old.kind != kind || old.ground != ground || !_listEq(old.sky, sky);
}

bool _listEq(List<Color> a, List<Color> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
