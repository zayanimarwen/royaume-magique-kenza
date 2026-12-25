// Répliques des scènes, variables remplacées, pour le rendu hors ligne des
// voix (tools/audio/render_tts.py lit assets/content/scene_lines.json).
// Régénérer : flutter test test/story/scene_lines_test.dart --dart-define=UPDATE=true
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/core/audio/audio_manager.dart';
import 'package:royaume_kenza/core/story/scene_script.dart';
import 'package:royaume_kenza/core/story/story.dart';

const _update = bool.fromEnvironment('UPDATE');

void main() {
  test('scene_lines.json est à jour avec scenes.json', () {
    final lib = SceneLibrary.fromJsonString(File('assets/story/scenes.json').readAsStringSync());
    final lines = <String, Set<String>>{};
    void add(SceneScript? s) {
      if (s == null) return;
      for (final p in s.plans) {
        for (final l in p.lines) {
          (lines[l.who] ??= <String>{}).add(l.text);
        }
      }
    }

    for (final id in lib.ids) {
      if (lib.worldOfArrival(id) != null) {
        add(lib.script(id));
        continue;
      }
      final raw = File('assets/story/scenes.json').readAsStringSync();
      final usesWorld = (jsonDecode(raw)['scenes'][id] as Map).toString().contains('{');
      if (usesWorld) {
        for (final w in storyWorlds) {
          add(lib.script(id, world: w.id));
        }
      } else {
        add(lib.script(id));
      }
    }
    final out = {
      'format': 'royaume-scene-lines/1',
      'notes': 'Généré par test/story/scene_lines_test.dart (UPDATE=true). Ne pas modifier à la main.',
      'repliques': {for (final who in (lines.keys.toList()..sort())) who: (lines[who]!.toList()..sort())},
    };
    final txt = '${const JsonEncoder.withIndent(' ').convert(out)}\n';
    final f = File('assets/content/scene_lines.json');
    if (_update) f.writeAsStringSync(txt);
    expect(f.existsSync() ? f.readAsStringSync() : '', txt, reason: 'relancer avec --dart-define=UPDATE=true');
    for (final l in lines.values.expand((x) => x)) {
      expect(l.contains('{'), isFalse, reason: 'variable non remplacée : $l');
    }
  });

  test('Luna parle dans les 7 voix, le narrateur dans la sienne (jamais celle de Luna)', () {
    final d = jsonDecode(File('assets/content/scene_lines.json').readAsStringSync())['repliques'] as Map;
    String spoken(String t) => t.replaceAllMapped(RegExp(r'\bKenza\b'), (_) => 'Kénza');
    Set<String> keys(String v) =>
        ((jsonDecode(File('assets/audio/tts/$v/manifest.json').readAsStringSync())['entries']) as Map).keys
            .cast<String>()
            .toSet();
    final voices = ['luna', 'siwis', 'jessica', 'css10', 'pierre', 'gilles', 'tom'];
    for (final v in voices) {
      final k = keys(v);
      for (final l in (d['luna'] as List).cast<String>()) {
        expect(k.contains(textKey(spoken(l))), isTrue, reason: '$v : $l');
      }
      expect(AudioManager.narratorVoiceFor(v), isNot(v));
    }
    for (final v in {for (final x in voices) AudioManager.narratorVoiceFor(x)}) {
      final k = keys(v);
      for (final l in (d['narrateur'] as List).cast<String>()) {
        expect(k.contains(textKey(spoken(l))), isTrue, reason: '$v : $l');
      }
    }
  });
}
