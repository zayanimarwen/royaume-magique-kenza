/// Calcul d'une pose à un instant donné : superposition de couches
/// (respiration + humeur + clignement + bouche). Pur et sans état, donc
/// testable sans rendu.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../../core/audio/lipsync.dart';
import 'rig_def.dart';

/// Humeurs communes à tous les personnages (mêmes valeurs que `LunaMood`,
/// plus la danse et le salut).
enum CharacterMood {
  idle,
  talking,
  listening,
  thinking,
  happy,
  celebrating,
  encouraging,
  sleeping,
  dancing,
  waving,
  walking,
}

/// Transformation d'une pièce. Rotations et translations s'additionnent,
/// échelles et opacités se multiplient.
@immutable
class PieceXf {
  const PieceXf({
    this.rotation = 0,
    this.dx = 0,
    this.dy = 0,
    this.scaleX = 1,
    this.scaleY = 1,
    this.opacity = 1,
    this.show = 0,
  });
  static const identity = PieceXf();

  /// Degrés.
  final double rotation;

  /// Fractions de la hauteur de la toile.
  final double dx, dy;
  final double scaleX, scaleY, opacity;

  /// Apparition d'une pièce cachée (0 = invisible, 1 = visible).
  final double show;

  PieceXf apply(RigProp p, double v) => switch (p) {
    RigProp.rotation => _copy(rotation: rotation + v),
    RigProp.dx => _copy(dx: dx + v),
    RigProp.dy => _copy(dy: dy + v),
    RigProp.scaleX => _copy(scaleX: scaleX * v),
    RigProp.scaleY => _copy(scaleY: scaleY * v),
    RigProp.opacity => _copy(opacity: opacity * v),
    RigProp.show => _copy(show: show + v),
  };

  /// Interpolation linéaire vers [b] (0 = this, 1 = b).
  PieceXf lerp(PieceXf b, double k) {
    double l(double x, double y) => x + (y - x) * k;
    return PieceXf(
      rotation: l(rotation, b.rotation),
      dx: l(dx, b.dx),
      dy: l(dy, b.dy),
      scaleX: l(scaleX, b.scaleX),
      scaleY: l(scaleY, b.scaleY),
      opacity: l(opacity, b.opacity),
      show: l(show, b.show),
    );
  }

  PieceXf withVisibility({required double opacity, required double show}) => _copy(opacity: opacity, show: show);

  PieceXf _copy({
    double? rotation,
    double? dx,
    double? dy,
    double? scaleX,
    double? scaleY,
    double? opacity,
    double? show,
  }) => PieceXf(
    rotation: rotation ?? this.rotation,
    dx: dx ?? this.dx,
    dy: dy ?? this.dy,
    scaleX: scaleX ?? this.scaleX,
    scaleY: scaleY ?? this.scaleY,
    opacity: opacity ?? this.opacity,
    show: show ?? this.show,
  );
}

/// Pose calculée : transformations par pièce (dont `racine`) et état de
/// chaque emplacement.
@immutable
class RigPose {
  const RigPose(this.xf, this.slots, [this.fades = const {}]);
  final Map<String, PieceXf> xf;
  final Map<String, String> slots;

  /// Fondu en cours par emplacement : état précédent et son opacité
  /// restante (0..1), dessiné sous l'état courant.
  final Map<String, (String, double)> fades;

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
  CharacterMood.walking: 'marche',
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
  CharacterMood.walking: 'sourire',
};

/// Calcule les poses d'un rig.
class RigAnimator {
  RigAnimator(this.rig, this.clips);
  final RigDef rig;
  final Map<String, RigClip> clips;

  RigClip? clip(String name) => clips[rig.clipOverrides[name] ?? name] ?? clips[name];

  /// Pose à l'instant [t] (secondes).
  ///
  /// Bouche, par ordre de priorité :
  /// - [viseme] : code de la piste phonétique (voir lipsync.dart), avec
  ///   [prevViseme] et [mouthBlend] pour le fondu entre deux formes ;
  /// - [mouthLevel] : amplitude de la voix (0..1), pour les enregistrements
  ///   sans piste ;
  /// - sinon une alternance pseudo-aléatoire pendant la parole.
  RigPose poseAt(
    double t, {
    CharacterMood mood = CharacterMood.idle,
    bool talking = false,
    double? mouthLevel,
    String? viseme,
    String? prevViseme,
    double mouthBlend = 1,
    bool reduceMotion = false,
    Map<String, String> choices = const {},
    CharacterMood? fromMood,
    double moodBlend = 1,
    String? expression,
  }) {
    // Transition d'humeur : les transformations passent en douceur de
    // l'ancienne pose à la nouvelle (pas de bras qui saute d'un coup).
    if (fromMood != null && fromMood != mood && moodBlend < 1 && !reduceMotion) {
      final a = poseAt(
        t,
        mood: fromMood,
        talking: talking,
        reduceMotion: reduceMotion,
        choices: choices,
        expression: expression,
      );
      final b = poseAt(
        t,
        mood: mood,
        talking: talking,
        mouthLevel: mouthLevel,
        viseme: viseme,
        prevViseme: prevViseme,
        mouthBlend: mouthBlend,
        reduceMotion: reduceMotion,
        choices: choices,
        expression: expression,
      );
      final k = moodBlend.clamp(0.0, 1.0);
      final e = k * k * (3 - 2 * k);
      final keys = {...a.xf.keys, ...b.xf.keys};
      // D'une pose illustrée à une autre (salut → pouce…), les deux clips
      // masquent le membre articulé : sans correction, il n'y aurait plus
      // de bras pendant la transition. On le remet alors visible, il voyage
      // d'une pose à l'autre, et la nouvelle illustration le relaie à la fin.
      bool on(RigPose p, String id) => p.of(id).show > 0.5;
      final swap = keys.any((id) => on(a, id) && !on(b, id)) && keys.any((id) => on(b, id) && !on(a, id));
      double opacityOf(String id) {
        final o = math.max(a.of(id).opacity, b.of(id).opacity);
        if (!swap || o > 0) return o;
        final piece = rig.piece(id);
        return piece != null && !piece.hidden ? 1 : o;
      }

      // Pas de fondu entre un membre articulé et sa pose illustrée (on
      // verrait deux bras) : pendant la transition, le membre articulé reste
      // visible et rejoint la pose ; l'illustration n'apparaît qu'à la fin
      // (et disparaît dès le début en sortie), quand les deux coïncident.
      return RigPose(
        {
          for (final id in keys)
            id: a
                .of(id)
                .lerp(b.of(id), e)
                .withVisibility(opacity: opacityOf(id), show: math.min(a.of(id).show, b.of(id).show)),
        },
        b.slots,
        b.fades,
      );
    }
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
    // Expression imposée (scènes : bâillement, œil ouvert…) si le rig la
    // connaît ; sinon celle de l'humeur.
    final expr = rig.expressions[expression] ?? rig.expressions[_moodExpression[mood]] ?? rig.expressions['neutre'];
    if (expr != null) slots.addAll(expr);
    final active = _moodClip[mood] == null ? null : clip(_moodClip[mood]!);
    if (active != null && !reduceMotion) {
      slots.addAll(active.slots);
      active.sequences.forEach((id, seq) {
        // Variante liée au profil (jambes de marche par chaussures,
        // « bottines_3 ») si le rig la connaît, sinon l'état de base.
        final st = RigClip.sequenceAt(seq, t);
        final slot = rig.slots[id];
        final v = slot?.link == null ? null : choices[slot!.link];
        slots[id] = v != null && slot!.hasState('${v}_$st') ? '${v}_$st' : st;
      });
    }

    if (!sleeping && rig.slots.containsKey('yeux')) {
      final e = _blink(t);
      if (e != null && rig.slots['yeux']!.hasState(e)) slots['yeux'] = e;
    }
    final fades = <String, (String, double)>{};
    final mouth = rig.slots['bouche'];
    final speaks = talking || mood == CharacterMood.talking;
    if (speaks && mouth != null && viseme != null && viseme.isNotEmpty) {
      // Piste phonétique : elle commande aussi la fermeture dans les silences.
      final st = mouthState(viseme);
      if (st != null) {
        slots['bouche'] = st;
        final prev = prevViseme == null || prevViseme.isEmpty ? null : mouthState(prevViseme);
        if (!reduceMotion && prev != null && prev != slots['bouche'] && mouthBlend < 1) {
          fades['bouche'] = (prev, 1 - mouthBlend);
        }
      }
    } else if (speaks && mouth != null) {
      final st = mouthState(_viseme(t, mouthLevel, reduceMotion));
      if (st != null) slots['bouche'] = st;
    }
    rig.rotationLimits.forEach((piece, max) {
      final x = xf[piece];
      if (x != null && x.rotation.abs() > max) {
        xf[piece] = x.apply(RigProp.rotation, x.rotation.sign * max - x.rotation);
      }
    });
    return RigPose(xf, slots, fades);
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

  /// État de l'emplacement `bouche` pour un code de visème, en suivant
  /// l'ordre de repli quand le personnage n'a pas cette forme.
  String? mouthState(String code) {
    final mouth = rig.slots['bouche'];
    if (mouth == null) return null;
    for (final k in visemeFallback[code] ?? const <String>[]) {
      final st = rig.visemes[k];
      if (st != null && mouth.hasState(st)) return st;
    }
    return null;
  }

  /// Forme de bouche sans piste phonétique (code de visème).
  static String _viseme(double t, double? level, bool reduceMotion) {
    if (level != null) {
      // Grande bouche seulement sur les pics : une parole normale alterne
      // surtout bouche entrouverte et arrondie.
      if (level < 0.12) return 'X';
      if (level < 0.5) return 'E';
      if (level < 0.85) return 'O';
      return 'A';
    }
    if (reduceMotion) return (t / 0.3).floor().isEven ? 'A' : 'X';
    final seg = (t / 0.115).floor();
    final h = _hash(seg);
    if (h < 0.15) return 'M';
    return const ['E', 'A', 'O'][(_hash(seg + 104729) * 3).floor().clamp(0, 2)];
  }
}
