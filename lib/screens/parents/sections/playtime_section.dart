/// Temps de jeu : durée de séance, plafond strict, plafond quotidien, pauses.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/settings/settings.dart';
import '../../../features/reports/progress_summary.dart';
import '../parents_common.dart';

class PlaytimeSection extends ConsumerWidget {
  const PlaytimeSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    final p = app.parent;
    final summary = ProgressSummary(app.curriculum, app.model);
    return SectionPage(
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.today),
            title: Text('Temps joué aujourd’hui : ${formatDuration(app.playedToday)}'),
            subtitle: Text(
              app.model.sessions.isEmpty
                  ? 'Pas encore de données.'
                  : '7 derniers jours : ${formatDuration(summary.playedLast7Days)}'
                        '${app.dailyCapReached ? ' — plafond du jour atteint' : ''}',
            ),
          ),
        ),
        const SectionTitle('Durée d’une séance'),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final l in SessionLength.values)
              ChoiceChip(
                key: ValueKey('session_${l.name}'),
                label: Text(l.minutes == 0 ? 'Libre' : '${l.minutes} min'),
                selected: p.sessionLength == l,
                onSelected: (_) => app.updateParent(p.copyWith(sessionLength: l)),
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            p.sessionLength.minutes == 0
                ? 'Durée libre : Luna propose une pause toutes les ${p.breakReminderMinutes} minutes.'
                : 'À la fin de la séance, Luna propose une pause.',
          ),
        ),
        const SectionTitle('Limites'),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                key: const ValueKey('strict_cap'),
                title: const Text('Plafond strict'),
                subtitle: const Text(
                  'Quand le plafond quotidien est atteint, aucune nouvelle activité ne peut être lancée.',
                ),
                value: p.strictCap,
                onChanged: (v) => app.updateParent(p.copyWith(strictCap: v)),
              ),
              ListTile(
                title: Text(
                  p.dailyCapMinutes == 0
                      ? 'Plafond quotidien : aucun'
                      : 'Plafond quotidien : ${p.dailyCapMinutes} minutes',
                ),
                subtitle: Slider(
                  key: const ValueKey('daily_cap'),
                  value: p.dailyCapMinutes.clamp(0, 60).toDouble(),
                  min: 0,
                  max: 60,
                  divisions: 12,
                  label: p.dailyCapMinutes == 0 ? 'aucun' : '${p.dailyCapMinutes} min',
                  onChanged: (v) => app.updateParent(p.copyWith(dailyCapMinutes: v.round())),
                ),
              ),
              ListTile(
                title: Text('Rappel de pause en durée libre : toutes les ${p.breakReminderMinutes} minutes'),
                subtitle: Slider(
                  key: const ValueKey('break_reminder'),
                  value: p.breakReminderMinutes.clamp(5, 60).toDouble(),
                  min: 5,
                  max: 60,
                  divisions: 11,
                  label: '${p.breakReminderMinutes} min',
                  onChanged: (v) => app.updateParent(p.copyWith(breakReminderMinutes: v.round())),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
