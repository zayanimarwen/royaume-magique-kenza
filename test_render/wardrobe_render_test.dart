// Rendu de contrôle de la garde-robe de Kenza (lot 08), hors de la suite de tests.
//   MODE=grid OUT=/tmp/w : planches de toutes les tenues (couronnes, ailes,
//     chaussures, baguettes × couleurs de robe), PNG.
//   MODE=video FIFO=/tmp/w.fifo W=960 H=640 : tenues successives, avec salut,
//     applaudissements, danse et parole (images RGBA brutes, 25 i/s).
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royaume_kenza/core/audio/audio_manager.dart';
import 'package:royaume_kenza/core/audio/lipsync.dart';
import 'package:royaume_kenza/ui/art/princess.dart';
import 'package:royaume_kenza/ui/graphics/asset_registry.dart';
import 'package:royaume_kenza/ui/graphics/graphic_image.dart';
import 'package:royaume_kenza/ui/graphics/rig/rig_animator.dart';

const mode = String.fromEnvironment('MODE', defaultValue: 'grid');
const out = String.fromEnvironment('OUT', defaultValue: '/tmp/garde_robe');
const fifo = String.fromEnvironment('FIFO', defaultValue: '/tmp/w.fifo');
const vw = int.fromEnvironment('W', defaultValue: 960);
const vh = int.fromEnvironment('H', defaultValue: 640);
// SET=coiffures : vidéo des 5 coiffures (penchée, parole, salut, bravo, danse).
const set = String.fromEnvironment('SET', defaultValue: 'tenues');

const _robes = [Color(0xFFFF9FCB), Color(0xFF4DD0E1), Color(0xFFFFD54F), Color(0xFF5C6BC0)];

class _Cell extends StatelessWidget {
  const _Cell({required this.look, required this.size, this.mood, this.talking = false, this.animate = false});
  final AvatarLook look;
  final double size;
  final CharacterMood? mood;
  final bool talking;
  final bool animate;
  @override
  Widget build(BuildContext context) =>
      PrincessAvatar(look: look, size: size, animate: animate, mood: mood ?? CharacterMood.idle, talking: talking);
}

class _Stage extends StatelessWidget {
  const _Stage({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: Stack(
      fit: StackFit.expand,
      children: [
        GraphicImage('games/memory_mots/memory_mots_fond', fit: BoxFit.cover, fallback: (_) => const SizedBox()),
        child,
      ],
    ),
  );
}

void main() {
  testWidgets('garde-robe', (tester) async {
    final reg = await tester.runAsync(() => AssetRegistry.load(rootBundle));
    AssetRegistry.current.value = reg!;
    await tester.runAsync(
      () => Future.wait([
        for (final id in reg.ids)
          if (id.startsWith('characters/kenza') || id.startsWith('games/memory_mots')) reg.decode(id),
      ]),
    );
    final logical = Size(vw.toDouble(), vh.toDouble());
    tester.view.physicalSize = logical;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<Uint8List> grab(ui.ImageByteFormat f) async {
      final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
      return (await tester.runAsync(() async {
        final img = await layer.toImage(Offset.zero & logical);
        final d = await img.toByteData(format: f);
        img.dispose();
        return d!.buffer.asUint8List();
      }))!;
    }

    Future<void> settle() async {
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
        await tester.pump(const Duration(milliseconds: 40));
      }
    }

    const base = AvatarLook();
    if (mode == 'grid') {
      Directory(out).createSync(recursive: true);
      final planches = <String, List<AvatarLook>>{
        'couronnes': [for (final c in CrownStyle.values) base.copyWith(crown: c)],
        'ailes': [for (final w in WingStyle.values) base.copyWith(wings: w, wand: WandStyle.heart)],
        'chaussures': [for (final s in ShoeStyle.values) base.copyWith(shoes: s)],
        'baguettes': [for (final w in WandStyle.values) base.copyWith(wand: w)],
        'coiffures': [for (final h in HairStyle.values) base.copyWith(hairStyle: h)],
        for (final h in HairStyle.values)
          'coiffure_${h.name}_couronnes': [
            for (var i = 0; i < CrownStyle.values.length; i++)
              base.copyWith(hairStyle: h, crown: CrownStyle.values[i], dress: _robes[i % _robes.length]),
          ],
        'robes_et_tenues': [
          for (var i = 0; i < _robes.length; i++)
            base.copyWith(
              dress: _robes[i],
              crown: CrownStyle.values[(i + 1) % CrownStyle.values.length],
              wings: WingStyle.values[(i + 1) % WingStyle.values.length],
              shoes: ShoeStyle.values[(i + 2) % ShoeStyle.values.length],
              wand: WandStyle.values[i],
            ),
        ],
      };
      for (final e in planches.entries) {
        final n = e.value.length;
        final cellW = vw / n;
        final h = (vh - 20).toDouble();
        await tester.pumpWidget(
          _Stage(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final l in e.value)
                  SizedBox(
                    width: cellW,
                    height: vh.toDouble(),
                    child: FittedBox(
                      child: _Cell(look: l, size: h),
                    ),
                  ),
              ],
            ),
          ),
        );
        await settle();
        File('$out/${e.key}.png').writeAsBytesSync(await grab(ui.ImageByteFormat.png));
      }
    } else {
      final vis = (await tester.runAsync(() async {
        final j = jsonDecode(await rootBundle.loadString('assets/audio/tts/siwis/visemes.json'));
        final v = (j['v'] as Map).values.cast<String>().where((s) => s.split(' ').length > 30).first;
        return VisemeTrack.parse(v);
      }))!;
      final sink = File(fifo).openSync(mode: FileMode.writeOnly);
      var frames = 0;
      Future<void> hold(AvatarLook l, CharacterMood m, double s, {bool talk = false}) async {
        await tester.pumpWidget(
          _Stage(
            child: Center(
              child: SizedBox(
                height: vh * 0.94,
                child: FittedBox(
                  child: _Cell(look: l, size: vh * 0.94, mood: m, talking: talk, animate: true),
                ),
              ),
            ),
          ),
        );
        for (var i = 0; i < (s * 25).round(); i++) {
          if (i < 3) await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
          AudioManager.viseme.value = talk ? vis.at(i * 40 + AudioManager.visemeLeadMs) : '';
          await tester.pump(const Duration(milliseconds: 40));
          sink.writeFromSync(await grab(ui.ImageByteFormat.rawRgba));
          frames++;
        }
      }

      if (set == 'coiffures') {
        for (var i = 0; i < HairStyle.values.length; i++) {
          final l = base.copyWith(
            hairStyle: HairStyle.values[i],
            crown: CrownStyle.values[(i + 1) % CrownStyle.values.length],
            dress: _robes[i % _robes.length],
          );
          await hold(l, CharacterMood.idle, 1.2);
          await hold(l, CharacterMood.thinking, 1.8);
          await hold(l, CharacterMood.encouraging, 1.4);
          await hold(l, CharacterMood.waving, 2.0);
          await hold(l, CharacterMood.celebrating, 2.0);
          await hold(l, CharacterMood.dancing, 2.0);
          await hold(l, CharacterMood.idle, 3.0, talk: true);
        }
        sink.closeSync();
        debugPrint('images : $frames');
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 2));
        return;
      }
      final looks = [
        base,
        base.copyWith(crown: CrownStyle.crown, wings: WingStyle.butterfly, shoes: ShoeStyle.ballerines),
        base.copyWith(
          dress: _robes[1],
          crown: CrownStyle.flowers,
          wings: WingStyle.fairy,
          shoes: ShoeStyle.cristal,
          wand: WandStyle.moon,
        ),
        base.copyWith(
          dress: _robes[3],
          crown: CrownStyle.star,
          wings: WingStyle.stars,
          shoes: ShoeStyle.bottines,
          wand: WandStyle.flower,
        ),
        base.copyWith(dress: _robes[2], crown: CrownStyle.none, shoes: ShoeStyle.bottines, wand: WandStyle.heart),
      ];
      for (final l in looks) {
        await hold(l, CharacterMood.idle, 1.6);
        await hold(l, CharacterMood.waving, 2.4);
        await hold(l, CharacterMood.celebrating, 2.6);
        await hold(l, CharacterMood.idle, vis.end / 1000 + 0.3, talk: true);
      }
      await hold(looks[1], CharacterMood.dancing, 3);
      await hold(looks[1], CharacterMood.sleeping, 2.5);
      sink.closeSync();
      debugPrint('images : $frames');
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });
}
