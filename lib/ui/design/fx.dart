/// Effets visuels de réussite et d'encouragement.
///
/// - [MagicBurst] : gerbe d'étoiles, de confettis légers et de poussière
///   magique, jouée une fois à chaque changement de [MagicBurst.trigger].
/// - Style [BurstStyle.gentle] pour une erreur : quelques petits nuages
///   et cœurs qui montent doucement. Jamais de rouge, de secousse ni de croix.
/// - Animations réduites : une seule lueur douce, sans particules.
library;

import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import 'fairy.dart';

enum BurstStyle { celebrate, gentle, reward }

class MagicBurst extends StatefulWidget {
  const MagicBurst({
    super.key,
    required this.trigger,
    this.style = BurstStyle.celebrate,
    this.reduced = false,
    this.origin = const Alignment(0, -0.1),
  });

  /// Chaque nouvelle valeur relance l'effet (0 = rien).
  final int trigger;
  final BurstStyle style;
  final bool reduced;
  final Alignment origin;

  @override
  State<MagicBurst> createState() => _MagicBurstState();
}

class _Particle {
  _Particle(this.kind, this.color, this.angle, this.speed, this.size, this.spin, this.delay);
  final int kind; // 0 étoile, 1 confetti, 2 poussière, 3 cœur, 4 nuage
  final Color color;
  final double angle, speed, size, spin, delay;
}

class _MagicBurstState extends State<MagicBurst> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final ValueNotifier<double> _t = ValueNotifier(-1);
  List<_Particle> _parts = const [];
  Duration? _start;
  int _seed = 1;

  double get _length => switch (widget.style) {
    BurstStyle.celebrate => 1.4,
    BurstStyle.reward => 2.6,
    BurstStyle.gentle => 1.6,
  };

  @override
  void initState() {
    super.initState();
    if (widget.trigger != 0) _fire();
  }

  @override
  void didUpdateWidget(MagicBurst old) {
    super.didUpdateWidget(old);
    if (widget.trigger != old.trigger && widget.trigger != 0) _fire();
  }

  void _fire() {
    _seed++;
    final rnd = math.Random(_seed * 7919);
    _parts = widget.reduced ? const [] : _make(rnd);
    _start = null;
    _t.value = 0;
    if (!_ticker.isActive) _ticker.start();
  }

  List<_Particle> _make(math.Random rnd) {
    const palette = [Fairy.or, Fairy.rose, Fairy.lavande, Fairy.turquoise, Fairy.ciel, Fairy.vert];
    final out = <_Particle>[];
    switch (widget.style) {
      case BurstStyle.gentle:
        for (var i = 0; i < 9; i++) {
          out.add(
            _Particle(
              i.isEven ? 4 : 3,
              i.isEven ? Colors.white : Fairy.rose,
              -math.pi / 2 + (rnd.nextDouble() - 0.5) * 1.4,
              0.12 + rnd.nextDouble() * 0.10,
              10 + rnd.nextDouble() * 10,
              0,
              rnd.nextDouble() * 0.3,
            ),
          );
        }
      case BurstStyle.celebrate:
      case BurstStyle.reward:
        final n = widget.style == BurstStyle.reward ? 70 : 38;
        for (var i = 0; i < n; i++) {
          final kind = i % 5 == 0 ? 0 : (i % 3 == 0 ? 2 : 1);
          out.add(
            _Particle(
              kind,
              palette[rnd.nextInt(palette.length)],
              rnd.nextDouble() * math.pi * 2,
              0.35 + rnd.nextDouble() * 0.55,
              kind == 0
                  ? 12 + rnd.nextDouble() * 10
                  : (kind == 2 ? 2.5 + rnd.nextDouble() * 2.5 : 5 + rnd.nextDouble() * 4),
              (rnd.nextDouble() - 0.5) * 10,
              widget.style == BurstStyle.reward ? rnd.nextDouble() * 0.8 : rnd.nextDouble() * 0.12,
            ),
          );
        }
    }
    return out;
  }

  void _tick(Duration d) {
    _start ??= d;
    final s = (d - _start!).inMicroseconds / 1e6;
    if (s >= _length) {
      _ticker.stop();
      _t.value = -1;
      return;
    }
    _t.value = s;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _BurstPainter(_t, _parts, widget.style, widget.reduced, widget.origin, _length),
      ),
    ),
  );
}

class _BurstPainter extends CustomPainter {
  _BurstPainter(this.t, this.parts, this.style, this.reduced, this.origin, this.length) : super(repaint: t);
  final ValueNotifier<double> t;
  final List<_Particle> parts;
  final BurstStyle style;
  final bool reduced;
  final Alignment origin;
  final double length;

  @override
  void paint(Canvas canvas, Size size) {
    final s = t.value;
    if (s < 0) return;
    final o = origin.alongSize(size);
    final k = (s / length).clamp(0.0, 1.0);
    final fade = k < 0.7 ? 1.0 : 1 - (k - 0.7) / 0.3;
    final unit = size.shortestSide;

    // Lueur douce (seul effet en mode réduit).
    if (style != BurstStyle.gentle) {
      final r = unit * (0.18 + 0.25 * Curves.easeOut.transform(math.min(1, s / 0.5)));
      canvas.drawCircle(
        o,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Fairy.orClair.withValues(alpha: 0.55 * fade),
              Fairy.orClair.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: o, radius: r)),
      );
    } else if (reduced) {
      canvas.drawCircle(o, unit * 0.2, Paint()..color = Colors.white.withValues(alpha: 0.25 * fade));
    }
    if (reduced) return;

    for (final p in parts) {
      final local = s - p.delay;
      if (local <= 0) continue;
      final lk = (local / (length - p.delay)).clamp(0.0, 1.0);
      final a = lk < 0.65 ? 1.0 : 1 - (lk - 0.65) / 0.35;
      Offset pos;
      if (style == BurstStyle.gentle) {
        pos = o + Offset(math.cos(p.angle) * unit * 0.25 * lk, -unit * p.speed * 2.2 * lk);
      } else {
        // Projection puis chute légère (gravité) ; les confettis flottent.
        final d = unit * p.speed * Curves.easeOutCubic.transform(math.min(1, local / 0.9));
        final g = unit * 0.35 * local * local * (p.kind == 1 ? 0.6 : 0.3);
        pos = o + Offset(math.cos(p.angle) * d, math.sin(p.angle) * d * 0.8 + g);
      }
      final paint = Paint()..color = p.color.withValues(alpha: a.clamp(0.0, 1.0));
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(p.spin * local);
      switch (p.kind) {
        case 0:
          _star(canvas, p.size * (0.8 + 0.2 * math.sin(local * 12)), paint);
        case 1:
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.55),
              const Radius.circular(1.5),
            ),
            paint,
          );
        case 2:
          canvas.drawCircle(Offset.zero, p.size, paint);
          canvas.drawCircle(Offset.zero, p.size * 2.4, Paint()..color = p.color.withValues(alpha: 0.18 * a));
        case 3:
          _heart(canvas, p.size, paint);
        case 4:
          for (final c in const [Offset(-0.5, 0.1), Offset(0, -0.2), Offset(0.5, 0.1)]) {
            canvas.drawCircle(c * p.size, p.size * 0.6, Paint()..color = Colors.white.withValues(alpha: 0.8 * a));
          }
      }
      canvas.restore();
    }
  }

  void _star(Canvas c, double r, Paint p) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final rr = i.isEven ? r : r * 0.45;
      final a = -math.pi / 2 + i * math.pi / 5;
      final pt = Offset(math.cos(a) * rr, math.sin(a) * rr);
      i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
    }
    path.close();
    c.drawPath(path, p);
    c.drawCircle(
      Offset(-r * 0.15, -r * 0.2),
      r * 0.18,
      Paint()..color = Colors.white.withValues(alpha: p.color.a * 0.8),
    );
  }

  void _heart(Canvas c, double r, Paint p) {
    final path = Path()
      ..moveTo(0, r * 0.35)
      ..cubicTo(-r, -r * 0.3, -r * 0.45, -r, 0, -r * 0.45)
      ..cubicTo(r * 0.45, -r, r, -r * 0.3, 0, r * 0.35);
    c.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.parts != parts || old.reduced != reduced;
}

/// Étoile qui apparaît en rebondissant (fenêtre de récompense).
class PopIn extends StatelessWidget {
  const PopIn({super.key, required this.child, this.delay = Duration.zero, this.reduced = false});
  final Widget child;
  final Duration delay;
  final bool reduced;

  @override
  Widget build(BuildContext context) {
    if (reduced) return child;
    final total = delay + const Duration(milliseconds: 520);
    final start = delay.inMicroseconds / total.inMicroseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      builder: (_, v, c) {
        final k = v <= start ? 0.0 : (v - start) / (1 - start);
        final s = Curves.elasticOut.transform(k.clamp(0.0, 1.0));
        return Opacity(
          opacity: k.clamp(0.0, 1.0),
          child: Transform.scale(scale: 0.2 + 0.8 * s, child: c),
        );
      },
      child: child,
    );
  }
}
