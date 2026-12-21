// Gardiens des mondes (lot 07) : rigs livrés, tailles relatives, répliques.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royaume_kenza/core/story/scene_script.dart';
import 'package:royaume_kenza/core/story/story.dart';
import 'package:royaume_kenza/ui/graphics/asset_registry.dart';
import 'package:royaume_kenza/ui/graphics/gardiens/guardian_figure.dart';
import 'package:royaume_kenza/ui/graphics/rig/character_view.dart';
import 'package:royaume_kenza/ui/graphics/rig/rig_animator.dart';
import 'package:royaume_kenza/ui/graphics/rig/rig_def.dart';

void main() {
  tearDown(() => AssetRegistry.current.value = AssetRegistry.empty);

  testWidgets('chaque monde a un gardien ; ceux livrés sont à l’échelle de Kenza', (tester) async {
    final reg = await tester.runAsync(() => AssetRegistry.load(rootBundle));
    AssetRegistry.current.value = reg!;
    for (final w in storyWorlds) {
      expect(guardianArt.containsKey(w.id), isTrue, reason: w.id);
    }
    // Lots 07 et 07B du 18/12 : les 8 gardiens sont livrés.
    for (final w in storyWorlds) {
      final s = guardianSize(w.id, 300, registry: reg);
      expect(s, isNotNull, reason: w.id);
      expect(s!.height, closeTo(300 * guardianArt[w.id]!.scale, 0.01));
      expect(s.width, greaterThan(s.height * 0.3));
      expect(s.width, lessThan(s.height * 1.1));
    }
    // Chaque gardien a une bouche animée : tous parlent.
    for (final w in storyWorlds) {
      expect(guardianCanTalk(w.id, registry: reg), isTrue, reason: w.id);
    }
    for (final id in reg.ids.where((i) => i.startsWith('characters/gardiens/'))) {
      final g = id.split('/').last.split('_').first;
      final canvas = reg.rig('${g}_tq')!.canvas;
      final r = reg.find(id)!.canvasRect!;
      expect((Offset.zero & canvas).intersect(r), r, reason: id);
    }
  });

  testWidgets('salut : la main alterne deux phases, image par image (lot 07B D)', (tester) async {
    final reg = await tester.runAsync(() => AssetRegistry.load(rootBundle));
    for (final w in storyWorlds) {
      final g = guardianArt[w.id]!.rig;
      final rig = reg!.rig(g)!;
      expect(rig.slots['salut']!.images.keys, containsAll(['1', '2']), reason: g);
      expect(reg.has(rig.slots['salut']!.images['2']!), isTrue, reason: g);
      final anim = RigAnimator(rig, builtinClips);
      final seen = <String>{};
      for (var f = 0; f < 12; f++) {
        final p = anim.poseAt(f / 6 + 0.01, mood: CharacterMood.waving);
        expect(p.fades, isEmpty);
        seen.add(p.slots['salut']!);
      }
      expect(seen, {'1', '2'}, reason: g);
    }
  });

  testWidgets('le gardien salue sans fondu puis écoute', (tester) async {
    final reg = await tester.runAsync(() => AssetRegistry.load(rootBundle));
    AssetRegistry.current.value = reg!;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: GuardianFigure(world: 'gare', size: const Size(150, 280), fallback: (_) => const SizedBox()),
        ),
      ),
    );
    expect(find.byType(CharacterView), findsOneWidget);
    await tester.pump(GuardianFigure.greetDuration + const Duration(milliseconds: 100));
    expect(find.byType(CharacterView), findsOneWidget);
    // Un monde sans illustration garde le dessin de repli.
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: GuardianFigure(
          world: 'inconnu',
          size: const Size(10, 10),
          fallback: (_) => const SizedBox(key: ValueKey('repli')),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('repli')), findsOneWidget);
  });

  test('chaque gardien dit une phrase d’accueil à son arrivée', () {
    final lib = SceneLibrary.fromJsonString(File('assets/story/scenes.json').readAsStringSync());
    for (final w in storyWorlds) {
      final id = lib.ids.firstWhere((i) => lib.worldOfArrival(i) == w.id);
      final lines = lib.script(id)!.plans.expand((p) => p.lines).where((l) => l.who == 'gardien').toList();
      expect(lines, hasLength(1), reason: w.id);
      expect(lines.single.text, contains('Kenza'));
      expect(lines.single.text.contains('{'), isFalse);
    }
  });
}
