// ignore_for_file: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
// Validation du lot 03B (hors suite de tests) : tour T0–T4 et bulle de
// Zakaria rendues par le vrai moteur.
//   MODE=towers OUT=/tmp/tours.png : les 5 étapes, fond clair et sombre.
//   MODE=bubble FIFO=… BG=0xFF… : vidéo 25 i/s (720×720 logiques ×1) de la
//   bulle : étapes, respiration, murmure (visèmes), bâillement, œil ouvert,
//   sourire, dissolution.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royaume_kenza/core/audio/audio_manager.dart';
import 'package:royaume_kenza/core/story/story.dart';
import 'package:royaume_kenza/ui/graphics/asset_registry.dart';
import 'package:royaume_kenza/ui/graphics/zakaria/crystal_bubble.dart';
import 'package:royaume_kenza/ui/graphics/zakaria/zakaria_tower.dart';

const mode = String.fromEnvironment('MODE', defaultValue: 'towers');
const out = String.fromEnvironment('OUT', defaultValue: '/tmp/tours.png');
const fifo = String.fromEnvironment('FIFO', defaultValue: '/tmp/bulle.fifo');
const bg = int.fromEnvironment('BG', defaultValue: 0xFFFFF5E3);
const size = int.fromEnvironment('SIZE', defaultValue: 720);

class _Ctl extends ChangeNotifier {
  TowerStage stage = TowerStage.t0;
  String? expression;
  bool talking = false;
  bool popped = false;
  String label = '';
  void set({TowerStage? s, String? e, bool? t, bool? p, String? l}) {
    stage = s ?? stage;
    expression = e ?? expression;
    talking = t ?? talking;
    popped = p ?? popped;
    label = l ?? label;
    notifyListeners();
  }
}

void main() {
  testWidgets('lot 03B $mode', (tester) async {
    final reg = await tester.runAsync(() => AssetRegistry.load(rootBundle));
    AssetRegistry.current.value = reg!;
    await tester.runAsync(() => Future.wait([for (final id in reg.ids) reg.decode(id)]));
    await tester.runAsync(() async {
      final l = FontLoader('Andika');
      l.addFont(Future.value(ByteData.sublistView(File('assets/fonts/Andika-Bold.ttf').readAsBytesSync())));
      await l.load();
    });
    final towers = mode == 'towers';
    final logical = towers ? const Size(1500, 900) : Size(size.toDouble(), size.toDouble());
    tester.view.physicalSize = logical;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final ctl = _Ctl();
    Widget app;
    if (towers) {
      app = Column(
        children: [
          for (final c in [const Color(0xFFFFF5E3), const Color(0xFF2B1F47)])
            Expanded(
              child: ColoredBox(
                color: c,
                child: Row(
                  children: [
                    for (final s in TowerStage.values)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: ZakariaTowerArt(stage: s, reduceMotion: true),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      );
    } else {
      app = ColoredBox(
        color: const Color(bg),
        child: ListenableBuilder(
          listenable: ctl,
          builder: (_, _) => Stack(
            children: [
              Center(
                child: CrystalBubble(
                  size: size * 0.92,
                  stage: ctl.stage,
                  expression: ctl.expression,
                  talking: ctl.talking,
                  popped: ctl.popped,
                ),
              ),
              Positioned(
                left: 12,
                top: 10,
                child: Text(
                  ctl.label,
                  style: TextStyle(
                    fontFamily: 'Andika',
                    fontSize: 26,
                    color: bg == 0xFFFFF5E3 ? const Color(0xFF39245D) : Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    await tester.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: app));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump(const Duration(milliseconds: 40));

    Future<Uint8List> grab(ui.ImageByteFormat f) async {
      final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
      return (await tester.runAsync(() async {
        final img = await layer.toImage(Offset.zero & logical);
        final d = await img.toByteData(format: f);
        img.dispose();
        return d!.buffer.asUint8List();
      }))!;
    }

    if (towers) {
      File(out).writeAsBytesSync(await grab(ui.ImageByteFormat.png));
      return;
    }
    final sink = File(fifo).openSync(mode: FileMode.writeOnly);
    Future<void> hold(double s, {String? track}) async {
      final n = (s * 25).round();
      final vt = track == null ? null : VisemeTrackPlayer(track);
      for (var i = 0; i < n; i++) {
        if (vt != null) AudioManager.viseme.value = vt.at(i * 40);
        await tester.pump(const Duration(milliseconds: 40));
        sink.writeFromSync(await grab(ui.ImageByteFormat.rawRgba));
      }
      if (vt != null) AudioManager.viseme.value = '';
    }

    const sweep = 'X0 M300 A500 X800 E1000 I1250 O1500 U1750 F2000 C2250 S2500 X2800';
    ctl.set(l: 'T0 : voile épais, respiration');
    await hold(4);
    for (final (s, n) in [(TowerStage.t1, 'T1'), (TowerStage.t2, 'T2'), (TowerStage.t3, 'T3')]) {
      ctl.set(s: s, l: '$n : la bulle s’éclaircit');
      await hold(2.5);
    }
    ctl.set(e: 'sommeil', l: 'Sommeil (yeux fermés)');
    await hold(2.5);
    ctl.set(t: true, l: 'Il parle en rêvant (visèmes)');
    await hold(3, track: sweep);
    ctl.set(t: false, e: 'sourire', l: 'Sourire');
    await hold(2);
    ctl.set(e: 'baille', l: 'Bâillement');
    await hold(2);
    ctl.set(e: 'oeil_ouvert', l: 'Un œil ouvert');
    await hold(2.5);
    ctl.set(p: true, l: 'Réveil : la bulle se dissout en lumières');
    await hold(3);
    sink.closeSync();
  });
}

/// Lecture d'une piste « X0 A120 … » (ms).
class VisemeTrackPlayer {
  VisemeTrackPlayer(String s) {
    for (final tok in s.split(' ')) {
      starts.add(int.parse(tok.substring(1)));
      codes.add(tok.substring(0, 1));
    }
  }
  final starts = <int>[];
  final codes = <String>[];
  String at(int ms) {
    var c = 'X';
    for (var i = 0; i < starts.length; i++) {
      if (starts[i] <= ms) c = codes[i];
    }
    return c;
  }
}
