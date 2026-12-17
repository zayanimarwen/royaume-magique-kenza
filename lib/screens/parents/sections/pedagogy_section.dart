/// Réglages pédagogiques : domaines, niveau, difficulté, ordre de lecture,
/// activités, lecture à voix haute validée par un adulte.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/pedagogy/curriculum.dart';
import '../../../games/activities.dart';
import '../parents_common.dart';

class PedagogySection extends ConsumerWidget {
  const PedagogySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    final p = app.parent;
    final order = app.curriculum.normalizeReadingOrder(p.readingOrder);
    final custom = p.readingOrder.isNotEmpty && order.join(',') != app.curriculum.defaultReadingOrder.join(',');
    final available = {for (final a in app.availableActivities) a.id};
    return SectionPage(
      children: [
        const SectionTitle('Domaines proposés'),
        Card(
          child: Column(
            children: [
              for (final d in Domain.values)
                SwitchListTile(
                  key: ValueKey('domain_${d.name}'),
                  title: Text(domainLabels[d]!),
                  value: p.enabledDomains.contains(d.name),
                  onChanged: (v) {
                    final s = {...p.enabledDomains};
                    v ? s.add(d.name) : s.remove(d.name);
                    app.updateParent(p.copyWith(enabledDomains: s));
                  },
                ),
            ],
          ),
        ),
        const SectionTitle('Niveau maximum'),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'GS', label: Text('GS')),
            ButtonSegment(value: 'CP', label: Text('CP')),
            ButtonSegment(value: 'CE1', label: Text('CE1')),
          ],
          selected: {p.maxLevel},
          onSelectionChanged: (s) => app.updateParent(p.copyWith(maxLevel: s.first)),
        ),
        const Padding(
          padding: EdgeInsets.only(top: 6),
          child: Text('Les notions d’un niveau supérieur ne sont jamais proposées.'),
        ),
        const SectionTitle('Difficulté'),
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: -1, label: Text('Plus facile')),
            ButtonSegment(value: 0, label: Text('Normale')),
            ButtonSegment(value: 1, label: Text('Plus difficile')),
          ],
          selected: {p.difficultyOffset},
          onSelectionChanged: (s) => app.updateParent(p.copyWith(difficultyOffset: s.first)),
        ),
        const Padding(
          padding: EdgeInsets.only(top: 6),
          child: Text('Ajuste la difficulté choisie automatiquement par le moteur (de 1 à 3).'),
        ),
        const SectionTitle('Lecture'),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.format_list_numbered),
                title: const Text('Ordre d’introduction des sons'),
                subtitle: Text(
                  custom
                      ? 'Ordre personnalisé — ${order.take(8).map((id) => app.curriculum.skills[id]?.shortLabel ?? id).join(', ')}…'
                      : 'Ordre recommandé (progression type CSEN) — '
                            '${order.take(8).map((id) => app.curriculum.skills[id]?.shortLabel ?? id).join(', ')}…',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => Theme(data: Theme.of(context), child: const ReadingOrderPage()),
                  ),
                ),
              ),
              SwitchListTile(
                key: const ValueKey('parent_read_aloud'),
                title: const Text('Lecture à voix haute validée par un adulte'),
                subtitle: const Text(
                  'Active les activités où l’enfant lit à voix haute et où un adulte indique '
                  'si la lecture est correcte. La reconnaissance vocale n’est jamais utilisée pour noter la lecture.',
                ),
                value: p.parentReadAloud,
                onChanged: (v) => app.updateParent(p.copyWith(parentReadAloud: v)),
              ),
            ],
          ),
        ),
        const SectionTitle('Activités'),
        const Text(
          'Désactivez une activité pour qu’elle ne soit plus proposée. « Bientôt disponible » : '
          'activée mais sans notion débloquée pour l’instant.',
        ),
        const SizedBox(height: 6),
        for (final d in Domain.values) ...[
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 4),
            child: Text(domainLabels[d]!, style: Theme.of(context).textTheme.labelLarge),
          ),
          Card(
            child: Column(
              children: [
                for (final a in activities.where((a) => a.domain == d))
                  SwitchListTile(
                    key: ValueKey('activity_${a.id}'),
                    title: Text(a.title),
                    subtitle: Text(
                      '${a.mechanic.label} — ${a.pedagogy}'
                      '${!p.disabledActivities.contains(a.id) && !available.contains(a.id) ? '\nBientôt disponible (aucune notion débloquée ou domaine désactivé).' : ''}',
                    ),
                    value: !p.disabledActivities.contains(a.id),
                    onChanged: (v) {
                      final s = {...p.disabledActivities};
                      v ? s.remove(a.id) : s.add(a.id);
                      app.updateParent(p.copyWith(disabledActivities: s));
                    },
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Éditeur de l'ordre des correspondances graphème-phonème.
class ReadingOrderPage extends ConsumerWidget {
  const ReadingOrderPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    final order = app.curriculum.normalizeReadingOrder(app.parent.readingOrder);
    final introduced = app.engine.introducedReading();
    return Scaffold(
      appBar: AppBar(title: const Text('Ordre des sons')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Faites glisser les sons pour changer l’ordre dans lequel ils seront introduits. '
                  'Les sons déjà découverts restent acquis ; le changement concerne les prochains.',
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  key: const ValueKey('reset_reading_order'),
                  onPressed: () => app.updateParent(app.parent.copyWith(readingOrder: const [])),
                  icon: const Icon(Icons.restore),
                  label: const Text('Rétablir l’ordre recommandé (CSEN)'),
                ),
              ],
            ),
          ),
          Expanded(
            child: ReorderableListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              itemCount: order.length,
              onReorderItem: (oldIndex, newIndex) {
                final l = [...order];
                l.insert(newIndex, l.removeAt(oldIndex));
                app.updateParent(app.parent.copyWith(readingOrder: l));
              },
              itemBuilder: (context, i) {
                final id = order[i];
                final sk = app.curriculum.skills[id];
                return ListTile(
                  key: ValueKey(id),
                  leading: CircleAvatar(child: Text('${i + 1}')),
                  title: Text(sk?.label ?? id),
                  subtitle: Text(
                    '${sk?.level ?? ''}${introduced.contains(id) ? ' · déjà introduit' : ''}'
                    '${(sk?.examples.isNotEmpty ?? false) ? ' · ex. ${sk!.examples.take(2).join(', ')}' : ''}',
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
