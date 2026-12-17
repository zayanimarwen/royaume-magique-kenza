import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/core/story/story.dart';
import 'package:royaume_kenza/screens/child/book_screen.dart';

import 'test_app.dart';

void main() {
  test('livre de l’aventure : seules les scènes vécues, dans l’ordre de l’histoire', () {
    final s = StoryState(
      scenes: {'S00', 'S03', 'S12', 'S16'},
      fragments: {'gare.1', 'gare.2', 'gare.3', 'ile.1', 'ile.2', 'ile.3'},
      gifted: {'ile'},
      magic: {'gare'},
    );
    final ids = bookChapters(s).map((c) => c.id).toList();
    // Clé de l'île offerte par le parent : pas de chapitre.
    expect(ids, ['S00', 'S03', 'S11_gare', 'S15_gare', 'S12', 'S16']);
    final key = bookChapters(s).firstWhere((c) => c.id == 'S11_gare');
    expect(key.route, '/scene/S11?monde=gare');
    expect(bookChapters(StoryState()), isEmpty);
  });

  testWidgets('livre vide : Luna explique ; sinon un chapitre se rejoue', (tester) async {
    final app = await makeApp();
    await pumpScreen(tester, app, '/book', const BookScreen());
    expect(find.byKey(const ValueKey('book_empty')), findsOneWidget);
    app.rewards.story.scenes.addAll({'S00', 'S01'});
    final router = await pumpScreen(tester, app, '/book', const BookScreen());
    expect(find.byKey(const ValueKey('chapter_S01')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('chapter_S00')));
    await settle(tester);
    expect(router.state.uri.toString(), '/scene/S00');
  });
}
