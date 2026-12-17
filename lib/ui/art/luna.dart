// Luna, the little unicorn companion of "Le Royaume Magique de Kenza".
//
// Drawn entirely with a CustomPainter in a 200x200 unit space.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../core/audio/audio_manager.dart';
import '../graphics/rig/character_view.dart';
import '../graphics/rig/rig_animator.dart';
import 'art_common.dart';

/// Emotional state / pose of Luna.
enum LunaMood { idle, talking, listening, thinking, happy, celebrating, encouraging, sleeping }

/// Optional accessory worn by Luna.
enum LunaAccessory { none, bow, crown, flowerCrown, scarf, glasses, star }

/// Colors and accessory of Luna. Every color can be themed.
@immutable
class LunaLook {
  const LunaLook({
    this.body = const Color(0xFFFFF7FC),
    this.mane1 = const Color(0xFFC6A4FF),
    this.mane2 = const Color(0xFFFF9FD2),
    this.horn = const Color(0xFFFFD36B),
    this.accessory = LunaAccessory.none,
    this.accent = const Color(0xFFFF6FAE),
    this.eye = const Color(0xFF4A2A6E),
  });

  final Color body;
  final Color mane1;
  final Color mane2;
  final Color horn;
  final LunaAccessory accessory;

  /// Color of accessories (bow, scarf, heart...).
  final Color accent;

  /// Iris color.
  final Color eye;

  LunaLook copyWith({
    Color? body,
    Color? mane1,
    Color? mane2,
    Color? horn,
    LunaAccessory? accessory,
    Color? accent,
    Color? eye,
  }) => LunaLook(
    body: body ?? this.body,
    mane1: mane1 ?? this.mane1,
    mane2: mane2 ?? this.mane2,
    horn: horn ?? this.horn,
    accessory: accessory ?? this.accessory,
    accent: accent ?? this.accent,
    eye: eye ?? this.eye,
  );

  /// A few ready-made looks.
  static const List<LunaLook> presets = [
    LunaLook(),
    LunaLook(
      body: Color(0xFFFFF4FA),
      mane1: Color(0xFF7FD8E0),
      mane2: Color(0xFFB79CFF),
      horn: Color(0xFFFFD36B),
      accent: Color(0xFF5EC4D6),
    ),
    LunaLook(
      body: Color(0xFFFFEFF6),
      mane1: Color(0xFFFF9FC4),
      mane2: Color(0xFFFFD27F),
      horn: Color(0xFFFFE08A),
      accent: Color(0xFFFF7AA8),
    ),
    LunaLook(
      body: Color(0xFFF2EEFF),
      mane1: Color(0xFF9FB6FF),
      mane2: Color(0xFFE6A8FF),
      horn: Color(0xFFFFD9F0),
      accent: Color(0xFF8C7BFF),
    ),
    LunaLook(
      body: Color(0xFFFFFBF0),
      mane1: Color(0xFFA8E6B8),
      mane2: Color(0xFFFFB3C7),
      horn: Color(0xFFFFCF70),
      accent: Color(0xFF6CCB8A),
    ),
  ];
}

/// Animated unicorn companion.
class LunaWidget extends StatefulWidget {
  const LunaWidget({
    super.key,
    this.mood = LunaMood.idle,
    this.look = const LunaLook(),
    this.size = 200,
    this.talking = false,
    this.reduceMotion = false,
  });

  final LunaMood mood;
  final LunaLook look;
  final double size;

  /// While true, the mouth animates (speech). Also implied by [LunaMood.talking].
  final bool talking;

  /// When true, Luna is drawn in a static pose (no animation).
  final bool reduceMotion;

  @override
  State<LunaWidget> createState() => _LunaWidgetState();
}

class _LunaWidgetState extends State<LunaWidget> with SingleTickerProviderStateMixin {
  late final ArtClock _clock = ArtClock(this, running: !widget.reduceMotion);

  @override
  void didUpdateWidget(covariant LunaWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    _clock.setRunning(!widget.reduceMotion);
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  Widget _painted(BuildContext context) => RepaintBoundary(
    child: SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: _clock.controller,
        builder: (context, _) => CustomPaint(
          size: Size.square(widget.size),
          painter: LunaPainter(
            mood: widget.mood,
            look: widget.look,
            talking: widget.talking || widget.mood == LunaMood.talking,
            t: widget.reduceMotion ? null : _clock.seconds,
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    // Luna illustrée en calques dès que son rig est complet ; sinon le
    // dessin programmatique.
    if (!CharacterView.available(kLunaRig)) return _painted(context);
    return CharacterView(
      rig: kLunaRig,
      width: widget.size,
      height: widget.size,
      mood: CharacterMood.values.byName(widget.mood.name),
      talking: widget.talking || widget.mood == LunaMood.talking,
      reduceMotion: widget.reduceMotion,
      mouthLevel: AudioManager.voiceLevel,
      viseme: AudioManager.viseme,
      tints: lunaTints(widget.look),
      choices: {'look.accessory': widget.look.accessory.name},
      fallback: _painted,
    );
  }
}

/// Rig de Luna de trois quarts.
const String kLunaRig = 'luna_tq';

/// Teintes à appliquer aux calques neutres : seulement les couleurs
/// changées par rapport au modèle d'origine.
Map<String, Color> lunaTints(LunaLook l) {
  const d = LunaLook();
  return {
    if (l.body != d.body) 'look.body': l.body,
    if (l.mane1 != d.mane1) 'look.mane1': l.mane1,
    if (l.mane2 != d.mane2) 'look.mane2': l.mane2,
    if (l.horn != d.horn) 'look.horn': l.horn,
  };
}

/// Painter for Luna. [t] is the time in seconds, or null for a static pose.
class LunaPainter extends CustomPainter {
  LunaPainter({required this.mood, required this.look, required this.talking, this.t});

  final LunaMood mood;
  final LunaLook look;
  final bool talking;
  final double? t;

  static const _ink = Color(0xFF4A2A5E);

  bool get _anim => t != null;
  double get _t => t ?? 0;

  double _wave(double period, [double phase = 0]) => _anim ? math.sin(2 * math.pi * (_t / period) + phase) : 0;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 200.0;
    canvas.save();
    canvas.translate((size.width - 200 * s) / 2, (size.height - 200 * s) / 2);
    canvas.scale(s);
    // leave head-room for jumps and bubbles
    canvas.translate(100, 198);
    canvas.scale(0.9);
    canvas.translate(-100, -198);

    // ---- pose parameters ----------------------------------------------------
    final breathe = _wave(mood == LunaMood.sleeping ? 4.2 : 3.2);
    double jump = 0;
    if (mood == LunaMood.celebrating) {
      final ph = _anim ? (_t % 0.9) / 0.9 : 0.5;
      jump = -math.sin(math.pi * ph) * 16;
    }
    double tilt = 0;
    double headDy = breathe * 1.4;
    switch (mood) {
      case LunaMood.listening:
        tilt = 0.13 + _wave(2.6) * 0.025;
      case LunaMood.thinking:
        tilt = -0.07;
      case LunaMood.sleeping:
        tilt = 0.09;
        headDy += 3;
      case LunaMood.encouraging:
        final nod = _anim ? math.max(0.0, math.sin(2 * math.pi * _t / 1.1)) : 0.4;
        headDy += nod * 5;
        tilt = 0.04 * nod;
      case LunaMood.happy:
        tilt = _wave(2.0) * 0.05;
      default:
        tilt = _wave(5.0) * 0.015;
    }

    // ground shadow
    final shadowScale = 1 + jump / 60;
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(100, 194), width: 120 * shadowScale, height: 10 * shadowScale),
      artFillPaint(artAlpha(const Color(0xFF6B4C8C), 0.16)),
    );

    canvas.save();
    canvas.translate(0, jump);

    _drawTail(canvas);
    _drawBody(canvas, breathe);

    // ---- head group ----
    canvas.save();
    canvas.translate(100, 128 + headDy);
    canvas.rotate(tilt);
    canvas.translate(-100, -128);
    _drawHead(canvas);
    canvas.restore();

    canvas.restore(); // jump

    _drawOverlay(canvas);
    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  void _drawTail(Canvas canvas) {
    final sw = _wave(2.4) * 0.08;
    _lock(canvas, const Offset(130, 180), -1.75 + sw, 46, 22, 10, look.mane2);
    _lock(canvas, const Offset(132, 180), -2.25 + sw, 54, 28, 14, look.mane1);
    _lock(canvas, const Offset(134, 182), -2.75 + sw, 40, 20, 10, look.mane2);
  }

  Color get _hairLine =>
      Color.lerp(artDarken(Color.lerp(look.mane1, look.mane2, 0.5)!, 0.28), const Color(0xFF6E5A92), 0.35)!;
  Color get _bodyLine => Color.lerp(artDarken(look.mane1, 0.32), const Color(0xFF8E7FAE), 0.55)!;

  /// A single flowing lock of hair: a teardrop whose tip curls sideways.
  /// [angle] 0 points straight down; positive rotates clockwise (tip toward -x).
  void _lock(Canvas canvas, Offset anchor, double angle, double len, double wid, double bend, Color color) {
    canvas.save();
    canvas.translate(anchor.dx, anchor.dy);
    canvas.rotate(angle);
    final w = wid / 2;
    final p = Path()
      ..moveTo(-w * 0.5, 0)
      ..cubicTo(-w * 1.3, len * 0.35, -w * 0.6, len * 0.85, bend, len)
      ..cubicTo(bend * 0.2 + w * 0.2, len * 0.92, w * 1.4, len * 0.6, w * 0.9, len * 0.18)
      ..quadraticBezierTo(w * 0.6, -w * 0.3, -w * 0.5, 0)
      ..close();
    final r = p.getBounds();
    artFillStroke(
      canvas,
      p,
      color,
      outline: _hairLine,
      stroke: 2.6,
      shader: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [artLighten(color, 0.10), color, artDarken(color, 0.05)],
      ).createShader(r),
    );
    // inner strand + shine
    final strand = Path()
      ..moveTo(0, len * 0.12)
      ..quadraticBezierTo(w * 0.6, len * 0.5, bend * 0.6, len * 0.82);
    canvas.drawPath(strand, artStrokePaint(artAlpha(artDarken(color, 0.12), 0.7), 1.8));
    final shine = Path()
      ..moveTo(-w * 0.55, len * 0.18)
      ..quadraticBezierTo(-w * 0.75, len * 0.4, -w * 0.4, len * 0.6);
    canvas.drawPath(shine, artStrokePaint(artAlpha(const Color(0xFFFFFFFF), 0.6), 2.2));
    canvas.restore();
  }

  void _drawBody(Canvas canvas, double breathe) {
    final body = look.body;
    final line = _bodyLine;
    final hoof = Color.lerp(look.mane1, look.body, 0.25)!;

    // back legs / haunches
    for (final dx in [-1.0, 1.0]) {
      final c = Offset(100 + dx * 34, 172);
      final r = Rect.fromCenter(center: c, width: 48, height: 40);
      artFillStroke(
        canvas,
        Path()..addOval(r),
        body,
        outline: line,
        stroke: 2.6,
        shader: artVGrad(r, body, light: 0.02, dark: 0.05),
      );
      final hr = Rect.fromCenter(center: Offset(100 + dx * 48, 188), width: 22, height: 12);
      artFillStroke(canvas, Path()..addOval(hr), hoof, outline: artOutline(hoof), stroke: 2.5);
    }
    // torso
    final torso = Rect.fromCenter(center: Offset(100, 154 - breathe * 0.8), width: 84, height: 62 + breathe * 1.2);
    artFillStroke(
      canvas,
      Path()..addOval(torso),
      body,
      outline: line,
      stroke: 2.6,
      shader: artVGrad(torso, body, light: 0.03, dark: 0.06),
    );
    // chest fluff
    final chest = Path()
      ..moveTo(88, 132)
      ..quadraticBezierTo(90, 140, 96, 139)
      ..quadraticBezierTo(100, 146, 104, 139)
      ..quadraticBezierTo(110, 140, 112, 132);
    canvas.drawPath(chest, artStrokePaint(artAlpha(line, 0.35), 2));

    // front legs
    for (final dx in [-1.0, 1.0]) {
      final x = 100 + dx * 15;
      final leg = Path()
        ..moveTo(x - 10, 172)
        ..quadraticBezierTo(x - 10, 162, x, 162)
        ..quadraticBezierTo(x + 10, 162, x + 10, 172)
        ..lineTo(x + 11, 186)
        ..quadraticBezierTo(x + 10.5, 193, x, 193)
        ..quadraticBezierTo(x - 10.5, 193, x - 11, 186)
        ..close();
      artFillStroke(
        canvas,
        leg,
        body,
        outline: line,
        stroke: 2.6,
        shader: artVGrad(leg.getBounds(), body, light: 0.02, dark: 0.07),
      );
      final hoofP = Path()
        ..moveTo(x - 11.2, 184)
        ..quadraticBezierTo(x, 180, x + 11.2, 184)
        ..quadraticBezierTo(x + 10.5, 193, x, 193)
        ..quadraticBezierTo(x - 10.5, 193, x - 11.2, 184)
        ..close();
      artFillStroke(canvas, hoofP, hoof, outline: line, stroke: 2.4);
      canvas.drawLine(
        Offset(x - 5, 186),
        Offset(x + 1, 185.5),
        artStrokePaint(artAlpha(const Color(0xFFFFFFFF), 0.6), 1.6),
      );
    }

    if (look.accessory == LunaAccessory.scarf) {
      final c = look.accent;
      final scarf = Path()
        ..moveTo(64, 124)
        ..quadraticBezierTo(100, 146, 136, 124)
        ..lineTo(138, 134)
        ..quadraticBezierTo(100, 158, 62, 134)
        ..close();
      artFillStroke(canvas, scarf, c, stroke: 2.5);
      final tail = Path()
        ..moveTo(118, 140)
        ..quadraticBezierTo(128, 156, 122, 172)
        ..lineTo(134, 170)
        ..quadraticBezierTo(136, 152, 128, 138)
        ..close();
      artFillStroke(canvas, tail, c, stroke: 2.5);
      final stripe = artStrokePaint(artLighten(c, 0.22), 2.5);
      canvas.drawLine(const Offset(121, 156), const Offset(131, 155), stripe);
      canvas.drawLine(const Offset(122, 164), const Offset(133, 163), stripe);
    }
  }

  void _drawHead(Canvas canvas) {
    final body = look.body;
    final line = _bodyLine;
    final perk = mood == LunaMood.listening;
    final droop = mood == LunaMood.sleeping;

    // back mane (behind the head)
    final mw = _wave(3.0, 1) * 0.04;
    _lock(canvas, const Offset(146, 100), -0.05 + mw, 46, 24, 10, look.mane2);
    _lock(canvas, const Offset(150, 74), -0.22 + mw, 62, 30, 14, look.mane1);
    _lock(canvas, const Offset(140, 48), -0.5 + mw, 58, 30, 12, look.mane2);
    _lock(canvas, const Offset(122, 36), -1.0 + mw, 50, 28, 10, look.mane1);
    _lock(canvas, const Offset(56, 60), 0.35 - mw, 50, 24, -10, look.mane1);
    _lock(canvas, const Offset(74, 40), 0.95 - mw, 44, 24, -8, look.mane2);

    // ears
    final twitch = perk ? _wave(1.3) * 0.06 : 0.0;
    for (final side in [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(100 + side * 30, 46);
      final baseRot = perk ? 0.12 : (droop ? 0.75 : 0.42);
      canvas.rotate(side * (baseRot + (side > 0 ? twitch : 0)));
      final sc = perk ? 1.14 : 1.0;
      canvas.scale(sc);
      final ear = Path()
        ..moveTo(-11, 4)
        ..quadraticBezierTo(-10, -20, 0, -30)
        ..quadraticBezierTo(10, -20, 11, 4)
        ..close();
      artFillStroke(canvas, ear, body, outline: line, stroke: 3);
      final inner = Path()
        ..moveTo(-5.5, 1)
        ..quadraticBezierTo(-5, -14, 0, -21)
        ..quadraticBezierTo(5, -14, 5.5, 1)
        ..close();
      canvas.drawPath(inner, artFillPaint(Color.lerp(look.mane2, const Color(0xFFFFFFFF), 0.35)!));
      canvas.restore();
    }

    // head + muzzle
    final headR = Rect.fromCenter(center: const Offset(100, 80), width: 110, height: 90);
    final muzzleR = Rect.fromCenter(center: const Offset(100, 106), width: 74, height: 46);
    final headPath = Path.combine(PathOperation.union, Path()..addOval(headR), Path()..addOval(muzzleR));
    artFillStroke(
      canvas,
      headPath,
      body,
      outline: line,
      stroke: 2.8,
      shader: artVGrad(headR, body, light: 0.04, dark: 0.03),
    );
    final muzzleFill = Color.lerp(body, look.mane2, 0.16)!;
    canvas.drawOval(muzzleR.deflate(1.6), Paint()..shader = artVGrad(muzzleR, muzzleFill, light: 0.03, dark: 0.02));

    // soft head shine
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(100, 80), width: 96, height: 76),
      math.pi * 1.08,
      math.pi * 0.22,
      false,
      artStrokePaint(artAlpha(const Color(0xFFFFFFFF), 0.8), 3),
    );
    // cheeks
    final blush = artAlpha(
      Color.lerp(look.accent, const Color(0xFFFF8FB8), 0.5)!,
      mood == LunaMood.happy || mood == LunaMood.celebrating ? 0.55 : 0.38,
    );
    canvas.drawOval(Rect.fromCenter(center: const Offset(64, 98), width: 20, height: 12), artFillPaint(blush));
    canvas.drawOval(Rect.fromCenter(center: const Offset(136, 98), width: 20, height: 12), artFillPaint(blush));

    // nostrils
    final nos = artFillPaint(artAlpha(line, 0.55));
    canvas.drawOval(Rect.fromCenter(center: const Offset(90, 103), width: 4.5, height: 3), nos);
    canvas.drawOval(Rect.fromCenter(center: const Offset(110, 103), width: 4.5, height: 3), nos);

    _drawEyes(canvas);
    _drawMouth(canvas);

    // forelock (front mane tuft)
    _lock(canvas, const Offset(112, 36), -1.15, 30, 20, 7, look.mane2);
    _lock(canvas, const Offset(104, 34), 1.2, 48, 26, -11, look.mane1);
    _lock(canvas, const Offset(98, 38), 0.55, 32, 20, -8, look.mane2);

    _drawHorn(canvas);
    _drawHeadAccessory(canvas);
  }

  void _drawEyes(Canvas canvas) {
    final eyeOpen = _blink();
    final closed = mood == LunaMood.sleeping;
    final happyArc = mood == LunaMood.celebrating;
    Offset look0 = Offset.zero;
    if (mood == LunaMood.thinking) look0 = Offset(2.5 + _wave(3) * 1.5, -5);
    if (mood == LunaMood.listening) look0 = const Offset(-1.5, -1);

    for (final side in [-1.0, 1.0]) {
      final c = Offset(100 + side * 24, 82);
      if (closed || happyArc || eyeOpen < 0.2) {
        final p = Path();
        if (happyArc) {
          p
            ..moveTo(c.dx - 9, c.dy + 3)
            ..quadraticBezierTo(c.dx, c.dy - 10, c.dx + 9, c.dy + 3);
        } else {
          p
            ..moveTo(c.dx - 9, c.dy)
            ..quadraticBezierTo(c.dx, c.dy + 8, c.dx + 9, c.dy);
          // lashes
          canvas.drawLine(Offset(c.dx + side * 9, c.dy), Offset(c.dx + side * 13, c.dy - 2), artStrokePaint(_ink, 2.2));
          canvas.drawLine(
            Offset(c.dx + side * 6, c.dy + 3.5),
            Offset(c.dx + side * 9, c.dy + 7),
            artStrokePaint(_ink, 2.0),
          );
        }
        canvas.drawPath(p, artStrokePaint(_ink, 3.2));
        continue;
      }
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.scale(1, eyeOpen);
      final eyeR = Rect.fromCenter(center: Offset.zero, width: 21, height: 27);
      // white rim
      canvas.drawOval(eyeR.inflate(1.2), artFillPaint(const Color(0xFFFFFFFF)));
      canvas.save();
      canvas.clipPath(Path()..addOval(eyeR));
      final irisR = Rect.fromCenter(center: look0, width: 21, height: 27);
      canvas.drawOval(
        irisR,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [const Color(0xFF2A1840), look.eye, Color.lerp(look.eye, look.mane1, 0.7)!],
            stops: const [0.15, 0.6, 1.0],
          ).createShader(irisR),
      );
      canvas.drawOval(
        Rect.fromCenter(center: look0 + const Offset(0, 1), width: 10, height: 13),
        artFillPaint(artAlpha(const Color(0xFF1C0F2B), 0.6)),
      );
      // highlights
      canvas.drawCircle(look0 + const Offset(3.6, -5.5), 4.6, artFillPaint(const Color(0xFFFFFFFF)));
      canvas.drawCircle(look0 + const Offset(-4, 5.5), 2.2, artFillPaint(artAlpha(const Color(0xFFFFFFFF), 0.9)));
      if (mood == LunaMood.happy || mood == LunaMood.encouraging) {
        canvas.drawPath(
          artSparklePath(look0 + const Offset(-3.5, -4), 3),
          artFillPaint(artAlpha(const Color(0xFFFFFFFF), 0.85)),
        );
      }
      canvas.restore();
      canvas.drawOval(eyeR, artStrokePaint(_ink, 2.2));
      canvas.restore();
      // upper lid + lashes (not scaled so they stay crisp)
      final topY = c.dy - 13.5 * eyeOpen;
      final lid = Path()
        ..moveTo(c.dx - 11, c.dy - 6 * eyeOpen)
        ..quadraticBezierTo(c.dx, topY - 5 * eyeOpen, c.dx + 11, c.dy - 6 * eyeOpen);
      canvas.drawPath(lid, artStrokePaint(_ink, 3));
      final lx = c.dx + side * 10;
      final ly = c.dy - 7 * eyeOpen;
      canvas.drawLine(Offset(lx, ly), Offset(lx + side * 5, ly - 4), artStrokePaint(_ink, 2.4));
      canvas.drawLine(
        Offset(lx - side * 2, ly - 4 * eyeOpen),
        Offset(lx + side * 2.5, ly - 9),
        artStrokePaint(_ink, 2.2),
      );
      // brows
      if (mood == LunaMood.thinking || mood == LunaMood.encouraging || mood == LunaMood.listening) {
        final by = c.dy - 22;
        final raise = mood == LunaMood.thinking && side > 0 ? -3.0 : 0.0;
        canvas.drawLine(
          Offset(c.dx - 6, by + 1 + raise),
          Offset(c.dx + 6, by - 1 + raise),
          artStrokePaint(artAlpha(_ink, 0.55), 2.2),
        );
      }
    }
  }

  double _blink() {
    if (!_anim) return 1;
    if (mood == LunaMood.sleeping) return 0;
    const period = 3.7;
    final ph = _t % period;
    const dur = 0.16;
    if (ph > dur) {
      // occasional double blink
      final ph2 = (_t + 1.9) % (period * 3);
      if (ph2 < dur) return (ph2 / dur * 2 - 1).abs();
      return 1;
    }
    return (ph / dur * 2 - 1).abs();
  }

  double _mouthOpen() {
    if (!talking) return 0;
    if (!_anim) return 0.55;
    final a = 0.5 + 0.5 * math.sin(2 * math.pi * 6 * _t);
    final env = 0.65 + 0.35 * math.sin(2 * math.pi * 1.7 * _t + 1);
    final jitter = 0.18 * math.sin(2 * math.pi * 9.3 * _t + 0.4);
    final pause = (_t % 2.6) > 2.25 ? 0.15 : 1.0; // tiny breath pauses
    return ((a * env + jitter) * pause).clamp(0.0, 1.0);
  }

  void _drawMouth(Canvas canvas) {
    const c = Offset(100, 116);
    final mouthFill = Color.lerp(const Color(0xFFB4436E), look.accent, 0.2)!;
    const tongue = Color(0xFFFF8FAE);
    final open = _mouthOpen();

    if (talking && open > 0.06) {
      final h = 3 + 10 * open;
      final w = 12 + 3 * open;
      final r = Rect.fromLTWH(c.dx - w / 2, c.dy - 3, w, h);
      final p = Path()
        ..moveTo(r.left, r.top)
        ..quadraticBezierTo(c.dx, r.top + 2, r.right, r.top)
        ..quadraticBezierTo(r.right + 1, r.bottom, c.dx, r.bottom)
        ..quadraticBezierTo(r.left - 1, r.bottom, r.left, r.top)
        ..close();
      artFillStroke(canvas, p, mouthFill, outline: _ink, stroke: 2.4);
      canvas.save();
      canvas.clipPath(p);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(c.dx, r.bottom), width: w * 0.8, height: h * 0.8),
        artFillPaint(tongue),
      );
      canvas.restore();
      return;
    }

    switch (mood) {
      case LunaMood.happy:
      case LunaMood.celebrating:
        final p = Path()
          ..moveTo(c.dx - 10, c.dy - 3)
          ..quadraticBezierTo(c.dx, c.dy - 1, c.dx + 10, c.dy - 3)
          ..quadraticBezierTo(c.dx + 8, c.dy + 11, c.dx, c.dy + 11)
          ..quadraticBezierTo(c.dx - 8, c.dy + 11, c.dx - 10, c.dy - 3)
          ..close();
        artFillStroke(canvas, p, mouthFill, outline: _ink, stroke: 2.4);
        canvas.save();
        canvas.clipPath(p);
        canvas.drawOval(Rect.fromCenter(center: Offset(c.dx, c.dy + 10), width: 13, height: 9), artFillPaint(tongue));
        canvas.restore();
      case LunaMood.sleeping:
        canvas.drawOval(
          Rect.fromCenter(center: c + const Offset(0, 1), width: 6, height: 4.5),
          artFillPaint(mouthFill),
        );
        canvas.drawOval(
          Rect.fromCenter(center: c + const Offset(0, 1), width: 6, height: 4.5),
          artStrokePaint(_ink, 1.8),
        );
      case LunaMood.thinking:
        final p = Path()
          ..moveTo(c.dx - 5, c.dy + 2)
          ..quadraticBezierTo(c.dx + 1, c.dy + 4, c.dx + 6, c.dy - 1);
        canvas.drawPath(p, artStrokePaint(_ink, 2.6));
      default:
        final p = Path()
          ..moveTo(c.dx - 8, c.dy - 1)
          ..quadraticBezierTo(c.dx - 4, c.dy + 5, c.dx, c.dy + 1)
          ..quadraticBezierTo(c.dx + 4, c.dy + 5, c.dx + 8, c.dy - 1);
        canvas.drawPath(p, artStrokePaint(_ink, 2.6));
    }
  }

  void _drawHorn(Canvas canvas) {
    final h = look.horn;
    final horn = Path()
      ..moveTo(90, 38)
      ..quadraticBezierTo(97, 18, 100, 2)
      ..quadraticBezierTo(103, 18, 110, 38)
      ..quadraticBezierTo(100, 42, 90, 38)
      ..close();
    final r = horn.getBounds();
    artFillStroke(
      canvas,
      horn,
      h,
      stroke: 2.6,
      shader: LinearGradient(
        colors: [artLighten(h, 0.15), h, artDarken(h, 0.1)],
        stops: const [0, 0.5, 1],
      ).createShader(r),
    );
    canvas.save();
    canvas.clipPath(horn);
    final sp = artStrokePaint(artAlpha(artOutline(h), 0.75), 2);
    for (final y in [32.0, 23.0, 14.0]) {
      canvas.drawLine(Offset(88, y + 3), Offset(112, y - 3), sp);
    }
    canvas.restore();
    // shine
    canvas.drawPath(artSparklePath(const Offset(96, 14), 3.2), artFillPaint(artAlpha(const Color(0xFFFFFFFF), 0.9)));
  }

  void _drawHeadAccessory(Canvas canvas) {
    final a = look.accent;
    switch (look.accessory) {
      case LunaAccessory.bow:
        canvas.save();
        canvas.translate(136, 44);
        canvas.rotate(0.35);
        final l = Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(-18, -14, -18, 0)
          ..quadraticBezierTo(-18, 14, 0, 0)
          ..close();
        final r = Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(18, -14, 18, 0)
          ..quadraticBezierTo(18, 14, 0, 0)
          ..close();
        artFillStroke(canvas, l, a, stroke: 2.4);
        artFillStroke(canvas, r, a, stroke: 2.4);
        artFillStroke(
          canvas,
          Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 5)),
          artLighten(a, 0.08),
          stroke: 2.2,
        );
        canvas.restore();
      case LunaAccessory.crown:
        const gold = Color(0xFFFFCB45);
        final p = Path()
          ..moveTo(80, 44)
          ..lineTo(77, 26)
          ..lineTo(88, 34)
          ..lineTo(93, 22)
          ..lineTo(100, 32)
          ..lineTo(107, 22)
          ..lineTo(112, 34)
          ..lineTo(123, 26)
          ..lineTo(120, 44)
          ..quadraticBezierTo(100, 48, 80, 44)
          ..close();
        artFillStroke(canvas, p, gold, stroke: 2.4, shader: artVGrad(p.getBounds(), gold, light: 0.12, dark: 0.05));
        canvas.drawCircle(const Offset(100, 40), 3.2, artFillPaint(a));
        canvas.drawCircle(const Offset(88, 41), 2.2, artFillPaint(look.mane1));
        canvas.drawCircle(const Offset(112, 41), 2.2, artFillPaint(look.mane1));
        _drawHorn(canvas);
      case LunaAccessory.flowerCrown:
        final colors = [a, const Color(0xFFFFE07A), look.mane1, const Color(0xFFFFFFFF), a, const Color(0xFFFFE07A)];
        final pos = [
          const Offset(58, 58),
          const Offset(68, 44),
          const Offset(82, 34),
          const Offset(118, 34),
          const Offset(132, 44),
          const Offset(142, 58),
        ];
        for (var i = 0; i < pos.length; i++) {
          _flower(canvas, pos[i], 7.5, colors[i]);
        }
      case LunaAccessory.glasses:
        const frame = Color(0xFF8E5BD6);
        final p = artStrokePaint(frame, 3);
        canvas.drawCircle(const Offset(76, 82), 15, artFillPaint(artAlpha(const Color(0xFFFFFFFF), 0.18)));
        canvas.drawCircle(const Offset(124, 82), 15, artFillPaint(artAlpha(const Color(0xFFFFFFFF), 0.18)));
        canvas.drawCircle(const Offset(76, 82), 15, p);
        canvas.drawCircle(const Offset(124, 82), 15, p);
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(100, 84), radius: 9),
          math.pi * 1.2,
          math.pi * 0.6,
          false,
          p,
        );
      case LunaAccessory.star:
        const gold = Color(0xFFFFD34D);
        artFillStroke(canvas, artStarPath(const Offset(136, 46), 11, rotation: 0.2), gold, stroke: 2.4);
        canvas.drawCircle(const Offset(133, 43), 2, artFillPaint(artAlpha(const Color(0xFFFFFFFF), 0.8)));
      case LunaAccessory.scarf:
      case LunaAccessory.none:
        break;
    }
  }

  void _flower(Canvas canvas, Offset c, double r, Color color) {
    final petal = artOutline(color);
    for (var i = 0; i < 5; i++) {
      final a = i * 2 * math.pi / 5 - math.pi / 2;
      final pc = c + Offset(math.cos(a), math.sin(a)) * r * 0.6;
      final rect = Rect.fromCircle(center: pc, radius: r * 0.5);
      canvas.drawOval(rect, artFillPaint(color));
      canvas.drawOval(rect, artStrokePaint(artAlpha(petal, 0.7), 1.4));
    }
    canvas.drawCircle(c, r * 0.32, artFillPaint(const Color(0xFFFFC94A)));
  }

  // ---------------------------------------------------------------------------
  void _drawOverlay(Canvas canvas) {
    switch (mood) {
      case LunaMood.thinking:
        _thinkBubble(canvas);
      case LunaMood.happy:
        _sparkles(canvas);
      case LunaMood.celebrating:
        _starBurst(canvas);
      case LunaMood.encouraging:
        _heart(canvas);
      case LunaMood.sleeping:
        _zzz(canvas);
      default:
        break;
    }
  }

  void _thinkBubble(Canvas canvas) {
    const fill = Color(0xFFFFFFFF);
    final line = artAlpha(artOutline(look.mane1), 0.9);
    final bob = _wave(2.2) * 1.5;
    canvas.drawCircle(Offset(146, 40 + bob), 3.5, artFillPaint(fill));
    canvas.drawCircle(Offset(146, 40 + bob), 3.5, artStrokePaint(line, 2));
    canvas.drawCircle(Offset(154, 30 + bob), 5.5, artFillPaint(fill));
    canvas.drawCircle(Offset(154, 30 + bob), 5.5, artStrokePaint(line, 2));
    final cloud = artCloudPath(Offset(146, 26 + bob), 52);
    artFillStroke(canvas, cloud, fill, outline: line, stroke: 2.4);
    final n = _anim ? ((_t * 2.2).floor() % 4) : 3;
    for (var i = 0; i < 3; i++) {
      final on = i < n;
      canvas.drawCircle(Offset(162 + i * 10, 15 + bob), 3.2, artFillPaint(on ? look.eye : artAlpha(look.eye, 0.2)));
    }
  }

  void _sparkles(Canvas canvas) {
    final spots = [
      const Offset(34, 40),
      const Offset(168, 30),
      const Offset(178, 92),
      const Offset(24, 104),
      const Offset(150, 8),
    ];
    final colors = [look.horn, look.mane2, look.mane1, look.horn, look.accent];
    for (var i = 0; i < spots.length; i++) {
      final ph = _anim ? (0.5 + 0.5 * math.sin(_t * 4 + i * 1.7)) : 0.8;
      final r = 4 + 6 * ph;
      final p = artSparklePath(spots[i], r);
      canvas.drawPath(p, artFillPaint(artAlpha(colors[i], 0.4 + 0.6 * ph)));
      canvas.drawPath(p, artStrokePaint(artAlpha(artOutline(colors[i]), 0.4 * ph + 0.2), 1.2));
    }
  }

  void _starBurst(Canvas canvas) {
    const center = Offset(100, 84);
    final colors = [look.horn, look.mane2, look.mane1, look.accent, const Color(0xFF7FDCE6)];
    for (var wave = 0; wave < 2; wave++) {
      final ph = _anim ? ((_t / 1.4) + wave * 0.5) % 1.0 : 0.7 - wave * 0.25;
      final dist = 50 + ph * 52;
      final alpha = (1 - ph).clamp(0.0, 1.0) * 1.2;
      for (var i = 0; i < 9; i++) {
        final a = -math.pi / 2 + (i - 4) * 0.36 + wave * 0.18;
        final pos = center + Offset(math.cos(a) * dist * 1.05, math.sin(a) * dist * 0.85);
        final col = colors[(i + wave) % colors.length];
        final path = artStarPath(pos, 5 + 3 * (1 - ph), rotation: ph * 2 + i);
        canvas.drawPath(path, artFillPaint(artAlpha(col, alpha)));
        canvas.drawPath(path, artStrokePaint(artAlpha(artOutline(col), alpha * 0.8), 1.2));
      }
    }
  }

  void _heart(Canvas canvas) {
    final pulse = _anim ? 1 + 0.12 * math.max(0.0, math.sin(_t * 2 * math.pi / 0.9)) : 1.0;
    final rise = _anim ? _wave(2.4) * 3 : 0.0;
    final c = Offset(160, 34 + rise);
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(pulse);
    canvas.rotate(0.15);
    final hp = artHeartPath(Offset.zero, 26);
    artFillStroke(canvas, hp, look.accent, stroke: 2.4, shader: artBallGrad(hp.getBounds(), look.accent));
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-6, -5), width: 6, height: 4),
      artFillPaint(artAlpha(const Color(0xFFFFFFFF), 0.8)),
    );
    canvas.restore();
    canvas.drawPath(artSparklePath(const Offset(182, 22), 4), artFillPaint(look.horn));
    canvas.drawPath(artSparklePath(const Offset(140, 16), 3), artFillPaint(look.mane1));
  }

  void _zzz(Canvas canvas) {
    final line = Color.lerp(look.mane1, const Color(0xFF6A4FB0), 0.5)!;
    for (var i = 0; i < 3; i++) {
      final ph = _anim ? ((_t / 3.0) + i / 3) % 1.0 : 0.15 + i * 0.3;
      final pos = Offset(140 + ph * 30 + math.sin(ph * 6) * 3, 52 - ph * 46);
      final sz = 7 + ph * 9;
      final alpha = ph < 0.15 ? ph / 0.15 : (1 - ph) / 0.85;
      canvas.drawPath(artZPath(pos, sz), artStrokePaint(artAlpha(const Color(0xFFFFFFFF), alpha), 6));
      canvas.drawPath(artZPath(pos, sz), artStrokePaint(artAlpha(line, alpha), 3));
    }
  }

  @override
  bool shouldRepaint(covariant LunaPainter old) =>
      old.t != t || old.mood != mood || old.look != look || old.talking != talking;
}
