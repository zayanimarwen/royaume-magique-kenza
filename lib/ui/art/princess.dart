// Kenza's princess avatar: a cute, front-facing, full-body princess drawn
// with a CustomPainter in a 200x280 unit space.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../core/audio/audio_manager.dart';
import '../graphics/rig/character_view.dart';
import '../graphics/rig/rig_animator.dart';
import 'art_common.dart';

/// Rig de Kenza de trois quarts.
const String kKenzaRig = 'kenza_tq';

enum HairStyle { long, bun, braids, curly, short }

enum CrownStyle { none, tiara, crown, flowers, star }

enum WandStyle { star, heart, moon, flower }

/// Ailes portées dans le dos (dessinées derrière le corps).
enum WingStyle { none, butterfly, fairy, stars }

/// Chaussures (classic = souliers d'origine, de la couleur de la robe).
enum ShoeStyle { classic, ballerines, bottines, cristal }

/// Appearance of the princess avatar.
@immutable
class AvatarLook {
  const AvatarLook({
    this.skin = const Color(0xFFF6D2B8),
    this.hair = const Color(0xFF7A4A2E),
    this.dress = const Color(0xFFFF9FCB),
    this.dressAccent = const Color(0xFFFFD36B),
    this.hairStyle = HairStyle.long,
    this.crown = CrownStyle.tiara,
    this.wand = WandStyle.star,
    this.wings = WingStyle.none,
    this.shoes = ShoeStyle.classic,
    this.wandColor = const Color(0xFFFFD34D),
    this.eyes = const Color(0xFF5A3A2A),
  });

  final Color skin;
  final Color hair;
  final Color dress;
  final Color dressAccent;
  final HairStyle hairStyle;
  final CrownStyle crown;
  final WandStyle wand;
  final WingStyle wings;
  final ShoeStyle shoes;
  final Color wandColor;
  final Color eyes;

  AvatarLook copyWith({
    Color? skin,
    Color? hair,
    Color? dress,
    Color? dressAccent,
    HairStyle? hairStyle,
    CrownStyle? crown,
    WandStyle? wand,
    WingStyle? wings,
    ShoeStyle? shoes,
    Color? wandColor,
    Color? eyes,
  }) => AvatarLook(
    skin: skin ?? this.skin,
    hair: hair ?? this.hair,
    dress: dress ?? this.dress,
    dressAccent: dressAccent ?? this.dressAccent,
    hairStyle: hairStyle ?? this.hairStyle,
    crown: crown ?? this.crown,
    wand: wand ?? this.wand,
    wings: wings ?? this.wings,
    shoes: shoes ?? this.shoes,
    wandColor: wandColor ?? this.wandColor,
    eyes: eyes ?? this.eyes,
  );

  /// Diverse skin tones.
  static const List<Color> skinPresets = [
    Color(0xFFFFE3D1),
    Color(0xFFF6D2B8),
    Color(0xFFEBB894),
    Color(0xFFD49A6E),
    Color(0xFFB0774F),
    Color(0xFF8A5638),
    Color(0xFF66402B),
  ];

  /// Hair colors.
  static const List<Color> hairPresets = [
    Color(0xFF7A4A2E), // chestnut
    Color(0xFF3B2620), // dark brown
    Color(0xFF221B2B), // black
    Color(0xFFF2C66D), // blonde
    Color(0xFFD0643A), // red
    Color(0xFFFF9CC8), // pink
    Color(0xFFB59CFF), // lavender
    Color(0xFF7FD3DB), // turquoise
  ];

  /// Dress colors.
  static const List<Color> dressPresets = [
    Color(0xFFFF9FCB), // pink
    Color(0xFFB794F6), // violet
    Color(0xFF6FD3CF), // turquoise
    Color(0xFFFFCE5C), // gold
    Color(0xFF8DB8FF), // blue
    Color(0xFF9EE6B8), // mint
    Color(0xFFFFB38A), // peach
    Color(0xFFFF7E9D), // coral
  ];

  /// Accent (trim) colors.
  static const List<Color> accentPresets = [
    Color(0xFFFFD36B),
    Color(0xFFFFFFFF),
    Color(0xFFFF7EB6),
    Color(0xFF9B7BFF),
    Color(0xFF5CC8D0),
  ];

  /// Wand colors.
  static const List<Color> wandPresets = [
    Color(0xFFFFD34D),
    Color(0xFFFF7EB6),
    Color(0xFFB794F6),
    Color(0xFF6FD3CF),
    Color(0xFFFFFFFF),
  ];
}

/// Full-body princess avatar with an idle sway and optional waving arm.
///
/// [size] is the height; the width is `size * 200 / 280`.
class PrincessAvatar extends StatefulWidget {
  const PrincessAvatar({
    super.key,
    this.look = const AvatarLook(),
    this.size = 280,
    this.waving = false,
    this.animate = true,
    this.mood,
    this.talking = false,
  });

  final AvatarLook look;
  final double size;
  final bool waving;
  final bool animate;

  /// Humeur imposée (scènes) ; sinon repos ou salut.
  final CharacterMood? mood;

  /// Kenza parle : la bouche suit la piste phonétique de sa voix.
  final bool talking;

  @override
  State<PrincessAvatar> createState() => _PrincessAvatarState();
}

class _PrincessAvatarState extends State<PrincessAvatar> with SingleTickerProviderStateMixin {
  late final ArtClock _clock = ArtClock(this, running: widget.animate);

  @override
  void didUpdateWidget(covariant PrincessAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _clock.setRunning(widget.animate);
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!CharacterView.available(kKenzaRig)) return _painted(context);
    final l = widget.look;
    const d = AvatarLook();
    return CharacterView(
      rig: kKenzaRig,
      width: widget.size * 200 / 280,
      height: widget.size,
      mood: widget.mood ?? (widget.waving ? CharacterMood.waving : CharacterMood.idle),
      talking: widget.talking,
      mouthLevel: AudioManager.voiceLevel,
      viseme: widget.talking ? AudioManager.viseme : null,
      reduceMotion: !widget.animate,
      // Teint et cheveux de Kenza ne sont pas modifiables (décision du
      // 17/12) : seule la robe se teinte.
      // La « Robe rose » de départ (F48FB1) garde la robe illustrée d'origine :
      // la teinter la rendrait mauve terne.
      tints: {if (l.dress != d.dress && l.dress != const Color(0xFFF48FB1)) 'look.dress': l.dress},
      choices: {
        'look.hairStyle': l.hairStyle.name,
        'look.crown': l.crown.name,
        'look.wand': l.wand.name,
        'look.wings': l.wings.name,
        'look.shoes': l.shoes.name,
      },
      fallback: _painted,
    );
  }

  Widget _painted(BuildContext context) {
    final w = widget.size * 200 / 280;
    return RepaintBoundary(
      child: SizedBox(
        width: w,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _clock.controller,
          builder: (context, _) => CustomPaint(
            size: Size(w, widget.size),
            painter: PrincessPainter(
              look: widget.look,
              waving: widget.waving,
              t: widget.animate ? _clock.seconds : null,
            ),
          ),
        ),
      ),
    );
  }
}

class PrincessPainter extends CustomPainter {
  PrincessPainter({required this.look, this.waving = false, this.t});

  final AvatarLook look;
  final bool waving;
  final double? t;

  static const _ink = Color(0xFF4A2C3A);
  static const _head = Offset(100, 86);
  static const _headR = 46.0;

  double _wave(double period, [double phase = 0]) => t == null ? 0 : math.sin(2 * math.pi * (t! / period) + phase);

  Color get _skinLine => Color.lerp(artDarken(look.skin, 0.25), const Color(0xFF8A5A4A), 0.3)!;
  Color get _hairLine => Color.lerp(artDarken(look.hair, 0.2), const Color(0xFF4A2A3A), 0.25)!;
  Color get _dressLine => artOutline(look.dress);

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width / 200, size.height / 280);
    canvas.save();
    canvas.translate((size.width - 200 * s) / 2, (size.height - 280 * s) / 2);
    canvas.scale(s);

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(100, 272), width: 140, height: 12),
      artFillPaint(artAlpha(const Color(0xFF6B4C8C), 0.15)),
    );

    // idle sway around the feet
    canvas.save();
    canvas.translate(100, 270);
    canvas.rotate(_wave(3.4) * 0.022);
    canvas.translate(-100, -270);

    _backHair(canvas);
    _shoes(canvas);
    _skirt(canvas);
    _bodice(canvas);
    _wandArm(canvas);
    if (!waving) _otherArm(canvas);
    _neckAndHead(canvas);
    if (look.hairStyle == HairStyle.braids) _braids(canvas);
    _crown(canvas);
    if (waving) _otherArm(canvas);

    canvas.restore();
    canvas.restore();
  }

  // --------------------------------------------------------------------------
  Shader _hairShader(Rect r) => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [artLighten(look.hair, 0.08), look.hair, artDarken(look.hair, 0.04)],
  ).createShader(r);

  void _hairFill(Canvas canvas, Path p, {double stroke = 2.6}) {
    artFillStroke(canvas, p, look.hair, outline: _hairLine, stroke: stroke, shader: _hairShader(p.getBounds()));
  }

  void _backHair(Canvas canvas) {
    final sway = _wave(3.4, 0.6) * 2;
    switch (look.hairStyle) {
      case HairStyle.long:
        final p = Path()
          ..moveTo(100, 36)
          ..cubicTo(52, 34, 40, 70, 44, 110)
          ..cubicTo(46, 140, 34 + sway, 168, 38 + sway, 196)
          ..quadraticBezierTo(48 + sway, 206, 56 + sway, 194)
          ..quadraticBezierTo(64 + sway, 204, 74 + sway, 192)
          ..lineTo(126 + sway, 192)
          ..quadraticBezierTo(136 + sway, 204, 144 + sway, 194)
          ..quadraticBezierTo(152 + sway, 206, 162 + sway, 196)
          ..cubicTo(166 + sway, 168, 154, 140, 156, 110)
          ..cubicTo(160, 70, 148, 34, 100, 36)
          ..close();
        _hairFill(canvas, p);
        final strand = artStrokePaint(artAlpha(artDarken(look.hair, 0.1), 0.6), 2);
        canvas.drawPath(
          Path()
            ..moveTo(52, 120)
            ..quadraticBezierTo(46, 160, 50 + sway, 188),
          strand,
        );
        canvas.drawPath(
          Path()
            ..moveTo(148, 120)
            ..quadraticBezierTo(154, 160, 150 + sway, 188),
          strand,
        );
      case HairStyle.bun:
        final bun = Rect.fromCircle(center: const Offset(100, 36), radius: 20);
        _hairFill(canvas, Path()..addOval(bun));
        canvas.drawArc(
          bun.deflate(6),
          math.pi * 1.1,
          math.pi * 0.7,
          false,
          artStrokePaint(artAlpha(artLighten(look.hair, 0.2), 0.8), 2),
        );
        _hairFill(canvas, Path()..addOval(Rect.fromCircle(center: _head + const Offset(0, -2), radius: _headR + 4)));
      case HairStyle.braids:
        _hairFill(canvas, Path()..addOval(Rect.fromCircle(center: _head + const Offset(0, -2), radius: _headR + 4)));
      case HairStyle.curly:
        var p = Path()..addOval(Rect.fromCircle(center: _head + const Offset(0, 4), radius: _headR + 8));
        for (var i = 0; i < 13; i++) {
          final a = -math.pi * 0.1 + i * math.pi * 1.2 / 12;
          final c = _head + Offset(math.cos(a) * 54, math.sin(a) * 50 + 12) + Offset(0, a > 0.4 && a < 2.7 ? 18 : 0);
          p = Path.combine(
            PathOperation.union,
            p,
            Path()..addOval(Rect.fromCircle(center: c + Offset(sway * 0.5, 0), radius: 17)),
          );
        }
        for (var i = 0; i < 7; i++) {
          final a = math.pi + i * math.pi / 6;
          final c = _head + Offset(math.cos(a) * 50, math.sin(a) * 48);
          p = Path.combine(PathOperation.union, p, Path()..addOval(Rect.fromCircle(center: c, radius: 15)));
        }
        _hairFill(canvas, p);
        final curl = artStrokePaint(artAlpha(artLighten(look.hair, 0.15), 0.7), 2);
        for (var i = 0; i < 6; i++) {
          final a = 0.2 + i * 0.55;
          final c = _head + Offset(math.cos(a) * 56, math.sin(a) * 52 + 18);
          canvas.drawArc(Rect.fromCircle(center: c, radius: 7), 3.5, 3.2, false, curl);
        }
      case HairStyle.short:
        final p = Path()
          ..moveTo(100, 36)
          ..cubicTo(50, 34, 42, 72, 46, 104)
          ..quadraticBezierTo(48, 128, 62, 128)
          ..lineTo(138, 128)
          ..quadraticBezierTo(152, 128, 154, 104)
          ..cubicTo(158, 72, 150, 34, 100, 36)
          ..close();
        _hairFill(canvas, p);
    }
  }

  void _shoes(Canvas canvas) {
    final shoe = artDarken(look.dress, 0.12);
    for (final dx in [-1.0, 1.0]) {
      final r = Rect.fromCenter(center: Offset(100 + dx * 15, 264), width: 26, height: 14);
      artFillStroke(canvas, Path()..addOval(r), shoe, stroke: 2.4, shader: artBallGrad(r, shoe));
      canvas.drawCircle(Offset(100 + dx * 15, 260), 2.6, artFillPaint(look.dressAccent));
    }
  }

  void _skirt(Canvas canvas) {
    final swing = _wave(3.4, 0.9) * 2.5;
    final d = look.dress;
    final line = _dressLine;
    // under-skirt (petticoat) layer
    final under = Path()..moveTo(80, 168);
    under.cubicTo(60, 200, 34 + swing, 228, 28 + swing, 256);
    _scallop(under, Offset(28 + swing, 256), Offset(172 + swing, 256), 8, 6);
    under
      ..cubicTo(166 + swing, 228, 140, 200, 120, 168)
      ..close();
    final dLight = Color.lerp(look.dressAccent, const Color(0xFFFFFFFF), 0.45)!;
    artFillStroke(canvas, under, dLight, outline: artOutline(dLight), stroke: 2.4);

    // main skirt
    final skirt = Path()..moveTo(80, 166);
    skirt.cubicTo(62, 196, 40 + swing, 220, 34 + swing, 246);
    _scallop(skirt, Offset(34 + swing, 246), Offset(166 + swing, 246), 6, 8);
    skirt
      ..cubicTo(160 + swing, 220, 138, 196, 120, 166)
      ..close();
    final r = skirt.getBounds();
    artFillStroke(
      canvas,
      skirt,
      d,
      outline: line,
      stroke: 2.6,
      shader: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [artLighten(d, 0.08), d, artDarken(d, 0.06)],
      ).createShader(r),
    );
    canvas.save();
    canvas.clipPath(skirt);
    // folds
    final fold = artStrokePaint(artAlpha(artDarken(d, 0.14), 0.45), 2.2);
    for (final f in [-34.0, -12.0, 12.0, 34.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(100 + f * 0.25, 176)
          ..quadraticBezierTo(100 + f * 0.8, 210, 100 + f * 1.3 + swing, 250),
        fold,
      );
    }
    // shine
    canvas.drawPath(
      Path()
        ..moveTo(78, 180)
        ..quadraticBezierTo(62, 206, 52 + swing, 232),
      artStrokePaint(artAlpha(const Color(0xFFFFFFFF), 0.45), 4),
    );
    // trim band at hem
    final band = Path()..moveTo(20, 232 + 0);
    band.quadraticBezierTo(100 + swing, 246, 180, 232);
    canvas.drawPath(band, artStrokePaint(artAlpha(look.dressAccent, 0.9), 5));
    // little stars on the skirt
    for (final pos in const [Offset(70, 214), Offset(100, 222), Offset(130, 214), Offset(86, 196), Offset(116, 196)]) {
      canvas.drawPath(artStarPath(pos + Offset(swing * (pos.dy - 166) / 80, 0), 4.2), artFillPaint(look.dressAccent));
    }
    canvas.restore();
  }

  void _scallop(Path p, Offset a, Offset b, int n, double depth) {
    final w = (b.dx - a.dx) / n;
    for (var i = 0; i < n; i++) {
      final x0 = a.dx + w * i;
      final y0 = a.dy + (b.dy - a.dy) * i / n;
      final y1 = a.dy + (b.dy - a.dy) * (i + 1) / n;
      p.quadraticBezierTo(x0 + w / 2, y0 + depth * 1.6 + (y1 - y0) / 2, x0 + w, y1);
    }
  }

  void _bodice(Canvas canvas) {
    final d = look.dress;
    final line = _dressLine;
    // sleeves (behind bodice)
    for (final dx in [-1.0, 1.0]) {
      final r = Rect.fromCircle(center: Offset(100 + dx * 22, 148), radius: 12.5);
      artFillStroke(
        canvas,
        Path()..addOval(r),
        d,
        outline: line,
        stroke: 2.4,
        shader: artBallGrad(r, artLighten(d, 0.04)),
      );
      canvas.drawArc(
        r.deflate(4),
        math.pi * 1.1,
        0.9,
        false,
        artStrokePaint(artAlpha(const Color(0xFFFFFFFF), 0.6), 2),
      );
    }
    final b = Path()
      ..moveTo(84, 140)
      ..quadraticBezierTo(100, 146, 116, 140)
      ..quadraticBezierTo(120, 156, 118, 170)
      ..quadraticBezierTo(100, 176, 82, 170)
      ..quadraticBezierTo(80, 156, 84, 140)
      ..close();
    artFillStroke(canvas, b, d, outline: line, stroke: 2.4, shader: artVGrad(b.getBounds(), d));
    // sash + bow
    final a = look.dressAccent;
    final sash = Path()
      ..moveTo(81, 163)
      ..quadraticBezierTo(100, 169, 119, 163)
      ..lineTo(119, 171)
      ..quadraticBezierTo(100, 177, 81, 171)
      ..close();
    artFillStroke(canvas, sash, a, stroke: 2);
    // neckline gem
    final gem = Path()
      ..moveTo(100, 145)
      ..lineTo(105, 150)
      ..lineTo(100, 156)
      ..lineTo(95, 150)
      ..close();
    artFillStroke(canvas, gem, a, stroke: 1.8);
    canvas.drawCircle(const Offset(98.5, 149), 1.2, artFillPaint(const Color(0xFFFFFFFF)));
  }

  void _arm(Canvas canvas, Offset shoulder, Offset elbow, Offset hand) {
    final skin = look.skin;
    final path = Path()
      ..moveTo(shoulder.dx, shoulder.dy)
      ..quadraticBezierTo(elbow.dx, elbow.dy, hand.dx, hand.dy);
    canvas.drawPath(path, artStrokePaint(_skinLine, 11));
    canvas.drawPath(path, artStrokePaint(skin, 6.6));
    final hr = Rect.fromCircle(center: hand, radius: 6.2);
    artFillStroke(canvas, Path()..addOval(hr), skin, outline: _skinLine, stroke: 2.2);
  }

  void _wandArm(Canvas canvas) {
    // viewer's left arm holds the wand
    const hand = Offset(66, 188);
    // wand stick
    final wc = look.wandColor;
    const top = Offset(40, 140);
    _arm(canvas, const Offset(80, 152), const Offset(66, 170), hand);
    final stickLine = artOutline(Color.lerp(wc, const Color(0xFFE8D8FF), 0.5)!);
    canvas.drawLine(hand + const Offset(5, 10), top, artStrokePaint(stickLine, 6));
    canvas.drawLine(hand + const Offset(5, 10), top, artStrokePaint(const Color(0xFFFFF6FF), 3.2));
    // curled fingers over the stick
    final fingers = RRect.fromRectAndRadius(
      Rect.fromCenter(center: hand + const Offset(0.5, 1.5), width: 11, height: 9),
      const Radius.circular(4.5),
    );
    artFillStroke(canvas, Path()..addRRect(fingers), look.skin, outline: _skinLine, stroke: 2);
    _wandTopper(canvas, top, wc);
    // magic sparkles
    for (var i = 0; i < 3; i++) {
      final ph = t == null ? 0.6 : (0.5 + 0.5 * math.sin(t! * 3 + i * 2.1));
      final pos = top + [const Offset(-16, -14), const Offset(14, -18), const Offset(-20, 10)][i];
      canvas.drawPath(
        artSparklePath(pos, 2.5 + 3.5 * ph),
        artFillPaint(artAlpha(i.isEven ? wc : look.dressAccent, 0.4 + 0.6 * ph)),
      );
    }
  }

  void _wandTopper(Canvas canvas, Offset c, Color wc) {
    final shader = artBallGrad(Rect.fromCircle(center: c, radius: 12), wc);
    switch (look.wand) {
      case WandStyle.star:
        artFillStroke(canvas, artStarPath(c, 13, innerRatio: 0.5, rotation: -0.2), wc, stroke: 2.4, shader: shader);
      case WandStyle.heart:
        artFillStroke(canvas, artHeartPath(c, 24), wc, stroke: 2.4, shader: shader);
      case WandStyle.moon:
        final m = Path.combine(
          PathOperation.difference,
          Path()..addOval(Rect.fromCircle(center: c, radius: 12)),
          Path()..addOval(Rect.fromCircle(center: c + const Offset(7, -5), radius: 10)),
        );
        artFillStroke(canvas, m, wc, stroke: 2.4, shader: shader);
      case WandStyle.flower:
        for (var i = 0; i < 5; i++) {
          final a = i * 2 * math.pi / 5 - math.pi / 2;
          final pr = Rect.fromCircle(center: c + Offset(math.cos(a), math.sin(a)) * 7.5, radius: 6.5);
          artFillStroke(canvas, Path()..addOval(pr), wc, stroke: 2);
        }
        canvas.drawCircle(c, 4.5, artFillPaint(const Color(0xFFFFC94A)));
    }
    canvas.drawCircle(c + const Offset(-3.5, -4), 2, artFillPaint(artAlpha(const Color(0xFFFFFFFF), 0.85)));
  }

  void _otherArm(Canvas canvas) {
    if (!waving) {
      _arm(canvas, const Offset(122, 152), const Offset(138, 170), const Offset(136, 190));
      return;
    }
    const shoulder = Offset(122, 150);
    const elbow = Offset(150, 140);
    final ang = _wave(0.8) * 0.45 - 0.15;
    final hand = elbow + Offset(math.sin(ang) * 30, -math.cos(ang) * 30);
    final path = Path()
      ..moveTo(shoulder.dx, shoulder.dy)
      ..quadraticBezierTo(elbow.dx + 4, elbow.dy + 4, hand.dx, hand.dy);
    canvas.drawPath(path, artStrokePaint(_skinLine, 11));
    canvas.drawPath(path, artStrokePaint(look.skin, 6.6));
    // open hand
    canvas.save();
    canvas.translate(hand.dx, hand.dy);
    canvas.rotate(ang);
    final palm = RRect.fromRectAndRadius(
      Rect.fromCenter(center: const Offset(0, -4), width: 14, height: 15),
      const Radius.circular(7),
    );
    artFillStroke(canvas, Path()..addRRect(palm), look.skin, outline: _skinLine, stroke: 2.2);
    final thumb = RRect.fromRectAndRadius(
      Rect.fromCenter(center: const Offset(-8, -1), width: 5, height: 10),
      const Radius.circular(2.5),
    );
    canvas.save();
    canvas.translate(-8, -1);
    canvas.rotate(-0.6);
    canvas.translate(8, 1);
    artFillStroke(canvas, Path()..addRRect(thumb), look.skin, outline: _skinLine, stroke: 2);
    canvas.restore();
    canvas.drawLine(const Offset(-2.5, -10), const Offset(-2.5, -6), artStrokePaint(artAlpha(_skinLine, 0.6), 1.4));
    canvas.drawLine(const Offset(2.5, -10), const Offset(2.5, -6), artStrokePaint(artAlpha(_skinLine, 0.6), 1.4));
    canvas.restore();
    // sleeve on top of the raised arm
    final sr = Rect.fromCircle(center: const Offset(122, 148), radius: 12.5);
    artFillStroke(
      canvas,
      Path()..addOval(sr),
      look.dress,
      outline: _dressLine,
      stroke: 2.4,
      shader: artBallGrad(sr, artLighten(look.dress, 0.04)),
    );
    canvas.drawArc(sr.deflate(4), math.pi * 1.1, 0.9, false, artStrokePaint(artAlpha(const Color(0xFFFFFFFF), 0.6), 2));
    // motion lines
    if (t != null) {
      final ml = artStrokePaint(artAlpha(look.dressAccent, 0.8), 2.2);
      canvas.drawArc(Rect.fromCircle(center: elbow, radius: 42), -math.pi / 2 - 0.5, 0.25, false, ml);
      canvas.drawArc(Rect.fromCircle(center: elbow, radius: 42), -math.pi / 2 + 0.35, 0.25, false, ml);
    }
  }

  void _neckAndHead(Canvas canvas) {
    final skin = look.skin;
    final line = _skinLine;
    // neck
    final neck = RRect.fromRectAndRadius(const Rect.fromLTWH(93, 122, 14, 22), const Radius.circular(5));
    artFillStroke(canvas, Path()..addRRect(neck), artDarken(skin, 0.04), outline: line, stroke: 2.2);

    // ears
    for (final dx in [-1.0, 1.0]) {
      final er = Rect.fromCenter(center: Offset(100 + dx * 45, 96), width: 14, height: 18);
      artFillStroke(canvas, Path()..addOval(er), skin, outline: line, stroke: 2.2);
    }
    // face
    final face = Path()
      ..moveTo(100, 40)
      ..cubicTo(130, 40, 146, 60, 146, 88)
      ..cubicTo(146, 116, 126, 134, 100, 134)
      ..cubicTo(74, 134, 54, 116, 54, 88)
      ..cubicTo(54, 60, 70, 40, 100, 40)
      ..close();
    artFillStroke(
      canvas,
      face,
      skin,
      outline: line,
      stroke: 2.6,
      shader: RadialGradient(
        center: const Alignment(0, -0.2),
        radius: 0.8,
        colors: [artLighten(skin, 0.04), skin, artDarken(skin, 0.03)],
      ).createShader(face.getBounds()),
    );

    // earrings
    for (final dx in [-1.0, 1.0]) {
      canvas.drawCircle(Offset(100 + dx * 46, 108), 2.8, artFillPaint(look.dressAccent));
    }

    // cheeks
    final blush = artAlpha(const Color(0xFFFF7FA0), 0.32);
    canvas.drawOval(Rect.fromCenter(center: const Offset(72, 110), width: 18, height: 10), artFillPaint(blush));
    canvas.drawOval(Rect.fromCenter(center: const Offset(128, 110), width: 18, height: 10), artFillPaint(blush));

    _eyes(canvas);
    // nose
    canvas.drawPath(
      Path()
        ..moveTo(98, 106)
        ..quadraticBezierTo(100, 108.5, 102, 106),
      artStrokePaint(artAlpha(line, 0.8), 2),
    );
    // mouth: open smile
    final m = Path()
      ..moveTo(92, 114)
      ..quadraticBezierTo(100, 116, 108, 114)
      ..quadraticBezierTo(106, 123, 100, 123)
      ..quadraticBezierTo(94, 123, 92, 114)
      ..close();
    artFillStroke(canvas, m, const Color(0xFFC2456A), outline: _ink, stroke: 2.2);
    canvas.save();
    canvas.clipPath(m);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(100, 123), width: 10, height: 7),
      artFillPaint(const Color(0xFFFF8FA8)),
    );
    canvas.restore();

    _bangs(canvas);
  }

  void _eyes(Canvas canvas) {
    final blink = t == null
        ? 1.0
        : (() {
            final ph = t! % 4.1;
            return ph < 0.16 ? (ph / 0.16 * 2 - 1).abs() : 1.0;
          })();
    for (final dx in [-1.0, 1.0]) {
      final c = Offset(100 + dx * 19, 96);
      if (blink < 0.25) {
        canvas.drawPath(
          Path()
            ..moveTo(c.dx - 8, c.dy)
            ..quadraticBezierTo(c.dx, c.dy + 6, c.dx + 8, c.dy),
          artStrokePaint(_ink, 3),
        );
        continue;
      }
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.scale(1, blink);
      final r = Rect.fromCenter(center: Offset.zero, width: 17, height: 22);
      canvas.drawOval(
        r,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [const Color(0xFF241521), look.eyes, artLighten(look.eyes, 0.2)],
            stops: const [0.2, 0.65, 1],
          ).createShader(r),
      );
      canvas.drawOval(r, artStrokePaint(_ink, 2));
      canvas.drawCircle(const Offset(3.2, -4.5), 4, artFillPaint(const Color(0xFFFFFFFF)));
      canvas.drawCircle(const Offset(-3.5, 5), 1.8, artFillPaint(artAlpha(const Color(0xFFFFFFFF), 0.9)));
      canvas.restore();
      // lashes
      final lx = c.dx + dx * 8;
      final ly = c.dy - 6 * blink;
      canvas.drawLine(Offset(lx, ly), Offset(lx + dx * 5, ly - 3), artStrokePaint(_ink, 2.4));
      canvas.drawLine(Offset(lx - dx * 1.5, ly - 4 * blink), Offset(lx + dx * 3, ly - 8), artStrokePaint(_ink, 2.2));
      // brows
      canvas.drawPath(
        Path()
          ..moveTo(c.dx - 6, c.dy - 19)
          ..quadraticBezierTo(c.dx, c.dy - 22, c.dx + 6, c.dy - 19),
        artStrokePaint(artAlpha(_hairLine, 0.8), 2.2),
      );
    }
  }

  void _bangs(Canvas canvas) {
    final style = look.hairStyle;
    if (style == HairStyle.curly) {
      var p = Path();
      for (var i = 0; i < 7; i++) {
        final a = math.pi * 1.05 + i * math.pi * 0.9 / 6;
        final c = _head + Offset(math.cos(a) * 38, math.sin(a) * 36 + 2);
        p = Path.combine(PathOperation.union, p, Path()..addOval(Rect.fromCircle(center: c, radius: 13)));
      }
      p = Path.combine(
        PathOperation.union,
        p,
        Path()..addArc(Rect.fromCircle(center: _head, radius: 48), math.pi * 1.02, math.pi * 0.96),
      );
      _hairFill(canvas, p);
      return;
    }
    final p = Path()..moveTo(51, 100);
    p.arcTo(Rect.fromCircle(center: _head + const Offset(0, 1), radius: 50), math.pi * 0.98, math.pi * 1.04, false);
    if (style == HairStyle.short) {
      p
        ..lineTo(150, 104)
        ..quadraticBezierTo(148, 74, 132, 66)
        ..quadraticBezierTo(124, 76, 112, 74)
        ..quadraticBezierTo(106, 64, 100, 62)
        ..quadraticBezierTo(94, 74, 82, 74)
        ..quadraticBezierTo(74, 66, 66, 66)
        ..quadraticBezierTo(52, 78, 51, 100)
        ..close();
    } else {
      p
        ..lineTo(150, 112)
        ..quadraticBezierTo(152, 72, 118, 56)
        ..quadraticBezierTo(122, 68, 116, 76)
        ..quadraticBezierTo(112, 64, 108, 60)
        ..quadraticBezierTo(94, 80, 68, 80)
        ..quadraticBezierTo(55, 88, 51, 112)
        ..close();
    }
    _hairFill(canvas, p);
    // shine band
    canvas.save();
    canvas.clipPath(p);
    canvas.drawArc(
      Rect.fromCircle(center: _head + const Offset(0, 4), radius: 40),
      math.pi * 1.2,
      math.pi * 0.25,
      false,
      artStrokePaint(artAlpha(const Color(0xFFFFFFFF), 0.4), 4),
    );
    canvas.drawArc(
      Rect.fromCircle(center: _head + const Offset(0, 4), radius: 40),
      math.pi * 1.55,
      math.pi * 0.2,
      false,
      artStrokePaint(artAlpha(const Color(0xFFFFFFFF), 0.4), 4),
    );
    canvas.restore();
  }

  void _braids(Canvas canvas) {
    final sway = _wave(3.4, 0.6) * 1.5;
    for (final dx in [-1.0, 1.0]) {
      for (var i = 0; i < 6; i++) {
        final c = Offset(100 + dx * (47 + i * 1.2) + sway * i / 5, 112 + i * 13.0);
        final r = Rect.fromCenter(center: c, width: 17 - i * 0.6, height: 15);
        _hairFill(canvas, Path()..addOval(r), stroke: 2.2);
        canvas.drawArc(
          r.deflate(3),
          math.pi * 1.1,
          1.2,
          false,
          artStrokePaint(artAlpha(artLighten(look.hair, 0.2), 0.7), 1.6),
        );
      }
      final end = Offset(100 + dx * 54 + sway, 190);
      // tuft
      final tuft = Path()
        ..moveTo(end.dx - 6, end.dy - 4)
        ..quadraticBezierTo(end.dx - 8, end.dy + 10, end.dx, end.dy + 14)
        ..quadraticBezierTo(end.dx + 8, end.dy + 10, end.dx + 6, end.dy - 4)
        ..close();
      _hairFill(canvas, tuft, stroke: 2.2);
      // bow
      final a = look.dressAccent;
      for (final s in [-1.0, 1.0]) {
        final bow = Path()
          ..moveTo(end.dx, end.dy - 5)
          ..quadraticBezierTo(end.dx + s * 10, end.dy - 13, end.dx + s * 10, end.dy - 5)
          ..quadraticBezierTo(end.dx + s * 10, end.dy + 3, end.dx, end.dy - 5)
          ..close();
        artFillStroke(canvas, bow, a, stroke: 1.8);
      }
      canvas.drawCircle(Offset(end.dx, end.dy - 5), 2.8, artFillPaint(artDarken(a, 0.05)));
    }
  }

  void _crown(Canvas canvas) {
    const gold = Color(0xFFFFCF4A);
    final a = look.dressAccent;
    final gem1 = Color.lerp(look.dress, const Color(0xFFFF5C9A), 0.4)!;
    switch (look.crown) {
      case CrownStyle.none:
        break;
      case CrownStyle.tiara:
        final p = Path()
          ..moveTo(72, 50)
          ..quadraticBezierTo(86, 42, 92, 36)
          ..lineTo(100, 22)
          ..lineTo(108, 36)
          ..quadraticBezierTo(114, 42, 128, 50)
          ..quadraticBezierTo(100, 40, 72, 50)
          ..close();
        artFillStroke(canvas, p, gold, stroke: 2.2, shader: artVGrad(p.getBounds(), gold, light: 0.12));
        canvas.drawCircle(const Offset(100, 38), 4.2, artFillPaint(gem1));
        canvas.drawCircle(const Offset(100, 38), 4.2, artStrokePaint(artOutline(gem1), 1.4));
        canvas.drawCircle(const Offset(98.6, 36.6), 1.3, artFillPaint(const Color(0xFFFFFFFF)));
        canvas.drawCircle(const Offset(84, 44.5), 2, artFillPaint(const Color(0xFFFFFFFF)));
        canvas.drawCircle(const Offset(116, 44.5), 2, artFillPaint(const Color(0xFFFFFFFF)));
      case CrownStyle.crown:
        final p = Path()
          ..moveTo(76, 46)
          ..lineTo(72, 20)
          ..lineTo(86, 32)
          ..lineTo(100, 14)
          ..lineTo(114, 32)
          ..lineTo(128, 20)
          ..lineTo(124, 46)
          ..quadraticBezierTo(100, 52, 76, 46)
          ..close();
        artFillStroke(canvas, p, gold, stroke: 2.4, shader: artVGrad(p.getBounds(), gold, light: 0.12));
        for (final c in const [Offset(72, 20), Offset(100, 14), Offset(128, 20)]) {
          canvas.drawCircle(c, 3.5, artFillPaint(const Color(0xFFFFF3C4)));
          canvas.drawCircle(c, 3.5, artStrokePaint(artOutline(gold), 1.4));
        }
        canvas.drawCircle(const Offset(100, 38), 4.5, artFillPaint(gem1));
        canvas.drawCircle(const Offset(86, 40), 3, artFillPaint(const Color(0xFF6FD3CF)));
        canvas.drawCircle(const Offset(114, 40), 3, artFillPaint(const Color(0xFF6FD3CF)));
      case CrownStyle.flowers:
        final cols = [a, const Color(0xFFFFFFFF), gem1, a, const Color(0xFFFFFFFF), gem1, a];
        for (var i = 0; i < 7; i++) {
          final ang = math.pi * 1.12 + i * math.pi * 0.76 / 6;
          final c = _head + Offset(math.cos(ang) * 47, math.sin(ang) * 45);
          // leaf
          canvas.drawOval(
            Rect.fromCenter(center: c + const Offset(6, 4), width: 9, height: 5),
            artFillPaint(const Color(0xFF8FD6A0)),
          );
          for (var k = 0; k < 5; k++) {
            final pa = k * 2 * math.pi / 5 + i;
            final pr = Rect.fromCircle(center: c + Offset(math.cos(pa), math.sin(pa)) * 4.5, radius: 4);
            canvas.drawOval(pr, artFillPaint(cols[i]));
            canvas.drawOval(pr, artStrokePaint(artAlpha(artOutline(cols[i]), 0.7), 1.1));
          }
          canvas.drawCircle(c, 2.6, artFillPaint(const Color(0xFFFFC94A)));
        }
      case CrownStyle.star:
        artFillStroke(
          canvas,
          artStarPath(const Offset(130, 46), 14, rotation: 0.25),
          gold,
          stroke: 2.4,
          shader: artBallGrad(const Rect.fromLTWH(116, 32, 28, 28), gold),
        );
        canvas.drawPath(artSparklePath(const Offset(126, 42), 3), artFillPaint(const Color(0xFFFFFFFF)));
        artFillStroke(canvas, artStarPath(const Offset(112, 38), 6, rotation: -0.2), a, stroke: 1.6);
    }
  }

  @override
  bool shouldRepaint(covariant PrincessPainter old) => old.t != t || old.look != look || old.waving != waving;
}
