/// Carte interactive du royaume : on la fait glisser, on touche un lieu,
/// Kenza et Luna y marchent le long du chemin, puis le lieu s'ouvre.
///
/// Calques (de l'arrière vers l'avant) : ciel (parallaxe lente), terrain
/// (3 tuiles ou repli dessiné), lieux et personnages triés par profondeur,
/// papillons, nuages (parallaxe rapide). Chaque calque illustré passe par
/// [GraphicImage] : une image livrée remplace son dessin de repli.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../app/app_controller.dart';
import '../../../ui/art/castle.dart';
import '../../../ui/art/luna.dart';
import '../../../ui/art/princess.dart';
import '../../../ui/art/props.dart';
import '../../../ui/design/fairy.dart';
import '../../../ui/graphics/asset_registry.dart';
import '../../../ui/graphics/graphic_image.dart';
import '../../../ui/graphics/rig/character_view.dart';
import '../../../ui/graphics/rig/rig_animator.dart';
import '../../../ui/graphics/zakaria/zakaria_tower.dart';
import 'map_art.dart';
import 'map_data.dart';

/// Où Kenza et Luna se trouvent (gardé pendant le lancement de l'app).
double? _lastAvatarS;

class KingdomMap extends StatefulWidget {
  const KingdomMap({
    super.key,
    required this.app,
    required this.onArrive,
    this.onTap,
    this.suggested,
    this.disabled = const {},
    this.topInset = 0,
    this.bottomInset = 0,
  });

  final AppController app;

  /// Appelé dès le toucher (Luna nomme le lieu).
  final void Function(MapPlace place)? onTap;

  /// Appelé quand Kenza et Luna sont arrivées.
  final void Function(MapPlace place) onArrive;

  /// Lieu proposé par Luna (épingle dorée).
  final String? suggested;

  /// Lieux sans activité disponible (grisés).
  final Set<String> disabled;

  /// Espace occupé par l'interface en haut et en bas (le cadrage en tient compte).
  final double topInset, bottomInset;

  /// Replace Kenza et Luna au château (nouveau lancement, tests).
  static void resetAvatar() => _lastAvatarS = null;

  @override
  State<KingdomMap> createState() => KingdomMapState();
}

class KingdomMapState extends State<KingdomMap> with TickerProviderStateMixin {
  final ScrollController _scroll = ScrollController();
  late final AnimationController _ambient = AnimationController(vsync: this, duration: const Duration(seconds: 40));
  late final AnimationController _walk = AnimationController(vsync: this);
  double _s = _lastAvatarS ?? mapPath.nearest(mapPlaces.first.stand);
  double _from = 0, _to = 0;
  bool _facingLeft = false;
  MapPlace? _target;
  double _mapH = 400, _viewW = 400;
  bool _positioned = false;

  bool get _reduce => widget.app.parent.reduceMotion;

  @override
  void initState() {
    super.initState();
    if (!_reduce) _ambient.repeat();
    _walk.addListener(_onWalk);
    _walk.addStatusListener((st) {
      if (st == AnimationStatus.completed) _arrived();
    });
  }

  @override
  void didUpdateWidget(covariant KingdomMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_reduce) {
      _ambient.stop();
    } else if (!_ambient.isAnimating) {
      _ambient.repeat();
    }
  }

  @override
  void dispose() {
    _lastAvatarS = _s;
    _scroll.dispose();
    _ambient.dispose();
    _walk.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- marche

  /// Va au lieu [p] (appelé par un toucher ou par l'écran d'accueil).
  void goTo(MapPlace p) {
    widget.onTap?.call(p);
    final target = mapPath.nearest(p.stand);
    _target = p;
    final dist = (target - _s).abs();
    if (_reduce || dist < 0.02) {
      setState(() => _s = target);
      _center(animate: !_reduce);
      _arrived();
      return;
    }
    _from = _s;
    _to = target;
    setState(() => _facingLeft = target < _s);
    _walk.duration = Duration(milliseconds: (dist / 1.6 * 1000).clamp(500, 2200).round());
    _walk.forward(from: 0);
  }

  void _onWalk() {
    final t = Curves.easeInOutSine.transform(_walk.value);
    setState(() => _s = _from + (_to - _from) * t);
    _center(animate: false);
  }

  void _arrived() {
    final p = _target;
    _target = null;
    if (p != null && mounted) widget.onArrive(p);
  }

  void _center({required bool animate}) {
    if (!_scroll.hasClients) return;
    final x = mapPath.at(_s).dx * _mapH - _viewW / 2;
    final max = _scroll.position.maxScrollExtent;
    final v = x.clamp(0.0, max);
    if (animate) {
      _scroll.animateTo(v, duration: Fairy.slow, curve: Curves.easeInOutCubic);
    } else {
      _scroll.jumpTo(v);
    }
  }

  // ---------------------------------------------------------------- rendu

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final viewH = c.maxHeight, viewW = c.maxWidth;
        final usable = viewH - widget.topInset - widget.bottomInset;
        final portrait = viewH > viewW * 1.15;
        final mapH = portrait ? math.min(usable * 0.98, math.max(380.0, viewW * 1.55)) : usable;
        final bandTop = widget.topInset + (usable - mapH) * (portrait ? 0.45 : 0.5);
        final mapW = mapH * kMapAspect;
        _mapH = mapH;
        _viewW = viewW;
        if (!_positioned) {
          _positioned = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _center(animate: false);
          });
        }
        return Stack(
          children: [
            // Ciel en parallaxe lente.
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _scroll,
                builder: (_, _) {
                  final off = _scroll.hasClients ? _scroll.offset : 0.0;
                  return Transform.translate(
                    offset: Offset(-off * 0.12, 0),
                    child: OverflowBox(
                      alignment: Alignment.topLeft,
                      maxWidth: viewW + mapW * 0.12 + 2,
                      minWidth: viewW + mapW * 0.12 + 2,
                      child: GraphicImage(
                        'worlds/commun/ciel_royaume',
                        fit: BoxFit.cover,
                        fallback: (_) => const CustomPaint(painter: SkyPainter(), size: Size.infinite),
                      ),
                    ),
                  );
                },
              ),
            ),
            SingleChildScrollView(
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: SizedBox(
                width: mapW,
                height: viewH,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    if (portrait) ..._bandEdges(mapW, mapH, bandTop, viewH),
                    Positioned(
                      left: 0,
                      top: bandTop,
                      width: mapW,
                      height: mapH,
                      child: portrait
                          ? ShaderMask(
                              // Portrait : la bande entre en fondu dans les
                              // collines et la prairie dessinées autour.
                              blendMode: BlendMode.dstIn,
                              shaderCallback: (r) => const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Color(0x00FFFFFF), Color(0xFFFFFFFF), Color(0xFFFFFFFF), Color(0x00FFFFFF)],
                                stops: [0, 0.05, 0.94, 1],
                              ).createShader(r),
                              child: _terrain(mapH),
                            )
                          : _terrain(mapH),
                    ),
                    Positioned(
                      left: 0,
                      top: bandTop - mapH * 0.08,
                      width: mapW,
                      height: mapH * 0.5,
                      child: IgnorePointer(child: _clouds(mapW, mapH)),
                    ),
                    Positioned(left: 0, top: bandTop, width: mapW, height: mapH, child: _actors(mapH)),
                    if (!_reduce)
                      Positioned(
                        left: 0,
                        top: bandTop,
                        width: mapW,
                        height: mapH,
                        child: IgnorePointer(
                          child: RepaintBoundary(
                            child: AnimatedBuilder(
                              animation: _ambient,
                              builder: (_, _) => CustomPaint(painter: _ButterflyPainter(_ambient.value * 40)),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  List<Widget> _bandEdges(double mapW, double mapH, double bandTop, double viewH) => [
    Positioned(
      left: 0,
      width: mapW,
      top: bandTop - mapH * 0.10,
      height: mapH * 0.12,
      child: const IgnorePointer(
        child: CustomPaint(painter: _HillsPainter(), size: Size.infinite),
      ),
    ),
    Positioned(
      left: 0,
      width: mapW,
      top: bandTop + mapH - mapH * 0.04,
      bottom: 0,
      child: IgnorePointer(
        child: CustomPaint(painter: _MeadowPainter(), size: Size.infinite),
      ),
    ),
  ];

  Widget _terrain(double mapH) {
    final tileW = mapH * 1.5;
    final overlap = mapH * kTileOverlap;
    // Les trois tuiles si elles sont toutes livrées, sinon le terrain dessiné.
    // Les tuiles 2 et 3 recouvrent la précédente de [kTileOverlap] et y
    // entrent en fondu : leurs bords ne se raccordent pas au pixel.
    if (_hasTiles) {
      Widget tile(int i) => GraphicImage(
        'worlds/carte/carte_tile_0$i',
        width: tileW,
        height: mapH,
        fit: BoxFit.cover,
        fallback: (_) => SizedBox(width: tileW),
      );
      return Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          for (var i = 1; i <= 3; i++)
            Positioned(
              left: (i - 1) * (tileW - overlap),
              top: 0,
              width: tileW,
              height: mapH,
              child: i == 1
                  ? tile(i)
                  : ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (r) => LinearGradient(
                        colors: const [Color(0x00FFFFFF), Color(0xFFFFFFFF)],
                        stops: [0, overlap / tileW],
                      ).createShader(r),
                      child: tile(i),
                    ),
            ),
          // Raccords peints du lot 20 posés sur les deux jointures (bande de
          // 288 px sur 1024, bords en fondu) : chemin et rails continus.
          for (final (id, x) in kSeamPatches)
            if (AssetRegistry.instance.has(id))
              Positioned(
                left: mapH * x,
                top: 0,
                width: mapH * kSeamPatchWidth,
                height: mapH,
                child: GraphicImage(
                  id,
                  width: mapH * kSeamPatchWidth,
                  height: mapH,
                  fit: BoxFit.fill,
                  fallback: (_) => const SizedBox.shrink(),
                ),
              ),
        ],
      );
    }
    return RepaintBoundary(
      child: CustomPaint(
        painter: TerrainPainter(theme: widget.app.theme.secondary),
        size: Size.infinite,
      ),
    );
  }

  bool get _hasTiles => [1, 2, 3].every((i) => AssetRegistry.instance.has('worlds/carte/carte_tile_0$i'));

  /// Nuages découpés du lot 02 : chacun dérive seul, en haut de la bande,
  /// derrière les bâtiments (le château peut les dépasser).
  bool get _hasCloudSprites => AssetRegistry.instance.has('worlds/carte/carte_nuage_1');

  Widget _clouds(double mapW, double mapH) {
    if (_hasCloudSprites) {
      final count = (mapW / (mapH * 0.62)).ceil();
      return AnimatedBuilder(
        animation: _ambient,
        builder: (_, _) => Stack(
          clipBehavior: Clip.none,
          children: [
            for (var j = 0; j < count; j++)
              () {
                final w = mapH * (0.24 + 0.05 * (j % 3));
                final sway = _reduce ? 0.0 : math.sin(2 * math.pi * (_ambient.value * 6 + j * 0.37)) * mapH * 0.035;
                return Positioned(
                  left: j * mapH * 0.62 + (j % 3) * mapH * 0.08 + sway,
                  top: mapH * (0.0 + 0.03 * (j % 4)),
                  width: w,
                  child: Opacity(
                    opacity: 0.9,
                    child: GraphicImage(
                      'worlds/carte/carte_nuage_${1 + (j * 2) % 5}',
                      width: w,
                      fit: BoxFit.contain,
                      fallback: (_) => const SizedBox(),
                    ),
                  ),
                );
              }(),
          ],
        ),
      );
    }
    return AnimatedBuilder(
      animation: _ambient,
      builder: (_, _) => CustomPaint(painter: _CloudsPainter(_ambient.value * mapH * 1.2), size: Size.infinite),
    );
  }

  Widget _actors(double mapH) {
    final app = widget.app;
    final story = app.rewards.story;
    final avatar = mapPath.at(_s);
    final items = <(double, Widget)>[];
    for (final p in mapPlaces) {
      final w = p.size * mapH, h = p.size * p.heightFactor * mapH;
      final left = p.ground.dx * mapH - w / 2, top = p.ground.dy * mapH - h;
      final off = widget.disabled.contains(p.id);
      items.add((
        p.ground.dy,
        Positioned(
          left: left,
          top: top,
          width: w,
          height: h,
          child: Semantics(
            button: true,
            label: p.name,
            child: GestureDetector(
              key: ValueKey('place_${p.id}'),
              behavior: HitTestBehavior.opaque,
              onTap: () => goTo(p),
              child: Opacity(
                opacity: off ? 0.55 : 1,
                child: _PlaceArt(place: p, app: app, ambient: _ambient),
              ),
            ),
          ),
        ),
      ));
      // Plaque de progression de l'aventure (fragments, clé).
      final world = p.world;
      if (world != null) {
        items.add((
          p.ground.dy + 0.001,
          Positioned(
            left: p.ground.dx * mapH - 0.09 * mapH,
            top: p.ground.dy * mapH - 0.01 * mapH,
            width: 0.18 * mapH,
            height: 0.06 * mapH,
            child: IgnorePointer(
              child: _ProgressPlaque(fragments: story.fragmentsOf(world), hasKey: story.hasKey(world)),
            ),
          ),
        ));
      }
      if (widget.suggested == p.id) {
        items.add((
          2,
          Positioned(
            left: p.ground.dx * mapH - 0.06 * mapH,
            top: top - 0.13 * mapH,
            width: 0.12 * mapH,
            height: 0.14 * mapH,
            child: IgnorePointer(
              child: _SuggestPin(ambient: _ambient, reduce: _reduce),
            ),
          ),
        ));
      }
    }
    // Kenza et Luna.
    final kh = 0.20 * mapH;
    final walking = _walk.isAnimating;
    final step = _walk.value * math.pi * 10; // une demi-période = un pas
    // Kenza illustrée marche avec ses jambes en 6 phases (lot 13), le rebond
    // est dans le clip ; le dessin vectoriel de secours se balance d'un pied
    // sur l'autre. Luna trotte à contretemps.
    final illustrated = CharacterView.available(kKenzaRig);
    final bob = walking && !illustrated ? (math.sin(step).abs() * 0.012 * mapH) : 0.0;
    final sway = walking && !illustrated ? math.sin(step) * 0.06 : 0.0;
    final trot = walking ? math.cos(step).abs() * 0.010 * mapH : 0.0;
    items.add((
      avatar.dy,
      Positioned(
        left: avatar.dx * mapH - kh * 0.62,
        top: avatar.dy * mapH - kh - bob,
        width: kh * 1.25,
        height: kh,
        child: IgnorePointer(
          child: Transform.flip(
            flipX: _facingLeft,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: kh * 0.50,
                  bottom: -kh * 0.02,
                  child: Transform.translate(
                    offset: Offset(0, -trot),
                    child: LunaWidget(
                      look: app.profile.lunaLook,
                      size: kh * 0.72,
                      mood: walking ? LunaMood.happy : LunaMood.idle,
                      reduceMotion: _reduce,
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  bottom: 0,
                  child: Transform.rotate(
                    angle: sway,
                    alignment: Alignment.bottomCenter,
                    child: PrincessAvatar(
                      look: app.profile.avatarLook,
                      size: kh,
                      animate: !_reduce,
                      mood: walking ? CharacterMood.walking : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ));
    items.sort((a, b) => a.$1.compareTo(b.$1));
    return Stack(clipBehavior: Clip.none, children: [for (final i in items) i.$2]);
  }
}

// ------------------------------------------------------------------ lieu

class _PlaceArt extends StatelessWidget {
  const _PlaceArt({required this.place, required this.app, required this.ambient});
  final MapPlace place;
  final AppController app;
  final Animation<double> ambient;

  @override
  Widget build(BuildContext context) {
    // Lieu déjà peint dans les tuiles (grotte) : une lueur douce suffit.
    if (place.drawnInTiles && AssetRegistry.instance.has('worlds/carte/carte_tile_03')) {
      return IgnorePointer(
        child: AnimatedBuilder(
          animation: ambient,
          builder: (_, _) {
            final a = 0.18 + 0.12 * math.sin(ambient.value * 40 * 1.6);
            return DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, 0.35),
                  radius: 0.5,
                  colors: [
                    const Color(0xFFFFE9A8).withValues(alpha: a),
                    const Color(0x00FFE9A8),
                  ],
                ),
              ),
            );
          },
        ),
      );
    }
    if (place.kind == PlaceKind.tower) {
      final stage = app.rewards.story.stage;
      // Lot 03B : tour en calques (étapes recalées, bulle qui s'éclaircit).
      if (towerLayersAvailable()) {
        return ZakariaTowerArt(stage: stage, reduceMotion: app.parent.reduceMotion);
      }
      return GraphicImage(
        'worlds/tour_zakaria/tour_zakaria_t${stage.index}',
        fit: BoxFit.contain,
        fallback: (_) => RepaintBoundary(
          child: AnimatedBuilder(
            animation: ambient,
            builder: (_, _) => CustomPaint(
              painter: TowerPainter(stage: stage, t: ambient.value * 40),
              size: Size.infinite,
            ),
          ),
        ),
      );
    }
    return GraphicImage(place.assetId, fit: BoxFit.contain, fallback: (_) => _fallback());
  }

  Widget _fallback() => LayoutBuilder(
    builder: (context, c) {
      final s = c.maxWidth;
      Widget mound(List<Widget> children) => Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: CustomPaint(painter: MoundPainter(place.color))),
          ...children,
        ],
      );
      Widget at(double x, double y, Widget w) => Positioned(left: s * x, top: s * y, child: w);
      return switch (place.id) {
        'chateau_kenza' => mound([
          Positioned(
            left: s * 0.02,
            right: s * 0.02,
            top: s * 0.02,
            bottom: s * 0.14,
            child: FittedBox(
              child: SizedBox(
                width: 300,
                height: 300,
                child: CastleView(
                  restoredParts: app.castleParts,
                  decorations: app.rewards.placedDecorations,
                  palette: app.theme.castle,
                  animate: false,
                ),
              ),
            ),
          ),
        ]),
        'jardin_lettres' => mound([
          at(0.02, 0.30, Prop(kind: PropKind.tree, size: s * 0.42, color: const Color(0xFFF7A8C8))),
          at(0.50, 0.32, Prop(kind: PropKind.tree, size: s * 0.38, color: const Color(0xFF8FD6A0))),
          at(0.10, 0.62, Prop(kind: PropKind.flower, size: s * 0.24)),
          at(0.36, 0.58, Prop(kind: PropKind.flower, size: s * 0.30, color: const Color(0xFFFFC94A))),
          at(0.64, 0.62, Prop(kind: PropKind.flower, size: s * 0.24, color: const Color(0xFFB49AEB))),
        ]),
        'foret_sons' => mound([
          at(0.00, 0.12, Prop(kind: PropKind.tree, size: s * 0.50, color: const Color(0xFF6FD3C2))),
          at(0.44, 0.04, Prop(kind: PropKind.tree, size: s * 0.56, color: const Color(0xFFB9A2EE))),
          at(0.30, 0.30, Prop(kind: PropKind.bell, size: s * 0.20)),
          at(0.12, 0.62, Prop(kind: PropKind.mushroom, size: s * 0.22)),
          at(0.66, 0.64, Prop(kind: PropKind.mushroom, size: s * 0.18, color: const Color(0xFFB49AEB))),
        ]),
        'gare_syllabes' => mound([
          at(0.02, 0.36, Prop(kind: PropKind.locomotive, size: s * 0.52)),
          at(0.50, 0.44, Prop(kind: PropKind.wagon, size: s * 0.42)),
        ]),
        'academie_ecriture' => mound([
          at(0.18, 0.06, Prop(kind: PropKind.book, size: s * 0.58, color: const Color(0xFF9B7BE0))),
          at(0.58, 0.16, Prop(kind: PropKind.feather, size: s * 0.34)),
          at(0.04, 0.46, Prop(kind: PropKind.wand, size: s * 0.34)),
        ]),
        'bibliotheque' => mound([
          at(0.06, 0.40, Prop(kind: PropKind.book, size: s * 0.40, color: const Color(0xFF63D9C6))),
          at(0.40, 0.30, Prop(kind: PropKind.book, size: s * 0.46, color: const Color(0xFFF49AC2))),
          at(0.24, 0.06, Prop(kind: PropKind.book, size: s * 0.40, color: const Color(0xFFFFB74D))),
          at(0.66, 0.10, Prop(kind: PropKind.feather, size: s * 0.24)),
        ]),
        'village_maths' => mound([
          at(0.04, 0.30, Prop(kind: PropKind.basket, size: s * 0.44)),
          at(0.44, 0.38, Prop(kind: PropKind.apple, size: s * 0.28)),
          at(0.64, 0.30, Prop(kind: PropKind.coin5, size: s * 0.26)),
          at(0.56, 0.58, Prop(kind: PropKind.apple, size: s * 0.22, color: const Color(0xFFA6DB92))),
        ]),
        'palais_recompenses' => mound([
          at(0.20, 0.06, Prop(kind: PropKind.crown, size: s * 0.60)),
          at(0.04, 0.50, Prop(kind: PropKind.gift, size: s * 0.28)),
          at(0.66, 0.50, Prop(kind: PropKind.star, size: s * 0.26)),
        ]),
        'grotte_enigmes' => const CustomPaint(painter: CavePainter(), size: Size.infinite),
        'ile_tresors' => Stack(
          children: [
            const Positioned.fill(child: CustomPaint(painter: IslandPainter())),
            at(0.34, 0.52, Prop(kind: PropKind.chestOpen, size: s * 0.32)),
          ],
        ),
        _ => mound([at(0.25, 0.2, Prop(kind: place.icon, size: s * 0.5))]),
      };
    },
  );
}

/// Trois pierres de fragments et la clé du monde, sous le lieu.
class _ProgressPlaque extends StatelessWidget {
  const _ProgressPlaque({required this.fragments, required this.hasKey});
  final int fragments;
  final bool hasKey;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final h = c.maxHeight;
      return Center(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: h * 0.25, vertical: h * 0.12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(h),
            border: Border.all(color: hasKey ? Fairy.or : Fairy.lavande.withValues(alpha: 0.7), width: 2),
            boxShadow: Fairy.softShadow(depth: 2, a: 0.14),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 3; i++)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: h * 0.05),
                  child: _Gem(size: h * 0.48, on: i < fragments),
                ),
              if (hasKey) ...[SizedBox(width: h * 0.08), Prop(kind: PropKind.key, size: h * 0.62)],
            ],
          ),
        ),
      );
    },
  );
}

class _Gem extends StatelessWidget {
  const _Gem({required this.size, required this.on});
  final double size;
  final bool on;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: math.pi / 4,
    child: Container(
      width: size * 0.72,
      height: size * 0.72,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.14),
        gradient: on
            ? const LinearGradient(
                colors: [Color(0xFFE9DEFF), Fairy.lavande, Color(0xFF8E7CF0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: on ? null : const Color(0xFFE6E0EE),
        border: Border.all(color: Colors.white, width: 1.2),
      ),
    ),
  );
}

/// Épingle dorée qui sautille au-dessus du lieu proposé par Luna.
class _SuggestPin extends StatelessWidget {
  const _SuggestPin({required this.ambient, required this.reduce});
  final Animation<double> ambient;
  final bool reduce;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: ambient,
    builder: (_, child) {
      final t = ambient.value * 40;
      final dy = reduce ? 0.0 : -math.sin(t * 3).abs() * 10;
      return Transform.translate(offset: Offset(0, dy), child: child);
    },
    child: LayoutBuilder(
      builder: (_, c) => Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: c.maxWidth * 0.9,
            height: c.maxWidth * 0.9,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Fairy.or.withValues(alpha: 0.7), blurRadius: 18)],
            ),
          ),
          Prop(kind: PropKind.star, size: c.maxWidth * 0.95),
        ],
      ),
    ),
  );
}

// ------------------------------------------------------------------ décor animé

class _ButterflyPainter extends CustomPainter {
  _ButterflyPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size s) {
    final h = s.height;
    const cols = [Color(0xFFF49AC2), Color(0xFFB49AEB), Color(0xFFFFC94A), Color(0xFF63D9C6)];
    for (var i = 0; i < 9; i++) {
      final cx = (0.3 + i * 0.47) % kMapAspect;
      final c = Offset(
        (cx + 0.08 * math.sin(t * 0.35 + i)) * h,
        (0.25 + 0.5 * ((i * 0.37) % 1) + 0.05 * math.cos(t * 0.5 + i * 2)) * h,
      );
      final flap = 0.35 + 0.65 * math.sin(t * 9 + i).abs();
      final w = 0.018 * h;
      final col = cols[i % cols.length];
      for (final side in [-1.0, 1.0]) {
        canvas.drawOval(
          Rect.fromCenter(center: c + Offset(side * w * 0.55 * flap, -w * 0.15), width: w * flap, height: w * 1.1),
          Paint()..color = col,
        );
        canvas.drawOval(
          Rect.fromCenter(center: c + Offset(side * w * 0.40 * flap, w * 0.45), width: w * 0.7 * flap, height: w * 0.7),
          Paint()..color = Fairy.light(col, 0.08),
        );
      }
      canvas.drawLine(
        c + Offset(0, -w * 0.5),
        c + Offset(0, w * 0.6),
        Paint()
          ..color = Fairy.nuit.withValues(alpha: 0.6)
          ..strokeWidth = w * 0.16
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_ButterflyPainter o) => o.t != t;
}

class _CloudsPainter extends CustomPainter {
  _CloudsPainter(this.drift);
  final double drift;

  @override
  void paint(Canvas canvas, Size s) {
    final h = s.height * 2;
    final period = s.width + 0.6 * h;
    for (var i = 0; i < 8; i++) {
      final x = ((i * 0.58 * h + drift) % period) - 0.3 * h;
      final y = (0.05 + 0.12 * ((i * 0.61) % 1)) * h;
      drawCloud(canvas, Offset(x, y), (0.20 + 0.08 * ((i * 0.37) % 1)) * h, alpha: 0.88);
    }
  }

  @override
  bool shouldRepaint(_CloudsPainter o) => o.drift != drift;
}

class _HillsPainter extends CustomPainter {
  const _HillsPainter();

  @override
  void paint(Canvas canvas, Size s) {
    final p = Path()..moveTo(0, s.height);
    final n = (s.width / (s.height * 3)).ceil() + 1;
    for (var i = 0; i <= n; i++) {
      final x = i * s.height * 3;
      p.quadraticBezierTo(x + s.height * 1.5, -s.height * 0.3, x + s.height * 3, s.height * 0.75);
    }
    p
      ..lineTo(s.width, s.height)
      ..close();
    canvas.drawPath(
      p,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [const Color(0xFFC6E7B6), Color.lerp(const Color(0xFFC6E7B6), const Color(0xFF9BD88A), 0.6)!],
        ).createShader(Offset.zero & s),
    );
  }

  @override
  bool shouldRepaint(_HillsPainter o) => false;
}

class _MeadowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [const Color(0xFF8ED07E), const Color(0xFF7CC46E)],
        ).createShader(Offset.zero & s),
    );
    // Haie arrondie qui masque le bord du décor.
    final r = math.max(18.0, s.height * 0.06);
    for (var x = -r; x < s.width + r; x += r * 1.4) {
      final c = Offset(x, r * 0.35);
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.3, -0.5),
            colors: [const Color(0xFFA7DE95), const Color(0xFF79C26B)],
          ).createShader(Rect.fromCircle(center: c, radius: r)),
      );
    }
    final rnd = math.Random(9);
    for (var i = 0; i < s.width / 14; i++) {
      final c = Offset(rnd.nextDouble() * s.width, r * 1.6 + rnd.nextDouble() * (s.height - r * 1.6));
      final col = [Colors.white, Fairy.rose, Fairy.or, Fairy.lavande][rnd.nextInt(4)];
      canvas.drawCircle(c, 3.2, Paint()..color = col);
    }
  }

  @override
  bool shouldRepaint(_MeadowPainter o) => false;
}
