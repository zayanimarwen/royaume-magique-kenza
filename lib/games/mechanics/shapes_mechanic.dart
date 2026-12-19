/// Mécanique « formes » : composer un dessin (château, fusée…) en glissant
/// chaque forme colorée dans son ombre pointillée.
///
/// Glisser une pièce, ou la toucher puis toucher l'ombre. Une ombre n'accepte
/// qu'un type de forme ; une pièce mal placée revient doucement dans le
/// plateau. Toucher une pièce posée fait entendre son nom.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/pedagogy/exercise.dart';
import '../../ui/art/props.dart';
import '../../ui/art/shapes.dart';
import '../../ui/graphics/graphic_image.dart';
import '../../ui/widgets/face_view.dart';
import '../bridge.dart';
import 'game_sprites.dart';

class ShapesMechanic extends StatefulWidget {
  final GameBridge bridge;
  const ShapesMechanic({super.key, required this.bridge});
  @override
  State<ShapesMechanic> createState() => _ShapesMechanicState();
}

/// Emplacement d'une silhouette dans un dessin (repère normalisé carré).
class _Slot {
  final GeoShape shape;
  final double x, y, size; // centre et côté (fractions du canevas)
  final double turns; // rotation en quarts de tour
  const _Slot(this.shape, this.x, this.y, this.size, [this.turns = 0]);
  _Slot withShape(GeoShape s) => _Slot(s, x, y, size, turns);
}

const _c = GeoShape.circle, _sq = GeoShape.square, _tr = GeoShape.triangle, _re = GeoShape.rectangle;
const _st = GeoShape.star, _he = GeoShape.heart, _hx = GeoShape.hexagon, _ov = GeoShape.oval, _se = GeoShape.semicircle;

/// Gabarits des dessins, des grandes formes aux détails.
const Map<String, List<_Slot>> _templates = {
  'castle': [
    _Slot(_re, 0.5, 0.62, 0.40),
    _Slot(_sq, 0.21, 0.60, 0.18),
    _Slot(_sq, 0.79, 0.60, 0.18),
    _Slot(_tr, 0.21, 0.40, 0.18),
    _Slot(_tr, 0.79, 0.40, 0.18),
    _Slot(_se, 0.5, 0.70, 0.16),
    _Slot(_st, 0.5, 0.34, 0.14),
  ],
  'rocket': [
    _Slot(_re, 0.5, 0.55, 0.42, 1),
    _Slot(_tr, 0.5, 0.22, 0.22),
    _Slot(_c, 0.5, 0.48, 0.12),
    _Slot(_tr, 0.3, 0.74, 0.16),
    _Slot(_tr, 0.7, 0.74, 0.16),
    _Slot(_st, 0.82, 0.16, 0.14),
  ],
  'house': [
    _Slot(_sq, 0.5, 0.64, 0.40),
    _Slot(_tr, 0.5, 0.28, 0.42),
    _Slot(_re, 0.5, 0.74, 0.18, 1),
    _Slot(_sq, 0.37, 0.57, 0.10),
    _Slot(_c, 0.86, 0.14, 0.14),
    _Slot(_he, 0.63, 0.57, 0.10),
  ],
  'tree': [
    _Slot(_re, 0.5, 0.76, 0.30, 1),
    _Slot(_c, 0.5, 0.38, 0.40),
    _Slot(_ov, 0.24, 0.50, 0.22),
    _Slot(_ov, 0.76, 0.50, 0.22),
    _Slot(_c, 0.40, 0.32, 0.10),
    _Slot(_he, 0.60, 0.42, 0.10),
  ],
  'boat': [
    _Slot(_se, 0.5, 0.76, 0.50, 2),
    _Slot(_re, 0.5, 0.46, 0.34, 1),
    _Slot(_tr, 0.30, 0.46, 0.24),
    _Slot(_tr, 0.71, 0.46, 0.24),
    _Slot(_c, 0.86, 0.13, 0.14),
    _Slot(_st, 0.14, 0.13, 0.12),
  ],
  'flower': [
    _Slot(_c, 0.5, 0.34, 0.20),
    _Slot(_re, 0.5, 0.74, 0.36, 1),
    _Slot(_ov, 0.27, 0.34, 0.20),
    _Slot(_ov, 0.73, 0.34, 0.20),
    _Slot(_ov, 0.32, 0.72, 0.18),
    _Slot(_ov, 0.68, 0.72, 0.18),
    _Slot(_he, 0.5, 0.13, 0.15),
  ],
  'robot': [
    _Slot(_re, 0.5, 0.60, 0.40),
    _Slot(_sq, 0.5, 0.29, 0.24),
    _Slot(_c, 0.44, 0.28, 0.07),
    _Slot(_c, 0.56, 0.28, 0.07),
    _Slot(_re, 0.20, 0.60, 0.24, 1),
    _Slot(_re, 0.80, 0.60, 0.24, 1),
    _Slot(_hx, 0.5, 0.86, 0.14),
  ],
  'unicorn': [
    _Slot(_ov, 0.45, 0.58, 0.44),
    _Slot(_c, 0.76, 0.34, 0.20),
    _Slot(_tr, 0.82, 0.17, 0.12),
    _Slot(_re, 0.34, 0.83, 0.18, 1),
    _Slot(_re, 0.56, 0.83, 0.18, 1),
    _Slot(_st, 0.15, 0.18, 0.12),
    _Slot(_he, 0.15, 0.50, 0.12),
  ],
};

const _pieceColors = [
  Color(0xFFE85A71),
  Color(0xFF4A90E2),
  Color(0xFFF7C948),
  Color(0xFF52B788),
  Color(0xFF9B6BD8),
  Color(0xFFF79D3E),
  Color(0xFFF48FB1),
];

class _ShapesMechanicState extends State<ShapesMechanic> {
  final GlobalKey _canvasKey = GlobalKey();
  late final List<_Slot> _slots;
  late final List<GeoShape> _pieces; // une pièce par forme de l'exercice
  late final List<int> _trayOrder; // ordre d'affichage dans le plateau
  final Map<int, int> _placedIn = {}; // slot -> pièce
  final Map<int, int> _bounces = {}; // pièce -> compteur de rebonds
  int? _selected;
  int _mistakes = 0;
  bool _done = false;

  ShapePuzzleExercise get ex => widget.bridge.exercise as ShapePuzzleExercise;

  @override
  void initState() {
    super.initState();
    _pieces = [for (final n in ex.shapes) shapeByName(n) ?? GeoShape.circle];
    _slots = _layout(ex.picture, _pieces);
    _trayOrder = List.generate(_pieces.length, (i) => i);
    // Mélange déterministe : on évite l'ordre du gabarit (grandes formes d'abord).
    final rng = math.Random(ex.picture.hashCode ^ _pieces.length);
    _trayOrder.shuffle(rng);
  }

  /// Associe chaque forme à un emplacement du gabarit (même type d'abord,
  /// sinon un emplacement libre, sinon une case ajoutée en haut).
  static List<_Slot> _layout(String picture, List<GeoShape> pieces) {
    final template = _templates[picture] ?? const <_Slot>[];
    final used = List.filled(template.length, false);
    final out = List<_Slot?>.filled(pieces.length, null);
    for (var i = 0; i < pieces.length; i++) {
      final j = template.indexed.where((e) => !used[e.$1] && e.$2.shape == pieces[i]).map((e) => e.$1).firstOrNull;
      if (j != null) {
        used[j] = true;
        out[i] = template[j];
      }
    }
    var extra = 0;
    for (var i = 0; i < pieces.length; i++) {
      if (out[i] != null) continue;
      final j = used.indexOf(false);
      if (j >= 0) {
        used[j] = true;
        out[i] = template[j].withShape(pieces[i]);
      } else {
        final n = pieces.length;
        final cols = math.max(1, math.min(4, n));
        out[i] = _Slot(
          pieces[i],
          (extra % cols + 0.5) / cols,
          template.isEmpty ? 0.2 + (extra ~/ cols) * 0.3 : 0.1,
          template.isEmpty ? 0.22 : 0.12,
        );
        extra++;
      }
    }
    return [for (final s in out) s!];
  }

  bool _isPlaced(int piece) => _placedIn.containsValue(piece);

  /// Emplacements sous un point du canevas (coordonnées normalisées).
  List<int> _slotsAt(Offset p) => [
    for (var j = 0; j < _slots.length; j++)
      if ((p.dx - _slots[j].x).abs() <= _slots[j].size / 2 + 0.02 &&
          (p.dy - _slots[j].y).abs() <= _slots[j].size / 2 + 0.02)
        j,
  ];

  Offset? _normalized(Offset global) {
    final box = _canvasKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    final l = box.globalToLocal(global);
    return Offset(l.dx / box.size.width, l.dy / box.size.height);
  }

  /// Tente de poser [piece] au point [p] (repère normalisé).
  void _drop(int piece, Offset p) {
    if (_done || _isPlaced(piece)) return;
    final under = _slotsAt(p);
    if (under.isEmpty) return; // lâchée hors du dessin : retour au plateau sans erreur
    final free = under.where((j) => !_placedIn.containsKey(j)).toList();
    final match = free.where((j) => _slots[j].shape == _pieces[piece]).firstOrNull;
    if (match != null) {
      _place(piece, match);
    } else if (free.isNotEmpty) {
      _wrong(piece);
    }
  }

  void _place(int piece, int slot) {
    setState(() {
      _placedIn[slot] = piece;
      _selected = null;
    });
    widget.bridge.sfx('snap');
    if (_placedIn.length == _pieces.length) {
      setState(() => _done = true);
      widget.bridge.finish(errors: _mistakes);
    }
  }

  void _wrong(int piece) {
    _mistakes++;
    setState(() {
      _bounces[piece] = (_bounces[piece] ?? 0) + 1;
      _selected = null;
    });
    widget.bridge.mistake(confusedWith: geoShapeLabels[_pieces[piece]]);
  }

  void _tapCanvas(Offset global) {
    final p = _normalized(global);
    if (p == null) return;
    final sel = _selected;
    if (sel != null) {
      final under = _slotsAt(p);
      if (under.any((j) => !_placedIn.containsKey(j))) {
        _drop(sel, p);
        return;
      }
    }
    // Toucher une pièce posée : on entend son nom.
    final filled = _slotsAt(p).where(_placedIn.containsKey).toList();
    if (filled.isNotEmpty) {
      final j = filled.reduce((a, b) => _slots[a].size <= _slots[b].size ? a : b);
      final label = geoShapeLabels[_pieces[_placedIn[j]!]];
      if (label != null) widget.bridge.speak(label);
    }
  }

  void _tapPiece(int piece) {
    if (_done) return;
    widget.bridge.sfx('tap');
    setState(() => _selected = _selected == piece ? null : piece);
    final label = geoShapeLabels[_pieces[piece]];
    if (label != null) widget.bridge.speak(label);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final landscape = box.maxWidth > box.maxHeight * 1.1;
        final remaining = [
          for (final i in _trayOrder)
            if (!_isPlaced(i)) i,
        ];
        if (landscape) {
          final side = math.min(box.maxHeight - 16, box.maxWidth * 0.6);
          return Row(
            children: [
              Expanded(child: Center(child: _canvas(side))),
              SizedBox(width: math.max(160.0, box.maxWidth - side - 40), child: _tray(remaining, vertical: true)),
            ],
          );
        }
        final trayH = math.min(170.0, box.maxHeight * 0.3);
        final side = math.min(box.maxWidth - 16, box.maxHeight - trayH - 16);
        return Column(
          children: [
            Expanded(child: Center(child: _canvas(side))),
            SizedBox(height: trayH, child: _tray(remaining, vertical: false)),
          ],
        );
      },
    );
  }

  Widget _canvas(double side) {
    final t = widget.bridge.theme;
    final reduce = widget.bridge.reduceMotion;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: (d) => _tapCanvas(d.globalPosition),
      child: AnimatedScale(
        scale: _done && !reduce ? 1.04 : 1,
        duration: const Duration(milliseconds: 400),
        child: Container(
          key: _canvasKey,
          width: side,
          height: side,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: _done ? const Color(0xFFFFC94D) : t.secondary, width: _done ? 6 : 4),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (var j = 0; j < _slots.length; j++) _slotView(j, side),
              if (_done)
                for (final (x, y) in const [(0.08, 0.08), (0.92, 0.1), (0.1, 0.9), (0.9, 0.9)])
                  Positioned(
                    left: x * side - side * 0.06,
                    top: y * side - side * 0.06,
                    child: IgnorePointer(
                      child: Prop(kind: PropKind.star, size: side * 0.12),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _slotView(int j, double side) {
    final s = _slots[j];
    final piece = _placedIn[j];
    final dim = s.size * side;
    final t = widget.bridge.theme;
    final child = piece == null
        ? GeoShapeWidget(s.shape, t.ink, dim, outlineOnly: true)
        : _shape(_pieces[piece], _pieceColors[piece % _pieceColors.length], dim);
    return Positioned(
      key: ValueKey('slot_$j'),
      left: s.x * side - dim / 2,
      top: s.y * side - dim / 2,
      width: dim,
      height: dim,
      child: IgnorePointer(
        child: RotatedBox(quarterTurns: s.turns.round(), child: child),
      ),
    );
  }

  /// Pièces en bois illustrées (puzzle géométrique), lots 04E et 11 ; le
  /// losange reste dessiné.
  static const _woodArt = {
    GeoShape.square: 'games/puzzle_geo/puzzle_geo_forme_carre',
    GeoShape.rectangle: 'games/puzzle_geo/puzzle_geo_forme_rectangle',
    GeoShape.circle: 'games/puzzle_geo/puzzle_geo_forme_rond',
    GeoShape.triangle: 'games/puzzle_geo/puzzle_geo_forme_triangle',
    GeoShape.star: 'games/puzzle_geo/puzzle_geo_forme_etoile',
    GeoShape.heart: 'games/puzzle_geo/puzzle_geo_forme_coeur',
    GeoShape.hexagon: 'games/puzzle_geo/puzzle_geo_forme_hexagone',
    GeoShape.oval: 'games/puzzle_geo/puzzle_geo_forme_ovale',
    GeoShape.semicircle: 'games/puzzle_geo/puzzle_geo_forme_demi_disque',
  };

  /// Une forme pleine de côté [m]. La pièce illustrée prend exactement le
  /// cadre de la silhouette dessinée (même tracé que GeoShapeWidget, demi-disque
  /// compris, dont le cadre n'est pas centré), pour tomber pile dans son ombre.
  Widget _shape(GeoShape shape, Color color, double m) {
    final id = widget.bridge.activity.id == 'puzzle_geo' ? _woodArt[shape] : null;
    if (id == null || !gameArt(id)) return GeoShapeWidget(shape, color, m);
    final box = geoShapePath(shape, Size(m, m)).getBounds();
    return SizedBox(
      width: m,
      height: m,
      child: Stack(
        children: [
          Positioned.fromRect(
            rect: box,
            child: GraphicImage(id, fit: BoxFit.fill, fallback: (_) => GeoShapeWidget(shape, color, m)),
          ),
        ],
      ),
    );
  }

  Widget _tray(List<int> remaining, {required bool vertical}) {
    final t = widget.bridge.theme;
    return LayoutBuilder(
      builder: (context, b) {
        final n = math.max(1, remaining.length);
        final pieceSide = vertical
            ? math.min(110.0, math.max(64.0, math.min(b.maxWidth / 2 - 24, b.maxHeight / ((n + 1) ~/ 2) - 24)))
            : math.min(110.0, math.max(64.0, math.min(b.maxHeight - 40, b.maxWidth / math.min(n, 4) - 20)));
        return Container(
          margin: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: t.surface.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: t.secondary, width: 3),
          ),
          child: Center(
            child: SingleChildScrollView(
              scrollDirection: vertical ? Axis.vertical : Axis.horizontal,
              padding: const EdgeInsets.all(10),
              child: Wrap(
                direction: Axis.horizontal,
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: [for (final i in remaining) _piece(i, pieceSide)],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _piece(int i, double side) {
    final color = _pieceColors[i % _pieceColors.length];
    final shape = _shape(_pieces[i], color, side * 0.86);
    final selected = _selected == i;
    final body = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: side,
      height: side,
      decoration: BoxDecoration(
        color: selected ? const Color(0xFFFFF3C4) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: selected ? const Color(0xFFFFC94D) : Colors.white, width: selected ? 5 : 3),
        boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 6, offset: Offset(0, 3))],
      ),
      child: Center(child: shape),
    );
    return _Bounce(
      key: ValueKey('piece_$i'),
      tick: _bounces[i] ?? 0,
      enabled: !widget.bridge.reduceMotion,
      child: Draggable<int>(
        data: i,
        maxSimultaneousDrags: _done ? 0 : 1,
        feedback: _shape(_pieces[i], color, side * 0.86),
        childWhenDragging: Opacity(opacity: 0.3, child: body),
        onDragEnd: (d) {
          if (d.wasAccepted) return;
          final p = _normalized(d.offset + Offset(side * 0.43, side * 0.43));
          if (p != null) _drop(i, p);
        },
        child: GestureDetector(onTap: () => _tapPiece(i), child: body),
      ),
    );
  }
}

/// Petit rebond (pièce refusée), relancé à chaque changement de [tick].
class _Bounce extends StatelessWidget {
  final int tick;
  final bool enabled;
  final Widget child;
  const _Bounce({super.key, required this.tick, required this.enabled, required this.child});
  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return TweenAnimationBuilder<double>(
      key: ValueKey(tick),
      tween: Tween(begin: tick == 0 ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 500),
      builder: (_, v, c) => Transform.translate(offset: Offset(0, -math.sin(v * math.pi * 2) * 14 * (1 - v)), child: c),
      child: child,
    );
  }
}
