// Rendu image par image d'un personnage illustré, pour contrôle visuel
// (hors de la suite de tests). Usage :
//   flutter test test_render/render_character_test.dart --dart-define=OUT=/tmp/frames --dart-define=WHO=luna
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royaume_kenza/ui/art/luna.dart';
import 'package:royaume_kenza/ui/art/princess.dart';
import 'package:royaume_kenza/ui/graphics/asset_registry.dart';
import 'package:royaume_kenza/ui/graphics/rig/character_view.dart';

const out = String.fromEnvironment('OUT', defaultValue: '/tmp/frames');
const who = String.fromEnvironment('WHO', defaultValue: 'luna');

void main() {
  testWidgets('rendu', (tester) async {
    final reg = (await tester.runAsync(() => AssetRegistry.load(rootBundle)))!;
    final rigId = who == 'luna' ? kLunaRig : kKenzaRig;
    final rig = reg.rig(rigId);
    expect(rig, isNotNull, reason: 'rig $rigId incomplet : ${reg.report.fallbacks}');
    await tester.runAsync(() => Future.wait(rig!.allImages.map(reg.decode)));
    AssetRegistry.current.value = reg;
    tester.view.physicalSize = const Size(480, 480);
    tester.view.devicePixelRatio = 1;
    final key = GlobalKey();
    final mood = ValueNotifier(LunaMood.idle);
    final talking = ValueNotifier(false);
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: const Color(0xFFEDE6FA),
        child: Center(
          child: RepaintBoundary(
            key: key,
            child: ColoredBox(
              color: const Color(0xFFEDE6FA),
              child: ValueListenableBuilder(
                valueListenable: mood,
                builder: (_, m, _) => ValueListenableBuilder(
                  valueListenable: talking,
                  builder: (_, t, _) => who == 'luna'
                      ? LunaWidget(size: 440, mood: m, talking: t)
                      : PrincessAvatar(size: 440, waving: t),
                ),
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
    expect(find.byType(CharacterView), findsOneWidget);
    Directory(out).createSync(recursive: true);
    // Script : repos 4 s, parole 4 s, joie 2 s, célébration 2 s, sommeil 2 s.
    final script = <(double, LunaMood, bool)>[
      (4, LunaMood.idle, false),
      (4, LunaMood.idle, true),
      (2, LunaMood.happy, false),
      (2.7, LunaMood.celebrating, false),
      (2, LunaMood.sleeping, false),
    ];
    var n = 0;
    for (final (secs, m, t) in script) {
      mood.value = m;
      talking.value = t;
      final frames = (secs * 25).round();
      for (var i = 0; i < frames; i++) {
        await tester.pump(const Duration(milliseconds: 40));
        final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final bytes = await tester.runAsync(() async {
          final img = await boundary.toImage();
          final data = await img.toByteData(format: ui.ImageByteFormat.png);
          return data!.buffer.asUint8List();
        });
        File('$out/f${(n++).toString().padLeft(4, '0')}.png').writeAsBytesSync(bytes!);
      }
    }
    tester.view.reset();
  });
}
