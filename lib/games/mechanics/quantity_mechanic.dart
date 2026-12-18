/// Mécanique « quantités » : remplir un panier (ajouter, retirer, compléter)
/// ou payer le marchand avec des pièces de 1, 2 et 5 étoiles.
///
/// Le nombre attendu n'est jamais affiché par la mécanique elle-même : seul le
/// stimulus de l'exercice (zone du haut) le montre quand le gabarit le prévoit.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/pedagogy/exercise.dart';
import '../../ui/art/props.dart';
import '../../ui/widgets/common.dart';
import '../../ui/widgets/face_view.dart';
import '../activities.dart';
import '../bridge.dart';
import 'game_sprites.dart';
import 'stimulus.dart';

class QuantityMechanic extends StatefulWidget {
  final GameBridge bridge;
  const QuantityMechanic({super.key, required this.bridge});
  @override
  State<QuantityMechanic> createState() => _QuantityMechanicState();
}

/// Objet déplacé : depuis la réserve (valeur) ou depuis le panier (index).
class _Move {
  final bool fromBasket;
  final int index;
  final int value;
  const _Move.add(this.value) : fromBasket = false, index = -1;
  const _Move.remove(this.index, this.value) : fromBasket = true;
}

class _QuantityMechanicState extends State<QuantityMechanic> {
  late List<int> _placed; // valeurs des objets / pièces posés
  bool _busy = false;
  bool _done = false;
  int _shake = 0;

  QuantityExercise get ex => widget.bridge.exercise as QuantityExercise;
  bool get _merchant => widget.bridge.activity.skin == Skin.merchant;
  int get _total => _merchant ? _placed.fold(0, (a, b) => a + b) : _placed.length;
  int get _capacity => math.max(ex.maxObjects, _merchant ? 1 : ex.initial);
  PropKind get _kind => propByName(ex.prop) ?? PropKind.apple;
  // Panier illustré pour tous les objets ; pommes illustrées seulement quand
  // la consigne parle de pommes (sinon coquillages, poissons… restent dessinés).
  bool get _orchard => !_merchant && OrchardArt.available;
  bool get _apples => _orchard && _kind == PropKind.apple;
  bool get _shopArt => _merchant && MerchantArt.available;

  /// Objet à compter : pomme illustrée (rangée rouge, puis verte) ou objet dessiné.
  Widget _thing(int i, double side) =>
      _apples ? OrchardArt.apple(side, green: (i ~/ 5).isOdd) : Prop(kind: _kind, size: side);
  Widget _coin(int v, double side) =>
      _shopArt ? CoinSprite(value: v, size: side) : Prop(kind: _coinKind(v), size: side);

  List<int> get _tokens {
    final t = ex.tokens.where((v) => v == 1 || v == 2 || v == 5).toSet().toList()..sort();
    return t.isEmpty ? const [1] : t;
  }

  static PropKind _coinKind(int v) => switch (v) {
    5 => PropKind.coin5,
    2 => PropKind.coin2,
    _ => PropKind.coin1,
  };

  @override
  void initState() {
    super.initState();
    _placed = _merchant ? _decompose(ex.initial) : List.filled(ex.initial, 1, growable: true);
  }

  /// Décomposition gloutonne avec les pièces disponibles.
  List<int> _decompose(int amount) {
    final out = <int>[];
    var left = amount;
    for (final v in _tokens.reversed) {
      while (left >= v) {
        out.add(v);
        left -= v;
      }
    }
    return out;
  }

  bool get _locked => _busy || _done;

  void _add(int value) {
    if (_locked || _placed.length >= _capacity) return;
    setState(() => _placed.add(value));
    widget.bridge.sfx(_merchant ? 'coin' : 'apple_drop');
  }

  void _remove(int index) {
    if (_locked || index < 0 || index >= _placed.length) return;
    setState(() => _placed.removeAt(index));
    widget.bridge.sfx('pop');
  }

  Future<void> _validate() async {
    if (_locked) return;
    setState(() => _busy = true);
    final total = _total;
    final v = await widget.bridge.submit(total == ex.target, response: '$total');
    if (!mounted) return;
    switch (v) {
      case Verdict.correct:
        setState(() {
          _busy = false;
          _done = true;
        });
      case Verdict.retry:
        setState(() {
          _busy = false;
          _shake++;
        });
      case Verdict.reveal:
        setState(() {
          _busy = false;
          _done = true;
        });
        await _animateToTarget();
    }
  }

  /// Montre la bonne quantité, objet par objet (ou d'un coup sans animations).
  Future<void> _animateToTarget() async {
    final goal = _merchant ? _decompose(ex.target) : List.filled(ex.target, 1, growable: true);
    if (widget.bridge.reduceMotion) {
      setState(() => _placed = goal);
      return;
    }
    if (_merchant) {
      setState(() => _placed = []);
      for (final c in goal) {
        await Future<void>.delayed(const Duration(milliseconds: 300));
        if (!mounted) return;
        setState(() => _placed.add(c));
      }
      return;
    }
    while (_placed.length != goal.length) {
      await Future<void>.delayed(const Duration(milliseconds: 280));
      if (!mounted) return;
      setState(() => _placed.length > goal.length ? _placed.removeLast() : _placed.add(1));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.bridge.theme;
    return LayoutBuilder(
      builder: (context, box) {
        final landscape = box.maxWidth > box.maxHeight * 1.1;
        final stimH = math.min(160.0, box.maxHeight * 0.22);
        final source = _merchant ? _purse() : _reservoir();
        final target = _Shake(
          tick: _shake,
          enabled: !widget.bridge.reduceMotion,
          child: _merchant ? _counter() : _basket(),
        );
        return Column(
          children: [
            StimulusArea(bridge: widget.bridge, maxHeight: stimH),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: landscape
                    ? Row(
                        children: [
                          Expanded(child: source),
                          const SizedBox(width: 16),
                          Expanded(child: target),
                        ],
                      )
                    : Column(
                        children: [
                          Expanded(flex: _merchant ? 2 : 1, child: source),
                          const SizedBox(height: 10),
                          Expanded(flex: _merchant ? 3 : 1, child: target),
                        ],
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 6),
              child: PillButton(
                key: const ValueKey('quantity_validate'),
                label: 'Valider',
                color: t.primary,
                leading: const Icon(Icons.check_circle_rounded, color: Colors.white, size: 32),
                onTap: _locked ? null : _validate,
              ),
            ),
          ],
        );
      },
    );
  }

  // ------------------------------------------------------------ panier

  double _itemSide(Size s, int count, {double reserved = 0}) {
    final rows = math.max(1, (count / 5).ceil());
    final byW = (s.width - 24) / 5 - 8;
    final byH = (s.height - reserved - 24) / rows - 8;
    return math.min(byW, byH).clamp(26.0, 84.0);
  }

  Widget _reservoir() {
    final left = _capacity - _placed.length;
    return DragTarget<_Move>(
      onWillAcceptWithDetails: (d) => d.data.fromBasket && !_locked,
      onAcceptWithDetails: (d) => _remove(d.data.index),
      builder: (context, cand, _) => LayoutBuilder(
        builder: (context, b) {
          final side = _itemSide(b.biggest, _capacity);
          return Container(
            decoration: BoxDecoration(
              color: const Color(0xFFE6F6DF)
                  .withValues(alpha: _orchard ? (cand.isEmpty ? 0.45 : 0.7) : (cand.isEmpty ? 0.85 : 1)),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: const Color(0xFF7FCF84), width: 4),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (!_orchard)
                  Opacity(
                    opacity: 0.35,
                    child: Prop(kind: PropKind.tree, size: math.min(b.maxWidth, b.maxHeight) * 0.9),
                  ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Center(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (var i = 0; i < left; i++)
                          _item(
                            key: ValueKey('reserve_$i'),
                            side: side,
                            data: const _Move.add(1),
                            onTap: () => _add(1),
                            child: _thing(0, side),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _basket() {
    if (_orchard) return _wovenBasket();
    return DragTarget<_Move>(
      onWillAcceptWithDetails: (d) => !d.data.fromBasket && !_locked,
      onAcceptWithDetails: (d) => _add(d.data.value),
      builder: (context, cand, _) => LayoutBuilder(
        builder: (context, b) {
          final basketH = math.min(b.maxHeight * 0.3, 90.0);
          final side = _itemSide(b.biggest, _capacity, reserved: basketH);
          final rows = <List<int>>[];
          for (var i = 0; i < _placed.length; i += 5) {
            rows.add([for (var j = i; j < math.min(i + 5, _placed.length); j++) j]);
          }
          return Container(
            decoration: BoxDecoration(
              color: cand.isEmpty ? const Color(0xFFFFF6E5) : const Color(0xFFFFEBC2),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: _done ? const Color(0xFFFFC94D) : const Color(0xFFD9A066),
                width: _done ? 6 : 4,
              ),
            ),
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final r in rows)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (final i in r)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 3),
                                    child: _item(
                                      key: ValueKey('basket_$i'),
                                      side: side,
                                      data: _Move.remove(i, 1),
                                      onTap: () => _remove(i),
                                      child: _thing(i, side),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Prop(kind: PropKind.basket, size: basketH),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Panier illustré : fond du panier, pommes posées dedans, puis le bord
  /// avant par-dessus (il cache le bas de la dernière rangée, comme un vrai panier).
  Widget _wovenBasket() {
    return DragTarget<_Move>(
      onWillAcceptWithDetails: (d) => !d.data.fromBasket && !_locked,
      onAcceptWithDetails: (d) => _add(d.data.value),
      builder: (context, cand, _) => LayoutBuilder(
        builder: (context, b) {
          final w = math.min(b.maxWidth, b.maxHeight * OrchardArt.ratio);
          final h = w / OrchardArt.ratio;
          const r = OrchardArt.inside;
          final rows = math.max(1, (_capacity / 5).ceil());
          final side = math.min(w * r.width / 5 - 6, h * r.height / rows - 6).clamp(24.0, 84.0);
          return Center(
            // Pas de halo carré autour du panier : il grossit un peu quand on y
            // glisse une pomme, et sautille quand c'est réussi.
            child: AnimatedScale(
              scale: _done ? 1.06 : (cand.isNotEmpty ? 1.04 : 1),
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutBack,
              child: SizedBox(
                width: w,
                height: h,
                child: Stack(
                  children: [
                    Positioned.fill(child: OrchardArt.back()),
                    Positioned(
                      left: w * r.left,
                      top: h * r.top,
                      width: w * r.width,
                      height: h * r.height,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          for (var row = (_placed.length - 1) ~/ 5; row >= 0; row--)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (var k = row * 5; k < math.min(row * 5 + 5, _placed.length); k++)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 3),
                                      child: _item(
                                        key: ValueKey('basket_$k'),
                                        side: side,
                                        data: _Move.remove(k, 1),
                                        onTap: () => _remove(k),
                                        child: _thing(k, side),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    Positioned.fill(child: IgnorePointer(child: OrchardArt.front())),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _item({
    required Key key,
    required double side,
    required _Move data,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return Draggable<_Move>(
      key: key,
      data: data,
      maxSimultaneousDrags: _locked ? 0 : 1,
      feedback: SizedBox.square(
        dimension: side * 1.15,
        child: FittedBox(child: child),
      ),
      childWhenDragging: Opacity(opacity: 0.25, child: child),
      child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: child),
    );
  }

  // ------------------------------------------------------------ marchand

  Widget _purse() {
    return DragTarget<_Move>(
      onWillAcceptWithDetails: (d) => d.data.fromBasket && !_locked,
      onAcceptWithDetails: (d) => _remove(d.data.index),
      builder: (context, cand, _) => LayoutBuilder(
        builder: (context, b) {
          final n = _tokens.length;
          if (_shopArt) {
            // Bourse illustrée posée à gauche ; les pièces en sortent.
            final side = math.min((b.maxWidth - 40) / (n + 1.1) - 16, b.maxHeight - 40).clamp(56.0, 120.0);
            return Container(
              decoration: BoxDecoration(
                color: const Color(0xFFFFF5E3).withValues(alpha: cand.isEmpty ? 0.55 : 0.8),
                borderRadius: BorderRadius.circular(36),
                border: Border.all(color: cand.isEmpty ? const Color(0xFFB49AEB) : const Color(0xFFFFC94D), width: 4),
              ),
              child: Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    IgnorePointer(child: MerchantArt.purse(side * 1.1)),
                    for (final v in _tokens)
                      _item(
                        key: ValueKey('purse_$v'),
                        side: side,
                        data: _Move.add(v),
                        onTap: () => _add(v),
                        child: _coin(v, side),
                      ),
                  ],
                ),
              ),
            );
          }
          final side = math.min((b.maxWidth - 40) / n - 16, b.maxHeight - 40).clamp(56.0, 120.0);
          return Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFE0A86E), Color(0xFFB87A48)],
              ),
              borderRadius: BorderRadius.circular(36),
              border: Border.all(color: cand.isEmpty ? const Color(0xFF8A5A33) : const Color(0xFFFFC94D), width: 4),
            ),
            child: Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 16,
                runSpacing: 8,
                children: [
                  for (final v in _tokens)
                    _item(
                      key: ValueKey('purse_$v'),
                      side: side,
                      data: _Move.add(v),
                      onTap: () => _add(v),
                      child: Prop(kind: _coinKind(v), size: side),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _counter() {
    if (_shopArt) return _stall();
    final t = widget.bridge.theme;
    return DragTarget<_Move>(
      onWillAcceptWithDetails: (d) => !d.data.fromBasket && !_locked,
      onAcceptWithDetails: (d) => _add(d.data.value),
      builder: (context, cand, _) => LayoutBuilder(
        builder: (context, b) {
          final awningH = math.min(36.0, b.maxHeight * 0.14);
          final itemSide = math.min(90.0, b.maxHeight * 0.3);
          final coinSide = math
              .min((b.maxWidth - 40) / 5 - 8, (b.maxHeight - awningH - itemSide - 40) / 2 - 8)
              .clamp(30.0, 72.0);
          return Container(
            decoration: BoxDecoration(
              color: cand.isEmpty ? const Color(0xFFFFF6E5) : const Color(0xFFFFEBC2),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: _done ? const Color(0xFFFFC94D) : t.secondary, width: _done ? 6 : 4),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                SizedBox(
                  height: awningH,
                  child: Row(
                    children: [
                      for (var i = 0; i < 8; i++)
                        Expanded(child: ColoredBox(color: i.isEven ? t.primary : Colors.white)),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Prop(kind: PropKind.gift, size: itemSide),
                ),
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (var i = 0; i < _placed.length; i++)
                            _item(
                              key: ValueKey('counter_$i'),
                              side: coinSide,
                              data: _Move.remove(i, _placed[i]),
                              onTap: () => _remove(i),
                              child: Prop(kind: _coinKind(_placed[i]), size: coinSide),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Étal illustré : le trésor à acheter et son étiquette de prix sous
  /// l'auvent, les pièces données posées sur le comptoir.
  Widget _stall() {
    return DragTarget<_Move>(
      onWillAcceptWithDetails: (d) => !d.data.fromBasket && !_locked,
      onAcceptWithDetails: (d) => _add(d.data.value),
      builder: (context, cand, _) => LayoutBuilder(
        builder: (context, b) {
          final w = math.min(b.maxWidth, b.maxHeight * MerchantArt.ratio);
          final h = w / MerchantArt.ratio;
          const shop = MerchantArt.shop, counter = MerchantArt.counter;
          final itemSide = h * shop.height * 0.95;
          final cw = w * counter.width, ch = h * counter.height;
          final perRow = math.max(5, (_placed.length / 2).ceil());
          final rows = _placed.length > perRow ? 2 : 1;
          final coinSide = math.min(cw / perRow - 4, ch / rows - 4).clamp(22.0, 72.0);
          final ink = widget.bridge.theme.ink;
          return Center(
            child: AnimatedScale(
              scale: _done ? 1.04 : (cand.isNotEmpty ? 1.02 : 1),
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutBack,
              child: SizedBox(
                width: w,
                height: h,
                child: Stack(
                  children: [
                    Positioned.fill(child: IgnorePointer(child: MerchantArt.stall())),
                    // Le trésor à acheter sous l'auvent, avec son étiquette de prix.
                    Positioned(
                      left: w * shop.left,
                      top: h * shop.top,
                      width: w * shop.width,
                      height: h * shop.height,
                      child: IgnorePointer(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Prop(kind: PropKind.gift, size: itemSide),
                            if (MerchantArt.hasTag) ...[
                              SizedBox(width: itemSide * 0.08),
                              SizedBox(
                                width: itemSide * 1.33,
                                height: itemSide,
                                child: Stack(
                                  children: [
                                    Positioned.fill(child: MerchantArt.tag()),
                                    Positioned(
                                      left: itemSide * 0.36,
                                      right: itemSide * 0.12,
                                      top: itemSide * 0.16,
                                      bottom: itemSide * 0.2,
                                      child: FittedBox(
                                        child: Text(
                                          '${ex.target}',
                                          style: TextStyle(
                                            fontFamily: 'Andika',
                                            fontWeight: FontWeight.w700,
                                            color: ink,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    // Les pièces données, posées sur le comptoir.
                    Positioned(
                      left: w * counter.left,
                      top: h * counter.top,
                      width: cw,
                      height: ch,
                      child: Center(
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 2,
                          runSpacing: 2,
                          children: [
                            for (var i = 0; i < _placed.length; i++)
                              _item(
                                key: ValueKey('counter_$i'),
                                side: coinSide,
                                data: _Move.remove(i, _placed[i]),
                                onTap: () => _remove(i),
                                child: _coin(_placed[i], coinSide),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Petit tremblement doux (réessayer), relancé à chaque changement de [tick].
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
