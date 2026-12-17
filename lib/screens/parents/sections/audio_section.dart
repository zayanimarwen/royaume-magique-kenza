/// Audio et voix : volumes, voix de Luna, débit, microphone, prénom et
/// prononciation, nom du compagnon.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_controller.dart';
import '../../../app/providers.dart';
import '../../../core/settings/settings.dart';
import '../parents_common.dart';

const _preview = 'Bonjour Kenza ! Je suis Luna.';

class AudioSection extends ConsumerStatefulWidget {
  const AudioSection({super.key});
  @override
  ConsumerState<AudioSection> createState() => _AudioSectionState();
}

class _AudioSectionState extends ConsumerState<AudioSection> {
  late final AppController _app = ref.read(appProvider);
  late final TextEditingController _name = TextEditingController(text: _app.profile.childName);
  late final TextEditingController _pron = TextEditingController(text: _app.profile.namePronunciation);
  late final TextEditingController _companion = TextEditingController(text: _app.profile.companionName);

  @override
  void dispose() {
    _name.dispose();
    _pron.dispose();
    _companion.dispose();
    super.dispose();
  }

  /// Applique les réglages (l'objet est mis à jour immédiatement, même si
  /// l'application aux lecteurs audio prend du temps).
  void _set(AudioSettings s) {
    safeAudio(() => _app.updateAudio(s));
    setState(() {});
  }

  void _listen(String voiceId) {
    _set(_app.audioSettings.copyWith(voiceId: voiceId));
    safeAudio(() => _app.audio.sayOne(_preview));
  }

  void _saveProfile() {
    final name = _name.text.trim();
    final pron = _pron.text.trim();
    final comp = _companion.text.trim();
    if (name.isEmpty || comp.isEmpty) {
      showSnack(context, 'Le prénom et le nom du compagnon ne peuvent pas être vides.');
      return;
    }
    _app.updateProfile(
      _app.profile.copyWith(childName: name, namePronunciation: pron.isEmpty ? name : pron, companionName: comp),
    );
    showSnack(context, 'Profil enregistré.');
  }

  Widget _slider(
    String label,
    double value,
    ValueChanged<double> onChanged, {
    Key? key,
    double min = 0,
    double max = 1,
    int divisions = 20,
    String Function(double)? fmt,
  }) => ListTile(
    title: Text('$label : ${fmt?.call(value) ?? '${(value * 100).round()} %'}'),
    subtitle: Slider(
      key: key,
      value: value.clamp(min, max),
      min: min,
      max: max,
      divisions: divisions,
      onChanged: onChanged,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    final s = app.audioSettings;
    final theme = Theme.of(context);
    final voices = app.audio.voices;
    Widget voiceTile(String id, String title, String subtitle, {bool warn = false}) {
      final selected = s.voiceId == id;
      return ListTile(
        key: ValueKey('voice_$id'),
        leading: Icon(
          selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
          color: selected ? theme.colorScheme.primary : null,
        ),
        title: Text(title),
        subtitle: Text(subtitle, style: warn ? TextStyle(color: theme.colorScheme.error) : null),
        onTap: () => _set(s.copyWith(voiceId: id)),
        trailing: TextButton.icon(
          onPressed: () => _listen(id),
          icon: const Icon(Icons.play_arrow),
          label: const Text('Écouter'),
        ),
      );
    }

    return SectionPage(
      children: [
        const SectionTitle('Sons'),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                key: const ValueKey('audio_master'),
                title: const Text('Son général'),
                value: s.masterOn,
                onChanged: (v) => _set(s.copyWith(masterOn: v)),
              ),
              SwitchListTile(
                key: const ValueKey('audio_voice'),
                title: const Text('Voix de Luna'),
                value: s.voiceOn,
                onChanged: (v) => _set(s.copyWith(voiceOn: v)),
              ),
              SwitchListTile(
                key: const ValueKey('audio_music'),
                title: const Text('Musique'),
                value: s.musicOn,
                onChanged: (v) => _set(s.copyWith(musicOn: v)),
              ),
              SwitchListTile(
                key: const ValueKey('audio_sfx'),
                title: const Text('Effets sonores'),
                value: s.sfxOn,
                onChanged: (v) => _set(s.copyWith(sfxOn: v)),
              ),
              SwitchListTile(
                key: const ValueKey('audio_enc'),
                title: const Text('Encouragements'),
                value: s.encouragementsOn,
                onChanged: (v) => _set(s.copyWith(encouragementsOn: v)),
              ),
              SwitchListTile(
                key: const ValueKey('audio_auto'),
                title: const Text('Lire automatiquement les consignes'),
                value: s.autoReadQuestions,
                onChanged: (v) => _set(s.copyWith(autoReadQuestions: v)),
              ),
            ],
          ),
        ),
        const SectionTitle('Volumes et débit'),
        Card(
          child: Column(
            children: [
              _slider(
                'Volume général',
                s.masterVolume,
                (v) => _set(s.copyWith(masterVolume: v)),
                key: const ValueKey('vol_master'),
              ),
              _slider('Volume de la voix', s.voiceVolume, (v) => _set(s.copyWith(voiceVolume: v))),
              _slider('Volume de la musique', s.musicVolume, (v) => _set(s.copyWith(musicVolume: v))),
              _slider('Volume des effets', s.sfxVolume, (v) => _set(s.copyWith(sfxVolume: v))),
              _slider(
                'Débit de parole',
                s.speechRate,
                (v) => _set(s.copyWith(speechRate: v)),
                min: 0.6,
                max: 1.4,
                divisions: 8,
                fmt: (v) => '× ${v.toStringAsFixed(1)}',
              ),
            ],
          ),
        ),
        const SectionTitle('Voix de Luna'),
        Card(
          child: Column(
            children: [
              if (voices.isEmpty) const ListTile(title: Text('Aucune voix embarquée chargée sur cet appareil.')),
              for (final v in voices)
                voiceTile(
                  v.id,
                  v.label,
                  v.id == 'gilles'
                      ? 'Licence : ${v.license} — déconseillée : voyelles nasales mal prononcées'
                      : 'Licence : ${v.license}${v.reference ? ' — voix de référence pour les sons isolés' : ''}',
                  warn: v.id == 'gilles',
                ),
              voiceTile(
                'system',
                'Voix du système',
                'Synthèse vocale de l’appareil (qualité variable). Les sons isolés gardent la voix de référence.',
              ),
              if (s.voiceId == 'system')
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: app.audio.systemVoices.isEmpty
                      ? const Text('Aucune voix française du système détectée : la voix par défaut sera utilisée.')
                      : DropdownButton<String?>(
                          isExpanded: true,
                          value: app.audio.systemVoices.any((v) => v['name'] == s.systemVoiceName)
                              ? s.systemVoiceName
                              : null,
                          hint: const Text('Voix par défaut du système'),
                          items: [
                            for (final v in app.audio.systemVoices)
                              DropdownMenuItem(value: v['name'], child: Text('${v['name']} (${v['locale']})')),
                          ],
                          onChanged: (name) {
                            if (name == null) return;
                            _set(s.copyWith(systemVoiceName: name));
                            safeAudio(() => app.audio.sayOne(_preview));
                          },
                        ),
                ),
            ],
          ),
        ),
        const SectionTitle('Microphone'),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                key: const ValueKey('audio_mic'),
                title: const Text('Commandes vocales'),
                subtitle: const Text(
                  'L’enfant peut répondre à voix haute parmi quelques mots attendus (« oui », « encore », les choix '
                  'affichés). La voix n’est jamais utilisée pour noter la lecture, rien n’est enregistré ni conservé. '
                  'Sur Android, la reconnaissance se fait sur l’appareil quand le système le permet.',
                ),
                value: s.microphoneOn,
                onChanged: (v) => _set(s.copyWith(microphoneOn: v)),
              ),
              if (kIsWeb)
                SwitchListTile(
                  key: const ValueKey('audio_cloud'),
                  title: const Text('Autoriser la reconnaissance vocale du navigateur'),
                  subtitle: Text(
                    'Attention : selon le navigateur (par exemple Chrome), l’audio du microphone peut être envoyé à un '
                    'serveur externe pour être reconnu. Laissez désactivé si vous ne le souhaitez pas.',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                  value: s.allowCloudSpeech,
                  onChanged: (v) => _set(s.copyWith(allowCloudSpeech: v)),
                ),
            ],
          ),
        ),
        const SectionTitle('Prénom et compagnon'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Prénom de l’enfant'),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _pron,
                        decoration: const InputDecoration(
                          labelText: 'Prononciation du prénom',
                          helperText: 'Écrivez le prénom comme il doit être dit (ex. « Kénza »).',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton.icon(
                      onPressed: () {
                        final pron = _pron.text.trim().isEmpty ? _name.text.trim() : _pron.text.trim();
                        safeAudio(() => app.audio.sayOne('Bonjour $pron !'));
                      },
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Tester'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _companion,
                  decoration: const InputDecoration(labelText: 'Nom du compagnon'),
                ),
                const SizedBox(height: 12),
                FilledButton(onPressed: _saveProfile, child: const Text('Enregistrer')),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
