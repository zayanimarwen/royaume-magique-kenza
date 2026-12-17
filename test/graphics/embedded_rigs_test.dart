// Les rigs embarqués (Kenza, Luna, Zakaria) se chargent avec toutes leurs
// images, et les clips propres à Zakaria existent.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/ui/graphics/asset_registry.dart';
import 'package:royaume_kenza/ui/graphics/rig/rig_def.dart';

void main() {
  final manifest = jsonDecode(File('assets/graphics/ASSETS_MANIFEST.json').readAsStringSync()) as Map<String, dynamic>;
  final rigIds = (manifest['rigs'] as List).cast<String>();
  final reg = AssetRegistry.fromData(
    manifest: manifest,
    rigJson: {for (final id in rigIds) id: jsonDecode(File('assets/graphics/$id.rig.json').readAsStringSync())},
    available: {
      for (final f in Directory('assets/graphics').listSync(recursive: true))
        if (f is File) f.path.replaceAll('\\', '/'),
    },
  );

  for (final id in ['kenza_tq', 'luna_tq', 'zakaria_tq']) {
    test('rig $id complet', () {
      final rig = reg.rig(id);
      expect(rig, isNotNull, reason: '${reg.report.fallbacks}');
      for (final img in rig!.allImages) {
        expect(reg.has(img), isTrue, reason: img);
      }
    });
  }

  test('Zakaria : clips propres, pièces du salut, dix visèmes', () {
    final rig = reg.rig('zakaria_tq')!;
    for (final c in ['salut', 'celebration', 'danse']) {
      final name = rig.clipOverrides[c]!;
      expect(builtinClips.containsKey(name), isTrue, reason: name);
    }
    final ids = rig.pieces.map((p) => p.id).toSet();
    expect(ids.containsAll(['bras_leve', 'manche_d', 'bras_d', 'avant_bras_d']), isTrue);
    expect(rig.visemes.keys.toSet(), 'XMFAEIOUCS'.split('').toSet());
    expect(rig.flippable, isTrue);
  });
}
