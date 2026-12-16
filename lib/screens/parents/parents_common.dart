/// Outils communs de l'espace parents : accès protégé, audio sans risque,
/// partage de fichiers, dialogues de confirmation, mise en page.
library;

import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/pedagogy/content.dart';
import '../../core/pedagogy/learner_model.dart';
import '../../games/activities.dart';

/// Accès à l'espace parents pour la session en cours de l'application.
/// Accordé par la porte (code + question), expire après 30 minutes.
class ParentAccess {
  static DateTime? _grantedAt;
  static const validity = Duration(minutes: 30);

  static bool get granted => _grantedAt != null && DateTime.now().difference(_grantedAt!) < validity;
  static void grant() => _grantedAt = DateTime.now();
  static void revoke() => _grantedAt = null;
}

/// Code parent stocké sous forme d'empreinte (jamais en clair).
String hashPin(String pin) => 'sha256:${sha256.convert(utf8.encode('royaume_kenza|pin|$pin'))}';

bool pinMatches(String stored, String entered) {
  if (stored.isEmpty) return false;
  if (stored.startsWith('sha256:')) return stored == hashPin(entered);
  return stored == entered; // ancien format éventuel
}

/// Lance un appel audio sans bloquer ni faire échouer l'interface.
void safeAudio(Future<void> Function() f) {
  try {
    unawaited(f().catchError((Object e) => debugPrint('Audio: $e')));
  } catch (e) {
    debugPrint('Audio: $e');
  }
}

String activityTitle(String id) => activityById(id)?.title ?? id;

void showSnack(BuildContext context, String text) {
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// Partage (ou téléchargement sur le web) d'un fichier généré.
Future<void> shareFile(BuildContext context, Uint8List bytes, String name, String mime) async {
  try {
    await SharePlus.instance.share(ShareParams(
      files: [XFile.fromData(bytes, mimeType: mime, name: name)],
      fileNameOverrides: [name],
      subject: name,
    ));
  } catch (e) {
    if (context.mounted) showSnack(context, 'Partage impossible : $e');
  }
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirmer',
  bool destructive = false,
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
        FilledButton(
          key: const ValueKey('confirm_ok'),
          style: destructive ? FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error) : null,
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return r ?? false;
}

/// Page de section : contenu centré, largeur limitée, défilement.
class SectionPage extends StatelessWidget {
  final List<Widget> children;
  final double maxWidth;
  const SectionPage({super.key, required this.children, this.maxWidth = 900});

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          for (final c in children)
            Center(child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: c)),
        ],
      );
}

class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionTitle(this.text, {super.key, this.trailing});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8),
        child: Row(children: [
          Expanded(child: Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
          ?trailing,
        ]),
      );
}

class InfoBanner extends StatelessWidget {
  final String text;
  final IconData icon;
  final bool warning;
  const InfoBanner(this.text, {super.key, this.icon = Icons.info_outline, this.warning = false});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      color: warning ? cs.errorContainer : cs.secondaryContainer,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: warning ? cs.onErrorContainer : cs.onSecondaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: TextStyle(color: warning ? cs.onErrorContainer : cs.onSecondaryContainer)),
          ),
        ]),
      ),
    );
  }
}

/// Message affiché quand aucune donnée n'est encore enregistrée.
class NoData extends StatelessWidget {
  final String text;
  const NoData([this.text = 'Pas encore de données.', Key? key]) : super(key: key);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(text, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
      );
}

String skillStatusShort(SkillStatus s) => switch (s) {
      SkillStatus.acquis => 'Acquis',
      SkillStatus.enCours => 'En cours',
      SkillStatus.aRevoir => 'À retravailler',
      SkillStatus.decouverte => 'Découverte',
      SkillStatus.nonDecouvert => 'Pas encore découvert',
    };

Color skillStatusColor(SkillStatus s) => switch (s) {
      SkillStatus.acquis => const Color(0xFF2E7D32),
      SkillStatus.enCours => const Color(0xFF1565C0),
      SkillStatus.aRevoir => const Color(0xFFE65100),
      SkillStatus.decouverte => const Color(0xFF6A1B9A),
      SkillStatus.nonDecouvert => const Color(0xFF757575),
    };

Color contentStatusColor(ContentStatus s) => switch (s) {
      ContentStatus.aVerifier => const Color(0xFFE65100),
      ContentStatus.controleAuto => const Color(0xFF1565C0),
      ContentStatus.valide => const Color(0xFF2E7D32),
      ContentStatus.aCorriger => const Color(0xFFC62828),
    };

String contentKindLabel(ContentKind k) => switch (k) {
      ContentKind.word => 'Mot',
      ContentKind.pseudo => 'Pseudo-mot',
      ContentKind.syllable => 'Syllabe',
      ContentKind.sentence => 'Phrase',
      ContentKind.story => 'Histoire',
    };

class StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  const StatusChip(this.label, this.color, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          border: Border.all(color: color.withValues(alpha: 0.6)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
      );
}
