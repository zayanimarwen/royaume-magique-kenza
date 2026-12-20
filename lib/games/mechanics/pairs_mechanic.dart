/// Mécanique « memory » : retourner deux cartes et retrouver les paires
/// (mot / image, ou deux mots qui chantent le même son).
///
/// Bienveillance : au memory, se tromper de carte fait partie du jeu (on
/// explore pour mémoriser). Une paire ratée n'est donc PAS une erreur : on ne
/// signale doucement `bridge.mistake()` qu'à chaque 3e paire ratée, et la note
/// finale tolère autant de paires ratées qu'il y a de paires
/// (`errors = max(0, ratées - paires)`).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/themes.dart';
import '../../core/pedagogy/exercise.dart';
import '../../ui/art/props.dart';
import '../../ui/graphics/graphic_image.dart';
import '../../ui/widgets/face_view.dart';
import '../bridge.dart';
import 'game_sprites.dart';
import 'order_mechanic.dart' show stableSeed;
import 'stimulus.dart';
import '../../ui/design/nav_icon.dart';

class _Card {
  final int pair;
  final Face face;
  const _Card(this.pair, this.face);
}

class PairsMechanic extends StatefulWidget {
  final GameBridge bridge;
  const PairsMechanic({super.key, required this.bridge});
  @override
  State<PairsMechanic> createState() => _PairsMechanicState();
}

class _PairsMechanicState extends State<PairsMechanic> {
  late final List<_Card> _cards;
  final Set<int> _matched = {};
  final List<int> _flipped = [];
  final Set<int> _sparkle = {};
  int _mismatches = 0;
  bool _busy = false;
  bool _peek = false;
  bool _peeked = false;
  bool _done = false;
  int _lastHint = 0;
  Timer? _flipBack;
  Timer? _peekTimer;

  GameBridge get b => widget.bridge;
  PairsExercise get ex => b.exercise as PairsExercise;
  KingdomTheme get t => b.theme;

  @override
  void initState() {
    super.initState();
    final pairs = ex.pairs.take(6).toList(); // 12 cartes au plus
    _cards = [
      for (var i = 0; i < pairs.length; i++) ...[_Card(i, pairs[i].$1), _Card(i, pairs[i].$2)],
    ];
    _cards.shuffle(math.Random(stableSeed('${ex.prompt}|${_cards.map((c) => c.face.key).join(',')}')));
    _lastHint = b.hintLevel.value;
    b.hintLevel.addListener(_onHint);
  }

  @override
  void dispose() {
    b.hintLevel.removeListener(_onHint);
    _flipBack?.cancel();
    _peekTimer?.cancel();
    super.dispose();
  }

  int get _pairCount => _cards.length ~/ 2;

  void _onHint() {
    final h = b.hintLevel.value;
    if (h > _lastHint && h > 0 && !_done) {
      _peekTimer?.cancel();
      setState(() {
        _peek = true;
        _peeked = true;
      });
      b.sfx('magic_wand');
      _peekTimer = Timer(const Duration(milliseconds: 1500), () {
        if (mounted) setState(() => _peek = false);
      });
    }
    _lastHint = h;
  }

  void _speakFace(Face f) {
    if (f.speak != null && ex.mode != ReadingMode.autonomous) b.speak(f.speak!);
  }

  void _tap(int i) {
    if (_done) return;
    if (_matched.contains(i)) {
      _speakFace(_cards[i].face); // réécouter une carte gagnée
      return;
    }
    if (_busy || _peek || _flipped.contains(i)) return;
    b.sfx('card_flip');
    setState(() => _flipped.add(i));
    _speakFace(_cards[i].face);
    if (_flipped.length < 2) return;
    final a = _flipped[0], c = _flipped[1];
    if (_cards[a].pair == _cards[c].pair) {
      setState(() {
        _matched.addAll([a, c]);
        _sparkle.addAll([a, c]);
        _flipped.clear();
      });
      b.sfx('star');
      if (_matched.length == _cards.length) {
        _done = true;
        b.finish(errors: math.max(0, _mismatches - _pairCount), assisted: _peeked);
      }
      return;
    }
    _mismatches++;
    if (_mismatches % 3 == 0) b.mistake();
    _busy = true;
    _flipBack = Timer(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      setState(() {
        _flipped.clear();
        _busy = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        StimulusArea(bridge: b, maxHeight: 120),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              final c = _cards.length;
              const gap = 12.0;
              var bestCols = 1;
              var bestSide = 0.0;
              for (var cols = 1; cols <= c; cols++) {
                final rows = (c / cols).ceil();
                final side = math.min((box.maxWidth - 24) / cols - gap, ((box.maxHeight - 16) / rows - gap) / _ratio);
                if (side > bestSide) {
                  bestSide = side;
                  bestCols = cols;
                }
              }
              final side = bestSide.clamp(56.0, 220.0);
              final rows = (c / bestCols).ceil();
              return Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var r = 0; r < rows; r++)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var k = r * bestCols; k < math.min(c, (r + 1) * bestCols); k++)
                              Padding(padding: const EdgeInsets.all(gap / 2), child: _card(k, side)),
                          ],
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _card(int i, double w) {
    final h = w * _ratio;
    final up = _matched.contains(i) || _flipped.contains(i) || _peek;
    final reduce = b.reduceMotion;
    return Semantics(
      key: ValueKey('pairs-card-$i'),
      button: true,
      label: up ? 'carte retournée' : 'carte cachée',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _tap(i),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: up ? 1 : 0),
          duration: Duration(milliseconds: reduce ? 1 : 380),
          curve: Curves.easeInOut,
          builder: (context, v, _) {
            final showFront = v >= 0.5;
            final angle = v * math.pi;
            final face = showFront
                ? Transform(alignment: Alignment.center, transform: Matrix4.rotationY(math.pi), child: _front(i, w, h))
                : _back(w, h);
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..rotateY(reduce ? (showFront ? math.pi : 0) : angle),
              child: face,
            );
          },
        ),
      ),
    );
  }

  static const _dos = 'games/memory_mots/memory_mots_carte_dos';
  static const _faceArt = 'games/memory_mots/memory_mots_carte_face';
  static const _dosSon = 'games/memory_sonore/memory_sonore_carte_dos_son';
  static const _faceSon = 'games/memory_sonore/memory_sonore_carte_face_son';
  static const _ondes = 'games/memory_sonore/memory_sonore_ondes_son';
  bool get _artMots => b.activity.id == 'memory_mots' && gameArt(_dos) && gameArt(_faceArt);

  /// Memory sonore : cartes recadrées au bord (dos 330 × 453, face 356 × 482),
  /// dessinées toutes deux sur le même rectangle pour un retournement sans saut.
  bool get _artSon => b.activity.id == 'memory_sonore' && gameArt(_dosSon) && gameArt(_faceSon);
  bool get _art => _artMots || _artSon;

  /// Hauteur / largeur d'une carte.
  double get _ratio => _artSon ? 1.36 : 1.15;

  /// Carte illustrée. Memory des mots : toile 384 × 512, carte de 307 × 381 à
  /// partir de 37, 58 ; l'image est agrandie pour que la carte remplisse
  /// [w] × [h]. Memory sonore : image déjà recadrée, posée telle quelle.
  Widget _artCard(String id, double w, double h, {Widget? child, bool glow = false}) {
    final sx = w / 307, sy = h / 381;
    final img = GraphicImage(
      id,
      width: _artSon ? w : 384 * sx,
      height: _artSon ? h : 512 * sy,
      fit: BoxFit.fill,
      fallback: (_) => const SizedBox(),
    );
    return SizedBox(
      width: w,
      height: h,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          if (glow)
            Container(
              width: w,
              height: h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(w * 0.12),
                boxShadow: [BoxShadow(color: t.accent.withValues(alpha: 0.7), blurRadius: 18, spreadRadius: 3)],
              ),
            ),
          if (_artSon) Positioned.fill(child: img) else Positioned(left: -37 * sx, top: -58 * sy, child: img),
          ?child,
        ],
      ),
    );
  }

  Widget _back(double w, double h) => _art
      ? _artCard(_artSon ? _dosSon : _dos, w, h)
      : Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [t.primary, t.secondary],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white, width: 4),
            boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 10, offset: Offset(0, 5))],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: w * 0.66,
                height: w * 0.66,
                decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.22)),
              ),
              Prop(kind: PropKind.crown, size: w * 0.42),
              Positioned(
                top: 8,
                left: 8,
                child: Prop(kind: PropKind.star, size: w * 0.16),
              ),
              Positioned(
                bottom: 8,
                right: 8,
                child: Prop(kind: PropKind.star, size: w * 0.16),
              ),
            ],
          ),
        );

  Widget _front(int i, double w, double h) {
    final card = _cards[i];
    final matched = _matched.contains(i);
    final f = card.face;
    final soundOnly = f.text == null && f.picture == null && f.count == null && f.prop == null && f.shape == null;
    if (_art) {
      return AnimatedScale(
        scale: matched && !b.reduceMotion ? 1.04 : 1,
        duration: const Duration(milliseconds: 300),
        child: _artCard(
          _artSon ? _faceSon : _faceArt,
          w,
          h,
          glow: matched,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (soundOnly)
                NavIcon(Icons.volume_up_rounded, size: w * 0.5, color: t.primary)
              else
                FaceView(f, size: w * 0.72, textColor: t.ink),
              if (f.speak != null && !soundOnly && ex.mode != ReadingMode.autonomous && !_artSon)
                Positioned(
                  right: w * 0.1,
                  bottom: h * 0.08,
                  child: NavIcon(Icons.volume_up_rounded, size: w * 0.15, color: t.primary),
                ),
              if (_artSon && _flipped.isNotEmpty && _flipped.last == i)
                Positioned(
                  right: -w * 0.16,
                  top: h * 0.04,
                  child: IgnorePointer(
                    child: _Waves(size: w * 0.34, animate: !b.reduceMotion),
                  ),
                ),
              if (_sparkle.contains(i))
                Positioned(
                  top: -h * 0.06,
                  right: -w * 0.06,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: b.reduceMotion ? 1 : 0.2, end: 1),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.elasticOut,
                    builder: (_, s, child) => Transform.scale(scale: s, child: child),
                    child: Prop(kind: PropKind.star, size: w * 0.24),
                  ),
                ),
            ],
          ),
        ),
      );
    }
    return AnimatedScale(
      scale: matched && !b.reduceMotion ? 1.04 : 1,
      duration: const Duration(milliseconds: 300),
      child: Container(
        width: w,
        height: h,
        decoration: BoxDecoration(
          color: matched ? const Color(0xFFFFF3C4) : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: matched ? t.accent : t.secondary, width: matched ? 6 : 4),
          boxShadow: [
            const BoxShadow(color: Color(0x26000000), blurRadius: 10, offset: Offset(0, 5)),
            if (matched) BoxShadow(color: t.accent.withValues(alpha: 0.6), blurRadius: 16, spreadRadius: 2),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (soundOnly)
              NavIcon(Icons.volume_up_rounded, size: w * 0.5, color: t.primary)
            else
              FaceView(f, size: w * 0.8, textColor: t.ink),
            if (f.speak != null && !soundOnly && ex.mode != ReadingMode.autonomous)
              Positioned(
                right: 6,
                bottom: 6,
                child: NavIcon(Icons.volume_up_rounded, size: w * 0.16, color: t.primary),
              ),
            if (_sparkle.contains(i))
              Positioned(
                top: 4,
                right: 4,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: b.reduceMotion ? 1 : 0.2, end: 1),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.elasticOut,
                  builder: (_, s, child) => Transform.scale(scale: s, child: child),
                  child: Prop(kind: PropKind.star, size: w * 0.22),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Ondes sonores illustrées qui battent doucement près de la carte qui parle.
class _Waves extends StatelessWidget {
  final double size;
  final bool animate;
  const _Waves({required this.size, required this.animate});
  @override
  Widget build(BuildContext context) {
    final img = GraphicImage(
      _PairsMechanicState._ondes,
      width: size,
      height: size,
      fit: BoxFit.contain,
      fallback: (_) => const SizedBox(),
    );
    if (!animate) return img;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 3),
      duration: const Duration(milliseconds: 1800),
      builder: (_, v, c) => Opacity(opacity: 0.55 + 0.45 * math.sin((v % 1) * math.pi), child: c),
      child: img,
    );
  }
}
