// Lots 12 (jardin de Kenza) et 13 (marche de Kenza et Zakaria) : ressources
// déclarées, éléments du jardin tous illustrés, cycle de marche image par
// image sans fondu, corps coupé et jupon gris au même cadre.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/core/rewards/rewards.dart';
import 'package:royaume_kenza/screens/child/garden_screen.dart';
import 'package:royaume_kenza/ui/graphics/asset_registry.dart';
import 'package:royaume_kenza/ui/graphics/rig/rig_animator.dart';
import 'package:royaume_kenza/ui/graphics/rig/rig_def.dart';

void main() {
  final manifest = jsonDecode(File('assets/graphics/ASSETS_MANIFEST.json').readAsStringSync()) as Map<String, dynamic>;
  final images = (manifest['images'] as Map<String, dynamic>).cast<String, Map<String, dynamic>>();
  final rigIds = (manifest['rigs'] as List).cast<String>();
  final reg = AssetRegistry.fromData(
    manifest: manifest,
    rigJson: {for (final id in rigIds) id: jsonDecode(File('assets/graphics/$id.rig.json').readAsStringSync())},
    available: {
      for (final f in Directory('assets/graphics').listSync(recursive: true))
        if (f is File) f.path.replaceAll('\\', '/'),
    },
  );

  test('jardin : fond opaque et un élément illustré par objet du jardin', () {
    expect(File('pubspec.yaml').readAsStringSync(), contains('- assets/graphics/jardin/'));
    final fond = images[kGardenBackground]!;
    expect(fond['size'], [2048, 1536]);
    expect(fond['alpha'], isFalse);
    final garden = shopItems.where((i) => i.category == ItemCategory.jardin).toList();
    expect(garden, hasLength(16));
    for (final i in garden) {
      final art = gardenArt[i.value];
      expect(art, isNotNull, reason: i.id);
      expect(reg.has(art!.$1), isTrue, reason: art.$1);
      expect(images[art.$1]!['alpha'], isTrue);
    }
    for (final id in ['jardin/jardin_motte', 'jardin/jardin_papillon_ailes_fermees']) {
      expect(reg.has(id), isTrue, reason: id);
    }
    // Papillon : les deux états ont la même taille (même fleur, même base).
    expect(images['jardin/jardin_papillon']!['size'], images['jardin/jardin_papillon_ailes_fermees']!['size']);
  });

  for (final id in ['kenza_tq', 'zakaria_tq']) {
    test('$id : marche en 6 phases, à 8 images/s, sans fondu', () {
      final rig = reg.rig(id)!;
      expect(rig.slots['jambes']!.images.keys, containsAll(['aucune', '1', '2', '3', '4', '5', '6']));
      expect(rig.slots['corps']!.hasState('marche'), isTrue);
      final anim = RigAnimator(rig, builtinClips);
      final seen = <String>[];
      for (var f = 0; f < 12; f++) {
        final p = anim.poseAt(f / 8 + 0.01, mood: CharacterMood.walking);
        expect(p.slots['corps'], 'marche');
        expect(p.fades, isEmpty);
        seen.add(p.slots['jambes']!);
      }
      expect(seen, ['1', '2', '3', '4', '5', '6', '1', '2', '3', '4', '5', '6']);
      // Au repos : pas de jambes de marche, corps d'origine.
      final idle = anim.poseAt(0.3);
      expect(idle.slots['jambes'], 'aucune');
      expect(idle.slots['corps'], isNot('marche'));
      // Animations réduites : pas de cycle.
      expect(anim.poseAt(0.3, mood: CharacterMood.walking, reduceMotion: true).slots['jambes'], 'aucune');
    });
  }

  // Lot 13B : jambes de marche propres à chaque paire de chaussures.
  test('Kenza marche avec les chaussures choisies (lot 13B)', () {
    final rig = reg.rig('kenza_tq')!;
    final anim = RigAnimator(rig, builtinClips);
    for (final (shoes, file) in [('ballerines', 'ballerines_or'), ('bottines', 'bottines'), ('cristal', 'cristal')]) {
      for (var i = 1; i <= 6; i++) {
        expect(rig.slots['jambes']!.images['${shoes}_$i'], 'characters/kenza/kenza_tq_jambes_marche_${file}_$i');
        expect(reg.has('characters/kenza/kenza_tq_jambes_marche_${file}_$i'), isTrue);
      }
      final seen = [
        for (var f = 0; f < 6; f++)
          anim.poseAt(f / 8 + 0.01, mood: CharacterMood.walking, choices: {'look.shoes': shoes}).slots['jambes'],
      ];
      expect(seen, [for (var i = 1; i <= 6; i++) '${shoes}_$i']);
      // Au repos, aucune jambe de marche, même avec ces chaussures.
      final idle = anim.poseAt(0.3, choices: {'look.shoes': shoes});
      expect(rig.slots['jambes']!.imageFor(idle.slots['jambes']), isNull);
    }
    // Souliers assortis (classiques) : les jambes du lot 13.
    expect(anim.poseAt(0.01, mood: CharacterMood.walking, choices: {'look.shoes': 'classic'}).slots['jambes'], '1');
  });

  test('Zakaria marche : devant de tunique, cape refaite', () {
    final p = RigAnimator(reg.rig('zakaria_tq')!, builtinClips).poseAt(0.2, mood: CharacterMood.walking);
    expect(p.slots['tunique'], 'marche');
  });

  test('versions grises au même cadre que leur image de base', () {
    for (final base in ['robe_bas_marche', 'robe_bas_pieds_nus', 'robe_bas']) {
      final id = 'characters/kenza/kenza_tq_$base';
      expect(images['${id}_gris']?['canvasRect'], images[id]!['canvasRect'], reason: base);
    }
  });
}
