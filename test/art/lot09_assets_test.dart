// Lot 09 (fête, retrouvailles, livre, gestes de Zakaria) : images présentes,
// dossiers déclarés, découpes complètes (20 confettis, 4 gerbes), et scènes
// qui s'en servent (S16 se termine sur les retrouvailles, S17 à la fête).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final manifest = jsonDecode(File('assets/graphics/ASSETS_MANIFEST.json').readAsStringSync()) as Map<String, dynamic>;
  final images = (manifest['images'] as Map<String, dynamic>).cast<String, Map<String, dynamic>>();
  final lot = {
    for (final e in images.entries)
      if (e.value['lot'] == 'lot_09') e.key: e.value,
  };
  final pubspec = File('pubspec.yaml').readAsStringSync();

  test('30 images : décor, 20 confettis, 4 gerbes, 2 illustrations, 2 gestes', () {
    expect(lot, hasLength(30));
    for (final e in lot.entries) {
      expect(File(e.value['path'] as String).existsSync(), isTrue, reason: e.key);
      final dir = e.key.substring(0, e.key.lastIndexOf('/') + 1);
      expect(pubspec, contains('- assets/graphics/$dir'), reason: dir);
    }
    expect(lot.keys.where((k) => k.startsWith('worlds/fete/confetti_')), hasLength(20));
    expect(lot.keys.where((k) => k.startsWith('worlds/fete/feu_')), hasLength(4));
    for (final id in [
      'worlds/fete/fete_scene_bg',
      'worlds/fete/fete_scene_near',
      'story/retrouvailles_illustration',
      'story/livre_aventure_couverture',
      'characters/zakaria/zakaria_tq_salut',
      'characters/zakaria/zakaria_tq_pouce',
    ]) {
      expect(lot, contains(id));
    }
  });

  test('illustrations et décor opaques, calques transparents', () {
    const opaque = {
      'worlds/fete/fete_scene_bg',
      'story/retrouvailles_illustration',
      'story/livre_aventure_couverture',
    };
    for (final e in lot.entries) {
      expect(e.value['alpha'], !opaque.contains(e.key), reason: e.key);
    }
  });

  test('scènes : retrouvailles à la fin de S16, fête dans S17', () {
    final scenes = (jsonDecode(File('assets/story/scenes.json').readAsStringSync()) as Map)['scenes'] as Map;
    final s16 = (scenes['S16'] as Map)['plans'] as List;
    expect((s16.last as Map)['decor'], 'retrouvailles');
    expect((s16.last as Map)['cast'], isEmpty);
    final s17 = ((scenes['S17'] as Map)['plans'] as List).first as Map;
    expect(s17['decor'], 'fete');
    expect(s17['effet'], 'fete');
  });
}
