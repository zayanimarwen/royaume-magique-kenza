/// Mécanique « labyrinthe » : Luna avance de pierre en pierre sur les cases
/// valides, du départ (déjà foulé) jusqu'au château.
///
/// Toucher une case voisine la fait entendre et la sélectionne ; un second
/// toucher (ou « J'y vais ») y fait avancer Luna si la case est sur le chemin.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/pedagogy/exercise.dart';
import '../../ui/art/luna.dart';
import '../../ui/graphics/graphic_image.dart';
import 'game_sprites.dart';
import '../../ui/art/props.dart';
import '../../ui/widgets/common.dart';
import '../../ui/widgets/face_view.dart';
import '../bridge.dart';
import 'stimulus.dart';

class MazeMechanic extends StatefulWidget {
  final GameBridge bridge;
  const MazeMechanic({super.key, required this.bridge});
  @override
  State<MazeMechanic> createState() => _MazeMechanicState();
}

class _MazeMechanicState extends State<MazeMechanic> {
  late final List<int> _walked = [ex.path.first];
  final Map<int, int> _shakes = {};
  int? _selected;
  int _mistakes = 0;
  bool _done = false;

  MazeExercise get ex => widget.bridge.exercise as MazeExercise;
  int get _current => _walked.last;

  bool _adjacent(int a, int b) {
    final ra = a ~/ ex.cols, ca = a % ex.cols, rb = b ~/ ex.cols, cb = b % ex.cols;
    return (ra - rb).abs() + (ca - cb).abs() == 1;
  }

  /// Prochaine case correcte (pour l'indice visuel).
  int? get _nextCorrect {
    final k = ex.path.indexOf(_current);
    if (k >= 0 && k + 1 < ex.path.length && !_walked.contains(ex.path[k + 1])) return ex.path[k + 1];
    for (final p in ex.path) {
      if (!_walked.contains(p) && _adjacent(_current, p)) return p;
    }
    return null;
  }

  Future<void> _tap(int i) async {
    if (_done) return;
    final face = ex.cells[i];
    final movable = i != _current && !_walked.contains(i) && _adjacent(_current, i);
    if (!movable) {
      if (face.speak != null) await widget.bridge.speak(face.speak!);
      return;
    }
    if (face.speak != null && _selected != i) {
      setState(() => _selected = i);
      widget.bridge.sfx('tap');
      await widget.bridge.speak(face.speak!);
      return;
    }
    _go(i);
  }

  void _go(int i) {
    if (_done) return;
    if (ex.path.contains(i) && !_walked.contains(i)) {
      setState(() {
        _walked.add(i);
        _selected = null;
      });
      widget.bridge.sfx('step');
      if (i == ex.path.last) {
        _done = true;
        widget.bridge.finish(errors: _mistakes);
      }
    } else {
      _mistakes++;
      setState(() {
        _shakes[i] = (_shakes[i] ?? 0) + 1;
        _selected = null;
      });
      widget.bridge.mistake();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.bridge.theme;
    final go = PillButton(
      key: const ValueKey('maze_go'),
      label: 'J’y vais !',
      color: t.primary,
      leading: const Icon(Icons.directions_walk_rounded, color: Colors.white, size: 30),
      onTap: _selected == null || _done ? null : () => _go(_selected!),
    );
    Widget board() => LayoutBuilder(
      builder: (context, b) => Center(
        child: FittedBox(fit: BoxFit.scaleDown, child: _board(Size(math.max(b.maxWidth, 1), math.max(b.maxHeight, 1)))),
      ),
    );
    return LayoutBuilder(
      builder: (context, box) {
        // Écran large et bas (téléphone en paysage) : consigne et bouton à
        // gauche, labyrinthe à droite sur toute la hauteur.
        if (box.maxWidth > box.maxHeight * 1.4) {
          return Row(
            children: [
              SizedBox(
                width: math.min(260.0, box.maxWidth * 0.32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    StimulusArea(bridge: widget.bridge, maxHeight: math.min(130.0, box.maxHeight * 0.4)),
                    const SizedBox(height: 10),
                    go,
                  ],
                ),
              ),
              Expanded(child: board()),
            ],
          );
        }
        final stimH = math.min(150.0, box.maxHeight * 0.2);
        return Column(
          children: [
            StimulusArea(bridge: widget.bridge, maxHeight: stimH),
            Expanded(child: board()),
            Padding(padding: const EdgeInsets.only(top: 6, bottom: 6), child: go),
          ],
        );
      },
    );
  }

  Widget _board(Size area) {
    const gap = 8.0;
    final cell = math
        .min((area.width - gap * (ex.cols + 1)) / ex.cols, (area.height - gap * (ex.rows + 1)) / ex.rows)
        .clamp(24.0, 190.0);
    final w = cell * ex.cols + gap * (ex.cols + 1);
    final h = cell * ex.rows + gap * (ex.rows + 1);
    Offset pos(int i) => Offset(gap + (i % ex.cols) * (cell + gap), gap + (i ~/ ex.cols) * (cell + gap));
    final reduce = widget.bridge.reduceMotion;
    final token = cell * 0.46;
    final cur = pos(_current);
    final goal = pos(ex.path.last);
    final hedge = gameArt(_haie);
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: hedge ? const Color(0xFF5E9E55) : const Color(0xFF9FD8A8).withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: hedge ? const Color(0xFF3F7A3A) : Colors.white, width: 3),
      ),
      child: ValueListenableBuilder<int>(
        valueListenable: widget.bridge.hintLevel,
        builder: (context, hint, _) {
          final glow = hint > 0 && !_done ? _nextCorrect : null;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              // Haies du labyrinthe : blocs de feuillage qui se chevauchent sous
              // les cases (les allées).
              if (hedge) ..._hedges(w, h, cell),
              for (var i = 0; i < ex.cells.length && i < ex.rows * ex.cols; i++)
                Positioned(
                  left: pos(i).dx,
                  top: pos(i).dy,
                  width: cell,
                  height: cell,
                  child: _Shake(tick: _shakes[i] ?? 0, enabled: !reduce, child: _cell(i, cell, glow == i)),
                ),
              if (gameArt(_flag))
                Positioned(
                  left: goal.dx + cell * 0.58,
                  top: goal.dy - cell * 0.42,
                  child: IgnorePointer(
                    child: GraphicImage(
                      _flag,
                      width: cell * 0.5,
                      height: cell * 0.75,
                      fit: BoxFit.contain,
                      fallback: (_) => const SizedBox(),
                    ),
                  ),
                )
              else
                Positioned(
                  left: goal.dx + cell * 0.62,
                  top: goal.dy - cell * 0.12,
                  child: IgnorePointer(
                    child: Prop(kind: PropKind.castleSmall, size: cell * 0.5),
                  ),
                ),
              AnimatedPositioned(
                duration: Duration(milliseconds: reduce ? 0 : 380),
                curve: Curves.easeOutBack,
                left: cur.dx - token * 0.2,
                top: cur.dy - token * 0.25,
                child: IgnorePointer(
                  child: LunaWidget(
                    size: token,
                    reduceMotion: reduce,
                    mood: _done ? LunaMood.celebrating : LunaMood.happy,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  static const _flag = 'games/labyrinthe/labyrinthe_drapeau_arrivee';
  static const _haie = 'games/labyrinthe/labyrinthe_haie_bloc';

  List<Widget> _hedges(double w, double h, double cell) {
    final b = (cell * 0.42).clamp(22.0, 80.0);
    final step = b * 0.72;
    return [
      for (var y = -b * 0.3; y < h - b * 0.4; y += step)
        for (var x = -b * 0.3; x < w - b * 0.4; x += step)
          Positioned(
            left: x,
            top: y,
            width: b,
            height: b,
            child: IgnorePointer(
              child: GraphicImage(_haie, fit: BoxFit.contain, fallback: (_) => const SizedBox()),
            ),
          ),
    ];
  }

  Widget _cell(int i, double side, bool glow) {
    final t = widget.bridge.theme;
    final walked = _walked.contains(i);
    final selected = _selected == i;
    final isGoal = i == ex.path.last;
    return GestureDetector(
      key: ValueKey('maze_cell_$i'),
      behavior: HitTestBehavior.opaque,
      onTap: () => _tap(i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          color: walked
              ? const Color(0xFFFFF3C4)
              : (isGoal ? const Color(0xFFFBE3F0) : Colors.white.withValues(alpha: 0.93)),
          borderRadius: BorderRadius.circular(side * 0.28),
          border: Border.all(
            color: selected ? t.primary : (walked ? const Color(0xFFFFC94D) : t.secondary),
            width: selected ? 6 : 4,
          ),
          boxShadow: [
            if (glow) const BoxShadow(color: Color(0xCCFFD54F), blurRadius: 22, spreadRadius: 6),
            const BoxShadow(color: Color(0x22000000), blurRadius: 6, offset: Offset(0, 3)),
          ],
        ),
        padding: EdgeInsets.all(side * 0.06),
        child: Center(
          child: FaceView(ex.cells[i], size: side * 0.8, textColor: t.ink),
        ),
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
      builder: (_, v, c) => Transform.translate(offset: Offset(math.sin(v * math.pi * 6) * 7 * (1 - v), 0), child: c),
      child: child,
    );
  }
}
