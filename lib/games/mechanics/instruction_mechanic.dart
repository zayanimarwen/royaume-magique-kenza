/// Mécanique « consignes » (les ordres de la reine) : toucher les objets dans
/// l'ordre demandé. Une erreur ne remet pas la progression à zéro.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/pedagogy/exercise.dart';
import '../../ui/art/props.dart';
import '../../ui/graphics/graphic_image.dart';
import '../../ui/widgets/face_view.dart';
import '../bridge.dart';
import 'game_sprites.dart';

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

  static const _trone = 'games/ordres_reine/ordres_reine_trone';
  static const _coussin = 'games/ordres_reine/ordres_reine_coussin_objet';
  static const _parchemin = 'games/ordres_reine/ordres_reine_parchemin_royal';

  /// Salle du trône illustrée : le trône de la reine (son ordre roulé sur le
  /// siège) et chaque objet posé sur un coussin.
  bool get _art => widget.bridge.activity.id == 'ordres_reine' && gameArt(_trone) && gameArt(_coussin);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final n = ex.objects.length;
        final landscape = box.maxWidth > box.maxHeight * 1.1;
        // Place du trône : en haut (portrait) ou à gauche (paysage).
        final thH = !_art
            ? 0.0
            : landscape
            ? math.min(box.maxHeight * 0.9, box.maxWidth * 0.3 / 0.75)
            : math.min(box.maxHeight * 0.3, box.maxWidth * 0.55 / 0.75);
        final thW = thH * 0.75;
        final offX = landscape ? thW + 12 : 0.0;
        final offY = landscape ? 0.0 : thH * 0.92;
        final areaW = box.maxWidth - offX, areaH = box.maxHeight - offY;
        final cols = landscape ? math.min(n, areaW > areaH * 1.4 ? 4 : 3) : math.min(n, n <= 4 ? 2 : 3);
        final rows = (n / math.max(1, cols)).ceil();
        final cellW = areaW / math.max(1, cols);
        final cellH = areaH / math.max(1, rows);
        final side = (math.min(cellW, cellH) * (_art ? 0.86 : 0.72)).clamp(64.0, 170.0);
        return ValueListenableBuilder<int>(
          valueListenable: widget.bridge.hintLevel,
          builder: (context, hint, _) {
            final glow = hint > 0 ? _expected : null;
            return Stack(
              children: [
                if (_art)
                  _throne(
                    landscape ? 0 : (box.maxWidth - thW) / 2,
                    landscape ? (box.maxHeight - thH) / 2 : 0,
                    thW,
                    thH,
                  ),
                for (var i = 0; i < n; i++) _placed(i, cols, cellW, cellH, side, glow == i, Offset(offX, offY)),
              ],
            );
          },
        );
      },
    );
  }

  /// Le trône ; toucher l'ordre roulé sur le siège le fait relire.
  Widget _throne(double left, double top, double w, double h) {
    final pw = w * 0.64;
    return Positioned(
      left: left,
      top: top,
      width: w,
      height: h,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: GraphicImage(_trone, fit: BoxFit.contain, fallback: (_) => const SizedBox()),
            ),
          ),
          if (gameArt(_parchemin))
            Positioned(
              left: (w - pw) / 2,
              top: h * 0.6 - pw * 0.75 * 0.62,
              width: pw,
              height: pw * 0.75,
              child: GestureDetector(
                key: const ValueKey('instr_parchemin'),
                behavior: HitTestBehavior.opaque,
                onTap: () => widget.bridge.speak(ex.prompt),
                child: AnimatedScale(
                  scale: _done && !widget.bridge.reduceMotion ? 1.12 : 1,
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOutBack,
                  child: GraphicImage(_parchemin, fit: BoxFit.contain, fallback: (_) => const SizedBox()),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Disposition déterministe : grille légèrement décalée (aspect « éparpillé »).
  Widget _placed(int i, int cols, double cellW, double cellH, double side, bool glow, [Offset off = Offset.zero]) {
    final r = i ~/ cols, c = i % cols;
    final seed = (ex.objects[i].codeUnits.fold<int>(i * 31, (a, b) => a * 7 + b)) & 0xffff;
    final jx = ((seed % 100) / 100 - 0.5) * (cellW - side) * 0.8;
    final jy = (((seed ~/ 100) % 100) / 100 - 0.5) * (cellH - side) * 0.8;
    final rowShift = r.isOdd ? cellW * 0.12 : -cellW * 0.04;
    final left = (c * cellW + (cellW - side) / 2 + jx + rowShift).clamp(0.0, cols * cellW - side);
    final top = r * cellH + (cellH - side) / 2 + jy;
    return Positioned(
      left: off.dx + left,
      top: off.dy + top,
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
          if (_art)
            _onCushion(i, side, lit, glow)
          else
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

/// Objet posé sur un coussin royal (coussin 384 × 256, objet au-dessus).
extension on _InstructionMechanicState {
  Widget _onCushion(int i, double side, bool lit, bool glow) {
    final cw = side, ch = side * 2 / 3;
    return SizedBox(
      width: side,
      height: side,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          if (lit || glow)
            Positioned(
              bottom: ch * 0.2,
              child: Container(
                width: side * 0.8,
                height: side * 0.6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFFD54F).withValues(alpha: lit ? 0.75 : 0.55),
                      blurRadius: 28,
                      spreadRadius: 6,
                    ),
                  ],
                ),
              ),
            ),
          Positioned(
            bottom: 0,
            child: GraphicImage(
              _InstructionMechanicState._coussin,
              width: cw,
              height: ch,
              fit: BoxFit.contain,
              fallback: (_) => const SizedBox(),
            ),
          ),
          Positioned(
            bottom: ch * 0.42,
            child: AnimatedScale(
              scale: lit && !widget.bridge.reduceMotion ? 1.1 : 1,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutBack,
              child: Prop(kind: instructionProp(ex.objects[i]), size: side * 0.6),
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
