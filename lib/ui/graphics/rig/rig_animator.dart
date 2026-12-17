/// Calcul d'une pose à un instant donné : superposition de couches
/// (respiration + humeur + clignement + bouche). Pur et sans état, donc
/// testable sans rendu.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'rig_def.dart';

/// Humeurs communes à tous les personnages (mêmes valeurs que `LunaMood`,
/// plus la danse et le salut).
enum CharacterMood { idle, talking, listening, thinking, happy, celebrating, encouraging, sleeping, dancing, waving }

/// Transformation d'une pièce. Rotations et translations s'additionnent,
/// échelles et opacités se multiplient.
@immutable
class PieceXf {
  const PieceXf({this.rotation = 0, this.dx = 0, this.dy = 0, this.scaleX = 1, this.scaleY = 1, this.opacity = 1});
  static const identity = PieceXf();

  /// Degrés.
  final double rotation;

  /// Fractions de la hauteur de la toile.
  final double dx, dy;
  final double scaleX, scaleY, opacity;

  PieceXf apply(RigProp p, double v) => switch (p) {
    RigProp.rotation => _copy(rotation: rotation + v),
    RigProp.dx => _copy(dx: dx + v),
    RigProp.dy => _copy(dy: dy + v),
    RigProp.scaleX => _copy(scaleX: scaleX * v),
    RigProp.scaleY => _copy(scaleY: scaleY * v),
    RigProp.opacity => _copy(opacity: opacity * v),
  };

  PieceXf _copy({double? rotation, double? dx, double? dy, double? scaleX, double? scaleY, double? opacity}) => PieceXf(
    rotation: rotation ?? this.rotation,
    dx: dx ?? this.dx,
    dy: dy ?? this.dy,
    scaleX: scaleX ?? this.scaleX,
    scaleY: scaleY ?? this.scaleY,
    opacity: opacity ?? this.opacity,
  );
}

/// Pose calculée : transformations par pièce (dont `racine`) et état de
/// chaque emplacement.
@immutable
class RigPose {
  const RigPose(this.xf, this.slots);
  final Map<String, PieceXf> xf;
  final Map<String, String> slots;

  PieceXf of(String piece) => xf[piece] ?? PieceXf.identity;
}

/// Pseudo-hasard déterministe dans [0, 1).
double _hash(int n) {
  final x = math.sin(n * 12.9898 + 78.233) * 43758.5453;
  return x - x.floorToDouble();
}

const Map<CharacterMood, String> _moodClip = {
  CharacterMood.talking: 'parole',
  CharacterMood.listening: 'ecoute',
  CharacterMood.thinking: 'reflexion',
  CharacterMood.happy: 'joie',
  CharacterMood.celebrating: 'celebration',
  CharacterMood.encouraging: 'encouragement',
  CharacterMood.dancing: 'danse',
  CharacterMood.waving: 'salut',
  CharacterMood.idle: 'repos',
};

const Map<CharacterMood, String> _moodExpression = {
  CharacterMood.idle: 'neutre',
  CharacterMood.talking: 'sourire',
  CharacterMood.listening: 'ecoute',
  CharacterMood.thinking: 'reflexion',
  CharacterMood.happy: 'joie',
  CharacterMood.celebrating: 'joie',
  CharacterMood.encouraging: 'sourire',
  CharacterMood.sleeping: 'sommeil',
  CharacterMood.dancing: 'joie',
  CharacterMood.waving: 'sourire',
};

/// Calcule les poses d'un rig.
class RigAnimator {
  RigAnimator(this.rig, this.clips);
  final RigDef rig;
  final Map<String, RigClip> clips;

  RigClip? clip(String name) => clips[rig.clipOverrides[name] ?? name] ?? clips[name];

  /// Pose à l'instant [t] (secondes).
  ///
  /// [mouthLevel] : amplitude de la voix (0..1) si elle est connue ; sinon
  /// une alternance pseudo-aléatoire de formes de bouche pendant la parole.
  /// Ce n'est pas une synchronisation labiale phonétique.
  RigPose poseAt(
    double t, {
    CharacterMood mood = CharacterMood.idle,
    bool talking = false,
    double? mouthLevel,
    bool reduceMotion = false,
    Map<String, String> choices = const {},
  }) {
    final xf = <String, PieceXf>{};
    void play(RigClip? c) {
      if (c == null) return;
      var u = t / c.duration;
      u = c.loop ? u - u.floorToDouble() : u.clamp(0.0, 1.0);
      for (final tr in c.tracks) {
        if (tr.piece != 'racine' && rig.piece(tr.piece) == null) continue;
        xf[tr.piece] = (xf[tr.piece] ?? PieceXf.identity).apply(tr.prop, tr.valueAt(u));
      }
    }

    final sleeping = mood == CharacterMood.sleeping;
    if (!reduceMotion) {
      play(clip(sleeping ? 'respiration_sommeil' : 'respiration'));
      if (!sleeping) play(clip('secondaire'));
      final name = _moodClip[mood];
      if (name != null) play(clip(name));
      if (talking && mood != CharacterMood.talking) play(clip('parole'));
    }

    // Emplacements : défauts, choix du profil, expression, clip, puis yeux
    // et bouche.
    final slots = <String, String>{};
    rig.slots.forEach((id, s) {
      final linked = s.link == null ? null : choices[s.link];
      final st = linked ?? s.defaultState;
      if (st != null) slots[id] = st;
    });
    final expr = rig.expressions[_moodExpression[mood]] ?? rig.expressions['neutre'];
    if (expr != null) slots.addAll(expr);
    final active = _moodClip[mood] == null ? null : clip(_moodClip[mood]!);
    if (active != null && !reduceMotion) slots.addAll(active.slots);

    if (!sleeping && rig.slots.containsKey('yeux')) {
      final e = _blink(t);
      if (e != null && rig.slots['yeux']!.hasState(e)) slots['yeux'] = e;
    }
    if ((talking || mood == CharacterMood.talking) && rig.slots.containsKey('bouche')) {
      final v = _viseme(t, mouthLevel, reduceMotion);
      final st = rig.visemes[v];
      if (st != null && rig.slots['bouche']!.hasState(st)) slots['bouche'] = st;
    }
    rig.rotationLimits.forEach((piece, max) {
      final x = xf[piece];
      if (x != null && x.rotation.abs() > max) {
        xf[piece] = x.apply(RigProp.rotation, x.rotation.sign * max - x.rotation);
      }
    });
    return RigPose(xf, slots);
  }

  /// Clignement : un par cycle de 4 s, à un moment pseudo-aléatoire,
  /// double clignement une fois sur sept environ.
  static String? _blink(double t) {
    const cycle = 4.0;
    final k = (t / cycle).floor();
    final local = t - k * cycle;
    final at = 0.3 + _hash(k) * 2.8;
    bool inBlink(double start) {
      final d = local - start;
      return d >= 0 && d < 0.09;
    }

    bool edge(double start) {
      final d = local - start;
      return (d >= -0.04 && d < 0) || (d >= 0.09 && d < 0.13);
    }

    final twice = _hash(k + 7919) < 0.15;
    if (inBlink(at) || (twice && inBlink(at + 0.25))) return 'fermes';
    if (edge(at) || (twice && edge(at + 0.25))) return 'mi_clos';
    return null;
  }

  /// Forme de bouche générique : ferme, m, e, a, o.
  static String _viseme(double t, double? level, bool reduceMotion) {
    if (level != null) {
      // Grande bouche seulement sur les pics : une parole normale alterne
      // surtout bouche entrouverte et arrondie.
      if (level < 0.12) return 'ferme';
      if (level < 0.5) return 'e';
      if (level < 0.85) return 'o';
      return 'a';
    }
    if (reduceMotion) return (t / 0.3).floor().isEven ? 'a' : 'ferme';
    final seg = (t / 0.115).floor();
    final h = _hash(seg);
    if (h < 0.15) return 'm';
    return const ['e', 'a', 'o'][(_hash(seg + 104729) * 3).floor().clamp(0, 2)];
  }
}
