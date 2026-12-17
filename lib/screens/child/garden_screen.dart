/// Le jardin : on choisit un élément (prix en étoiles), puis on touche le
/// jardin pour le planter. Rien ne se retire, rien ne fane.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_controller.dart';
import '../../app/providers.dart';
import '../../core/rewards/rewards.dart';
import '../../ui/art/luna.dart';
import '../../ui/art/props.dart';
import '../../ui/art/scenery.dart';
import 'widgets/child_kit.dart';

PropKind _prop(String v) => PropKind.values.asNameMap()[v] ?? PropKind.flower;

class GardenScreen extends ConsumerStatefulWidget {
  const GardenScreen({super.key});
  @override
  ConsumerState<GardenScreen> createState() => _GardenScreenState();
}

class _GardenScreenState extends ConsumerState<GardenScreen> {
  ShopItem? _selected;
  static const _hint = 'Choisis ce que tu veux planter, puis touche le jardin.';

  @override
  void initState() {
    super.initState();
    final app = ref.read(appProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) lunaSay(app, _hint);
    });
  }

  void _choose(AppController app, ShopItem item) {
    if (app.rewards.stars < item.cost) {
      lunaSay(app, '${item.label} : encore ${item.cost - app.rewards.stars} étoiles à gagner en jouant.');
      return;
    }
    setState(() => _selected = item);
    lunaSay(app, '${item.label}. Touche le jardin pour planter.');
  }

  void _plant(AppController app, Offset local, Size size) {
    final item = _selected;
    if (item == null) {
      lunaSay(app, _hint);
      return;
    }
    if (app.rewards.stars < item.cost) {
      setState(() => _selected = null);
      return;
    }
    final x = (local.dx / size.width).clamp(0.04, 0.96);
    final y = (local.dy / size.height).clamp(0.06, 0.96);
    app.plantGarden(GardenItem(item.value, x, y), item);
    safeAudio(() => app.audio.sfx('pop'));
    if (app.rewards.stars < item.cost) setState(() => _selected = null);
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    final t = app.theme;
    final items = shopItems.where((i) => i.category == ItemCategory.jardin).toList();
    return Scaffold(
      body: SceneryBackground.themed(
        // Thème des princesses : le jardin du château illustré ; sinon la
        // forêt dessinée.
        kind: t.scene == SceneKind.princess ? SceneKind.princess : SceneKind.forest,
        animate: !app.parent.reduceMotion,
        illustration: 'games/labyrinthe/labyrinthe_fond',
        child: SafeArea(
          child: Column(
            children: [
              ChildTopBar(app: app, title: 'Mon jardin'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => lunaSay(app, _hint),
                      child: SpeakingLuna(app: app, size: 64, mood: LunaMood.happy),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _selected == null ? _hint : 'Touche le jardin pour planter : ${_selected!.label}',
                        style: kidText(16, t.ink, bold: false),
                      ),
                    ),
                    const Prop(kind: PropKind.flower, size: 28),
                    Text('${app.rewards.garden.length}', style: kidText(18, t.ink)),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, c) {
                    final size = Size(c.maxWidth, c.maxHeight);
                    final propSize = (c.maxWidth / 7).clamp(44.0, 84.0);
                    return GestureDetector(
                      key: const ValueKey('garden_area'),
                      behavior: HitTestBehavior.opaque,
                      onTapUp: (d) => _plant(app, d.localPosition, size),
                      child: Stack(
                        clipBehavior: Clip.hardEdge,
                        children: [
                          for (final g in app.rewards.garden)
                            Positioned(
                              left: g.x * size.width - propSize / 2,
                              top: g.y * size.height - propSize / 2,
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
                                child: Text('Ton jardin t’attend !', style: kidText(22, t.ink)),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Container(
                color: Colors.white.withValues(alpha: 0.85),
                padding: const EdgeInsets.symmetric(vertical: 8),
                height: 150,
                child: ListView(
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
                          onTap: () => _choose(app, i),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaletteItem extends StatelessWidget {
  final AppController app;
  final ShopItem item;
  final bool selected;
  final VoidCallback onTap;
  const _PaletteItem({required this.app, required this.item, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = app.theme;
    final affordable = app.rewards.stars >= item.cost;
    return Semantics(
      button: true,
      selected: selected,
      label: '${item.label}, ${item.cost} étoiles',
      child: GestureDetector(
        key: ValueKey('plant_${item.id}'),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 104,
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
                Prop(kind: _prop(item.value), size: 52),
                Text(item.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: kidText(13, t.ink, bold: false)),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Prop(kind: PropKind.star, size: 20),
                    const SizedBox(width: 2),
                    Text('${item.cost}', style: kidText(16, t.ink)),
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
