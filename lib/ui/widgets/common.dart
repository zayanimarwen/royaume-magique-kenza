/// Composants réutilisables (cibles tactiles ≥ 64 px, couleurs du thème).
library;

import 'package:material_ui/material_ui.dart';

import '../../app/themes.dart';
import '../art/props.dart';
import '../design/fairy.dart';

/// Gros bouton rond à icône (dessinée) pour l'enfant : bouton bombé du
/// design system (anneau d'or, socle qui s'enfonce).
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
  Widget build(BuildContext context) =>
      FairyRoundButton(icon: icon, onTap: onTap, color: color, semanticLabel: semanticLabel, size: size);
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
          duration: Fairy.medium,
          curve: Curves.easeOutBack,
          child: AnimatedOpacity(
            opacity: dimmed ? 0.35 : 1,
            duration: Fairy.medium,
            child: Container(
              width: width,
              height: height,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: highlighted
                    ? Fairy.goldGradient
                    : LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Fairy.light(border, 0.10), border, Fairy.dark(border, 0.08)],
                      ),
                boxShadow: [
                  BoxShadow(color: Fairy.dark(border, 0.25).withValues(alpha: 0.9), offset: const Offset(0, 5)),
                  ...Fairy.softShadow(depth: 8, a: 0.18),
                  if (highlighted) BoxShadow(color: Fairy.or.withValues(alpha: 0.6), blurRadius: 22),
                ],
              ),
              padding: EdgeInsets.all(highlighted ? 6 : 4),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(highlighted ? 22 : 24),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color.lerp(Colors.white, color, 0.35)!, color],
                  ),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.9), width: 2),
                ),
                padding: const EdgeInsets.all(6),
                child: Center(child: child),
              ),
            ),
          ),
        ),
      );
}

/// Compteur d'étoiles (seule monnaie visible).
class StarCounter extends StatelessWidget {
  final int stars;
  final KingdomTheme theme;
  final bool compact;
  const StarCounter({super.key, required this.stars, required this.theme, this.compact = false});
  @override
  Widget build(BuildContext context) => FairyCounter(
        icon: const Prop(kind: PropKind.star, size: 32),
        value: stars,
        theme: theme,
        compact: compact,
        semanticLabel: '$stars étoiles',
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
  Widget build(BuildContext context) => FairyPillButton(
        onTap: onTap,
        color: color,
        semanticLabel: label,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (leading != null) ...[leading!, const SizedBox(width: 10)],
          Flexible(
            child: Text(label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 23,
                  fontVariations: const [FontVariation('wght', 600)],
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  shadows: [Shadow(color: Fairy.dark(color, 0.3), offset: const Offset(0, 2))],
                )),
          ),
        ]),
      );
}
