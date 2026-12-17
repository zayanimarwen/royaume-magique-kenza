import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/features/tracing/letter_strokes.dart';
import 'package:royaume_kenza/features/tracing/tracing_board.dart';

void main() {
  Widget host(Widget child, {double size = 400}) => Directionality(
    textDirection: TextDirection.ltr,
    child: Center(
      child: SizedBox(width: size, height: size, child: child),
    ),
  );

  Future<void> traceStroke(
    WidgetTester tester,
    Stroke stroke,
    Offset origin,
    double side, {
    bool reversed = false,
  }) async {
    final pts = reversed ? stroke.points.reversed.toList() : stroke.points;
    Offset g(P p) => origin + Offset(p.x * side, p.y * side);
    final gesture = await tester.startGesture(g(pts.first));
    await tester.pump(const Duration(milliseconds: 16));
    for (final p in pts.skip(1)) {
      await gesture.moveTo(g(p));
      await tester.pump(const Duration(milliseconds: 8));
    }
    await gesture.up();
    await tester.pump();
  }

  testWidgets('tracing the single stroke of script "l" finishes the letter', (tester) async {
    TracingOutcome? outcome;
    final feedback = <String>[];
    final key = GlobalKey<TracingBoardState>();
    await tester.pumpWidget(
      host(
        TracingBoard(
          key: key,
          letter: 'l',
          style: LetterStyle.script,
          onFinished: (o) => outcome = o,
          onFeedback: feedback.add,
        ),
      ),
    );
    // Let the automatic demonstration play.
    await tester.pump();
    expect(key.currentState!.isDemoPlaying, isTrue);
    await tester.pumpAndSettle();
    expect(key.currentState!.isDemoPlaying, isFalse);

    final box = tester.getRect(find.byType(CustomPaint).last);
    expect(box.width, box.height);
    final stroke = strokesFor('l', LetterStyle.script).single;
    await traceStroke(tester, stroke, box.topLeft, box.width);
    expect(key.currentState!.currentStroke, 1);
    expect(feedback, isEmpty);

    await tester.pumpAndSettle();
    expect(outcome, isNotNull);
    expect(outcome!.letter, 'l');
    expect(outcome!.strokes, 1);
    expect(outcome!.attempts, 1);
    expect(outcome!.assisted, isFalse);
    expect(outcome!.meanAccuracy, greaterThan(0.8));
  });

  testWidgets('wrong direction gives feedback, 3 failures trigger help', (tester) async {
    TracingOutcome? outcome;
    final feedback = <String>[];
    final key = GlobalKey<TracingBoardState>();
    await tester.pumpWidget(
      host(
        TracingBoard(
          key: key,
          letter: 't',
          style: LetterStyle.script,
          difficulty: TraceDifficulty.precise,
          autoDemo: false,
          onFinished: (o) => outcome = o,
          onFeedback: feedback.add,
        ),
        size: 300,
      ),
    );
    final box = tester.getRect(find.byType(CustomPaint).last);
    final strokes = strokesFor('t', LetterStyle.script);

    for (var i = 0; i < 3; i++) {
      await traceStroke(tester, strokes[0], box.topLeft, box.width, reversed: true);
    }
    expect(feedback, hasLength(3));
    expect(feedback.first, 'follow_direction');
    expect(key.currentState!.currentStroke, 0);
    // Help: the demo replays and tolerance is increased one level.
    expect(key.currentState!.isDemoPlaying, isTrue);
    expect(key.currentState!.currentDifficulty, TraceDifficulty.normal);
    await tester.pumpAndSettle();

    for (final s in strokes) {
      await traceStroke(tester, s, box.topLeft, box.width);
    }
    await tester.pumpAndSettle();
    expect(outcome, isNotNull);
    expect(outcome!.attempts, 5);
    expect(outcome!.strokes, 2);
    expect(outcome!.assisted, isTrue);
  });

  testWidgets('a tap validates the dot of "i"; playDemo can be called', (tester) async {
    TracingOutcome? outcome;
    final key = GlobalKey<TracingBoardState>();
    await tester.pumpWidget(
      host(
        TracingBoard(
          key: key,
          letter: 'i',
          style: LetterStyle.cursive,
          autoDemo: false,
          reduceMotion: true,
          onFinished: (o) => outcome = o,
        ),
        size: 900,
      ),
    );
    key.currentState!.playDemo();
    await tester.pump();
    expect(key.currentState!.isDemoPlaying, isTrue);
    await tester.pumpAndSettle();

    final box = tester.getRect(find.byType(CustomPaint).last);
    final strokes = strokesFor('i', LetterStyle.cursive);
    await traceStroke(tester, strokes[0], box.topLeft, box.width);
    final dot = strokes[1].start;
    await tester.tapAt(box.topLeft + Offset(dot.x * box.width, dot.y * box.width));
    await tester.pumpAndSettle();
    expect(outcome, isNotNull);
    expect(outcome!.attempts, 2);
  });

  testWidgets('board stays square in a wide, small area', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 600,
            height: 280,
            child: TracingBoard(letter: 'a', style: LetterStyle.capitale, onFinished: (_) {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final box = tester.getRect(find.byType(CustomPaint).last);
    expect(box.width, 280);
    expect(box.height, 280);
  });
}
