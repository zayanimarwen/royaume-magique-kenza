/// Mécanique « consignes » (les ordres de la reine) : toucher les objets dans
/// l'ordre demandé. Une erreur ne remet pas la progression à zéro.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/pedagogy/exercise.dart';
import '../../ui/art/props.dart';
import '../../ui/widgets/face_view.dart';
import '../bridge.dart';

/// Clés d'objets des consignes -> dessin.
const Map<String, PropKind> instructionPropKinds = {
  'etoile': PropKind.star,
  'fleur': PropKind.flower,
  'couronne': PropKind.crown,
  'coeur': PropKind.heart,
  'lune': PropKind.moon,
  'soleil': PropKind.sun,
  'pomme': PropKind.apple,
  'cle': PropKind.key,
  'coffre': PropKind.chestClosed,
  'baguette': PropKind.wand,
  'papillon': PropKind.butterfly,
  'champignon': PropKind.mushroom,
  'nuage': PropKind.cloud,
  'coquillage': PropKind.shell,
  'flocon': PropKind.snowflake,
  'bonbon': PropKind.candy,
};

PropKind instructionProp(String key) => instructionPropKinds[key] ?? propByName(key) ?? PropKind.star;

class InstructionMechanic extends StatefulWidget {
  final GameBridge bridge;
  const InstructionMechanic({super.key, required this.bridge});
  @override
  State<InstructionMechanic> createState() => _InstructionMechanicState();
}

class _InstructionMechanicState extends State<InstructionMechanic> {
  final Map<int, List<int>> _orders = {}; // objet -> numéros d'étape réussis
  final Map<int, int> _shakes = {};
  int _progress = 0;
  int _mistakes = 0;
  bool _done = false;

  InstructionExercise get ex => widget.bridge.exercise as InstructionExercise;

  void _tap(int i) {
    if (_done || _progress >= ex.steps.length) return;
    final key = ex.objects[i];
    if (ex.steps[_progress] == key) {
      setState(() {
        _orders.putIfAbsent(i, () => []).add(_progress + 1);
        _progress++;
      });
      widget.bridge.sfx('star');
      if (_progress == ex.steps.length) {
        _done = true;
        widget.bridge.finish(errors: _mistakes);
      }
      return;
    }
    // Retoucher un objet déjà validé n'est pas une erreur.
    if (_orders.containsKey(i)) return;
    _mistakes++;
    setState(() => _shakes[i] = (_shakes[i] ?? 0) + 1);
    widget.bridge.mistake();
  }

  /// Index de l'objet attendu (indice visuel).
  int? get _expected {
    if (_progress >= ex.steps.length) return null;
    final k = ex.objects.indexOf(ex.steps[_progress]);
    return k < 0 ? null : k;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final n = ex.objects.length;
        final landscape = box.maxWidth > box.maxHeight * 1.1;
        final cols = landscape ? math.min(n, 4) : math.min(n, n <= 4 ? 2 : 3);
        final rows = (n / math.max(1, cols)).ceil();
        final cellW = box.maxWidth / math.max(1, cols);
        final cellH = box.maxHeight / math.max(1, rows);
        final side = (math.min(cellW, cellH) * 0.72).clamp(64.0, 170.0);
        return ValueListenableBuilder<int>(
          valueListenable: widget.bridge.hintLevel,
          builder: (context, hint, _) {
            final glow = hint > 0 ? _expected : null;
            return Stack(children: [for (var i = 0; i < n; i++) _placed(i, cols, cellW, cellH, side, glow == i)]);
          },
        );
      },
    );
  }

  /// Disposition déterministe : grille légèrement décalée (aspect « éparpillé »).
  Widget _placed(int i, int cols, double cellW, double cellH, double side, bool glow) {
    final r = i ~/ cols, c = i % cols;
    final seed = (ex.objects[i].codeUnits.fold<int>(i * 31, (a, b) => a * 7 + b)) & 0xffff;
    final jx = ((seed % 100) / 100 - 0.5) * (cellW - side) * 0.8;
    final jy = (((seed ~/ 100) % 100) / 100 - 0.5) * (cellH - side) * 0.8;
    final rowShift = r.isOdd ? cellW * 0.12 : -cellW * 0.04;
    final left = (c * cellW + (cellW - side) / 2 + jx + rowShift).clamp(0.0, cols * cellW - side);
    final top = r * cellH + (cellH - side) / 2 + jy;
    return Positioned(
      left: left,
      top: top,
      width: side,
      height: side,
      child: _Shake(tick: _shakes[i] ?? 0, enabled: !widget.bridge.reduceMotion, child: _object(i, side, glow)),
    );
  }

  Widget _object(int i, double side, bool glow) {
    final t = widget.bridge.theme;
    final orders = _orders[i];
    final lit = orders != null;
    return GestureDetector(
      key: ValueKey('instr_$i'),
      behavior: HitTestBehavior.opaque,
      onTap: () => _tap(i),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: side,
            height: side,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: lit ? const Color(0xFFFFF3C4) : Colors.white.withValues(alpha: 0.9),
              border: Border.all(color: lit ? const Color(0xFFFFC94D) : t.secondary, width: lit ? 6 : 4),
              boxShadow: [
                if (lit || glow) const BoxShadow(color: Color(0xAAFFD54F), blurRadius: 24, spreadRadius: 6),
                const BoxShadow(color: Color(0x22000000), blurRadius: 8, offset: Offset(0, 4)),
              ],
            ),
            child: Center(
              child: Prop(kind: instructionProp(ex.objects[i]), size: side * 0.66),
            ),
          ),
          if (lit)
            Positioned(
              right: -4,
              top: -4,
              child: Container(
                constraints: BoxConstraints(minWidth: side * 0.32, minHeight: side * 0.32),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  color: t.primary,
                  borderRadius: BorderRadius.circular(side),
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    orders.join(' · '),
                    style: TextStyle(
                      fontFamily: 'Andika',
                      fontSize: side * 0.2,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Petit tremblement doux, relancé à chaque changement de [tick].
class _Shake extends StatelessWidget {
  final int tick;
  final bool enabled;
  final Widget child;
  const _Shake({required this.tick, required this.enabled, required this.child});
  @override
  Widget build(BuildContext context) {
    if (tick == 0 || !enabled) return child;
    return TweenAnimationBuilder<double>(
      key: ValueKey(tick),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 450),
      builder: (_, v, c) => Transform.translate(offset: Offset(math.sin(v * math.pi * 6) * 8 * (1 - v), 0), child: c),
      child: child,
    );
  }
}
