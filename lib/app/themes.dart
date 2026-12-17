/// Six thèmes visuels : couleurs, décor, château, musique.
/// Les thèmes sont purement visuels : ils ne touchent jamais à la progression.
library;

import 'package:flutter/widgets.dart';

import '../ui/art/castle.dart';
import '../ui/art/scenery.dart';

class KingdomTheme {
  final String id;
  final String label;
  final SceneKind scene;
  final Color primary;
  final Color secondary;
  final Color accent;
  final Color surface;
  final Color ink;
  final CastlePalette castle;
  final String music;
  final String worldName;

  const KingdomTheme({
    required this.id,
    required this.label,
    required this.scene,
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.surface,
    required this.ink,
    required this.castle,
    required this.music,
    required this.worldName,
  });
}

const kingdomThemes = <KingdomTheme>[
  KingdomTheme(
    id: 'princesses',
    label: 'Royaume des princesses',
    scene: SceneKind.princess,
    primary: Color(0xFFB45BC9),
    secondary: Color(0xFFFF8FC1),
    accent: Color(0xFFFFC94D),
    surface: Color(0xFFFFF4FB),
    ink: Color(0xFF4A2453),
    castle: CastlePalette.pink,
    music: 'princess',
    worldName: 'le Royaume des princesses',
  ),
  KingdomTheme(
    id: 'licornes',
    label: 'Monde des licornes',
    scene: SceneKind.unicorn,
    primary: Color(0xFF8E7CF0),
    secondary: Color(0xFF7FD8F0),
    accent: Color(0xFFFFB3E0),
    surface: Color(0xFFF7F4FF),
    ink: Color(0xFF32286B),
    castle: CastlePalette.lilac,
    music: 'unicorn',
    worldName: 'le Monde des licornes',
  ),
  KingdomTheme(
    id: 'fees',
    label: 'Forêt des fées',
    scene: SceneKind.forest,
    primary: Color(0xFF3E9E6E),
    secondary: Color(0xFFB7E07A),
    accent: Color(0xFFFFB74D),
    surface: Color(0xFFF3FBF1),
    ink: Color(0xFF1F4532),
    castle: CastlePalette.lilac,
    music: 'forest',
    worldName: 'la Forêt des fées',
  ),
  KingdomTheme(
    id: 'sirenes',
    label: 'Royaume des sirènes',
    scene: SceneKind.mermaid,
    primary: Color(0xFF1FA3B8),
    secondary: Color(0xFF7EE0D3),
    accent: Color(0xFFFF8FA3),
    surface: Color(0xFFEFFBFC),
    ink: Color(0xFF0D4552),
    castle: CastlePalette.sea,
    music: 'mermaid',
    worldName: 'le Royaume des sirènes',
  ),
  KingdomTheme(
    id: 'neiges',
    label: 'Royaume des neiges',
    scene: SceneKind.snow,
    primary: Color(0xFF4F8FD6),
    secondary: Color(0xFFB8DCF7),
    accent: Color(0xFFC9A7F5),
    surface: Color(0xFFF5FAFF),
    ink: Color(0xFF1E3A5F),
    castle: CastlePalette.snow,
    music: 'snow',
    worldName: 'le Royaume des neiges',
  ),
  KingdomTheme(
    id: 'bonbons',
    label: 'Monde des bonbons',
    scene: SceneKind.candy,
    primary: Color(0xFFF06292),
    secondary: Color(0xFFFFD180),
    accent: Color(0xFF80DEEA),
    surface: Color(0xFFFFF6F0),
    ink: Color(0xFF5A2238),
    castle: CastlePalette.candy,
    music: 'candy',
    worldName: 'le Monde des bonbons',
  ),
];

/// Identifiants renommés : ancien → nouveau (les sauvegardes gardent l'ancien).
const Map<String, String> renamedThemes = {'foret': 'fees'};

String migrateThemeId(String id) => renamedThemes[id] ?? id;

KingdomTheme themeById(String id) {
  final m = migrateThemeId(id);
  return kingdomThemes.firstWhere((t) => t.id == m, orElse: () => kingdomThemes.first);
}
