/// Pictogrammes de navigation illustrés (lot 16) à la place des icônes
/// Material, pour une enfant qui ne lit pas encore. Sans l'image embarquée,
/// l'icône Material d'origine reste affichée.
library;

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Icons;

import '../graphics/asset_registry.dart';
import '../graphics/graphic_image.dart';

/// Icône Material → pictogramme `icons/nav/<nom>`.
final Map<IconData, String> navPictograms = {
  Icons.home_rounded: 'nav_maison',
  Icons.castle_rounded: 'nav_maison',
  Icons.arrow_back_rounded: 'nav_fleche_retour',
  Icons.arrow_forward_rounded: 'nav_fleche_suivant',
  Icons.pause_rounded: 'nav_pause',
  Icons.play_arrow_rounded: 'nav_lecture',
  Icons.volume_up_rounded: 'nav_son',
  Icons.volume_off_rounded: 'nav_son_coupe',
  Icons.music_note_rounded: 'nav_musique',
  Icons.music_off_rounded: 'nav_musique_coupee',
  Icons.replay_rounded: 'nav_rejouer',
  Icons.check_rounded: 'nav_valider',
  Icons.mic_rounded: 'nav_micro',
  Icons.hearing_rounded: 'nav_ecouter',
  Icons.auto_fix_high_rounded: 'nav_montrer',
  Icons.add_shopping_cart_rounded: 'nav_acheter',
};

class NavIcon extends StatelessWidget {
  const NavIcon(this.icon, {super.key, this.size = 24, this.color, this.registry});
  final IconData icon;
  final double size;

  /// Couleur de l'icône Material de repli (le pictogramme garde ses couleurs).
  final Color? color;
  final AssetRegistry? registry;

  /// Le pictogramme laisse ~20 % de marge dans son carré : on l'agrandit un
  /// peu pour occuper la même place que le glyphe Material.
  static const double scale = 1.3;

  static String? idFor(IconData icon) {
    final n = navPictograms[icon];
    return n == null ? null : 'icons/nav/$n';
  }

  @override
  Widget build(BuildContext context) {
    final id = idFor(icon);
    final fallback = Icon(icon, size: size, color: color);
    if (id == null) return fallback;
    return SizedBox.square(
      dimension: size,
      child: OverflowBox(
        maxWidth: size * scale,
        maxHeight: size * scale,
        child: GraphicImage(id, registry: registry, size: size * scale, fallback: (_) => fallback),
      ),
    );
  }
}
