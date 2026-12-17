/// Le château : il se répare grâce aux VRAIS progrès (castleParts) ; on y
/// place les décorations achetées avec les étoiles.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_controller.dart';
import '../../app/providers.dart';
import '../../core/rewards/rewards.dart';
import '../../ui/art/castle.dart';
import '../../ui/art/luna.dart';
import '../../ui/art/props.dart';
import '../../ui/art/scenery.dart';
import 'widgets/child_kit.dart';

/// Icône de chaque décoration dans l'étagère.
const decorationIcons = <String, PropKind>{
  'flags_hearts': PropKind.heart,
  'flags_stars': PropKind.star,
  'lanterns': PropKind.lantern,
  'flower_boxes': PropKind.flower,
  'garland': PropKind.gift,
  'balloons': PropKind.bubble,
  'fountain': PropKind.bubble,
  'topiary': PropKind.tree,
  'pond_swans': PropKind.feather,
  'statue_unicorn': PropKind.wand,
  'rainbow': PropKind.cloud,
  'fireworks': PropKind.sun,
};

class CastleScreen extends ConsumerStatefulWidget {
  const CastleScreen({super.key});
  @override
  ConsumerState<CastleScreen> createState() => _CastleScreenState();
}

class _CastleScreenState extends ConsumerState<CastleScreen> {
  String? _line;

  @override
  void initState() {
    super.initState();
    final app = ref.read(appProvider);
    _line = app.lunaLine('castle_progress');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) lunaSay(app, _line);
    });
  }

  void _buy(AppController app, ShopItem item) {
    if (app.buy(item)) {
      safeAudio(() => app.audio.sfx('star'));
      // Placée tout de suite : l'enfant voit son achat sur le château.
      if (!app.rewards.placedDecorations.contains(item.value)) app.toggleDecoration(item.value);
      lunaSayContext(app, 'reward_decoration');
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    final t = app.theme;
    final parts = app.castleParts;
    final castle = CastleView(
      restoredParts: parts,
      decorations: app.rewards.placedDecorations,
      palette: t.castle,
      animate: !app.parent.reduceMotion,
    );
    return Scaffold(
      body: SceneryBackground.themed(
        kind: t.scene,
        animate: !app.parent.reduceMotion,
        illustration: 'games/foret_rimes/foret_rimes_fond',
        child: SafeArea(
          child: Column(
            children: [
              ChildTopBar(app: app, title: 'Mon château'),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, c) {
                    final wide = c.maxWidth >= 840 && c.maxWidth > c.maxHeight;
                    final info = _Info(app: app, parts: parts, line: _line);
                    final shelf = _Shelf(app: app, onBuy: (i) => _buy(app, i));
                    if (wide) {
                      return Row(
                        children: [
                          Expanded(
                            flex: 5,
                            child: Padding(padding: const EdgeInsets.all(12), child: castle),
                          ),
                          Expanded(
                            flex: 4,
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(4, 4, 16, 24),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [info, const SizedBox(height: 14), shelf],
                              ),
                            ),
                          ),
                        ],
                      );
                    }
                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(height: (c.maxHeight * 0.48).clamp(220.0, 460.0), child: castle),
                          const SizedBox(height: 8),
                          info,
                          const SizedBox(height: 14),
                          shelf,
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  final AppController app;
  final int parts;
  final String? line;
  const _Info({required this.app, required this.parts, required this.line});

  @override
  Widget build(BuildContext context) {
    final t = app.theme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: t.secondary, width: 3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () => lunaSay(app, line),
                child: SpeakingLuna(app: app, size: 84, mood: LunaMood.happy),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (line != null) Text(line!, style: kidText(18, t.ink, bold: false)),
                    const SizedBox(height: 6),
                    Text('$parts / ${AppController.castlePartCountMax} parties réparées', style: kidText(18, t.ink)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: parts / AppController.castlePartCountMax,
              minHeight: 14,
              color: t.primary,
              backgroundColor: t.surface,
            ),
          ),
          const SizedBox(height: 8),
          if (parts > 0)
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final l in castlePartLabels.take(parts.clamp(0, castlePartLabels.length)))
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(14)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle_rounded, size: 16, color: t.primary),
                        const SizedBox(width: 4),
                        Text(l, style: kidText(13, t.ink, bold: false)),
                      ],
                    ),
                  ),
              ],
            ),
          const SizedBox(height: 8),
          Text(
            'Le château se répare quand ${app.profile.childName} progresse : chaque partie correspond à de vrais progrès '
            '(sons et notions entraînés ou maîtrisés). Les décorations, elles, s’achètent avec les étoiles.',
            style: kidText(12, t.ink.withValues(alpha: 0.8), bold: false),
          ),
        ],
      ),
    );
  }
}

class _Shelf extends StatelessWidget {
  final AppController app;
  final void Function(ShopItem) onBuy;
  const _Shelf({required this.app, required this.onBuy});

  @override
  Widget build(BuildContext context) {
    final t = app.theme;
    final items = shopItems.where((i) => i.category == ItemCategory.decoration).toList();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.82), borderRadius: BorderRadius.circular(26)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Décorations', style: kidText(22, t.ink)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final i in items)
                ItemTile(
                  key: ValueKey('deco_${i.id}'),
                  app: app,
                  item: i,
                  label: i.label,
                  width: 118,
                  preview: Prop(kind: decorationIcons[i.value] ?? PropKind.star, size: 56),
                  selected: app.rewards.placedDecorations.contains(i.value),
                  onSelect: () {
                    final placing = !app.rewards.placedDecorations.contains(i.value);
                    app.toggleDecoration(i.value);
                    if (placing) lunaSay(app, i.label);
                  },
                  onBuy: () => onBuy(i),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
