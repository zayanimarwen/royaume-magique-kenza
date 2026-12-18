// Lot 04D (panier de pommes, marchand, escaliers, pont des calculs, nombres
// du château) : chaque image du manifeste existe, son dossier est déclaré
// dans pubspec.yaml, et les objets que les mécaniques attendent sont là.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final manifest = jsonDecode(File('assets/graphics/ASSETS_MANIFEST.json').readAsStringSync()) as Map<String, dynamic>;
  final images = (manifest['images'] as Map<String, dynamic>).cast<String, Map<String, dynamic>>();
  final lot = {
    for (final e in images.entries)
      if (e.value['lot'] == 'lot_04d') e.key: e.value,
  };
  final pubspec = File('pubspec.yaml').readAsStringSync();

  test('31 images, fichiers présents, dossiers déclarés', () {
    expect(lot, hasLength(31));
    for (final e in lot.entries) {
      expect(File(e.value['path'] as String).existsSync(), isTrue, reason: e.key);
      final dir = e.key.substring(0, e.key.lastIndexOf('/') + 1);
      expect(pubspec, contains('- assets/graphics/$dir'), reason: dir);
    }
  });

  test('objets attendus par les mécaniques', () {
    for (final id in [
      'games/panier_pommes/panier_pommes_pomme',
      'games/panier_pommes/panier_pommes_pomme_verte',
      'games/panier_pommes/panier_pommes_panier_arriere',
      'games/panier_pommes/panier_pommes_panier_avant',
      'games/marchand/marchand_piece_1',
      'games/marchand/marchand_piece_2',
      'games/marchand/marchand_piece_5',
      'games/marchand/marchand_etal_marchand',
      'games/marchand/marchand_etiquette_prix',
      'games/marchand/marchand_bourse',
      'games/escaliers/escaliers_marche',
      'games/escaliers/escaliers_etoile_sommet',
      'games/pont_calculs/pont_calculs_pont_gauche',
      'games/pont_calculs/pont_calculs_pont_droite',
      'games/pont_calculs/pont_calculs_planche',
      'games/pont_calculs/pont_calculs_eclaboussure',
      'games/nombres_chateau/nombres_chateau_tour_fenetres',
      'games/nombres_chateau/nombres_chateau_fenetre_allumee',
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
