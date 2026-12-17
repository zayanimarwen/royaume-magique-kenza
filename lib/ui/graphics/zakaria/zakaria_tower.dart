/// Tour de Zakaria sur la carte, à chaque étape du réveil (lot 03B).
///
/// Toutes les images partagent la toile de T0 (900 × 1348) : T1–T4 ont été
/// recalées dessus (écart < 1 px). La bulle peinte dans les images a été
/// retirée ; c'est la bulle en calques ([CrystalBubble]) qui s'éclaircit,
/// d'une étape à l'autre, toujours dans le même sens. Entre deux étapes,
/// seuls des détails locaux changent (fenêtres, fanions, brume), sous une
/// pluie d'étincelles.
library;

import 'package:flutter/widgets.dart';

import '../../../core/story/story.dart';
import '../asset_registry.dart';
import '../graphic_image.dart';
import 'crystal_bubble.dart';

/// Toile commune des étapes de la tour.
const Size kTowerCanvas = Size(900, 1348);

/// Bulle dans la toile de la tour : centre et rayon (mesurés sur T0).
const Offset kTowerBubbleCenter = Offset(447, 286);
const double kTowerBubbleRadius = 200;

/// Rayon du cercle de la bulle dans ses propres images (937 / 1024 / 2).
const double kBubbleCircleRatio = 0.4575;

/// Brume légère qui se retire après T0 (T0 a sa brume peinte).
double towerMistFor(TowerStage s) => switch (s) {
  TowerStage.t0 => 0,
  TowerStage.t1 => 0.45,
  TowerStage.t2 => 0.25,
  TowerStage.t3 => 0.1,
  TowerStage.awake => 0,
};

/// Toutes les images de la tour en calques sont-elles livrées ?
bool towerLayersAvailable({AssetRegistry? registry}) {
  final r = registry ?? AssetRegistry.instance;
  return [
    'worlds/tour_zakaria/tour_zakaria_etape_0',
    'worlds/tour_zakaria/tour_zakaria_etape_1',
    'worlds/tour_zakaria/tour_zakaria_etape_4',
    'worlds/tour_zakaria/bulle_arriere',
    'worlds/tour_zakaria/bulle_avant',
  ].every(r.has);
}

class ZakariaTowerArt extends StatelessWidget {
  const ZakariaTowerArt({super.key, required this.stage, this.reduceMotion = false});
  final TowerStage stage;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.contain,
    child: SizedBox(
      width: kTowerCanvas.width,
      height: kTowerCanvas.height,
      child: AnimatedSwitcher(
        duration: Duration(milliseconds: reduceMotion ? 0 : 700),
        switchInCurve: Curves.easeInOut,
        layoutBuilder: (cur, prev) => Stack(fit: StackFit.expand, children: [...prev, ?cur]),
        child: _TowerStack(key: ValueKey(stage), stage: stage, reduceMotion: reduceMotion),
      ),
    ),
  );
}

class _TowerStack extends StatelessWidget {
  const _TowerStack({super.key, required this.stage, required this.reduceMotion});
  final TowerStage stage;
  final bool reduceMotion;

  Widget _img(String id, Rect r, {double opacity = 1}) => Positioned.fromRect(
    rect: r,
    child: Opacity(
      opacity: opacity,
      child: GraphicImage(
        'worlds/tour_zakaria/$id',
        width: r.width,
        height: r.height,
        fit: BoxFit.fill,
        fallback: (_) => const SizedBox.shrink(),
      ),
    ),
  );

  Rect _rectOf(String id) {
    final a = AssetRegistry.instance.find('worlds/tour_zakaria/$id');
    final c = a?.canvasRect;
    return c ?? Offset.zero & kTowerCanvas;
  }

  @override
  Widget build(BuildContext context) {
    final full = Offset.zero & kTowerCanvas;
    final awake = stage == TowerStage.awake;
    final side = kTowerBubbleRadius / kBubbleCircleRatio;
    final bubbleRect = Rect.fromCenter(center: kTowerBubbleCenter, width: side, height: side);
    final body = switch (stage) {
      TowerStage.t0 => 'tour_zakaria_etape_0',
      TowerStage.awake => 'tour_zakaria_etape_4',
      _ => 'tour_zakaria_etape_1',
    };
    // La bulle est découpée en deux : l'arrière derrière la tour, le
    // prince, le voile et l'avant devant la balustrade.
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (!awake) _img('bulle_arriere', bubbleRect),
        _img(body, full),
        if (stage.index >= TowerStage.t2.index && !awake)
          _img('tour_zakaria_fenetres', _rectOf('tour_zakaria_fenetres')),
        if (stage.index >= TowerStage.t3.index && !awake) _img('tour_zakaria_fanions', _rectOf('tour_zakaria_fanions')),
        if (towerMistFor(stage) > 0)
          _img(
            'tour_zakaria_brume',
            Rect.fromCenter(center: const Offset(450, 900), width: 820, height: 820),
            opacity: towerMistFor(stage),
          ),
        if (!awake)
          Positioned.fromRect(
            rect: bubbleRect,
            child: CrystalBubble(
              size: side,
              stage: stage,
              cushion: false,
              reduceMotion: reduceMotion,
              backLayer: false,
              // Le prince flotte au-dessus de la balustrade (pieds à y = 345).
              princeWidth: 0.55,
              princeBottom: 0.365,
            ),
          ),
      ],
    );
  }
}
