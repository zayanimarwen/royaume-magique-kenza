/// Sauvegarde et données : export / restauration JSON, suppression totale,
/// résumé de confidentialité.
library;

import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../parents_common.dart';

class DataSection extends ConsumerStatefulWidget {
  const DataSection({super.key});
  @override
  ConsumerState<DataSection> createState() => _DataSectionState();
}

class _DataSectionState extends ConsumerState<DataSection> {
  bool _busy = false;

  Future<void> _export() async {
    final app = ref.read(appProvider);
    await app.save();
    final bytes = Uint8List.fromList(utf8.encode(app.exportJson()));
    final n = DateTime.now();
    final stamp = '${n.year}${n.month.toString().padLeft(2, '0')}${n.day.toString().padLeft(2, '0')}';
    if (mounted) await shareFile(context, bytes, 'sauvegarde_royaume_kenza_$stamp.json', 'application/json');
  }

  Future<void> _restore() async {
    final app = ref.read(appProvider);
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['json'],
        dialogTitle: 'Choisir une sauvegarde',
      );
      if (files.isEmpty || !mounted) return;
      final raw = utf8.decode(await files.first.readAsBytes(), allowMalformed: true);
      if (!mounted) return;
      final ok = await confirmDialog(context,
          title: 'Restaurer cette sauvegarde ?',
          message: 'Les données actuelles (progression, réglages, validations, récompenses) seront remplacées '
              'par celles du fichier « ${files.first.name} ».',
          confirmLabel: 'Restaurer',
          destructive: true);
      if (!ok) return;
      setState(() => _busy = true);
      await app.importJson(raw);
      if (mounted) showSnack(context, 'Sauvegarde restaurée.');
    } catch (e) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Restauration impossible'),
          content: Text(e is FormatException ? e.message : '$e'),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _wipe() async {
    final app = ref.read(appProvider);
    final first = await confirmDialog(context,
        title: 'Supprimer toutes les données ?',
        message: 'Progression, historique, réglages, code parent, validations des contenus, audios personnalisés '
            'et récompenses seront effacés de cet appareil. Pensez à exporter une sauvegarde avant.',
        confirmLabel: 'Continuer',
        destructive: true);
    if (!first || !mounted) return;
    final second = await confirmDialog(context,
        title: 'Confirmation définitive',
        message: 'Cette action est irréversible. Supprimer définitivement toutes les données ?',
        confirmLabel: 'Tout supprimer',
        destructive: true);
    if (!second || !mounted) return;
    setState(() => _busy = true);
    await app.wipeAll();
    ParentAccess.revoke();
    if (mounted) context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    return SectionPage(children: [
      const SectionTitle('Sauvegarde'),
      Card(
        child: Column(children: [
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: const Text('Exporter une sauvegarde complète'),
            subtitle: Text('Fichier JSON : progression (${app.model.history.length} réponses), réglages, '
                'validations, récompenses, audios personnalisés.'),
            onTap: _busy ? null : _export,
          ),
          ListTile(
            leading: const Icon(Icons.upload_outlined),
            title: const Text('Restaurer une sauvegarde'),
            subtitle: const Text('Remplace les données de cet appareil par celles d’un fichier exporté.'),
            onTap: _busy ? null : _restore,
          ),
        ]),
      ),
      if (kIsWeb)
        const InfoBanner(
          'Sur le web, les données sont conservées par le navigateur, qui peut les effacer (nettoyage, navigation '
          'privée, manque d’espace). Exportez régulièrement une sauvegarde.',
          warning: true,
        ),
      const SectionTitle('Confidentialité'),
      const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('• Aucun compte, aucune inscription.'),
            Text('• Aucune connexion réseau nécessaire : tout fonctionne hors ligne.'),
            Text('• Aucune publicité, aucun achat, aucun traceur ni statistique d’usage.'),
            Text('• La voix de l’enfant n’est jamais enregistrée ni conservée.'),
            Text('• Toutes les données restent sur cet appareil ; elles n’en sortent que par un export que vous faites.'),
            Text('• Sur le web, le navigateur peut effacer les données : exportez régulièrement.'),
          ]),
        ),
      ),
      const SectionTitle('Suppression'),
      Card(
        child: ListTile(
          key: const ValueKey('wipe_all'),
          leading: Icon(Icons.delete_forever_outlined, color: Theme.of(context).colorScheme.error),
          title: Text('Supprimer toutes les données', style: TextStyle(color: Theme.of(context).colorScheme.error)),
          subtitle: const Text('Double confirmation demandée.'),
          onTap: _busy ? null : _wipe,
        ),
      ),
    ]);
  }
}
