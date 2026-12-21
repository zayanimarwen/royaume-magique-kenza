// Captures de contrôle du lot 18 (mots illustrés), vrai moteur des mécaniques :
// planche des 33 mots à la taille d'un choix de jeu, puis deux exercices
// « dragon des sons » qui mêlent mots illustrés et pictogrammes OpenMoji.
//   flutter test test_render/word_pictures_render_test.dart   → /tmp/l18_*.png
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royaume_kenza/core/pedagogy/exercise.dart';
import 'package:royaume_kenza/games/mechanics/choice_mechanic.dart';
import 'package:royaume_kenza/ui/graphics/asset_registry.dart';
import 'package:royaume_kenza/ui/widgets/face_view.dart';

import '../test/mechanics/fake_bridge.dart';

Future<void> _fonts() async {
  final l = FontLoader('Andika');
  for (final f in ['assets/fonts/Andika-Regular.ttf', 'assets/fonts/Andika-Bold.ttf']) {
    l.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
  }
  await l.load();
}

ChoiceExercise _sound(String skill, String label, List<(String, bool)> pictures) => ChoiceExercise(
  prompt: 'Donne au dragon les images où tu entends « $label ».',
  skills: [skill],
  multiple: true,
  choices: [
    for (final (p, ok) in pictures)
      Choice(
        Face(picture: p),
        correct: ok,
        skill: skill,
      ),
  ],
);

/// Identifiants de mots à montrer sur la planche (séparés par des virgules) ; vide = tous.
const _only = String.fromEnvironment('ONLY');
const _tag = String.fromEnvironment('TAG', defaultValue: 'l18');

void main() {
  for (final size in [const Size(390, 844), const Size(1180, 820)]) {
    final tag = size.width < 600 ? 'tel' : 'tab';
    testWidgets('lot 18 $tag', (tester) async {
      await tester.runAsync(_fonts);
      final reg = await tester.runAsync(() => AssetRegistry.load(rootBundle));
      AssetRegistry.current.value = reg!;
      await tester.runAsync(
        () => Future.wait([
          for (final id in reg.ids)
            if (id.startsWith('words/') || id.startsWith('games/dragon')) reg.decode(id),
        ]),
      );
      Future<void> shot(String name) async {
        final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
        final bytes = await tester.runAsync(() async {
          final img = await layer.toImage(Offset.zero & size);
          final d = await img.toByteData(format: ui.ImageByteFormat.png);
          img.dispose();
          return d!.buffer.asUint8List();
        });
        File('/tmp/${_tag}_${tag}_$name.png').writeAsBytesSync(bytes!);
      }

      Future<void> wait(int ms) async {
        for (var t = 0; t < ms; t += 50) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
          await tester.pump(const Duration(milliseconds: 50));
        }
      }

      if (tag == 'tab') {
        final words = (jsonDecode(File('assets/content/words.json').readAsStringSync()) as List)
            .cast<Map>()
            .where((w) => (w['picture'] as String?)?.startsWith('w_') ?? false)
            .where((w) => _only.isEmpty || _only.split(',').contains(w['id']))
            .toList();
        await pumpMechanic(
          tester,
          ColoredBox(
            color: const Color(0xFFFFF5E3),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final w in words)
                  SizedBox(
                    width: 120,
                    child: Column(
                      children: [
                        WordPicture(w['picture'] as String, size: 96),
                        Text(w['text'] as String, style: const TextStyle(fontFamily: 'Andika', fontSize: 16)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          size,
        );
        await wait(300);
        await shot('planche');
      }

      // gn : araignée, agneau (illustrés) et montagne (OpenMoji) ; intrus : lynx, figue.
      var b = FakeBridge(
        _sound('gpc.gn', 'gn', [
          ('w_araignee', true),
          ('w_lynx', false),
          ('w_agneau', true),
          ('26F0', true),
          ('w_figue', false),
        ]),
        activityId: 'dragon_sons',
      );
      await pumpMechanic(tester, ChoiceMechanic(bridge: b), size);
      await wait(600);
      await shot('dragon_gn');

      // j : pyjama, jupe, jus (illustrés) ; intrus : chevalier, peigne.
      b = FakeBridge(
        _sound('gpc.j', 'j', [
          ('w_pyjama', true),
          ('w_chevalier', false),
          ('w_jupe', true),
          ('w_peigne', false),
          ('w_jus', true),
        ]),
        activityId: 'dragon_sons',
      );
      await pumpMechanic(tester, ChoiceMechanic(bridge: b), size);
      await wait(600);
      await shot('dragon_j');
    });
  }
}
