/// Composants réutilisables (cibles tactiles ≥ 64 px, couleurs du thème).
library;

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/themes.dart';
import '../art/props.dart';

/// Gros bouton rond à icône (dessinée) pour l'enfant.
class RoundIconButton extends StatelessWidget {
  final Widget icon;
  final VoidCallback? onTap;
  final Color color;
  final double size;
  final String semanticLabel;
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.color,
    required this.semanticLabel,
    this.size = 68,
  });

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: semanticLabel,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: onTap == null ? 0.45 : 1,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
                boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 4))],
              ),
              child: Center(child: icon),
            ),
          ),
        ),
      );
}

/// Bouton « haut-parleur » : réécouter.
class SpeakerIcon extends StatelessWidget {
  final double size;
  final Color color;
  const SpeakerIcon({super.key, this.size = 34, this.color = Colors.white});
  @override
  Widget build(BuildContext context) => Icon(Icons.volume_up_rounded, size: size, color: color);
}

/// Carte arrondie colorée pour les choix.
class ChoiceCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final Color border;
  final double width, height;
  final bool highlighted;
  final bool dimmed;
  const ChoiceCard({
    super.key,
    required this.child,
    required this.onTap,
    required this.color,
    required this.border,
    this.width = 140,
    this.height = 140,
    this.highlighted = false,
    this.dimmed = false,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedScale(
          scale: highlighted ? 1.08 : 1,
          duration: const Duration(milliseconds: 250),
          child: AnimatedOpacity(
            opacity: dimmed ? 0.35 : 1,
            duration: const Duration(milliseconds: 300),
            child: Container(
              width: width,
              height: height,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: highlighted ? const Color(0xFFFFC94D) : border, width: highlighted ? 6 : 4),
                boxShadow: const [BoxShadow(color: Color(0x26000000), blurRadius: 10, offset: Offset(0, 5))],
              ),
              padding: const EdgeInsets.all(8),
              child: Center(child: child),
            ),
          ),
        ),
      );
}

/// Compteur d'étoiles (seule monnaie visible).
class StarCounter extends StatelessWidget {
  final int stars;
  final KingdomTheme theme;
  const StarCounter({super.key, required this.stars, required this.theme});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: theme.accent, width: 3),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Prop(kind: PropKind.star, size: 32),
          const SizedBox(width: 6),
          Text('$stars', style: TextStyle(fontFamily: 'Andika', fontSize: 26, fontWeight: FontWeight.w700, color: theme.ink)),
        ]),
      );
}

/// Bouton texte large (espace parents et écrans enfant avec libellé).
class PillButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Color color;
  final Widget? leading;
  const PillButton({super.key, required this.label, required this.onTap, required this.color, this.leading});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
          decoration: BoxDecoration(
            color: onTap == null ? color.withValues(alpha: 0.4) : color,
            borderRadius: BorderRadius.circular(40),
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [BoxShadow(color: Color(0x26000000), blurRadius: 8, offset: Offset(0, 4))],
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (leading != null) ...[leading!, const SizedBox(width: 10)],
            Flexible(
              child: Text(label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontFamily: 'Andika', fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
            ),
          ]),
        ),
      );
}
