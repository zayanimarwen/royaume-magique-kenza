/// Scènes narratives décrites en données (`assets/story/scenes.json`,
/// format `royaume-scenes/1`).
///
/// Une scène est une suite de plans ; chaque plan a un décor, des
/// personnages placés (avec leur humeur) et des répliques. Rien ici ne
/// dépend d'un écran : le même script peut être joué dans le lecteur de
/// scènes, dans « Revoir l'histoire » ou dans un test.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'story.dart';

/// Personnages qui peuvent parler dans une scène.
const sceneSpeakers = {'kenza', 'zakaria', 'luna', 'narrateur'};

@immutable
class SceneLine {
  const SceneLine({required this.who, required this.text, this.mood, this.expressions = const {}});
  final String who;
  final String text;

  /// Humeur du personnage pendant la réplique (null : celle du plan).
  final String? mood;

  /// Expressions imposées à partir de cette réplique (`{"zakaria":
  /// "oeil_ouvert"}`), gardées jusqu'au prochain changement dans la scène.
  final Map<String, String> expressions;

  factory SceneLine.fromJson(Map<String, dynamic> j) => SceneLine(
    who: '${j['qui']}',
    text: '${j['texte']}',
    mood: j['humeur'] as String?,
    expressions: {
      for (final e in ((j['expressions'] as Map?) ?? const {}).entries)
        if (e.key is String && e.value is String) e.key as String: e.value as String,
    },
  );
}

@immutable
class SceneCast {
  const SceneCast({required this.who, required this.x, this.mood, this.state, this.enter});
  final String who;

  /// Position horizontale du pied du personnage, de 0 (gauche) à 1.
  final double x;
  final String? mood;

  /// Zakaria : `bulle` (endormi) ou `eveille`.
  final String? state;

  /// Entrée animée : `gauche`, `droite` ou null.
  final String? enter;

  factory SceneCast.fromJson(Map<String, dynamic> j) => SceneCast(
    who: '${j['qui']}',
    x: ((j['x'] as num?) ?? 0.5).toDouble().clamp(0.0, 1.0),
    mood: j['humeur'] as String?,
    state: j['etat'] as String?,
    enter: j['entree'] as String?,
  );
}

@immutable
class ScenePlan {
  const ScenePlan({required this.decor, required this.cast, required this.lines, this.effect});
  final String decor;
  final List<SceneCast> cast;
  final List<SceneLine> lines;

  /// Effet visuel du plan : `fragment`, `cle`, `cle_vole`, `bulles`.
  final String? effect;

  factory ScenePlan.fromJson(Map<String, dynamic> j) => ScenePlan(
    decor: '${j['decor'] ?? 'chateau'}',
    cast: [for (final c in (j['cast'] as List? ?? const [])) SceneCast.fromJson((c as Map).cast<String, dynamic>())],
    lines: [
      for (final l in (j['repliques'] as List? ?? const [])) SceneLine.fromJson((l as Map).cast<String, dynamic>()),
    ],
    effect: j['effet'] as String?,
  );
}

@immutable
class SceneScript {
  const SceneScript({required this.id, required this.title, required this.plans});
  final String id;
  final String title;
  final List<ScenePlan> plans;

  Iterable<SceneLine> get lines => plans.expand((p) => p.lines);

  factory SceneScript.fromJson(String id, Map<String, dynamic> j) => SceneScript(
    id: id,
    title: '${j['titre'] ?? id}',
    plans: [for (final p in (j['plans'] as List? ?? const [])) ScenePlan.fromJson((p as Map).cast<String, dynamic>())],
  );
}

/// Toutes les scènes, chargées une fois.
class SceneLibrary {
  SceneLibrary._(this._raw);

  final Map<String, dynamic> _raw;
  static SceneLibrary? _instance;

  static SceneLibrary? get instance => _instance;

  static Future<SceneLibrary> load({AssetBundle? bundle}) async {
    if (_instance != null) return _instance!;
    final txt = await (bundle ?? rootBundle).loadString('assets/story/scenes.json');
    return _instance = SceneLibrary.fromJsonString(txt);
  }

  @visibleForTesting
  factory SceneLibrary.fromJsonString(String txt) => SceneLibrary._(jsonDecode(txt) as Map<String, dynamic>);

  @visibleForTesting
  static void reset() => _instance = null;

  Map<String, dynamic> get _scenes => (_raw['scenes'] as Map).cast<String, dynamic>();
  Map<String, dynamic> get _worlds => ((_raw['mondes'] ?? const {}) as Map).cast<String, dynamic>();

  /// Identifiant de la scène d'arrivée d'un monde (S01…S08).
  String? arrivalOf(String world) => (_worlds[world] as Map?)?['scene'] as String?;

  /// Monde dont [sceneId] est la scène d'arrivée.
  String? worldOfArrival(String sceneId) {
    for (final e in _worlds.entries) {
      if ((e.value as Map)['scene'] == sceneId) return e.key;
    }
    return null;
  }

  /// Scènes jouables, dans l'ordre de l'histoire.
  List<String> get ids {
    final out = <String>[];
    for (final k in _scenes.keys) {
      if ((_scenes[k] as Map)['modele'] == true) continue;
      out.add(k);
    }
    for (final w in _worlds.values) {
      out.add('${(w as Map)['scene']}');
    }
    out.sort();
    return out;
  }

  /// Script de [id], variables remplacées. [world] : monde du décor pour
  /// les scènes `{id}` (fragment, clé).
  SceneScript? script(String id, {String? world}) {
    final arrivalWorld = worldOfArrival(id);
    final w = arrivalWorld ?? world;
    final sw = w == null ? null : storyWorlds.where((s) => s.id == w).firstOrNull;
    final vars = <String, String>{
      'id': ?w,
      if (sw != null) 'monde': sw.name,
      if (sw != null) 'gardien': _capitalize(sw.guardian),
      if (sw != null) 'objet': sw.magicObject,
    };
    if (arrivalWorld != null) {
      final wj = (_worlds[arrivalWorld] as Map).cast<String, dynamic>();
      for (final k in ['accueil', 'kenza', 'presentation', 'gardien_dit']) {
        vars[k] = _fill('${wj[k] ?? ''}', vars);
      }
    }
    final raw = arrivalWorld != null ? _scenes['S_MONDE'] : _scenes[id];
    if (raw == null) return null;
    final filled = _fillDeep(raw, vars);
    return SceneScript.fromJson(id, (filled as Map).cast<String, dynamic>());
  }

  static String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  static String _fill(String s, Map<String, String> vars) =>
      s.replaceAllMapped(RegExp(r'\{(\w+)\}'), (m) => vars[m.group(1)] ?? m.group(0)!);

  static Object? _fillDeep(Object? v, Map<String, String> vars) => switch (v) {
    String s => _fill(s, vars),
    List l => [for (final x in l) _fillDeep(x, vars)],
    Map m => {for (final e in m.entries) e.key: _fillDeep(e.value, vars)},
    _ => v,
  };
}
