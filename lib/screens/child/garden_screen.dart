/// Le jardin : on choisit un élément (prix en étoiles), puis on touche le
/// jardin pour le planter. Rien ne se retire, rien ne fane.
///
/// Version illustrée (lot 12) : le jardin du château, une grande pelouse ;
/// chaque élément est posé par sa base à l'endroit touché, les plus proches
/// sont plus grands et passent devant. Une motte de terre apparaît avant la
/// pousse, les papillons battent des ailes. Sans les illustrations, les
/// éléments dessinés d'origine restent utilisés.
library;

import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_controller.dart';
import '../../app/providers.dart';
import '../../core/rewards/rewards.dart';
import '../../ui/art/luna.dart';
import '../../ui/art/props.dart';
import '../../ui/art/scenery.dart';
import '../../ui/graphics/asset_registry.dart';
import '../../ui/graphics/graphic_image.dart';
import 'widgets/child_kit.dart';

PropKind _prop(String v) => PropKind.values.asNameMap()[v] ?? PropKind.flower;

const String kGardenBackground = 'jardin/jardin_kenza_fond';
const String _motte = 'jardin/jardin_motte';
const String _butterflyClosed = 'jardin/jardin_papillon_ailes_fermees';

/// Illustration de chaque élément et sa hauteur, relative à la hauteur de la
/// pelouse (un arbre fait environ une fois et demie la taille de Kenza).
const Map<String, (String, double)> gardenArt = {
  'flower': ('jardin/jardin_fleur', 0.36),
  'tree': ('jardin/jardin_arbre', 0.86),
  'mushroom': ('jardin/jardin_champignon', 0.32),
  'butterfly': ('jardin/jardin_papillon', 0.4),
  'lantern': ('jardin/jardin_lanterne', 0.54),
  'shell': ('jardin/jardin_coquillage', 0.24),
  'heart': ('jardin/jardin_coeur', 0.56),
  'bell': ('jardin/jardin_clochette', 0.4),
  'rose_bush': ('jardin/jardin_rosier', 0.42),
  'sunflower': ('jardin/jardin_tournesol', 0.56),
  'garden_fountain': ('jardin/jardin_fontaine', 0.52),
  'bench': ('jardin/jardin_banc', 0.36),
  'birdhouse': ('jardin/jardin_nichoir', 0.62),
  'flower_arch': ('jardin/jardin_arche_fleurs', 0.8),
  'pond': ('jardin/jardin_mare', 0.3),
  'pumpkin': ('jardin/jardin_citrouille', 0.28),
};

/// Haut de la pelouse dans l'image du jardin (fraction de sa hauteur) : en
/// dessous, une base posée est toujours sur l'herbe.
const double _lawnTop = 0.43;

class GardenScreen extends ConsumerStatefulWidget {
  const GardenScreen({super.key});
  @override
  ConsumerState<GardenScreen> createState() => _GardenScreenState();
}

class _GardenScreenState extends ConsumerState<GardenScreen> with TickerProviderStateMixin {
  ShopItem? _selected;
  static const _hint = 'Choisis ce que tu veux planter, puis touche le jardin.';

  final _areaKey = GlobalKey();
  double _areaTop = 0;

  /// Dernier élément planté : motte puis pousse.
  int? _growing;
  late final AnimationController _grow = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  /// Battement d'ailes des papillons.
  late final AnimationController _flap = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400));

  @override
  void initState() {
    super.initState();
    final app = ref.read(appProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) lunaSay(app, _hint);
    });
  }

  @override
  void dispose() {
    _grow.dispose();
    _flap.dispose();
    super.dispose();
  }

  void _choose(AppController app, ShopItem item) {
    if (app.rewards.stars < item.cost) {
      lunaSay(app, '${item.label} : encore ${item.cost - app.rewards.stars} étoiles à gagner en jouant.');
      return;
    }
    setState(() => _selected = item);
    lunaSay(app, '${item.label}. Touche le jardin pour planter.');
  }

  /// [region] : partie du jardin où une base peut être posée.
  void _plant(AppController app, Offset local, Rect region) {
    final item = _selected;
    if (item == null) {
      lunaSay(app, _hint);
      return;
    }
    if (app.rewards.stars < item.cost) {
      setState(() => _selected = null);
      return;
    }
    final x = ((local.dx - region.left) / region.width).clamp(0.04, 0.96);
    final y = ((local.dy - region.top) / region.height).clamp(0.0, 1.0);
    app.plantGarden(GardenItem(item.value, x, y), item);
    safeAudio(() => app.audio.sfx('pop'));
    if (!app.parent.reduceMotion) {
      _growing = app.rewards.garden.length - 1;
      _grow.forward(from: 0);
    }
    if (app.rewards.stars < item.cost) setState(() => _selected = null);
  }

  /// Le haut de la zone de plantation, mesuré à l'écran, place la pelouse.
  void _measure() {
    final box = _areaKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    if ((top - _areaTop).abs() > 0.5) setState(() => _areaTop = top);
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    final t = app.theme;
    final items = shopItems.where((i) => i.category == ItemCategory.jardin).toList();
    final illustrated = AssetRegistry.instance.has(kGardenBackground);
    final reduce = app.parent.reduceMotion;
    final hasButterfly = illustrated && app.rewards.garden.any((g) => g.prop == 'butterfly');
    if (hasButterfly && !reduce) {
      if (!_flap.isAnimating) _flap.repeat();
    } else if (_flap.isAnimating) {
      _flap.stop();
    }
    final screen = MediaQuery.sizeOf(context);
    final compact = screen.height < 460;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _measure();
    });

    final content = SafeArea(
      child: Column(
        children: [
          ChildTopBar(app: app, title: 'Mon jardin'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: illustrated
                  ? BoxDecoration(color: Colors.white.withValues(alpha: 0.78), borderRadius: BorderRadius.circular(24))
                  : null,
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => lunaSay(app, _hint),
                    child: SpeakingLuna(app: app, size: compact ? 48 : 64, mood: LunaMood.happy),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _selected == null ? _hint : 'Touche le jardin pour planter : ${_selected!.label}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: kidText(compact ? 14 : 16, t.ink, bold: false),
                    ),
                  ),
                  const Prop(kind: PropKind.flower, size: 28),
                  Text('${app.rewards.garden.length}', style: kidText(18, t.ink)),
                ],
              ),
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, c) {
                final size = Size(c.maxWidth, c.maxHeight);
                final region = illustrated
                    ? _lawn(screen, size)
                    : Rect.fromLTRB(0, size.height * 0.06, size.width, size.height * 0.96);
                return GestureDetector(
                  key: const ValueKey('garden_area'),
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (d) => _plant(app, d.localPosition, region),
                  child: SizedBox.expand(
                    key: _areaKey,
                    child: illustrated
                        ? _illustratedPlants(app, size, region, reduce)
                        : _drawnPlants(app, size, region),
                  ),
                );
              },
            ),
          ),
          Container(
            color: Colors.white.withValues(alpha: 0.85),
            padding: const EdgeInsets.symmetric(vertical: 8),
            height: compact ? 116 : 150,
            child: ListView(
              key: const ValueKey('garden_palette'),
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              children: [
                for (final i in items)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: _PaletteItem(
                      app: app,
                      item: i,
                      selected: _selected?.id == i.id,
                      compact: compact,
                      onTap: () => _choose(app, i),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      body: illustrated
          ? Stack(
              fit: StackFit.expand,
              children: [
                GraphicImage(kGardenBackground, fit: BoxFit.cover, fallback: (_) => const SizedBox()),
                content,
              ],
            )
          : SceneryBackground.themed(
              // Sans le jardin illustré : le décor dessiné du thème.
              kind: t.scene == SceneKind.princess ? SceneKind.princess : SceneKind.forest,
              animate: !reduce,
              illustration: 'games/labyrinthe/labyrinthe_fond',
              child: content,
            ),
    );
  }

  /// Pelouse visible dans la zone de plantation : le fond couvre l'écran
  /// (BoxFit.cover, centré) ; on garde la partie sous le haut de la pelouse.
  Rect _lawn(Size screen, Size area) {
    final bg = AssetRegistry.instance.find(kGardenBackground)?.size ?? const Size(2048, 1536);
    final scale = math.max(screen.width / bg.width, screen.height / bg.height);
    final imgTop = (screen.height - bg.height * scale) / 2;
    final lawnTop = imgTop + _lawnTop * bg.height * scale - _areaTop;
    // Une marge en haut : un arbre planté tout au fond garde sa cime visible
    // sous la bulle de Luna (téléphone en paysage compris).
    final top = lawnTop.clamp(math.max(area.height * 0.18, _unit(area) * 0.56), area.height * 0.7).toDouble();
    return Rect.fromLTRB(area.width * 0.02, top, area.width * 0.98, area.height - 6);
  }

  /// Taille de référence des éléments (hauteur d'un arbre au premier plan,
  /// à un facteur près), selon la zone de plantation.
  static double _unit(Size area) => math.min(area.height * 0.8, area.width * 0.42);

  Widget _illustratedPlants(AppController app, Size size, Rect region, bool reduce) {
    final reg = AssetRegistry.instance;
    final garden = app.rewards.garden;
    // Du fond vers l'avant : les éléments les plus bas passent devant.
    final order = [for (var i = 0; i < garden.length; i++) i]..sort((a, b) => garden[a].y.compareTo(garden[b].y));
    final unit = _unit(size);
    return AnimatedBuilder(
      animation: Listenable.merge([_grow, _flap]),
      builder: (context, _) => Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          for (final i in order) _plantAt(reg, garden[i], i, region, unit, reduce),
          if (garden.isEmpty)
            Positioned.fromRect(
              rect: region,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('Ton jardin t’attend !', style: kidText(22, app.theme.ink)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Positioned _plantAt(AssetRegistry reg, GardenItem g, int index, Rect region, double unit, bool reduce) {
    final art = gardenArt[g.prop];
    final base = Offset(region.left + g.x * region.width, region.top + g.y * region.height);
    // Perspective : plus petit au fond, plus grand devant.
    final depth = 0.62 + 0.38 * g.y.clamp(0.0, 1.0);
    var id = art?.$1;
    if (art == null || id == null || !reg.has(id)) {
      final s = unit * 0.36 * depth;
      return Positioned(
        left: base.dx - s / 2,
        top: base.dy - s,
        child: IgnorePointer(
          child: Prop(kind: _prop(g.prop), size: s),
        ),
      );
    }
    if (g.prop == 'butterfly' && !reduce && reg.has(_butterflyClosed) && _wingsClosed(index)) id = _butterflyClosed;
    final img = reg.find(id)!.size;
    final h = unit * art.$2 * depth;
    final w = img.height == 0 ? h : h * img.width / img.height;

    // Motte puis pousse pour l'élément qui vient d'être planté.
    var grow = 1.0;
    if (index == _growing && _grow.isAnimating) {
      final v = _grow.value;
      if (v < 0.35 && reg.has(_motte)) {
        final m = Curves.easeOutBack.transform(v / 0.35);
        final mh = unit * 0.16 * depth;
        final mInfo = reg.find(_motte)!.size;
        final mw = mInfo.height == 0 ? mh : mh * mInfo.width / mInfo.height;
        return Positioned(
          left: base.dx - mw / 2,
          top: base.dy - mh * 0.92,
          width: mw,
          height: mh,
          child: IgnorePointer(
            child: Transform.scale(
              scale: m,
              alignment: Alignment.bottomCenter,
              child: GraphicImage(_motte, fit: BoxFit.contain, fallback: (_) => const SizedBox()),
            ),
          ),
        );
      }
      grow = Curves.elasticOut.transform(((v - 0.35) / 0.65).clamp(0.0, 1.0));
    }
    return Positioned(
      left: base.dx - w / 2,
      top: base.dy - h,
      width: w,
      height: h,
      child: IgnorePointer(
        child: Transform.scale(
          scale: grow,
          alignment: Alignment.bottomCenter,
          child: GraphicImage(
            id,
            width: w,
            height: h,
            fit: BoxFit.fill,
            fallback: (_) => Prop(kind: _prop(g.prop), size: h),
          ),
        ),
      ),
    );
  }

  /// Deux battements rapides, à un moment propre à chaque papillon.
  bool _wingsClosed(int index) {
    var p = _flap.value + index * 0.37;
    p -= p.floorToDouble();
    return p < 0.05 || (p >= 0.1 && p < 0.15);
  }

  Widget _drawnPlants(AppController app, Size size, Rect region) {
    final propSize = (size.width / 7).clamp(44.0, 84.0);
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        for (final g in app.rewards.garden)
          Positioned(
            left: region.left + g.x * region.width - propSize / 2,
            top: region.top + g.y * region.height - propSize / 2,
            child: IgnorePointer(
              child: Prop(kind: _prop(g.prop), size: propSize),
            ),
          ),
        if (app.rewards.garden.isEmpty)
          Center(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('Ton jardin t’attend !', style: kidText(22, app.theme.ink)),
            ),
          ),
      ],
    );
  }
}

class _PaletteItem extends StatelessWidget {
  final AppController app;
  final ShopItem item;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;
  const _PaletteItem({
    required this.app,
    required this.item,
    required this.selected,
    required this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = app.theme;
    final affordable = app.rewards.stars >= item.cost;
    final art = gardenArt[item.value];
    final icon = compact ? 40.0 : 52.0;
    return Semantics(
      button: true,
      selected: selected,
      label: '${item.label}, ${item.cost} étoiles',
      child: GestureDetector(
        key: ValueKey('plant_${item.id}'),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: compact ? 92 : 104,
          decoration: BoxDecoration(
            color: selected ? Color.lerp(Colors.white, t.accent, 0.35) : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: selected ? t.accent : t.secondary, width: selected ? 6 : 3),
          ),
          child: Opacity(
            opacity: affordable ? 1 : 0.55,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: icon,
                  height: icon,
                  child: art == null
                      ? Prop(kind: _prop(item.value), size: icon)
                      : GraphicImage(
                          art.$1,
                          size: icon,
                          fit: BoxFit.contain,
                          fallback: (_) => Prop(kind: _prop(item.value), size: icon),
                        ),
                ),
                Text(item.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: kidText(13, t.ink, bold: false)),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Prop(kind: PropKind.star, size: compact ? 16 : 20),
                    const SizedBox(width: 2),
                    Text('${item.cost}', style: kidText(compact ? 14 : 16, t.ink)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
