/// Registre central des ressources graphiques remplaçables.
///
/// Le registre lit `assets/graphics/ASSETS_MANIFEST.json` (produit par
/// `tools/graphics/check_assets.py --apply`) et le recoupe avec les fichiers
/// réellement embarqués. Il ne lève jamais d'erreur : si le manifeste manque
/// ou est illisible, il est vide et toute l'application garde son dessin
/// programmatique actuel (repli).
///
/// Voir docs/graphics/GRAPHICS_INTEGRATION_PLAN.md, § 2.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'rig/rig_def.dart';
import 'scene_def.dart';

/// Chemin du manifeste embarqué.
const String kGraphicsManifest = 'assets/graphics/ASSETS_MANIFEST.json';

/// Une image du registre.
@immutable
class GraphicAsset {
  const GraphicAsset({
    required this.id,
    required this.path,
    this.size = Size.zero,
    this.alpha = true,
    this.anchor = const Offset(0.5, 0.5),
    this.centerSlice,
    this.tint,
    this.canvasRect,
    this.hitCircle,
    this.hitRect,
  });

  /// Identifiant = chemin sous assets/graphics/ sans extension.
  final String id;
  final String path;

  /// Taille en pixels du fichier embarqué.
  final Size size;
  final bool alpha;

  /// Point d'ancrage normalisé (0..1). Bas-centre (0.5, 1) pour ce qui se
  /// pose au sol.
  final Offset anchor;

  /// Insets 9-slice, en pixels du fichier.
  final Rect? centerSlice;

  /// Teinte appliquée à l'exécution (`theme.primary`, `look.mane1`…).
  final String? tint;

  /// Position et taille de l'image rognée dans la toile de référence de sa
  /// pose ou de sa scène (pixels de la toile d'origine). Sert aux calques
  /// des personnages et aux plans des décors.
  final Rect? canvasRect;

  /// Zone tactile déclarée, normalisée : cercle (cx, cy, r) ou rectangle.
  final (double, double, double)? hitCircle;
  final Rect? hitRect;

  static GraphicAsset? fromJson(String id, Object? json) {
    if (json is! Map) return null;
    final path = json['path'];
    if (path is! String || path.isEmpty) return null;
    Size size = Size.zero;
    final s = _nums(json['size']);
    if (s != null && s.length == 2) size = Size(s[0], s[1]);
    Offset anchor = const Offset(0.5, 0.5);
    final a = _nums(json['anchor']);
    if (a != null && a.length == 2) anchor = Offset(a[0], a[1]);
    Rect? slice;
    final sl = _nums(json['slice']);
    if (sl != null && sl.length == 4 && size != Size.zero) {
      // [haut, droite, bas, gauche] en px → rectangle central.
      slice = Rect.fromLTRB(sl[3], sl[0], size.width - sl[1], size.height - sl[2]);
    }
    Rect? canvasRect;
    final cr = _nums(json['canvasRect']);
    if (cr != null && cr.length == 4) {
      canvasRect = Rect.fromLTWH(cr[0], cr[1], cr[2], cr[3]);
    } else {
      final cp = _nums(json['canvasPos']);
      if (cp != null && cp.length == 2 && size != Size.zero) {
        canvasRect = Rect.fromLTWH(cp[0], cp[1], size.width, size.height);
      }
    }
    (double, double, double)? hitCircle;
    Rect? hitRect;
    final hit = json['hit'];
    if (hit is Map) {
      final c = _nums(hit['circle']);
      if (c != null && c.length == 3) hitCircle = (c[0], c[1], c[2]);
      final r = _nums(hit['rect']);
      if (r != null && r.length == 4) hitRect = Rect.fromLTWH(r[0], r[1], r[2], r[3]);
    }
    return GraphicAsset(
      id: id,
      path: path,
      size: size,
      alpha: json['alpha'] != false,
      anchor: anchor,
      centerSlice: slice,
      tint: json['tint'] is String ? json['tint'] as String : null,
      canvasRect: canvasRect,
      hitCircle: hitCircle,
      hitRect: hitRect,
    );
  }
}

List<double>? _nums(Object? v) {
  if (v is! List) return null;
  final out = <double>[];
  for (final x in v) {
    if (x is! num) return null;
    out.add(x.toDouble());
  }
  return out;
}

/// Bilan affiché dans l'espace parents.
@immutable
class GraphicsReport {
  const GraphicsReport({required this.delivered, required this.expected, required this.fallbacks});
  final int delivered;
  final int expected;

  /// Identifiants demandés par l'application mais absents (repli utilisé).
  final Set<String> fallbacks;

  String get summary => 'Ressources graphiques : $delivered livrées / $expected attendues, ${fallbacks.length} replis';
}

/// Registre des ressources graphiques.
class AssetRegistry {
  AssetRegistry._({
    required Map<String, GraphicAsset> images,
    required Map<String, SceneDef> scenes,
    required Map<String, RigDef> rigs,
    required this.clips,
    required this.expected,
    AssetBundle? bundle,
  }) : _images = images, // ignore: prefer_initializing_formals
       _scenes = scenes, // ignore: prefer_initializing_formals
       _rigs = rigs, // ignore: prefer_initializing_formals
       _bundle = bundle; // ignore: prefer_initializing_formals

  final Map<String, GraphicAsset> _images;
  final Map<String, SceneDef> _scenes;
  final Map<String, RigDef> _rigs;
  final AssetBundle? _bundle;

  /// Clips d'animation communs (characters/clips_communs.json), par nom.
  final Map<String, RigClip> clips;

  /// Nombre de ressources attendues (inventaire), pour le bilan.
  final int expected;

  final Set<String> _misses = <String>{};
  final Map<String, Future<ui.Image?>> _decoded = <String, Future<ui.Image?>>{};

  /// Registre vide : toute l'application sur l'art programmatique.
  static final AssetRegistry empty = AssetRegistry._(
    images: const {},
    scenes: const {},
    rigs: const {},
    clips: const {},
    expected: 0,
  );

  /// Registre utilisé par les widgets de base. Remplacé dans main() et
  /// dans les tests ; vide par défaut.
  static final ValueNotifier<AssetRegistry> current = ValueNotifier<AssetRegistry>(empty);

  static AssetRegistry get instance => current.value;

  bool get isEmpty => _images.isEmpty;
  Iterable<String> get ids => _images.keys;
  Iterable<String> get sceneIds => _scenes.keys;
  Iterable<String> get rigIds => _rigs.keys;

  /// Construit un registre à partir de données déjà lues (tests, outils).
  /// [available] = fichiers réellement embarqués ; `null` = ne pas recouper.
  factory AssetRegistry.fromData({
    required Map<String, dynamic> manifest,
    Map<String, Object?> sceneJson = const {},
    Map<String, Object?> rigJson = const {},
    Object? clipsJson,
    Set<String>? available,
    AssetBundle? bundle,
  }) {
    final images = <String, GraphicAsset>{};
    final raw = manifest['images'];
    if (raw is Map) {
      raw.forEach((k, v) {
        if (k is! String) return;
        final a = GraphicAsset.fromJson(k, v);
        if (a == null) return;
        if (available != null && !available.contains(a.path)) return;
        images[k] = a;
      });
    }
    final scenes = <String, SceneDef>{};
    sceneJson.forEach((id, j) {
      final s = SceneDef.fromJson(id, j);
      if (s != null) scenes[id] = s;
    });
    final rigs = <String, RigDef>{};
    rigJson.forEach((id, j) {
      final r = RigDef.fromJson(j);
      if (r != null) rigs[r.id] = r;
    });
    final clips = <String, RigClip>{...builtinClips};
    if (clipsJson is Map) {
      final list = clipsJson['clips'];
      if (list is List) {
        for (final c in list) {
          final clip = RigClip.fromJson(c);
          if (clip != null) clips[clip.id] = clip;
        }
      }
    }
    final exp = manifest['attendues'];
    return AssetRegistry._(
      images: images,
      scenes: scenes,
      rigs: rigs,
      clips: clips,
      expected: exp is int ? exp : images.length,
      bundle: bundle,
    );
  }

  /// Charge le manifeste embarqué, ses scènes et ses rigs. Ne lève jamais.
  static Future<AssetRegistry> load(AssetBundle bundle) async {
    try {
      final text = await bundle.loadString(kGraphicsManifest, cache: false);
      final manifest = jsonDecode(text);
      if (manifest is! Map<String, dynamic>) return empty;
      Set<String>? available;
      try {
        final am = await AssetManifest.loadFromAssetBundle(bundle);
        available = am.listAssets().toSet();
      } catch (_) {
        available = null;
      }
      Future<Object?> readJson(String path) async {
        if (available != null && !available.contains(path)) return null;
        try {
          return jsonDecode(await bundle.loadString(path, cache: false));
        } catch (_) {
          return null;
        }
      }

      final sceneJson = <String, Object?>{};
      for (final id in (manifest['scenes'] as List? ?? const []).whereType<String>()) {
        sceneJson[id] = await readJson('assets/graphics/$id/scene.json');
      }
      final rigJson = <String, Object?>{};
      for (final id in (manifest['rigs'] as List? ?? const []).whereType<String>()) {
        rigJson[id] = await readJson('assets/graphics/$id.rig.json');
      }
      final clipsJson = await readJson('assets/graphics/characters/clips_communs.json');
      return AssetRegistry.fromData(
        manifest: manifest,
        sceneJson: sceneJson,
        rigJson: rigJson,
        clipsJson: clipsJson,
        available: available,
        bundle: bundle,
      );
    } catch (e) {
      debugPrint('Registre graphique vide : $e');
      return empty;
    }
  }

  /// Identifiant surchargé par un thème : même dossier sous `themes/<t>/`,
  /// dernier segment préfixé par `<t>_`.
  static String themedId(String id, String theme) {
    final cut = id.lastIndexOf('/');
    final dir = cut < 0 ? '' : '${id.substring(0, cut)}/';
    final name = cut < 0 ? id : id.substring(cut + 1);
    return 'themes/$theme/$dir${theme}_$name';
  }

  /// Résout une image : surcharge du thème, puis ressource neutre.
  GraphicAsset? find(String id, {String? theme}) {
    if (theme != null) {
      final t = _images[themedId(id, theme)];
      if (t != null) return t;
    }
    final a = _images[id];
    if (a == null) _misses.add(id);
    return a;
  }

  bool has(String id, {String? theme}) =>
      (theme != null && _images.containsKey(themedId(id, theme))) || _images.containsKey(id);

  /// Fournisseur d'image Flutter, réduit à [cacheWidth] pixels si donné.
  /// Une seule résolution par image (pas de variantes 2.0x/3.0x) : ExactAssetImage.
  ImageProvider? provider(String id, {String? theme, int? cacheWidth}) {
    final a = find(id, theme: theme);
    if (a == null) return null;
    return ResizeImage.resizeIfNeeded(cacheWidth, null, ExactAssetImage(a.path, bundle: _bundle));
  }

  SceneDef? scene(String id) {
    final s = _scenes[id];
    if (s == null) {
      _misses.add(id);
      return null;
    }
    // Un calque obligatoire manquant désactive toute la scène.
    for (final l in s.layers) {
      if (l.required && !has(l.img)) {
        _misses.add(l.img);
        return null;
      }
    }
    return s;
  }

  /// Rig complet (toutes les pièces obligatoires présentes), sinon null :
  /// un personnage n'est jamais mi-illustré, mi-programmatique.
  RigDef? rig(String id) {
    final r = _rigs[id];
    if (r == null) {
      _misses.add(id);
      return null;
    }
    final missing = r.missingRequired(has);
    if (missing.isNotEmpty) {
      _misses.addAll(missing);
      return null;
    }
    return r;
  }

  /// Image décodée (pour les peintres de rig), mise en cache.
  Future<ui.Image?> decode(String id) {
    final a = _images[id];
    if (a == null) return Future.value(null);
    return _decoded.putIfAbsent(id, () async {
      try {
        final data = await (_bundle ?? rootBundle).load(a.path);
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
        final frame = await codec.getNextFrame();
        return frame.image;
      } catch (e) {
        debugPrint('Image illisible ${a.path} : $e');
        return null;
      }
    });
  }

  /// Libère les images décodées (changement de monde, mémoire faible).
  void evictDecoded() => _decoded.clear();

  Future<void> precache(BuildContext context, Iterable<String> ids, {String? theme}) async {
    for (final id in ids) {
      final p = provider(id, theme: theme);
      if (p != null && context.mounted) await precacheImage(p, context, onError: (_, _) {});
    }
  }

  GraphicsReport get report =>
      GraphicsReport(delivered: _images.length, expected: expected, fallbacks: Set.unmodifiable(_misses));
}
