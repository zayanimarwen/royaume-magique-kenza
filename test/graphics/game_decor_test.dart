// Décors illustrés des mini-jeux (lot 04) : fond qui couvre l'écran et
// décors latéraux collés aux bords, sur toutes les formes d'écran.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royaume_kenza/ui/design/world_backdrop.dart';
import 'package:royaume_kenza/ui/graphics/asset_registry.dart';

import 'graphics_engine_test.dart' show registryWith;

void main() {
  tearDown(() => AssetRegistry.current.value = AssetRegistry.empty);

  test('décors latéraux : toute la hauteur sur tablette, jamais plus de 38 % de la largeur', () {
    for (final s in const [Size(390, 844), Size(844, 390), Size(1280, 800), Size(800, 1280)]) {
      final d = sideDecorSize(s);
      expect(d.width, lessThanOrEqualTo(s.width * 0.38 + 0.01), reason: '$s');
      expect(d.height, lessThanOrEqualTo(s.height + 0.01), reason: '$s');
      expect(d.height, closeTo(d.width * 2, 0.01));
    }
    expect(sideDecorSize(const Size(1280, 800)).height, 800);
  });

  Future<void> pumpBackdrop(WidgetTester tester, AssetRegistry reg, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: WorldBackdrop(activityId: 'peche_lettres', animate: false, registry: reg, child: const SizedBox()),
      ),
    );
    await tester.pump();
  }

  for (final size in const [Size(390, 844), Size(844, 390), Size(1280, 800)]) {
    testWidgets('pêche aux lettres illustrée $size', (tester) async {
      final reg = registryWith([
        'games/peche_lettres/peche_lettres_fond',
        'games/peche_lettres/peche_lettres_decor_gauche',
        'games/peche_lettres/peche_lettres_decor_droite',
      ]);
      await pumpBackdrop(tester, reg, size);
      expect(tester.getRect(find.byKey(const ValueKey('decor_fond'))), Offset.zero & size);
      final side = sideDecorSize(size);
      final g = tester.getRect(find.byKey(const ValueKey('decor_decor_gauche')));
      final d = tester.getRect(find.byKey(const ValueKey('decor_decor_droite')));
      expect(g.bottomLeft, Offset(0, size.height));
      expect(d.bottomRight, Offset(size.width, size.height));
      expect(g.size, side);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('sans décor illustré : décor dessiné, aucun calque du lot 04', (tester) async {
    await pumpBackdrop(tester, registryWith(const []), const Size(390, 844));
    expect(find.byKey(const ValueKey('decor_fond')), findsNothing);
  });

  testWidgets('fond seul : pas de décor latéral fantôme', (tester) async {
    await pumpBackdrop(tester, registryWith(['games/peche_lettres/peche_lettres_fond']), const Size(390, 844));
    expect(find.byKey(const ValueKey('decor_fond')), findsOneWidget);
    expect(find.byKey(const ValueKey('decor_decor_gauche')), findsNothing);
  });
}
