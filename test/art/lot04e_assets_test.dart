// Lot 04E (puzzle géométrique, jardin des suites, détective, memory sonore,
// ordres de la reine) : chaque image du manifeste existe, son dossier est déclaré
// dans pubspec.yaml, et les objets que les mécaniques attendent sont là.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final manifest = jsonDecode(File('assets/graphics/ASSETS_MANIFEST.json').readAsStringSync()) as Map<String, dynamic>;
  final images = (manifest['images'] as Map<String, dynamic>).cast<String, Map<String, dynamic>>();
  final lot = {
    for (final e in images.entries)
      if (e.value['lot'] == 'lot_04e') e.key: e.value,
  };
  final pubspec = File('pubspec.yaml').readAsStringSync();

  test('24 images, fichiers présents, dossiers déclarés', () {
    expect(lot, hasLength(24));
    for (final e in lot.entries) {
      expect(File(e.value['path'] as String).existsSync(), isTrue, reason: e.key);
      final dir = e.key.substring(0, e.key.lastIndexOf('/') + 1);
      expect(pubspec, contains('- assets/graphics/$dir'), reason: dir);
    }
  });

  test('objets attendus par les mécaniques', () {
    for (final id in [
      'games/puzzle_geo/puzzle_geo_forme_carre',
      'games/puzzle_geo/puzzle_geo_forme_rectangle',
      'games/puzzle_geo/puzzle_geo_forme_rond',
      'games/puzzle_geo/puzzle_geo_forme_triangle',
      'games/jardin_suites/jardin_suites_fleur_rose',
      'games/jardin_suites/jardin_suites_fleur_jaune',
      'games/jardin_suites/jardin_suites_fleur_bleue',
      'games/jardin_suites/jardin_suites_pot_vide',
      'games/detective/detective_loupe',
      'games/detective/detective_halo_trouve',
      'games/detective/detective_empreintes',
      'games/memory_sonore/memory_sonore_carte_dos_son',
      'games/memory_sonore/memory_sonore_carte_face_son',
      'games/memory_sonore/memory_sonore_ondes_son',
      'games/ordres_reine/ordres_reine_trone',
      'games/ordres_reine/ordres_reine_coussin_objet',
      'games/ordres_reine/ordres_reine_parchemin_royal',
    ]) {
      expect(lot, contains(id));
    }
  });

  test('fonds opaques, objets transparents', () {
    for (final e in lot.entries) {
      expect(e.value['alpha'], !e.key.endsWith('_fond'), reason: e.key);
    }
  });
}
