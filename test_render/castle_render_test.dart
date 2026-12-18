// Château illustré (lot 05) : contrôle visuel, hors suite de tests.
//   MODE=steps OUT=/tmp/chateau : une image par étape 0..12 (+ décorations)
//   MODE=video FIFO=/tmp/c.fifo W=960 H=640 : réparation pièce par pièce, 25 i/s
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royaume_kenza/ui/art/castle.dart';
import 'package:royaume_kenza/ui/graphics/asset_registry.dart';
import 'package:royaume_kenza/ui/graphics/graphic_image.dart';

const mode = String.fromEnvironment('MODE', defaultValue: 'steps');
const out = String.fromEnvironment('OUT', defaultValue: '/tmp/chateau');
const fifo = String.fromEnvironment('FIFO', defaultValue: '/tmp/c.fifo');
const vw = int.fromEnvironment('W', defaultValue: 960);
const vh = int.fromEnvironment('H', defaultValue: 640);
const deco = String.fromEnvironment('DECO');

class _Host extends StatelessWidget {
  const _Host({required this.parts, required this.decorations, required this.animate});
  final int parts;
  final Set<String> decorations;
  final bool animate;
  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: Stack(
      fit: StackFit.expand,
      children: [
        GraphicImage('games/foret_rimes/foret_rimes_fond', fit: BoxFit.cover, fallback: (_) => const SizedBox()),
        Padding(
          padding: const EdgeInsets.all(12),
          child: CastleView(restoredParts: parts, decorations: decorations, animate: animate),
        ),
      ],
    ),
  );
}

void main() {
  testWidgets('château', (tester) async {
    final reg = await tester.runAsync(() => AssetRegistry.load(rootBundle));
    AssetRegistry.current.value = reg!;
    await tester.runAsync(() => Future.wait([for (final id in reg.ids) reg.decode(id)]));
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

    final decos = deco.isEmpty ? <String>{} : deco.split(',').toSet();
    if (mode == 'steps') {
      Directory(out).createSync(recursive: true);
      for (var n = 0; n <= 12; n++) {
        await tester.pumpWidget(_Host(parts: n, decorations: decos, animate: false));
        for (var i = 0; i < 4; i++) {
          await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 60)));
          await tester.pump(const Duration(milliseconds: 50));
        }
        File('$out/etape_${n.toString().padLeft(2, '0')}.png').writeAsBytesSync(await grab(ui.ImageByteFormat.png));
      }
    } else {
      final sink = File(fifo).openSync(mode: FileMode.writeOnly);
      var frames = 0;
      Future<void> hold(double s) async {
        for (var i = 0; i < (s * 25).round(); i++) {
          if (i < 3) await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
          await tester.pump(const Duration(milliseconds: 40));
          sink.writeFromSync(await grab(ui.ImageByteFormat.rawRgba));
          frames++;
        }
      }

      for (var n = 0; n <= 12; n++) {
        await tester.pumpWidget(_Host(parts: n, decorations: decos, animate: true));
        await hold(n == 0 ? 1.5 : 2.2);
      }
      if (decos.isEmpty) {
        await tester.pumpWidget(_Host(parts: 12, decorations: castleDecorationKeys.toSet(), animate: true));
        await hold(4);
      }
      sink.closeSync();
      debugPrint('images : $frames');
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });
}
