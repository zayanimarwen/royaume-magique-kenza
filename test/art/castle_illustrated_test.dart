// Château illustré (lot 05) : calques visibles à chaque étape de réparation.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royaume_kenza/ui/art/castle.dart';
import 'package:royaume_kenza/ui/graphics/asset_registry.dart';

Set<String> _layers(WidgetTester tester) => {
  for (final e in find.byType(Positioned).evaluate())
    if (e.widget.key case ValueKey<String>(:final value) when value.startsWith('worlds/chateau/'))
      value.substring('worlds/chateau/chateau_'.length),
};

void main() {
  tearDown(() => AssetRegistry.current.value = AssetRegistry.empty);

  testWidgets('chaque étape : ruine restante, pièces réparées, rien hors de la toile', (tester) async {
    final reg = await tester.runAsync(() => AssetRegistry.load(rootBundle));
    AssetRegistry.current.value = reg!;
    expect(IllustratedCastle.available(), isTrue);
    for (final id in reg.ids.where((i) => i.startsWith('worlds/chateau/'))) {
      final r = reg.find(id)!.canvasRect!;
      expect(Offset.zero & IllustratedCastle.canvas, isA<Rect>().having((c) => c.intersect(r), 'inter', r), reason: id);
    }
    tester.view.physicalSize = const Size(768, 512);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (var n = 0; n <= castlePartCount; n++) {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: CastleView(restoredParts: n, decorations: const {}, animate: false),
        ),
      );
      final l = _layers(tester);
      for (final p in IllustratedCastle.ruinPieces) {
        expect(l.contains('ruine_${p.toString().padLeft(2, '0')}'), p > n, reason: 'étape $n, ruine $p');
      }
      for (var p = 1; p <= castlePartCount; p++) {
        expect(l.contains('partie_${IllustratedCastle.partNames[p - 1]}'), p <= n, reason: 'étape $n, pièce $p');
      }
      expect(l.contains('fontaine_endormie'), n < 11);
      expect(l, containsAll(['far', 'socle', 'near']));
      expect(tester.takeException(), isNull);
    }
  });

  test('décorations achetées : drapeaux seulement sur les toits, fontaine et arc-en-ciel tout de suite', () {
    expect(IllustratedCastle.flagsVisible(6, {'flags_hearts'}), isFalse);
    expect(IllustratedCastle.flagsVisible(7, {'flags_stars'}), isTrue);
    expect(IllustratedCastle.flagsVisible(9, {}), isFalse);
    expect(IllustratedCastle.fountainVisible(0, {'fountain'}), isTrue);
    expect(IllustratedCastle.rainbowVisible(3, {'rainbow'}), isTrue);
    expect(IllustratedCastle.rainbowVisible(11, {}), isFalse);
  });

  testWidgets('lot 05B : décorations illustrées, drapeaux à emblème à la place des drapeaux standard', (tester) async {
    final reg = await tester.runAsync(() => AssetRegistry.load(rootBundle));
    AssetRegistry.current.value = reg!;
    const all = {
      'flags_hearts', 'flags_stars', 'lanterns', 'flower_boxes', 'garland', 'balloons', //
      'topiary', 'pond_swans', 'statue_unicorn', 'fireworks',
    };
    for (final k in all) {
      expect(IllustratedCastle.hasDecoImage(k, reg), isTrue, reason: k);
    }
    // Toutes illustrées : plus rien de dessiné, sauf les mâts provisoires tant que les toits manquent.
    expect(IllustratedCastle.paintedDecorations(12, all, reg), isEmpty);
    expect(IllustratedCastle.paintedDecorations(5, all, reg), {'flags_hearts', 'flags_stars'});
    tester.view.physicalSize = const Size(768, 512);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<Set<String>> show(int n, Set<String> deco) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: CastleView(restoredParts: n, decorations: deco, animate: false),
        ),
      );
      return _layers(tester);
    }

    var l = await show(12, {'flags_hearts', 'flags_stars'});
    expect(l.contains('deco_drapeaux_coeurs'), isTrue);
    expect(l.contains('deco_drapeaux_etoiles'), isFalse);
    expect(l.contains('partie_10_drapeaux'), isFalse);
    l = await show(12, {'flags_stars'});
    expect(l.contains('deco_drapeaux_etoiles'), isTrue);
    expect(l.contains('partie_10_drapeaux'), isFalse);
    l = await show(4, all);
    expect(l.where((x) => x.startsWith('deco_drapeaux')), isEmpty);
    for (final x in [
      'lanternes',
      'jardinieres',
      'guirlande',
      'ballons',
      'buissons_tailles',
      'cygnes',
      'statue_licorne',
    ]) {
      expect(l.contains('deco_$x'), isTrue, reason: x);
    }
    expect(l.where((x) => x.startsWith('deco_feux_artifice_')).length, IllustratedCastle.fireworkBursts);
  });
}
