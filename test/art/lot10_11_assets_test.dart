// Lots 10 (17 médailles de trophées) et 11 (5 formes en bois du puzzle) :
// une médaille par trophée existant, mêmes dimensions, dossiers déclarés ;
// pièces de bois pour toutes les formes du puzzle sauf le losange.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/core/rewards/rewards.dart';

void main() {
  final manifest = jsonDecode(File('assets/graphics/ASSETS_MANIFEST.json').readAsStringSync()) as Map<String, dynamic>;
  final images = (manifest['images'] as Map<String, dynamic>).cast<String, Map<String, dynamic>>();
  Map<String, Map<String, dynamic>> lot(String l) => {
    for (final e in images.entries)
      if (e.value['lot'] == l) e.key: e.value,
  };
  final pubspec = File('pubspec.yaml').readAsStringSync();

  test('une médaille 256² transparente par trophée', () {
    final l10 = lot('lot_10');
    expect(l10, hasLength(trophies.length));
    expect(pubspec, contains('- assets/graphics/trophees/'));
    for (final t in trophies) {
      final e = l10['trophees/trophee_${t.id}'];
      expect(e, isNotNull, reason: t.id);
      expect(File(e!['path'] as String).existsSync(), isTrue, reason: t.id);
      expect(e['size'], [256, 256]);
      expect(e['alpha'], isTrue);
    }
  });

  test('pièces de bois : étoile, cœur, hexagone, ovale, demi-disque', () {
    final l11 = lot('lot_11');
    expect(l11, hasLength(5));
    for (final n in ['etoile', 'coeur', 'hexagone', 'ovale', 'demi_disque']) {
      final e = l11['games/puzzle_geo/puzzle_geo_forme_$n'];
      expect(e, isNotNull, reason: n);
      expect(File(e!['path'] as String).existsSync(), isTrue, reason: n);
      expect(e['alpha'], isTrue);
    }
    // Proportions proches de la silhouette tracée par l'application.
    double ratio(String n) {
      final s = images['games/puzzle_geo/puzzle_geo_forme_$n']!['size'] as List;
      return (s[0] as num) / (s[1] as num);
    }

    expect(ratio('hexagone'), closeTo(2 / 1.7320508, 0.05));
    expect(ratio('ovale'), closeTo(1.5, 0.05));
    expect(ratio('demi_disque'), closeTo(2.0, 0.05));
  });
}
