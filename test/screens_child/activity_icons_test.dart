import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/games/activities.dart';
import 'package:royaume_kenza/screens/child/map/map_data.dart';
import 'package:royaume_kenza/ui/design/activity_icon.dart';

void main() {
  test('deux jeux n’ont jamais la même icône de repli', () {
    final sig = <String, String>{};
    for (final a in activities) {
      final s = activityIconSignature(a.id);
      expect(
        sig.containsKey(s),
        isFalse,
        reason: '${a.id} et ${sig[s]} ont la même icône',
      );
      sig[s] = a.id;
    }
  });

  test('chaque jeu a un lieu sur la carte', () {
    for (final a in activities) {
      expect(placeOfActivity(a.id), isNotNull, reason: a.id);
    }
  });

  test('le chemin passe par chaque lieu', () {
    for (final p in mapPlaces) {
      final s = mapPath.nearest(p.stand);
      expect((mapPath.at(s) - p.stand).distance, lessThan(0.02), reason: p.id);
    }
  });
}
