/// Bulle de cristal de Zakaria (lot 03B) : coussin de nuage, bulle arrière,
/// prince endormi, voile (de moins en moins opaque à chaque étape), bulle
/// avant. Au réveil, la bulle se dissout en petites lumières, sans éclats.
library;

import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../../../core/audio/audio_manager.dart';
import '../../../core/story/story.dart';
import '../graphic_image.dart';
import '../rig/character_view.dart';
import '../rig/rig_animator.dart';

/// Rig du prince couché.
const String kZakariaSleepRig = 'zakaria_dort';

/// Opacité du voile à chaque étape : strictement décroissante.
double bubbleVeilFor(TowerStage s) => switch (s) {
  TowerStage.t0 => 0.85,
  TowerStage.t1 => 0.55,
  TowerStage.t2 => 0.35,
  TowerStage.t3 => 0.18,
  TowerStage.awake => 0,
};

/// Expression du prince endormi quand aucune scène ne l'impose.
String sleepExpressionFor(TowerStage s) => switch (s) {
  TowerStage.t0 => 'sommeil',
  TowerStage.t1 || TowerStage.t2 => 'sourire',
  TowerStage.t3 || TowerStage.awake => 'oeil_ouvert',
};

/// Rapport largeur / hauteur de la toile du prince couché (1536 × 1024).
const double kSleepAspect = 1536 / 1024;

/// Prince endormi (rig en calques, sinon la pose fixe).
class SleepingZakaria extends StatelessWidget {
  const SleepingZakaria({
    super.key,
    required this.width,
    this.expression,
    this.talking = false,
    this.reduceMotion = false,
  });
  final double width;
  final String? expression;
  final bool talking;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final h = width / kSleepAspect;
    return CharacterView(
      rig: kZakariaSleepRig,
      width: width,
      height: h,
      mood: CharacterMood.sleeping,
      talking: talking,
      viseme: talking ? AudioManager.viseme : null,
      expression: expression,
      reduceMotion: reduceMotion,
      fallback: (_) => GraphicImage(
        'characters/zakaria/zakaria_dort_corps',
        width: width,
        height: h,
        fallback: (_) => SizedBox(width: width, height: h),
      ),
    );
  }
}

/// Bulle complète, dans un carré de côté [size].
class CrystalBubble extends StatefulWidget {
  const CrystalBubble({
    super.key,
    required this.size,
    required this.stage,
    this.expression,
    this.talking = false,
    this.popped = false,
    this.cushion = true,
    this.backLayer = true,
    this.princeWidth = 0.74,
    this.princeBottom = 0.215,
    this.reduceMotion = false,
  });
  final double size;
  final TowerStage stage;

  /// Expression du prince (sinon celle de l'étape).
  final String? expression;
  final bool talking;

  /// La bulle a disparu (réveil) : passe à vrai pour lancer la dissolution.
  final bool popped;
  final bool cushion;

  /// Dessiner l'arrière de la bulle (faux quand un décor le place derrière
  /// lui, comme la balustrade de la tour).
  final bool backLayer;

  /// Largeur du prince et hauteur de ses pieds, en fractions du côté.
  final double princeWidth, princeBottom;
  final bool reduceMotion;

  @override
  State<CrystalBubble> createState() => _CrystalBubbleState();
}

class _CrystalBubbleState extends State<CrystalBubble> with TickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
    value: widget.popped ? 1 : 0,
  );
  late final AnimationController _veil = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
    value: bubbleVeilFor(widget.stage),
  );
  final ValueNotifier<double> _t = ValueNotifier(0);
  late final Ticker _ticker = createTicker((d) => _t.value = d.inMicroseconds / 1e6);

  @override
  void initState() {
    super.initState();
    if (!widget.reduceMotion) _ticker.start();
  }

  @override
  void didUpdateWidget(covariant CrystalBubble old) {
    super.didUpdateWidget(old);
    if (widget.popped && !old.popped) {
      widget.reduceMotion ? _pop.value = 1 : _pop.forward(from: 0);
    } else if (!widget.popped && old.popped) {
      _pop.value = 0;
    }
    if (widget.stage != old.stage) {
      final target = bubbleVeilFor(widget.stage);
      widget.reduceMotion ? _veil.value = target : _veil.animateTo(target, curve: Curves.easeInOut);
    }
    if (widget.reduceMotion && _ticker.isActive) _ticker.stop();
    if (!widget.reduceMotion && !_ticker.isActive) _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _t.dispose();
    _pop.dispose();
    _veil.dispose();
    super.dispose();
  }

  Widget _layer(String id) => GraphicImage(
    'worlds/tour_zakaria/$id',
    width: widget.size,
    height: widget.size,
    fit: BoxFit.fill,
    fallback: (_) => const SizedBox.shrink(),
  );

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    final princeW = s * widget.princeWidth;
    final prince = SleepingZakaria(
      width: princeW,
      expression: widget.expression ?? sleepExpressionFor(widget.stage),
      talking: widget.talking,
      reduceMotion: widget.reduceMotion,
    );
    return SizedBox(
      width: s,
      height: s,
      child: AnimatedBuilder(
        animation: Listenable.merge([_pop, _veil, _t]),
        builder: (context, _) {
          final p = _pop.value;
          // Dissolution : la bulle gonfle à peine et s'efface en 0,6 s.
          final fade = (1 - p / 0.4).clamp(0.0, 1.0);
          final grow = 1 + 0.06 * Curves.easeOut.transform((p / 0.4).clamp(0.0, 1.0));
          final t = _t.value;
          final shimmer = 1 + 0.005 * math.sin(t * 1.3);
          Widget bubble(Widget w, {double opacity = 1, double rot = 0, double scale = 1}) => Positioned.fill(
            child: Opacity(
              opacity: (opacity * fade).clamp(0.0, 1.0),
              child: Transform.rotate(
                angle: rot,
                child: Transform.scale(scale: scale * grow, child: w),
              ),
            ),
          );
          return Stack(
            clipBehavior: Clip.none,
            children: [
              if (widget.cushion) Positioned.fill(child: _layer('bulle_coussin_nuage')),
              if (fade > 0 && widget.backLayer) bubble(_layer('bulle_arriere'), scale: shimmer),
              Positioned(left: (s - princeW) / 2, bottom: s * widget.princeBottom, child: prince),
              if (fade > 0 && _veil.value > 0)
                bubble(_layer('bulle_voile'), opacity: _veil.value * (0.92 + 0.08 * math.sin(t * 0.9)), rot: t * 0.04),
              if (fade > 0) bubble(_layer('bulle_avant'), scale: shimmer),
              if (p > 0 && p < 1)
                Positioned.fill(
                  child: IgnorePointer(child: CustomPaint(painter: _LightsPainter(p))),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Petites lumières qui s'échappent du contour de la bulle et s'éteignent.
class _LightsPainter extends CustomPainter {
  _LightsPainter(this.p);
  final double p;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width * 0.45;
    const n = 36;
    final rnd = math.Random(7);
    const colors = [Color(0xFFFFF5E3), Color(0xFFFFC94A), Color(0xFFF49AC2), Color(0xFF8CCBFF), Color(0xFFB49AEB)];
    for (var i = 0; i < n; i++) {
      final a = i / n * 2 * math.pi + rnd.nextDouble() * 0.2;
      final delay = rnd.nextDouble() * 0.25;
      final k = ((p - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (k <= 0) continue;
      final dist = r * (0.9 + 0.5 * Curves.easeOut.transform(k));
      final pos = c + Offset(math.cos(a), math.sin(a)) * dist + Offset(0, -size.height * 0.12 * k);
      final alpha = (k < 0.3 ? k / 0.3 : (1 - k) / 0.7).clamp(0.0, 1.0);
      final rad = size.width * (0.010 + 0.008 * rnd.nextDouble());
      final col = colors[i % colors.length];
      canvas.drawCircle(
        pos,
        rad * 2.6,
        Paint()
          ..color = col.withValues(alpha: 0.28 * alpha)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, rad * 1.6),
      );
      canvas.drawCircle(pos, rad, Paint()..color = col.withValues(alpha: 0.95 * alpha));
    }
  }

  @override
  bool shouldRepaint(_LightsPainter o) => o.p != p;
}
