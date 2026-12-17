/// Confirmation avant de quitter l'application (bouton retour depuis
/// l'accueil). Grands boutons illustrés, lisibles sans savoir lire.
library;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Affiche la confirmation ; renvoie vrai si l'enfant (ou le parent) confirme.
Future<bool> confirmQuit(BuildContext context, {Color color = const Color(0xFFB49AEB)}) async {
  final ok = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => AlertDialog(
      key: const ValueKey('quit_dialog'),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      title: const Text('Tu veux quitter le royaume ?', textAlign: TextAlign.center),
      actionsAlignment: MainAxisAlignment.spaceEvenly,
      actions: [
        _BigChoice(
          key: const ValueKey('quit_stay'),
          icon: Icons.favorite_rounded,
          label: 'Je reste',
          color: const Color(0xFF63D9C6),
          onTap: () => Navigator.of(ctx).pop(false),
        ),
        _BigChoice(
          key: const ValueKey('quit_leave'),
          icon: Icons.nightlight_round,
          label: 'Quitter',
          color: color,
          onTap: () => Navigator.of(ctx).pop(true),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Ferme l'application (Android). Sans effet sur le Web.
Future<void> quitApp() => SystemNavigator.pop();

class _BigChoice extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _BigChoice({super.key, required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Container(
        width: 120,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(24)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: Colors.white),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    ),
  );
}
