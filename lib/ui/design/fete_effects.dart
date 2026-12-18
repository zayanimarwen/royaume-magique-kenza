/// Effets de fête illustrés (lot 09) : pluie de confettis (20 particules
/// découpées dans l'atlas) et feux d'artifice (4 gerbes qui éclosent tour à
/// tour). Effets optionnels : on ne les affiche pas quand les animations
/// sont réduites. Sans les images, rien n'est dessiné.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../graphics/asset_registry.dart';
import '../graphics/graphic_image.dart';

final kConfettiIds = [for (var i = 1; i <= 20; i++) 'worlds/fete/confetti_${i.toString().padLeft(2, '0')}'];
const kFireworkIds = ['worlds/fete/feu_1', 'worlds/fete/feu_2', 'worlds/fete/feu_3', 'worlds/fete/feu_4'];

bool get feteEffectsAvailable =>
    AssetRegistry.instance.has(kConfettiIds.first) && AssetRegistry.instance.has(kFireworkIds.first);

class FeteEffects extends StatefulWidget {
  const FeteEffects({super.key, this.confetti = true, this.fireworks = true, this.count = 34});

  final bool confetti, fireworks;

  /// Nombre de confettis à l'écran.
  final int count;

  @override
  State<FeteEffects> createState() => _FeteEffectsState();
}

class _Particle {
  _Particle(math.Random r, this.id)
    : x = r.nextDouble(),
      phase = r.nextDouble(),
      speed = 0.75 + r.nextDouble() * 0.5,
      size = 0.8 + r.nextDouble() * 0.55,
      sway = 0.012 + r.nextDouble() * 0.025,
      spin = (r.nextBool() ? 1 : -1) * (0.6 + r.nextDouble() * 1.6),
      tilt = r.nextDouble() * math.pi * 2;
  final String id;
  final double x, phase, speed, size, sway, spin, tilt;
}

class _FeteEffectsState extends State<FeteEffects> with SingleTickerProviderStateMixin {
  // Une boucle de 12 s : les confettis tombent en ~7 s, les gerbes éclosent
  // toutes les 3 s.
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat();
  late final List<_Particle> _parts = () {
    final r = math.Random(9);
    return [for (var i = 0; i < widget.count; i++) _Particle(r, kConfettiIds[i % kConfettiIds.length])];
  }();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!feteEffectsAvailable) return const SizedBox.shrink();
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth, h = box.maxHeight;
          final unit = math.min(w, h);
          // Images préparées une fois : seule leur position change.
          final confetti = {
            for (final id in kConfettiIds)
              id: GraphicImage(id, size: unit * 0.05, fallback: (_) => const SizedBox.shrink()),
          };
          return AnimatedBuilder(
            animation: _c,
            builder: (_, _) {
              final t = _c.value * 12; // secondes dans la boucle
              final children = <Widget>[];
              if (widget.fireworks) {
                // Quatre gerbes en haut de l'écran, décalées de 3 s.
                const spots = [(0.18, 0.16), (0.72, 0.1), (0.42, 0.06), (0.88, 0.22)];
                for (var i = 0; i < 4; i++) {
                  final local = (t - i * 3) % 12;
                  if (local > 2.2) continue;
                  final grow = Curves.easeOutCubic.transform((local / 0.7).clamp(0.0, 1.0));
                  final fade = local < 1.2 ? 1.0 : 1 - ((local - 1.2) / 1.0).clamp(0.0, 1.0);
                  final s = unit * (0.26 + 0.06 * (i % 2)) * (0.35 + 0.65 * grow);
                  final (fx, fy) = spots[i];
                  children.add(
                    Positioned(
                      left: w * fx - s / 2,
                      top: h * fy - s / 2 + unit * 0.03 * (1 - grow),
                      width: s,
                      height: s,
                      child: Opacity(
                        opacity: fade,
                        child: GraphicImage(kFireworkIds[i], fallback: (_) => const SizedBox.shrink()),
                      ),
                    ),
                  );
                }
              }
              if (widget.confetti) {
                for (final p in _parts) {
                  final k = (t / 7 * p.speed + p.phase) % 1.0;
                  final s = unit * 0.05 * p.size;
                  final x = w * p.x + math.sin((k * 4 + p.phase) * math.pi) * w * p.sway * 3;
                  final y = -s + (h + 2 * s) * k;
                  children.add(
                    Positioned(
                      left: x - s / 2,
                      top: y - s / 2,
                      width: s,
                      height: s,
                      child: Transform.rotate(
                        angle: p.tilt + p.spin * t,
                        child: FittedBox(child: confetti[p.id]),
                      ),
                    ),
                  );
                }
              }
              return Stack(clipBehavior: Clip.hardEdge, children: children);
            },
          );
        },
      ),
    );
  }
}
