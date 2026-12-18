// Lot 08 (garde-robe illustrée) : couronnes, ailes, chaussures et baguettes
// du rig de Kenza, objets de la boutique et profil.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/app/profile.dart';
import 'package:royaume_kenza/core/rewards/rewards.dart';
import 'package:royaume_kenza/screens/child/wardrobe_screen.dart';
import 'package:royaume_kenza/ui/art/princess.dart';
import 'package:royaume_kenza/ui/graphics/asset_registry.dart';
import 'package:royaume_kenza/ui/graphics/rig/rig_def.dart';

void main() {
  final manifest = jsonDecode(File('assets/graphics/ASSETS_MANIFEST.json').readAsStringSync()) as Map<String, dynamic>;
  final rigIds = (manifest['rigs'] as List).cast<String>();
  final reg = AssetRegistry.fromData(
    manifest: manifest,
    rigJson: {for (final id in rigIds) id: jsonDecode(File('assets/graphics/$id.rig.json').readAsStringSync())},
    available: {
      for (final f in Directory('assets/graphics').listSync(recursive: true))
        if (f is File) f.path.replaceAll('\\', '/'),
    },
  );
  final rig = reg.rig('kenza_tq')!;

  void hasStates(String slot, String link, Iterable<String> states, {required String empty}) {
    final s = rig.slots[slot];
    expect(s, isNotNull, reason: slot);
    expect(s!.link, link);
    for (final st in states) {
      final img = s.images[st] ?? s.images[s.defaultState];
      expect(img, isNotNull, reason: '$slot/$st');
      if (st == empty) {
        expect(img, isEmpty, reason: '$slot/$st : rien à dessiner');
      } else if (img!.isNotEmpty) {
        expect(reg.has(img), isTrue, reason: img);
      }
    }
  }

  test('chaque couronne, aile, chaussure et baguette a son état dans le rig', () {
    hasStates('couronne', 'look.crown', CrownStyle.values.map((e) => e.name), empty: 'none');
    hasStates('ailes', 'look.wings', WingStyle.values.map((e) => e.name), empty: 'none');
    hasStates('chaussures', 'look.shoes', ShoeStyle.values.map((e) => e.name), empty: 'classic');
    hasStates('baguette', 'look.wand', WandStyle.values.map((e) => e.name), empty: 'none');
    // Le diadème d'origine reste l'état par défaut (scènes sans profil).
    expect(rig.slots['couronne']!.defaultState, 'tiara');
    // Les bottines remplacent les souliers d'origine : corps et robe sans pieds chaussés.
    expect(rig.slots['corps']!.images['bottines'], isNot(rig.slots['corps']!.images['classic']));
    expect(rig.slots['robe']!.images['bottines'], isNot(rig.slots['robe']!.images['classic']));
  });

  test('ailes derrière le corps, baguette tenue dans la main, couronne sur la tête', () {
    final byId = {for (final p in rig.pieces) p.id: p};
    expect(byId['ailes']!.z, lessThan(byId['corps']!.z));
    expect(byId['couronne']!.parent, 'tete');
    expect(byId['couronne']!.z, greaterThan(byId['tete']!.z));
    final wand = byId['baguette']!;
    expect(wand.attach, 'main_g');
    expect(rig.attaches['main_g']!.parent, 'avant_bras_g');
    expect(wand.z, lessThan(byId['avant_bras_g']!.z), reason: 'la main passe devant le manche');
    expect(rig.slots['baguette']!.grip, isNotNull);
  });

  test('lot 08B : chaque coiffure change la tête et les cheveux, le visage reste celui des bouches', () {
    hasStates('tete', 'look.hairStyle', HairStyle.values.map((e) => e.name), empty: '');
    hasStates('cheveux_arriere', 'look.hairStyle', HairStyle.values.map((e) => e.name), empty: 'braids');
    hasStates('cheveux_avant', 'look.hairStyle', HairStyle.values.map((e) => e.name), empty: 'long');
    final heads = {for (final h in HairStyle.values) rig.slots['tete']!.images[h.name]};
    expect(heads.length, HairStyle.values.length, reason: 'une tête par coiffure');
    final byId = {for (final p in rig.pieces) p.id: p};
    // Cheveux arrière : sous la robe et les bras ; tresses : devant les manches, sous la tête.
    expect(byId['cheveux_arriere']!.z, lessThan(byId['bras_g']!.z));
    expect(byId['cheveux_arriere']!.z, greaterThan(byId['corps']!.z));
    expect(byId['cheveux_avant']!.z, greaterThan(byId['liseres']!.z));
    expect(byId['cheveux_avant']!.z, lessThan(byId['tete']!.z));
    // Les yeux, bouches et couronnes suivent la tête, quelle que soit la coiffure.
    for (final id in ['yeux', 'bouche', 'couronne']) {
      expect(byId[id]!.parent, 'tete', reason: id);
    }
  });

  test('pendant les applaudissements, la baguette est posée (jamais tête en bas)', () {
    final name = rig.clipOverrides['celebration'];
    expect(name, 'celebration_kenza');
    final clip = builtinClips[name]!;
    final wand = clip.tracks.where((t) => t.piece == 'baguette' && t.prop == RigProp.opacity).toList();
    expect(wand, hasLength(1));
    expect(wand.single.keys.every((k) => k.$2 == 0), isTrue);
    // Mêmes mouvements de bras que la célébration commune.
    final base = builtinClips['celebration']!.tracks.length;
    expect(clip.tracks.length, base + 1);
  });

  test('boutique : ailes et chaussures, une option gratuite par catégorie', () {
    for (final c in [ItemCategory.ailes, ItemCategory.chaussures, ItemCategory.couronne]) {
      final items = shopItems.where((i) => i.category == c).toList();
      expect(items.where((i) => i.cost == 0), isNotEmpty, reason: c.name);
    }
    for (final i in shopItems.where((i) => i.category == ItemCategory.ailes)) {
      expect(WingStyle.values.asNameMap().containsKey(i.value), isTrue, reason: i.id);
    }
    for (final i in shopItems.where((i) => i.category == ItemCategory.chaussures)) {
      expect(ShoeStyle.values.asNameMap().containsKey(i.value), isTrue, reason: i.id);
    }
    expect(shopItems.map((i) => i.id).toSet().length, shopItems.length, reason: 'identifiants uniques');
    for (final i in shopItems) {
      final img = wardrobeItemImage(i);
      if (img != null) expect(reg.has(img), isTrue, reason: img);
    }
  });

  test('profil : ailes et chaussures portées, sauvegardées et relues', () {
    var p = const Profile();
    expect(p.avatarLook.wings, WingStyle.none);
    expect(p.avatarLook.shoes, ShoeStyle.classic);
    p = equipItem(p, shopItems.firstWhere((i) => i.id == 'ail_fee'));
    p = equipItem(p, shopItems.firstWhere((i) => i.id == 'chau_bottines'));
    p = equipItem(p, shopItems.firstWhere((i) => i.id == 'cour_aucune'));
    final back = Profile.fromJson(jsonDecode(jsonEncode(p.toJson())) as Map<String, dynamic>);
    expect(back.avatarLook.wings, WingStyle.fairy);
    expect(back.avatarLook.shoes, ShoeStyle.bottines);
    expect(back.avatarLook.crown, CrownStyle.none);
    // Ancien profil sans ces champs : valeurs par défaut.
    final old = Profile.fromJson(const {'name': 'Kenza'});
    expect(old.ailes, 'ail_aucune');
    expect(old.chaussures, 'chau_classiques');
  });
}
