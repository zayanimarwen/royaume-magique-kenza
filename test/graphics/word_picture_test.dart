// Images des mots : l'illustration livrée passe avant l'OpenMoji.
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royaume_kenza/ui/graphics/asset_registry.dart';
import 'package:royaume_kenza/ui/graphics/graphic_image.dart';
import 'package:royaume_kenza/ui/widgets/face_view.dart';

import 'graphics_engine_test.dart' show registryWith;

void main() {
  tearDown(() => AssetRegistry.current.value = AssetRegistry.empty);

  Future<void> pump(WidgetTester tester, Widget w) async {
    await tester.pumpWidget(MaterialApp(home: Center(child: w)));
    await tester.pump();
  }

  testWidgets('code OpenMoji sans illustration : SVG', (tester) async {
    await pump(tester, WordPicture('1F999', registry: registryWith(const [])));
    expect(find.byType(SvgPicture), findsOneWidget);
    expect(find.byType(GraphicImage), findsNothing);
  });

  testWidgets('code OpenMoji illustré : l\'illustration remplace le SVG', (tester) async {
    await pump(tester, WordPicture('1F999', registry: registryWith(const ['words/1F999'])));
    expect(find.byType(SvgPicture), findsNothing);
    expect(find.byType(GraphicImage), findsOneWidget);
  });

  testWidgets('identifiant de mot : toujours une illustration, même taille', (tester) async {
    await pump(tester, WordPicture('w_jus', size: 80, registry: registryWith(const ['words/w_jus'])));
    expect(find.byType(SvgPicture), findsNothing);
    expect(tester.getSize(find.byType(GraphicImage)), const Size.square(80));
  });
}
