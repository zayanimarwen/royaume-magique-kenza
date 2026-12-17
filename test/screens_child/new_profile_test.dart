import 'package:flutter_test/flutter_test.dart';

import 'test_app.dart';

void main() {
  testWidgets('profil neuf : le panier et l’escalier des nombres sont ouverts dès le premier jour', (tester) async {
    final app = (await tester.runAsync(makeApp))!;
    final open = app.availableActivities.map((a) => a.id).toSet();
    expect(open, containsAll(['panier_pommes', 'escaliers', 'nombres_chateau']));
    expect(app.lockedActivities.map((a) => a.id), isNot(contains('panier_pommes')));
  });
}
