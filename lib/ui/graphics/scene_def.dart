/// Description d'un décor en calques (`worlds/<monde>/scene.json`) et
/// transformation commune toile → écran. Voir GRAPHICS_INTEGRATION_PLAN.md § 3.
library;

import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:flutter/foundation.dart';

Offset? _off(Object? v) {
  if (v is List && v.length == 2 && v[0] is num && v[1] is num) {
    return Offset((v[0] as num).toDouble(), (v[1] as num).toDouble());
  }
  return null;
}

Color? _color(Object? v) {
  if (v is! String) return null;
  final h = v.replaceFirst('#', '');
  final n = int.tryParse(h, radix: 16);
  if (n == null) return null;
  return Color(h.length <= 6 ? 0xFF000000 | n : n);
}

@immutable
class SceneLayer {
  const SceneLayer({
    required this.img,
    this.role = 'bg',
    this.parallax = 0,
    this.themable = false,
    this.required = false,
    this.dest,
  });
  final String img;
  final String role;

  /// 0 = fixe ; 1 = suit entièrement la dérive ou le défilement.
  final double parallax;
  final bool themable;
  final bool required;

  /// Position imposée dans la toile pour un plan généré isolément.
  final Rect? dest;
}

@immutable
class SceneAnchor {
  const SceneAnchor({required this.pos, this.portrait, this.size});
  final Offset pos;
  final Offset? portrait;

  /// Taille en pixels de la toile.
  final double? size;
}

@immutable
class SceneDef {
  const SceneDef({
    required this.id,
    this.design = const Size(1536, 1024),
    this.focus = const Offset(0.5, 0.5),
    this.extendTop,
    this.extendBottom,
    this.layers = const [],
    this.anchors = const {},
    this.reservedTopPt = 80,
    this.reservedBottomLeftPt = const Size(150, 150),
  });

  final String id;
  final Size design;
  final Offset focus;
  final Color? extendTop, extendBottom;
  final List<SceneLayer> layers;
  final Map<String, SceneAnchor> anchors;
  final double reservedTopPt;
  final Size reservedBottomLeftPt;

  static SceneDef? fromJson(String id, Object? j) {
    if (j is! Map) return null;
    final layers = <SceneLayer>[];
    for (final l in (j['layers'] as List? ?? const [])) {
      if (l is! Map || l['img'] is! String) continue;
      Rect? dest;
      final d = l['dest'];
      if (d is List && d.length == 4 && d.every((x) => x is num)) {
        dest = Rect.fromLTWH(
          (d[0] as num).toDouble(),
          (d[1] as num).toDouble(),
          (d[2] as num).toDouble(),
          (d[3] as num).toDouble(),
        );
      }
      layers.add(
        SceneLayer(
          img: l['img'] as String,
          role: l['role'] is String ? l['role'] as String : 'bg',
          parallax: (l['parallax'] as num?)?.toDouble() ?? 0,
          themable: l['themable'] == true,
          required: l['required'] == true,
          dest: dest,
        ),
      );
    }
    if (layers.isEmpty) return null;
    final anchors = <String, SceneAnchor>{};
    final a = j['anchors'];
    if (a is Map) {
      a.forEach((k, v) {
        if (k is! String || v is! Map) return;
        final pos = _off(v['pos']);
        if (pos == null) return;
        anchors[k] = SceneAnchor(pos: pos, portrait: _off(v['portrait']), size: (v['size'] as num?)?.toDouble());
      });
    }
    final ext = j['extend'];
    final res = j['reserved'];
    final design = _off(j['design']);
    final bl = res is Map ? _off(res['bottomLeftPt']) : null;
    return SceneDef(
      id: id,
      design: design == null ? const Size(1536, 1024) : Size(design.dx, design.dy),
      focus: _off(j['focus']) ?? const Offset(0.5, 0.5),
      extendTop: ext is Map ? _color(ext['top']) : null,
      extendBottom: ext is Map ? _color(ext['bottom']) : null,
      layers: layers,
      anchors: anchors,
      reservedTopPt: res is Map ? (res['topPt'] as num?)?.toDouble() ?? 80 : 80,
      reservedBottomLeftPt: bl == null ? const Size(150, 150) : Size(bl.dx, bl.dy),
    );
  }
}

/// Transformation unique toile → écran (BoxFit.cover centré sur `focus`),
/// partagée par tous les calques pour qu'ils restent alignés.
@immutable
class SceneTransform {
  const SceneTransform(this.scale, this.offset, this.screen);

  factory SceneTransform.cover(SceneDef def, Size screen) {
    final s = math.max(screen.width / def.design.width, screen.height / def.design.height);
    final ox = (screen.width - def.design.width * s) * def.focus.dx;
    final oy = (screen.height - def.design.height * s) * def.focus.dy;
    return SceneTransform(s, Offset(ox, oy), screen);
  }

  final double scale;
  final Offset offset;
  final Size screen;

  Offset toScreen(Offset p) => offset + p * scale;
  Rect rectToScreen(Rect r) =>
      Rect.fromLTWH(offset.dx + r.left * scale, offset.dy + r.top * scale, r.width * scale, r.height * scale);

  /// Position d'une ancre ; en portrait, la position `portrait` si elle
  /// existe ; toujours ramenée dans l'écran avec une marge de 24 pt.
  Offset anchor(SceneAnchor a) {
    final portrait = screen.height > screen.width;
    final p = toScreen(portrait && a.portrait != null ? a.portrait! : a.pos);
    return Offset(
      p.dx.clamp(24.0, math.max(24.0, screen.width - 24)),
      p.dy.clamp(24.0, math.max(24.0, screen.height - 24)),
    );
  }

  /// Le point est-il sous l'interface (bandeau haut, coin de Luna) ?
  bool inReserved(Offset p, SceneDef def) =>
      p.dy < def.reservedTopPt ||
      (p.dx < def.reservedBottomLeftPt.width && p.dy > screen.height - def.reservedBottomLeftPt.height);
}
