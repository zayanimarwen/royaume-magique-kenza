/// Profil de l'enfant : prénom, prononciation, apparence, compagnon, thème.
library;

import 'package:flutter/widgets.dart';

import '../core/rewards/rewards.dart';
import '../ui/art/luna.dart';
import '../ui/art/princess.dart';
import 'themes.dart';

class Profile {
  final String childName;
  final String namePronunciation; // ce que la voix dit (« Kénza »)
  final String companionName;
  final int skinIndex;
  final int hairColorIndex;
  final String robe, couronne, baguette, coiffure, lunaCouleur, lunaAccessoire, ailes, chaussures;
  final String themeId;
  final bool onboarded;

  const Profile({
    this.childName = 'Kenza',
    this.namePronunciation = 'Kénza',
    this.companionName = 'Luna',
    this.skinIndex = 2,
    this.hairColorIndex = 0,
    this.robe = 'robe_rose',
    this.couronne = 'cour_diademe',
    this.baguette = 'bag_etoile',
    this.coiffure = 'coif_longs',
    this.lunaCouleur = 'luna_0',
    this.lunaAccessoire = 'lacc_noeud',
    this.ailes = 'ail_aucune',
    this.chaussures = 'chau_classiques',
    this.themeId = 'princesses',
    this.onboarded = false,
  });

  Profile copyWith({
    String? childName,
    String? namePronunciation,
    String? companionName,
    int? skinIndex,
    int? hairColorIndex,
    String? robe,
    String? couronne,
    String? baguette,
    String? coiffure,
    String? lunaCouleur,
    String? lunaAccessoire,
    String? ailes,
    String? chaussures,
    String? themeId,
    bool? onboarded,
  }) => Profile(
    childName: childName ?? this.childName,
    namePronunciation: namePronunciation ?? this.namePronunciation,
    companionName: companionName ?? this.companionName,
    skinIndex: skinIndex ?? this.skinIndex,
    hairColorIndex: hairColorIndex ?? this.hairColorIndex,
    robe: robe ?? this.robe,
    couronne: couronne ?? this.couronne,
    baguette: baguette ?? this.baguette,
    coiffure: coiffure ?? this.coiffure,
    lunaCouleur: lunaCouleur ?? this.lunaCouleur,
    lunaAccessoire: lunaAccessoire ?? this.lunaAccessoire,
    ailes: ailes ?? this.ailes,
    chaussures: chaussures ?? this.chaussures,
    themeId: themeId ?? this.themeId,
    onboarded: onboarded ?? this.onboarded,
  );

  Map<String, dynamic> toJson() => {
    'name': childName,
    'pron': namePronunciation,
    'comp': companionName,
    'skin': skinIndex,
    'hair': hairColorIndex,
    'robe': robe,
    'cour': couronne,
    'bag': baguette,
    'coif': coiffure,
    'lc': lunaCouleur,
    'la': lunaAccessoire,
    'ail': ailes,
    'chau': chaussures,
    'theme': themeId,
    'ok': onboarded,
  };

  factory Profile.fromJson(Map<String, dynamic> j) {
    const d = Profile();
    return Profile(
      childName: (j['name'] ?? d.childName) as String,
      namePronunciation: (j['pron'] ?? d.namePronunciation) as String,
      companionName: (j['comp'] ?? d.companionName) as String,
      skinIndex: (j['skin'] ?? d.skinIndex) as int,
      hairColorIndex: (j['hair'] ?? d.hairColorIndex) as int,
      robe: (j['robe'] ?? d.robe) as String,
      couronne: (j['cour'] ?? d.couronne) as String,
      baguette: (j['bag'] ?? d.baguette) as String,
      coiffure: (j['coif'] ?? d.coiffure) as String,
      lunaCouleur: (j['lc'] ?? d.lunaCouleur) as String,
      lunaAccessoire: (j['la'] ?? d.lunaAccessoire) as String,
      ailes: (j['ail'] ?? d.ailes) as String,
      chaussures: (j['chau'] ?? d.chaussures) as String,
      themeId: migrateThemeId((j['theme'] ?? d.themeId) as String),
      onboarded: (j['ok'] ?? false) as bool,
    );
  }

  AvatarLook get avatarLook {
    Color hex(String id, Color def) {
      final v = shopItem(id)?.value;
      return v == null ? def : Color(int.parse(v, radix: 16));
    }

    return AvatarLook(
      skin: AvatarLook.skinPresets[skinIndex.clamp(0, AvatarLook.skinPresets.length - 1)],
      hair: AvatarLook.hairPresets[hairColorIndex.clamp(0, AvatarLook.hairPresets.length - 1)],
      dress: hex(robe, const Color(0xFFFF9FCB)),
      hairStyle: HairStyle.values.asNameMap()[shopItem(coiffure)?.value] ?? HairStyle.long,
      crown: CrownStyle.values.asNameMap()[shopItem(couronne)?.value] ?? CrownStyle.tiara,
      wand: WandStyle.values.asNameMap()[shopItem(baguette)?.value] ?? WandStyle.star,
      wings: WingStyle.values.asNameMap()[shopItem(ailes)?.value] ?? WingStyle.none,
      shoes: ShoeStyle.values.asNameMap()[shopItem(chaussures)?.value] ?? ShoeStyle.classic,
    );
  }

  LunaLook get lunaLook {
    final idx = int.tryParse(shopItem(lunaCouleur)?.value ?? '0') ?? 0;
    final base = LunaLook.presets[idx.clamp(0, LunaLook.presets.length - 1)];
    final acc = LunaAccessory.values.asNameMap()[shopItem(lunaAccessoire)?.value] ?? LunaAccessory.none;
    return base.copyWith(accessory: acc);
  }
}
