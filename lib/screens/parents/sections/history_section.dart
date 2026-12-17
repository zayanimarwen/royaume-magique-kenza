/// Historique : réponses chronologiques (filtres domaine / jour) et séances.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_controller.dart';
import '../../../app/providers.dart';
import '../../../core/pedagogy/curriculum.dart';
import '../../../core/pedagogy/learner_model.dart';
import '../../../features/reports/progress_summary.dart';
import '../../../games/activities.dart';
import '../parents_common.dart';

class HistorySection extends ConsumerStatefulWidget {
  const HistorySection({super.key});
  @override
  ConsumerState<HistorySection> createState() => _HistorySectionState();
}

class _HistorySectionState extends ConsumerState<HistorySection> {
  bool _sessions = false;
  Domain? _domain;
  DateTime? _day;

  static DateTime _dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

  String? _itemText(AppController app, String? id) {
    if (id == null) return null;
    return app.bank.readingItem(id)?.text ?? app.bank.sentence(id)?.text ?? app.bank.story(id)?.title ?? id;
  }

  Widget _attemptTile(AppController app, Attempt a) {
    final item = _itemText(app, a.itemId);
    final skills = a.skills.map((k) => app.curriculum.skills[k]?.label ?? k).join(', ');
    final details = <String>[
      a.correct ? 'réussi' : 'pas encore réussi',
      a.firstTry ? 'premier essai' : 'après plusieurs essais',
      if (a.hints > 0) '${a.hints} indice(s)',
      if (a.assisted) 'avec aide',
      if (a.parentValidated) 'validé par un adulte (lecture à voix haute)',
      if (a.evaluative) 'contenu validé',
      if (a.speechUncertain) 'reconnaissance vocale incertaine (non comptée)',
      if (a.confusedWith != null) 'confondu avec « ${app.curriculum.skills[a.confusedWith]?.label ?? a.confusedWith} »',
    ];
    return Card(
      child: ListTile(
        leading: Icon(
          a.speechUncertain ? Icons.help_outline : (a.correct ? Icons.check_circle_outline : Icons.replay),
          color: a.correct ? const Color(0xFF2E7D32) : const Color(0xFFE65100),
        ),
        title: Text('${activityTitle(a.activityId)}${item == null ? '' : ' — « $item »'}'),
        subtitle: Text('${formatDateTime(a.at)} · séance ${a.session}\n$skills\n${details.join(' · ')}'),
        isThreeLine: true,
      ),
    );
  }

  Widget _sessionTile(SessionRecord s) => Card(
    child: ListTile(
      leading: const Icon(Icons.event_note),
      title: Text('Séance ${s.index} — ${formatDateTime(s.start)}'),
      subtitle: Text(
        'Durée ${formatDuration(s.duration)} · ${s.activities} activité(s) · ${s.stars} étoile(s) · '
        '${s.correct}/${s.answers} réponse(s) réussie(s)',
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    final days = <DateTime>{for (final a in app.model.history) _dayOf(a.at)}.toList()..sort((a, b) => b.compareTo(a));
    if (_day != null && !days.contains(_day)) _day = null;
    final attempts = [
      for (final a in app.model.history.reversed)
        if ((_domain == null || activityById(a.activityId)?.domain == _domain) &&
            (_day == null || _dayOf(a.at) == _day))
          a,
    ];
    final sessions = app.model.sessions.reversed.toList();

    final filters = Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('Réponses'), icon: Icon(Icons.list)),
            ButtonSegment(value: true, label: Text('Séances'), icon: Icon(Icons.event_note)),
          ],
          selected: {_sessions},
          onSelectionChanged: (s) => setState(() => _sessions = s.first),
        ),
        if (!_sessions) ...[
          DropdownButton<Domain?>(
            value: _domain,
            hint: const Text('Domaine'),
            items: [
              const DropdownMenuItem(value: null, child: Text('Tous les domaines')),
              for (final d in Domain.values) DropdownMenuItem(value: d, child: Text(domainLabels[d]!)),
            ],
            onChanged: (d) => setState(() => _domain = d),
          ),
          DropdownButton<DateTime?>(
            value: _day,
            items: [
              const DropdownMenuItem(value: null, child: Text('Tous les jours')),
              for (final d in days) DropdownMenuItem(value: d, child: Text(formatDate(d))),
            ],
            onChanged: (d) => setState(() => _day = d),
          ),
        ],
      ],
    );

    final count = _sessions ? sessions.length : attempts.length;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      itemCount: 2 + (count == 0 ? 1 : count),
      itemBuilder: (context, i) {
        Widget child;
        if (i == 0) {
          child = filters;
        } else if (i == 1) {
          child = Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              _sessions
                  ? '${sessions.length} séance(s) enregistrée(s), de la plus récente à la plus ancienne.'
                  : '${attempts.length} réponse(s), de la plus récente à la plus ancienne.',
            ),
          );
        } else if (count == 0) {
          child = const NoData();
        } else {
          child = _sessions ? _sessionTile(sessions[i - 2]) : _attemptTile(app, attempts[i - 2]);
        }
        return Center(
          child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 900), child: child),
        );
      },
    );
  }
}
