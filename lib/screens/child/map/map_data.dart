/// Géographie de la carte du royaume : lieux, positions, chemin.
///
/// Coordonnées normalisées : `y` de 0 (haut) à 1 (bas) de la hauteur de la
/// carte, `x` de 0 à [kMapAspect] en multiples de cette hauteur (trois tuiles
/// 1536×1024 côte à côte = 4,5). Les positions suivent les clairières
/// demandées à l'illustrateur et relevées sur les tuiles livrées (lot 02,
/// 17/12) : centre des clairières, chemin peint.
library;

import 'dart:math' as math;
import 'dart:ui';

import '../../../core/story/story.dart';
import '../../../ui/art/props.dart';

/// Recouvrement entre deux tuiles voisines (120 px sur 1536), fondu en
/// dégradé : les bords des tuiles du lot 02 ne se raccordent pas au pixel.
const double kTileOverlap = 120 / 1024;

/// Bandes de raccord (lot 20) : identifiant et bord gauche, en hauteurs de
/// carte. Chacune couvre x 576 à 863 d'une fenêtre de 1536 px centrée sur la
/// jointure (centres 1476 et 2892 sur 1024 de haut).
const double kSeamPatchWidth = 288 / 1024;
const List<(String, double)> kSeamPatches = [
  ('worlds/carte/carte_raccord_A', (1476 - 768 + 576) / 1024),
  ('worlds/carte/carte_raccord_B', (2892 - 768 + 576) / 1024),
];

/// Largeur totale : trois tuiles de 1,5 moins deux recouvrements.
const double kMapAspect = 4.5 - 2 * kTileOverlap;

enum PlaceKind { castle, world, palace, tower }

class MapPlace {
  const MapPlace({
    required this.id,
    required this.name,
    required this.kind,
    required this.ground,
    required this.size,
    required this.stand,
    required this.icon,
    required this.color,
    this.world,
    this.route,
    this.heightFactor = 1,
    this.drawnInTiles = false,
  });

  /// Le lieu est déjà peint dans les tuiles de la carte (la grotte de la
  /// tuile est) : pas d'illustration par-dessus, seulement une lueur et la
  /// zone à toucher.
  final bool drawnInTiles;

  /// Identifiant du lieu (= suffixe de l'illustration `icons/lieux/lieu_<id>`).
  final String id;
  final String name;
  final PlaceKind kind;

  /// Point de contact au sol (bas-centre du bâtiment).
  final Offset ground;

  /// Largeur du bâtiment (en hauteurs de carte).
  final double size;

  /// Hauteur = size × heightFactor.
  final double heightFactor;

  /// Où Kenza et Luna s'arrêtent sur le chemin.
  final Offset stand;
  final PropKind icon;
  final Color color;

  /// Monde de l'aventure (lib/core/story) : activités, gardien, clé.
  final String? world;

  /// Écran ouvert directement (château).
  final String? route;

  String get assetId => 'icons/lieux/lieu_$id';

  StoryWorld? get storyWorld => world == null ? null : storyWorlds.firstWhere((w) => w.id == world);
}

const mapPlaces = <MapPlace>[
  MapPlace(
    id: 'chateau_kenza',
    name: 'Le château de Kenza',
    kind: PlaceKind.castle,
    ground: Offset(0.337, 0.347),
    size: 0.46,
    stand: Offset(0.34, 0.487),
    icon: PropKind.castleSmall,
    color: Color(0xFFB49AEB),
    route: '/castle',
  ),
  MapPlace(
    id: 'jardin_lettres',
    name: 'Le jardin des lettres',
    kind: PlaceKind.world,
    ground: Offset(0.679, 0.814),
    size: 0.4,
    stand: Offset(0.68, 0.441),
    icon: PropKind.flower,
    color: Color(0xFFF49AC2),
    world: 'jardin',
  ),
  MapPlace(
    id: 'foret_sons',
    name: 'La forêt enchantée des sons',
    kind: PlaceKind.world,
    ground: Offset(1.7198, 0.327),
    size: 0.38,
    stand: Offset(1.97, 0.539),
    icon: PropKind.tree,
    color: Color(0xFF63D9C6),
    world: 'foret',
  ),
  MapPlace(
    id: 'gare_syllabes',
    name: 'La gare des syllabes',
    kind: PlaceKind.world,
    ground: Offset(1.7048, 0.683),
    size: 0.38,
    stand: Offset(1.44, 0.476),
    icon: PropKind.locomotive,
    color: Color(0xFFFF8FA8),
    world: 'gare',
  ),
  MapPlace(
    id: 'tour_zakaria',
    name: 'La tour de Zakaria',
    kind: PlaceKind.tower,
    ground: Offset(2.2028, 0.398),
    size: 0.3,
    heightFactor: 1.5,
    stand: Offset(2.2, 0.58),
    icon: PropKind.lantern,
    color: Color(0xFF8E7CF0),
  ),
  MapPlace(
    id: 'academie_ecriture',
    name: 'L’académie de magie de l’écriture',
    kind: PlaceKind.world,
    ground: Offset(2.6038, 0.683),
    size: 0.38,
    stand: Offset(2.36, 0.546),
    icon: PropKind.wand,
    color: Color(0xFF9B7BE0),
    world: 'academie',
  ),
  MapPlace(
    id: 'bibliotheque',
    name: 'La bibliothèque enchantée',
    kind: PlaceKind.world,
    ground: Offset(3.0386, 0.329),
    size: 0.36,
    stand: Offset(3.33, 0.539),
    icon: PropKind.book,
    color: Color(0xFFFFB74D),
    world: 'bibliotheque',
  ),
  MapPlace(
    id: 'village_maths',
    name: 'Le village des mathématiques',
    kind: PlaceKind.world,
    ground: Offset(3.0686, 0.814),
    size: 0.4,
    stand: Offset(3.37, 0.541),
    icon: PropKind.apple,
    color: Color(0xFFA6DB92),
    world: 'village',
  ),
  MapPlace(
    id: 'palais_recompenses',
    name: 'Le palais des récompenses',
    kind: PlaceKind.palace,
    ground: Offset(3.5076, 0.248),
    size: 0.32,
    stand: Offset(3.51, 0.496),
    icon: PropKind.crown,
    color: Color(0xFFFFC94A),
  ),
  MapPlace(
    id: 'ile_tresors',
    name: 'L’île aux trésors',
    kind: PlaceKind.world,
    ground: Offset(3.9916, 0.759),
    size: 0.34,
    stand: Offset(3.78, 0.321),
    icon: PropKind.chestClosed,
    color: Color(0xFF63D9C6),
    world: 'ile',
  ),
  MapPlace(
    id: 'grotte_enigmes',
    name: 'La grotte des énigmes',
    kind: PlaceKind.world,
    ground: Offset(4.0356, 0.3),
    size: 0.3,
    stand: Offset(4.04, 0.286),
    icon: PropKind.magnifier,
    color: Color(0xFF7E6BD6),
    world: 'grotte',
    drawnInTiles: true,
  ),
];

MapPlace placeById(String id) => mapPlaces.firstWhere((p) => p.id == id);

/// Lieu d'une activité (son monde), ou null.
MapPlace? placeOfActivity(String activityId) {
  for (final p in mapPlaces) {
    final w = p.storyWorld;
    if (w != null && w.activities.contains(activityId)) return p;
  }
  // Activités rattachées au château et à la tour.
  if (activityId == 'ordres_reine') return placeById('chateau_kenza');
  if (activityId == 'mots_magiques') return placeById('tour_zakaria');
  return null;
}

/// Activités d'un lieu (identifiants).
List<String> activitiesOfPlace(MapPlace p) => switch (p.kind) {
  PlaceKind.world => p.storyWorld!.activities,
  PlaceKind.castle => const ['ordres_reine'],
  PlaceKind.tower => const ['mots_magiques'],
  PlaceKind.palace => const [],
};

/// Chemin de la carte : la ligne médiane du chemin peint dans les tuiles
/// illustrées (relevée sur la carte complète), de l'entrée à gauche jusqu'à la
/// grotte. Les arrêts sont des points de ce chemin choisis pour que Kenza et
/// Luna ne se trouvent jamais derrière un bâtiment quand elles s'arrêtent.
const List<Offset> mapPathPoints = [
  Offset(0.0, 0.471),
  Offset(0.1, 0.472),
  Offset(0.2, 0.477),
  Offset(0.3, 0.487),
  Offset(0.34, 0.487),
  Offset(0.4, 0.484),
  Offset(0.5, 0.467),
  Offset(0.6, 0.448),
  Offset(0.68, 0.441),
  Offset(0.7, 0.441),
  Offset(0.8, 0.445),
  Offset(0.9, 0.45),
  Offset(1.0, 0.455),
  Offset(1.1, 0.462),
  Offset(1.2, 0.477),
  Offset(1.3, 0.489),
  Offset(1.4, 0.484),
  Offset(1.44, 0.476),
  Offset(1.5, 0.458),
  Offset(1.6, 0.434),
  Offset(1.7, 0.434),
  Offset(1.8, 0.464),
  Offset(1.9, 0.511),
  Offset(1.97, 0.539),
  Offset(2.0, 0.55),
  Offset(2.1, 0.575),
  Offset(2.2, 0.58),
  Offset(2.3, 0.566),
  Offset(2.36, 0.546),
  Offset(2.4, 0.528),
  Offset(2.5, 0.479),
  Offset(2.6, 0.445),
  Offset(2.7, 0.45),
  Offset(2.8, 0.479),
  Offset(2.9, 0.498),
  Offset(3.0, 0.501),
  Offset(3.1, 0.502),
  Offset(3.2, 0.516),
  Offset(3.3, 0.535),
  Offset(3.33, 0.539),
  Offset(3.37, 0.541),
  Offset(3.4, 0.54),
  Offset(3.5, 0.502),
  Offset(3.51, 0.496),
  Offset(3.6, 0.433),
  Offset(3.7, 0.36),
  Offset(3.78, 0.321),
  Offset(3.8, 0.315),
  Offset(3.9, 0.298),
  Offset(4.0, 0.289),
  Offset(4.04, 0.286),
  Offset(4.1, 0.283),
];

/// Courbe lissée (Catmull-Rom) échantillonnée finement, avec abscisse
/// curviligne cumulée.
class MapPath {
  MapPath._(this.points, this.lengths);

  factory MapPath.build(List<Offset> ctrl, {int perSegment = 24}) {
    final pts = <Offset>[];
    for (var i = 0; i < ctrl.length - 1; i++) {
      final p0 = ctrl[math.max(0, i - 1)], p1 = ctrl[i], p2 = ctrl[i + 1], p3 = ctrl[math.min(ctrl.length - 1, i + 2)];
      for (var k = 0; k < perSegment; k++) {
        final t = k / perSegment;
        final t2 = t * t, t3 = t2 * t;
        pts.add(
          Offset(
            0.5 *
                (2 * p1.dx +
                    (-p0.dx + p2.dx) * t +
                    (2 * p0.dx - 5 * p1.dx + 4 * p2.dx - p3.dx) * t2 +
                    (-p0.dx + 3 * p1.dx - 3 * p2.dx + p3.dx) * t3),
            0.5 *
                (2 * p1.dy +
                    (-p0.dy + p2.dy) * t +
                    (2 * p0.dy - 5 * p1.dy + 4 * p2.dy - p3.dy) * t2 +
                    (-p0.dy + 3 * p1.dy - 3 * p2.dy + p3.dy) * t3),
          ),
        );
      }
    }
    pts.add(ctrl.last);
    final lengths = <double>[0];
    for (var i = 1; i < pts.length; i++) {
      lengths.add(lengths.last + (pts[i] - pts[i - 1]).distance);
    }
    return MapPath._(pts, lengths);
  }

  final List<Offset> points;
  final List<double> lengths;

  double get length => lengths.last;

  /// Point à l'abscisse [s].
  Offset at(double s) {
    s = s.clamp(0, length);
    var lo = 0, hi = lengths.length - 1;
    while (hi - lo > 1) {
      final mid = (lo + hi) >> 1;
      if (lengths[mid] <= s) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    final seg = lengths[hi] - lengths[lo];
    final t = seg == 0 ? 0.0 : (s - lengths[lo]) / seg;
    return Offset.lerp(points[lo], points[hi], t)!;
  }

  /// Abscisse du point du chemin le plus proche de [p].
  double nearest(Offset p) {
    var best = 0.0, bestD = double.infinity;
    for (var i = 0; i < points.length; i++) {
      final d = (points[i] - p).distanceSquared;
      if (d < bestD) {
        bestD = d;
        best = lengths[i];
      }
    }
    return best;
  }
}

final MapPath mapPath = MapPath.build(mapPathPoints);
