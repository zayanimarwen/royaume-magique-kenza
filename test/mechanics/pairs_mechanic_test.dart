import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royaume_kenza/core/pedagogy/exercise.dart';
import 'package:royaume_kenza/games/mechanics/pairs_mechanic.dart';

import 'fake_bridge.dart';

PairsExercise words(int n) => PairsExercise(
      prompt: 'Retourne les cartes et retrouve chaque mot avec son image.',
      skills: const ['read.l'],
      pairs: [
        for (final w in ['lune', 'vélo', 'moto', 'rat', 'lama', 'pile'].take(n)) (Face(text: w), Face(text: w.toUpperCase())),
      ],
      mode: ReadingMode.autonomous,
    );

const sound = PairsExercise(
  prompt: 'Écoute les cartes et retrouve les deux mots qui ont le même son.',
  skills: ['phono.ch'],
  pairs: [
    (Face(speak: '§emph:ch:chat'), Face(speak: '§emph:ch:niche')),
    (Face(speak: '§emph:ou:loup'), Face(speak: '§emph:ou:roue')),
  ],
  mode: ReadingMode.listening,
);

Finder card(int i) => find.byKey(ValueKey('pairs-card-$i'));

Future<void> flip(WidgetTester tester, int i) async {
  await tester.tap(card(i));
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 450));
}

/// Découvre la disposition (mélange déterministe) grâce au coup d'œil de l'indice.
Future<List<String>> layout(WidgetTester tester, PairsExercise ex, Size size) async {
  final b = FakeBridge(ex, activityId: 'memory_mots');
  await pumpMechanic(tester, PairsMechanic(bridge: b), size);
  b.hints.value = 1;
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 450));
  final faces = <String>[];
  final all = [for (final p in ex.pairs) ...[p.$1.text!, p.$2.text!]];
  for (var i = 0; i < all.length; i++) {
    faces.add(all.firstWhere((t) => find.descendant(of: card(i), matching: find.text(t)).evaluate().isNotEmpty));
  }
  await settle(tester, 1600);
  return faces;
}

void main() {
  for (final size in [phone, tablet]) {
    final tag = '${size.width.toInt()}x${size.height.toInt()}';

    for (final n in [3, 6]) {
      testWidgets('memory of $n pairs solved perfectly → errors 0 ($tag)', (tester) async {
        final ex = words(n);
        final faces = await layout(tester, ex, size);
        final b = FakeBridge(ex, activityId: 'memory_mots');
        await pumpMechanic(tester, PairsMechanic(bridge: b), size);
        final done = <int>{};
        for (var i = 0; i < faces.length; i++) {
          if (done.contains(i)) continue;
          final j = faces.indexWhere((f) => f.toLowerCase() == faces[i].toLowerCase(), i + 1);
          await flip(tester, i);
          await flip(tester, j);
          done.addAll([i, j]);
        }
        expect(b.finishes, [(errors: 0, assisted: false)]);
        expect(b.mistakes, isEmpty);
        expect(b.sounds.where((s) => s == 'star'), hasLength(n));
        expect(b.spoken, isEmpty, reason: 'lecture autonome : rien n’est lu');
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('mismatches flip back; mistake only every 3rd mismatch ($tag)', (tester) async {
      final ex = words(3);
      final faces = await layout(tester, ex, size);
      final b = FakeBridge(ex, activityId: 'memory_mots');
      await pumpMechanic(tester, PairsMechanic(bridge: b), size);
      // Trouve deux cartes qui ne vont pas ensemble.
      final a = 0;
      final c = faces.indexWhere((f) => f.toLowerCase() != faces[0].toLowerCase());
      for (var k = 0; k < 4; k++) {
        await flip(tester, a);
        await flip(tester, c);
        expect(find.descendant(of: card(a), matching: find.text(faces[a])), findsOneWidget);
        await settle(tester, 1300); // retour face cachée
        expect(find.descendant(of: card(a), matching: find.text(faces[a])), findsNothing);
      }
      expect(b.mistakes, hasLength(1));
      expect(b.sounds.where((s) => s == 'card_flip'), hasLength(8));
      // Fin de partie : 4 ratées pour 3 paires → 1 erreur retenue.
      final done = <int>{};
      for (var i = 0; i < faces.length; i++) {
        if (done.contains(i)) continue;
        final j = faces.indexWhere((f) => f.toLowerCase() == faces[i].toLowerCase(), i + 1);
        await flip(tester, i);
        await flip(tester, j);
        done.addAll([i, j]);
      }
      expect(b.finishes, [(errors: 1, assisted: false)]);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('sound memory speaks flipped cards; hint peek marks assisted', (tester) async {
    final b = FakeBridge(sound, activityId: 'memory_sonore');
    await pumpMechanic(tester, PairsMechanic(bridge: b), phone);
    await flip(tester, 0);
    expect(b.spoken, hasLength(1));
    expect(b.spoken.single, startsWith('§emph:'));
    await flip(tester, 1);
    expect(b.spoken, hasLength(2));
    await settle(tester, 1300);
    b.hints.value = 1;
    await tester.pump(const Duration(milliseconds: 100));
    // Pendant le coup d'œil, toucher ne retourne rien.
    await tester.tap(card(2));
    expect(b.spoken, hasLength(2));
    await settle(tester, 1600);
    // Résolution en essayant toutes les combinaisons.
    final keys = [for (final p in sound.pairs) ...[p.$1.speak!, p.$2.speak!]];
    expect(keys, hasLength(4));
    for (var i = 0; i < 4 && b.finishes.isEmpty; i++) {
      for (var j = i + 1; j < 4 && b.finishes.isEmpty; j++) {
        await flip(tester, i);
        await flip(tester, j);
        await settle(tester, 1300);
      }
    }
    expect(b.finishes, hasLength(1));
    expect(b.finishes.single.assisted, isTrue);
    expect(tester.takeException(), isNull);
  });
}
