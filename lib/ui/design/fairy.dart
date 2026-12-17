/// Design system « Aventure féerique premium » : couleurs, typographies,
/// volumes, boutons, panneaux, rubans, bulles et transitions.
///
/// Tous les écrans de l'enfant passent par ces composants : changer un
/// réglage ici change toute l'application. Les couleurs principales viennent
/// du thème choisi ([KingdomTheme]) : un thème change aussi les boutons, les
/// cadres et les rubans, jamais la progression.
///
/// Chaque composant accepte une illustration externe (cadre 9-slice du
/// registre, `ui/cadres/...`, `ui/boutons/...`) : tant qu'elle n'est pas
/// livrée, il se dessine lui-même avec les mêmes proportions.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/themes.dart';

/// Palette officielle (ART_DIRECTION_REQUIREMENTS.md).
abstract final class Fairy {
  static const lavande = Color(0xFFB49AEB);
  static const rose = Color(0xFFF49AC2);
  static const or = Color(0xFFFFC94A);
  static const orClair = Color(0xFFFFE7A3);
  static const orFonce = Color(0xFFD99A2B);
  static const turquoise = Color(0xFF63D9C6);
  static const ciel = Color(0xFF8CCBFF);
  static const vert = Color(0xFFA6DB92);
  static const nuit = Color(0xFF39245D);
  static const creme = Color(0xFFFFF5E3);

  /// Ombres : jamais noires, toujours violet nuit transparent.
  static Color shadow([double a = 0.22]) => nuit.withValues(alpha: a);

  static const fast = Duration(milliseconds: 140);
  static const medium = Duration(milliseconds: 320);
  static const slow = Duration(milliseconds: 650);

  /// Ombre douce d'un volume posé.
  static List<BoxShadow> softShadow({double depth = 6, double a = 0.22}) => [
    BoxShadow(
      color: shadow(a),
      blurRadius: depth * 2.2,
      offset: Offset(0, depth * 0.9),
    ),
  ];

  /// Éclaircit / assombrit en gardant la teinte (lumière haut gauche).
  static Color light(Color c, double amount) {
    final h = HSLColor.fromColor(c);
    return h.withLightness((h.lightness + amount).clamp(0.0, 1.0)).toColor();
  }

  static Color dark(Color c, double amount) => light(c, -amount);

  /// Dégradé or poli (anneaux, rubans, médaillons).
  static const goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [orClair, or, orFonce, or],
    stops: [0, 0.35, 0.75, 1],
  );
}

/// Titres : Fredoka, ronde et joyeuse, avec un liseré crème lisible sur
/// n'importe quel décor.
TextStyle fairyTitle(double size, Color color, {double weight = 600}) =>
    TextStyle(
      fontFamily: 'Fredoka',
      fontSize: size,
      fontVariations: [FontVariation('wght', weight)],
      fontWeight: weight >= 600 ? FontWeight.w600 : FontWeight.w400,
      color: color,
      height: 1.1,
      shadows: [
        Shadow(
          color: Fairy.creme.withValues(alpha: 0.95),
          blurRadius: 0,
          offset: const Offset(0, 2),
        ),
        Shadow(
          color: Fairy.shadow(0.18),
          blurRadius: 6,
          offset: const Offset(0, 3),
        ),
      ],
    );

/// Nombres (compteurs, prix) : Fredoka grasse.
TextStyle fairyNumber(double size, Color color) => TextStyle(
  fontFamily: 'Fredoka',
  fontSize: size,
  fontVariations: const [FontVariation('wght', 650)],
  fontWeight: FontWeight.w700,
  color: color,
  height: 1,
);

// ------------------------------------------------------------------ bouton rond

/// Bouton rond « bombé » : face brillante, anneau d'or, socle qui s'enfonce
/// à l'appui. Cible tactile ≥ 64 px.
class FairyRoundButton extends StatefulWidget {
  const FairyRoundButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.color,
    required this.semanticLabel,
    this.size = 68,
    this.ring = true,
    this.onLongPress,
  });

  final Widget icon;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color color;
  final String semanticLabel;
  final double size;

  /// Anneau d'or autour de la face (sinon liseré crème).
  final bool ring;

  @override
  State<FairyRoundButton> createState() => _FairyRoundButtonState();
}

class _FairyRoundButtonState extends State<FairyRoundButton> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v && mounted) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final s = widget.size;
    final depth = s * 0.07;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: GestureDetector(
        onTapDown: enabled ? (_) => _set(true) : null,
        onTapUp: enabled ? (_) => _set(false) : null,
        onTapCancel: () => _set(false),
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        child: AnimatedOpacity(
          duration: Fairy.medium,
          opacity: enabled ? 1 : 0.45,
          child: SizedBox(
            width: s,
            height: s + depth,
            child: CustomPaint(
              painter: _BubblePainter(
                color: widget.color,
                ring: widget.ring,
                pressed: _down,
                depth: depth,
              ),
              child: AnimatedPadding(
                duration: Fairy.fast,
                padding: EdgeInsets.only(
                  top: _down ? depth * 0.75 : 0,
                  bottom: _down ? 0 : depth * 0.75,
                ),
                child: Center(child: widget.icon),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BubblePainter extends CustomPainter {
  _BubblePainter({
    required this.color,
    required this.ring,
    required this.pressed,
    required this.depth,
  });
  final Color color;
  final bool ring, pressed;
  final double depth;

  @override
  void paint(Canvas canvas, Size size) {
    final d = size.width;
    final r = d / 2;
    final press = pressed ? depth * 0.75 : 0.0;
    final base = Offset(r, r + depth);
    final face = Offset(r, r + press);
    // Ombre douce au sol.
    canvas.drawOval(
      Rect.fromCenter(
        center: base + Offset(0, r * 0.62),
        width: d * 0.86,
        height: d * 0.22,
      ),
      Paint()
        ..color = Fairy.shadow(0.20)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    // Socle (épaisseur du bouton).
    canvas.drawCircle(base, r, Paint()..color = Fairy.dark(color, 0.20));
    // Anneau.
    final ringRect = Rect.fromCircle(center: face, radius: r);
    canvas.drawCircle(
      face,
      r,
      Paint()
        ..shader =
            (ring
                    ? Fairy.goldGradient
                    : const LinearGradient(
                        colors: [Color(0xFFFFFFFF), Fairy.creme],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ))
                .createShader(ringRect),
    );
    // Face bombée.
    final fr = r * (ring ? 0.84 : 0.88);
    final faceRect = Rect.fromCircle(center: face, radius: fr);
    canvas.drawCircle(
      face,
      fr,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.45),
          radius: 1.05,
          colors: [Fairy.light(color, 0.16), color, Fairy.dark(color, 0.10)],
          stops: const [0, 0.55, 1],
        ).createShader(faceRect),
    );
    // Reflet brillant en haut à gauche.
    final hl = Rect.fromCenter(
      center: face + Offset(-fr * 0.18, -fr * 0.48),
      width: fr * 1.15,
      height: fr * 0.62,
    );
    canvas.drawOval(
      hl,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.55),
            Colors.white.withValues(alpha: 0),
          ],
        ).createShader(hl),
    );
    // Liseré lavande sur le bord droit (lumière d'ambiance).
    canvas.drawArc(
      Rect.fromCircle(center: face, radius: fr - 1.5),
      -math.pi * 0.25,
      math.pi * 0.55,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = Fairy.lavande.withValues(alpha: 0.55),
    );
  }

  @override
  bool shouldRepaint(_BubblePainter o) =>
      o.color != color || o.ring != ring || o.pressed != pressed;
}

// ------------------------------------------------------------------ bouton pilule

/// Bouton allongé bombé (texte ou icône + texte).
class FairyPillButton extends StatefulWidget {
  const FairyPillButton({
    super.key,
    required this.child,
    required this.onTap,
    required this.color,
    this.minHeight = 64,
    this.semanticLabel,
  });
  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final double minHeight;
  final String? semanticLabel;

  @override
  State<FairyPillButton> createState() => _FairyPillButtonState();
}

class _FairyPillButtonState extends State<FairyPillButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final c = enabled
        ? widget.color
        : Color.lerp(widget.color, const Color(0xFFCFC7D9), 0.6)!;
    const depth = 6.0;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapUp: enabled ? (_) => setState(() => _down = false) : null,
        onTapCancel: () => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: Fairy.fast,
          margin: EdgeInsets.only(
            top: _down ? depth : 0,
            bottom: _down ? 0 : depth,
          ),
          constraints: BoxConstraints(minHeight: widget.minHeight - depth),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(40),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Fairy.light(c, 0.12), c, Fairy.dark(c, 0.06)],
              stops: const [0, 0.55, 1],
            ),
            border: Border.all(color: Fairy.orClair, width: 3),
            boxShadow: [
              BoxShadow(
                color: Fairy.dark(c, 0.22),
                offset: Offset(0, _down ? 0 : depth),
              ),
              ...Fairy.softShadow(depth: _down ? 2 : 6, a: 0.18),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                top: -6,
                left: 8,
                right: 8,
                height: 16,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.45),
                        Colors.white.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
              widget.child,
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ panneau

/// Panneau crème au liseré d'or, coins ronds, ombre violette douce.
class FairyPanel extends StatelessWidget {
  const FairyPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.tint,
    this.radius = 30,
    this.glow,
    this.borderWidth = 4,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Couleur de lavis (thème) mélangée au crème.
  final Color? tint;
  final double radius;

  /// Halo coloré (mise en avant), 0 à 1.
  final double? glow;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    final top = Color.lerp(Colors.white, Fairy.creme, 0.35)!;
    final bottom = tint == null
        ? Fairy.creme
        : Color.lerp(Fairy.creme, tint, 0.18)!;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: Fairy.goldGradient,
        boxShadow: [
          ...Fairy.softShadow(depth: 7, a: 0.20),
          if (glow != null && glow! > 0)
            BoxShadow(
              color: Fairy.or.withValues(alpha: 0.55 * glow!),
              blurRadius: 10 + 18 * glow!,
            ),
        ],
      ),
      padding: EdgeInsets.all(borderWidth),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius - borderWidth),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [top, bottom],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.85),
            width: 1.5,
          ),
        ),
        padding: padding,
        child: child,
      ),
    );
  }
}

// ------------------------------------------------------------------ ruban

/// Ruban de titre aux extrémités repliées (sans texte incrusté : le texte
/// est toujours dessiné par Flutter).
class FairyRibbon extends StatelessWidget {
  const FairyRibbon({
    super.key,
    required this.text,
    required this.color,
    this.fontSize = 24,
    this.maxWidth,
  });
  final String text;
  final Color color;
  final double fontSize;
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final h = fontSize * 1.9;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth ?? double.infinity),
      child: CustomPaint(
        painter: _RibbonPainter(color),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: h * 0.95,
            vertical: h * 0.16,
          ),
          child: SizedBox(
            height: h * 0.62,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                text,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: fontSize,
                  fontVariations: const [FontVariation('wght', 600)],
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: Fairy.dark(color, 0.30),
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RibbonPainter extends CustomPainter {
  _RibbonPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size s) {
    final h = s.height;
    final tail = h * 0.55;
    final dark = Fairy.dark(color, 0.16);
    // Queues repliées.
    for (final left in [true, false]) {
      final x0 = left ? 0.0 : s.width;
      final dir = left ? 1.0 : -1.0;
      final p = Path()
        ..moveTo(x0, h * 0.28)
        ..lineTo(x0 + dir * tail * 1.25, h * 0.28)
        ..lineTo(x0 + dir * tail * 1.25, h * 1.05)
        ..lineTo(x0, h * 1.05)
        ..lineTo(x0 + dir * tail * 0.45, h * 0.66)
        ..close();
      canvas.drawPath(
        p.shift(const Offset(0, 3)),
        Paint()..color = Fairy.shadow(0.16),
      );
      canvas.drawPath(p, Paint()..color = dark);
      // Pli.
      final fold = Path()
        ..moveTo(x0 + dir * tail * 0.85, h * 0.80)
        ..lineTo(x0 + dir * tail * 1.25, h * 1.05)
        ..lineTo(x0 + dir * tail * 1.25, h * 0.80)
        ..close();
      canvas.drawPath(fold, Paint()..color = Fairy.dark(color, 0.32));
    }
    // Bande principale légèrement arquée.
    final x1 = tail * 0.85, x2 = s.width - tail * 0.85;
    final band = Path()
      ..moveTo(x1, h * 0.12)
      ..quadraticBezierTo(s.width / 2, -h * 0.06, x2, h * 0.12)
      ..lineTo(x2, h * 0.80)
      ..quadraticBezierTo(s.width / 2, h * 0.62, x1, h * 0.80)
      ..close();
    canvas.drawPath(
      band.shift(const Offset(0, 4)),
      Paint()..color = Fairy.shadow(0.18),
    );
    final rect = Rect.fromLTRB(x1, 0, x2, h);
    canvas.drawPath(
      band,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Fairy.light(color, 0.10), color, Fairy.dark(color, 0.06)],
        ).createShader(rect),
    );
    // Liserés d'or.
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2, h * 0.05)
      ..shader = Fairy.goldGradient.createShader(rect);
    canvas.drawPath(band, edge);
  }

  @override
  bool shouldRepaint(_RibbonPainter o) => o.color != color;
}

// ------------------------------------------------------------------ bulle

/// Bulle de parole crème avec une pointe (vers le bas à gauche par défaut).
class FairyBubble extends StatelessWidget {
  const FairyBubble({
    super.key,
    required this.child,
    this.tailLeft = true,
    this.tailDown = true,
    this.padding = const EdgeInsets.fromLTRB(18, 12, 18, 12),
  });
  final Widget child;
  final bool tailLeft, tailDown;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _BubbleTailPainter(tailLeft: tailLeft, tailDown: tailDown),
    child: Padding(
      padding: EdgeInsets.only(
        bottom: tailDown ? 14 : 0,
        top: tailDown ? 0 : 14,
      ),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: Fairy.lavande.withValues(alpha: 0.75),
            width: 3,
          ),
          boxShadow: Fairy.softShadow(depth: 5, a: 0.16),
        ),
        child: child,
      ),
    ),
  );
}

class _BubbleTailPainter extends CustomPainter {
  _BubbleTailPainter({required this.tailLeft, required this.tailDown});
  final bool tailLeft, tailDown;

  @override
  void paint(Canvas canvas, Size s) {
    final x = tailLeft ? 34.0 : s.width - 34;
    final dir = tailLeft ? -1.0 : 1.0;
    final y0 = tailDown ? s.height - 17 : 17.0;
    final y1 = tailDown ? s.height : 0.0;
    final p = Path()
      ..moveTo(x - 12, y0)
      ..quadraticBezierTo(x + dir * 2, y0, x + dir * 14, y1)
      ..quadraticBezierTo(x + 4, (y0 + y1) / 2, x + 12, y0)
      ..close();
    canvas.drawPath(p, Paint()..color = Colors.white);
    canvas.drawPath(
      p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Fairy.lavande.withValues(alpha: 0.75),
    );
    // Recouvre le trait du raccord avec la bulle.
    canvas.drawRect(
      Rect.fromLTRB(
        x - 10.5,
        tailDown ? y0 - 4 : y0,
        x + 10.5,
        tailDown ? y0 + 1.5 : y0 + 4,
      ),
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_BubbleTailPainter o) =>
      o.tailLeft != tailLeft || o.tailDown != tailDown;
}

// ------------------------------------------------------------------ compteur

/// Capsule de compteur (étoiles, clés) : médaillon à gauche, nombre à droite.
class FairyCounter extends StatelessWidget {
  const FairyCounter({
    super.key,
    required this.icon,
    required this.value,
    required this.theme,
    this.semanticLabel,
    this.compact = false,
  });
  final Widget icon;
  final int value;
  final KingdomTheme theme;
  final String? semanticLabel;
  final bool compact;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    child: Container(
      height: compact ? 44 : 52,
      padding: EdgeInsets.fromLTRB(3, 3, compact ? 10 : 16, 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white,
            Color.lerp(Fairy.creme, theme.secondary, 0.12)!,
          ],
        ),
        border: Border.all(color: Fairy.or, width: 3),
        boxShadow: Fairy.softShadow(depth: 4, a: 0.18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: compact ? 34 : 40,
            height: compact ? 34 : 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Colors.white,
                  Color.lerp(Fairy.orClair, theme.accent, 0.3)!,
                ],
              ),
            ),
            alignment: Alignment.center,
            child: FittedBox(child: icon),
          ),
          SizedBox(width: compact ? 5 : 8),
          Text('$value', style: fairyNumber(compact ? 21 : 26, theme.ink)),
        ],
      ),
    ),
  );
}

// ------------------------------------------------------------------ transitions

/// Transition d'écran : fondu + léger zoom magique (fondu seul si les
/// animations sont réduites).
Widget fairyTransition(
  BuildContext context,
  Animation<double> a,
  Animation<double> secondary,
  Widget child, {
  bool reduced = false,
}) {
  final curved = CurvedAnimation(
    parent: a,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );
  if (reduced) return FadeTransition(opacity: curved, child: child);
  return FadeTransition(
    opacity: curved,
    child: ScaleTransition(
      scale: Tween(begin: 0.94, end: 1.0).animate(curved),
      child: child,
    ),
  );
}
