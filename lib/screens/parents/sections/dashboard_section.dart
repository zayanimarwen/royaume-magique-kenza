/// Tableau de bord : progression réelle, temps de jeu, autonomie, confusions,
/// recommandations et décisions du moteur (« Pourquoi cet exercice ? »).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/pedagogy/curriculum.dart';
import '../../../core/pedagogy/learner_model.dart';
import '../../../features/reports/progress_summary.dart';
import '../parents_common.dart';

class DashboardSection extends ConsumerWidget {
  const DashboardSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    final summary = ProgressSummary(app.curriculum, app.model);
    final g = summary.global;
    final theme = Theme.of(context);
    final recos = app.engine.recommendations();
    final decisions = app.model.decisions.reversed.take(15).toList();
    final confusions = summary.confusions(limit: 8);

    Widget countRow(StatusCounts c) => Wrap(spacing: 8, runSpacing: 6, children: [
          for (final s in SkillStatus.values.reversed) StatusChip('${skillStatusShort(s)} : ${c[s]}', skillStatusColor(s)),
        ]);

    return SectionPage(children: [
      const InfoBanner(
        'Les niveaux affichés sont des estimations internes calculées à partir des réponses enregistrées '
        'sur cet appareil, et non des évaluations scolaires officielles.',
      ),
      if (!summary.hasData)
        const Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text('Pas encore de données : aucune activité n’a encore été jouée. '
                'Le tableau de bord se remplira au fil des séances.'),
          ),
        ),
      const SectionTitle('Progression globale'),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${g.started} compétence(s) rencontrée(s) sur ${g.total} au programme, '
                '${g[SkillStatus.acquis]} acquise(s).'),
            const SizedBox(height: 10),
            countRow(g),
          ]),
        ),
      ),
      const SectionTitle('Par domaine'),
      Card(
        child: Column(children: [
          for (final d in Domain.values)
            () {
              final c = summary.byDomain[d]!;
              final avg = summary.averagePractice(d);
              return ListTile(
                title: Text(domainLabels[d]!),
                subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const SizedBox(height: 4),
                  Text('Acquis ${c[SkillStatus.acquis]} · en cours ${c[SkillStatus.enCours]} · '
                      'à retravailler ${c[SkillStatus.aRevoir]} · découverte ${c[SkillStatus.decouverte]} · '
                      'pas encore ${c[SkillStatus.nonDecouvert]} (sur ${c.total})'),
                  const SizedBox(height: 6),
                  if (avg == null)
                    const Text('Pas encore de données.')
                  else
                    Row(children: [
                      Expanded(child: LinearProgressIndicator(value: avg, minHeight: 8)),
                      const SizedBox(width: 8),
                      Text('entraînement ${(avg * 100).round()} %'),
                    ]),
                ]),
              );
            }(),
        ]),
      ),
      const SectionTitle('Temps de jeu'),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: app.model.sessions.isEmpty
              ? const NoData()
              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Aujourd’hui : ${formatDuration(summary.playedToday)} — '
                      '7 derniers jours : ${formatDuration(summary.playedLast7Days)}'),
                  const SizedBox(height: 8),
                  () {
                    final days = summary.last7Days;
                    final max = days.fold<int>(1, (m, e) => e.$2.inSeconds > m ? e.$2.inSeconds : m);
                    return Column(children: [
                      for (final (d, t) in days)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(children: [
                            SizedBox(width: 64, child: Text('${d.day}/${d.month}')),
                            Expanded(child: LinearProgressIndicator(value: t.inSeconds / max, minHeight: 6)),
                            SizedBox(width: 90, child: Text(formatDuration(t), textAlign: TextAlign.end)),
                          ]),
                        ),
                    ]);
                  }(),
                ]),
        ),
      ),
      const SectionTitle('Réussites'),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: summary.totalAnswers == 0
              ? const NoData()
              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${summary.totalAnswers} réponse(s) enregistrée(s).'),
                  const SizedBox(height: 6),
                  Text('Réussites autonomes (premier essai, sans indice ni aide) : ${summary.autonomousSuccesses}'),
                  Text('Réussites avec aide ou après plusieurs essais : ${summary.helpedSuccesses}'),
                  Text('Pas encore réussies : ${summary.notYet}'),
                ]),
        ),
      ),
      const SectionTitle('Confusions fréquentes'),
      Card(
        child: confusions.isEmpty
            ? const Padding(padding: EdgeInsets.all(16), child: NoData('Aucune confusion enregistrée.'))
            : Column(children: [
                for (final c in confusions)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.compare_arrows),
                    title: Text('« ${c.labelA} » et « ${c.labelB} »'),
                    trailing: Text('${c.count} fois'),
                  ),
              ]),
      ),
      const SectionTitle('Recommandations'),
      Card(
        child: recos.isEmpty
            ? const Padding(padding: EdgeInsets.all(16), child: NoData('Pas de recommandation pour l’instant.'))
            : Column(children: [
                for (final r in recos)
                  ListTile(leading: const Icon(Icons.lightbulb_outline), title: Text(r)),
              ]),
      ),
      const SectionTitle('Pourquoi cet exercice ?'),
      Text('Les dernières décisions du moteur pédagogique, avec leur raison.', style: theme.textTheme.bodySmall),
      const SizedBox(height: 6),
      Card(
        child: decisions.isEmpty
            ? const Padding(padding: EdgeInsets.all(16), child: NoData())
            : Column(children: [
                for (final d in decisions)
                  ListTile(
                    dense: true,
                    title: Text('${activityTitle(d.activityId)} — ${app.curriculum.skills[d.skillId]?.label ?? d.skillId}'),
                    subtitle: Text('${formatDateTime(d.at)} · séance ${d.session}\n${d.reason}'),
                    isThreeLine: true,
                  ),
              ]),
      ),
    ]);
  }
}
