// Tolerant validation of a child's finger trace against a target stroke.
//
// Pure Dart. All coordinates are in the normalized letter box (0..1).
// The evaluation never depends on timing: speed is never a reason to reject.

import 'dart:math' as math;

import 'letter_strokes.dart';

/// How precise the child must be.
enum TraceDifficulty {
  easy(0.12),
  normal(0.09),
  precise(0.06);

  const TraceDifficulty(this.tolerance);

  /// Maximum distance (fraction of the box size) for a point to be "on path".
  final double tolerance;

  /// One level more forgiving (stays [easy] at the bottom).
  TraceDifficulty get easier => switch (this) {
        TraceDifficulty.precise => TraceDifficulty.normal,
        _ => TraceDifficulty.easy,
      };
}

/// Feedback keys returned in [TraceResult.feedbackKey].
abstract final class TraceFeedback {
  static const String startHere = 'start_here';
  static const String followDirection = 'follow_direction';
  static const String stayOnPath = 'stay_on_path';
  static const String completeStroke = 'complete_stroke';
}

class TraceResult {
  final bool accepted;

  /// Fraction of the target points reached by the trace (0..1).
  final double coverage;

  /// How close the drawn ink stays to the target (0..1, 1 = perfect).
  final double accuracy;

  /// Whether the trace follows the stroke order (start -> end).
  final bool directionOk;

  /// Null when accepted; otherwise one of the [TraceFeedback] keys.
  final String? feedbackKey;

  const TraceResult({
    required this.accepted,
    required this.coverage,
    required this.accuracy,
    required this.directionOk,
    this.feedbackKey,
  });

  @override
  String toString() => 'TraceResult(accepted: $accepted, '
      'coverage: ${coverage.toStringAsFixed(2)}, '
      'accuracy: ${accuracy.toStringAsFixed(2)}, directionOk: $directionOk, '
      'feedbackKey: $feedbackKey)';
}

class TraceEvaluator {
  final TraceDifficulty difficulty;

  /// Max distance between the first drawn point and the stroke start.
  final double startRadius;

  /// Minimum fraction of target points that must be covered.
  final double minCoverage;

  /// Minimum fraction of drawn on-path points that progress forward.
  final double minMonotonic;

  /// Maximum fraction of drawn points farther than 2x tolerance.
  final double maxOffPath;

  const TraceEvaluator({
    this.difficulty = TraceDifficulty.normal,
    this.startRadius = 0.12,
    this.minCoverage = 0.8,
    this.minMonotonic = 0.7,
    this.maxOffPath = 0.35,
  });

  static const double _targetSpacing = 0.02;
  static const double _drawnSpacing = 0.01;

  double get tolerance => difficulty.tolerance;

  TraceResult evaluate(List<P> drawn, Stroke target) {
    if (drawn.isEmpty || target.points.isEmpty) {
      return const TraceResult(
        accepted: false,
        coverage: 0,
        accuracy: 0,
        directionOk: false,
        feedbackKey: TraceFeedback.startHere,
      );
    }
    final tol = tolerance;
    final tgt = resample(target.points, _targetSpacing);
    // Resampling the child's ink makes the result independent of speed and of
    // the touch event rate.
    final ink = drawn.length == 1 ? drawn : resample(drawn, _drawnSpacing);

    // (b) coverage: target points that have ink nearby.
    var covered = 0;
    for (final t in tgt) {
      if (_distToPolyline(t, ink) <= tol) covered++;
    }
    final coverage = covered / tgt.length;

    // (d) off-path ink and accuracy.
    final dists = [for (final q in ink) _distToPolyline(q, tgt)];
    var off = 0;
    var accSum = 0.0;
    for (final d in dists) {
      if (d > 2 * tol) off++;
      accSum += (1 - d / (2 * tol)).clamp(0.0, 1.0);
    }
    final offRatio = off / ink.length;
    final accuracy = accSum / ink.length;

    // (c) direction: nearest target index of each on-path drawn point,
    // matched locally (so that loops and retraced parts of cursive letters are
    // followed correctly), then compared to the running maximum with a slack
    // that absorbs the wobble of a small finger.
    final directionOk = _directionOk(ink, dists, tgt, tol);

    // (a) start.
    final startOk = ink.first.distanceTo(tgt.first) <= startRadius;

    String? key;
    if (offRatio > maxOffPath) {
      key = TraceFeedback.stayOnPath;
    } else if (!directionOk) {
      key = TraceFeedback.followDirection;
    } else if (!startOk) {
      key = TraceFeedback.startHere;
    } else if (coverage < minCoverage) {
      key = TraceFeedback.completeStroke;
    }
    return TraceResult(
      accepted: key == null,
      coverage: coverage,
      accuracy: accuracy,
      directionOk: directionOk,
      feedbackKey: key,
    );
  }

  bool _directionOk(List<P> ink, List<double> dists, List<P> tgt, double tol) {
    final window = (0.3 / _targetSpacing).round();
    final slack = ((tol + 0.03) / _targetSpacing).round();
    int? prev;
    var runMax = -1;
    var good = 0, total = 0;
    for (var i = 0; i < ink.length; i++) {
      if (dists[i] > 2 * tol) continue;
      final q = ink[i];
      int idx;
      if (prev == null) {
        // The trace is expected to begin near the stroke start: look there
        // first (important for closed shapes like "o" where start == end).
        final headEnd = (startRadius / _targetSpacing).ceil();
        final head =
            _nearestIndex(q, tgt, 0, math.min(headEnd, tgt.length - 1));
        idx = q.distanceTo(tgt[head]) <= tol
            ? head
            : _nearestIndex(q, tgt, 0, tgt.length - 1);
      } else {
        var best = -1;
        var bestScore = double.infinity;
        final lo = math.max(0, prev - window);
        final hi = math.min(tgt.length - 1, prev + window);
        for (var j = lo; j <= hi; j++) {
          final d = q.distanceTo(tgt[j]);
          if (d > 2 * tol) continue;
          // Moving forward along the stroke is cheap, going back is costly:
          // at a cusp or a crossing the forward branch wins, and small
          // backward wobbles do not count as going the wrong way.
          final step = (j - prev) * _targetSpacing;
          final score = d + (step >= 0 ? 0.5 * step : -1.5 * step);
          if (score < bestScore) {
            bestScore = score;
            best = j;
          }
        }
        idx = best >= 0 ? best : _nearestIndex(q, tgt, 0, tgt.length - 1);
      }
      if (prev != null) {
        total++;
        if (idx >= runMax - slack) good++;
      }
      runMax = math.max(runMax, idx);
      prev = idx;
    }
    if (total < 3) return true;
    if (good / total < minMonotonic) return false;
    // Overall progression: the trace must end further along the stroke than
    // where it began (catches reversed short strokes, e.g. a crossbar).
    final onPath = [
      for (var i = 0; i < ink.length; i++)
        if (dists[i] <= 2 * tol) ink[i],
    ];
    final first = _nearestIndex(onPath.first, tgt, 0, tgt.length - 1);
    // For the last point, disambiguate closed shapes (start == end) with the
    // position reached by the tracker.
    final q = onPath.last;
    var last = prev!;
    var bestScore = double.infinity;
    for (var j = 0; j < tgt.length; j++) {
      final score =
          q.distanceTo(tgt[j]) + 0.5 * (j - prev).abs() * _targetSpacing;
      if (score < bestScore) {
        bestScore = score;
        last = j;
      }
    }
    return last >= first - slack;
  }

  static int _nearestIndex(P q, List<P> pts, int lo, int hi) {
    var best = lo;
    var bestD = double.infinity;
    for (var j = lo; j <= hi; j++) {
      final d = q.distanceTo(pts[j]);
      if (d < bestD - 1e-9) {
        bestD = d;
        best = j;
      }
    }
    return best;
  }

  static double _distToPolyline(P q, List<P> pts) {
    if (pts.length == 1) return q.distanceTo(pts.first);
    var best = double.infinity;
    for (var i = 1; i < pts.length; i++) {
      final d = _distToSegment(q, pts[i - 1], pts[i]);
      if (d < best) best = d;
    }
    return best;
  }

  static double _distToSegment(P q, P a, P b) {
    final abx = b.x - a.x, aby = b.y - a.y;
    final len2 = abx * abx + aby * aby;
    if (len2 == 0) return q.distanceTo(a);
    final t = (((q.x - a.x) * abx + (q.y - a.y) * aby) / len2).clamp(0.0, 1.0);
    return q.distanceTo(P(a.x + abx * t, a.y + aby * t));
  }
}

/// Convenience wrapper around [TraceEvaluator.evaluate].
TraceResult evaluateTrace(
  List<P> drawn,
  Stroke target, {
  TraceDifficulty difficulty = TraceDifficulty.normal,
}) =>
    TraceEvaluator(difficulty: difficulty).evaluate(drawn, target);
