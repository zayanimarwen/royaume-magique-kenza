import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/ui/art/castle.dart';
import 'package:royaume_kenza/ui/art/luna.dart';
import 'package:royaume_kenza/ui/art/princess.dart';
import 'package:royaume_kenza/ui/art/props.dart';
import 'package:royaume_kenza/ui/art/scenery.dart';
import 'package:royaume_kenza/ui/art/shapes.dart';

Future<void> _pump(WidgetTester tester, Widget child, {Size box = const Size(400, 300)}) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: SizedBox(width: box.width, height: box.height, child: child),
      ),
    ),
  );
  // Advance the ambient animations a little (they repeat, so never settle).
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 1700));
  expect(tester.takeException(), isNull);
}

void main() {
  group('Luna', () {
    for (final mood in LunaMood.values) {
      testWidgets('mood ${mood.name}', (tester) async {
        await _pump(tester, LunaWidget(mood: mood, size: 200, talking: mood == LunaMood.talking));
        expect(find.byType(LunaWidget), findsOneWidget);
      });
      testWidgets('mood ${mood.name} reduceMotion', (tester) async {
        await _pump(tester, LunaWidget(mood: mood, size: 120, reduceMotion: true, talking: true));
      });
    }
    for (final acc in LunaAccessory.values) {
      testWidgets('accessory ${acc.name}', (tester) async {
        await _pump(tester, LunaWidget(look: const LunaLook().copyWith(accessory: acc), size: 160));
      });
    }
    testWidgets('presets + switching mood', (tester) async {
      for (final look in LunaLook.presets) {
        await _pump(tester, LunaWidget(look: look, mood: LunaMood.happy));
      }
      await _pump(tester, const LunaWidget(mood: LunaMood.sleeping, reduceMotion: true));
      await _pump(tester, const LunaWidget(mood: LunaMood.celebrating));
    });
  });

  group('Princess', () {
    testWidgets('all hair / crown / wand combos', (tester) async {
      for (final hair in HairStyle.values) {
        for (final crown in CrownStyle.values) {
          final wand = WandStyle.values[(hair.index + crown.index) % WandStyle.values.length];
          await _pump(
            tester,
            PrincessAvatar(
              size: 280,
              waving: crown.index.isOdd,
              look: AvatarLook(
                hairStyle: hair,
                crown: crown,
                wand: wand,
                skin: AvatarLook.skinPresets[hair.index % AvatarLook.skinPresets.length],
                hair: AvatarLook.hairPresets[crown.index % AvatarLook.hairPresets.length],
                dress: AvatarLook.dressPresets[hair.index],
              ),
            ),
          );
        }
      }
    });
    testWidgets('static (animate: false)', (tester) async {
      await _pump(tester, const PrincessAvatar(animate: false, waving: true));
    });
  });

  group('Castle', () {
    for (final parts in [0, 1, 3, 5, 6, 9, 12]) {
      testWidgets('restored $parts with all decorations', (tester) async {
        await _pump(
          tester,
          CastleView(restoredParts: parts, decorations: castleDecorationKeys.toSet(), palette: CastlePalette.pink),
          box: const Size(800, 600),
        );
      });
      testWidgets('restored $parts without decorations', (tester) async {
        await _pump(
          tester,
          CastleView(restoredParts: parts, decorations: const {}, palette: CastlePalette.sea, animate: false),
        );
      });
    }
    test('labels', () {
      for (final k in castleDecorationKeys) {
        expect(castleDecorationLabels[k], isNotNull);
      }
      expect(castlePartLabels.length, castlePartCount);
    });
  });

  group('Scenery', () {
    for (final kind in SceneKind.values) {
      testWidgets('scene ${kind.name}', (tester) async {
        await _pump(
          tester,
          SceneryBackground(
            kind: kind,
            sky: SceneryBackground.defaultSky(kind),
            ground: SceneryBackground.defaultGround(kind),
            child: const Center(child: SizedBox(width: 10, height: 10)),
          ),
          box: const Size(800, 480),
        );
      });
      testWidgets('scene ${kind.name} portrait, static', (tester) async {
        await _pump(tester, SceneryBackground.themed(kind: kind, animate: false), box: const Size(300, 640));
      });
    }
  });

  testWidgets('every PropKind', (tester) async {
    for (final kind in PropKind.values) {
      for (final size in [48.0, 160.0]) {
        await _pump(tester, Prop(kind: kind, size: size));
      }
      await _pump(tester, Prop(kind: kind, size: 96, color: const Color(0xFF6FD3CF)));
      expect(propLabels[kind], isNotNull);
    }
  });

  testWidgets('every GeoShape', (tester) async {
    for (final shape in GeoShape.values) {
      await _pump(tester, GeoShapeWidget(shape, const Color(0xFFB794F6), 120));
      await _pump(tester, GeoShapeWidget(shape, const Color(0xFFFF8FC0), 120, outlineOnly: true));
      final p = geoShapePath(shape, const Size(100, 100));
      expect(p.getBounds().isEmpty, isFalse);
      expect(geoShapeLabels[shape], isNotNull);
    }
  });
}
