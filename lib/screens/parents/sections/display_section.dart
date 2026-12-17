/// Accessibilité et affichage : animations, syllabes colorées, taille du
/// texte, thème du royaume.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/themes.dart';
import '../parents_common.dart';

class DisplaySection extends ConsumerWidget {
  const DisplaySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    final p = app.parent;
    return SectionPage(
      children: [
        const SectionTitle('Accessibilité'),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                key: const ValueKey('reduce_motion'),
                title: const Text('Réduire les animations'),
                subtitle: const Text('Limite les mouvements et les effets à l’écran.'),
                value: p.reduceMotion,
                onChanged: (v) => app.updateParent(p.copyWith(reduceMotion: v)),
              ),
              SwitchListTile(
                key: const ValueKey('colored_syllables'),
                title: const Text('Syllabes colorées'),
                subtitle: const Text('Alterne les couleurs des syllabes pour aider le découpage pendant la lecture.'),
                value: p.coloredSyllables,
                onChanged: (v) => app.updateParent(p.copyWith(coloredSyllables: v)),
              ),
              ListTile(
                title: Text('Taille du texte : ${(p.textScale * 100).round()} %'),
                subtitle: Slider(
                  key: const ValueKey('text_scale'),
                  value: p.textScale.clamp(1.0, 1.4),
                  min: 1.0,
                  max: 1.4,
                  divisions: 4,
                  label: '${(p.textScale * 100).round()} %',
                  onChanged: (v) => app.updateParent(p.copyWith(textScale: double.parse(v.toStringAsFixed(2)))),
                ),
              ),
            ],
          ),
        ),
        const SectionTitle('Thème du royaume'),
        const Text('Les thèmes changent seulement le décor, les couleurs et la musique, jamais la progression.'),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              for (final t in kingdomThemes)
                ListTile(
                  key: ValueKey('theme_${t.id}'),
                  leading: Icon(
                    app.profile.themeId == t.id ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                    color: app.profile.themeId == t.id ? Theme.of(context).colorScheme.primary : null,
                  ),
                  title: Text(t.label),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final c in [t.primary, t.secondary, t.accent])
                        Container(
                          width: 18,
                          height: 18,
                          margin: const EdgeInsets.only(left: 4),
                          decoration: BoxDecoration(color: c, shape: BoxShape.circle),
                        ),
                    ],
                  ),
                  onTap: () => app.updateProfile(app.profile.copyWith(themeId: t.id)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
