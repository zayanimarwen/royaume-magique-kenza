/// Récompenses : une seule monnaie visible (les étoiles), objets à contenu
/// connu (jamais de tirage au sort), trophées, diplômes, quête facultative.
/// Aucune perte : rien ne se retire, rien n'expire.
library;

import '../story/story.dart';

enum ItemCategory {
  robe,
  couronne,
  baguette,
  coiffure,
  lunaCouleur,
  lunaAccessoire,
  decoration,
  jardin,
  ailes,
  chaussures,
}

const itemCategoryLabels = {
  ItemCategory.robe: 'Robes',
  ItemCategory.couronne: 'Couronnes',
  ItemCategory.baguette: 'Baguettes',
  ItemCategory.coiffure: 'Coiffures',
  ItemCategory.lunaCouleur: 'Couleurs de Luna',
  ItemCategory.lunaAccessoire: 'Accessoires de Luna',
  ItemCategory.decoration: 'Décorations du château',
  ItemCategory.jardin: 'Jardin',
  ItemCategory.ailes: 'Ailes',
  ItemCategory.chaussures: 'Chaussures',
};

class ShopItem {
  final String id;
  final ItemCategory category;
  final String label;
  final int cost; // en étoiles
  final String value; // clé utilisée par le rendu (couleur, style…)
  const ShopItem(this.id, this.category, this.label, this.cost, this.value);
}

/// Catalogue complet. Les objets à coût 0 sont disponibles dès le départ.
const shopItems = <ShopItem>[
  // Robes (couleur hex)
  ShopItem('robe_rose', ItemCategory.robe, 'Robe rose', 0, 'FFF48FB1'),
  ShopItem('robe_lilas', ItemCategory.robe, 'Robe lilas', 0, 'FFB39DDB'),
  ShopItem('robe_turquoise', ItemCategory.robe, 'Robe turquoise', 8, 'FF4DD0E1'),
  ShopItem('robe_or', ItemCategory.robe, 'Robe dorée', 15, 'FFFFD54F'),
  ShopItem('robe_corail', ItemCategory.robe, 'Robe corail', 10, 'FFFF8A65'),
  ShopItem('robe_menthe', ItemCategory.robe, 'Robe menthe', 10, 'FFA5D6A7'),
  ShopItem('robe_nuit', ItemCategory.robe, 'Robe nuit étoilée', 25, 'FF5C6BC0'),
  ShopItem('robe_neige', ItemCategory.robe, 'Robe des neiges', 20, 'FFE3F2FD'),
  // Couronnes (CrownStyle)
  ShopItem('cour_diademe', ItemCategory.couronne, 'Diadème', 0, 'tiara'),
  ShopItem('cour_royale', ItemCategory.couronne, 'Couronne royale', 12, 'crown'),
  ShopItem('cour_fleurs', ItemCategory.couronne, 'Couronne de fleurs', 10, 'flowers'),
  ShopItem('cour_etoile', ItemCategory.couronne, 'Couronne étoile', 18, 'star'),
  ShopItem('cour_aucune', ItemCategory.couronne, 'Sans couronne', 0, 'none'),
  // Baguettes (WandStyle)
  ShopItem('bag_etoile', ItemCategory.baguette, 'Baguette étoile', 0, 'star'),
  ShopItem('bag_coeur', ItemCategory.baguette, 'Baguette cœur', 8, 'heart'),
  ShopItem('bag_lune', ItemCategory.baguette, 'Baguette lune', 12, 'moon'),
  ShopItem('bag_fleur', ItemCategory.baguette, 'Baguette fleur', 12, 'flower'),
  // Coiffures (HairStyle)
  ShopItem('coif_longs', ItemCategory.coiffure, 'Cheveux longs', 0, 'long'),
  ShopItem('coif_chignon', ItemCategory.coiffure, 'Chignon', 0, 'bun'),
  ShopItem('coif_tresses', ItemCategory.coiffure, 'Tresses', 0, 'braids'),
  ShopItem('coif_boucles', ItemCategory.coiffure, 'Boucles', 0, 'curly'),
  ShopItem('coif_courts', ItemCategory.coiffure, 'Cheveux courts', 0, 'short'),

  ShopItem('ail_aucune', ItemCategory.ailes, 'Sans ailes', 0, 'none'),
  ShopItem('ail_papillon', ItemCategory.ailes, 'Ailes de papillon', 14, 'butterfly'),
  ShopItem('ail_fee', ItemCategory.ailes, 'Ailes de fée', 16, 'fairy'),
  ShopItem('ail_etoiles', ItemCategory.ailes, 'Ailes étoilées', 20, 'stars'),

  ShopItem('chau_classiques', ItemCategory.chaussures, 'Souliers assortis', 0, 'classic'),
  ShopItem('chau_ballerines', ItemCategory.chaussures, 'Ballerines dorées', 8, 'ballerines'),
  ShopItem('chau_bottines', ItemCategory.chaussures, 'Bottines lilas', 10, 'bottines'),
  ShopItem('chau_cristal', ItemCategory.chaussures, 'Souliers de cristal', 15, 'cristal'),
  // Luna : couleurs (index de preset)
  ShopItem('luna_0', ItemCategory.lunaCouleur, 'Luna nacrée', 0, '0'),
  ShopItem('luna_1', ItemCategory.lunaCouleur, 'Luna rose', 6, '1'),
  ShopItem('luna_2', ItemCategory.lunaCouleur, 'Luna lavande', 10, '2'),
  ShopItem('luna_3', ItemCategory.lunaCouleur, 'Luna océan', 14, '3'),
  ShopItem('luna_4', ItemCategory.lunaCouleur, 'Luna arc-en-ciel', 20, '4'),
  // Luna : accessoires (LunaAccessory)
  ShopItem('lacc_aucun', ItemCategory.lunaAccessoire, 'Sans accessoire', 0, 'none'),
  ShopItem('lacc_noeud', ItemCategory.lunaAccessoire, 'Nœud', 0, 'bow'),
  ShopItem('lacc_couronne', ItemCategory.lunaAccessoire, 'Petite couronne', 10, 'crown'),
  ShopItem('lacc_fleurs', ItemCategory.lunaAccessoire, 'Couronne de fleurs', 8, 'flowerCrown'),
  ShopItem('lacc_echarpe', ItemCategory.lunaAccessoire, 'Écharpe', 8, 'scarf'),
  ShopItem('lacc_lunettes', ItemCategory.lunaAccessoire, 'Lunettes', 12, 'glasses'),
  ShopItem('lacc_etoile', ItemCategory.lunaAccessoire, 'Étoile', 15, 'star'),
  // Décorations du château (castleDecorationKeys)
  ShopItem('deco_coeurs', ItemCategory.decoration, 'Drapeaux cœurs', 10, 'flags_hearts'),
  ShopItem('deco_etoiles', ItemCategory.decoration, 'Drapeaux étoiles', 10, 'flags_stars'),
  ShopItem('deco_lanternes', ItemCategory.decoration, 'Lanternes', 12, 'lanterns'),
  ShopItem('deco_jardinieres', ItemCategory.decoration, 'Jardinières fleuries', 12, 'flower_boxes'),
  ShopItem('deco_guirlande', ItemCategory.decoration, 'Guirlande', 15, 'garland'),
  ShopItem('deco_ballons', ItemCategory.decoration, 'Ballons', 15, 'balloons'),
  ShopItem('deco_fontaine', ItemCategory.decoration, 'Fontaine', 20, 'fountain'),
  ShopItem('deco_topiaire', ItemCategory.decoration, 'Arbustes taillés', 18, 'topiary'),
  ShopItem('deco_cygnes', ItemCategory.decoration, 'Étang aux cygnes', 25, 'pond_swans'),
  ShopItem('deco_statue', ItemCategory.decoration, 'Statue de licorne', 25, 'statue_unicorn'),
  ShopItem('deco_arcenciel', ItemCategory.decoration, 'Arc-en-ciel', 30, 'rainbow'),
  ShopItem('deco_feux', ItemCategory.decoration, 'Feu d’artifice', 35, 'fireworks'),
  // Jardin (PropKind)
  ShopItem('jar_fleur', ItemCategory.jardin, 'Fleur', 3, 'flower'),
  ShopItem('jar_arbre', ItemCategory.jardin, 'Arbre', 5, 'tree'),
  ShopItem('jar_champignon', ItemCategory.jardin, 'Champignon', 3, 'mushroom'),
  ShopItem('jar_papillon', ItemCategory.jardin, 'Papillon', 4, 'butterfly'),
  ShopItem('jar_lanterne', ItemCategory.jardin, 'Lanterne', 5, 'lantern'),
  ShopItem('jar_coquillage', ItemCategory.jardin, 'Coquillage', 4, 'shell'),
  ShopItem('jar_coeur', ItemCategory.jardin, 'Cœur', 3, 'heart'),
  ShopItem('jar_cloche', ItemCategory.jardin, 'Clochette', 4, 'bell'),
  // Lot 12 (jardin illustré) : éléments dessinés seulement en illustration.
  ShopItem('jar_citrouille', ItemCategory.jardin, 'Citrouille', 3, 'pumpkin'),
  ShopItem('jar_tournesol', ItemCategory.jardin, 'Tournesol', 4, 'sunflower'),
  ShopItem('jar_rosier', ItemCategory.jardin, 'Rosier', 5, 'rose_bush'),
  ShopItem('jar_nichoir', ItemCategory.jardin, 'Nichoir', 5, 'birdhouse'),
  ShopItem('jar_banc', ItemCategory.jardin, 'Banc', 6, 'bench'),
  ShopItem('jar_mare', ItemCategory.jardin, 'Petite mare', 7, 'pond'),
  ShopItem('jar_fontaine', ItemCategory.jardin, 'Fontaine', 8, 'garden_fountain'),
  ShopItem('jar_arche', ItemCategory.jardin, 'Arche fleurie', 8, 'flower_arch'),
];

ShopItem? shopItem(String id) {
  for (final i in shopItems) {
    if (i.id == id) return i;
  }
  return null;
}

class Trophy {
  final String id;
  final String label;
  final String description;
  const Trophy(this.id, this.label, this.description);
}

/// Trophées : récompenses d'effort et de progrès, jamais de vitesse.
const trophies = <Trophy>[
  Trophy('first_game', 'Première aventure', 'Terminer une première activité.'),
  Trophy('ten_games', 'Exploratrice', 'Terminer 10 activités.'),
  Trophy('fifty_games', 'Grande exploratrice', 'Terminer 50 activités.'),
  Trophy('persevere', 'Persévérance', 'Réussir après s’être trompée, 10 fois.'),
  Trophy('first_story', 'Amie des histoires', 'Écouter ou lire une histoire jusqu’au bout.'),
  Trophy('five_stories', 'Bibliothécaire', 'Terminer 5 histoires.'),
  Trophy('tracer', 'Baguette agile', 'Tracer 10 lettres.'),
  Trophy('reader', 'Lectrice', 'Lire 30 mots ou mots magiques.'),
  Trophy('counter', 'Reine des nombres', 'Réussir 30 exercices de mathématiques.'),
  Trophy('sounds5', 'Oreille de fée', 'S’entraîner sur 5 sons différents.'),
  Trophy('sounds15', 'Magicienne des sons', 'S’entraîner sur 15 sons différents.'),
  Trophy('castle_half', 'Château à moitié restauré', 'Restaurer 6 parties du château.'),
  Trophy('castle_full', 'Château restauré', 'Restaurer tout le château.'),
  Trophy('decorator', 'Décoratrice', 'Placer 3 décorations au château.'),
  Trophy('gardener', 'Jardinière', 'Planter 5 éléments dans le jardin.'),
  Trophy('quest', 'Quête accomplie', 'Terminer une quête du jour : 3 activités dans la même journée.'),
  Trophy('writer', 'Petite plume', 'Écrire 10 mots avec les lettres magiques.'),
];

class Diploma {
  final String id;
  final String title;
  final String description;
  const Diploma(this.id, this.title, this.description);
}

class RewardsState {
  int stars;
  int totalStarsEarned;
  final Set<String> owned;
  final Map<String, DateTime> trophiesWon;
  final List<Diploma> diplomas;
  final Set<String> placedDecorations;
  final List<GardenItem> garden;
  final Map<String, int> counters; // activités, histoires, tracés…
  final Set<String> seenWorlds;

  /// Aventure : fragments, clés, objets magiques (lib/core/story/story.dart).
  final StoryState story;

  RewardsState({
    this.stars = 0,
    this.totalStarsEarned = 0,
    Set<String>? owned,
    Map<String, DateTime>? trophiesWon,
    List<Diploma>? diplomas,
    Set<String>? placedDecorations,
    List<GardenItem>? garden,
    Map<String, int>? counters,
    Set<String>? seenWorlds,
    StoryState? story,
  }) : story = story ?? StoryState(),
       owned =
           owned ??
           {
             for (final i in shopItems)
               if (i.cost == 0) i.id,
           },
       trophiesWon = trophiesWon ?? {},
       diplomas = diplomas ?? [],
       placedDecorations = placedDecorations ?? {},
       garden = garden ?? [],
       counters = counters ?? {},
       seenWorlds = seenWorlds ?? {};

  int count(String k) => counters[k] ?? 0;
  void inc(String k, [int by = 1]) => counters[k] = count(k) + by;

  bool canBuy(ShopItem i) => !owned.contains(i.id) && stars >= i.cost;

  bool buy(ShopItem i) {
    if (!canBuy(i)) return false;
    stars -= i.cost;
    owned.add(i.id);
    return true;
  }

  void earn(int n) {
    stars += n;
    totalStarsEarned += n;
  }

  /// Vérifie les trophées ; retourne ceux nouvellement gagnés.
  List<Trophy> checkTrophies({required int castleParts, required int soundsPracticed}) {
    final won = <Trophy>[];
    bool cond(String id) => switch (id) {
      'first_game' => count('activities') >= 1,
      'ten_games' => count('activities') >= 10,
      'fifty_games' => count('activities') >= 50,
      'persevere' => count('persevered') >= 10,
      'first_story' => count('stories') >= 1,
      'five_stories' => count('stories') >= 5,
      'tracer' => count('traced') >= 10,
      'reader' => count('read') >= 30,
      'counter' => count('math_ok') >= 30,
      'sounds5' => soundsPracticed >= 5,
      'sounds15' => soundsPracticed >= 15,
      'castle_half' => castleParts >= 6,
      'castle_full' => castleParts >= 12,
      'decorator' => placedDecorations.length >= 3,
      'gardener' => garden.length >= 5,
      'quest' => count('quests') >= 1,
      'writer' => count('written') >= 10,
      _ => false,
    };
    for (final t in trophies) {
      if (!trophiesWon.containsKey(t.id) && cond(t.id)) {
        trophiesWon[t.id] = DateTime.now();
        won.add(t);
      }
    }
    return won;
  }

  Map<String, dynamic> toJson() => {
    'stars': stars,
    'total': totalStarsEarned,
    'owned': owned.toList(),
    'trophies': {for (final e in trophiesWon.entries) e.key: e.value.toIso8601String()},
    'diplomas': [
      for (final d in diplomas) {'id': d.id, 't': d.title, 'd': d.description},
    ],
    'placed': placedDecorations.toList(),
    'garden': [for (final g in garden) g.toJson()],
    'counters': counters,
    'worlds': seenWorlds.toList(),
    'story': story.toJson(),
  };

  factory RewardsState.fromJson(Map<String, dynamic> j) => RewardsState(
    stars: (j['stars'] ?? 0) as int,
    totalStarsEarned: (j['total'] ?? 0) as int,
    owned: {
      ...Set<String>.from(j['owned'] as List? ?? const []),
      for (final i in shopItems)
        if (i.cost == 0) i.id,
    },
    trophiesWon: {
      for (final e in (j['trophies'] as Map? ?? const {}).entries)
        e.key as String: DateTime.tryParse(e.value as String) ?? DateTime.now(),
    },
    diplomas: [
      for (final d in (j['diplomas'] as List? ?? const []))
        Diploma(d['id'] as String, d['t'] as String, d['d'] as String),
    ],
    placedDecorations: Set<String>.from(j['placed'] as List? ?? const []),
    garden: [for (final g in (j['garden'] as List? ?? const [])) GardenItem.fromJson(g as Map<String, dynamic>)],
    counters: Map<String, int>.from(j['counters'] as Map? ?? const {}),
    seenWorlds: Set<String>.from(j['worlds'] as List? ?? const []),
    story: StoryState.fromJson(j['story']),
  );
}

class GardenItem {
  final String prop;
  final double x, y; // 0..1
  const GardenItem(this.prop, this.x, this.y);
  Map<String, dynamic> toJson() => {'p': prop, 'x': x, 'y': y};
  factory GardenItem.fromJson(Map<String, dynamic> j) =>
      GardenItem(j['p'] as String, (j['x'] as num).toDouble(), (j['y'] as num).toDouble());
}

/// Étoiles gagnées pour une activité : effort récompensé, jamais de retrait.
/// 1 étoile pour avoir terminé, +1 si au moins la moitié au premier essai,
/// +1 si persévérance (réussite après erreur) ou toutes au premier essai.
int starsForActivity({required int items, required int firstTry, required int persevered}) {
  if (items == 0) return 1;
  var s = 1;
  if (firstTry * 2 >= items) s++;
  if (firstTry == items || persevered > 0) s++;
  return s;
}
