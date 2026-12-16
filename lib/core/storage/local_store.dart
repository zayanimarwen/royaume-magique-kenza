/// Stockage local (aucun serveur) : documents JSON dans SharedPreferences
/// (fichier XML privé sur Android, localStorage sur le web).
library;

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LocalStore {
  final SharedPreferences _prefs;
  LocalStore(this._prefs);

  static const prefix = 'rk.';

  /// Documents sauvegardés et restaurables.
  static const documents = ['settings', 'profile', 'rewards', 'learner', 'overrides', 'reports', 'quest'];

  static Future<LocalStore> open() async => LocalStore(await SharedPreferences.getInstance());

  Map<String, dynamic>? readDoc(String name) {
    final raw = _prefs.getString('$prefix$name');
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> writeDoc(String name, Map<String, dynamic> doc) =>
      _prefs.setString('$prefix$name', jsonEncode(doc));

  Future<void> deleteDoc(String name) => _prefs.remove('$prefix$name');

  // Audio personnalisé (remplacement par le parent), stocké en base64.
  String? customAudio(String itemId) => _prefs.getString('${prefix}audio.$itemId');
  Future<void> setCustomAudio(String itemId, String base64) => _prefs.setString('${prefix}audio.$itemId', base64);
  Future<void> removeCustomAudio(String itemId) => _prefs.remove('${prefix}audio.$itemId');
  Iterable<String> customAudioIds() =>
      _prefs.getKeys().where((k) => k.startsWith('${prefix}audio.')).map((k) => k.substring('${prefix}audio.'.length));

  /// Export complet (sauvegarde) au format JSON.
  Map<String, dynamic> exportAll({bool includeAudio = true}) => {
        'app': 'royaume_kenza',
        'format': 1,
        'exportedAt': DateTime.now().toIso8601String(),
        for (final d in documents)
          if (readDoc(d) != null) d: readDoc(d),
        if (includeAudio) 'customAudio': {for (final id in customAudioIds()) id: customAudio(id)},
      };

  /// Restauration : remplace les documents présents dans la sauvegarde.
  Future<void> importAll(Map<String, dynamic> data) async {
    if (data['app'] != 'royaume_kenza') {
      throw const FormatException('Ce fichier n’est pas une sauvegarde du Royaume de Kenza.');
    }
    for (final d in documents) {
      final v = data[d];
      if (v is Map<String, dynamic>) await writeDoc(d, v);
    }
    final audio = data['customAudio'];
    if (audio is Map) {
      for (final e in audio.entries) {
        if (e.value is String) await setCustomAudio(e.key as String, e.value as String);
      }
    }
  }

  /// Suppression de toutes les données (espace parents).
  Future<void> wipe() async {
    for (final k in _prefs.getKeys().where((k) => k.startsWith(prefix)).toList()) {
      await _prefs.remove(k);
    }
  }
}
