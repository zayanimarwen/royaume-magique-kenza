/// Kits illustrés des thèmes (lot 15) : ciel opaque, premier plan posé en
/// bas, particules qui flottent. Le thème des princesses n'a pas de kit : il
/// garde les décors illustrés propres à chaque écran.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../art/scenery.dart';
import '../graphics/asset_registry.dart';
import '../graphics/graphic_image.dart';

/// Toile commune du ciel et du premier plan (pixels du fichier livré).
const Size kThemeCanvas = Size(2048, 1536);

class ThemeKit {
  const ThemeKit(this.id, {this.fall = false});

  /// Identifiant du thème (`licornes`, `fees`…), dossier `themes/<id>/`.
  final String id;

  /// Les particules tombent (flocons) au lieu de monter.
  final bool fall;

  String get sky => 'themes/$id/${id}_ciel';
  String get foreground => 'themes/$id/${id}_premier_plan';
  String get particles => 'themes/$id/${id}_particules';

  static const Map<SceneKind, ThemeKit> _kits = {
    SceneKind.unicorn: ThemeKit('licornes'),
    SceneKind.forest: ThemeKit('fees'),
    SceneKind.mermaid: ThemeKit('sirenes'),
    SceneKind.snow: ThemeKit('neiges', fall: true),
    SceneKind.candy: ThemeKit('bonbons', fall: true),
  };

  /// Kit du monde [kind] s'il est embarqué (au moins le ciel), sinon `null`.
  static ThemeKit? of(SceneKind kind, {AssetRegistry? registry}) {
    final k = _kits[kind];
    if (k == null) return null;
    return (registry ?? AssetRegistry.instance).has(k.sky) ? k : null;
  }
}

/// Ciel + premier plan + particules, sur toute la surface. Sans [animate]
/// (animations réduites, aperçus), aucune particule n'est dessinée.
class ThemeKitBackdrop extends StatelessWidget {
  const ThemeKitBackdrop({super.key, required this.kit, this.animate = true, this.child, this.registry});

  final ThemeKit kit;
  final bool animate;
  final Widget? child;
  final AssetRegistry? registry;

  @override
  Widget build(BuildContext context) {
    final reg = registry ?? AssetRegistry.instance;
    return Stack(
      fit: StackFit.expand,
      children: [
        GraphicImage(kit.sky, registry: reg, fit: BoxFit.cover, fallback: (_) => const SizedBox()),
        CoverLayer(id: kit.foreground, canvas: kThemeCanvas, registry: reg),
        if (animate && reg.has(kit.particles))
          IgnorePointer(
            child: RepaintBoundary(
              child: ThemeParticles(kit: kit, registry: reg),
            ),
          ),
        ?child,
      ],
    );
  }
}

/// Calque recadré (`canvasRect`) posé exactement où il serait sur la toile
/// entière affichée en [BoxFit.cover] centré, comme le ciel.
class CoverLayer extends StatelessWidget {
  const CoverLayer({super.key, required this.id, required this.canvas, this.registry});
  final String id;
  final Size canvas;
  final AssetRegistry? registry;

  @override
  Widget build(BuildContext context) {
    final reg = registry ?? AssetRegistry.instance;
    final a = reg.find(id);
    if (a == null) return const SizedBox();
    final r = a.canvasRect ?? Offset.zero & canvas;
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, c) {
          final s = math.max(c.maxWidth / canvas.width, c.maxHeight / canvas.height);
          final dx = (c.maxWidth - canvas.width * s) / 2, dy = (c.maxHeight - canvas.height * s) / 2;
          return Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned(
                left: dx + r.left * s,
                top: dy + r.top * s,
                width: r.width * s,
                height: r.height * s,
                child: GraphicImage(id, registry: reg, fit: BoxFit.fill, fallback: (_) => const SizedBox()),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Une quinzaine de particules de l'atlas 4×4 qui dérivent doucement.
class ThemeParticles extends StatefulWidget {
  const ThemeParticles({super.key, required this.kit, this.registry, this.count = 14});
  final ThemeKit kit;
  final AssetRegistry? registry;
  final int count;

  @override
  State<ThemeParticles> createState() => _ThemeParticlesState();
}

class _ThemeParticlesState extends State<ThemeParticles> with SingleTickerProviderStateMixin {
  ui.Image? _atlas;
  final ValueNotifier<double> _t = ValueNotifier(0);
  late final Ticker _ticker = createTicker((d) => _t.value = d.inMicroseconds / 1e6);

  @override
  void initState() {
    super.initState();
    _load();
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _t.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ThemeParticles old) {
    super.didUpdateWidget(old);
    if (old.kit.id != widget.kit.id) {
      _atlas = null;
      _load();
    }
  }

  Future<void> _load() async {
    final id = widget.kit.id;
    final img = await (widget.registry ?? AssetRegistry.instance).decode(widget.kit.particles);
    if (!mounted || widget.kit.id != id) return;
    setState(() => _atlas = img);
  }

  @override
  Widget build(BuildContext context) {
    final atlas = _atlas;
    if (atlas == null) return const SizedBox();
    return CustomPaint(
      painter: ParticlePainter(atlas: atlas, clock: _t, fall: widget.kit.fall, count: widget.count),
    );
  }
}

class ParticlePainter extends CustomPainter {
  ParticlePainter({required this.atlas, required this.clock, required this.fall, required this.count})
    : super(repaint: clock);

  final ui.Image atlas;
  final ValueListenable<double> clock;
  final bool fall;
  final int count;

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value;
    final cell = atlas.width / 4;
    final unit = math.min(size.width, size.height);
    final paint = Paint()..filterQuality = FilterQuality.medium;
    for (var i = 0; i < count; i++) {
      // Paramètres fixes par particule (pseudo-aléatoires mais stables).
      final r1 = _hash(i * 3 + 1), r2 = _hash(i * 3 + 2), r3 = _hash(i * 3 + 3);
      final speed = 0.025 + 0.035 * r2; // fraction de hauteur par seconde
      var p = (r1 + t * speed) % 1.0;
      if (!fall) p = 1 - p;
      final y = -0.08 + p * 1.16;
      final x = (i + 0.5) / count + 0.03 * math.sin(t * (0.6 + r3) + i * 1.7);
      final side = unit * (0.045 + 0.035 * r3);
      final edge = math.min(p, 1 - p);
      final fade = (edge / 0.12).clamp(0.0, 1.0);
      final cellIdx = (i * 5) % 16;
      final src = Rect.fromLTWH((cellIdx % 4) * cell, (cellIdx ~/ 4) * cell, cell, cell);
      paint.color = Color.fromRGBO(255, 255, 255, 0.85 * fade);
      canvas.save();
      canvas.translate(x * size.width, y * size.height);
      canvas.rotate(0.25 * math.sin(t * (0.5 + r1) + i));
      canvas.drawImageRect(atlas, src, Rect.fromCenter(center: Offset.zero, width: side, height: side), paint);
      canvas.restore();
    }
  }

  static double _hash(int n) {
    final v = math.sin(n * 12.9898 + 78.233) * 43758.5453;
    return v - v.floorToDouble();
  }

  @override
  bool shouldRepaint(covariant ParticlePainter old) => old.atlas != atlas || old.fall != fall || old.count != count;
}
