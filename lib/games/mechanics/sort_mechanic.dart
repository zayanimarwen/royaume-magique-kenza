/// Mécanique « trier » : le dragon gourmand et le panier (ou d'autres bacs).
///
/// Les éléments arrivent un par un (la pile montre combien il en reste).
/// Toucher la carte la fait entendre ; on la glisse dans un bac ou on touche
/// directement le bac. Mauvais bac : la carte rebondit doucement.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/themes.dart';
import '../../core/pedagogy/exercise.dart';
import '../../ui/art/props.dart';
import '../../ui/widgets/face_view.dart';
import '../bridge.dart';
import 'game_sprites.dart';
import 'stimulus.dart';
import '../../ui/design/nav_icon.dart';

class SortMechanic extends StatefulWidget {
  final GameBridge bridge;
  const SortMechanic({super.key, required this.bridge});
  @override
  State<SortMechanic> createState() => _SortMechanicState();
}

class _SortMechanicState extends State<SortMechanic> {
  int _current = 0;
  int _mistakes = 0;
  int _shake = 0;
  bool _selected = false;
  bool _done = false;
  int? _munching;
  late final List<List<int>> _sorted;
  Timer? _munchTimer;

  GameBridge get b => widget.bridge;
  SortExercise get ex => b.exercise as SortExercise;
  KingdomTheme get t => b.theme;

  @override
  void initState() {
    super.initState();
    _sorted = [for (final _ in ex.bins) <int>[]];
    b.hintLevel.addListener(_onHint);
  }

  @override
  void dispose() {
    b.hintLevel.removeListener(_onHint);
    _munchTimer?.cancel();
    super.dispose();
  }

  void _onHint() {
    if (mounted) setState(() {});
  }

  bool get _hasItem => _current < ex.items.length;

  void _tapItem() {
    if (!_hasItem) return;
    final f = ex.items[_current].$1;
    setState(() => _selected = true);
    final say = f.speak ?? f.text;
    if (say != null && ex.mode != ReadingMode.autonomous) b.speak(say);
  }

  void _drop(int bin) {
    if (!_hasItem || _done) return;
    final target = ex.items[_current].$2;
    if (bin != target) {
      _mistakes++;
      setState(() {
        _shake++;
        _selected = false;
      });
      b.mistake();
      return;
    }
    final isDragon = propByName(ex.bins[bin].prop) == PropKind.dragon;
    b.sfx(isDragon ? 'dragon_munch' : 'apple_drop');
    _munchTimer?.cancel();
    setState(() {
      _sorted[bin].add(_current);
      _current++;
      _selected = false;
      _munching = bin;
    });
    _munchTimer = Timer(const Duration(milliseconds: 500), () {
      if (mounted) setState(() => _munching = null);
    });
    if (!_hasItem) {
      _done = true;
      b.finish(errors: _mistakes);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final stimH = (box.maxHeight * 0.2).clamp(92.0, 150.0);
        return Column(
          children: [
            StimulusArea(bridge: b, maxHeight: stimH),
            Expanded(
              child: LayoutBuilder(
                builder: (context, c) {
                  final w = c.maxWidth, h = c.maxHeight;
                  final landscape = w > h * 1.15 && ex.bins.length == 2;
                  if (landscape) {
                    final binW = w * 0.3;
                    final itemS = math.min(w * 0.3, h * 0.62);
                    return Row(
                      children: [
                        SizedBox(width: binW, child: _bin(0, binW, h)),
                        Expanded(child: _itemArea(itemS)),
                        SizedBox(width: binW, child: _bin(1, binW, h)),
                      ],
                    );
                  }
                  final binW = w / ex.bins.length;
                  final binH = h * 0.5;
                  final itemS = math.min(w * 0.5, h * 0.36);
                  return Column(
                    children: [
                      SizedBox(
                        height: binH,
                        child: Row(
                          children: [for (var i = 0; i < ex.bins.length; i++) Expanded(child: _bin(i, binW, binH))],
                        ),
                      ),
                      Expanded(child: _itemArea(itemS)),
                    ],
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _bin(int i, double w, double h) {
    final bin = ex.bins[i];
    final kind = propByName(bin.prop) ?? PropKind.basket;
    final hint = b.hintLevel.value > 0 && _hasItem && ex.items[_current].$2 == i;
    final propSize = math.min(w * 0.75, h * 0.5);
    final munch = _munching == i && !b.reduceMotion;
    return DragTarget<int>(
      onWillAcceptWithDetails: (_) => !_done,
      onAcceptWithDetails: (_) => _drop(i),
      builder: (context, cand, _) {
        final hover = cand.isNotEmpty;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _drop(i),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: hover ? 0.85 : 0.55),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: hover || hint ? t.accent : t.secondary.withValues(alpha: 0.6),
                  width: hover || hint ? 6 : 3,
                ),
                boxShadow: [
                  const BoxShadow(color: Color(0x1F000000), blurRadius: 10, offset: Offset(0, 4)),
                  if (hint) BoxShadow(color: t.accent.withValues(alpha: 0.7), blurRadius: 20, spreadRadius: 3),
                ],
              ),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedRotation(
                          turns: munch ? -0.03 : 0,
                          duration: const Duration(milliseconds: 180),
                          child: AnimatedScale(
                            scale: munch ? 1.18 : (hover ? 1.08 : 1),
                            duration: const Duration(milliseconds: 180),
                            curve: Curves.easeOutBack,
                            child: _binArt(kind, propSize, munch),
                          ),
                        ),
                        if (bin.text != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: ReadingText(bin.text!, size: math.max(22, propSize * 0.2), color: t.ink),
                          ),
                        if (_sorted[i].isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: SizedBox(
                              width: propSize,
                              child: Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 4,
                                runSpacing: 4,
                                children: [for (final k in _sorted[i]) _mini(ex.items[k].$1, propSize * 0.22)],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Bac illustré (lot 04A) pour le dragon des sons, dessin sinon.
  Widget _binArt(PropKind kind, double size, bool munch) {
    if (b.activity.id == 'dragon_sons') {
      if (kind == PropKind.dragon && DragonSprite.available) {
        return DragonSprite(height: size * 1.25, eating: munch, happy: _done, reduce: b.reduceMotion);
      }
      if (kind == PropKind.basket && SortBasketSprite.available) return SortBasketSprite(size: size);
    }
    return Prop(kind: kind, size: size);
  }

  Widget _mini(Face f, double s) => Container(
    width: s,
    height: s,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: t.secondary, width: 2),
    ),
    child: Padding(
      padding: const EdgeInsets.all(2),
      child: FaceView(
        Face(picture: f.picture, text: f.picture == null ? f.text : null),
        size: s - 4,
        textColor: t.ink,
      ),
    ),
  );

  Widget _itemArea(double s) {
    if (!_hasItem) {
      return Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: b.reduceMotion ? 1 : 0.3, end: 1),
          duration: const Duration(milliseconds: 600),
          curve: Curves.elasticOut,
          builder: (_, v, child) => Transform.scale(scale: v, child: child),
          child: Prop(kind: PropKind.star, size: s * 0.6),
        ),
      );
    }
    final remaining = ex.items.length - _current - 1;
    final face = ex.items[_current].$1;
    final card = _itemCard(face, s);
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              key: ValueKey('shake$_shake'),
              tween: Tween(begin: _shake == 0 || b.reduceMotion ? 1 : 0, end: 1),
              duration: const Duration(milliseconds: 600),
              builder: (_, v, child) => Transform.translate(
                offset: Offset(math.sin(v * math.pi * 5) * 18 * (1 - v), -math.sin(v * math.pi) * 20 * (1 - v)),
                child: child,
              ),
              child: AnimatedSwitcher(
                duration: Duration(milliseconds: b.reduceMotion ? 1 : 300),
                transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
                child: KeyedSubtree(
                  key: ValueKey('item$_current'),
                  child: Draggable<int>(
                    data: _current,
                    feedback: Material(color: Colors.transparent, child: _itemCard(face, s, lifted: true)),
                    childWhenDragging: SizedBox(width: s, height: s),
                    child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: _tapItem, child: card),
                  ),
                ),
              ),
            ),
            if (remaining > 0)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: SizedBox(
                  height: 34,
                  width: 30.0 + 10 * math.min(remaining, 8),
                  child: Stack(
                    children: [
                      for (var k = 0; k < math.min(remaining, 8); k++)
                        Positioned(
                          left: k * 10.0,
                          child: Container(
                            width: 30,
                            height: 34,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [t.primary, t.secondary]),
                              borderRadius: BorderRadius.circular(7),
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _itemCard(Face f, double s, {bool lifted = false}) {
    final canSpeak = ex.mode != ReadingMode.autonomous && (f.speak ?? f.text) != null;
    return AnimatedScale(
      scale: _selected && !lifted ? 1.06 : 1,
      duration: const Duration(milliseconds: 200),
      child: Container(
        width: s,
        height: s,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: _selected ? t.primary : t.secondary, width: _selected ? 6 : 4),
          boxShadow: [
            BoxShadow(color: const Color(0x33000000), blurRadius: lifted ? 18 : 10, offset: Offset(0, lifted ? 9 : 5)),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            FaceView(f, size: s * 0.82, textColor: t.ink),
            if (canSpeak)
              Positioned(
                right: 8,
                top: 8,
                child: CircleAvatar(
                  radius: s * 0.09,
                  backgroundColor: t.primary,
                  child: NavIcon(Icons.volume_up_rounded, color: Colors.white, size: s * 0.11),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
