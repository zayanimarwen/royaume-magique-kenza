// Letter stroke data for the tracing module ("Le Royaume Magique de Kenza").
//
// Pure Dart: no Flutter import, so it can be unit-tested and reused anywhere.
//
// Coordinate system (normalized square box):
//   x: 0 (left) .. 1 (right)
//   y: 0 (top)  .. 1 (bottom)
//   ascender line   y = 0.10 (also the top of capitals)
//   x-height line   y = 0.45
//   baseline        y = 0.75 (also the bottom of capitals)
//   descender line  y = 0.95
//
// Source assumptions (hand-modelled, NOT extracted from a font):
// * Order and direction follow the usual French grande section / CP practice
//   as described in the Eduscol resources ("Graphisme et ecriture", modele
//   d'ecriture cursive 2013) and common classroom tracing sheets:
//   - vertical strokes are drawn first and top-to-bottom, horizontal strokes
//     left-to-right, the overall order goes from top-left;
//   - round letters (o, a, c, d, g, q, e and capital C, G, O, Q, S) are drawn
//     counterclockwise, starting at "2 o'clock" (top-right of the round);
//   - script "a", "d", "g", "q" = a c-shaped round first, then the stem on the
//     right; "b", "p" = stem first, then the belly (clockwise).
// * Capitals ("capitale d'imprimerie", baton) span y 0.10 .. 0.75.
// * Script ("script" / lowercase print, Andika-like) letters sit in the
//   x-height band 0.45 .. 0.75; b d f h k l t ascend, g j p q y descend.
// * Cursive follows the spirit of the French school model: every letter is a
//   single joined stroke with an entry stroke ("attaque") rising from the
//   baseline and an exit stroke ("sortie"), loops on b f h k l (and e), lower
//   loops on f g j q y z. Exception: the round letters a c d g o q start at
//   the top-right of the round ("2 o'clock") without a baseline attack, as on
//   usual GS tracing sheets (in a word that attack is the link coming from
//   the previous letter); they keep their exit stroke. Dots and crossings (i, j, t, x) are separate final
//   strokes. Cursive f uses the loop form (no crossbar) as in the 2013 model.
//   Shapes are simplified approximations and must be checked by a teacher,
//   hence [cursiveNeedsTeacherReview].
// * Accents are out of scope.
//
// Every stroke is resampled to evenly spaced points (spacing [kStrokeSpacing])
// so that evaluation and animation can rely on uniform density.

import 'dart:math' as math;

/// The cursive shapes are hand-made approximations of the French school model.
const bool cursiveNeedsTeacherReview = true;

/// Letters available for tracing.
const String tracingAlphabet = 'abcdefghijklmnopqrstuvwxyz';

/// Reference lines of the writing box (normalized coordinates).
const double kAscenderY = 0.10;
const double kXHeightY = 0.45;
const double kBaselineY = 0.75;
const double kDescenderY = 0.95;

/// Distance between consecutive points of a resampled stroke.
const double kStrokeSpacing = 0.015;

/// The three writing styles taught in grande section.
enum LetterStyle { capitale, script, cursive }

/// A point in the normalized letter box.
class P {
  final double x, y;
  const P(this.x, this.y);

  P operator +(P o) => P(x + o.x, y + o.y);
  P operator -(P o) => P(x - o.x, y - o.y);
  P operator *(double k) => P(x * k, y * k);

  double distanceTo(P o) {
    final dx = x - o.x, dy = y - o.y;
    return math.sqrt(dx * dx + dy * dy);
  }

  @override
  bool operator ==(Object other) => other is P && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'P(${x.toStringAsFixed(3)}, ${y.toStringAsFixed(3)})';
}

/// One stroke = one continuous movement of the pencil, as an ordered polyline.
class Stroke {
  final List<P> points;
  const Stroke(this.points);

  P get start => points.first;
  P get end => points.last;

  /// Total length of the polyline.
  double get length {
    var l = 0.0;
    for (var i = 1; i < points.length; i++) {
      l += points[i - 1].distanceTo(points[i]);
    }
    return l;
  }

  /// True for a dot (i, j): a very short stroke, traced with a tap.
  bool get isDot => length < 0.03;
}

// ---------------------------------------------------------------------------
// Geometry helpers
// ---------------------------------------------------------------------------

/// Straight segment, densified.
List<P> line(double x1, double y1, double x2, double y2) {
  final a = P(x1, y1), b = P(x2, y2);
  final n = math.max(1, (a.distanceTo(b) / 0.01).ceil());
  return [for (var i = 0; i <= n; i++) a + (b - a) * (i / n)];
}

/// Polyline through the given corner points (straight segments).
List<P> poly(List<double> xy) {
  final out = <P>[];
  for (var i = 0; i + 3 < xy.length; i += 2) {
    final seg = line(xy[i], xy[i + 1], xy[i + 2], xy[i + 3]);
    out.addAll(out.isEmpty ? seg : seg.skip(1));
  }
  return out;
}

/// Elliptic arc. Angles in degrees, measured like on a clock face seen by the
/// child: 0 = 3 o'clock, 90 = 12 o'clock, 180 = 9 o'clock, 270 = 6 o'clock.
/// [clockwise] gives the visual direction of travel from [startDeg] to
/// [endDeg]; a full turn is obtained with endDeg = startDeg +/- 360.
List<P> arc(double cx, double cy, double r, double startDeg, double endDeg, {bool clockwise = false, double? ry}) {
  final rY = ry ?? r;
  var sweep = clockwise ? startDeg - endDeg : endDeg - startDeg;
  while (sweep <= 0) {
    sweep += 360;
  }
  while (sweep > 360) {
    sweep -= 360;
  }
  final n = math.max(8, (sweep / 3).ceil());
  final out = <P>[];
  for (var i = 0; i <= n; i++) {
    final deg = startDeg + (clockwise ? -1 : 1) * sweep * i / n;
    final t = deg * math.pi / 180;
    out.add(P(cx + r * math.cos(t), cy - rY * math.sin(t)));
  }
  return out;
}

/// Cubic Bezier curve, densified.
List<P> bezier(P p0, P p1, P p2, P p3, {int n = 40}) {
  return [
    for (var i = 0; i <= n; i++)
      () {
        final t = i / n, u = 1 - t;
        return p0 * (u * u * u) + p1 * (3 * u * u * t) + p2 * (3 * u * t * t) + p3 * (t * t * t);
      }(),
  ];
}

/// Smooth curve through waypoints given as a flat list x0,y0,x1,y1...
/// (centripetal Catmull-Rom, no overshoot loops).
List<P> spline(List<double> xy) {
  final pts = [for (var i = 0; i + 1 < xy.length; i += 2) P(xy[i], xy[i + 1])];
  if (pts.length < 3) return poly(xy);
  final ext = [pts.first * 2 - pts[1], ...pts, pts.last * 2 - pts[pts.length - 2]];
  final out = <P>[];
  for (var i = 1; i < ext.length - 2; i++) {
    final p0 = ext[i - 1], p1 = ext[i], p2 = ext[i + 1], p3 = ext[i + 2];
    double tj(double ti, P a, P b) => ti + math.pow(math.max(a.distanceTo(b), 1e-6), 0.5).toDouble();
    const t0 = 0.0;
    final t1 = tj(t0, p0, p1), t2 = tj(t1, p1, p2), t3 = tj(t2, p2, p3);
    final n = math.max(6, (p1.distanceTo(p2) / 0.005).ceil());
    for (var k = (out.isEmpty ? 0 : 1); k <= n; k++) {
      final t = t1 + (t2 - t1) * k / n;
      final a1 = p0 * ((t1 - t) / (t1 - t0)) + p1 * ((t - t0) / (t1 - t0));
      final a2 = p1 * ((t2 - t) / (t2 - t1)) + p2 * ((t - t1) / (t2 - t1));
      final a3 = p2 * ((t3 - t) / (t3 - t2)) + p3 * ((t - t2) / (t3 - t2));
      final b1 = a1 * ((t2 - t) / (t2 - t0)) + a2 * ((t - t0) / (t2 - t0));
      final b2 = a2 * ((t3 - t) / (t3 - t1)) + a3 * ((t - t1) / (t3 - t1));
      out.add(b1 * ((t2 - t) / (t2 - t1)) + b2 * ((t - t1) / (t2 - t1)));
    }
  }
  return out;
}

/// Resamples a polyline at a constant spacing (keeps first and last points).
List<P> resample(List<P> pts, double spacing) {
  if (pts.length < 2) return List.of(pts);
  final out = <P>[pts.first];
  var carry = 0.0;
  for (var i = 1; i < pts.length; i++) {
    final a = pts[i - 1], b = pts[i];
    final d = a.distanceTo(b);
    if (d == 0) continue;
    var pos = spacing - carry;
    while (pos <= d) {
      out.add(a + (b - a) * (pos / d));
      pos += spacing;
    }
    carry = d - (pos - spacing);
  }
  if (out.last.distanceTo(pts.last) > spacing * 0.25) {
    out.add(pts.last);
  } else {
    out[out.length - 1] = pts.last;
  }
  if (out.length == 1) out.add(pts.last);
  return out;
}

/// Builds a stroke from consecutive pieces (each piece starts where the
/// previous ended, which allows sharp cusps between pieces).
Stroke stroke(List<List<P>> pieces) {
  final all = <P>[];
  for (final piece in pieces) {
    if (piece.isEmpty) continue;
    if (all.isNotEmpty && all.last.distanceTo(piece.first) < 1e-9) {
      all.addAll(piece.skip(1));
    } else {
      all.addAll(piece);
    }
  }
  return Stroke(List.unmodifiable(resample(all, kStrokeSpacing)));
}

/// A dot (i, j): a tiny stroke the child traces with a tap.
Stroke dot(double x, double y) => Stroke(List.unmodifiable([P(x, y - 0.006), P(x, y + 0.006)]));

// ---------------------------------------------------------------------------
// Public API
// ---------------------------------------------------------------------------

final Map<String, List<Stroke>> _cache = {};

/// Ordered strokes of [letter] (one of [tracingAlphabet], case-insensitive)
/// in the given [style]. Throws [ArgumentError] for unsupported characters.
List<Stroke> strokesFor(String letter, LetterStyle style) {
  final l = letter.toLowerCase();
  if (l.length != 1 || !tracingAlphabet.contains(l)) {
    throw ArgumentError.value(letter, 'letter', 'unsupported letter');
  }
  return _cache.putIfAbsent('${style.name}:$l', () {
    final s = switch (style) {
      LetterStyle.capitale => _capitale(l),
      LetterStyle.script => _script(l),
      LetterStyle.cursive => _cursive(l),
    };
    return List.unmodifiable(s);
  });
}

// ---------------------------------------------------------------------------
// Capitals (capitale d'imprimerie), 0.10 .. 0.75
// ---------------------------------------------------------------------------

const double _t = 0.10, _b = 0.75, _m = 0.425;

List<Stroke> _capitale(String l) {
  switch (l) {
    case 'a':
      return [
        stroke([line(0.5, _t, 0.24, _b)]),
        stroke([line(0.5, _t, 0.76, _b)]),
        stroke([line(0.34, 0.53, 0.66, 0.53)]),
      ];
    case 'b':
      return [
        stroke([line(0.3, _t, 0.3, _b)]),
        stroke([line(0.3, _t, 0.5, _t), arc(0.5, 0.2625, 0.1625, 90, 270, clockwise: true), line(0.5, _m, 0.3, _m)]),
        stroke([line(0.3, _m, 0.52, _m), arc(0.52, 0.5875, 0.1625, 90, 270, clockwise: true), line(0.52, _b, 0.3, _b)]),
      ];
    case 'c':
      return [
        stroke([arc(0.53, _m, 0.27, 45, 315, ry: 0.325)]),
      ];
    case 'd':
      return [
        stroke([line(0.28, _t, 0.28, _b)]),
        stroke([
          line(0.28, _t, 0.42, _t),
          arc(0.42, _m, 0.3, 90, 270, clockwise: true, ry: 0.325),
          line(0.42, _b, 0.28, _b),
        ]),
      ];
    case 'e':
      return [
        stroke([line(0.32, _t, 0.32, _b)]),
        stroke([line(0.32, _t, 0.7, _t)]),
        stroke([line(0.32, _m, 0.62, _m)]),
        stroke([line(0.32, _b, 0.7, _b)]),
      ];
    case 'f':
      return [
        stroke([line(0.34, _t, 0.34, _b)]),
        stroke([line(0.34, _t, 0.72, _t)]),
        stroke([line(0.34, _m, 0.64, _m)]),
      ];
    case 'g':
      return [
        stroke([
          arc(0.52, _m, 0.28, 45, 355, ry: 0.325),
          line(0.52 + 0.28 * math.cos(-5 * math.pi / 180), _m + 0.325 * math.sin(5 * math.pi / 180), 0.58, 0.455),
        ]),
      ];
    case 'h':
      return [
        stroke([line(0.28, _t, 0.28, _b)]),
        stroke([line(0.72, _t, 0.72, _b)]),
        stroke([line(0.28, _m, 0.72, _m)]),
      ];
    case 'i':
      return [
        stroke([line(0.5, _t, 0.5, _b)]),
      ];
    case 'j':
      return [
        stroke([line(0.62, _t, 0.62, 0.58), arc(0.45, 0.58, 0.17, 0, 180, clockwise: true)]),
      ];
    case 'k':
      return [
        stroke([line(0.3, _t, 0.3, _b)]),
        stroke([
          poly([0.72, _t, 0.32, 0.45, 0.74, _b]),
        ]),
      ];
    case 'l':
      return [
        stroke([
          poly([0.33, _t, 0.33, _b, 0.7, _b]),
        ]),
      ];
    case 'm':
      return [
        stroke([line(0.2, _t, 0.2, _b)]),
        stroke([
          poly([0.2, _t, 0.5, 0.56, 0.8, _t, 0.8, _b]),
        ]),
      ];
    case 'n':
      return [
        stroke([line(0.27, _t, 0.27, _b)]),
        stroke([line(0.27, _t, 0.73, _b)]),
        stroke([line(0.73, _t, 0.73, _b)]),
      ];
    case 'o':
      return [
        stroke([arc(0.5, _m, 0.29, 80, 440, ry: 0.325)]),
      ];
    case 'p':
      return [
        stroke([line(0.3, _t, 0.3, _b)]),
        stroke([line(0.3, _t, 0.52, _t), arc(0.52, 0.27, 0.17, 90, 270, clockwise: true), line(0.52, 0.44, 0.3, 0.44)]),
      ];
    case 'q':
      return [
        stroke([arc(0.5, _m, 0.29, 80, 440, ry: 0.325)]),
        stroke([line(0.56, 0.58, 0.8, 0.78)]),
      ];
    case 'r':
      return [
        stroke([line(0.3, _t, 0.3, _b)]),
        stroke([line(0.3, _t, 0.52, _t), arc(0.52, 0.27, 0.17, 90, 270, clockwise: true), line(0.52, 0.44, 0.3, 0.44)]),
        stroke([line(0.44, 0.44, 0.72, _b)]),
      ];
    case 's':
      return [
        stroke([
          arc(0.5, 0.2625, 0.21, 30, 270, ry: 0.1625),
          arc(0.5, 0.5875, 0.23, 90, 210, clockwise: true, ry: 0.1625),
        ]),
      ];
    case 't':
      return [
        stroke([line(0.5, _t, 0.5, _b)]),
        stroke([line(0.22, _t, 0.78, _t)]),
      ];
    case 'u':
      return [
        stroke([line(0.27, _t, 0.27, 0.53), arc(0.5, 0.53, 0.23, 180, 360, ry: 0.22), line(0.73, 0.53, 0.73, _t)]),
      ];
    case 'v':
      return [
        stroke([
          poly([0.22, _t, 0.5, _b, 0.78, _t]),
        ]),
      ];
    case 'w':
      return [
        stroke([
          poly([0.12, _t, 0.31, _b, 0.5, 0.3, 0.69, _b, 0.88, _t]),
        ]),
      ];
    case 'x':
      return [
        stroke([line(0.25, _t, 0.75, _b)]),
        stroke([line(0.75, _t, 0.25, _b)]),
      ];
    case 'y':
      return [
        stroke([line(0.24, _t, 0.5, 0.43)]),
        stroke([
          poly([0.76, _t, 0.5, 0.43, 0.5, _b]),
        ]),
      ];
    case 'z':
      return [
        stroke([
          poly([0.25, _t, 0.75, _t, 0.25, _b, 0.75, _b]),
        ]),
      ];
  }
  throw ArgumentError(l);
}

// ---------------------------------------------------------------------------
// Script (lowercase print): x-height 0.45 .. 0.75
// ---------------------------------------------------------------------------

const double _x = 0.45, _bl = 0.75, _d = 0.95;

/// Round of a, d, g, q: c-shaped, counterclockwise from top-right, closing
/// on the right where the stem will be drawn.
List<P> _round(double cx) => arc(cx, 0.6, 0.14, 50, 370, ry: 0.15);

List<Stroke> _script(String l) {
  switch (l) {
    case 'a':
      return [
        stroke([_round(0.46)]),
        stroke([line(0.6, _x, 0.6, _bl)]),
      ];
    case 'b':
      return [
        stroke([line(0.36, 0.1, 0.36, _bl)]),
        stroke([arc(0.5, 0.6, 0.14, 165, -180, clockwise: true, ry: 0.15)]),
      ];
    case 'c':
      return [
        stroke([arc(0.5, 0.6, 0.15, 45, 315, ry: 0.15)]),
      ];
    case 'd':
      return [
        stroke([_round(0.46)]),
        stroke([line(0.6, 0.1, 0.6, _bl)]),
      ];
    case 'e':
      return [
        stroke([line(0.35, 0.6, 0.65, 0.6), arc(0.5, 0.6, 0.15, 0, 310, ry: 0.15)]),
      ];
    case 'f':
      return [
        stroke([arc(0.56, 0.21, 0.11, 30, 180, ry: 0.11), line(0.45, 0.21, 0.45, _bl)]),
        stroke([line(0.32, _x, 0.6, _x)]),
      ];
    case 'g':
      return [
        stroke([_round(0.46)]),
        stroke([line(0.6, _x, 0.6, 0.85), arc(0.46, 0.85, 0.14, 0, 160, clockwise: true, ry: 0.1)]),
      ];
    case 'h':
      return [
        stroke([line(0.36, 0.1, 0.36, _bl)]),
        stroke([arc(0.5, 0.6, 0.14, 180, 0, clockwise: true, ry: 0.14), line(0.64, 0.6, 0.64, _bl)]),
      ];
    case 'i':
      return [
        stroke([line(0.5, _x, 0.5, _bl)]),
        dot(0.5, 0.33),
      ];
    case 'j':
      return [
        stroke([line(0.56, _x, 0.56, 0.85), arc(0.44, 0.85, 0.12, 0, 170, clockwise: true, ry: 0.1)]),
        dot(0.56, 0.33),
      ];
    case 'k':
      return [
        stroke([line(0.36, 0.1, 0.36, _bl)]),
        stroke([
          poly([0.64, _x, 0.38, 0.61, 0.66, _bl]),
        ]),
      ];
    case 'l':
      return [
        stroke([line(0.5, 0.1, 0.5, _bl)]),
      ];
    case 'm':
      return [
        stroke([line(0.26, _x, 0.26, _bl)]),
        stroke([arc(0.37, 0.58, 0.11, 180, 0, clockwise: true, ry: 0.13), line(0.48, 0.58, 0.48, _bl)]),
        stroke([arc(0.59, 0.58, 0.11, 180, 0, clockwise: true, ry: 0.13), line(0.7, 0.58, 0.7, _bl)]),
      ];
    case 'n':
      return [
        stroke([line(0.36, _x, 0.36, _bl)]),
        stroke([arc(0.5, 0.59, 0.14, 180, 0, clockwise: true, ry: 0.14), line(0.64, 0.59, 0.64, _bl)]),
      ];
    case 'o':
      return [
        stroke([arc(0.5, 0.6, 0.15, 60, 420, ry: 0.15)]),
      ];
    case 'p':
      return [
        stroke([line(0.36, _x, 0.36, _d)]),
        stroke([arc(0.5, 0.6, 0.14, 165, -180, clockwise: true, ry: 0.15)]),
      ];
    case 'q':
      return [
        stroke([_round(0.46)]),
        stroke([line(0.6, _x, 0.6, _d)]),
      ];
    case 'r':
      return [
        stroke([line(0.4, _x, 0.4, _bl)]),
        stroke([arc(0.54, 0.6, 0.14, 180, 40, clockwise: true, ry: 0.14)]),
      ];
    case 's':
      return [
        stroke([arc(0.5, 0.525, 0.12, 35, 270, ry: 0.075), arc(0.5, 0.675, 0.13, 90, 215, clockwise: true, ry: 0.075)]),
      ];
    case 't':
      return [
        stroke([line(0.45, 0.2, 0.45, 0.67), arc(0.53, 0.67, 0.08, 180, 320, ry: 0.08)]),
        stroke([line(0.32, _x, 0.6, _x)]),
      ];
    case 'u':
      return [
        stroke([line(0.36, _x, 0.36, 0.61), arc(0.5, 0.61, 0.14, 180, 360, ry: 0.14), line(0.64, 0.61, 0.64, _x)]),
        stroke([line(0.64, _x, 0.64, _bl)]),
      ];
    case 'v':
      return [
        stroke([
          poly([0.32, _x, 0.5, _bl, 0.68, _x]),
        ]),
      ];
    case 'w':
      return [
        stroke([
          poly([0.2, _x, 0.35, _bl, 0.5, 0.5, 0.65, _bl, 0.8, _x]),
        ]),
      ];
    case 'x':
      return [
        stroke([line(0.33, _x, 0.67, _bl)]),
        stroke([line(0.67, _x, 0.33, _bl)]),
      ];
    case 'y':
      return [
        stroke([line(0.33, _x, 0.5, _bl)]),
        stroke([line(0.67, _x, 0.38, _d)]),
      ];
    case 'z':
      return [
        stroke([
          poly([0.33, _x, 0.67, _x, 0.33, _bl, 0.67, _bl]),
        ]),
      ];
  }
  throw ArgumentError(l);
}

// ---------------------------------------------------------------------------
// Cursive (French school model, simplified): one joined stroke per letter,
// entry from the baseline on the left and exit stroke on the right.
// ---------------------------------------------------------------------------

/// Start of the cursive round letters (a, d, g, o, q): like the script round,
/// they begin at "2 o'clock" and turn counterclockwise. In isolated form there
/// is no baseline attack for these letters (in a word, the link from the
/// previous letter arrives at this very point); ends at the bottom-right.
const List<double> _roundStart = [
  0.57,
  0.5,
  0.52,
  0.46,
  0.42,
  0.46,
  0.34,
  0.53,
  0.32,
  0.65,
  0.39,
  0.74,
  0.49,
  0.74,
  0.57,
  0.64,
];

/// Entry stroke ("attaque") from the baseline up to (x, y).
List<double> _entry(double x, double y) => [0.1, 0.75, 0.1 + (x - 0.1) * 0.45, 0.75 - (0.75 - y) * 0.25, x, y];

/// Low exit stroke ("sortie") from a point near the baseline.
List<double> _exitLow(double x) => [x, 0.72, x + 0.08, 0.75, 0.22 + x, 0.70, 0.9, 0.6];

List<Stroke> _cursive(String l) {
  switch (l) {
    case 'a':
      return [
        stroke([
          spline([..._roundStart, 0.6, 0.45]),
          spline([0.6, 0.45, 0.59, 0.65, ..._exitLow(0.6)]),
        ]),
      ];
    case 'b':
      return [
        stroke([
          spline([
            0.1,
            0.75,
            0.25,
            0.65,
            0.38,
            0.4,
            0.42,
            0.2,
            0.37,
            0.1,
            0.31,
            0.16,
            0.3,
            0.4,
            0.31,
            0.65,
            0.37,
            0.75,
            0.5,
            0.72,
            0.58,
            0.6,
            0.55,
            0.47,
            0.49,
            0.48,
            0.51,
            0.53,
            0.6,
            0.51,
            0.75,
            0.46,
            0.9,
            0.45,
          ]),
        ]),
      ];
    case 'c':
      return [
        stroke([
          spline([
            0.57,
            0.5,
            0.52,
            0.46,
            0.42,
            0.46,
            0.34,
            0.53,
            0.32,
            0.65,
            0.39,
            0.74,
            0.5,
            0.755,
            0.62,
            0.73,
            0.75,
            0.68,
            0.9,
            0.6,
          ]),
        ]),
      ];
    case 'd':
      return [
        stroke([
          spline([..._roundStart, 0.6, 0.45, 0.6, 0.1]),
          spline([0.6, 0.1, 0.59, 0.45, 0.59, 0.65, ..._exitLow(0.6)]),
        ]),
      ];
    case 'e':
      return [
        stroke([
          spline([
            0.1,
            0.75,
            0.3,
            0.7,
            0.48,
            0.6,
            0.54,
            0.5,
            0.48,
            0.45,
            0.4,
            0.5,
            0.37,
            0.62,
            0.43,
            0.73,
            0.55,
            0.75,
            0.7,
            0.7,
            0.9,
            0.6,
          ]),
        ]),
      ];
    case 'f':
      return [
        stroke([
          spline([
            0.1,
            0.75,
            0.27,
            0.62,
            0.42,
            0.38,
            0.47,
            0.2,
            0.42,
            0.1,
            0.36,
            0.18,
            0.37,
            0.45,
            0.38,
            0.75,
            0.38,
            0.88,
            0.42,
            0.95,
            0.48,
            0.88,
            0.45,
            0.78,
            0.4,
            0.74,
            0.55,
            0.73,
            0.72,
            0.68,
            0.9,
            0.6,
          ]),
        ]),
      ];
    case 'g':
      return [
        stroke([
          spline([..._roundStart, 0.6, 0.45]),
          spline([0.6, 0.45, 0.6, 0.7, 0.59, 0.88, 0.52, 0.95, 0.45, 0.9, 0.5, 0.8, 0.62, 0.73, 0.75, 0.67, 0.9, 0.6]),
        ]),
      ];
    case 'h':
      return [
        stroke([
          spline([0.1, 0.75, 0.25, 0.65, 0.38, 0.4, 0.42, 0.2, 0.37, 0.1, 0.31, 0.16, 0.3, 0.4, 0.3, 0.75]),
          spline([0.3, 0.75, 0.33, 0.58, 0.42, 0.47, 0.5, 0.46, 0.55, 0.54, 0.55, 0.65, ..._exitLow(0.56)]),
        ]),
      ];
    case 'i':
      return [
        stroke([
          spline([..._entry(0.45, 0.45)]),
          spline([0.45, 0.45, 0.45, 0.62, ..._exitLow(0.46)]),
        ]),
        dot(0.45, 0.33),
      ];
    case 'j':
      return [
        stroke([
          spline([..._entry(0.5, 0.45)]),
          spline([0.5, 0.45, 0.5, 0.7, 0.49, 0.88, 0.43, 0.95, 0.36, 0.9, 0.41, 0.8, 0.55, 0.72, 0.72, 0.66, 0.9, 0.6]),
        ]),
        dot(0.5, 0.33),
      ];
    case 'k':
      return [
        stroke([
          spline([0.1, 0.75, 0.25, 0.65, 0.38, 0.4, 0.42, 0.2, 0.37, 0.1, 0.31, 0.16, 0.3, 0.4, 0.3, 0.75]),
          spline([0.3, 0.75, 0.33, 0.58, 0.43, 0.47, 0.53, 0.46, 0.55, 0.53, 0.47, 0.6, 0.38, 0.6]),
          spline([0.38, 0.6, 0.48, 0.63, 0.54, 0.7, ..._exitLow(0.56)]),
        ]),
      ];
    case 'l':
      return [
        stroke([
          spline([
            0.1,
            0.75,
            0.27,
            0.64,
            0.41,
            0.4,
            0.46,
            0.2,
            0.41,
            0.1,
            0.35,
            0.16,
            0.35,
            0.4,
            0.37,
            0.65,
            0.44,
            0.74,
            0.58,
            0.73,
            0.74,
            0.67,
            0.9,
            0.6,
          ]),
        ]),
      ];
    case 'm':
      return [
        stroke([
          spline([0.1, 0.75, 0.16, 0.6, 0.22, 0.48, 0.28, 0.46, 0.31, 0.55, 0.31, 0.75]),
          spline([0.31, 0.75, 0.33, 0.56, 0.4, 0.46, 0.46, 0.47, 0.48, 0.56, 0.48, 0.75]),
          spline([0.48, 0.75, 0.5, 0.56, 0.57, 0.46, 0.63, 0.47, 0.65, 0.56, 0.65, 0.68, ..._exitLow(0.66)]),
        ]),
      ];
    case 'n':
      return [
        stroke([
          spline([0.1, 0.75, 0.18, 0.6, 0.25, 0.48, 0.32, 0.46, 0.36, 0.55, 0.36, 0.75]),
          spline([0.36, 0.75, 0.38, 0.56, 0.46, 0.46, 0.53, 0.47, 0.56, 0.56, 0.56, 0.68, ..._exitLow(0.57)]),
        ]),
      ];
    case 'o':
      return [
        stroke([
          spline([..._roundStart, 0.6, 0.55, 0.56, 0.46, 0.52, 0.5, 0.57, 0.52, 0.72, 0.47, 0.9, 0.45]),
        ]),
      ];
    case 'p':
      return [
        stroke([
          spline([..._entry(0.36, 0.45)]),
          spline([0.36, 0.45, 0.36, 0.7, 0.36, 0.95]),
          spline([0.36, 0.95, 0.36, 0.7, 0.38, 0.56, 0.47, 0.46, 0.57, 0.5, 0.6, 0.62, 0.53, 0.73, 0.4, 0.72]),
          spline([0.4, 0.72, 0.52, 0.76, 0.7, 0.7, 0.9, 0.6]),
        ]),
      ];
    case 'q':
      return [
        stroke([
          spline([..._roundStart, 0.6, 0.45]),
          spline([0.6, 0.45, 0.6, 0.7, 0.6, 0.86, 0.64, 0.94, 0.7, 0.9, 0.69, 0.81, 0.6, 0.75]),
          spline([0.6, 0.75, 0.7, 0.73, 0.8, 0.67, 0.9, 0.6]),
        ]),
      ];
    case 'r':
      return [
        stroke([
          spline([..._entry(0.38, 0.44)]),
          spline([0.38, 0.44, 0.35, 0.495, 0.39, 0.52, 0.44, 0.495, 0.49, 0.48]),
          spline([0.49, 0.48, 0.49, 0.6, 0.49, 0.68, ..._exitLow(0.5)]),
        ]),
      ];
    case 's':
      return [
        stroke([
          spline([..._entry(0.42, 0.44)]),
          spline([0.42, 0.44, 0.48, 0.55, 0.53, 0.65, 0.48, 0.74, 0.39, 0.74, 0.36, 0.7]),
          spline([0.36, 0.7, 0.45, 0.75, 0.62, 0.73, 0.76, 0.67, 0.9, 0.6]),
        ]),
      ];
    case 't':
      return [
        stroke([
          spline([..._entry(0.42, 0.22)]),
          spline([0.42, 0.22, 0.42, 0.5, 0.42, 0.66, ..._exitLow(0.43)]),
        ]),
        stroke([line(0.3, _x, 0.58, _x)]),
      ];
    case 'u':
      return [
        stroke([
          spline([..._entry(0.28, 0.45)]),
          spline([0.28, 0.45, 0.28, 0.62, 0.32, 0.72, 0.4, 0.75, 0.5, 0.7, 0.56, 0.58, 0.57, 0.45]),
          spline([0.57, 0.45, 0.57, 0.62, ..._exitLow(0.58)]),
        ]),
      ];
    case 'v':
      return [
        stroke([
          spline([
            0.1,
            0.75,
            0.17,
            0.58,
            0.24,
            0.47,
            0.31,
            0.47,
            0.35,
            0.56,
            0.4,
            0.7,
            0.45,
            0.75,
            0.52,
            0.68,
            0.57,
            0.55,
            0.56,
            0.46,
            0.52,
            0.5,
            0.57,
            0.52,
            0.72,
            0.47,
            0.9,
            0.45,
          ]),
        ]),
      ];
    case 'w':
      return [
        stroke([
          spline([
            0.08,
            0.75,
            0.13,
            0.58,
            0.19,
            0.47,
            0.25,
            0.47,
            0.28,
            0.56,
            0.31,
            0.7,
            0.35,
            0.75,
            0.41,
            0.69,
            0.45,
            0.55,
            0.46,
            0.46,
          ]),
          spline([
            0.46,
            0.46,
            0.48,
            0.6,
            0.51,
            0.72,
            0.55,
            0.75,
            0.61,
            0.69,
            0.65,
            0.55,
            0.64,
            0.46,
            0.6,
            0.5,
            0.65,
            0.52,
            0.77,
            0.47,
            0.92,
            0.45,
          ]),
        ]),
      ];
    case 'x':
      return [
        stroke([
          spline([
            0.1,
            0.75,
            0.2,
            0.58,
            0.28,
            0.47,
            0.35,
            0.46,
            0.41,
            0.53,
            0.47,
            0.68,
            0.54,
            0.75,
            0.66,
            0.73,
            0.78,
            0.67,
            0.9,
            0.6,
          ]),
        ]),
        stroke([line(0.58, 0.46, 0.33, 0.74)]),
      ];
    case 'y':
      return [
        stroke([
          spline([..._entry(0.28, 0.45)]),
          spline([0.28, 0.45, 0.28, 0.62, 0.32, 0.72, 0.4, 0.75, 0.5, 0.7, 0.56, 0.58, 0.57, 0.45]),
          spline([0.57, 0.45, 0.57, 0.7, 0.56, 0.88, 0.5, 0.95, 0.43, 0.9, 0.48, 0.8, 0.6, 0.73, 0.75, 0.67, 0.9, 0.6]),
        ]),
      ];
    case 'z':
      return [
        stroke([
          spline([0.1, 0.75, 0.2, 0.56, 0.28, 0.47, 0.38, 0.45, 0.5, 0.47, 0.54, 0.55, 0.47, 0.66, 0.4, 0.7]),
          spline([
            0.4,
            0.7,
            0.5,
            0.72,
            0.55,
            0.8,
            0.52,
            0.91,
            0.45,
            0.95,
            0.4,
            0.9,
            0.45,
            0.8,
            0.6,
            0.72,
            0.75,
            0.66,
            0.9,
            0.6,
          ]),
        ]),
      ];
  }
  throw ArgumentError(l);
}
