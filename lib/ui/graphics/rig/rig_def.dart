/// Définition d'un personnage en calques (fichier `*.rig.json`) et des clips
/// d'animation communs. Voir GRAPHICS_INTEGRATION_PLAN.md, § 5.2 et § 5.7.
library;

import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

Offset? _off(Object? v) {
  if (v is List && v.length == 2 && v[0] is num && v[1] is num) {
    return Offset((v[0] as num).toDouble(), (v[1] as num).toDouble());
  }
  return null;
}

/// Une pièce du personnage.
@immutable
class RigPiece {
  const RigPiece({
    required this.id,
    this.img,
    this.slot,
    this.parent,
    this.pivot,
    this.z = 0,
    this.tint,
    this.attach,
    this.hidden = false,
  });

  final String id;

  /// Image fixe (identifiant du registre)…
  final String? img;

  /// … ou emplacement dont l'image change (yeux, bouche, bras…).
  final String? slot;

  /// La pièce suit les transformations de son parent.
  final String? parent;

  /// Pivot normalisé (0..1) sur la toile de la pose.
  final Offset? pivot;
  final double z;

  /// Clé de teinte (`look.dress`…).
  final String? tint;

  /// Point d'attache nommé où se pose un objet dessiné sur sa propre toile.
  final String? attach;

  /// Pièce cachée par défaut (pose illustrée : bras levé, mains jointes…) :
  /// elle n'apparaît que si un clip lui donne une `apparition` > 0.
  final bool hidden;

  static RigPiece? fromJson(Object? j) {
    if (j is! Map) return null;
    final id = j['id'];
    if (id is! String) return null;
    final img = j['img'] is String ? j['img'] as String : null;
    final slot = j['emplacement'] is String ? j['emplacement'] as String : null;
    if (img == null && slot == null) return null;
    return RigPiece(
      id: id,
      img: img,
      slot: slot,
      parent: j['parent'] is String ? j['parent'] as String : null,
      pivot: _off(j['pivot']),
      z: (j['z'] as num?)?.toDouble() ?? 0,
      tint: j['teinte'] is String ? j['teinte'] as String : null,
      attach: j['attache'] is String ? j['attache'] as String : null,
      hidden: j['cache'] == true,
    );
  }
}

/// Emplacement : plusieurs images possibles pour une même pièce.
@immutable
class RigSlot {
  const RigSlot({required this.id, required this.images, this.defaultState, this.link, this.tint, this.grip});
  final String id;
  final Map<String, String> images;
  final String? defaultState;

  /// Valeur du profil qui choisit l'état (`look.hairStyle`…).
  final String? link;
  final String? tint;

  /// Point de l'objet (normalisé sur son image) posé sur l'attache.
  final Offset? grip;

  /// Image d'un état. Une image vide (`""`) = rien à dessiner : l'état est
  /// déjà peint sur la pièce parente (yeux ouverts sur la tête, par exemple).
  String? imageFor(String? state) {
    final img = images[state] ?? images[defaultState] ?? (images.isEmpty ? null : images.values.first);
    return img == null || img.isEmpty ? null : img;
  }

  /// L'état existe (y compris « rien à dessiner »).
  bool hasState(String state) => images.containsKey(state);

  static RigSlot? fromJson(String id, Object? j) {
    if (j is! Map) return null;
    final imgs = <String, String>{};
    final raw = j['images'];
    if (raw is Map) {
      raw.forEach((k, v) {
        if (k is String && v is String && !v.contains('…')) imgs[k] = v;
      });
    }
    return RigSlot(
      id: id,
      images: imgs,
      defaultState: j['defaut'] is String ? j['defaut'] as String : null,
      link: j['lien'] is String ? j['lien'] as String : null,
      tint: j['teinte'] is String ? j['teinte'] as String : null,
      grip: _off(j['prise']),
    );
  }
}

/// Point d'attache (sommet de la tête, main…).
@immutable
class RigAttach {
  const RigAttach({required this.parent, required this.pos, this.byState = const {}});
  final String parent;
  final Offset pos;

  /// Position selon l'état de l'emplacement du parent (main levée…).
  final Map<String, Offset> byState;
}

/// Définition complète d'une pose de personnage.
@immutable
class RigDef {
  const RigDef({
    required this.id,
    required this.character,
    required this.canvas,
    required this.ground,
    required this.pieces,
    this.slots = const {},
    this.attaches = const {},
    this.expressions = const {},
    this.visemes = const {},
    this.required = const [],
    this.flippable = true,
    this.clipOverrides = const {},
    this.rotationLimits = const {},
    this.frame,
  });

  final String id;
  final String character;
  final Size canvas;

  /// Point au sol normalisé (sous les pieds / sabots).
  final Offset ground;

  /// Pièces triées par z croissant.
  final List<RigPiece> pieces;
  final Map<String, RigSlot> slots;
  final Map<String, RigAttach> attaches;

  /// Expression → état de chaque emplacement.
  final Map<String, Map<String, String>> expressions;

  /// Forme de bouche générique (ferme, m, e, a, o) → état de l'emplacement.
  final Map<String, String> visemes;
  final List<String> required;
  final bool flippable;

  /// Clip commun → clip propre à ce personnage.
  final Map<String, String> clipOverrides;

  /// Rotation maximale (degrés) par pièce : une pièce découpée dans une
  /// illustration à plat ne tourne que de quelques degrés sans montrer de
  /// raccord.
  final Map<String, double> rotationLimits;

  /// Partie utile de la toile (normalisée) cadrée dans le widget ; toute la
  /// toile si absent.
  final Rect? frame;

  RigPiece? piece(String id) {
    for (final p in pieces) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Image par défaut d'une pièce (pour la vérification de complétude).
  String? defaultImage(RigPiece p) => p.img ?? slots[p.slot]?.imageFor(null);

  /// Identifiants des ressources obligatoires absentes.
  List<String> missingRequired(bool Function(String id) has) {
    final out = <String>[];
    for (final name in required) {
      final p = piece(name);
      if (p == null) {
        out.add('$id:$name');
        continue;
      }
      if (p.img == null && _emptyByDefault(p.slot)) continue;
      final img = defaultImage(p);
      if (img == null || !has(img)) out.add(img ?? '$id:$name');
    }
    return out;
  }

  bool _emptyByDefault(String? slot) {
    final s = slots[slot];
    if (s == null) return false;
    final d = s.images[s.defaultState];
    return d != null && d.isEmpty;
  }

  /// Toutes les images que ce rig peut afficher.
  Set<String> get allImages => {
    for (final p in pieces)
      if (p.img != null) p.img!,
    for (final s in slots.values) ...s.images.values.where((i) => i.isNotEmpty),
  };

  static RigDef? fromJson(Object? j) {
    if (j is! Map) return null;
    final id = j['id'];
    final canvas = _off(j['canvas']);
    if (id is! String || canvas == null) return null;
    final pieces = <RigPiece>[for (final p in (j['pieces'] as List? ?? const [])) ?RigPiece.fromJson(p)]
      ..sort((a, b) => a.z.compareTo(b.z));
    if (pieces.isEmpty) return null;
    final slots = <String, RigSlot>{};
    final rawSlots = j['emplacements'];
    if (rawSlots is Map) {
      rawSlots.forEach((k, v) {
        final s = k is String ? RigSlot.fromJson(k, v) : null;
        if (s != null) slots[k as String] = s;
      });
    }
    final attaches = <String, RigAttach>{};
    final rawAtt = j['attaches'];
    if (rawAtt is Map) {
      rawAtt.forEach((k, v) {
        if (k is! String || v is! Map || v['parent'] is! String) return;
        final pos = _off(v['pos']);
        if (pos == null) return;
        final by = <String, Offset>{};
        final sel = v['selon'];
        if (sel is Map) {
          sel.forEach((s, p) {
            final o = _off(p);
            if (s is String && o != null) by[s] = o;
          });
        }
        attaches[k] = RigAttach(parent: v['parent'] as String, pos: pos, byState: by);
      });
    }
    final expressions = <String, Map<String, String>>{};
    final rawExp = j['expressions'];
    if (rawExp is Map) {
      rawExp.forEach((k, v) {
        if (k is String && v is Map) {
          expressions[k] = {
            for (final e in v.entries)
              if (e.key is String && e.value is String) e.key as String: e.value as String,
          };
        }
      });
    }
    final visemes = <String, String>{};
    final rawVis = j['visemes'];
    if (rawVis is Map) {
      rawVis.forEach((k, v) {
        if (k is String && v is String) visemes[k] = v;
      });
    }
    final overrides = <String, String>{};
    final clips = j['clips'];
    if (clips is Map && clips['remplace'] is Map) {
      (clips['remplace'] as Map).forEach((k, v) {
        if (k is String && v is String) overrides[k] = v;
      });
    }
    return RigDef(
      id: id,
      character: j['personnage'] is String ? j['personnage'] as String : id,
      canvas: Size(canvas.dx, canvas.dy),
      ground: _off(j['sol']) ?? const Offset(0.5, 0.9),
      pieces: pieces,
      slots: slots,
      attaches: attaches,
      expressions: expressions,
      visemes: visemes,
      required: [
        for (final r in (j['obligatoires'] as List? ?? const []))
          if (r is String) r,
      ],
      flippable: j['retournable'] != false,
      clipOverrides: overrides,
      frame: switch (j['cadre']) {
        [final num l, final num t, final num r, final num b] => Rect.fromLTRB(
          l.toDouble(),
          t.toDouble(),
          r.toDouble(),
          b.toDouble(),
        ),
        _ => null,
      },
      rotationLimits: {
        for (final e in ((j['limites_rotation'] as Map?) ?? const {}).entries)
          if (e.key is String && e.value is num) e.key as String: (e.value as num).toDouble(),
      },
    );
  }
}

/// Propriétés animables d'une pièce.
/// `show` (« apparition ») s'additionne : il rend visible une pièce cachée.
enum RigProp { rotation, dx, dy, scaleX, scaleY, opacity, show }

RigProp? _prop(Object? s) => switch (s) {
  'rotation' => RigProp.rotation,
  'dx' => RigProp.dx,
  'dy' => RigProp.dy,
  'scaleX' => RigProp.scaleX,
  'scaleY' => RigProp.scaleY,
  'opacite' || 'opacity' => RigProp.opacity,
  'apparition' || 'show' => RigProp.show,
  _ => null,
};

Curve _curve(Object? s) => switch (s) {
  'lineaire' || 'linear' => Curves.linear,
  'entree' || 'easeIn' => Curves.easeIn,
  'sortie' || 'easeOut' => Curves.easeOut,
  'rebond' || 'bounce' => Curves.easeOutBack,
  _ => Curves.easeInOut,
};

/// Une piste : une propriété d'une pièce, par images clés.
///
/// Unités : rotation en degrés ; dx et dy en fraction de la hauteur de la
/// toile (0,01 = 1 % de la hauteur) ; échelles en facteur ; opacité 0..1.
/// Temps des clés normalisés 0..1 sur la durée du clip.
@immutable
class RigTrack {
  const RigTrack(this.piece, this.prop, this.keys, {this.curve = Curves.easeInOut});
  final String piece;
  final RigProp prop;
  final List<(double, double)> keys;
  final Curve curve;

  double valueAt(double u) {
    if (keys.isEmpty) return 0;
    if (u <= keys.first.$1) return keys.first.$2;
    for (var i = 1; i < keys.length; i++) {
      final (t1, v1) = keys[i];
      if (u <= t1) {
        final (t0, v0) = keys[i - 1];
        final f = t1 == t0 ? 1.0 : curve.transform(((u - t0) / (t1 - t0)).clamp(0.0, 1.0));
        return v0 + (v1 - v0) * f;
      }
    }
    return keys.last.$2;
  }
}

/// Clip d'animation commun à tous les personnages. Une piste dont la pièce
/// n'existe pas dans un rig est ignorée (Luna n'a pas de bras, Kenza n'a pas
/// de queue).
@immutable
class RigClip {
  const RigClip({
    required this.id,
    required this.duration,
    required this.tracks,
    this.loop = true,
    this.slots = const {},
    this.sequences = const {},
  });
  final String id;
  final double duration;
  final bool loop;
  final List<RigTrack> tracks;

  /// États d'emplacement imposés pendant le clip.
  final Map<String, String> slots;

  /// Emplacements animés image par image (cycle de marche) : cadence en
  /// images par seconde et états successifs, sans fondu entre deux images.
  final Map<String, (double, List<String>)> sequences;

  /// État d'une séquence à l'instant [t] (secondes), en boucle.
  static String sequenceAt((double, List<String>) seq, double t) {
    final (fps, states) = seq;
    final i = (t * fps).floor() % states.length;
    return states[i < 0 ? i + states.length : i];
  }

  static RigClip? fromJson(Object? j) {
    if (j is! Map || j['id'] is! String) return null;
    final dur = (j['duree'] as num?)?.toDouble() ?? 1.0;
    final tracks = <RigTrack>[];
    for (final t in (j['pistes'] as List? ?? const [])) {
      if (t is! Map || t['piece'] is! String) continue;
      final prop = _prop(t['prop']);
      if (prop == null) continue;
      final keys = <(double, double)>[
        for (final k in (t['cles'] as List? ?? const []))
          if (k is List && k.length == 2 && k[0] is num && k[1] is num)
            ((k[0] as num).toDouble(), (k[1] as num).toDouble()),
      ]..sort((a, b) => a.$1.compareTo(b.$1));
      if (keys.isNotEmpty) {
        tracks.add(RigTrack(t['piece'] as String, prop, keys, curve: _curve(t['courbe'])));
      }
    }
    final slots = <String, String>{};
    final s = j['emplacements'];
    if (s is Map) {
      s.forEach((k, v) {
        if (k is String && v is String) slots[k] = v;
      });
    }
    final sequences = <String, (double, List<String>)>{};
    final q = j['sequences'];
    if (q is Map) {
      q.forEach((k, v) {
        if (k is! String || v is! Map || v['ips'] is! num || v['etats'] is! List) return;
        final states = [
          for (final e in v['etats'] as List)
            if (e is String) e,
        ];
        final fps = (v['ips'] as num).toDouble();
        if (states.isNotEmpty && fps > 0) sequences[k] = (fps, states);
      });
    }
    return RigClip(
      id: j['id'] as String,
      duration: dur <= 0 ? 1 : dur,
      loop: j['boucle'] != false,
      tracks: tracks,
      slots: slots,
      sequences: sequences,
    );
  }
}

final List<RigTrack> _builtinCelebration = [
  // Petit saut : assez bas pour rester dans le cadre des petites vignettes.
  _tr('racine', RigProp.dy, [(0, 0), (0.45, -0.06), (0.9, 0), (1, 0)]),
  _tr('racine', RigProp.scaleY, [(0, 0.95), (0.15, 1.04), (0.85, 1.0), (0.95, 0.95), (1, 0.95)]),
  _tr('queue', RigProp.rotation, [(0, -12), (0.5, 12), (1, -12)]),
  // Applaudissements : coudes pliés, mains ramenées devant la poitrine ;
  // les avant-bras s'ouvrent et se referment (deux claps par saut).
  _tr('bras_g', RigProp.rotation, [(0, -38), (0.25, 0), (0.5, -38), (0.75, 0), (1, -38)]),
  _tr('bras_d', RigProp.rotation, [(0, 5), (0.25, -28), (0.5, 5), (0.75, -28), (1, 5)]),
  _tr('avant_bras_g', RigProp.rotation, [(0, -142), (0.25, -132), (0.5, -142), (0.75, -132), (1, -142)]),
  _tr('avant_bras_d', RigProp.rotation, [(0, 158), (0.25, 148), (0.5, 158), (0.75, 148), (1, 158)]),
];

RigClip _clip(String id, double d, List<RigTrack> t) => RigClip(id: id, duration: d, tracks: t);
RigTrack _tr(String p, RigProp prop, List<(double, double)> k) => RigTrack(p, prop, k);

/// Bascules franches : chaque (instant, valeur) tient jusqu'au suivant, et
/// la valeur change en 0,001 (aucun fondu visible entre deux images).
List<(double, double)> _steps(List<(double, double)> k) => [
  for (var i = 0; i < k.length; i++) ...[
    if (i > 0) (k[i].$1 + 0.001, k[i].$2) else k[i],
    (i + 1 < k.length ? k[i + 1].$1 : 1.0, k[i].$2),
  ],
];

/// Clips de départ, repris des réglages de `luna.dart`. Un fichier
/// `characters/clips_communs.json` peut remplacer n'importe lequel.
final Map<String, RigClip> builtinClips = {
  'respiration': _clip('respiration', 3.2, [
    _tr('corps', RigProp.scaleY, [(0, 1), (0.5, 1.012), (1, 1)]),
    _tr('tete', RigProp.dy, [(0, 0), (0.5, -0.004), (1, 0)]),
  ]),
  'respiration_sommeil': _clip('respiration_sommeil', 4.2, [
    _tr('corps', RigProp.scaleY, [(0, 1), (0.5, 1.018), (1, 1)]),
  ]),
  // Zakaria couché (lot 03B) : gonflement très léger, la tête reste posée.
  'respiration_sommeil_dort': _clip('respiration_sommeil_dort', 4.6, [
    _tr('corps', RigProp.scaleY, [(0, 1), (0.45, 1.008), (1, 1)]),
  ]),
  'parole': _clip('parole', 1.4, [
    _tr('tete', RigProp.rotation, [(0, 0), (0.25, 1.5), (0.75, -1.5), (1, 0)]),
  ]),
  'ecoute': _clip('ecoute', 2.6, [
    _tr('tete', RigProp.rotation, [(0, 7), (0.5, 8.4), (1, 7)]),
  ]),
  'reflexion': _clip('reflexion', 3.0, [
    _tr('tete', RigProp.rotation, [(0, -4), (0.5, -5), (1, -4)]),
  ]),
  'joie': _clip('joie', 1.0, [
    _tr('racine', RigProp.dy, [(0, 0), (0.3, -0.03), (0.6, 0), (1, 0)]),
  ]),
  'celebration': _clip('celebration', 0.9, _builtinCelebration),
  // Kenza (lot 08) : mêmes applaudissements, mais la baguette, tenue dans
  // la main, se retrouverait tête en bas : elle est posée le temps du clap.
  'celebration_kenza': RigClip(
    id: 'celebration_kenza',
    duration: 0.9,
    tracks: [
      ..._builtinCelebration,
      _tr('baguette', RigProp.opacity, [(0, 0), (1, 0)]),
    ],
  ),
  'encouragement': _clip('encouragement', 1.1, [
    _tr('tete', RigProp.rotation, [(0, 0), (0.5, 3), (1, 0)]),
  ]),
  'danse': _clip('danse', 1.0, [
    _tr('racine', RigProp.rotation, [(0, -6), (0.5, 6), (1, -6)]),
    _tr('racine', RigProp.dy, [(0, 0), (0.25, -0.03), (0.5, 0), (0.75, -0.03), (1, 0)]),
    _tr('queue', RigProp.rotation, [(0, 12), (0.5, -12), (1, 12)]),
    // Bras écartés qui se balancent en rythme, coudes souples.
    _tr('bras_g', RigProp.rotation, [(0, 18), (0.5, 28), (1, 18)]),
    _tr('bras_d', RigProp.rotation, [(0, -28), (0.5, -18), (1, -28)]),
    _tr('avant_bras_g', RigProp.rotation, [(0, -20), (0.5, -35), (1, -20)]),
    _tr('avant_bras_d', RigProp.rotation, [(0, 35), (0.5, 20), (1, 35)]),
  ]),
  // Salut : le bras articulé monte (épaule -94°, coude -42°) jusqu'à
  // recouvrir la pose illustrée « bras levé », qui le remplace alors sans
  // fondu ; tous deux s'agitent ensemble de 4° à l'épaule.
  'salut': _clip('salut', 1.2, [
    _tr('bras_d', RigProp.rotation, [(0, -94), (0.25, -90), (0.5, -94), (0.75, -90), (1, -94)]),
    _tr('avant_bras_d', RigProp.rotation, [(0, -42), (1, -42)]),
    _tr('bras_d', RigProp.opacity, [(0, 0), (1, 0)]),
    _tr('avant_bras_d', RigProp.opacity, [(0, 0), (1, 0)]),
    _tr('bras_leve', RigProp.show, [(0, 1), (1, 1)]),
    _tr('bras_leve_manche', RigProp.show, [(0, 1), (1, 1)]),
    _tr('bras_leve', RigProp.rotation, [(0, 0), (0.25, 4), (0.5, 0), (0.75, 4), (1, 0)]),
    _tr('tete', RigProp.rotation, [(0, 1.5), (0.5, 2.2), (1, 1.5)]),
  ]),
  // Zakaria (rig `zakaria_tq`, bras écartés en A) : ses clips remplacent
  // salut, célébration, danse et encouragement (champ `clips.remplace` du
  // rig). Salut (lot 09) : pendant la transition, le bras gauche de l'image
  // monte (épaule +70°, coude +93°) vers la retouche « salut », qui le
  // remplace ensuite sans fondu avec sa manche et son pan de cape.
  'salut_zakaria': _clip('salut_zakaria', 1.2, [
    _tr('bras_g', RigProp.rotation, [(0, 70), (1, 70)]),
    _tr('avant_bras_g', RigProp.rotation, [(0, 93), (1, 93)]),
    _tr('bras_g', RigProp.opacity, [(0, 0), (1, 0)]),
    _tr('avant_bras_g', RigProp.opacity, [(0, 0), (1, 0)]),
    _tr('manche_g', RigProp.opacity, [(0, 0), (1, 0)]),
    _tr('salut', RigProp.show, [(0, 1), (1, 1)]),
    _tr('racine', RigProp.dy, [(0, 0), (0.25, -0.006), (0.5, 0), (0.75, -0.006), (1, 0)]),
    _tr('tete', RigProp.rotation, [(0, 1.5), (0.5, 2.2), (1, 1.5)]),
  ]),
  // Encouragement (lot 09) : pouce levé devant la poitrine. L'avant-bras
  // articulé se replie vers la poitrine pendant la transition, puis la
  // retouche « pouce » le remplace sans fondu ; petit hochement de tête.
  'encouragement_zakaria': _clip('encouragement_zakaria', 1.1, [
    _tr('bras_g', RigProp.rotation, [(0, 5), (1, 5)]),
    _tr('avant_bras_g', RigProp.rotation, [(0, -140), (1, -140)]),
    _tr('bras_g', RigProp.opacity, [(0, 0), (1, 0)]),
    _tr('avant_bras_g', RigProp.opacity, [(0, 0), (1, 0)]),
    _tr('manche_g', RigProp.opacity, [(0, 0), (1, 0)]),
    _tr('pouce', RigProp.show, [(0, 1), (1, 1)]),
    _tr('tete', RigProp.rotation, [(0, 0), (0.5, 2.5), (1, 0)]),
  ]),
  // Célébration : petit saut et applaudissements. Pendant la transition, les
  // bras articulés se plient vers la poitrine ; l'illustration « mains
  // jointes » (lot 03C) les remplace ensuite sans fondu, manches courtes
  // comprises. Les mains « frappent » deux fois par saut : poussée vers le bas
  // depuis la ligne des coudes (pas d'illustration « mains écartées »).
  'celebration_zakaria': _clip('celebration_zakaria', 0.9, [
    _tr('racine', RigProp.dy, [(0, 0), (0.45, -0.035), (0.9, 0), (1, 0)]),
    _tr('racine', RigProp.scaleY, [(0, 0.98), (0.15, 1.02), (0.85, 1.0), (0.95, 0.98), (1, 0.98)]),
    _tr('bras_g', RigProp.rotation, [(0, 5), (1, 5)]),
    _tr('avant_bras_g', RigProp.rotation, [(0, -140), (1, -140)]),
    _tr('bras_d', RigProp.rotation, [(0, -5), (1, -5)]),
    _tr('avant_bras_d', RigProp.rotation, [(0, 140), (1, 140)]),
    _tr('bras_g', RigProp.opacity, [(0, 0), (1, 0)]),
    _tr('avant_bras_g', RigProp.opacity, [(0, 0), (1, 0)]),
    _tr('bras_d', RigProp.opacity, [(0, 0), (1, 0)]),
    _tr('avant_bras_d', RigProp.opacity, [(0, 0), (1, 0)]),
    _tr('manche_g', RigProp.opacity, [(0, 0), (1, 0)]),
    _tr('manche_d', RigProp.opacity, [(0, 0), (1, 0)]),
    // Deux claps par cycle : écartées → mi-hauteur → jointes → mi-hauteur →
    // écartées (lot 03E), deux fois. Bascule franche (écart de 0,001) :
    // jamais deux paires de mains à l'écran.
    _tr('mains_ecartees', RigProp.show, _steps([(0, 1), (0.1, 0), (0.37, 1), (0.6, 0), (0.87, 1)])),
    _tr(
      'mains_mi_hauteur',
      RigProp.show,
      _steps([(0, 0), (0.1, 1), (0.17, 0), (0.3, 1), (0.37, 0), (0.6, 1), (0.67, 0), (0.8, 1), (0.87, 0)]),
    ),
    _tr('mains_jointes', RigProp.show, _steps([(0, 0), (0.17, 1), (0.3, 0), (0.67, 1), (0.8, 0)])),
    _tr('mains_jointes', RigProp.scaleY, [(0, 1), (0.1, 0.97), (0.2, 1), (0.6, 0.97), (0.7, 1), (1, 1)]),
    _tr('tete', RigProp.rotation, [(0, 0), (0.5, 1.5), (1, 0)]),
  ]),
  'danse_zakaria': _clip('danse_zakaria', 1.0, [
    _tr('racine', RigProp.rotation, [(0, -4), (0.5, 4), (1, -4)]),
    _tr('racine', RigProp.dy, [(0, 0), (0.25, -0.025), (0.5, 0), (0.75, -0.025), (1, 0)]),
    _tr('bras_g', RigProp.rotation, [(0, 2), (0.5, 12), (1, 2)]),
    _tr('bras_d', RigProp.rotation, [(0, -12), (0.5, -2), (1, -12)]),
    _tr('avant_bras_g', RigProp.rotation, [(0, -4), (0.5, -16), (1, -4)]),
    _tr('avant_bras_d', RigProp.rotation, [(0, 16), (0.5, 4), (1, 16)]),
  ]),
  // Gardiens des mondes (lot 07) : la retouche « salut » entière remplace
  // la pose sans fondu (jamais deux bras visibles) ; petit rebond du corps.
  // Lot 07B D : la main alterne deux phases (emplacement « salut »), image
  // par image, ce qui fait un vrai geste de la main.
  'salut_gardien': RigClip(
    id: 'salut_gardien',
    duration: 1.0,
    sequences: const {
      'salut': (3.0, ['1', '2']),
    },
    tracks: [
      _tr('corps', RigProp.opacity, [(0, 0), (1, 0)]),
      _tr('corps_salut', RigProp.show, [(0, 1), (1, 1)]),
      _tr('racine', RigProp.dy, [(0, 0), (0.5, -0.012), (1, 0)]),
    ],
  ),
  // Joué en continu, sous toutes les humeurs : queue, crinière et bras
  // bougent doucement pour que le personnage ne soit jamais figé.
  'secondaire': _clip('secondaire', 3.6, [
    _tr('queue', RigProp.rotation, [(0, -4), (0.5, 4), (1, -4)]),
    // Crinière : balancement franc ; le calque « dos » (cou lisse sous le
    // corps) comble le vide qu'elle laisse en bougeant.
    _tr('criniere', RigProp.rotation, [(0, 1.5), (0.5, -1.5), (1, 1.5)]),
    _tr('bras_g', RigProp.rotation, [(0, 1.5), (0.5, -1), (1, 1.5)]),
    _tr('bras_d', RigProp.rotation, [(0, -1.5), (0.5, 1), (1, -1.5)]),
    _tr('avant_bras_g', RigProp.rotation, [(0, -1), (0.5, -2.5), (1, -1)]),
    _tr('avant_bras_d', RigProp.rotation, [(0, 1), (0.5, 2.5), (1, 1)]),
  ]),
  // Marche (lot 13) : jambes illustrées en 6 phases à 8 images/s, sans
  // fondu ; le corps et le jupon passent à leur version coupée sous
  // l'ourlet (Kenza) ou à la cape refaite avec le devant de tunique par-dessus
  // les cuisses (Zakaria). Le corps descend sur les appuis (phases 1 et 4) et
  // remonte au passage ; les bras se balancent à l'opposé des jambes.
  'marche': RigClip(
    id: 'marche',
    duration: 0.75,
    slots: const {'corps': 'marche', 'robe': 'marche', 'chaussures': 'marche', 'tunique': 'marche'},
    sequences: const {
      'jambes': (8.0, ['1', '2', '3', '4', '5', '6']),
    },
    tracks: [
      _tr('racine', RigProp.dy, [(0, 0.002), (0.25, -0.004), (0.5, 0.002), (0.75, -0.004), (1, 0.002)]),
      _tr('bras_g', RigProp.rotation, [(0, -4), (0.5, 4), (1, -4)]),
      _tr('bras_d', RigProp.rotation, [(0, -4), (0.5, 4), (1, -4)]),
      _tr('tete', RigProp.rotation, [(0, -0.8), (0.5, 0.8), (1, -0.8)]),
    ],
  ),
  'repos': _clip('repos', 6.0, [
    _tr('oreille_g', RigProp.rotation, [(0, 0), (0.9, 0), (0.95, -6), (1, 0)]),
  ]),
};
