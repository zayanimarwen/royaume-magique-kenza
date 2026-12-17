/// Décor en calques : fond, plans de parallaxe, personnages, objets
/// interactifs, effets, puis l'interface Flutter par-dessus.
library;

import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'asset_registry.dart';
import 'scene_def.dart';

class LayeredScene extends StatefulWidget {
  const LayeredScene({
    super.key,
    required this.scene,
    required this.fallback,
    this.theme,
    this.reduceMotion = false,
    this.characters = const {},
    this.objects = const {},
    this.effects,
    this.child,
    this.scroll,
    this.registry,
  });

  /// Identifiant de la scène (`worlds/jardin_lettres`).
  final String scene;

  /// Décor programmatique actuel, affiché si la scène est incomplète.
  final Widget fallback;
  final String? theme;
  final bool reduceMotion;

  /// Personnages et objets, placés sur les ancres de même nom.
  final Map<String, Widget> characters;
  final Map<String, Widget> objects;

  /// Calque d'effets (particules), au-dessus des objets.
  final Widget? effects;

  /// Interface, hors transformation.
  final Widget? child;

  /// Défilement horizontal (carte) en pixels d'écran ; sinon dérive lente.
  final ValueListenable<double>? scroll;
  final AssetRegistry? registry;

  @override
  State<LayeredScene> createState() => _LayeredSceneState();
}

class _LayeredSceneState extends State<LayeredScene> with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _drift = ValueNotifier<double>(0);
  late final Ticker _ticker = createTicker((d) {
    // Dérive lente ±8 px de toile, période ~20 s.
    _drift.value = 8 * math.sin(d.inMilliseconds / 1000 * 2 * math.pi / 20);
  });

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(covariant LayeredScene old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final run = !widget.reduceMotion && widget.scroll == null;
    if (run && !_ticker.isActive) _ticker.start();
    if (!run && _ticker.isActive) _ticker.stop();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reg = widget.registry ?? AssetRegistry.instance;
    final def = reg.scene(widget.scene);
    if (def == null) {
      return Stack(fit: StackFit.expand, children: [widget.fallback, if (widget.child != null) widget.child!]);
    }
    return LayoutBuilder(
      builder: (context, c) {
        final size = Size(c.maxWidth, c.maxHeight);
        final tf = SceneTransform.cover(def, size);
        final motion = widget.scroll ?? _drift;
        final layers = <Widget>[];
        for (final l in def.layers) {
          final asset = reg.find(l.img, theme: l.themable ? widget.theme : null);
          if (asset == null) continue;
          final r = l.dest ?? asset.canvasRect ?? Offset.zero & def.design;
          final rect = tf.rectToScreen(r);
          final img = Image(
            image: reg.provider(
              l.img,
              theme: l.themable ? widget.theme : null,
              cacheWidth: (rect.width * MediaQuery.devicePixelRatioOf(context)).ceil(),
            )!,
            fit: BoxFit.fill,
            gaplessPlayback: true,
            excludeFromSemantics: true,
          );
          layers.add(
            l.parallax == 0 || widget.reduceMotion
                ? Positioned.fromRect(
                    rect: rect,
                    child: RepaintBoundary(child: img),
                  )
                : AnimatedBuilder(
                    animation: motion,
                    builder: (_, child) => Positioned.fromRect(
                      rect: rect.shift(Offset(motion.value * l.parallax * (widget.scroll == null ? tf.scale : 1), 0)),
                      child: child!,
                    ),
                    child: RepaintBoundary(child: img),
                  ),
          );
        }
        Widget place(String name, Widget w) {
          final a = def.anchors[name];
          if (a == null) return const SizedBox.shrink();
          final p = tf.anchor(a);
          final side = math.max(64.0, (a.size ?? 160) * tf.scale);
          return Positioned(left: p.dx - side / 2, top: p.dy - side, width: side, height: side, child: w);
        }

        return Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [def.extendTop ?? const Color(0xFFBFD9FF), def.extendBottom ?? const Color(0xFFA6DB92)],
                ),
              ),
            ),
            ...layers,
            for (final e in widget.characters.entries) place(e.key, e.value),
            for (final e in widget.objects.entries) place(e.key, e.value),
            if (widget.effects != null && !widget.reduceMotion)
              Positioned.fill(child: IgnorePointer(child: widget.effects!)),
            if (widget.child != null) widget.child!,
          ],
        );
      },
    );
  }
}
