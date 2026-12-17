/// Compétences par domaine : statut, entraînement, preuves, actions parent.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_controller.dart';
import '../../../app/providers.dart';
import '../../../core/pedagogy/curriculum.dart';
import '../../../core/pedagogy/learner_model.dart';
import '../parents_common.dart';

enum _SkillAction { known, focus, disable, reset }

class SkillsSection extends ConsumerStatefulWidget {
  const SkillsSection({super.key});
  @override
  ConsumerState<SkillsSection> createState() => _SkillsSectionState();
}

class _SkillsSectionState extends ConsumerState<SkillsSection> {
  Domain? _domain;

  Future<void> _act(AppController app, Skill sk, _SkillAction a) async {
    final p = app.parent;
    switch (a) {
      case _SkillAction.known:
        app.markKnown(sk.id, !(app.model.skills[sk.id]?.parentMarkedKnown ?? false));
      case _SkillAction.focus:
        final f = {...p.focusSkills};
        if (!f.remove(sk.id)) f.add(sk.id);
        app.updateParent(p.copyWith(focusSkills: f));
      case _SkillAction.disable:
        final d = {...p.disabledSkills};
        if (!d.remove(sk.id)) d.add(sk.id);
        app.updateParent(p.copyWith(disabledSkills: d));
      case _SkillAction.reset:
        final ok = await confirmDialog(
          context,
          title: 'Réinitialiser « ${sk.label} » ?',
          message:
              'Les réponses, preuves de maîtrise et confusions de cette compétence seront effacées. '
              'L’historique des réponses reste consultable.',
          confirmLabel: 'Réinitialiser',
          destructive: true,
        );
        if (ok) app.resetSkill(sk.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    final rules = app.model.rules;
    final skills = app.curriculum.skills.values.where((s) => _domain == null || s.domain == _domain).toList()
      ..sort((a, b) {
        final d = a.domain.index.compareTo(b.domain.index);
        return d != 0 ? d : a.defaultOrder.compareTo(b.defaultOrder);
      });
    final header = <Widget>[
      InfoBanner(
        'Règle de maîtrise : une compétence est « Acquise » seulement après au moins ${rules.minEvidence} réussites '
        'au premier essai, sans indice ni aide, sur des contenus validés manuellement, dans au moins '
        '${rules.minMechanics} jeux différents et sur au moins ${rules.minSessions} séances, dont un pseudo-mot pour '
        'la lecture${rules.requirePseudoForReading ? '' : ' (désactivé)'}. Le pourcentage d’entraînement, lui, compte '
        'toutes les réponses et sert à adapter les exercices. Ce sont des estimations internes.',
        icon: Icons.rule,
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          ChoiceChip(
            label: const Text('Tous'),
            selected: _domain == null,
            onSelected: (_) => setState(() => _domain = null),
          ),
          for (final d in Domain.values)
            ChoiceChip(
              label: Text(domainLabels[d]!),
              selected: _domain == d,
              onSelected: (_) => setState(() => _domain = d),
            ),
        ],
      ),
      const SizedBox(height: 8),
    ];
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      itemCount: header.length + skills.length,
      itemBuilder: (context, i) {
        Widget child;
        if (i < header.length) {
          child = header[i];
        } else {
          final sk = skills[i - header.length];
          final st = app.model.skills[sk.id];
          final status = st == null ? SkillStatus.nonDecouvert : st.status(rules, isReading: sk.isReading);
          final known = st?.parentMarkedKnown ?? false;
          final focus = app.parent.focusSkills.contains(sk.id);
          final disabled = app.parent.disabledSkills.contains(sk.id);
          final first = i == header.length || skills[i - header.length - 1].domain != sk.domain;
          child = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (first) SectionTitle(domainLabels[sk.domain]!),
              Card(
                key: ValueKey('skill_${sk.id}'),
                child: ListTile(
                  title: Text(
                    sk.label,
                    style: disabled ? const TextStyle(decoration: TextDecoration.lineThrough) : null,
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StatusChip(skillStatusShort(status), skillStatusColor(status)),
                        Text('Niveau ${sk.level}'),
                        if (st == null || st.attempts == 0)
                          const Text('Pas encore de données')
                        else ...[
                          Text('Entraînement ${(st.practice * 100).round()} %'),
                          Text('${st.attempts} réponse(s)'),
                          Text('${st.evidence.length} preuve(s) validée(s)'),
                        ],
                        if (known) const StatusChip('Déjà connu', Color(0xFF00695C)),
                        if (focus) const StatusChip('Prioritaire', Color(0xFFAD1457)),
                        if (disabled) const StatusChip('Désactivée', Color(0xFF616161)),
                      ],
                    ),
                  ),
                  trailing: PopupMenuButton<_SkillAction>(
                    tooltip: 'Actions',
                    onSelected: (a) => _act(app, sk, a),
                    itemBuilder: (_) => [
                      CheckedPopupMenuItem(value: _SkillAction.known, checked: known, child: const Text('Déjà connu')),
                      CheckedPopupMenuItem(
                        value: _SkillAction.focus,
                        checked: focus,
                        child: const Text('À travailler en priorité'),
                      ),
                      CheckedPopupMenuItem(
                        value: _SkillAction.disable,
                        checked: disabled,
                        child: const Text('Désactiver'),
                      ),
                      const PopupMenuItem(value: _SkillAction.reset, child: Text('Réinitialiser…')),
                    ],
                  ),
                ),
              ),
            ],
          );
        }
        return Center(
          child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 900), child: child),
        );
      },
    );
  }
}
