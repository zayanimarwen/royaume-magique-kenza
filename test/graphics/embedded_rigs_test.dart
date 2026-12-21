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

  for (final id in ['kenza_tq', 'luna_tq', 'zakaria_tq', 'zakaria_dort']) {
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
    for (final c in ['salut', 'celebration', 'danse', 'encouragement']) {
      final name = rig.clipOverrides[c]!;
      expect(builtinClips.containsKey(name), isTrue, reason: name);
    }
    final ids = rig.pieces.map((p) => p.id).toSet();
    expect(ids.containsAll(['bras_leve', 'manche_d', 'bras_d', 'avant_bras_d']), isTrue);
    expect(rig.visemes.keys.toSet(), 'XMFAEIOUCS'.split('').toSet());
    expect(rig.flippable, isTrue);
  });

  test('Zakaria : applaudissements avec l\'illustration « mains jointes », sans fondu', () {
    final rig = reg.rig('zakaria_tq')!;
    final mains = rig.pieces.firstWhere((p) => p.id == 'mains_jointes');
    expect(mains.hidden, isTrue);
    final clip = builtinClips[rig.clipOverrides['celebration']!]!;
    final props = {for (final t in clip.tracks) '${t.piece}.${t.prop.name}'};
    expect(props, containsAll(['mains_jointes.show', 'bras_g.opacity', 'bras_d.opacity', 'manche_g.opacity']));
  });

  test('Zakaria : mains écartées, mi-hauteur et jointes alternent, jamais ensemble ni absentes', () {
    final rig = reg.rig('zakaria_tq')!;
    for (final id in ['mains_ecartees', 'mains_mi_hauteur', 'mains_jointes']) {
      expect(rig.pieces.firstWhere((p) => p.id == id).hidden, isTrue, reason: id);
    }
    final clip = builtinClips[rig.clipOverrides['celebration']!]!;
    RigTrack show(String id) => clip.tracks.firstWhere((t) => t.piece == id && t.prop == RigProp.show);
    final tracks = [show('mains_ecartees'), show('mains_mi_hauteur'), show('mains_jointes')];
    final seq = <int>[];
    for (var i = 0; i <= 900; i++) {
      final u = i / 900;
      final v = [for (final t in tracks) t.valueAt(u)];
      expect((v.reduce((a, b) => a + b) - 1).abs(), lessThan(1e-6), reason: 'u=$u');
      final k = v.indexWhere((x) => x > 0.5);
      if (k >= 0 && (seq.isEmpty || seq.last != k)) seq.add(k);
    }
    // Deux claps par cycle, en passant chaque fois par la mi-hauteur.
    expect(seq, [0, 1, 2, 1, 0, 1, 2, 1, 0]);
  });

  test('Zakaria : salut et pouce (lot 09) remplacent le bras gauche sans fondu', () {
    final rig = reg.rig('zakaria_tq')!;
    for (final (mood, piece) in [('salut', 'salut'), ('encouragement', 'pouce')]) {
      expect(rig.pieces.firstWhere((p) => p.id == piece).hidden, isTrue);
      final clip = builtinClips[rig.clipOverrides[mood]!]!;
      final props = {for (final t in clip.tracks) '${t.piece}.${t.prop.name}'};
      expect(props, containsAll(['$piece.show', 'bras_g.opacity', 'avant_bras_g.opacity', 'manche_g.opacity']));
      // Jamais de bras articulé visible en même temps que la retouche.
      for (final t in clip.tracks.where((t) => t.prop == RigProp.opacity)) {
        for (var i = 0; i <= 20; i++) {
          expect(t.valueAt(i / 20), 0, reason: '${t.piece} $mood');
        }
      }
    }
  });

  test('Zakaria endormi : expressions du réveil et respiration propre', () {
    final rig = reg.rig('zakaria_dort')!;
    expect(rig.expressions.keys, containsAll(['sommeil', 'sourire', 'murmure', 'baille', 'oeil_ouvert']));
    expect(builtinClips.containsKey(rig.clipOverrides['respiration_sommeil']), isTrue);
    // Lot 03D : trois vraies bouches de dormeur pour parler en rêvant.
    expect(rig.visemes['A'], 'bouche_a');
    expect(rig.visemes['O'], 'bouche_o');
    expect(rig.visemes['E'], 'bouche_e');
    expect(rig.visemes['M'], 'fermee');
  });
}
