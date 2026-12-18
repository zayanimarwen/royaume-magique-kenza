// Interactive letter tracing board.
//
// Usage:
//   final boardKey = GlobalKey<TracingBoardState>();
//   TracingBoard(key: boardKey, letter: 'a', style: LetterStyle.script,
//                onFinished: (outcome) { ... });
//   boardKey.currentState?.playDemo();

import 'dart:math' as math;

import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/widgets.dart';

import 'letter_strokes.dart';
import 'trace_evaluator.dart';

export 'letter_strokes.dart' show LetterStyle;
export 'trace_evaluator.dart' show TraceDifficulty, TraceFeedback;

/// Summary of one completed letter.
class TracingOutcome {
  final String letter;
  final LetterStyle style;

  /// Total number of stroke attempts (accepted + rejected).
  final int attempts;

  /// Number of strokes of the letter.
  final int strokes;

  /// True when the board had to help (demo replayed + tolerance increased).
  final bool assisted;

  /// Mean accuracy (0..1) of the accepted strokes.
  final double meanAccuracy;

  const TracingOutcome({
    required this.letter,
    required this.style,
    required this.attempts,
    required this.strokes,
    required this.assisted,
    required this.meanAccuracy,
  });

  @override
  String toString() =>
      'TracingOutcome($letter, ${style.name}, '
      'attempts: $attempts, strokes: $strokes, assisted: $assisted, '
      'meanAccuracy: ${meanAccuracy.toStringAsFixed(2)})';
}

class TracingBoard extends StatefulWidget {
  const TracingBoard({
    required this.letter,
    required this.style,
    this.difficulty = TraceDifficulty.normal,
    required this.onFinished,
    this.onFeedback,
    this.autoDemo = true,
    this.inkColor = const Color(0xFF7B1FA2),
    this.guideColor = const Color(0xFF8FA3B8),
    this.reduceMotion = false,
    this.wand,
    this.wandTip = const Offset(0.74, 0.25),
    this.wandSize = 0.3,
    this.startMarker,
    super.key,
  });

  /// Illustrated wand that follows the demonstration (null: sparkle only).
  /// [wandTip] is the tip of the wand in the image (fraction of its box),
  /// [wandSize] its side as a fraction of the board.
  final Widget? wand;
  final Offset wandTip;
  final double wandSize;

  /// Illustrated start point of the current stroke (replaces the green dot;
  /// the stroke number is written on it).
  final Widget? startMarker;

  final String letter;
  final LetterStyle style;
  final TraceDifficulty difficulty;
  final void Function(TracingOutcome outcome) onFinished;

  /// Called with a [TraceFeedback] key after a rejected stroke.
  final void Function(String feedbackKey)? onFeedback;

  /// Play the magic-wand demonstration when the board appears.
  final bool autoDemo;
  final Color inkColor;
  final Color guideColor;

  /// Disables moving/pulsing animations (accessibility setting).
  final bool reduceMotion;

  /// Failed attempts on the same stroke before the board helps.
  static const int failuresBeforeHelp = 3;

  /// Duration of the demonstration of one stroke.
  static const Duration demoStrokeDuration = Duration(milliseconds: 1200);

  @override
  TracingBoardState createState() => TracingBoardState();
}

class TracingBoardState extends State<TracingBoard> with TickerProviderStateMixin {
  static const Color _gold = Color(0xFFFFB300);
  static const Color _green = Color(0xFF2E9E44);
  static const Color _magic = Color(0xFFE040FB);

  late List<Stroke> _strokes;
  late TraceDifficulty _difficulty;
  int _current = 0;
  List<P> _ink = [];
  List<P> _fadingInk = const [];
  int _attempts = 0;
  int _failsOnCurrent = 0;
  bool _assisted = false;
  final List<double> _accuracies = [];
  bool _finished = false;
  bool _drawing = false;
  double _side = 1;

  int _demoFrom = 0;
  int _demoTo = 0;
  int _successStroke = -1;

  late final AnimationController _demo = AnimationController(vsync: this);
  late final AnimationController _fade = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );
  late final AnimationController _success = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  /// Index of the stroke the child must trace now.
  int get currentStroke => _current;

  /// Current tolerance level (may become easier after repeated failures).
  TraceDifficulty get currentDifficulty => _difficulty;

  /// Whether the demonstration is playing.
  bool get isDemoPlaying => _demo.isAnimating;

  @override
  void initState() {
    super.initState();
    _reset();
    _success.addStatusListener(_onSuccessStatus);
    if (widget.autoDemo) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) playDemo();
      });
    }
  }

  @override
  void didUpdateWidget(TracingBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.letter != widget.letter || oldWidget.style != widget.style) {
      _demo.stop();
      _demo.value = 0;
      _success.value = 0;
      _reset();
      if (widget.autoDemo) playDemo();
    } else if (oldWidget.difficulty != widget.difficulty) {
      _difficulty = widget.difficulty;
    }
  }

  void _reset() {
    _strokes = strokesFor(widget.letter, widget.style);
    _difficulty = widget.difficulty;
    _current = 0;
    _ink = [];
    _fadingInk = const [];
    _attempts = 0;
    _failsOnCurrent = 0;
    _assisted = false;
    _accuracies.clear();
    _finished = false;
    _successStroke = -1;
    _demoFrom = 0;
    _demoTo = 0;
  }

  @override
  void dispose() {
    _demo.dispose();
    _fade.dispose();
    _pulse.dispose();
    _success.dispose();
    super.dispose();
  }

  /// Plays the magic-wand demonstration of every stroke, in order.
  void playDemo() => _playDemo(0, _strokes.length);

  void _playDemo(int from, int to) {
    if (to <= from) return;
    setState(() {
      _demoFrom = from;
      _demoTo = to;
    });
    _demo.duration = widget.reduceMotion
        ? const Duration(milliseconds: 1500)
        : TracingBoard.demoStrokeDuration * (to - from);
    _demo.forward(from: 0).whenCompleteOrCancel(() {
      if (mounted) setState(() {});
    });
  }

  void _stopDemo() {
    if (_demo.isAnimating) {
      _demo.stop();
      _demo.value = 0;
    }
  }

  /// Tip of the demonstration (fraction of the board), null when idle.
  P? _demoTip() {
    if (!_demo.isAnimating || widget.reduceMotion) return null;
    final progress = _demo.value * (_demoTo - _demoFrom);
    for (var i = _demoFrom; i < _demoTo; i++) {
      final local = (progress - (i - _demoFrom)).clamp(0.0, 1.0);
      if (local < 1) {
        final pts = _strokes[i].points;
        return pts[math.max(0, (local * pts.length).ceil() - 1)];
      }
    }
    return null;
  }

  P _toBox(Offset local) => P((local.dx / _side).clamp(0.0, 1.0), (local.dy / _side).clamp(0.0, 1.0));

  void _onPanDown(DragDownDetails d) {
    if (_finished) return;
    _stopDemo();
    setState(() {
      _drawing = true;
      _ink = [_toBox(d.localPosition)];
    });
  }

  void _onPanUpdate(DragUpdateDetails d) {
    if (!_drawing) return;
    setState(() => _ink.add(_toBox(d.localPosition)));
  }

  void _onPanEnd([Object? _]) {
    if (!_drawing) return;
    _drawing = false;
    if (_ink.isEmpty || _finished) return;
    final evaluator = TraceEvaluator(
      difficulty: _difficulty,
      startRadius: math.max(0.12, _difficulty.tolerance + 0.03),
    );
    final result = evaluator.evaluate(_ink, _strokes[_current]);
    _attempts++;
    if (result.accepted) {
      _accept(result);
    } else {
      _reject(result);
    }
  }

  void _accept(TraceResult result) {
    setState(() {
      _accuracies.add(result.accuracy);
      _successStroke = _current;
      _ink = [];
      _failsOnCurrent = 0;
      _pulse.value = 0;
      _current++;
      if (_current >= _strokes.length) _finished = true;
    });
    _success.forward(from: 0);
  }

  void _onSuccessStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && _finished && mounted) {
      final mean = _accuracies.isEmpty ? 0.0 : _accuracies.reduce((a, b) => a + b) / _accuracies.length;
      widget.onFinished(
        TracingOutcome(
          letter: widget.letter,
          style: widget.style,
          attempts: _attempts,
          strokes: _strokes.length,
          assisted: _assisted,
          meanAccuracy: mean,
        ),
      );
    }
  }

  void _reject(TraceResult result) {
    var help = false;
    setState(() {
      _fadingInk = _ink;
      _ink = [];
      _failsOnCurrent++;
      if (_failsOnCurrent >= TracingBoard.failuresBeforeHelp) {
        _failsOnCurrent = 0;
        _assisted = true;
        _difficulty = _difficulty.easier;
        help = true;
      }
    });
    _fade.forward(from: 0);
    _pulse.forward(from: 0);
    final key = result.feedbackKey;
    if (key != null) widget.onFeedback?.call(key);
    if (help) _playDemo(_current, _current + 1);
  }

  Widget _startMarker() {
    final st = _strokes[_current].start;
    final d = _side * 0.065 * 1.9;
    return Positioned(
      left: st.x * _side - d / 2,
      top: st.y * _side - d / 2,
      child: IgnorePointer(
        child: SizedBox.square(
          dimension: d,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(child: widget.startMarker!),
              Text(
                '${_current + 1}',
                style: TextStyle(
                  color: const Color(0xFFFFFFFF),
                  fontSize: d * 0.36,
                  fontWeight: FontWeight.bold,
                  shadows: const [Shadow(color: Color(0x99000000), blurRadius: 3)],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        var side = math.min(c.maxWidth, c.maxHeight);
        if (!side.isFinite) {
          side = c.maxWidth.isFinite ? c.maxWidth : (c.maxHeight.isFinite ? c.maxHeight : 400);
        }
        _side = math.max(side, 1);
        return Center(
          child: SizedBox.square(
            dimension: _side,
            child: Semantics(
              label: 'Trace la lettre ${widget.letter}',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                dragStartBehavior: DragStartBehavior.down,
                onPanDown: _onPanDown,
                onPanUpdate: _onPanUpdate,
                onPanEnd: _onPanEnd,
                onPanCancel: _onPanEnd,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    RepaintBoundary(
                      child: CustomPaint(
                        size: Size.square(_side),
                        painter: _BoardPainter(
                          state: this,
                          repaint: Listenable.merge([_demo, _fade, _pulse, _success]),
                        ),
                      ),
                    ),
                    if (widget.startMarker != null && !_finished && _current < _strokes.length) _startMarker(),
                    if (widget.wand != null)
                      AnimatedBuilder(
                        animation: _demo,
                        builder: (context, _) {
                          final tip = _demoTip();
                          if (tip == null) return const SizedBox.shrink();
                          final ws = _side * widget.wandSize;
                          return Positioned(
                            left: tip.x * _side - widget.wandTip.dx * ws,
                            top: tip.y * _side - widget.wandTip.dy * ws,
                            child: IgnorePointer(
                              child: SizedBox.square(dimension: ws, child: widget.wand),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BoardPainter extends CustomPainter {
  _BoardPainter({required this.state, required Listenable repaint}) : super(repaint: repaint);

  final TracingBoardState state;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final w = s * 0.065; // guide stroke width, finger friendly
    final strokes = state._strokes;
    final widget = state.widget;
    Offset o(P p) => Offset(p.x * s, p.y * s);

    // Paper.
    final rrect = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(s * 0.04));
    canvas.drawRRect(rrect, Paint()..color = const Color(0xFFFFFCF2));
    canvas.save();
    canvas.clipRRect(rrect);

    // Ruled lines (simplified seyes): ascender, x-height, baseline, descender.
    void hLine(double y, Color c, double width) => canvas.drawLine(
      Offset(0, y * s),
      Offset(s, y * s),
      Paint()
        ..color = c
        ..strokeWidth = width,
    );
    const faint = Color(0x33607D8B);
    hLine(kAscenderY, faint, 1);
    hLine(kDescenderY, faint, 1);
    for (final y in [0.2, 0.3, 0.6, 0.85]) {
      hLine(y, const Color(0x1A607D8B), 1);
    }
    hLine(kXHeightY, const Color(0x664FC3F7), math.max(1, s * 0.004));
    hLine(kBaselineY, const Color(0x991E88E5), math.max(1.5, s * 0.006));

    Path pathOf(List<P> pts, [int? count]) {
      final n = count ?? pts.length;
      final path = Path();
      if (n == 0) return path;
      path.moveTo(pts.first.x * s, pts.first.y * s);
      for (var i = 1; i < n; i++) {
        path.lineTo(pts[i].x * s, pts[i].y * s);
      }
      return path;
    }

    Paint strokePaint(Color c, double width) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    void drawStroke(Stroke st, Color c, double width) {
      if (st.isDot) {
        canvas.drawCircle(o(st.points.first), width * 0.6, Paint()..color = c);
      } else {
        canvas.drawPath(pathOf(st.points), strokePaint(c, width));
      }
    }

    // Faint guide of the whole letter, golden strokes already done.
    for (var i = 0; i < strokes.length; i++) {
      final done = i < state._current;
      final current = i == state._current;
      final c = done ? TracingBoardState._gold : widget.guideColor.withValues(alpha: current ? 0.55 : 0.3);
      drawStroke(strokes[i], c, w);
      if (current && !strokes[i].isDot) {
        canvas.drawPath(pathOf(strokes[i].points), strokePaint(const Color(0xCCFFFFFF), w * 0.12));
      }
    }

    // Success sparkle on the stroke that was just accepted.
    final sv = state._success.value;
    if (state._successStroke >= 0 && sv > 0 && sv < 1) {
      final st = strokes[state._successStroke];
      canvas.drawPath(
        pathOf(st.points),
        strokePaint(const Color(0xFFFFF59D).withValues(alpha: 1 - sv), w * (1 + 0.6 * sv)),
      );
      _sparkle(canvas, o(st.end), w * (0.8 + 1.6 * sv), 1 - sv, TracingBoardState._gold);
      drawStroke(st, TracingBoardState._gold, w);
    }

    // Numbered start dots (pending strokes), current one in green + arrow.
    final pv = state._pulse.value;
    for (var i = strokes.length - 1; i >= state._current; i--) {
      final st = strokes[i];
      final p = o(st.start);
      final current = i == state._current;
      if (current) {
        if (pv > 0 && pv < 1) {
          final k = widget.reduceMotion ? 1.0 : 1 + 0.7 * math.sin(pv * math.pi * 3).abs();
          canvas.drawCircle(
            p,
            w * 0.85 * k,
            strokePaint(TracingBoardState._green.withValues(alpha: 0.8 * (1 - pv)), w * 0.25),
          );
        }
        if (!st.isDot) _arrow(canvas, st, s, w);
        if (widget.startMarker == null) {
          canvas.drawCircle(p, w * 0.62, Paint()..color = TracingBoardState._green);
          _number(canvas, p, '${i + 1}', w * 0.75, const Color(0xFFFFFFFF));
        }
      } else {
        canvas.drawCircle(p, w * 0.45, Paint()..color = widget.guideColor.withValues(alpha: 0.8));
        _number(canvas, p, '${i + 1}', w * 0.55, const Color(0xFFFFFFFF));
      }
    }

    // Demonstration: a magic wand sparkle travels along each stroke.
    if (state._demo.isAnimating) {
      final dv = state._demo.value;
      final from = state._demoFrom, to = state._demoTo;
      if (widget.reduceMotion) {
        final alpha = dv < 0.8 ? 1.0 : (1 - dv) / 0.2;
        for (var i = from; i < to; i++) {
          drawStroke(strokes[i], _magicColor.withValues(alpha: 0.7 * alpha), w * 0.45);
        }
      } else {
        final progress = dv * (to - from);
        for (var i = from; i < to; i++) {
          final local = (progress - (i - from)).clamp(0.0, 1.0);
          if (local <= 0) break;
          final pts = strokes[i].points;
          final n = math.max(1, (local * pts.length).ceil());
          if (strokes[i].isDot) {
            canvas.drawCircle(o(pts.first), w * 0.3, Paint()..color = _magicColor.withValues(alpha: 0.7));
          } else {
            canvas.drawPath(pathOf(pts, n), strokePaint(_magicColor.withValues(alpha: 0.65), w * 0.4));
          }
          if (local < 1 && widget.wand == null) {
            _sparkle(canvas, o(pts[n - 1]), w * 0.9, 1, _magicColor);
          }
        }
      }
    }

    // Rejected ink fading away.
    final fv = state._fade.value;
    if (state._fadingInk.isNotEmpty && fv < 1 && state._fade.isAnimating) {
      _ink(canvas, state._fadingInk, s, w, widget.inkColor.withValues(alpha: 0.85 * (1 - fv)));
    }
    // Child's ink.
    if (state._ink.isNotEmpty) {
      _ink(canvas, state._ink, s, w, widget.inkColor);
    }
    canvas.restore();
  }

  static const Color _magicColor = TracingBoardState._magic;

  void _ink(Canvas canvas, List<P> pts, double s, double w, Color c) {
    final paint = Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (pts.length == 1) {
      canvas.drawCircle(Offset(pts.first.x * s, pts.first.y * s), w * 0.25, Paint()..color = c);
      return;
    }
    final path = Path()..moveTo(pts.first.x * s, pts.first.y * s);
    for (final p in pts.skip(1)) {
      path.lineTo(p.x * s, p.y * s);
    }
    canvas.drawPath(path, paint);
  }

  /// Green arrow over the beginning of the current stroke.
  void _arrow(Canvas canvas, Stroke st, double s, double w) {
    final pts = st.points;
    var len = 0.0;
    var k = 1;
    final target = math.min(0.14, st.length * 0.5);
    while (k < pts.length - 1 && len < target) {
      len += pts[k - 1].distanceTo(pts[k]);
      k++;
    }
    final paint = Paint()
      ..color = TracingBoardState._green
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.22
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()..moveTo(pts.first.x * s, pts.first.y * s);
    for (var i = 1; i <= k; i++) {
      path.lineTo(pts[i].x * s, pts[i].y * s);
    }
    canvas.drawPath(path, paint);
    final tip = Offset(pts[k].x * s, pts[k].y * s);
    final prev = Offset(pts[k - 1].x * s, pts[k - 1].y * s);
    var dir = tip - prev;
    if (dir.distance == 0) return;
    dir = dir / dir.distance;
    final normal = Offset(-dir.dy, dir.dx);
    final head = Path()
      ..moveTo(tip.dx + dir.dx * w * 0.45, tip.dy + dir.dy * w * 0.45)
      ..lineTo(tip.dx - dir.dx * w * 0.3 + normal.dx * w * 0.45, tip.dy - dir.dy * w * 0.3 + normal.dy * w * 0.45)
      ..lineTo(tip.dx - dir.dx * w * 0.3 - normal.dx * w * 0.45, tip.dy - dir.dy * w * 0.3 - normal.dy * w * 0.45)
      ..close();
    canvas.drawPath(head, Paint()..color = TracingBoardState._green);
  }

  void _number(Canvas canvas, Offset center, String text, double size, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: color, fontSize: size, fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
    tp.dispose();
  }

  /// Four-branch star with a soft glow.
  void _sparkle(Canvas canvas, Offset c, double r, double alpha, Color color) {
    if (alpha <= 0) return;
    canvas.drawCircle(
      c,
      r * 0.9,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: 0.55 * alpha),
            color.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r * 0.9)),
    );
    final star = Path();
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      final rr = i.isEven ? r * 0.75 : r * 0.22;
      final p = c + Offset(math.cos(a) * rr, math.sin(a) * rr);
      if (i == 0) {
        star.moveTo(p.dx, p.dy);
      } else {
        star.lineTo(p.dx, p.dy);
      }
    }
    star.close();
    canvas.drawPath(star, Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: alpha));
    canvas.drawPath(
      star,
      Paint()
        ..color = color.withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, r * 0.08),
    );
  }

  @override
  bool shouldRepaint(_BoardPainter old) => true;
}
