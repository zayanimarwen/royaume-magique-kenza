import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/core/pedagogy/content.dart';
import 'package:royaume_kenza/core/pedagogy/exercise.dart';
import 'package:royaume_kenza/games/mechanics/story_mechanic.dart';

import 'fake_bridge2.dart';

const story = Story(
  id: 's_test',
  title: 'La lune de Luna',
  level: 1,
  listenMode: true,
  scene: 'castle',
  characters: [StoryCharacter('kenza', 'Kenza', 'princesse'), StoryCharacter('luna', 'Luna', 'licorne')],
  pages: [
    StoryPage('Luna voit la lune.', 'sky'),
    StoryPage('Kenza va au jardin avec Luna pour regarder les étoiles.', 'garden'),
    StoryPage('Elles dorment.', 'castle'),
  ],
  questions: [],
  events: [],
  instructions: [],
);

StoryExercise storyEx(bool narrated) => StoryExercise(
      prompt: 'Écoute l’histoire.',
      skills: const ['comp.orale'],
      storyId: 's_test',
      narrated: narrated,
      mode: narrated ? ReadingMode.listening : ReadingMode.autonomous,
    );

Widget mech(FakeBridge2 b) =>
    ProviderScope(child: StoryMechanic(bridge: b, storyLookup: (id) => id == story.id ? story : null));

void main() {
  for (final size in [phone, tablet]) {
    testWidgets('listen mode: Luna reads title and pages, turns pages, then finishes ($size)', (tester) async {
      final b = FakeBridge2(storyEx(true), activityId: 'histoires');
      await pumpHost(tester, mech(b), size: size);
      expect(b.spoken, ['La lune de Luna']);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 800));
      }
      expect(b.spoken, ['La lune de Luna', for (final p in story.pages) p.text]);
      expect(b.sounds.where((s) => s == 'page_turn').length, 4);
      expect(find.text('Fin'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1700));
      expect(b.finishes, [(0, false)]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('read mode: no automatic reading ($size)', (tester) async {
      final b = FakeBridge2(storyEx(false), activityId: 'histoires');
      await pumpHost(tester, mech(b), size: size);
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 800));
      }
      expect(b.spoken, isEmpty);
      for (var i = 0; i < 4; i++) {
        await tester.tap(find.byKey(const ValueKey('story_next')));
        await tester.pump(const Duration(milliseconds: 400));
      }
      expect(b.spoken, isEmpty);
      expect(find.text('Fin'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1700));
      expect(b.finishes, [(0, false)]);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('read mode: listening to a page marks the story as assisted', (tester) async {
    final b = FakeBridge2(storyEx(false), activityId: 'histoires');
    await pumpHost(tester, mech(b));
    await tester.tap(find.byKey(const ValueKey('story_next')));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const ValueKey('story_listen')));
    await tester.pump();
    expect(b.spoken, ['Luna voit la lune.']);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const ValueKey('story_next')));
      await tester.pump(const Duration(milliseconds: 400));
    }
    await tester.pump(const Duration(milliseconds: 1700));
    expect(b.finishes, [(0, true)]);
  });

  testWidgets('listen mode: pause stops automatic page turns', (tester) async {
    final b = FakeBridge2(storyEx(true), activityId: 'histoires');
    await pumpHost(tester, mech(b));
    await tester.tap(find.byKey(const ValueKey('story_pause')));
    await tester.pump();
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 800));
    }
    expect(b.spoken, ['La lune de Luna']);
    expect(b.sounds, isEmpty);
    await tester.tap(find.byKey(const ValueKey('story_pause')));
    await tester.pump();
    expect(b.spoken.length, 2);
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 800));
    }
    expect(b.finishes, [(0, false)]);
  });
}
