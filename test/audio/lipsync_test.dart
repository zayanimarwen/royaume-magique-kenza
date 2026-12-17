import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/core/audio/lipsync.dart';

void main() {
  group('VisemeTrack', () {
    test('lecture du format compact et recherche par instant', () {
      final t = VisemeTrack.parse('X0 S70 U273 S309 X441');
      expect(t.codes, ['X', 'S', 'U', 'S', 'X']);
      expect(t.at(-5), 'X');
      expect(t.at(69), 'X');
      expect(t.at(70), 'S');
      expect(t.at(300), 'U');
      expect(t.at(10000), 'X');
      expect(t.toString(), 'X0 S70 U273 S309 X441');
    });

    test('jetons invalides ou non croissants ignorés', () {
      final t = VisemeTrack.parse('X0 Z10 A50 E40 bad O90');
      expect(t.codes, ['X', 'A', 'O']);
    });
  });

  group('estimation depuis le texte (voix du téléphone)', () {
    String codes(String s) => estimateFrench(s).track.codes.join();

    test('sons complexes', () {
      expect(codes('chou'), 'XCUX');
      expect(codes('maman'), 'XMAMAX');
      expect(codes('bonbon'), 'XMOMOX');
      expect(codes('fée'), 'XFEX');
      expect(codes('lapin'), 'XSAMEX');
    });

    test('lettres muettes en fin de mot', () {
      expect(codes('chats'), 'XCAX');
      expect(codes('pomme'), 'XMOMX');
    });

    test('la ponctuation ferme la bouche', () {
      final t = estimateFrench('Oui. Non').track;
      expect(t.codes.where((c) => c == 'X').length, greaterThanOrEqualTo(3));
    });

    test('positions des caractères croissantes', () {
      final e = estimateFrench('Bonjour Kénza !');
      for (var i = 1; i < e.charMs.length; i++) {
        expect(e.charMs[i], greaterThanOrEqualTo(e.charMs[i - 1]));
      }
    });
  });

  test('ordre de repli défini pour chaque code', () {
    for (final c in visemeCodes.split('')) {
      expect(visemeFallback[c], isNotEmpty, reason: c);
      expect(visemeFallback[c]!.first, c);
    }
  });

  test('fondu entre deux bouches', () {
    final b = MouthBlend(fade: 0.06);
    expect(b.update('A', 1.0), closeTo(0.35, 1e-9));
    expect(b.update('A', 1.03), closeTo(0.85, 1e-9));
    expect(b.update('A', 1.2), 1);
    b.update('O', 1.3);
    expect(b.previous, 'A');
    expect(b.current, 'O');
  });
}
