// Small storybook props (icons) used by the mini-games.
// Each prop is drawn in a 100x100 unit box and scales to any size.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../graphics/graphic_image.dart';
import 'art_common.dart';

enum PropKind {
  star,
  heart,
  flower,
  crown,
  apple,
  basket,
  coin1,
  coin2,
  coin5,
  fish,
  bubble,
  wagon,
  locomotive,
  chestClosed,
  chestOpen,
  key,
  dragon,
  tree,
  mushroom,
  moon,
  sun,
  cloud,
  butterfly,
  shell,
  snowflake,
  candy,
  wand,
  mapPin,
  lock,
  gift,
  bridgePlank,
  stairStep,
  magnifier,
  book,
  feather,
  egg,
  leaf,
  castleSmall,
  door,
  bell,
  lantern,
}

/// French names of the props (for voice prompts / accessibility).
const Map<PropKind, String> propLabels = {
  PropKind.star: 'étoile',
  PropKind.heart: 'cœur',
  PropKind.flower: 'fleur',
  PropKind.crown: 'couronne',
  PropKind.apple: 'pomme',
  PropKind.basket: 'panier',
  PropKind.coin1: 'pièce de 1',
  PropKind.coin2: 'pièce de 2',
  PropKind.coin5: 'pièce de 5',
  PropKind.fish: 'poisson',
  PropKind.bubble: 'bulle',
  PropKind.wagon: 'wagon',
  PropKind.locomotive: 'locomotive',
  PropKind.chestClosed: 'coffre fermé',
  PropKind.chestOpen: 'coffre ouvert',
  PropKind.key: 'clé',
  PropKind.dragon: 'dragon',
  PropKind.tree: 'arbre',
  PropKind.mushroom: 'champignon',
  PropKind.moon: 'lune',
  PropKind.sun: 'soleil',
  PropKind.cloud: 'nuage',
  PropKind.butterfly: 'papillon',
  PropKind.shell: 'coquillage',
  PropKind.snowflake: 'flocon',
  PropKind.candy: 'bonbon',
  PropKind.wand: 'baguette magique',
  PropKind.mapPin: 'repère',
  PropKind.lock: 'cadenas',
  PropKind.gift: 'cadeau',
  PropKind.bridgePlank: 'planche',
  PropKind.stairStep: 'marche',
  PropKind.magnifier: 'loupe',
  PropKind.book: 'livre',
  PropKind.feather: 'plume',
  PropKind.egg: 'œuf',
  PropKind.leaf: 'feuille',
  PropKind.castleSmall: 'château',
  PropKind.door: 'porte',
  PropKind.bell: 'cloche',
  PropKind.lantern: 'lanterne',
};

/// A single illustrated prop. [color] overrides the prop's main color.
class Prop extends StatelessWidget {
  const Prop({super.key, required this.kind, this.size = 96, this.color});

  final PropKind kind;
  final double size;
  final Color? color;

  /// Default main color for each prop.
  static Color defaultColor(PropKind kind) => switch (kind) {
    PropKind.star ||
    PropKind.crown ||
    PropKind.coin5 ||
    PropKind.key ||
    PropKind.bell ||
    PropKind.sun => const Color(0xFFFFCF45),
    PropKind.heart => const Color(0xFFFF6F9F),
    PropKind.flower => const Color(0xFFFF9FCB),
    PropKind.apple => const Color(0xFFFF5D6C),
    PropKind.basket || PropKind.bridgePlank || PropKind.door => const Color(0xFFD9A066),
    PropKind.coin1 => const Color(0xFFFFCF45),
    PropKind.coin2 => const Color(0xFFD8DCE6),
    PropKind.fish => const Color(0xFFFFA45C),
    PropKind.bubble => const Color(0xFF9FE3F5),
    PropKind.wagon => const Color(0xFF8FC8FF),
    PropKind.locomotive => const Color(0xFFFF7E9D),
    PropKind.chestClosed || PropKind.chestOpen => const Color(0xFFC98A55),
    PropKind.dragon => const Color(0xFF7FD6A8),
    PropKind.tree || PropKind.leaf => const Color(0xFF7FCF84),
    PropKind.mushroom => const Color(0xFFFF6F7F),
    PropKind.moon => const Color(0xFFFFE27A),
    PropKind.cloud => const Color(0xFFFFFFFF),
    PropKind.butterfly => const Color(0xFFB794F6),
    PropKind.shell => const Color(0xFFFFC2CF),
    PropKind.snowflake => const Color(0xFF8FD0FF),
    PropKind.candy => const Color(0xFFFF8FC0),
    PropKind.wand => const Color(0xFFFFCF45),
    PropKind.mapPin => const Color(0xFFFF5D8A),
    PropKind.lock => const Color(0xFFFFC94A),
    PropKind.gift => const Color(0xFF9F86FF),
    PropKind.stairStep => const Color(0xFFD7CFE6),
    PropKind.magnifier => const Color(0xFF9F86FF),
    PropKind.book => const Color(0xFF6FC7D6),
    PropKind.feather => const Color(0xFFB794F6),
    PropKind.egg => const Color(0xFFFFF3DC),
    PropKind.castleSmall => const Color(0xFFFBE3F0),
    PropKind.lantern => const Color(0xFFFFD86B),
  };

  /// Identifiant de l'illustration remplaçable (`icons/props/<nom>`), ou
  /// null quand le dessin programmatique doit rester : les pièces de
  /// monnaie portent leur valeur, et quelques objets n'ont pas d'image.
  static String? graphicId(PropKind kind) => switch (kind) {
    PropKind.coin1 || PropKind.coin2 || PropKind.coin5 => null,
    PropKind.crown || PropKind.dragon || PropKind.wand || PropKind.castleSmall => null,
    PropKind.chestClosed => 'icons/props/chest_closed',
    PropKind.chestOpen => 'icons/props/chest_open',
    PropKind.mapPin => 'icons/props/map_pin',
    PropKind.bridgePlank => 'icons/props/bridge_plank',
    PropKind.stairStep => 'icons/props/stair_step',
    _ => 'icons/props/${kind.name}',
  };

  Widget _painted(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(size: Size.square(size), painter: PropPainter(kind, color ?? defaultColor(kind))),
  );

  @override
  Widget build(BuildContext context) {
    final id = graphicId(kind);
    // Une couleur imposée (trophée grisé…) garde le dessin programmatique.
    if (id == null || color != null) return _painted(context);
    return GraphicImage(id, size: size, fallback: _painted);
  }
}

class PropPainter extends CustomPainter {
  PropPainter(this.kind, this.color);

  final PropKind kind;
  final Color color;

  static const _ink = Color(0xFF4A2C4E);
  static const _white = Color(0xFFFFFFFF);
  static const _gold = Color(0xFFFFCF45);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 100;
    canvas.save();
    canvas.translate((size.width - 100 * s) / 2, (size.height - 100 * s) / 2);
    canvas.scale(s);
    switch (kind) {
      case PropKind.star:
        _star(canvas);
      case PropKind.heart:
        _heart(canvas);
      case PropKind.flower:
        _flower(canvas);
      case PropKind.crown:
        _crown(canvas);
      case PropKind.apple:
        _apple(canvas);
      case PropKind.basket:
        _basket(canvas);
      case PropKind.coin1:
        _coin(canvas, '1', color, const Color(0xFFD8DCE6));
      case PropKind.coin2:
        _coin(canvas, '2', color, _gold);
      case PropKind.coin5:
        _coin(canvas, '5', color, null);
      case PropKind.fish:
        _fish(canvas);
      case PropKind.bubble:
        _bubble(canvas);
      case PropKind.wagon:
        _wagon(canvas);
      case PropKind.locomotive:
        _locomotive(canvas);
      case PropKind.chestClosed:
        _chest(canvas, false);
      case PropKind.chestOpen:
        _chest(canvas, true);
      case PropKind.key:
        _key(canvas);
      case PropKind.dragon:
        _dragon(canvas);
      case PropKind.tree:
        _tree(canvas);
      case PropKind.mushroom:
        _mushroom(canvas);
      case PropKind.moon:
        _moon(canvas);
      case PropKind.sun:
        _sun(canvas);
      case PropKind.cloud:
        _cloud(canvas);
      case PropKind.butterfly:
        _butterfly(canvas);
      case PropKind.shell:
        _shell(canvas);
      case PropKind.snowflake:
        _snowflake(canvas);
      case PropKind.candy:
        _candy(canvas);
      case PropKind.wand:
        _wand(canvas);
      case PropKind.mapPin:
        _mapPin(canvas);
      case PropKind.lock:
        _lock(canvas);
      case PropKind.gift:
        _gift(canvas);
      case PropKind.bridgePlank:
        _plank(canvas);
      case PropKind.stairStep:
        _step(canvas);
      case PropKind.magnifier:
        _magnifier(canvas);
      case PropKind.book:
        _book(canvas);
      case PropKind.feather:
        _feather(canvas);
      case PropKind.egg:
        _egg(canvas);
      case PropKind.leaf:
        _leaf(canvas);
      case PropKind.castleSmall:
        _castle(canvas);
      case PropKind.door:
        _door(canvas);
      case PropKind.bell:
        _bell(canvas);
      case PropKind.lantern:
        _lantern(canvas);
    }
    canvas.restore();
  }

  // ---- helpers --------------------------------------------------------------
  void _f(Canvas canvas, Path p, Color c, {double stroke = 3, bool ball = true}) {
    artFillStroke(
      canvas,
      p,
      c,
      stroke: stroke,
      shader: ball ? artBallGrad(p.getBounds(), c) : artVGrad(p.getBounds(), c),
    );
  }

  void _shine(Canvas canvas, Offset c, double w, double h, [double rot = -0.5]) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(rot);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: w, height: h), artFillPaint(artAlpha(_white, 0.75)));
    canvas.restore();
  }

  void _face(Canvas canvas, Offset c, double scale, {bool blush = true}) {
    final e = artFillPaint(_ink);
    canvas.drawOval(Rect.fromCenter(center: c + Offset(-7, -2) * scale, width: 4.5 * scale, height: 6 * scale), e);
    canvas.drawOval(Rect.fromCenter(center: c + Offset(7, -2) * scale, width: 4.5 * scale, height: 6 * scale), e);
    canvas.drawCircle(c + Offset(-6.2, -3.4) * scale, 1.2 * scale, artFillPaint(_white));
    canvas.drawCircle(c + Offset(7.8, -3.4) * scale, 1.2 * scale, artFillPaint(_white));
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - 3.5 * scale, c.dy + 3 * scale)
        ..quadraticBezierTo(c.dx, c.dy + 6.5 * scale, c.dx + 3.5 * scale, c.dy + 3 * scale),
      artStrokePaint(_ink, 1.8 * scale),
    );
    if (blush) {
      final b = artFillPaint(artAlpha(const Color(0xFFFF7FA0), 0.45));
      canvas.drawOval(Rect.fromCenter(center: c + Offset(-12, 3) * scale, width: 6 * scale, height: 3.5 * scale), b);
      canvas.drawOval(Rect.fromCenter(center: c + Offset(12, 3) * scale, width: 6 * scale, height: 3.5 * scale), b);
    }
  }

  void _wheel(Canvas canvas, Offset c, double r) {
    artFillStroke(canvas, Path()..addOval(Rect.fromCircle(center: c, radius: r)), const Color(0xFF7A6890), stroke: 2.4);
    canvas.drawCircle(c, r * 0.55, artFillPaint(const Color(0xFFE8E0F4)));
    canvas.drawCircle(c, r * 0.22, artFillPaint(const Color(0xFF7A6890)));
  }

  // ---- props ----------------------------------------------------------------
  void _star(Canvas canvas) {
    final p = artStarPath(const Offset(50, 54), 44, innerRatio: 0.5);
    _f(canvas, p, color);
    _face(canvas, const Offset(50, 56), 1.0);
    _shine(canvas, const Offset(37, 36), 8, 4);
  }

  void _heart(Canvas canvas) {
    final p = artHeartPath(const Offset(50, 52), 84);
    _f(canvas, p, color);
    _shine(canvas, const Offset(28, 32), 14, 7, -0.7);
  }

  void _flower(Canvas canvas) {
    const leafC = Color(0xFF7FCF84);
    canvas.drawPath(
      Path()
        ..moveTo(50, 60)
        ..quadraticBezierTo(46, 78, 50, 96),
      artStrokePaint(artOutline(leafC), 6),
    );
    canvas.drawPath(
      Path()
        ..moveTo(50, 60)
        ..quadraticBezierTo(46, 78, 50, 96),
      artStrokePaint(leafC, 3.4),
    );
    final leaf = Path()
      ..moveTo(49, 84)
      ..quadraticBezierTo(60, 70, 72, 76)
      ..quadraticBezierTo(62, 88, 49, 84)
      ..close();
    _f(canvas, leaf, leafC, stroke: 2.4);
    for (var i = 0; i < 5; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / 5;
      final c = const Offset(50, 40) + Offset(math.cos(a), math.sin(a)) * 17;
      _f(canvas, Path()..addOval(Rect.fromCircle(center: c, radius: 14)), color, stroke: 2.6);
    }
    _f(
      canvas,
      Path()..addOval(Rect.fromCircle(center: const Offset(50, 40), radius: 11)),
      const Color(0xFFFFD45A),
      stroke: 2.4,
    );
    _face(canvas, const Offset(50, 41), 0.55, blush: false);
  }

  void _crown(Canvas canvas) {
    final p = Path()
      ..moveTo(16, 78)
      ..lineTo(10, 30)
      ..lineTo(32, 50)
      ..lineTo(50, 20)
      ..lineTo(68, 50)
      ..lineTo(90, 30)
      ..lineTo(84, 78)
      ..quadraticBezierTo(50, 86, 16, 78)
      ..close();
    _f(canvas, p, color, ball: false);
    final band = Path()
      ..moveTo(17, 68)
      ..quadraticBezierTo(50, 76, 83, 68)
      ..lineTo(84, 78)
      ..quadraticBezierTo(50, 86, 16, 78)
      ..close();
    artFillStroke(canvas, band, artDarken(color, 0.06), stroke: 2.4);
    for (final c in const [Offset(10, 30), Offset(50, 20), Offset(90, 30)]) {
      _f(canvas, Path()..addOval(Rect.fromCircle(center: c, radius: 6)), const Color(0xFFFFF3C4), stroke: 2);
    }
    _f(
      canvas,
      Path()..addOval(Rect.fromCircle(center: const Offset(50, 56), radius: 8)),
      const Color(0xFFFF6F9F),
      stroke: 2.2,
    );
    _f(
      canvas,
      Path()..addOval(Rect.fromCircle(center: const Offset(30, 62), radius: 5)),
      const Color(0xFF6FD3CF),
      stroke: 2,
    );
    _f(
      canvas,
      Path()..addOval(Rect.fromCircle(center: const Offset(70, 62), radius: 5)),
      const Color(0xFFB794F6),
      stroke: 2,
    );
  }

  void _apple(Canvas canvas) {
    final p = Path()
      ..moveTo(50, 30)
      ..cubicTo(64, 20, 90, 26, 88, 54)
      ..cubicTo(86, 80, 66, 94, 50, 86)
      ..cubicTo(34, 94, 14, 80, 12, 54)
      ..cubicTo(10, 26, 36, 20, 50, 30)
      ..close();
    _f(canvas, p, color);
    canvas.drawLine(const Offset(50, 32), const Offset(54, 14), artStrokePaint(const Color(0xFF8A5A3A), 4));
    final leaf = Path()
      ..moveTo(55, 20)
      ..quadraticBezierTo(66, 6, 80, 12)
      ..quadraticBezierTo(70, 26, 55, 20)
      ..close();
    _f(canvas, leaf, const Color(0xFF7FCF84), stroke: 2.4);
    _shine(canvas, const Offset(28, 44), 9, 16, 0.4);
  }

  void _basket(Canvas canvas) {
    final c = color;
    canvas.drawArc(const Rect.fromLTWH(22, 12, 56, 64), math.pi, math.pi, false, artStrokePaint(artOutline(c), 9));
    canvas.drawArc(const Rect.fromLTWH(22, 12, 56, 64), math.pi, math.pi, false, artStrokePaint(c, 5));
    final body = Path()
      ..moveTo(10, 44)
      ..lineTo(90, 44)
      ..lineTo(80, 88)
      ..quadraticBezierTo(50, 94, 20, 88)
      ..close();
    _f(canvas, body, c, ball: false);
    canvas.save();
    canvas.clipPath(body);
    final weave = artStrokePaint(artAlpha(artDarken(c, 0.2), 0.7), 2);
    for (var y = 54.0; y < 94; y += 10) {
      canvas.drawLine(Offset(0, y), Offset(100, y), weave);
    }
    for (var x = 10.0; x < 95; x += 10) {
      for (var y = 44.0; y < 94; y += 20) {
        canvas.drawLine(Offset(x, y), Offset(x, y + 10), weave);
        canvas.drawLine(Offset(x + 5, y + 10), Offset(x + 5, y + 20), weave);
      }
    }
    canvas.restore();
    final rim = RRect.fromRectAndRadius(const Rect.fromLTWH(6, 38, 88, 12), const Radius.circular(6));
    _f(canvas, Path()..addRRect(rim), artLighten(c, 0.05), stroke: 2.6, ball: false);
  }

  void _coin(Canvas canvas, String label, Color center, Color? ring) {
    const c = Offset(50, 50);
    final rimColor = ring ?? center;
    _f(canvas, Path()..addOval(Rect.fromCircle(center: c, radius: 44)), rimColor);
    final inner = Path()..addOval(Rect.fromCircle(center: c, radius: ring == null ? 36 : 30));
    artFillStroke(
      canvas,
      inner,
      center,
      stroke: 2,
      outline: artAlpha(artOutline(center), 0.7),
      shader: artBallGrad(inner.getBounds(), center, light: 0.12),
    );
    // little stars around the rim
    for (var i = 0; i < 8; i++) {
      final a = -math.pi / 2 + i * math.pi / 4;
      canvas.drawPath(
        artStarPath(c + Offset(math.cos(a), math.sin(a)) * (ring == null ? 40 : 37.5), 3.2),
        artFillPaint(artAlpha(artDarken(rimColor, 0.18), 0.8)),
      );
    }
    final digit = artDigitPath(label, c, 34);
    canvas.drawPath(digit, artStrokePaint(artLighten(center, 0.22), 12));
    canvas.drawPath(digit, artStrokePaint(artDarken(center, 0.42), 6.5));
    _shine(canvas, const Offset(28, 26), 12, 6, -0.7);
  }

  void _fish(Canvas canvas) {
    final tail = Path()
      ..moveTo(70, 50)
      ..lineTo(94, 30)
      ..quadraticBezierTo(88, 50, 94, 70)
      ..close();
    _f(canvas, tail, artDarken(color, 0.04), stroke: 2.6);
    final fin = Path()
      ..moveTo(36, 30)
      ..quadraticBezierTo(48, 14, 62, 30)
      ..close();
    _f(canvas, fin, artDarken(color, 0.04), stroke: 2.6);
    final body = Path()
      ..moveTo(8, 52)
      ..cubicTo(14, 26, 60, 18, 76, 50)
      ..cubicTo(60, 82, 14, 76, 8, 52)
      ..close();
    _f(canvas, body, color);
    canvas.save();
    canvas.clipPath(body);
    final st = artStrokePaint(artAlpha(_white, 0.55), 5);
    canvas.drawArc(const Rect.fromLTWH(30, 26, 20, 50), -1.2, 2.4, false, st);
    canvas.drawArc(const Rect.fromLTWH(46, 28, 18, 46), -1.2, 2.4, false, st);
    canvas.restore();
    canvas.drawCircle(const Offset(24, 46), 6, artFillPaint(_white));
    canvas.drawCircle(const Offset(23, 46), 4, artFillPaint(_ink));
    canvas.drawCircle(const Offset(22, 44.5), 1.5, artFillPaint(_white));
    canvas.drawPath(
      Path()
        ..moveTo(12, 58)
        ..quadraticBezierTo(16, 62, 20, 59),
      artStrokePaint(_ink, 2),
    );
    final pf = Path()
      ..moveTo(40, 58)
      ..quadraticBezierTo(48, 70, 56, 60)
      ..close();
    artFillStroke(canvas, pf, artLighten(color, 0.08), stroke: 2);
  }

  void _bubble(Canvas canvas) {
    const c = Offset(50, 50);
    final r = Rect.fromCircle(center: c, radius: 44);
    canvas.drawOval(
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.2, 0.3),
          colors: [
            artAlpha(color, 0.05),
            artAlpha(color, 0.25),
            artAlpha(Color.lerp(color, const Color(0xFFE59BFF), 0.5)!, 0.55),
          ],
          stops: const [0, 0.7, 1],
        ).createShader(r),
    );
    canvas.drawOval(r, artStrokePaint(artAlpha(artOutline(color), 0.8), 3));
    canvas.drawArc(r.deflate(7), math.pi * 1.1, math.pi * 0.4, false, artStrokePaint(artAlpha(_white, 0.9), 5));
    canvas.drawCircle(const Offset(70, 70), 4, artFillPaint(artAlpha(_white, 0.8)));
    canvas.drawCircle(const Offset(30, 24), 3, artFillPaint(artAlpha(_white, 0.9)));
  }

  void _wagon(Canvas canvas) {
    final body = RRect.fromRectAndRadius(const Rect.fromLTWH(10, 32, 80, 44), const Radius.circular(8));
    _f(canvas, Path()..addRRect(body), color, ball: false);
    final trim = RRect.fromRectAndRadius(const Rect.fromLTWH(6, 26, 88, 12), const Radius.circular(6));
    _f(canvas, Path()..addRRect(trim), artDarken(color, 0.1), stroke: 2.6, ball: false);
    for (final x in const [20.0, 42.0, 64.0]) {
      final win = RRect.fromRectAndRadius(Rect.fromLTWH(x, 44, 16, 18), const Radius.circular(4));
      artFillStroke(canvas, Path()..addRRect(win), const Color(0xFFFFF4C8), stroke: 2.2);
    }
    canvas.drawLine(const Offset(2, 70), const Offset(10, 70), artStrokePaint(const Color(0xFF7A6890), 4));
    canvas.drawLine(const Offset(90, 70), const Offset(98, 70), artStrokePaint(const Color(0xFF7A6890), 4));
    _wheel(canvas, const Offset(28, 80), 10);
    _wheel(canvas, const Offset(72, 80), 10);
  }

  void _locomotive(Canvas canvas) {
    // smoke
    for (final b in const [(Offset(30, 14), 7.0), (Offset(40, 8), 5.0), (Offset(20, 8), 4.0)]) {
      artFillStroke(
        canvas,
        Path()..addOval(Rect.fromCircle(center: b.$1, radius: b.$2)),
        const Color(0xFFF2EEF8),
        stroke: 2,
      );
    }
    final boiler = RRect.fromRectAndRadius(const Rect.fromLTWH(8, 42, 56, 32), const Radius.circular(14));
    _f(canvas, Path()..addRRect(boiler), color, ball: false);
    final chimney = Path()
      ..moveTo(22, 42)
      ..lineTo(20, 24)
      ..lineTo(38, 24)
      ..lineTo(34, 42)
      ..close();
    _f(canvas, chimney, artDarken(color, 0.12), stroke: 2.6, ball: false);
    final cab = RRect.fromRectAndRadius(const Rect.fromLTWH(58, 26, 34, 48), const Radius.circular(6));
    _f(canvas, Path()..addRRect(cab), artDarken(color, 0.06), ball: false);
    final roof = RRect.fromRectAndRadius(const Rect.fromLTWH(54, 20, 42, 10), const Radius.circular(5));
    _f(canvas, Path()..addRRect(roof), const Color(0xFFB794F6), stroke: 2.4, ball: false);
    final win = RRect.fromRectAndRadius(const Rect.fromLTWH(66, 34, 18, 16), const Radius.circular(4));
    artFillStroke(canvas, Path()..addRRect(win), const Color(0xFFFFF4C8), stroke: 2.2);
    canvas.drawCircle(const Offset(10, 58), 5, artFillPaint(const Color(0xFFFFE27A)));
    canvas.drawCircle(const Offset(10, 58), 5, artStrokePaint(artOutline(color), 2));
    canvas.drawPath(artHeartPath(const Offset(36, 58), 12), artFillPaint(artAlpha(_white, 0.85)));
    _wheel(canvas, const Offset(22, 80), 10);
    _wheel(canvas, const Offset(46, 80), 10);
    _wheel(canvas, const Offset(76, 78), 12);
  }

  void _chest(Canvas canvas, bool open) {
    final wood = color;
    final body = RRect.fromRectAndCorners(
      const Rect.fromLTWH(10, 46, 80, 44),
      bottomLeft: const Radius.circular(8),
      bottomRight: const Radius.circular(8),
    );
    if (open) {
      // lid behind
      final lid = Path()
        ..moveTo(12, 46)
        ..lineTo(18, 12)
        ..quadraticBezierTo(50, 2, 82, 12)
        ..lineTo(88, 46)
        ..close();
      _f(canvas, lid, artDarken(wood, 0.08), ball: false);
      canvas.drawPath(
        Path()
          ..moveTo(20, 40)
          ..lineTo(24, 16)
          ..quadraticBezierTo(50, 9, 76, 16)
          ..lineTo(80, 40)
          ..close(),
        artFillPaint(artDarken(wood, 0.28)),
      );
      // treasure
      for (final g in const [
        Offset(28, 44),
        Offset(42, 40),
        Offset(56, 42),
        Offset(70, 44),
        Offset(35, 48),
        Offset(63, 48),
        Offset(50, 46),
      ]) {
        artFillStroke(canvas, Path()..addOval(Rect.fromCircle(center: g, radius: 8)), _gold, stroke: 1.8);
      }
      artFillStroke(canvas, artStarPath(const Offset(50, 34), 9), const Color(0xFFFF8FC0), stroke: 2);
      canvas.drawPath(artSparklePath(const Offset(22, 26), 6), artFillPaint(_white));
      canvas.drawPath(artSparklePath(const Offset(82, 30), 5), artFillPaint(_white));
    } else {
      final lid = Path()
        ..moveTo(10, 50)
        ..lineTo(10, 36)
        ..quadraticBezierTo(50, 10, 90, 36)
        ..lineTo(90, 50)
        ..close();
      _f(canvas, lid, wood, ball: false);
      final bandTop = artStrokePaint(artOutline(_gold), 9);
      canvas.drawLine(const Offset(28, 28), const Offset(28, 50), bandTop);
      canvas.drawLine(const Offset(72, 28), const Offset(72, 50), bandTop);
      canvas.drawLine(const Offset(28, 28), const Offset(28, 50), artStrokePaint(_gold, 6));
      canvas.drawLine(const Offset(72, 28), const Offset(72, 50), artStrokePaint(_gold, 6));
    }
    _f(canvas, Path()..addRRect(body), wood, ball: false);
    canvas.save();
    canvas.clipRRect(body);
    final pl = artStrokePaint(artAlpha(artDarken(wood, 0.2), 0.6), 1.6);
    canvas.drawLine(const Offset(10, 62), const Offset(90, 62), pl);
    canvas.drawLine(const Offset(10, 76), const Offset(90, 76), pl);
    canvas.restore();
    for (final x in const [28.0, 72.0]) {
      final band = Rect.fromLTWH(x - 4, 46, 8, 44);
      artFillStroke(canvas, Path()..addRect(band), _gold, stroke: 2);
    }
    final lockR = RRect.fromRectAndRadius(const Rect.fromLTWH(41, 48, 18, 20), const Radius.circular(4));
    _f(canvas, Path()..addRRect(lockR), _gold, stroke: 2.4);
    canvas.drawCircle(const Offset(50, 56), 2.6, artFillPaint(_ink));
    canvas.drawLine(const Offset(50, 57), const Offset(50, 63), artStrokePaint(_ink, 2.2));
  }

  void _key(Canvas canvas) {
    canvas.save();
    canvas.translate(50, 50);
    canvas.rotate(-0.6);
    canvas.translate(-50, -50);
    final shaft = RRect.fromRectAndRadius(const Rect.fromLTWH(44, 42, 50, 12), const Radius.circular(6));
    final teeth = Path()
      ..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(74, 50, 8, 16), const Radius.circular(2)))
      ..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(84, 50, 8, 12), const Radius.circular(2)));
    final bow = artHeartPath(const Offset(28, 48), 46);
    final hole = artHeartPath(const Offset(28, 47), 18);
    var key = Path.combine(PathOperation.union, Path()..addRRect(shaft), teeth);
    key = Path.combine(PathOperation.union, key, bow);
    key = Path.combine(PathOperation.difference, key, hole);
    _f(canvas, key, color);
    canvas.restore();
    _shine(canvas, const Offset(22, 40), 8, 4, -0.9);
  }

  void _dragon(Canvas canvas) {
    final c = color;
    final belly = Color.lerp(c, const Color(0xFFFFF1C8), 0.7)!;
    // tail
    final tail = Path()
      ..moveTo(62, 80)
      ..quadraticBezierTo(92, 86, 90, 62)
      ..lineTo(96, 58)
      ..lineTo(88, 54)
      ..quadraticBezierTo(84, 74, 60, 70)
      ..close();
    _f(canvas, tail, c, stroke: 2.6);
    // wings
    for (final sgn in [-1.0, 1.0]) {
      final wing = Path()
        ..moveTo(50 + sgn * 10, 56)
        ..quadraticBezierTo(50 + sgn * 34, 30, 50 + sgn * 40, 40)
        ..quadraticBezierTo(50 + sgn * 34, 48, 50 + sgn * 36, 56)
        ..quadraticBezierTo(50 + sgn * 26, 56, 50 + sgn * 22, 64)
        ..close();
      _f(canvas, wing, const Color(0xFFB794F6), stroke: 2.6);
    }
    // body
    final body = Rect.fromCenter(center: const Offset(50, 72), width: 46, height: 40);
    _f(canvas, Path()..addOval(body), c);
    canvas.drawOval(Rect.fromCenter(center: const Offset(50, 76), width: 26, height: 26), artFillPaint(belly));
    final bl = artStrokePaint(artAlpha(artDarken(belly, 0.2), 0.7), 1.6);
    canvas.drawLine(const Offset(40, 72), const Offset(60, 72), bl);
    canvas.drawLine(const Offset(39, 80), const Offset(61, 80), bl);
    // feet
    for (final x in const [38.0, 62.0]) {
      _f(canvas, Path()..addOval(Rect.fromCenter(center: Offset(x, 92), width: 16, height: 9)), c, stroke: 2.4);
    }
    // horns
    for (final sgn in [-1.0, 1.0]) {
      final horn = Path()
        ..moveTo(50 + sgn * 10, 18)
        ..quadraticBezierTo(50 + sgn * 14, 6, 50 + sgn * 18, 4)
        ..quadraticBezierTo(50 + sgn * 20, 14, 50 + sgn * 18, 20)
        ..close();
      _f(canvas, horn, const Color(0xFFFFE07A), stroke: 2.2);
    }
    // head
    final head = Rect.fromCenter(center: const Offset(50, 34), width: 52, height: 40);
    _f(canvas, Path()..addOval(head), c);
    // spikes
    for (final p in const [Offset(50, 13), Offset(40, 16), Offset(60, 16)]) {
      final sp = Path()
        ..moveTo(p.dx - 4, p.dy + 3)
        ..lineTo(p.dx, p.dy - 5)
        ..lineTo(p.dx + 4, p.dy + 3)
        ..close();
      artFillStroke(canvas, sp, const Color(0xFFFF9FC4), stroke: 1.8);
    }
    _face(canvas, const Offset(50, 36), 1.0);
    canvas.drawCircle(const Offset(44, 45), 1.4, artFillPaint(artAlpha(_ink, 0.6)));
    canvas.drawCircle(const Offset(56, 45), 1.4, artFillPaint(artAlpha(_ink, 0.6)));
  }

  void _tree(Canvas canvas) {
    final trunk = Path()
      ..moveTo(42, 94)
      ..lineTo(44, 56)
      ..lineTo(56, 56)
      ..lineTo(58, 94)
      ..close();
    _f(canvas, trunk, const Color(0xFFB07A50), ball: false);
    var crown = Path();
    for (final b in const [
      (Offset(50, 36), 26.0),
      (Offset(28, 50), 18.0),
      (Offset(72, 50), 18.0),
      (Offset(36, 26), 16.0),
      (Offset(64, 26), 16.0),
    ]) {
      crown = Path.combine(PathOperation.union, crown, Path()..addOval(Rect.fromCircle(center: b.$1, radius: b.$2)));
    }
    _f(canvas, crown, color);
    for (final a in const [Offset(36, 46), Offset(62, 38), Offset(52, 56)]) {
      _f(canvas, Path()..addOval(Rect.fromCircle(center: a, radius: 5)), const Color(0xFFFF6F7F), stroke: 1.8);
    }
  }

  void _mushroom(Canvas canvas) {
    final stem = RRect.fromRectAndRadius(const Rect.fromLTWH(36, 50, 28, 42), const Radius.circular(12));
    _f(canvas, Path()..addRRect(stem), const Color(0xFFFFF3E2), ball: false);
    final cap = Path()
      ..moveTo(8, 56)
      ..quadraticBezierTo(8, 10, 50, 10)
      ..quadraticBezierTo(92, 10, 92, 56)
      ..quadraticBezierTo(50, 66, 8, 56)
      ..close();
    _f(canvas, cap, color);
    for (final d in const [
      (Offset(30, 34), 7.0),
      (Offset(58, 24), 6.0),
      (Offset(72, 44), 5.0),
      (Offset(46, 46), 4.0),
    ]) {
      canvas.drawCircle(d.$1, d.$2, artFillPaint(_white));
    }
    _face(canvas, const Offset(50, 72), 0.7, blush: true);
  }

  void _moon(Canvas canvas) {
    final m = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: const Offset(46, 52), radius: 40)),
      Path()..addOval(Rect.fromCircle(center: const Offset(70, 36), radius: 34)),
    );
    _f(canvas, m, color);
    // sleepy face
    canvas.drawPath(
      Path()
        ..moveTo(20, 54)
        ..quadraticBezierTo(25, 59, 30, 54),
      artStrokePaint(_ink, 2.4),
    );
    canvas.drawPath(
      Path()
        ..moveTo(30, 70)
        ..quadraticBezierTo(36, 75, 42, 70),
      artStrokePaint(_ink, 2.4),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(22, 64), width: 7, height: 4),
      artFillPaint(artAlpha(const Color(0xFFFF7FA0), 0.45)),
    );
    canvas.drawPath(artSparklePath(const Offset(80, 76), 6), artFillPaint(color));
    canvas.drawPath(artSparklePath(const Offset(86, 60), 4), artFillPaint(color));
  }

  void _sun(Canvas canvas) {
    const c = Offset(50, 50);
    final rays = Path();
    for (var i = 0; i < 10; i++) {
      final a = i * math.pi / 5;
      final tip = c + Offset(math.cos(a), math.sin(a)) * 46;
      final l = c + Offset(math.cos(a - 0.2), math.sin(a - 0.2)) * 30;
      final r = c + Offset(math.cos(a + 0.2), math.sin(a + 0.2)) * 30;
      rays.addPath(
        Path()
          ..moveTo(l.dx, l.dy)
          ..lineTo(tip.dx, tip.dy)
          ..lineTo(r.dx, r.dy)
          ..close(),
        Offset.zero,
      );
    }
    artFillStroke(canvas, rays, const Color(0xFFFFB347), stroke: 2.4);
    _f(canvas, Path()..addOval(Rect.fromCircle(center: c, radius: 30)), color);
    _face(canvas, c, 1.1);
  }

  void _cloud(Canvas canvas) {
    final p = artCloudPath(const Offset(6, 78), 88);
    artFillStroke(
      canvas,
      p,
      color,
      outline: const Color(0xFFA9B8E0),
      stroke: 3,
      shader: artVGrad(p.getBounds(), color, light: 0, dark: 0.06),
    );
    _face(canvas, const Offset(50, 60), 0.9);
  }

  void _butterfly(Canvas canvas) {
    final c = color;
    final c2 = Color.lerp(c, const Color(0xFFFF9FCB), 0.6)!;
    for (final sgn in [-1.0, 1.0]) {
      final up = Path()
        ..moveTo(50, 46)
        ..cubicTo(50 + sgn * 20, 10, 50 + sgn * 50, 10, 50 + sgn * 44, 40)
        ..cubicTo(50 + sgn * 40, 54, 50 + sgn * 16, 54, 50, 50)
        ..close();
      _f(canvas, up, c, stroke: 2.6);
      final low = Path()
        ..moveTo(50, 52)
        ..cubicTo(50 + sgn * 30, 52, 50 + sgn * 40, 80, 50 + sgn * 22, 84)
        ..cubicTo(50 + sgn * 10, 86, 50 + sgn * 4, 70, 50, 56)
        ..close();
      _f(canvas, low, c2, stroke: 2.6);
      canvas.drawCircle(Offset(50 + sgn * 28, 32), 6, artFillPaint(artAlpha(_white, 0.8)));
      canvas.drawCircle(Offset(50 + sgn * 22, 70), 4, artFillPaint(artAlpha(_white, 0.8)));
    }
    final body = RRect.fromRectAndRadius(const Rect.fromLTWH(45, 30, 10, 52), const Radius.circular(5));
    _f(canvas, Path()..addRRect(body), const Color(0xFF7A5A9A), stroke: 2);
    canvas.drawPath(
      Path()
        ..moveTo(48, 32)
        ..quadraticBezierTo(42, 16, 36, 14),
      artStrokePaint(const Color(0xFF7A5A9A), 2.2),
    );
    canvas.drawPath(
      Path()
        ..moveTo(52, 32)
        ..quadraticBezierTo(58, 16, 64, 14),
      artStrokePaint(const Color(0xFF7A5A9A), 2.2),
    );
    canvas.drawCircle(const Offset(36, 14), 3, artFillPaint(const Color(0xFF7A5A9A)));
    canvas.drawCircle(const Offset(64, 14), 3, artFillPaint(const Color(0xFF7A5A9A)));
  }

  void _shell(Canvas canvas) {
    final p = Path()..moveTo(50, 90);
    p.lineTo(14, 52);
    for (var i = 0; i < 6; i++) {
      final a0 = math.pi + i * math.pi / 6;
      final a1 = math.pi + (i + 1) * math.pi / 6;
      final p1 = const Offset(50, 54) + Offset(math.cos(a1), math.sin(a1)) * 38;
      final mid = const Offset(50, 54) + Offset(math.cos((a0 + a1) / 2), math.sin((a0 + a1) / 2)) * 46;
      p.quadraticBezierTo(mid.dx, mid.dy, p1.dx, p1.dy);
    }
    p.close();
    _f(canvas, p, color);
    final rib = artStrokePaint(artAlpha(artOutline(color), 0.7), 2.2);
    for (var i = 1; i < 6; i++) {
      final a = math.pi + i * math.pi / 6;
      canvas.drawLine(const Offset(50, 86), const Offset(50, 54) + Offset(math.cos(a), math.sin(a)) * 38, rib);
    }
    final hinge = Path()
      ..moveTo(38, 84)
      ..lineTo(62, 84)
      ..lineTo(56, 94)
      ..lineTo(44, 94)
      ..close();
    _f(canvas, hinge, artDarken(color, 0.05), stroke: 2.2);
  }

  void _snowflake(Canvas canvas) {
    const c = Offset(50, 50);
    final out = artStrokePaint(artOutline(color), 9);
    final inn = artStrokePaint(color, 5);
    for (final paint in [out, inn]) {
      for (var i = 0; i < 6; i++) {
        final a = i * math.pi / 3 - math.pi / 2;
        final d = Offset(math.cos(a), math.sin(a));
        final n = Offset(-d.dy, d.dx);
        canvas.drawLine(c, c + d * 42, paint);
        final b = c + d * 26;
        canvas.drawLine(b, b + d * 10 + n * 11, paint);
        canvas.drawLine(b, b + d * 10 - n * 11, paint);
      }
    }
    canvas.drawCircle(c, 9, artFillPaint(_white));
    canvas.drawCircle(c, 9, artStrokePaint(artOutline(color), 2));
  }

  void _candy(Canvas canvas) {
    for (final sgn in [-1.0, 1.0]) {
      final wrap = Path()
        ..moveTo(50 + sgn * 22, 50)
        ..lineTo(50 + sgn * 46, 30)
        ..quadraticBezierTo(50 + sgn * 40, 50, 50 + sgn * 46, 70)
        ..close();
      _f(canvas, wrap, artLighten(color, 0.05), stroke: 2.6);
    }
    final body = Rect.fromCenter(center: const Offset(50, 50), width: 50, height: 42);
    _f(canvas, Path()..addOval(body), color);
    canvas.save();
    canvas.clipPath(Path()..addOval(body));
    for (var x = 20.0; x < 90; x += 14) {
      canvas.drawLine(Offset(x, 20), Offset(x - 22, 80), artStrokePaint(artAlpha(_white, 0.7), 5));
    }
    canvas.restore();
    canvas.drawOval(body, artStrokePaint(artOutline(color), 3));
    _shine(canvas, const Offset(38, 38), 10, 5);
  }

  void _wand(Canvas canvas) {
    canvas.drawLine(const Offset(20, 90), const Offset(56, 46), artStrokePaint(const Color(0xFF9A82C8), 9));
    canvas.drawLine(const Offset(20, 90), const Offset(56, 46), artStrokePaint(const Color(0xFFFFF2FF), 5));
    canvas.drawLine(const Offset(24, 85), const Offset(30, 78), artStrokePaint(const Color(0xFFFF9FCB), 5));
    final star = artStarPath(const Offset(64, 36), 26, innerRatio: 0.5, rotation: 0.3);
    _f(canvas, star, color);
    _shine(canvas, const Offset(58, 26), 7, 4);
    canvas.drawPath(artSparklePath(const Offset(90, 14), 7), artFillPaint(const Color(0xFFFF9FCB)));
    canvas.drawPath(artSparklePath(const Offset(92, 62), 5), artFillPaint(const Color(0xFF8FD8F0)));
    canvas.drawPath(artSparklePath(const Offset(34, 16), 5), artFillPaint(const Color(0xFFB794F6)));
  }

  void _mapPin(Canvas canvas) {
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(50, 92), width: 30, height: 8),
      artFillPaint(artAlpha(_ink, 0.18)),
    );
    final p = Path()
      ..moveTo(50, 92)
      ..cubicTo(36, 72, 16, 56, 16, 38)
      ..arcToPoint(const Offset(84, 38), radius: const Radius.circular(34))
      ..cubicTo(84, 56, 64, 72, 50, 92)
      ..close();
    _f(canvas, p, color);
    _f(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(50, 38), radius: 14)), _white, stroke: 2.4);
    canvas.drawPath(artHeartPath(const Offset(50, 39), 16), artFillPaint(color));
  }

  void _lock(Canvas canvas) {
    canvas.drawArc(
      const Rect.fromLTWH(26, 10, 48, 56),
      math.pi,
      math.pi,
      false,
      artStrokePaint(artOutline(const Color(0xFFC9C4D6)), 13),
    );
    canvas.drawArc(
      const Rect.fromLTWH(26, 10, 48, 56),
      math.pi,
      math.pi,
      false,
      artStrokePaint(const Color(0xFFDCD8E8), 8),
    );
    canvas.drawLine(const Offset(26, 38), const Offset(26, 46), artStrokePaint(const Color(0xFFDCD8E8), 8));
    canvas.drawLine(const Offset(74, 38), const Offset(74, 46), artStrokePaint(const Color(0xFFDCD8E8), 8));
    final body = RRect.fromRectAndRadius(const Rect.fromLTWH(14, 42, 72, 50), const Radius.circular(12));
    _f(canvas, Path()..addRRect(body), color, ball: false);
    final hole = Path()
      ..addOval(Rect.fromCircle(center: const Offset(50, 62), radius: 7))
      ..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(47, 64, 6, 14), const Radius.circular(3)));
    canvas.drawPath(hole, artFillPaint(_ink));
    _shine(canvas, const Offset(26, 52), 8, 4, -0.3);
  }

  void _gift(Canvas canvas) {
    const ribbon = Color(0xFFFF8FC0);
    final box = RRect.fromRectAndRadius(const Rect.fromLTWH(14, 44, 72, 48), const Radius.circular(6));
    _f(canvas, Path()..addRRect(box), color, ball: false);
    final lid = RRect.fromRectAndRadius(const Rect.fromLTWH(8, 32, 84, 16), const Radius.circular(6));
    _f(canvas, Path()..addRRect(lid), artLighten(color, 0.05), ball: false);
    artFillStroke(canvas, Path()..addRect(const Rect.fromLTWH(44, 32, 12, 60)), ribbon, stroke: 2.2);
    for (final sgn in [-1.0, 1.0]) {
      final loop = Path()
        ..moveTo(50, 32)
        ..cubicTo(50 + sgn * 10, 10, 50 + sgn * 34, 12, 50 + sgn * 22, 30)
        ..quadraticBezierTo(50 + sgn * 12, 34, 50, 32)
        ..close();
      _f(canvas, loop, ribbon, stroke: 2.4);
    }
    _f(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(50, 30), radius: 6)), ribbon, stroke: 2.2);
    canvas.drawPath(artStarPath(const Offset(28, 68), 6), artFillPaint(artAlpha(_white, 0.8)));
    canvas.drawPath(artStarPath(const Offset(72, 76), 5), artFillPaint(artAlpha(_white, 0.8)));
  }

  void _plank(Canvas canvas) {
    final p = Path()
      ..moveTo(6, 40)
      ..lineTo(94, 34)
      ..lineTo(96, 62)
      ..lineTo(8, 68)
      ..close();
    _f(canvas, p, color, ball: false);
    canvas.save();
    canvas.clipPath(p);
    final g = artStrokePaint(artAlpha(artDarken(color, 0.2), 0.6), 1.8);
    canvas.drawPath(
      Path()
        ..moveTo(10, 48)
        ..quadraticBezierTo(50, 42, 94, 44),
      g,
    );
    canvas.drawPath(
      Path()
        ..moveTo(10, 58)
        ..quadraticBezierTo(40, 52, 70, 56)
        ..quadraticBezierTo(84, 58, 94, 52),
      g,
    );
    canvas.drawOval(Rect.fromCenter(center: const Offset(58, 52), width: 10, height: 5), g);
    canvas.restore();
    for (final n in const [Offset(14, 46), Offset(14, 60), Offset(86, 42), Offset(87, 56)]) {
      canvas.drawCircle(n, 2.8, artFillPaint(const Color(0xFF8E87A0)));
      canvas.drawCircle(n - const Offset(0.8, 0.8), 1, artFillPaint(_white));
    }
  }

  void _step(Canvas canvas) {
    final top = Path()
      ..moveTo(10, 40)
      ..lineTo(30, 24)
      ..lineTo(92, 24)
      ..lineTo(72, 40)
      ..close();
    final front = Path()..addRect(const Rect.fromLTWH(10, 40, 62, 40));
    final side = Path()
      ..moveTo(72, 40)
      ..lineTo(92, 24)
      ..lineTo(92, 64)
      ..lineTo(72, 80)
      ..close();
    artFillStroke(canvas, side, artDarken(color, 0.12), stroke: 2.6);
    artFillStroke(canvas, front, color, stroke: 2.6, shader: artVGrad(front.getBounds(), color));
    artFillStroke(canvas, top, artLighten(color, 0.08), stroke: 2.6);
    final b = artStrokePaint(artAlpha(artDarken(color, 0.25), 0.5), 1.8);
    canvas.drawLine(const Offset(10, 60), const Offset(72, 60), b);
    canvas.drawLine(const Offset(36, 40), const Offset(36, 60), b);
    canvas.drawLine(const Offset(52, 60), const Offset(52, 80), b);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(20, 84), width: 10, height: 6),
      artFillPaint(const Color(0xFF8FD69A)),
    );
  }

  void _magnifier(Canvas canvas) {
    canvas.save();
    canvas.translate(64, 66);
    canvas.rotate(-math.pi / 4);
    final handle = RRect.fromRectAndRadius(const Rect.fromLTWH(-8, 8, 16, 38), const Radius.circular(8));
    _f(canvas, Path()..addRRect(handle), color, ball: false);
    canvas.restore();
    const c = Offset(40, 40);
    final ring = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: c, radius: 32)),
      Path()..addOval(Rect.fromCircle(center: c, radius: 24)),
    );
    canvas.drawCircle(c, 24, artFillPaint(artAlpha(const Color(0xFFBFEFFF), 0.65)));
    _f(canvas, ring, const Color(0xFFFFCF45));
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: 17),
      math.pi * 1.1,
      math.pi * 0.45,
      false,
      artStrokePaint(artAlpha(_white, 0.9), 4),
    );
  }

  void _book(Canvas canvas) {
    final pages = RRect.fromRectAndRadius(const Rect.fromLTWH(18, 18, 70, 72), const Radius.circular(6));
    artFillStroke(canvas, Path()..addRRect(pages), const Color(0xFFFFF8EC), stroke: 2.6);
    final pl = artStrokePaint(const Color(0xFFE6D8C4), 1.6);
    for (var y = 24.0; y < 88; y += 5) {
      canvas.drawLine(Offset(80, y), Offset(87, y), pl);
    }
    final cover = RRect.fromRectAndRadius(const Rect.fromLTWH(10, 12, 72, 76), const Radius.circular(8));
    _f(canvas, Path()..addRRect(cover), color, ball: false);
    final spine = RRect.fromRectAndRadius(const Rect.fromLTWH(10, 12, 14, 76), const Radius.circular(6));
    artFillStroke(canvas, Path()..addRRect(spine), artDarken(color, 0.1), stroke: 2.4);
    artFillStroke(canvas, artStarPath(const Offset(52, 48), 16), const Color(0xFFFFCF45), stroke: 2.2);
    canvas.drawLine(const Offset(36, 72), const Offset(70, 72), artStrokePaint(artAlpha(_white, 0.8), 3));
  }

  void _feather(Canvas canvas) {
    canvas.save();
    canvas.translate(50, 50);
    canvas.rotate(0.6);
    canvas.translate(-50, -50);
    final vane = Path()
      ..moveTo(50, 6)
      ..cubicTo(74, 24, 72, 64, 52, 82)
      ..lineTo(48, 82)
      ..cubicTo(28, 64, 26, 24, 50, 6)
      ..close();
    _f(canvas, vane, color);
    canvas.save();
    canvas.clipPath(vane);
    final b = artStrokePaint(artAlpha(artDarken(color, 0.15), 0.6), 1.6);
    for (var y = 20.0; y < 80; y += 8) {
      canvas.drawLine(Offset(50, y + 6), Offset(30, y - 4), b);
      canvas.drawLine(Offset(50, y + 6), Offset(70, y - 4), b);
    }
    canvas.restore();
    // notches
    canvas.drawLine(const Offset(30, 46), const Offset(38, 46), artStrokePaint(_white, 3));
    canvas.drawLine(const Offset(62, 36), const Offset(70, 34), artStrokePaint(_white, 3));
    canvas.drawLine(const Offset(50, 12), const Offset(50, 96), artStrokePaint(artOutline(color), 3));
    canvas.restore();
  }

  void _egg(Canvas canvas) {
    final p = Path()
      ..moveTo(50, 8)
      ..cubicTo(76, 8, 88, 52, 86, 64)
      ..cubicTo(84, 84, 68, 94, 50, 94)
      ..cubicTo(32, 94, 16, 84, 14, 64)
      ..cubicTo(12, 52, 24, 8, 50, 8)
      ..close();
    artFillStroke(
      canvas,
      p,
      color,
      outline: const Color(0xFFC9A98A),
      stroke: 3,
      shader: artBallGrad(p.getBounds(), color),
    );
    for (final d in const [
      (Offset(36, 40), 4.0),
      (Offset(60, 30), 3.0),
      (Offset(66, 58), 5.0),
      (Offset(40, 70), 3.5),
      (Offset(54, 80), 2.5),
    ]) {
      canvas.drawCircle(d.$1, d.$2, artFillPaint(const Color(0xFFB7E3E8)));
    }
    _shine(canvas, const Offset(34, 26), 8, 14, 0.4);
  }

  void _leaf(Canvas canvas) {
    final p = Path()
      ..moveTo(14, 86)
      ..cubicTo(10, 40, 46, 10, 90, 12)
      ..cubicTo(90, 56, 62, 90, 14, 86)
      ..close();
    _f(canvas, p, color);
    final v = artStrokePaint(artOutline(color), 2.6);
    canvas.drawPath(
      Path()
        ..moveTo(8, 92)
        ..quadraticBezierTo(46, 54, 80, 22),
      v,
    );
    for (final k in const [0.3, 0.5, 0.7]) {
      final x = 8 + 72 * k;
      final y = 92 - 70 * k;
      canvas.drawLine(Offset(x, y), Offset(x - 2, y - 16), v);
      canvas.drawLine(Offset(x, y), Offset(x + 14, y + 4), v);
    }
  }

  void _castle(Canvas canvas) {
    final stone = color;
    const roof = Color(0xFFB794F6);
    void tower(double x, double w, double top) {
      _f(canvas, Path()..addRect(Rect.fromLTRB(x - w / 2, top, x + w / 2, 92)), stone, stroke: 2.6, ball: false);
      final r = Path()
        ..moveTo(x - w / 2 - 4, top)
        ..lineTo(x, top - w * 1.3)
        ..lineTo(x + w / 2 + 4, top)
        ..close();
      _f(canvas, r, roof, stroke: 2.6);
      canvas.drawLine(
        Offset(x, top - w * 1.3),
        Offset(x, top - w * 1.3 - 8),
        artStrokePaint(const Color(0xFF8A7A90), 2),
      );
      final f = Path()
        ..moveTo(x, top - w * 1.3 - 8)
        ..lineTo(x + 10, top - w * 1.3 - 5)
        ..lineTo(x, top - w * 1.3 - 2)
        ..close();
      canvas.drawPath(f, artFillPaint(const Color(0xFFFF7EB6)));
    }

    tower(20, 20, 44);
    tower(80, 20, 44);
    _f(canvas, Path()..addRect(const Rect.fromLTRB(26, 54, 74, 92)), stone, stroke: 2.6, ball: false);
    tower(50, 28, 40);
    final door = Path()
      ..moveTo(42, 92)
      ..lineTo(42, 76)
      ..arcToPoint(const Offset(58, 76), radius: const Radius.circular(8))
      ..lineTo(58, 92)
      ..close();
    artFillStroke(canvas, door, const Color(0xFFC98A55), stroke: 2.2);
    for (final w in const [Offset(50, 56), Offset(20, 62), Offset(80, 62)]) {
      final win = RRect.fromRectAndRadius(Rect.fromCenter(center: w, width: 8, height: 11), const Radius.circular(4));
      artFillStroke(canvas, Path()..addRRect(win), const Color(0xFFFFE07A), stroke: 1.8);
    }
  }

  void _door(Canvas canvas) {
    final frame = Path()
      ..moveTo(14, 96)
      ..lineTo(14, 44)
      ..arcToPoint(const Offset(86, 44), radius: const Radius.circular(36))
      ..lineTo(86, 96)
      ..close();
    artFillStroke(canvas, frame, const Color(0xFFD7CFE6), stroke: 2.6);
    final d = Path()
      ..moveTo(22, 96)
      ..lineTo(22, 46)
      ..arcToPoint(const Offset(78, 46), radius: const Radius.circular(28))
      ..lineTo(78, 96)
      ..close();
    _f(canvas, d, color, ball: false);
    canvas.save();
    canvas.clipPath(d);
    final pl = artStrokePaint(artAlpha(artDarken(color, 0.2), 0.6), 2);
    for (final x in const [36.0, 50.0, 64.0]) {
      canvas.drawLine(Offset(x, 10), Offset(x, 96), pl);
    }
    final hinge = artStrokePaint(const Color(0xFF7A6890), 4);
    canvas.drawLine(const Offset(22, 50), const Offset(44, 50), hinge);
    canvas.drawLine(const Offset(22, 80), const Offset(44, 80), hinge);
    canvas.restore();
    canvas.drawCircle(const Offset(68, 66), 4.5, artFillPaint(_gold));
    canvas.drawCircle(const Offset(68, 66), 4.5, artStrokePaint(artOutline(_gold), 1.6));
    canvas.drawPath(artHeartPath(const Offset(50, 30), 12), artFillPaint(const Color(0xFFFF8FC0)));
  }

  void _bell(Canvas canvas) {
    canvas.drawCircle(const Offset(50, 12), 6, artStrokePaint(artOutline(color), 4));
    final b = Path()
      ..moveTo(14, 78)
      ..quadraticBezierTo(24, 70, 24, 50)
      ..cubicTo(24, 18, 76, 18, 76, 50)
      ..quadraticBezierTo(76, 70, 86, 78)
      ..quadraticBezierTo(50, 86, 14, 78)
      ..close();
    _f(canvas, b, color);
    _f(
      canvas,
      Path()..addOval(Rect.fromCircle(center: const Offset(50, 86), radius: 8)),
      artDarken(color, 0.1),
      stroke: 2.4,
    );
    final band = Path()
      ..moveTo(18, 72)
      ..quadraticBezierTo(50, 80, 82, 72);
    canvas.drawPath(band, artStrokePaint(artAlpha(artDarken(color, 0.18), 0.7), 3));
    const bow = Color(0xFFFF8FC0);
    for (final sgn in [-1.0, 1.0]) {
      final loop = Path()
        ..moveTo(50, 24)
        ..quadraticBezierTo(50 + sgn * 18, 10, 50 + sgn * 18, 26)
        ..quadraticBezierTo(50 + sgn * 10, 32, 50, 24)
        ..close();
      _f(canvas, loop, bow, stroke: 2);
    }
    _shine(canvas, const Offset(36, 44), 6, 16, 0.3);
  }

  void _lantern(Canvas canvas) {
    canvas.drawArc(
      const Rect.fromLTWH(38, 2, 24, 20),
      math.pi,
      math.pi,
      false,
      artStrokePaint(const Color(0xFF7A6890), 3.4),
    );
    canvas.drawCircle(
      const Offset(50, 56),
      44,
      Paint()
        ..shader = RadialGradient(colors: [artAlpha(color, 0.55), artAlpha(color, 0)])
            .createShader(Rect.fromCircle(center: const Offset(50, 56), radius: 44)),
    );
    final top = Path()
      ..moveTo(28, 28)
      ..lineTo(36, 12)
      ..lineTo(64, 12)
      ..lineTo(72, 28)
      ..close();
    _f(canvas, top, const Color(0xFFB794F6), stroke: 2.4, ball: false);
    final glass = RRect.fromRectAndRadius(const Rect.fromLTWH(30, 28, 40, 48), const Radius.circular(8));
    artFillStroke(
      canvas,
      Path()..addRRect(glass),
      color,
      outline: const Color(0xFF7A6890),
      stroke: 2.6,
      shader: RadialGradient(colors: [const Color(0xFFFFFDE8), color, artDarken(color, 0.05)])
          .createShader(glass.outerRect),
    );
    final flame = Path()
      ..moveTo(50, 40)
      ..quadraticBezierTo(60, 54, 50, 62)
      ..quadraticBezierTo(40, 54, 50, 40)
      ..close();
    canvas.drawPath(flame, artFillPaint(const Color(0xFFFF9F45)));
    canvas.drawLine(
      const Offset(50, 28),
      const Offset(50, 76),
      artStrokePaint(artAlpha(const Color(0xFF7A6890), 0.5), 2),
    );
    final base = RRect.fromRectAndRadius(const Rect.fromLTWH(26, 76, 48, 10), const Radius.circular(4));
    _f(canvas, Path()..addRRect(base), const Color(0xFFB794F6), stroke: 2.4, ball: false);
  }

  @override
  bool shouldRepaint(covariant PropPainter old) => old.kind != kind || old.color != color;
}
