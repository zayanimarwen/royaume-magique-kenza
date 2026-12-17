/// Validation des contenus : mots, pseudo-mots, syllabes, phrases, histoires.
///
/// Filtres (type, statut, recherche, anomalies), écoute de la prononciation,
/// validation / refus / correction / remplacement de l'audio, sélection
/// multiple et validation groupée. Seuls les contenus validés manuellement
/// comptent pour la maîtrise.
library;

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_controller.dart';
import '../../../app/providers.dart';
import '../../../core/pedagogy/content.dart';
import '../../../core/pedagogy/content_bank.dart';
import '../parents_common.dart';

enum _EntryAction { validate, refuse, correct, replaceAudio, removeAudio }

class ValidationSection extends ConsumerStatefulWidget {
  final String? initialQuery;
  const ValidationSection({super.key, this.initialQuery});
  @override
  ConsumerState<ValidationSection> createState() => _ValidationSectionState();
}

class _ValidationSectionState extends ConsumerState<ValidationSection> {
  ContentKind? _kind;
  ContentStatus? _status;
  bool _onlyAnomalies = false;
  late final TextEditingController _search = TextEditingController(text: widget.initialQuery ?? '');
  final Set<String> _selected = {};

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _play(AppController app, ReviewEntry e) {
    if (e.kind == ContentKind.pseudo && e.ipa != null && e.ipa!.isNotEmpty) {
      safeAudio(() => app.audio.say(['§ipa:${e.ipa}|${e.text}']));
    } else {
      safeAudio(() => app.audio.sayOne(e.audioText ?? e.text));
    }
  }

  Future<void> _validateIds(AppController app, List<String> ids, {required bool ask}) async {
    if (ids.isEmpty) return;
    if (ask) {
      final ok = await confirmDialog(
        context,
        title: 'Valider ${ids.length} élément(s) ?',
        message:
            '${ids.length} contenu(s) passeront au statut « Validé manuellement » et compteront pour la '
            'maîtrise. Ne validez que des contenus que vous avez vérifiés (orthographe, découpage, son).',
        confirmLabel: 'Valider ${ids.length} élément(s)',
      );
      if (!ok) return;
    }
    app.setContentStatus(ids, ContentStatus.valide);
    setState(() => _selected.removeAll(ids));
    if (mounted) showSnack(context, '${ids.length} élément(s) validé(s).');
  }

  Future<void> _refuse(AppController app, ReviewEntry e) async {
    final ctrl = TextEditingController(text: app.overrides[e.id]?.comment ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Refuser « ${e.text} »'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Le contenu passera « À corriger » et ne sera plus proposé à l’enfant.'),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              decoration: const InputDecoration(labelText: 'Commentaire (facultatif)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Refuser')),
        ],
      ),
    );
    final comment = ctrl.text.trim();
    ctrl.dispose();
    if (ok == true) {
      app.setContentStatus([e.id], ContentStatus.aCorriger, comment: comment.isEmpty ? null : comment);
    }
  }

  Future<void> _replaceAudio(AppController app, ReviewEntry e) async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['mp3', 'wav', 'm4a', 'ogg'],
        dialogTitle: 'Fichier audio pour « ${e.text} »',
      );
      if (files.isEmpty) return;
      final bytes = await files.first.readAsBytes();
      if (bytes.isEmpty) {
        if (mounted) showSnack(context, 'Le fichier choisi est vide.');
        return;
      }
      await app.setCustomAudio(e.id, bytes);
      if (mounted) showSnack(context, 'Audio personnalisé enregistré pour « ${e.text} ».');
    } catch (err) {
      if (mounted) showSnack(context, 'Import audio impossible : $err');
    }
  }

  Future<void> _onAction(AppController app, ReviewEntry e, _EntryAction a) async {
    switch (a) {
      case _EntryAction.validate:
        app.setContentStatus([e.id], ContentStatus.valide);
      case _EntryAction.refuse:
        await _refuse(app, e);
      case _EntryAction.correct:
        await showDialog<void>(
          context: context,
          builder: (_) => CorrectionDialog(app: app, entry: e),
        );
      case _EntryAction.replaceAudio:
        await _replaceAudio(app, e);
      case _EntryAction.removeAudio:
        await app.removeCustomAudio(e.id);
        if (mounted) showSnack(context, 'Audio personnalisé supprimé.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    final theme = Theme.of(context);
    final bank = app.bank;
    final entries = bank.reviewEntries();
    final anomalies = <String, List<ContentAnomaly>>{};
    for (final a in bank.anomalies) {
      (anomalies[a.itemId] ??= []).add(a);
    }
    final status = {for (final e in entries) e.id: bank.statusOf(e.id)};
    final counts = {for (final s in ContentStatus.values) s: 0};
    for (final s in status.values) {
      counts[s] = counts[s]! + 1;
    }
    final q = _search.text.trim().toLowerCase();
    final filtered = [
      for (final e in entries)
        if ((_kind == null || e.kind == _kind) &&
            (_status == null || status[e.id] == _status) &&
            (!_onlyAnomalies || anomalies.containsKey(e.id)) &&
            (q.isEmpty ||
                e.text.toLowerCase().contains(q) ||
                e.id.toLowerCase() == q ||
                (e.detail?.toLowerCase().contains(q) ?? false)))
          e,
    ];
    _selected.removeWhere((id) => !status.containsKey(id));
    final filteredIds = [for (final e in filtered) e.id];
    final allFilteredSelected = filtered.isNotEmpty && filteredIds.every(_selected.contains);

    final header = <Widget>[
      const InfoBanner(
        'Seuls les contenus validés manuellement comptent pour la maîtrise. Les contenus « Contrôlés '
        'automatiquement » sont proposés en jeu et servent à l’entraînement, mais ne prouvent pas un acquis. '
        'Les contenus « À vérifier » (anomalie bloquante) et « À corriger » ne sont pas proposés.',
        icon: Icons.verified_outlined,
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          ChoiceChip(
            key: const ValueKey('status_all'),
            label: Text('Tous : ${entries.length}'),
            selected: _status == null,
            onSelected: (_) => setState(() => _status = null),
          ),
          for (final s in ContentStatus.values)
            ChoiceChip(
              key: ValueKey('status_${s.name}'),
              avatar: CircleAvatar(backgroundColor: contentStatusColor(s), radius: 6),
              label: Text('${s.label} : ${counts[s]}'),
              selected: _status == s,
              onSelected: (_) => setState(() => _status = _status == s ? null : s),
            ),
        ],
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 280,
            child: TextField(
              key: const ValueKey('validation_search'),
              controller: _search,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Rechercher un texte…',
                isDense: true,
                border: const OutlineInputBorder(),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Effacer',
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(_search.clear),
                      ),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          DropdownButton<ContentKind?>(
            key: const ValueKey('validation_kind'),
            value: _kind,
            items: [
              const DropdownMenuItem(value: null, child: Text('Tous les types')),
              for (final k in ContentKind.values) DropdownMenuItem(value: k, child: Text(contentKindLabel(k))),
            ],
            onChanged: (k) => setState(() => _kind = k),
          ),
          FilterChip(
            key: const ValueKey('validation_anomalies'),
            label: Text('Avec anomalies (${anomalies.length})'),
            selected: _onlyAnomalies,
            onSelected: (v) => setState(() => _onlyAnomalies = v),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('${filtered.length} élément(s) affiché(s)', style: theme.textTheme.bodyMedium),
          TextButton.icon(
            onPressed: filtered.isEmpty
                ? null
                : () => setState(() {
                    if (allFilteredSelected) {
                      _selected.removeAll(filteredIds);
                    } else {
                      _selected.addAll(filteredIds);
                    }
                  }),
            icon: Icon(allFilteredSelected ? Icons.deselect : Icons.select_all),
            label: Text(
              allFilteredSelected ? 'Désélectionner les éléments affichés' : 'Sélectionner les éléments affichés',
            ),
          ),
          FilledButton.tonalIcon(
            key: const ValueKey('validate_filtered'),
            onPressed: filtered.isEmpty ? null : () => _validateIds(app, filteredIds, ask: true),
            icon: const Icon(Icons.done_all),
            label: Text('Valider tous les éléments filtrés (${filtered.length})'),
          ),
        ],
      ),
      const SizedBox(height: 8),
    ];

    final list = ListView.builder(
      key: const ValueKey('validation_list'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      itemCount: header.length + (filtered.isEmpty ? 1 : filtered.length),
      itemBuilder: (context, i) {
        Widget child;
        if (i < header.length) {
          child = header[i];
        } else if (filtered.isEmpty) {
          child = const NoData('Aucun contenu ne correspond aux filtres.');
        } else {
          final e = filtered[i - header.length];
          child = _EntryTile(
            entry: e,
            status: status[e.id]!,
            anomalies: anomalies[e.id] ?? const [],
            ov: app.overrides[e.id],
            selected: _selected.contains(e.id),
            onSelect: (v) => setState(() => v ? _selected.add(e.id) : _selected.remove(e.id)),
            onPlay: () => _play(app, e),
            onAction: (a) => _onAction(app, e, a),
          );
        }
        return Center(
          child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 960), child: child),
        );
      },
    );

    return Column(
      children: [
        if (_selected.isNotEmpty)
          Material(
            elevation: 2,
            color: theme.colorScheme.surfaceContainerHigh,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text('${_selected.length} élément(s) sélectionné(s)'),
                    TextButton(onPressed: () => setState(_selected.clear), child: const Text('Annuler')),
                    FilledButton.icon(
                      key: const ValueKey('validate_selection'),
                      onPressed: () => _validateIds(app, _selected.toList(), ask: _selected.length > 20),
                      icon: const Icon(Icons.check),
                      label: const Text('Valider la sélection'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Expanded(child: list),
      ],
    );
  }
}

class _EntryTile extends StatelessWidget {
  final ReviewEntry entry;
  final ContentStatus status;
  final List<ContentAnomaly> anomalies;
  final ContentOverride? ov;
  final bool selected;
  final ValueChanged<bool> onSelect;
  final VoidCallback onPlay;
  final ValueChanged<_EntryAction> onAction;

  const _EntryTile({
    required this.entry,
    required this.status,
    required this.anomalies,
    required this.ov,
    required this.selected,
    required this.onSelect,
    required this.onPlay,
    required this.onAction,
  });

  bool get _correctable =>
      entry.kind == ContentKind.word || entry.kind == ContentKind.pseudo || entry.kind == ContentKind.syllable;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasAudio = ov?.hasCustomAudio ?? false;
    return Card(
      key: ValueKey('entry_${entry.id}'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(key: ValueKey('select_${entry.id}'), value: selected, onChanged: (v) => onSelect(v ?? false)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(entry.text, style: theme.textTheme.titleMedium),
                      Text(contentKindLabel(entry.kind), style: theme.textTheme.bodySmall),
                      StatusChip(status.label, contentStatusColor(status)),
                      if (hasAudio) const StatusChip('Audio personnalisé', Color(0xFF00695C)),
                    ],
                  ),
                  if (entry.detail != null && entry.detail!.trim().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(entry.detail!, style: theme.textTheme.bodySmall),
                    ),
                  for (final a in anomalies)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            a.blocking ? Icons.error_outline : Icons.info_outline,
                            size: 16,
                            color: a.blocking ? theme.colorScheme.error : theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${a.blocking ? 'Bloquant' : 'Information'} : ${a.message}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: a.blocking ? theme.colorScheme.error : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (ov?.comment != null && ov!.comment!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text('Commentaire : ${ov!.comment}', style: theme.textTheme.bodySmall),
                    ),
                ],
              ),
            ),
            IconButton(
              key: ValueKey('play_${entry.id}'),
              tooltip: 'Écouter',
              icon: const Icon(Icons.volume_up_outlined),
              onPressed: onPlay,
            ),
            if (status != ContentStatus.valide)
              IconButton(
                key: ValueKey('validate_${entry.id}'),
                tooltip: 'Valider',
                icon: const Icon(Icons.check_circle_outline),
                onPressed: () => onAction(_EntryAction.validate),
              ),
            PopupMenuButton<_EntryAction>(
              key: ValueKey('menu_${entry.id}'),
              tooltip: 'Actions',
              onSelected: onAction,
              itemBuilder: (_) => [
                if (status != ContentStatus.valide)
                  const PopupMenuItem(value: _EntryAction.validate, child: Text('Valider')),
                if (status != ContentStatus.aCorriger)
                  const PopupMenuItem(value: _EntryAction.refuse, child: Text('Refuser (à corriger)…')),
                if (_correctable) const PopupMenuItem(value: _EntryAction.correct, child: Text('Corriger…')),
                const PopupMenuItem(value: _EntryAction.replaceAudio, child: Text('Remplacer l’audio…')),
                if (hasAudio)
                  const PopupMenuItem(value: _EntryAction.removeAudio, child: Text('Supprimer l’audio personnalisé')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Correction du texte et de la décomposition (unités séparées par « . »,
/// syllabes par « / »), avec contrôle immédiat.
class CorrectionDialog extends StatefulWidget {
  final AppController app;
  final ReviewEntry entry;
  const CorrectionDialog({super.key, required this.app, required this.entry});
  @override
  State<CorrectionDialog> createState() => _CorrectionDialogState();
}

class _CorrectionDialogState extends State<CorrectionDialog> {
  late final ReadingItem? _item = widget.app.bank.readingItem(widget.entry.id);
  late final TextEditingController _text = TextEditingController(text: _item?.text ?? widget.entry.text);
  late final TextEditingController _gpcs = TextEditingController(text: _item?.gpcs ?? '');
  String? _saveError;

  bool get _editGpcs => widget.entry.kind != ContentKind.syllable && _item != null;

  @override
  void dispose() {
    _text.dispose();
    _gpcs.dispose();
    super.dispose();
  }

  /// (erreur, avertissement, aperçu)
  (String?, String?, String?) _check() {
    if (!_editGpcs) return (null, null, null);
    try {
      final dec = Decomposition.parse(_gpcs.text.trim(), widget.app.curriculum);
      if (dec.units.isEmpty) return ('La décomposition est vide.', null, null);
      final letters = dec.units.map((u) => u.letters).join();
      final expected = _text.text.trim().toLowerCase().replaceAll(RegExp(r"[ '\-]"), '');
      final warn = letters == expected
          ? null
          : 'Les lettres « $letters » ne correspondent pas au texte « ${_text.text.trim()} ».';
      return (null, warn, 'Syllabes : ${dec.writtenSyllables.join(' - ')}');
    } on FormatException catch (e) {
      return (e.message, null, null);
    }
  }

  void _save() {
    final text = _text.text.trim();
    if (text.isEmpty) {
      setState(() => _saveError = 'Le texte ne peut pas être vide.');
      return;
    }
    final err = widget.app.correctContent(
      widget.entry.id,
      text: text == (_item?.text ?? widget.entry.text) ? null : text,
      gpcs: _editGpcs ? _gpcs.text.trim() : null,
    );
    if (err != null) {
      setState(() => _saveError = err);
      return;
    }
    Navigator.pop(context);
    showSnack(context, 'Correction enregistrée : le contenu repasse en « Contrôlé automatiquement ».');
  }

  void _insert(String token) {
    final t = _gpcs.text;
    final sep = t.isEmpty || t.endsWith('.') || t.endsWith('/') ? '' : '.';
    _gpcs.text = '$t$sep$token';
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (err, warn, preview) = _check();
    final units = widget.app.curriculum.units.values.toList();
    return AlertDialog(
      title: Text('Corriger « ${widget.entry.text} »'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                key: const ValueKey('correct_text'),
                controller: _text,
                decoration: const InputDecoration(labelText: 'Texte'),
                onChanged: (_) => setState(() => _saveError = null),
              ),
              if (_editGpcs) ...[
                const SizedBox(height: 12),
                TextField(
                  key: const ValueKey('correct_gpcs'),
                  controller: _gpcs,
                  decoration: InputDecoration(
                    labelText: 'Décomposition (unités séparées par « . », syllabes par « / »)',
                    errorText: err,
                    helperText: preview,
                    helperMaxLines: 2,
                    errorMaxLines: 3,
                  ),
                  onChanged: (_) => setState(() => _saveError = null),
                ),
                if (warn != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(warn, style: theme.textTheme.bodySmall?.copyWith(color: const Color(0xFFE65100))),
                  ),
                const SizedBox(height: 8),
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: Text('Unités autorisées (${units.length}) — toucher pour insérer'),
                  children: [
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        for (final u in units)
                          ActionChip(
                            visualDensity: VisualDensity.compact,
                            tooltip:
                                '${u.letters} — ${widget.app.curriculum.skills[u.skill]?.label ?? u.skill}'
                                '${u.type.name == 'silent' ? ' (muette)' : ''}',
                            label: Text(u.token),
                            onPressed: () => _insert(u.token),
                          ),
                      ],
                    ),
                  ],
                ),
              ] else
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('Pour les syllabes, seul le texte peut être corrigé.', style: theme.textTheme.bodySmall),
                ),
              if (_saveError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    _saveError!,
                    key: const ValueKey('correct_error'),
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
        FilledButton(key: const ValueKey('correct_save'), onPressed: _save, child: const Text('Enregistrer')),
      ],
    );
  }
}
