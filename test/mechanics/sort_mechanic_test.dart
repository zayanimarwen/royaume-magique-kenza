import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/core/pedagogy/exercise.dart';
import 'package:royaume_kenza/games/mechanics/sort_mechanic.dart';

import 'fake_bridge.dart';

const dragon = SortExercise(
  prompt: 'Le dragon ne mange que les mots où l’on entend [ch]. Donne-lui les bons mots, et mets les autres dans le panier.',
  skills: ['phono.ch', 'phono.son_dans_mot'],
  bins: [
    Face(text: 'ch', prop: 'dragon'),
    Face(text: 'autre son', prop: 'basket'),
  ],
  items: [
    (Face(text: 'chat', speak: '§emph:ch:chat'), 0),
    (Face(text: 'lune', speak: '§emph:j:lune'), 1),
    (Face(text: 'niche', speak: '§emph:ch:niche'), 0),
    (Face(text: 'vélo', speak: '§emph:j:vélo'), 1),
    (Face(text: 'cheval', speak: '§emph:ch:cheval'), 0),
  ],
  mode: ReadingMode.listening,
  stimulusSpeak: '§phoneme:phono.ch',
);

Future<void> tapBin(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  for (final size in [phone, tablet]) {
    final tag = '${size.width.toInt()}x${size.height.toInt()}';

    testWidgets('all items in the right bins → finish errors 0 ($tag)', (tester) async {
      final b = FakeBridge(dragon, activityId: 'dragon_sons');
      await pumpMechanic(tester, SortMechanic(bridge: b), size);
      for (final (face, bin) in dragon.items) {
        expect(find.text(face.text!), findsWidgets);
        await tapBin(tester, bin == 0 ? 'ch' : 'autre son');
      }
      expect(b.finishes, [(errors: 0, assisted: false)]);
      expect(b.mistakes, isEmpty);
      expect(b.sounds.where((s) => s == 'dragon_munch'), hasLength(3));
      await settle(tester, 800);
      expect(tester.takeException(), isNull);
    });

    testWidgets('wrong bin → mistake, item stays, counted at the end ($tag)', (tester) async {
      final b = FakeBridge(dragon, activityId: 'dragon_sons');
      await pumpMechanic(tester, SortMechanic(bridge: b), size);
      await tapBin(tester, 'autre son'); // « chat » contient [ch]
      expect(b.mistakes, hasLength(1));
      await settle(tester, 700);
      expect(find.text('chat'), findsOneWidget);
      for (final (_, bin) in dragon.items) {
        await tapBin(tester, bin == 0 ? 'ch' : 'autre son');
      }
      expect(b.finishes, [(errors: 1, assisted: false)]);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('tapping the item speaks its emphasized key as is', (tester) async {
    final b = FakeBridge(dragon, activityId: 'dragon_sons');
    await pumpMechanic(tester, SortMechanic(bridge: b), phone);
    await tester.tap(find.text('chat'));
    await tester.pump();
    expect(b.spoken, ['§emph:ch:chat']);
    expect(b.finishes, isEmpty);
  });

  testWidgets('drag the item onto the dragon', (tester) async {
    final b = FakeBridge(dragon, activityId: 'dragon_sons');
    await pumpMechanic(tester, SortMechanic(bridge: b), tablet);
    final from = tester.getCenter(find.text('chat'));
    final to = tester.getCenter(find.text('ch'));
    await tester.dragFrom(from, to - from);
    await tester.pump(const Duration(milliseconds: 400));
    expect(b.sounds, contains('dragon_munch'));
    expect(find.text('lune'), findsWidgets);
    expect(b.mistakes, isEmpty);
  });

  testWidgets('hint highlights without error, reduce motion', (tester) async {
    final b = FakeBridge(dragon, activityId: 'dragon_sons', reduceMotion: true);
    await pumpMechanic(tester, SortMechanic(bridge: b), phone);
    b.hints.value = 1;
    await tester.pump(const Duration(milliseconds: 300));
    await tapBin(tester, 'ch');
    expect(tester.takeException(), isNull);
  });
}
