// Rendu image par image d'un personnage illustré, pour contrôle visuel
// (hors de la suite de tests). Usage :
//   flutter test test_render/render_character_test.dart --dart-define=OUT=/tmp/frames --dart-define=WHO=luna
// La parole est pilotée par la piste de visèmes TRACK (format
// « X0 S70 U273 … ») quand elle est donnée, sinon par l'enveloppe de volume
// d'une vraie réplique (voix Siwis, clé CLIP) : la vidéo peut ensuite être
// montée avec ce son.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royaume_kenza/core/audio/lipsync.dart';
import 'package:royaume_kenza/ui/art/luna.dart';
import 'package:royaume_kenza/ui/art/princess.dart';
import 'package:royaume_kenza/ui/graphics/asset_registry.dart';
import 'package:royaume_kenza/ui/graphics/rig/character_view.dart';
import 'package:royaume_kenza/ui/graphics/rig/rig_animator.dart';

const out = String.fromEnvironment('OUT', defaultValue: '/tmp/frames');
const who = String.fromEnvironment('WHO', defaultValue: 'luna');
const clip = String.fromEnvironment('CLIP', defaultValue: '65b4f165d891e318');
const tint = int.fromEnvironment('TINT', defaultValue: 0);
const trackSrc = String.fromEnvironment('TRACK');
// Suite d'humeurs « humeur:secondes,… » (remplace le scénario par défaut) ;
// « parole » = la réplique entière (« parole@happy » : en parlant, humeur donnée).
const scriptSrc = String.fromEnvironment('SCRIPT');
// Couleur du fond (ARGB) : contrôle des bords sur fond clair et sombre.
const bg = int.fromEnvironment('BG', defaultValue: 0xFFFFF5E3);
// Taille du rendu (côté du carré, px).
const side = int.fromEnvironment('SIZE', defaultValue: 520);
// Choix du profil « look.shoes=bottines;look.wings=fairy » (tenues).
const choicesSrc = String.fromEnvironment('CHOICES');

void main() {
  testWidgets('rendu', (tester) async {
    final reg = (await tester.runAsync(() => AssetRegistry.load(rootBundle)))!;
    final rigId = switch (who) {
      'luna' => kLunaRig,
      'zakaria' => 'zakaria_tq',
      _ => kKenzaRig,
    };
    final rig = reg.rig(rigId);
    expect(rig, isNotNull, reason: 'rig $rigId incomplet : ${reg.report.fallbacks}');
    await tester.runAsync(() => Future.wait(rig!.allImages.map(reg.decode)));
    AssetRegistry.current.value = reg;
    final env = (await tester.runAsync(() async {
      final j = jsonDecode(await rootBundle.loadString('assets/audio/tts/siwis/envelopes.json'));
      return (j['e'] as Map)[clip] as String;
    }))!;
    final size = side.toDouble();
    tester.view.physicalSize = Size(size + 40, size + 40);
    tester.view.devicePixelRatio = 1;
    final key = GlobalKey();
    final mood = ValueNotifier(CharacterMood.idle);
    final talking = ValueNotifier(false);
    final level = ValueNotifier<double>(-1);
    final viseme = ValueNotifier<String>('');
    final track = trackSrc.isEmpty ? null : VisemeTrack.parse(trackSrc);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ColoredBox(
          color: const Color(bg),
          child: Center(
            child: RepaintBoundary(
              key: key,
              child: Container(
                color: const Color(bg),
                width: size,
                height: size,
                alignment: Alignment.center,
                child: ValueListenableBuilder(
                  valueListenable: mood,
                  builder: (_, m, _) => ValueListenableBuilder(
                    valueListenable: talking,
                    builder: (_, t, _) => CharacterView(
                      rig: rigId,
                      width: who == 'luna' ? size : size * 0.667,
                      height: size,
                      mood: m,
                      talking: t,
                      mouthLevel: level,
                      viseme: viseme,
                      tints: {if (tint != 0) 'look.dress': Color(tint)},
                      choices: {
                        for (final c in choicesSrc.split(';'))
                          if (c.contains('=')) c.split('=')[0]: c.split('=')[1],
                      },
                      fallback: (_) => const SizedBox(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump();
    expect(find.byType(CharacterView), findsOneWidget);
    Directory(out).createSync(recursive: true);
    final talkSecs = (track != null ? track.end / 1000 : env.length * 0.04) + 0.4;
    // (durée, humeur, parole) : la parole dure le temps de la réplique.
    final custom = <(double, CharacterMood, bool)>[
      for (final part in scriptSrc.split(','))
        if (part.startsWith('parole'))
          (talkSecs, part.contains('@') ? CharacterMood.values.byName(part.split('@')[1]) : CharacterMood.idle, true)
        else if (part.contains(':'))
          (double.parse(part.split(':')[1]), CharacterMood.values.byName(part.split(':')[0]), false),
    ];
    final script = custom.isNotEmpty
        ? custom
        : <(double, CharacterMood, bool)>[
            (3, CharacterMood.idle, false),
            (talkSecs, CharacterMood.idle, true),
            if (who == 'zakaria') ...[
              (2.4, CharacterMood.waving, false),
              (2.7, CharacterMood.celebrating, false),
              (2.5, CharacterMood.dancing, false),
              (2, CharacterMood.thinking, false),
            ] else if (who == 'kenza') ...[
              (2.4, CharacterMood.waving, false),
              (2.7, CharacterMood.celebrating, false),
            ] else ...[
              (2, CharacterMood.happy, false),
              (2.7, CharacterMood.celebrating, false),
              (2, CharacterMood.dancing, false),
            ],
            (2.5, CharacterMood.sleeping, false),
          ];
    var n = 0;
    final log = StringBuffer();
    for (final (secs, m, t) in script) {
      mood.value = m;
      talking.value = t;
      log.writeln('${(n / 25).toStringAsFixed(2)} ${m.name}${t ? ' parole' : ''}');
      final frames = (secs * 25).round();
      for (var i = 0; i < frames; i++) {
        // 40 ms par image = une tranche d'enveloppe.
        if (track != null) {
          // Même avance que dans l'application (bouche 40 ms avant le son).
          viseme.value = t ? track.at(i * 40 + 40) : '';
        } else {
          level.value = !t ? -1 : (i < env.length ? (env.codeUnitAt(i) - 48) / 9 : 0);
        }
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
    File('$out/script.txt').writeAsStringSync(log.toString());
    debugPrint(log.toString());
    tester.view.reset();
  });
}
