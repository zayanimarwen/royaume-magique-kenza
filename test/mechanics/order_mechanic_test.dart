import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royaume_kenza/core/pedagogy/exercise.dart';
import 'package:royaume_kenza/games/mechanics/order_mechanic.dart';

import 'fake_bridge.dart';

const train = OrderExercise(
  prompt: 'Écoute le mot et accroche les wagons dans l’ordre.',
  skills: ['read.p'],
  pieces: [
    Face(text: 'pa'),
    Face(text: 'pi'),
    Face(text: 'llon'),
  ],
  distractors: [Face(text: 'po')],
  mode: ReadingMode.listening,
  stimulusSpeak: 'papillon',
);

const sentence = OrderExercise(
  prompt: 'Écoute la phrase et range les mots dans l’ordre.',
  skills: ['write.phrase'],
  pieces: [
    Face(text: 'Le', speak: 'le'),
    Face(text: 'chat'),
    Face(text: 'dort.'),
  ],
  joiner: ' ',
  mode: ReadingMode.listening,
  stimulusSpeak: 'Le chat dort.',
);

const stairs = OrderExercise(
  prompt: 'Construis l’escalier.',
  skills: ['math.suite_10'],
  pieces: [
    Face(text: '3', prop: 'stairStep'),
    Face(text: '5', prop: 'stairStep'),
    Face(text: '8', prop: 'stairStep'),
    Face(text: '12', prop: 'stairStep'),
    Face(text: '15', prop: 'stairStep'),
  ],
  joiner: ' ',
);

const events = OrderExercise(
  prompt: 'Remets l’histoire dans l’ordre.',
  skills: ['comp.chronologie'],
  pieces: [
    Face(text: 'Le petit ours se réveille dans sa grotte au printemps.', speak: 'Le petit ours se réveille.'),
    Face(text: 'Il sort chercher du miel dans la forêt.', speak: 'Il sort chercher du miel.'),
    Face(text: 'Les abeilles le poursuivent, il court jusqu’à la rivière.', speak: 'Les abeilles le poursuivent.'),
    Face(text: 'Il rentre chez lui, fatigué mais content.', speak: 'Il rentre chez lui.'),
  ],
  joiner: ' ',
  mode: ReadingMode.guided,
);

OrderExercise letters({required bool model}) => OrderExercise(
  prompt: model ? 'Copie le mot « lune ».' : 'Écoute le mot et écris-le avec les lettres magiques.',
  skills: const ['write.encode_mot'],
  pieces: const [
    Face(text: 'l'),
    Face(text: 'u'),
    Face(text: 'n'),
    Face(text: 'e'),
  ],
  distractors: const [
    Face(text: 'm'),
    Face(text: 'o'),
  ],
  showModel: model,
  mode: ReadingMode.listening,
  stimulusSpeak: 'lune',
);

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).first);
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  for (final size in [phone, tablet]) {
    final tag = '${size.width.toInt()}x${size.height.toInt()}';

    testWidgets('train solved by taps finishes without error ($tag)', (tester) async {
      final b = FakeBridge(train, activityId: 'train_syllabes');
      await pumpMechanic(tester, OrderMechanic(bridge: b), size);
      expect(find.text('po'), findsOneWidget);
      for (final s in ['pa', 'pi', 'llon']) {
        await tapText(tester, s);
      }
      expect(b.finishes, [(errors: 0, assisted: false)]);
      expect(b.mistakes, isEmpty);
      expect(b.sounds, containsAll(['train_chug', 'train_whistle']));
      await settle(tester, 1600);
      expect(tester.takeException(), isNull);
    });

    testWidgets('train wrong order → mistake, misplaced pieces come back ($tag)', (tester) async {
      final b = FakeBridge(train, activityId: 'train_syllabes');
      await pumpMechanic(tester, OrderMechanic(bridge: b), size);
      for (final s in ['pi', 'pa', 'llon']) {
        await tapText(tester, s);
      }
      expect(b.mistakes, hasLength(1));
      expect(b.finishes, isEmpty);
      await settle(tester, 1200);
      // « llon » était bien placé et reste ; « pa » et « pi » sont revenus.
      await tapText(tester, 'pa');
      await tapText(tester, 'pi');
      expect(b.finishes, [(errors: 1, assisted: false)]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('stairs ascending finishes ($tag)', (tester) async {
      final b = FakeBridge(stairs, activityId: 'escaliers');
      await pumpMechanic(tester, OrderMechanic(bridge: b), size);
      for (final s in ['3', '5', '8', '12', '15']) {
        await tapText(tester, s);
      }
      expect(b.finishes.single.errors, 0);
      expect(b.sounds, contains('step'));
      await settle(tester, 1500);
      expect(tester.takeException(), isNull);
    });

    testWidgets('events: speaker button speaks, order solved ($tag)', (tester) async {
      final b = FakeBridge(events, activityId: 'chronologie');
      await pumpMechanic(tester, OrderMechanic(bridge: b), size);
      await tester.tap(find.byIcon(Icons.volume_up_rounded).first);
      await tester.pump();
      expect(b.spoken, hasLength(1));
      expect(b.finishes, isEmpty, reason: 'speaker must not place the card');
      for (final f in events.pieces) {
        await tapText(tester, f.text!);
      }
      expect(b.finishes, [(errors: 0, assisted: false)]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('letters dictation hides the model, copy shows it ($tag)', (tester) async {
      final b = FakeBridge(letters(model: false), activityId: 'dictee_fee');
      await pumpMechanic(tester, OrderMechanic(bridge: b), size);
      expect(find.text('lune'), findsNothing);
      for (final s in ['l', 'u', 'n', 'e']) {
        await tapText(tester, s);
      }
      expect(b.finishes.single.errors, 0);
      expect(tester.takeException(), isNull);

      final b2 = FakeBridge(letters(model: true), activityId: 'atelier_lettres');
      await pumpMechanic(tester, OrderMechanic(bridge: b2), size);
      expect(find.text('lune'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('sentence: 3 wrong checks → one piece placed as help ($tag)', (tester) async {
      final b = FakeBridge(sentence, activityId: 'puzzle_phrases');
      await pumpMechanic(tester, OrderMechanic(bridge: b), size);
      for (final s in ['dort.', 'chat', 'Le']) {
        await tapText(tester, s);
      }
      expect(b.mistakes, hasLength(1));
      await settle(tester, 1200);
      for (var k = 0; k < 2; k++) {
        await tapText(tester, 'dort.');
        await tapText(tester, 'Le');
        await settle(tester, 1200);
      }
      expect(b.mistakes, hasLength(3));
      expect(b.finishes, isEmpty);
      // « Le » a été posé en aide ; il reste « dort. » à placer.
      await tapText(tester, 'dort.');
      expect(b.finishes, [(errors: 3, assisted: true)]);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('tapping a piece speaks it unless autonomous reading', (tester) async {
    final b = FakeBridge(sentence, activityId: 'puzzle_phrases');
    await pumpMechanic(tester, OrderMechanic(bridge: b), tablet);
    await tapText(tester, 'Le');
    expect(b.spoken, ['le']);

    const auto = OrderExercise(
      prompt: 'Range les mots.',
      skills: ['write.phrase'],
      pieces: [
        Face(text: 'Le', speak: 'le'),
        Face(text: 'chat'),
      ],
      joiner: ' ',
      mode: ReadingMode.autonomous,
    );
    final b2 = FakeBridge(auto, activityId: 'puzzle_phrases');
    await pumpMechanic(tester, OrderMechanic(bridge: b2), tablet);
    await tapText(tester, 'Le');
    expect(b2.spoken, isEmpty);
  });

  testWidgets('tap a filled slot returns the piece; drag back to tray works', (tester) async {
    final b = FakeBridge(train, activityId: 'train_syllabes');
    await pumpMechanic(tester, OrderMechanic(bridge: b), tablet);
    await tapText(tester, 'po'); // distracteur dans la 1re case
    await tapText(tester, 'po'); // retour dans la réserve
    await tapText(tester, 'pa');
    // Glisser « pa » de la case vers la réserve (sur « pi »).
    final from = tester.getCenter(find.text('pa'));
    final to = tester.getCenter(find.text('pi'));
    final g = await tester.startGesture(from);
    await tester.pump(const Duration(milliseconds: 50));
    await g.moveTo(from + const Offset(0, 30));
    await tester.pump(const Duration(milliseconds: 50));
    await g.moveTo(to);
    await tester.pump(const Duration(milliseconds: 50));
    await g.up();
    await tester.pump(const Duration(milliseconds: 50));
    for (final s in ['pa', 'pi', 'llon']) {
      await tapText(tester, s);
    }
    expect(b.mistakes, isEmpty);
    expect(b.finishes, [(errors: 0, assisted: false)]);
  });

  testWidgets('drag a piece from the tray onto the first slot', (tester) async {
    final b = FakeBridge(train, activityId: 'train_syllabes');
    await pumpMechanic(tester, OrderMechanic(bridge: b), tablet);
    await tapText(tester, 'po');
    final slot = tester.getCenter(find.text('po'));
    // « pa » glissé sur la case occupée par « po » : « po » retourne à la réserve.
    final from = tester.getCenter(find.text('pa'));
    await tester.dragFrom(from, slot - from);
    await tester.pump(const Duration(milliseconds: 50));
    await tapText(tester, 'pi');
    await tapText(tester, 'llon');
    expect(b.finishes, [(errors: 0, assisted: false)]);
  });

  testWidgets('hint glows without errors and reduce motion works', (tester) async {
    final b = FakeBridge(train, activityId: 'train_syllabes', reduceMotion: true);
    await pumpMechanic(tester, OrderMechanic(bridge: b), phone);
    b.hints.value = 1;
    await tester.pump(const Duration(milliseconds: 400));
    final scales = tester.widgetList<AnimatedScale>(find.byType(AnimatedScale)).where((s) => s.scale > 1);
    expect(scales, isEmpty, reason: 'pas de zoom en mouvement réduit');
    expect(tester.takeException(), isNull);
  });
}
