/// Dessin d'un personnage en calques : un seul CustomPainter qui pose chaque
/// pièce (rotation, translation, échelle, échange d'image) dans l'ordre z.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../core/audio/lipsync.dart';
import '../asset_registry.dart';
import 'rig_animator.dart';
import 'rig_def.dart';

/// Géométrie d'une pose : matrices monde de chaque pièce, dans les
/// coordonnées de la toile. Séparée du peintre pour être testée.
class RigGeometry {
  RigGeometry(this.rig, this.pose, this.rectOf);
  final RigDef rig;
  final RigPose pose;

  /// Rectangle d'une image dans la toile (canvasRect du registre).
  final Rect? Function(String imageId) rectOf;

  final Map<String, Matrix4> _world = {};

  Offset _px(Offset n) => Offset(n.dx * rig.canvas.width, n.dy * rig.canvas.height);

  Matrix4 _local(Offset pivot, PieceXf x) {
    final h = rig.canvas.height;
    return Matrix4.identity()
      ..translateByDouble(x.dx * h + pivot.dx, x.dy * h + pivot.dy, 0, 1)
      ..rotateZ(x.rotation * math.pi / 180)
      ..scaleByDouble(x.scaleX, x.scaleY, 1, 1)
      ..translateByDouble(-pivot.dx, -pivot.dy, 0, 1);
  }

  /// Matrice de la racine (saut, bascule) autour du point au sol.
  late final Matrix4 root = _local(_px(rig.ground), pose.of('racine'));

  /// Image affichée par une pièce, selon la pose.
  String? imageOf(RigPiece p) {
    if (p.img != null) return p.img;
    final s = rig.slots[p.slot];
    return s?.imageFor(pose.slots[p.slot]);
  }

  Offset _pivotOf(RigPiece p) {
    if (p.pivot != null) return _px(p.pivot!);
    final img = imageOf(p);
    final r = img == null ? null : rectOf(img);
    return r?.center ?? _px(rig.ground);
  }

  Matrix4 world(String id, [Set<String>? visiting]) {
    final cached = _world[id];
    if (cached != null) return cached;
    final p = rig.piece(id);
    if (p == null) return root;
    final seen = visiting ?? <String>{};
    if (!seen.add(id)) return root; // cycle dans le fichier : on coupe.
    final parent = p.parent == null ? root : world(p.parent!, seen);
    final m = parent.multiplied(_local(_pivotOf(p), pose.of(id)));
    _world[id] = m;
    return m;
  }

  /// Rectangle de destination (toile) et matrice d'une pièce.
  (Matrix4, Rect)? placement(RigPiece p) {
    final img = imageOf(p);
    if (img == null) return null;
    final r = rectOf(img);
    if (r == null) return null;
    if (p.attach != null) {
      final a = rig.attaches[p.attach];
      if (a == null) return null;
      final parent = rig.piece(a.parent);
      final state = parent?.slot == null ? null : pose.slots[parent!.slot];
      final at = _px(a.byState[state] ?? a.pos);
      final grip = rig.slots[p.slot]?.grip ?? const Offset(0.5, 0.5);
      final dest = Rect.fromLTWH(at.dx - grip.dx * r.width, at.dy - grip.dy * r.height, r.width, r.height);
      return (world(a.parent), dest);
    }
    return (world(p.id), r);
  }
}

/// Durée de la transition entre deux humeurs (secondes).
const double kMoodTransition = 0.3;

class RigPainter extends CustomPainter {
  RigPainter({
    required this.rig,
    required this.animator,
    required this.registry,
    required this.images,
    required this.time,
    this.mood = CharacterMood.idle,
    this.talking = false,
    this.mouthLevel,
    this.viseme,
    this.mouthBlend,
    this.moodChange,
    this.reduceMotion = false,
    this.flip = false,
    this.tints = const {},
    this.choices = const {},
    this.expression,
  }) : super(repaint: time);

  final RigDef rig;
  final RigAnimator animator;
  final AssetRegistry registry;
  final Map<String, ui.Image> images;
  final ValueNotifier<double> time;
  final CharacterMood mood;
  final bool talking;
  final ValueListenable<double>? mouthLevel;

  /// Code de visème courant ('' = pas de piste phonétique).
  final ValueListenable<String>? viseme;

  /// Mémoire du fondu entre deux bouches (garde l'état d'une image à l'autre).
  final MouthBlend? mouthBlend;

  /// Humeur précédente et instant (secondes) du changement, pour la
  /// transition entre deux animations.
  final (CharacterMood, double)? moodChange;
  final bool reduceMotion;
  final bool flip;
  final Map<String, Color> tints;
  final Map<String, String> choices;

  /// Expression imposée (nom d'expression du rig), ou null.
  final String? expression;

  @override
  void paint(Canvas canvas, Size size) {
    final level = mouthLevel?.value;
    final code = viseme?.value ?? '';
    final blend = mouthBlend;
    final a = code.isEmpty || blend == null ? 1.0 : blend.update(code, time.value);
    final pose = animator.poseAt(
      time.value,
      mood: mood,
      talking: talking,
      // Négatif = volume inconnu : motif de bouche par défaut.
      mouthLevel: level == null || level < 0 ? null : level,
      viseme: code.isEmpty ? null : code,
      prevViseme: blend?.previous,
      mouthBlend: a,
      reduceMotion: reduceMotion,
      choices: choices,
      expression: expression,
      fromMood: moodChange?.$1,
      moodBlend: moodChange == null ? 1 : ((time.value - moodChange!.$2) / kMoodTransition).clamp(0.0, 1.0),
    );
    final geo = RigGeometry(rig, pose, (id) => registry.find(id)?.canvasRect);
    final cw = rig.canvas.width, ch = rig.canvas.height;
    // Cadre utile de la toile, posé au sol et centré dans le widget.
    final f = rig.frame ?? const Rect.fromLTRB(0, 0, 1, 1);
    final fw = f.width * cw, fh = f.height * ch;
    final s = math.min(size.width / fw, size.height / fh);
    canvas.save();
    if (flip && rig.flippable) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    canvas.translate((size.width - fw * s) / 2, size.height - fh * s);
    canvas.scale(s);
    canvas.translate(-f.left * cw, -f.top * ch);
    final paint = Paint()..filterQuality = FilterQuality.medium;
    void draw(RigPiece p, RigGeometry g, double opacity) {
      final place = g.placement(p);
      if (place == null) return;
      final id = g.imageOf(p)!;
      final tintKey = p.tint ?? rig.slots[p.slot]?.tint;
      final tint = tintKey == null ? null : tints[tintKey];
      final img = (tint != null ? images['${id}_gris'] : null) ?? images[id];
      if (img == null) return;
      final (m, dest) = place;
      final xf = pose.of(p.id);
      final op = (xf.opacity * opacity * (p.hidden ? xf.show.clamp(0.0, 1.0) : 1)).clamp(0.0, 1.0);
      if (op <= 0) return;
      paint
        ..colorFilter = tint == null ? null : ColorFilter.mode(tint, BlendMode.modulate)
        ..color = Color.fromRGBO(0, 0, 0, op);
      canvas.save();
      canvas.transform(m.storage);
      canvas.drawImageRect(img, Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()), dest, paint);
      canvas.restore();
    }

    for (final p in rig.pieces) {
      final fade = p.slot == null ? null : pose.fades[p.slot];
      if (fade == null) {
        draw(p, geo, 1);
        continue;
      }
      // Fondu : la nouvelle forme est posée d'emblée, l'ancienne s'efface
      // dessous. Un fondu croisé (deux formes à moitié transparentes)
      // laisserait voir la bouche peinte de la tête : double bouche.
      final (prevState, prevOp) = fade;
      final prevPose = RigPose(pose.xf, {...pose.slots, p.slot!: prevState});
      draw(p, RigGeometry(rig, prevPose, geo.rectOf), prevOp);
      draw(p, geo, 1);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(RigPainter old) =>
      old.rig != rig ||
      old.images != images ||
      old.mood != mood ||
      old.moodChange != moodChange ||
      old.talking != talking ||
      old.expression != expression ||
      old.flip != flip ||
      old.reduceMotion != reduceMotion ||
      !mapEquals(old.tints, tints) ||
      !mapEquals(old.choices, choices);
}
