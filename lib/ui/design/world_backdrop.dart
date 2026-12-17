/// Décor propre à chaque mini-jeu.
///
/// Si les plans du monde sont livrés (`worlds/<monde>/<monde>_far`, `_mid`,
/// `_near`, inventaire lot 07 à 10), ils sont superposés. Sinon chaque jeu a
/// son propre décor dessiné : étang de la pêche, quai de la gare, grotte du
/// dragon, bibliothèque, marché… Le centre reste calme et clair pour que les
/// cartes du jeu restent lisibles ; les animations sont lentes et douces.
library;

import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../art/art_common.dart';
import '../graphics/asset_registry.dart';
import '../graphics/graphic_image.dart';
import 'fairy.dart';

enum WorldScene {
  pond,
  sky,
  station,
  cave,
  forest,
  library,
  academy,
  market,
  orchard,
  hall,
  beach,
  garden,
  river,
  tower,
}

/// Décor de chaque activité.
const activityScenes = <String, WorldScene>{
  'peche_lettres': WorldScene.pond,
  'bulles': WorldScene.sky,
  'train_syllabes': WorldScene.station,
  'memory_mots': WorldScene.hall,
  'mot_disparu': WorldScene.library,
  'dragon_sons': WorldScene.cave,
  'foret_rimes': WorldScene.forest,
  'labyrinthe': WorldScene.garden,
  'chasse_tresor': WorldScene.beach,
  'coffres_secrets': WorldScene.hall,
  'mots_magiques': WorldScene.tower,
  'baguette_tracer': WorldScene.academy,
  'dictee_fee': WorldScene.academy,
  'atelier_lettres': WorldScene.academy,
  'puzzle_phrases': WorldScene.library,
  'livre_phrases': WorldScene.library,
  'panier_pommes': WorldScene.orchard,
  'marchand': WorldScene.market,
  'escaliers': WorldScene.tower,
  'pont_calculs': WorldScene.river,
  'nombres_chateau': WorldScene.hall,
  'puzzle_geo': WorldScene.cave,
  'jardin_suites': WorldScene.garden,
  'detective': WorldScene.market,
  'memory_sonore': WorldScene.forest,
  'histoires': WorldScene.library,
  'ordres_reine': WorldScene.hall,
  'chronologie': WorldScene.library,
};

/// Taille des décors latéraux (toile 768×1536, demi-largeur de la hauteur) :
/// toute la hauteur sur tablette, réduits sur téléphone pour ne jamais
/// couvrir plus de 38 % de la largeur de l'écran de chaque côté.
Size sideDecorSize(Size screen) {
  final w = math.min(screen.height * 0.5, screen.width * 0.38);
  return Size(w, w * 2);
}

/// Jeu dont le décor illustré sert à [activityId] : lui-même s'il a le sien,
/// sinon le premier jeu du même lieu qui en a un, sinon `null`.
String? illustratedSceneOwner(String activityId, AssetRegistry reg) {
  bool has(String id) => reg.has('games/$id/${id}_fond');
  if (has(activityId)) return activityId;
  final scene = activityScenes[activityId];
  if (scene == null) return null;
  for (final e in activityScenes.entries) {
    if (e.value == scene && has(e.key)) return e.key;
  }
  return null;
}

class WorldBackdrop extends StatefulWidget {
  const WorldBackdrop({
    super.key,
    required this.activityId,
    this.world,
    required this.child,
    this.animate = true,
    this.registry,
  });

  final String activityId;

  /// Dossier du monde (`jardin_lettres`…) pour les plans illustrés.
  final String? world;
  final Widget child;
  final bool animate;
  final AssetRegistry? registry;

  @override
  State<WorldBackdrop> createState() => _WorldBackdropState();
}

class _WorldBackdropState extends State<WorldBackdrop> with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _t = ValueNotifier(0);
  late final Ticker _ticker = createTicker((d) => _t.value = d.inMicroseconds / 1e6);

  @override
  void initState() {
    super.initState();
    if (widget.animate) _ticker.start();
  }

  @override
  void didUpdateWidget(covariant WorldBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_ticker.isActive) _ticker.start();
    if (!widget.animate && _ticker.isActive) _ticker.stop();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reg = widget.registry ?? AssetRegistry.instance;
    final w = widget.world;
    final planes = w == null ? const <String>[] : ['worlds/$w/${w}_far', 'worlds/$w/${w}_mid', 'worlds/$w/${w}_near'];
    final illustrated = planes.isNotEmpty && planes.every(reg.has);
    final scene = activityScenes[widget.activityId] ?? WorldScene.garden;
    // Décor illustré propre au jeu (lot 04) : fond + décors collés aux bords.
    // Tant que le décor d'un jeu n'est pas livré, il emprunte celui d'un jeu
    // du même lieu (la bibliothèque du mot disparu pour les histoires…).
    final id = illustratedSceneOwner(widget.activityId, reg) ?? widget.activityId;
    final fond = 'games/$id/${id}_fond';
    final gameArt = reg.has(fond);
    return Stack(
      fit: StackFit.expand,
      children: [
        if (gameArt)
          LayoutBuilder(
            builder: (context, c) {
              final side = sideDecorSize(c.biggest);
              Widget edge(String suffix, Alignment a) {
                final img = 'games/$id/${id}_$suffix';
                if (!reg.has(img)) return const SizedBox.shrink();
                return Align(
                  alignment: a,
                  child: SizedBox(
                    key: ValueKey('decor_$suffix'),
                    width: side.width,
                    height: side.height,
                    child: GraphicImage(img, fit: BoxFit.fill, registry: reg, fallback: (_) => const SizedBox()),
                  ),
                );
              }

              return Stack(
                fit: StackFit.expand,
                children: [
                  // Le centre du fond reste visible quelle que soit la forme de
                  // l'écran : les bandes de 520 px des bords peuvent être coupées.
                  GraphicImage(
                    fond,
                    key: const ValueKey('decor_fond'),
                    fit: BoxFit.cover,
                    registry: reg,
                    fallback: (_) => CustomPaint(painter: _ScenePainter(scene), size: Size.infinite),
                  ),
                  edge('decor_gauche', Alignment.bottomLeft),
                  edge('decor_droite', Alignment.bottomRight),
                ],
              );
            },
          )
        else if (illustrated)
          for (final p in planes) GraphicImage(p, fit: BoxFit.cover, registry: reg, fallback: (_) => const SizedBox())
        else ...[
          RepaintBoundary(
            child: CustomPaint(painter: _ScenePainter(scene), size: Size.infinite),
          ),
          if (widget.animate)
            RepaintBoundary(
              child: ValueListenableBuilder<double>(
                valueListenable: _t,
                builder: (_, t, _) => CustomPaint(painter: _AmbientPainter(scene, t), size: Size.infinite),
              ),
            ),
        ],
        // Voile clair au centre : les cartes du jeu restent lisibles.
        const IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                radius: 0.75,
                colors: [Color(0x59FFFFFF), Color(0x14FFFFFF), Color(0x00FFFFFF)],
                stops: [0, 0.6, 1],
              ),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

// ------------------------------------------------------------------ outils

Paint _fill(Color c) => Paint()..color = c;

Shader _vg(Rect r, List<Color> c, [List<double>? stops]) =>
    LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: c, stops: stops).createShader(r);

void _ball(Canvas c, Offset o, double r, Color col) =>
    c.drawCircle(o, r, Paint()..shader = artBallGrad(Rect.fromCircle(center: o, radius: r), col));

void _tree(Canvas c, Offset base, double h, Color crown) {
  c.drawOval(
    Rect.fromCenter(center: base + Offset(h * 0.08, 0), width: h * 0.7, height: h * 0.12),
    _fill(Fairy.shadow(0.14)),
  );
  c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(center: base + Offset(0, -h * 0.22), width: h * 0.11, height: h * 0.45),
      Radius.circular(h * 0.04),
    ),
    _fill(const Color(0xFFB98A5E)),
  );
  _ball(c, base + Offset(-h * 0.14, -h * 0.55), h * 0.24, crown);
  _ball(c, base + Offset(h * 0.15, -h * 0.58), h * 0.22, crown);
  _ball(c, base + Offset(0, -h * 0.78), h * 0.26, crown);
}

void _hills(Canvas c, Size s, double y, Color col, {double amp = 0.06, double phase = 0}) {
  final p = Path()..moveTo(0, s.height);
  p.lineTo(0, s.height * y);
  const n = 4;
  for (var i = 0; i < n; i++) {
    final x0 = s.width * i / n, x1 = s.width * (i + 1) / n;
    final up = (i + phase.round()).isEven ? -amp : amp * 0.4;
    p.quadraticBezierTo((x0 + x1) / 2, s.height * (y + up), x1, s.height * y);
  }
  p
    ..lineTo(s.width, s.height)
    ..close();
  c.drawPath(p, Paint()..shader = _vg(Offset(0, s.height * (y - amp)) & s, [Fairy.light(col, 0.05), col]));
}

void _sky(Canvas c, Size s, {List<Color> colors = const [Color(0xFF9FD3FF), Color(0xFFD7ECFF), Color(0xFFFFEAF4)]}) {
  final r = Offset.zero & s;
  c.drawRect(r, Paint()..shader = _vg(r, colors));
}

void _cloud(Canvas c, Offset o, double w) {
  final h = w * 0.4;
  for (final (dx, dy, rr) in [(-0.28, 0.1, 0.36), (0.0, -0.12, 0.46), (0.28, 0.08, 0.34)]) {
    c.drawCircle(o + Offset(dx * w, dy * h), rr * h * 1.2, _fill(Colors.white.withValues(alpha: 0.92)));
  }
  c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(center: o + Offset(0, h * 0.25), width: w, height: h * 0.5),
      Radius.circular(h),
    ),
    _fill(Colors.white.withValues(alpha: 0.92)),
  );
}

void _flowers(Canvas c, Size s, double yMin, int n, int seed) {
  final rnd = math.Random(seed);
  const cols = [Colors.white, Fairy.rose, Fairy.or, Fairy.lavande];
  for (var i = 0; i < n; i++) {
    final o = Offset(rnd.nextDouble() * s.width, s.height * (yMin + rnd.nextDouble() * (1 - yMin)));
    final r = s.shortestSide * (0.006 + rnd.nextDouble() * 0.006);
    final col = cols[rnd.nextInt(cols.length)];
    for (var k = 0; k < 5; k++) {
      final a = k * math.pi * 2 / 5;
      c.drawCircle(o + Offset(math.cos(a), math.sin(a)) * r, r * 0.8, _fill(col));
    }
    c.drawCircle(o, r * 0.6, _fill(Fairy.or));
  }
}

void _arch(Canvas c, Rect r, Color col) {
  final p = Path()
    ..moveTo(r.left, r.bottom)
    ..lineTo(r.left, r.top + r.width / 2)
    ..arcToPoint(Offset(r.right, r.top + r.width / 2), radius: Radius.circular(r.width / 2))
    ..lineTo(r.right, r.bottom)
    ..close();
  c.drawPath(p, Paint()..shader = _vg(r, [Fairy.light(col, 0.08), col]));
}

void _shelf(Canvas c, Rect r, int seed) {
  c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(r.width * 0.04)), _fill(const Color(0xFFC79A6A)));
  final inner = r.deflate(r.width * 0.05);
  c.drawRect(inner, _fill(const Color(0xFF8D6446)));
  final rows = 4;
  final rnd = math.Random(seed);
  const cols = [
    Color(0xFFF49AC2),
    Color(0xFFB49AEB),
    Color(0xFF63D9C6),
    Color(0xFFFFC94A),
    Color(0xFF8CCBFF),
    Color(0xFFA6DB92),
  ];
  for (var i = 0; i < rows; i++) {
    final top = inner.top + inner.height * i / rows;
    final bottom = inner.top + inner.height * (i + 1) / rows;
    c.drawRect(
      Rect.fromLTRB(inner.left, bottom - inner.height * 0.025, inner.right, bottom),
      _fill(const Color(0xFFC79A6A)),
    );
    var x = inner.left + 2;
    while (x < inner.right - 6) {
      final bw = inner.width * (0.06 + rnd.nextDouble() * 0.05);
      final bh = (bottom - top) * (0.62 + rnd.nextDouble() * 0.28);
      if (x + bw > inner.right) break;
      final book = Rect.fromLTWH(x, bottom - inner.height * 0.025 - bh, bw, bh);
      c.drawRRect(
        RRect.fromRectAndRadius(book, Radius.circular(bw * 0.2)),
        Paint()
          ..shader = _vg(book, [Fairy.light(cols[rnd.nextInt(cols.length)], 0.06), cols[rnd.nextInt(cols.length)]]),
      );
      c.drawRect(Rect.fromLTWH(book.left, book.top + bh * 0.2, bw, bh * 0.06), _fill(Fairy.or.withValues(alpha: 0.8)));
      x += bw + 1.5;
    }
  }
}

void _crystal(Canvas c, Offset o, double h, Color col) {
  final p = Path()
    ..moveTo(o.dx, o.dy - h)
    ..lineTo(o.dx + h * 0.3, o.dy - h * 0.25)
    ..lineTo(o.dx + h * 0.2, o.dy)
    ..lineTo(o.dx - h * 0.2, o.dy)
    ..lineTo(o.dx - h * 0.3, o.dy - h * 0.25)
    ..close();
  c.drawPath(
    p,
    Paint()
      ..shader = LinearGradient(
        colors: [Colors.white.withValues(alpha: 0.9), col, Fairy.dark(col, 0.1)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(p.getBounds()),
  );
  c.drawPath(
    p,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withValues(alpha: 0.7),
  );
}

// ------------------------------------------------------------------ décors fixes

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.scene);
  final WorldScene scene;

  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height, m = s.shortestSide;
    switch (scene) {
      case WorldScene.pond:
        _sky(c, s);
        _cloud(c, Offset(w * 0.2, h * 0.12), m * 0.3);
        _cloud(c, Offset(w * 0.8, h * 0.08), m * 0.24);
        _hills(c, s, 0.30, const Color(0xFFB7E3A6));
        _tree(c, Offset(w * 0.08, h * 0.36), m * 0.3, const Color(0xFFF7A8C8));
        _tree(c, Offset(w * 0.92, h * 0.35), m * 0.32, const Color(0xFF8FD6A0));
        final water = Rect.fromLTWH(-w * 0.1, h * 0.36, w * 1.2, h * 0.72);
        c.drawOval(water.inflate(m * 0.02), _fill(const Color(0xFFE9D9A8)));
        c.drawOval(
          water,
          Paint()..shader = _vg(water, [const Color(0xFF9BE7EC), const Color(0xFF4FC7D9), const Color(0xFF3FA9D1)]),
        );
        // Nénuphars.
        for (final (x, y, r) in [(0.12, 0.58, 0.07), (0.86, 0.62, 0.06), (0.22, 0.86, 0.08), (0.78, 0.88, 0.07)]) {
          final o = Offset(w * x, h * y);
          final pad = Path()
            ..addArc(Rect.fromCircle(center: o, radius: m * r), 0.5, math.pi * 2 - 0.6)
            ..lineTo(o.dx, o.dy)
            ..close();
          c.drawPath(pad, _fill(const Color(0xFF7CCB7A)));
          c.drawCircle(o + Offset(-m * r * 0.3, -m * r * 0.4), m * r * 0.35, _fill(Fairy.rose));
        }
        // Roseaux.
        for (final x in [0.03, 0.06, 0.95, 0.97]) {
          c.drawLine(
            Offset(w * x, h * 0.62),
            Offset(w * x, h * 0.42),
            Paint()
              ..color = const Color(0xFF6CB86A)
              ..strokeWidth = m * 0.008
              ..strokeCap = StrokeCap.round,
          );
          c.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset(w * x, h * 0.44), width: m * 0.018, height: m * 0.06),
              Radius.circular(m * 0.01),
            ),
            _fill(const Color(0xFFB98A5E)),
          );
        }
      case WorldScene.sky:
        _sky(c, s, colors: const [Color(0xFF8CCBFF), Color(0xFFC6E3FF), Color(0xFFFFE3F1)]);
        final sun = Offset(w * 0.85, h * 0.12);
        c.drawCircle(
          sun,
          m * 0.3,
          Paint()
            ..shader = RadialGradient(colors: [Fairy.creme, Fairy.creme.withValues(alpha: 0)])
                .createShader(Rect.fromCircle(center: sun, radius: m * 0.3)),
        );
        for (final (x, y, sz) in [
          (0.15, 0.2, 0.34),
          (0.6, 0.12, 0.26),
          (0.3, 0.55, 0.3),
          (0.85, 0.5, 0.36),
          (0.1, 0.85, 0.4),
          (0.7, 0.9, 0.42),
        ]) {
          _cloud(c, Offset(w * x, h * y), m * sz);
        }
        // Arc-en-ciel doux.
        final rc = Offset(w * 0.5, h * 1.05);
        const bands = [Fairy.rose, Fairy.or, Fairy.vert, Fairy.ciel, Fairy.lavande];
        for (var i = 0; i < bands.length; i++) {
          c.drawArc(
            Rect.fromCircle(center: rc, radius: m * (0.9 - i * 0.05)),
            math.pi,
            math.pi,
            false,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = m * 0.05
              ..color = bands[i].withValues(alpha: 0.28),
          );
        }
      case WorldScene.station:
        _sky(c, s);
        _hills(c, s, 0.42, const Color(0xFFB7E3A6));
        // Viaduc lointain.
        final via = Rect.fromLTWH(0, h * 0.30, w, h * 0.06);
        c.drawRect(via, _fill(const Color(0xFFE5D6F2)));
        for (var x = 0.0; x < w; x += m * 0.12) {
          _arch(c, Rect.fromLTWH(x + m * 0.015, h * 0.36, m * 0.09, h * 0.08), const Color(0xFFCDBDF0));
        }
        // Toit du quai et colonnes.
        final roof = Path()
          ..moveTo(0, 0)
          ..lineTo(w, 0)
          ..lineTo(w, h * 0.12)
          ..quadraticBezierTo(w * 0.5, h * 0.2, 0, h * 0.12)
          ..close();
        c.drawPath(
          roof,
          Paint()..shader = _vg(Rect.fromLTWH(0, 0, w, h * 0.2), [Fairy.rose, Fairy.dark(Fairy.rose, 0.08)]),
        );
        for (var x = 0.0; x <= w; x += w / 6) {
          c.drawRect(Rect.fromLTWH(x - m * 0.01, h * 0.12, m * 0.02, h * 0.04), _fill(Fairy.or));
        }
        for (final x in [0.04, 0.96]) {
          c.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset(w * x, h * 0.5), width: m * 0.05, height: h * 0.72),
              Radius.circular(m * 0.02),
            ),
            Paint()
              ..shader = LinearGradient(colors: [Colors.white, const Color(0xFFE9DEFA)])
                  .createShader(Rect.fromLTWH(w * x - m * 0.025, 0, m * 0.05, h)),
          );
        }
        // Horloge sans chiffres.
        final clock = Offset(w * 0.5, h * 0.1);
        c.drawCircle(
          clock,
          m * 0.06,
          Paint()..shader = Fairy.goldGradient.createShader(Rect.fromCircle(center: clock, radius: m * 0.06)),
        );
        c.drawCircle(clock, m * 0.048, _fill(Fairy.creme));
        c.drawLine(
          clock,
          clock + Offset(0, -m * 0.03),
          Paint()
            ..color = Fairy.nuit
            ..strokeWidth = 2.5
            ..strokeCap = StrokeCap.round,
        );
        c.drawLine(
          clock,
          clock + Offset(m * 0.022, 0),
          Paint()
            ..color = Fairy.nuit
            ..strokeWidth = 2.5
            ..strokeCap = StrokeCap.round,
        );
        // Quai et rails.
        final quai = Rect.fromLTWH(0, h * 0.78, w, h * 0.22);
        c.drawRect(quai, Paint()..shader = _vg(quai, [const Color(0xFFFFF1CF), const Color(0xFFEAD7AC)]));
        c.drawRect(Rect.fromLTWH(0, h * 0.78, w, h * 0.015), _fill(Fairy.or));
        for (final y in [0.88, 0.94]) {
          c.drawRect(Rect.fromLTWH(0, h * y, w, h * 0.008), _fill(Fairy.orFonce));
        }
      case WorldScene.cave:
        final r = Offset.zero & s;
        c.drawRect(
          r,
          Paint()
            ..shader = RadialGradient(
              center: const Alignment(0, 0.2),
              radius: 1.0,
              colors: [const Color(0xFFE9DEFF), const Color(0xFFB9A2EE), const Color(0xFF7E6BD6)],
            ).createShader(r),
        );
        // Voûte.
        final vault = Path()
          ..moveTo(0, 0)
          ..lineTo(w, 0)
          ..lineTo(w, h * 0.3)
          ..quadraticBezierTo(w * 0.5, -h * 0.05, 0, h * 0.3)
          ..close();
        c.drawPath(vault, _fill(const Color(0xFF8E7CF0).withValues(alpha: 0.55)));
        final ground = Rect.fromLTWH(0, h * 0.8, w, h * 0.2);
        c.drawOval(ground.inflate(w * 0.1), _fill(const Color(0xFFC3B4E0)));
        for (final (x, y, sz, col) in [
          (0.05, 0.85, 0.16, Fairy.turquoise),
          (0.12, 0.9, 0.1, Fairy.rose),
          (0.9, 0.86, 0.18, Fairy.lavande),
          (0.96, 0.92, 0.1, Fairy.turquoise),
          (0.5, 0.1, 0.08, Fairy.rose),
          (0.3, 0.06, 0.06, Fairy.turquoise),
          (0.72, 0.08, 0.07, Fairy.or),
        ]) {
          _crystal(c, Offset(w * x, h * y), m * sz, col);
        }
      case WorldScene.forest:
        final r = Offset.zero & s;
        c.drawRect(
          r,
          Paint()..shader = _vg(r, [const Color(0xFFCDEFE0), const Color(0xFFA9E2CC), const Color(0xFF8FD6A0)]),
        );
        // Rayons de lumière.
        for (var i = 0; i < 4; i++) {
          final x = w * (0.15 + i * 0.25);
          final ray = Path()
            ..moveTo(x, 0)
            ..lineTo(x + w * 0.08, 0)
            ..lineTo(x + w * 0.22, h)
            ..lineTo(x + w * 0.1, h)
            ..close();
          c.drawPath(ray, _fill(Fairy.creme.withValues(alpha: 0.18)));
        }
        for (final (x, col) in [
          (0.02, const Color(0xFF6FD3C2)),
          (0.18, const Color(0xFFB9A2EE)),
          (0.82, const Color(0xFF8FD6A0)),
          (0.98, const Color(0xFF6FD3C2)),
        ]) {
          c.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset(w * x, h * 0.6), width: m * 0.08, height: h * 0.9),
              Radius.circular(m * 0.03),
            ),
            _fill(const Color(0xFFB98A5E)),
          );
          _ball(c, Offset(w * x, h * 0.12), m * 0.18, col);
          _ball(c, Offset(w * x + m * 0.1, h * 0.2), m * 0.14, col);
        }
        final ground = Rect.fromLTWH(0, h * 0.84, w, h * 0.16);
        c.drawRect(ground, _fill(const Color(0xFF7CC46E)));
        for (final (x, col) in [(0.1, Fairy.rose), (0.88, Fairy.lavande), (0.24, Fairy.or)]) {
          final o = Offset(w * x, h * 0.86);
          c.drawRect(Rect.fromCenter(center: o, width: m * 0.025, height: m * 0.05), _fill(Fairy.creme));
          c.drawArc(
            Rect.fromCenter(center: o + Offset(0, -m * 0.02), width: m * 0.09, height: m * 0.07),
            math.pi,
            math.pi,
            true,
            _fill(col),
          );
        }
        _flowers(c, s, 0.86, 30, 2);
      case WorldScene.library || WorldScene.academy:
        final academy = scene == WorldScene.academy;
        final r = Offset.zero & s;
        c.drawRect(
          r,
          Paint()
            ..shader = _vg(
              r,
              academy
                  ? [const Color(0xFF8E7CF0), const Color(0xFFB49AEB), const Color(0xFFE5D6F2)]
                  : [const Color(0xFFFFE9C9), const Color(0xFFFFF5E3), const Color(0xFFF7E1C8)],
            ),
        );
        if (academy) {
          final rnd = math.Random(4);
          for (var i = 0; i < 40; i++) {
            final o = Offset(rnd.nextDouble() * w, rnd.nextDouble() * h * 0.5);
            c.drawCircle(o, m * (0.003 + rnd.nextDouble() * 0.004), _fill(Fairy.creme.withValues(alpha: 0.9)));
          }
          // Fenêtre ronde étoilée.
          final win = Offset(w * 0.5, h * 0.16);
          c.drawCircle(
            win,
            m * 0.13,
            Paint()..shader = Fairy.goldGradient.createShader(Rect.fromCircle(center: win, radius: m * 0.13)),
          );
          c.drawCircle(win, m * 0.11, _fill(const Color(0xFF39245D)));
          c.drawCircle(win + Offset(m * 0.03, -m * 0.02), m * 0.04, _fill(Fairy.creme));
        } else {
          _shelf(c, Rect.fromLTWH(-m * 0.02, h * 0.06, w * 0.24, h * 0.8), 1);
          _shelf(c, Rect.fromLTWH(w * 0.78, h * 0.06, w * 0.24, h * 0.8), 2);
          final win = Rect.fromCenter(center: Offset(w * 0.5, h * 0.2), width: m * 0.26, height: m * 0.32);
          _arch(c, win.inflate(m * 0.015), Fairy.or);
          _arch(c, win, const Color(0xFFAEDBFF));
        }
        final floor = Rect.fromLTWH(0, h * 0.84, w, h * 0.16);
        c.drawRect(floor, _fill(academy ? const Color(0xFF7E6BD6) : const Color(0xFFD9A066)));
        final rug = Rect.fromCenter(center: Offset(w * 0.5, h * 0.93), width: w * 0.6, height: h * 0.1);
        c.drawOval(rug, _fill(academy ? Fairy.rose.withValues(alpha: 0.8) : Fairy.lavande.withValues(alpha: 0.8)));
        c.drawOval(
          rug.deflate(m * 0.015),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = Fairy.or,
        );
      case WorldScene.market || WorldScene.orchard:
        _sky(c, s);
        _cloud(c, Offset(w * 0.75, h * 0.1), m * 0.28);
        _hills(c, s, 0.4, const Color(0xFFB7E3A6));
        if (scene == WorldScene.orchard) {
          for (final x in [0.06, 0.24, 0.76, 0.94]) {
            _tree(c, Offset(w * x, h * 0.58), m * 0.42, const Color(0xFF8FD6A0));
            final rnd = math.Random((x * 100).round());
            for (var k = 0; k < 5; k++) {
              final o = Offset(
                w * x + (rnd.nextDouble() - 0.5) * m * 0.2,
                h * 0.58 - m * (0.25 + rnd.nextDouble() * 0.12),
              );
              _ball(c, o, m * 0.018, const Color(0xFFFF5D6C));
            }
          }
        } else {
          // Étals aux auvents rayés.
          for (final (x, col) in [(0.0, Fairy.rose), (0.78, Fairy.turquoise)]) {
            final r = Rect.fromLTWH(w * x, h * 0.36, w * 0.22, h * 0.36);
            c.drawRect(r, _fill(const Color(0xFFFFF1CF)));
            for (var i = 0; i < 6; i++) {
              final sw = r.width / 6;
              final awning = Path()
                ..moveTo(r.left + i * sw, r.top)
                ..lineTo(r.left + (i + 1) * sw, r.top)
                ..lineTo(r.left + (i + 1) * sw, r.top + h * 0.06)
                ..arcToPoint(Offset(r.left + i * sw, r.top + h * 0.06), radius: Radius.circular(sw / 2))
                ..close();
              c.drawPath(awning, _fill(i.isEven ? col : Colors.white));
            }
            for (var k = 0; k < 4; k++) {
              _ball(
                c,
                Offset(r.left + r.width * (0.2 + k * 0.2), r.bottom - h * 0.06),
                m * 0.03,
                [const Color(0xFFFF5D6C), Fairy.or, Fairy.vert, Fairy.rose][k],
              );
            }
          }
        }
        final ground = Rect.fromLTWH(0, h * 0.72, w, h * 0.28);
        c.drawRect(ground, _fill(scene == WorldScene.orchard ? const Color(0xFF8ED07E) : const Color(0xFFF1DDB2)));
        if (scene == WorldScene.orchard) _flowers(c, s, 0.74, 40, 7);
      case WorldScene.hall:
        final r = Offset.zero & s;
        c.drawRect(r, Paint()..shader = _vg(r, [const Color(0xFFF3E9FF), const Color(0xFFFFF5E3)]));
        for (final x in [0.08, 0.36, 0.64, 0.92]) {
          _arch(
            c,
            Rect.fromCenter(center: Offset(w * x, h * 0.42), width: m * 0.2, height: h * 0.6),
            const Color(0xFFD9CCFF),
          );
          _arch(
            c,
            Rect.fromCenter(center: Offset(w * x, h * 0.44), width: m * 0.15, height: h * 0.54),
            const Color(0xFFAEDBFF),
          );
        }
        // Bannières.
        for (final (x, col) in [(0.22, Fairy.rose), (0.78, Fairy.lavande)]) {
          final b = Path()
            ..moveTo(w * x - m * 0.05, 0)
            ..lineTo(w * x + m * 0.05, 0)
            ..lineTo(w * x + m * 0.05, h * 0.3)
            ..lineTo(w * x, h * 0.26)
            ..lineTo(w * x - m * 0.05, h * 0.3)
            ..close();
          c.drawPath(b, _fill(col));
          c.drawCircle(Offset(w * x, h * 0.12), m * 0.025, _fill(Fairy.or));
        }
        final floor = Rect.fromLTWH(0, h * 0.78, w, h * 0.22);
        c.drawRect(floor, _fill(const Color(0xFFE9DEFA)));
        for (var x = 0.0; x < w; x += m * 0.12) {
          c.drawLine(
            Offset(x, h * 0.78),
            Offset(x - m * 0.08, h),
            Paint()
              ..color = const Color(0xFFD3C4F0)
              ..strokeWidth = 1.5,
          );
        }
        final carpet = Path()
          ..moveTo(w * 0.42, h * 0.78)
          ..lineTo(w * 0.58, h * 0.78)
          ..lineTo(w * 0.66, h)
          ..lineTo(w * 0.34, h)
          ..close();
        c.drawPath(carpet, _fill(Fairy.rose.withValues(alpha: 0.85)));
      case WorldScene.beach:
        _sky(c, s, colors: const [Color(0xFF8CCBFF), Color(0xFFCFE9FF), Color(0xFFFFF0D9)]);
        final sea = Rect.fromLTWH(0, h * 0.38, w, h * 0.3);
        c.drawRect(sea, Paint()..shader = _vg(sea, [const Color(0xFF4FC7D9), const Color(0xFF8BE3E6)]));
        final sand = Path()
          ..moveTo(0, h * 0.62)
          ..quadraticBezierTo(w * 0.5, h * 0.55, w, h * 0.64)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close();
        c.drawPath(
          sand,
          Paint()
            ..shader = _vg(Rect.fromLTWH(0, h * 0.55, w, h * 0.45), [const Color(0xFFFFF1CF), const Color(0xFFF5D99A)]),
        );
        for (final x in [0.06, 0.94]) {
          final base = Offset(w * x, h * 0.8);
          c.drawLine(
            base,
            base + Offset((x < 0.5 ? 1 : -1) * m * 0.05, -h * 0.4),
            Paint()
              ..color = const Color(0xFFC79A6A)
              ..strokeWidth = m * 0.03
              ..strokeCap = StrokeCap.round,
          );
          final top = base + Offset((x < 0.5 ? 1 : -1) * m * 0.05, -h * 0.4);
          for (var k = 0; k < 5; k++) {
            final a = -math.pi / 2 + (k - 2) * 0.6;
            c.drawLine(
              top,
              top + Offset(math.cos(a), math.sin(a) + 0.8) * m * 0.13,
              Paint()
                ..color = const Color(0xFF6CCB8A)
                ..strokeWidth = m * 0.03
                ..strokeCap = StrokeCap.round,
            );
          }
        }
        for (final (x, y) in [(0.2, 0.88), (0.8, 0.9), (0.5, 0.95)]) {
          c.drawOval(
            Rect.fromCenter(center: Offset(w * x, h * y), width: m * 0.04, height: m * 0.03),
            _fill(Fairy.rose),
          );
        }
      case WorldScene.garden:
        _sky(c, s);
        _hills(c, s, 0.34, const Color(0xFFB7E3A6));
        // Haies arrondies.
        for (final y in [0.42, 0.62]) {
          for (var x = -0.05; x < 1.1; x += 0.12) {
            _ball(c, Offset(w * x, h * y), m * 0.08, const Color(0xFF79C26B));
          }
        }
        _arch(
          c,
          Rect.fromCenter(center: Offset(w * 0.5, h * 0.36), width: m * 0.3, height: h * 0.3),
          Fairy.rose.withValues(alpha: 0.6),
        );
        final lawn = Rect.fromLTWH(0, h * 0.64, w, h * 0.36);
        c.drawRect(lawn, _fill(const Color(0xFF8ED07E)));
        _flowers(c, s, 0.66, 60, 3);
      case WorldScene.river:
        _sky(c, s);
        _hills(c, s, 0.35, const Color(0xFFB7E3A6));
        final bank = Rect.fromLTWH(0, h * 0.5, w, h * 0.5);
        c.drawRect(bank, _fill(const Color(0xFF8ED07E)));
        final river = Path()
          ..moveTo(w * 0.4, h * 0.5)
          ..quadraticBezierTo(w * 0.3, h * 0.75, w * 0.36, h)
          ..lineTo(w * 0.64, h)
          ..quadraticBezierTo(w * 0.7, h * 0.75, w * 0.6, h * 0.5)
          ..close();
        c.drawPath(river, Paint()..shader = _vg(bank, [const Color(0xFF8BE3E6), const Color(0xFF4FC7D9)]));
        _flowers(c, s, 0.55, 40, 8);
      case WorldScene.tower:
        final r = Offset.zero & s;
        c.drawRect(r, Paint()..shader = _vg(r, [const Color(0xFFDCD0FA), const Color(0xFFF3E9FF)]));
        // Pierres arrondies.
        final rnd = math.Random(6);
        for (var y = 0.0; y < h; y += m * 0.08) {
          for (var x = (y / (m * 0.08)).round().isEven ? 0.0 : -m * 0.06; x < w; x += m * 0.12) {
            c.drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromLTWH(x + 2, y + 2, m * 0.12 - 4, m * 0.08 - 4),
                Radius.circular(m * 0.02),
              ),
              _fill(Color.lerp(const Color(0xFFE9DEFA), Colors.white, rnd.nextDouble() * 0.5)!),
            );
          }
        }
        // Fenêtres en ogive.
        for (final x in [0.12, 0.88]) {
          final win = Rect.fromCenter(center: Offset(w * x, h * 0.3), width: m * 0.12, height: m * 0.22);
          _arch(c, win.inflate(4), Fairy.or);
          _arch(c, win, const Color(0xFF39245D));
          c.drawCircle(win.center + Offset(0, -m * 0.03), m * 0.012, _fill(Fairy.creme));
        }
    }
  }

  @override
  bool shouldRepaint(_ScenePainter o) => o.scene != scene;
}

// ------------------------------------------------------------------ vie du décor

class _AmbientPainter extends CustomPainter {
  _AmbientPainter(this.scene, this.t);
  final WorldScene scene;
  final double t;

  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height, m = s.shortestSide;
    switch (scene) {
      case WorldScene.pond || WorldScene.river || WorldScene.beach:
        // Ronds dans l'eau et reflets.
        for (var i = 0; i < 5; i++) {
          final phase = (t * 0.35 + i * 0.21) % 1;
          final o = Offset(w * (0.15 + 0.17 * i), h * (scene == WorldScene.beach ? 0.5 : 0.55 + 0.07 * (i % 3)));
          c.drawOval(
            Rect.fromCenter(center: o, width: m * 0.16 * phase, height: m * 0.05 * phase),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..color = Colors.white.withValues(alpha: 0.6 * (1 - phase)),
          );
        }
      case WorldScene.sky:
        for (var i = 0; i < 9; i++) {
          final y = (1.1 - ((t * 0.05 + i * 0.13) % 1.2)) * h;
          final o = Offset(w * (0.08 + 0.11 * i) + math.sin(t + i) * m * 0.02, y);
          final r = m * (0.02 + 0.01 * (i % 3));
          c.drawCircle(
            o,
            r,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5
              ..color = Colors.white.withValues(alpha: 0.7),
          );
          c.drawCircle(o + Offset(-r * 0.35, -r * 0.35), r * 0.22, _fill(Colors.white.withValues(alpha: 0.7)));
        }
      case WorldScene.cave || WorldScene.forest || WorldScene.academy:
        // Lucioles et poussière magique.
        for (var i = 0; i < 14; i++) {
          final o = Offset(
            w * ((i * 0.137 + 0.03 * math.sin(t * 0.4 + i)) % 1),
            h * (0.15 + 0.7 * ((i * 0.291) % 1) + 0.03 * math.cos(t * 0.5 + i * 1.7)),
          );
          final a = 0.35 + 0.45 * math.sin(t * 2 + i).abs();
          c.drawCircle(
            o,
            m * 0.012,
            Paint()
              ..color = (scene == WorldScene.forest ? Fairy.orClair : Fairy.creme).withValues(alpha: a * 0.5)
              ..maskFilter = MaskFilter.blur(BlurStyle.normal, m * 0.01),
          );
          c.drawCircle(o, m * 0.004, _fill(Colors.white.withValues(alpha: a)));
        }
      case WorldScene.station:
        // Petits nuages de fumée ronds.
        for (var i = 0; i < 4; i++) {
          final p = (t * 0.12 + i * 0.25) % 1;
          final o = Offset(w * (0.9 - p * 0.3), h * (0.7 - p * 0.45));
          c.drawCircle(o, m * (0.03 + p * 0.05), _fill(Colors.white.withValues(alpha: 0.45 * (1 - p))));
        }
      case WorldScene.garden || WorldScene.orchard || WorldScene.market:
        // Papillons.
        for (var i = 0; i < 3; i++) {
          final o = Offset(
            w * (0.2 + 0.3 * i + 0.05 * math.sin(t * 0.6 + i)),
            h * (0.3 + 0.1 * math.cos(t * 0.8 + i * 2)),
          );
          final flap = 0.4 + 0.6 * math.sin(t * 9 + i).abs();
          final col = [Fairy.rose, Fairy.lavande, Fairy.or][i];
          for (final side in [-1.0, 1.0]) {
            c.drawOval(
              Rect.fromCenter(
                center: o + Offset(side * m * 0.012 * flap, 0),
                width: m * 0.022 * flap,
                height: m * 0.026,
              ),
              _fill(col),
            );
          }
        }
      case WorldScene.hall || WorldScene.library || WorldScene.tower:
        // Scintillements.
        for (var i = 0; i < 8; i++) {
          final o = Offset(w * ((i * 0.173 + 0.05) % 1), h * ((i * 0.317 + 0.1) % 0.7));
          final a = math.max(0.0, math.sin(t * 1.5 + i * 1.3));
          final r = m * 0.012 * a;
          final star = Path()
            ..moveTo(o.dx, o.dy - r * 2)
            ..quadraticBezierTo(o.dx, o.dy, o.dx + r * 2, o.dy)
            ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy + r * 2)
            ..quadraticBezierTo(o.dx, o.dy, o.dx - r * 2, o.dy)
            ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy - r * 2);
          c.drawPath(star, _fill(Fairy.or.withValues(alpha: 0.8 * a)));
        }
    }
  }

  @override
  bool shouldRepaint(_AmbientPainter o) => o.t != t || o.scene != scene;
}
