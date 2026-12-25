import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/core/audio/audio_manager.dart';
import 'package:royaume_kenza/core/audio/speech_pieces.dart';

List<String> _s(String t) => splitSpeech(t).map((p) => '$p').toList();

void main() {
  test('découpe : texte fixe, guillemets, nombres, symboles en lettres', () {
    expect(_s('Combien font 4 + 12 ?'), ['text:Combien font', 'number:4', 'text:plus', 'number:12']);
    expect(_s('« la » et « lo » sont différents.'), ['quoted:la', 'text:et', 'quoted:lo', 'text:sont différents.']);
    expect(splitSpeech('Bravo Kenza !'), isEmpty);
    expect(_s('7 − 2 = 5'), ['number:7', 'text:moins', 'number:2', 'text:égale', 'number:5']);
  });

  test('syllabes détachées et lettres épelées : voix de référence', () {
    expect(_s('Lis une syllabe à la fois : pa – ra – pluie.'),
        ['text:Lis une syllabe à la fois :', 'spelled:pa – ra – pluie']);
    expect(_s('« rose » s’écrit r o s e.'), ['quoted:rose', 'text:s’écrit', 'spelled:r o s e']);
    expect(_s('« araignée » s’écrit a r ai gn é e.'), ['quoted:araignée', 'text:s’écrit', 'spelled:a r ai gn é e']);
    expect(_s('Il manquait « bal » : bal – lon.'), ['text:Il manquait', 'quoted:bal', 'spelled:bal – lon']);
    expect(isSpelledSpeech('chu. chu.'), isTrue);
    expect(isSpelledSpeech('pa – ra – pluie.'), isTrue);
    expect(isSpelledSpeech('Bravo, tu as gagné.'), isFalse);
  });

  test('Luna : les morceaux et nombres inventoriés sont enregistrés', () {
    final man = File('assets/audio/tts/luna/manifest.json');
    if (!man.existsSync()) return; // voix pas encore rendue
    final keys = (jsonDecode(man.readAsStringSync())['entries'] as Map).keys.toSet();
    final ref = (jsonDecode(File('assets/audio/tts/siwis/manifest.json').readAsStringSync())['entries'] as Map)
        .keys
        .toSet();
    final inv = jsonDecode(File('tools/audio/generated_speech.json').readAsStringSync()) as Map;
    String k(String t) => textKey(t.replaceAll('Kenza', 'Kénza'));
    for (final p in (inv['pieces'] as List).cast<String>()) {
      expect(keys.contains(k(p)), isTrue, reason: p);
    }
    for (final n in (inv['numbers'] as List)) {
      expect(keys.contains(textKey('$n')), isTrue, reason: '$n');
    }
    for (final p in (inv['spelled'] as List).cast<String>()) {
      expect(ref.contains(k(p)), isTrue, reason: p);
      expect(keys.contains(k(p)), isFalse, reason: 'jamais dans la voix de Luna : $p');
    }
  });
}
