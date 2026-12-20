/// Petits composants partagés par les écrans enfant : voix de Luna sans
/// risque, barre du haut, Luna qui parle, tuiles d'objets à acheter.
library;

import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_controller.dart';
import '../../../app/themes.dart';
import '../../../core/rewards/rewards.dart';
import '../../../ui/art/luna.dart';
import '../../../ui/art/props.dart';
import '../../../ui/design/fairy.dart';
import '../../../ui/widgets/common.dart';
import '../../../ui/design/nav_icon.dart';

/// Lance un appel audio sans jamais bloquer ni faire planter l'écran
/// (audio absent, greffon indisponible…).
void safeAudio(Future<void> Function() call) {
  try {
    unawaited(
      call().catchError((Object e) {
        debugPrint('Audio indisponible: $e');
      }),
    );
  } catch (e) {
    debugPrint('Audio indisponible: $e');
  }
}

/// Luna dit [text] (si non nul).
void lunaSay(AppController app, String? text) {
  if (text == null || text.trim().isEmpty) return;
  safeAudio(() => app.audio.sayOne(text));
}

/// Luna dit une réplique de contexte ; retourne le texte (pour l'afficher).
String? lunaSayContext(AppController app, String context, {Map<String, Object> vars = const {}}) {
  final l = app.lunaLine(context, vars: vars);
  lunaSay(app, l);
  return l;
}

/// Style de texte enfant (police Andika).
TextStyle kidText(double size, Color color, {bool bold = true}) => TextStyle(
  fontFamily: 'Andika',
  fontSize: size,
  fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
  color: color,
  height: 1.15,
);

/// Luna dont la bouche bouge quand la voix parle.
class SpeakingLuna extends StatelessWidget {
  final AppController app;
  final double size;
  final LunaMood mood;
  const SpeakingLuna({super.key, required this.app, this.size = 140, this.mood = LunaMood.idle});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: app.audio.speaking,
    builder: (_, talking, _) => LunaWidget(
      look: app.profile.lunaLook,
      size: size,
      mood: mood,
      talking: talking,
      reduceMotion: app.parent.reduceMotion,
    ),
  );
}

/// Bulle de parole sous/à côté de Luna.
class SpeechBubble extends StatelessWidget {
  final String text;
  final KingdomTheme theme;
  final double fontSize;
  const SpeechBubble({super.key, required this.text, required this.theme, this.fontSize = 20});

  @override
  Widget build(BuildContext context) =>
      FairyBubble(child: Text(text, style: kidText(fontSize, theme.ink, bold: false)));
}

/// Barre du haut des écrans secondaires : retour au royaume, titre, étoiles.
class ChildTopBar extends StatelessWidget {
  final AppController app;
  final String title;
  const ChildTopBar({super.key, required this.app, required this.title});

  @override
  Widget build(BuildContext context) {
    final t = app.theme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
      child: Row(
        children: [
          RoundIconButton(
            icon: const NavIcon(Icons.home_rounded, color: Colors.white, size: 38),
            onTap: () => context.go('/'),
            color: t.primary,
            semanticLabel: 'Retour au royaume',
          ),
          const SizedBox(width: 6),
          Expanded(
            // Le ruban rétrécit plutôt que de couper le titre.
            child: Align(
              alignment: Alignment.center,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: FairyRibbon(text: title, color: t.primary, fontSize: 26),
              ),
            ),
          ),
          const SizedBox(width: 6),
          StarCounter(stars: app.rewards.stars, theme: t),
        ],
      ),
    );
  }
}

/// Partie « prix » d'un objet non possédé : bouton d'achat si assez
/// d'étoiles, sinon simple indication (jamais de pression).
class PriceTag extends StatelessWidget {
  final AppController app;
  final ShopItem item;
  final VoidCallback onBuy;
  const PriceTag({super.key, required this.app, required this.item, required this.onBuy});

  @override
  Widget build(BuildContext context) {
    final t = app.theme;
    final missing = item.cost - app.rewards.stars;
    if (missing > 0) {
      return Semantics(
        label: 'Encore $missing étoiles',
        // Prix en étoiles et jauge de progression : lisible sans savoir
        // lire (l'ancien « 8 · encore 8 » ne l'était pas).
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Prop(kind: PropKind.star, size: 20),
                const SizedBox(width: 3),
                Text('${item.cost}', style: kidText(16, t.ink)),
              ],
            ),
            const SizedBox(height: 3),
            SizedBox(
              width: 56,
              height: 7,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (app.rewards.stars / item.cost).clamp(0.0, 1.0),
                  backgroundColor: Colors.white,
                  color: const Color(0xFFFFC94A),
                ),
              ),
            ),
          ],
        ),
      );
    }
    return GestureDetector(
      key: ValueKey('buy_${item.id}'),
      onTap: onBuy,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44, minWidth: 64),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: t.primary,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const NavIcon(Icons.add_shopping_cart_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 4),
              Text('${item.cost}', style: kidText(18, Colors.white)),
              const SizedBox(width: 2),
              const Prop(kind: PropKind.star, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tuile d'objet : aperçu + état (porté / possédé / prix).
class ItemTile extends StatelessWidget {
  final AppController app;
  final ShopItem? item; // null : préréglage gratuit (peau, cheveux, thème)
  final String label;
  final Widget preview;
  final bool selected;
  final VoidCallback onSelect;
  final VoidCallback? onBuy;
  final double width;
  const ItemTile({
    super.key,
    required this.app,
    required this.item,
    required this.label,
    required this.preview,
    required this.selected,
    required this.onSelect,
    this.onBuy,
    this.width = 128,
  });

  bool get owned => item == null || app.rewards.owned.contains(item!.id);

  @override
  Widget build(BuildContext context) {
    final t = app.theme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: owned ? onSelect : () => lunaSay(app, label),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: width,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: owned
                  ? [Colors.white, Color.lerp(Fairy.creme, t.secondary, 0.10)!]
                  : [Colors.white.withValues(alpha: 0.75), Fairy.creme.withValues(alpha: 0.75)],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: selected ? Fairy.or : Color.lerp(t.secondary, Colors.white, 0.25)!,
              width: selected ? 5 : 3,
            ),
            boxShadow: [
              ...Fairy.softShadow(depth: 5, a: 0.16),
              if (selected) BoxShadow(color: Fairy.or.withValues(alpha: 0.55), blurRadius: 16),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: width * 0.62,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Center(child: preview),
                    if (selected)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          decoration: const BoxDecoration(gradient: Fairy.goldGradient, shape: BoxShape.circle),
                          padding: const EdgeInsets.all(2),
                          child: const NavIcon(Icons.check_rounded, color: Colors.white, size: 22),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: kidText(14, t.ink, bold: false),
              ),
              if (!owned && item != null && onBuy != null) ...[
                const SizedBox(height: 4),
                PriceTag(app: app, item: item!, onBuy: onBuy!),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Pastille de couleur.
class ColorDot extends StatelessWidget {
  final Color color;
  final double size;
  const ColorDot({super.key, required this.color, this.size = 56});
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 3),
      boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 4, offset: Offset(0, 2))],
    ),
  );
}
