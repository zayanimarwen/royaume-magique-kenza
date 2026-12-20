/// Garde-robe : la princesse et Luna, onglets à grosses icônes, objets à
/// équiper ou à acheter avec les étoiles, choix du thème (gratuit, purement
/// visuel : la progression n'est jamais touchée).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_controller.dart';
import '../../app/profile.dart';
import '../../app/providers.dart';
import '../../app/themes.dart';
import '../../core/rewards/rewards.dart';
import '../../ui/art/luna.dart';
import '../../ui/art/princess.dart';
import '../../ui/art/props.dart';
import '../../ui/art/scenery.dart';
import '../../ui/design/theme_kit.dart';
import '../../ui/graphics/asset_registry.dart';
import '../../ui/graphics/graphic_image.dart';
import 'widgets/child_kit.dart';

enum WardrobeTab {
  robes,
  couronnes,
  baguettes,
  ailes,
  chaussures,
  coiffures,
  peau,
  cheveux,
  lunaCouleurs,
  lunaAccessoires,
  themes,
}

const wardrobeTabLabels = {
  WardrobeTab.robes: 'Robes',
  WardrobeTab.couronnes: 'Couronnes',
  WardrobeTab.baguettes: 'Baguettes',
  WardrobeTab.ailes: 'Ailes',
  WardrobeTab.chaussures: 'Chaussures',
  WardrobeTab.coiffures: 'Coiffures',
  WardrobeTab.peau: 'Couleur de peau',
  WardrobeTab.cheveux: 'Couleur des cheveux',
  WardrobeTab.lunaCouleurs: 'Couleurs de Luna',
  WardrobeTab.lunaAccessoires: 'Accessoires de Luna',
  WardrobeTab.themes: 'Thème du royaume',
};

ItemCategory? _categoryOf(WardrobeTab t) => switch (t) {
  WardrobeTab.robes => ItemCategory.robe,
  WardrobeTab.couronnes => ItemCategory.couronne,
  WardrobeTab.baguettes => ItemCategory.baguette,
  WardrobeTab.ailes => ItemCategory.ailes,
  WardrobeTab.chaussures => ItemCategory.chaussures,
  WardrobeTab.coiffures => ItemCategory.coiffure,
  WardrobeTab.lunaCouleurs => ItemCategory.lunaCouleur,
  WardrobeTab.lunaAccessoires => ItemCategory.lunaAccessoire,
  _ => null,
};

/// Image de l'objet seul pour la vignette (null : la princesse entière).
String? wardrobeItemImage(ShopItem i) {
  const k = 'characters/kenza/';
  return switch ((i.category, i.value)) {
    (ItemCategory.ailes, 'butterfly') => '${k}kenza_tq_ailes_papillon',
    (ItemCategory.ailes, 'fairy') => '${k}kenza_tq_ailes_fee',
    (ItemCategory.ailes, 'stars') => '${k}kenza_tq_ailes_etoiles',
    (ItemCategory.chaussures, 'ballerines') => '${k}kenza_tq_chaussures_ballerines_or',
    (ItemCategory.chaussures, 'bottines') => '${k}kenza_tq_chaussures_bottines',
    (ItemCategory.chaussures, 'cristal') => '${k}kenza_tq_chaussures_cristal',
    (ItemCategory.coiffure, 'long') => '${k}kenza_tq_tete',
    (ItemCategory.coiffure, 'bun' || 'braids' || 'curly' || 'short') => '${k}kenza_tq_tete_${i.value}',
    (ItemCategory.baguette, 'star') => '${k}kenza_baguette_etoile',
    (ItemCategory.baguette, 'heart') => '${k}kenza_baguette_coeur',
    (ItemCategory.baguette, 'moon') => '${k}kenza_baguette_lune',
    (ItemCategory.baguette, 'flower') => '${k}kenza_baguette_fleur',
    _ => null,
  };
}

/// Profil avec l'objet [i] porté.
Profile equipItem(Profile p, ShopItem i) => switch (i.category) {
  ItemCategory.robe => p.copyWith(robe: i.id),
  ItemCategory.couronne => p.copyWith(couronne: i.id),
  ItemCategory.baguette => p.copyWith(baguette: i.id),
  ItemCategory.ailes => p.copyWith(ailes: i.id),
  ItemCategory.chaussures => p.copyWith(chaussures: i.id),
  ItemCategory.coiffure => p.copyWith(coiffure: i.id),
  ItemCategory.lunaCouleur => p.copyWith(lunaCouleur: i.id),
  ItemCategory.lunaAccessoire => p.copyWith(lunaAccessoire: i.id),
  _ => p,
};

String _equippedId(Profile p, ItemCategory c) => switch (c) {
  ItemCategory.robe => p.robe,
  ItemCategory.couronne => p.couronne,
  ItemCategory.baguette => p.baguette,
  ItemCategory.ailes => p.ailes,
  ItemCategory.chaussures => p.chaussures,
  ItemCategory.coiffure => p.coiffure,
  ItemCategory.lunaCouleur => p.lunaCouleur,
  ItemCategory.lunaAccessoire => p.lunaAccessoire,
  _ => '',
};

class WardrobeScreen extends ConsumerStatefulWidget {
  const WardrobeScreen({super.key});
  @override
  ConsumerState<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends ConsumerState<WardrobeScreen> {
  WardrobeTab _tab = WardrobeTab.robes;

  @override
  void initState() {
    super.initState();
    final app = ref.read(appProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) lunaSay(app, 'Choisis ta tenue, ${app.profile.childName} !');
    });
  }

  void _equip(AppController app, ShopItem i) {
    app.updateProfile(equipItem(app.profile, i));
    lunaSay(app, i.label);
  }

  void _buy(AppController app, ShopItem i) {
    if (app.buy(i)) {
      safeAudio(() => app.audio.sfx('magic_wand'));
      _equip(app, i);
    }
  }

  void _setTheme(AppController app, KingdomTheme th) {
    if (th.id == app.profile.themeId) {
      lunaSay(app, th.label);
      return;
    }
    app.updateProfile(app.profile.copyWith(themeId: th.id));
    lunaSayContext(app, 'theme_changed');
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    final t = app.theme;
    return Scaffold(
      body: SceneryBackground.themed(
        kind: t.scene,
        animate: !app.parent.reduceMotion,
        illustration: 'games/memory_mots/memory_mots_fond',
        child: SafeArea(
          child: Column(
            children: [
              ChildTopBar(app: app, title: 'Ma garde-robe'),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, c) {
                    final wide = c.maxWidth >= 840 && c.maxWidth > c.maxHeight;
                    final tabs = _TabBar(
                      app: app,
                      current: _tab,
                      onTap: (tab) {
                        setState(() => _tab = tab);
                        lunaSay(app, wardrobeTabLabels[tab]);
                      },
                    );
                    // Panneau clair : le texte reste lisible sur tous les décors de thème.
                    final grid = Container(
                      margin: const EdgeInsets.fromLTRB(8, 4, 8, 8),
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                        child: _content(app),
                      ),
                    );
                    if (wide) {
                      return Row(
                        children: [
                          SizedBox(
                            width: c.maxWidth * 0.36,
                            child: _Preview(app: app, height: c.maxHeight),
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                tabs,
                                Expanded(child: grid),
                              ],
                            ),
                          ),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        SizedBox(
                          height: (c.maxHeight * 0.34).clamp(170.0, 300.0),
                          child: _Preview(app: app, height: (c.maxHeight * 0.34).clamp(170.0, 300.0)),
                        ),
                        tabs,
                        Expanded(child: grid),
                      ],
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

  Widget _content(AppController app) {
    final p = app.profile;
    final t = app.theme;
    final title = Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(wardrobeTabLabels[_tab]!, style: kidText(22, t.ink)),
    );
    Widget wrap(List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        title,
        Wrap(spacing: 10, runSpacing: 10, children: children),
      ],
    );

    switch (_tab) {
      case WardrobeTab.peau:
        return wrap([
          for (var i = 0; i < AvatarLook.skinPresets.length; i++)
            ItemTile(
              key: ValueKey('skin_$i'),
              app: app,
              item: null,
              label: 'Teinte ${i + 1}',
              width: 104,
              preview: ColorDot(color: AvatarLook.skinPresets[i]),
              selected: p.skinIndex == i,
              onSelect: () => app.updateProfile(p.copyWith(skinIndex: i)),
            ),
        ]);
      case WardrobeTab.cheveux:
        return wrap([
          for (var i = 0; i < AvatarLook.hairPresets.length; i++)
            ItemTile(
              key: ValueKey('hair_$i'),
              app: app,
              item: null,
              label: 'Couleur ${i + 1}',
              width: 104,
              preview: ColorDot(color: AvatarLook.hairPresets[i]),
              selected: p.hairColorIndex == i,
              onSelect: () => app.updateProfile(p.copyWith(hairColorIndex: i)),
            ),
        ]);
      case WardrobeTab.themes:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            title,
            Text(
              'Le thème change seulement les couleurs et le décor. Les progrès restent les mêmes.',
              style: kidText(13, t.ink.withValues(alpha: 0.8), bold: false),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final th in kingdomThemes)
                  ItemTile(
                    key: ValueKey('theme_${th.id}'),
                    app: app,
                    item: null,
                    label: th.label,
                    width: 150,
                    preview: _ThemeSwatch(theme: th),
                    selected: p.themeId == th.id,
                    onSelect: () => _setTheme(app, th),
                  ),
              ],
            ),
          ],
        );
      default:
        final cat = _categoryOf(_tab)!;
        final items = shopItems.where((i) => i.category == cat).toList();
        final equipped = _equippedId(p, cat);
        final luna = cat == ItemCategory.lunaCouleur || cat == ItemCategory.lunaAccessoire;
        return wrap([
          for (final i in items)
            ItemTile(
              key: ValueKey('item_${i.id}'),
              app: app,
              item: i,
              label: i.label,
              width: 124,
              preview: _itemPreview(p, i, luna),
              selected: equipped == i.id,
              onSelect: () => _equip(app, i),
              onBuy: () => _buy(app, i),
            ),
        ]);
    }
  }

  Widget _itemPreview(Profile p, ShopItem i, bool luna) {
    if (i.category == ItemCategory.robe) {
      return ColorDot(color: Color(int.parse(i.value, radix: 16)), size: 60);
    }
    final preview = equipItem(p, i);
    if (luna) return LunaWidget(look: preview.lunaLook, size: 74, reduceMotion: true);
    // Ailes, chaussures et baguettes sont trop petites sur la princesse entière : on montre l'objet seul.
    final own = wardrobeItemImage(i);
    if (own != null) {
      return GraphicImage(
        own,
        size: 74,
        fallback: (_) => PrincessAvatar(look: preview.avatarLook, size: 76, animate: false),
      );
    }
    return PrincessAvatar(look: preview.avatarLook, size: 76, animate: false);
  }
}

class _ThemeSwatch extends StatelessWidget {
  final KingdomTheme theme;
  const _ThemeSwatch({required this.theme});

  /// Aperçu du décor : kit illustré du thème, pré du château pour les
  /// princesses, sinon le dégradé du décor dessiné.
  Widget _decor() {
    final kit = ThemeKit.of(theme.scene);
    if (kit != null) return ThemeKitBackdrop(kit: kit, animate: false);
    const princess = 'games/bulles/bulles_fond';
    if (theme.scene == SceneKind.princess && AssetRegistry.instance.has(princess)) {
      return GraphicImage(princess, fit: BoxFit.cover, fallback: (_) => const SizedBox());
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [...SceneryBackground.defaultSky(theme.scene), SceneryBackground.defaultGround(theme.scene)],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(14),
    child: SizedBox(
      width: 120,
      height: 70,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _decor(),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final c in [theme.primary, theme.secondary, theme.accent])
                    Padding(
                      padding: const EdgeInsets.all(2),
                      child: ColorDot(color: c, size: 16),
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

class _Preview extends StatelessWidget {
  final AppController app;
  final double height;
  const _Preview({required this.app, required this.height});

  @override
  Widget build(BuildContext context) {
    final t = app.theme;
    final princessH = (height - 40).clamp(120.0, 420.0);
    return Column(
      children: [
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: FittedBox(
                  child: PrincessAvatar(
                    look: app.profile.avatarLook,
                    size: princessH,
                    waving: true,
                    animate: !app.parent.reduceMotion,
                  ),
                ),
              ),
              Flexible(
                child: FittedBox(
                  child: ValueListenableBuilder<bool>(
                    valueListenable: app.audio.speaking,
                    builder: (_, talking, _) => LunaWidget(
                      look: app.profile.lunaLook,
                      size: princessH * 0.6,
                      mood: LunaMood.happy,
                      talking: talking,
                      reduceMotion: app.parent.reduceMotion,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.only(bottom: 4),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Prop(kind: PropKind.heart, size: 20),
              const SizedBox(width: 6),
              Text('${app.profile.childName} et ${app.profile.companionName}', style: kidText(16, t.ink)),
            ],
          ),
        ),
      ],
    );
  }
}

class _TabBar extends StatelessWidget {
  final AppController app;
  final WardrobeTab current;
  final void Function(WardrobeTab) onTap;
  const _TabBar({required this.app, required this.current, required this.onTap});

  Widget _icon(WardrobeTab tab, AppController app) {
    const s = 40.0;
    final p = app.profile;
    return switch (tab) {
      WardrobeTab.robes => Icon(
        Icons.checkroom_rounded,
        size: s,
        color: Color(int.parse(shopItem(p.robe)?.value ?? 'FFF48FB1', radix: 16)),
      ),
      WardrobeTab.couronnes => const Prop(kind: PropKind.crown, size: s),
      WardrobeTab.baguettes => const Prop(kind: PropKind.wand, size: s),
      WardrobeTab.ailes => GraphicImage(
        'characters/kenza/kenza_tq_ailes_fee',
        size: s,
        fallback: (_) => const Prop(kind: PropKind.butterfly, size: s),
      ),
      WardrobeTab.chaussures => GraphicImage(
        'characters/kenza/kenza_tq_chaussures_ballerines_or',
        size: s,
        fallback: (_) => Icon(Icons.ice_skating_rounded, size: s, color: app.theme.accent),
      ),
      WardrobeTab.coiffures => Icon(Icons.face_retouching_natural_rounded, size: s, color: p.avatarLook.hair),
      WardrobeTab.peau => Icon(Icons.back_hand_rounded, size: s, color: p.avatarLook.skin),
      WardrobeTab.cheveux => Icon(Icons.brush_rounded, size: s, color: p.avatarLook.hair),
      WardrobeTab.lunaCouleurs => LunaWidget(
        look: p.lunaLook.copyWith(accessory: LunaAccessory.none),
        size: 46,
        reduceMotion: true,
      ),
      WardrobeTab.lunaAccessoires => const Prop(kind: PropKind.gift, size: s),
      WardrobeTab.themes => const Prop(kind: PropKind.castleSmall, size: s),
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = app.theme;
    return SizedBox(
      height: 84,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          children: [
            for (final tab in WardrobeTab.values)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Semantics(
                  button: true,
                  selected: tab == current,
                  label: wardrobeTabLabels[tab],
                  child: GestureDetector(
                    key: ValueKey('tab_${tab.name}'),
                    onTap: () => onTap(tab),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: tab == current
                            ? Color.lerp(Colors.white, t.accent, 0.4)
                            : Colors.white.withValues(alpha: 0.9),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: tab == current ? t.accent : t.secondary,
                          width: tab == current ? 5 : 3,
                        ),
                      ),
                      child: Center(child: _icon(tab, app)),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
