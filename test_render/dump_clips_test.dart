// Exporte les clips d'animation intégrés au format JSON de
// `assets/graphics/characters/clips_communs.json` (fichier de remplacement).
// flutter test test_render/dump_clips_test.dart --dart-define=OUT=/tmp/clips_actuels.json
import 'dart:convert';
import 'dart:io';

import 'package:flutter/animation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/ui/graphics/rig/rig_def.dart';

const out = String.fromEnvironment('OUT', defaultValue: '/tmp/clips_actuels.json');

String _curve(Curve c) => c == Curves.linear
    ? 'lineaire'
    : c == Curves.easeIn
    ? 'entree'
    : c == Curves.easeOut
    ? 'sortie'
    : c == Curves.easeOutBack
    ? 'rebond'
    : 'douce';

void main() {
  test('export des clips', () {
    final clips = [
      for (final c in builtinClips.values)
        {
          'id': c.id,
          'duree': c.duration,
          'boucle': c.loop,
          if (c.slots.isNotEmpty) 'emplacements': c.slots,
          'pistes': [
            for (final t in c.tracks)
              {
                'piece': t.piece,
                'prop': t.prop.name,
                'courbe': _curve(t.curve),
                'cles': [
                  for (final k in t.keys) [k.$1, k.$2],
                ],
              },
          ],
        },
    ];
    File(out)
        .writeAsStringSync(const JsonEncoder.withIndent(' ').convert({'format': 'royaume-clips/1', 'clips': clips}));
  });
}
