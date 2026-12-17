/// Signalements d'exercices (depuis le jeu) : consultation, lien vers la
/// validation du contenu, « marquer comme traité ».
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../features/reports/progress_summary.dart';
import '../parents_common.dart';

class ReportsSection extends ConsumerWidget {
  final ValueChanged<String> onOpenItem;
  const ReportsSection({super.key, required this.onOpenItem});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    final reports = app.reports.reversed.toList();
    return SectionPage(
      children: [
        const InfoBanner(
          'Les exercices signalés pendant le jeu apparaissent ici. Le contenu concerné passe automatiquement '
          '« À corriger » et n’est plus proposé : corrigez-le ou validez-le dans « Validation des contenus », '
          'puis marquez le signalement comme traité.',
        ),
        const SizedBox(height: 8),
        if (reports.isEmpty) const NoData('Aucun signalement.'),
        for (final r in reports)
          () {
            final at = DateTime.tryParse('${r['at']}');
            final itemId = r['item'] as String?;
            final itemText = itemId == null
                ? null
                : app.bank.readingItem(itemId)?.text ??
                      app.bank.sentence(itemId)?.text ??
                      app.bank.story(itemId)?.title;
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(activityTitle('${r['activity']}'), style: Theme.of(context).textTheme.titleMedium),
                    if (at != null) Text(formatDateTime(at), style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 6),
                    Text('Consigne : ${r['prompt'] ?? ''}'),
                    if (itemId != null)
                      Text('Contenu : ${itemText ?? itemId} ($itemId) — statut ${app.bank.statusOf(itemId).label}'),
                    if (r['note'] != null) Text('Note : ${r['note']}'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        if (itemId != null)
                          OutlinedButton.icon(
                            onPressed: () => onOpenItem(itemId),
                            icon: const Icon(Icons.fact_check_outlined),
                            label: const Text('Voir dans la validation'),
                          ),
                        FilledButton.tonalIcon(
                          onPressed: () => app.resolveReport(r),
                          icon: const Icon(Icons.done),
                          label: const Text('Marquer comme traité'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }(),
      ],
    );
  }
}
