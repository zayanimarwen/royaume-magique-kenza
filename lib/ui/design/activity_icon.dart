/// Icône d'activité : illustration `icons/activites/<id>` si elle est livrée,
/// sinon un médaillon composé (objet principal + badge) propre à chaque jeu,
/// pour que deux jeux n'aient jamais la même icône.
library;

import 'package:material_ui/material_ui.dart';

import '../art/props.dart';
import '../graphics/graphic_image.dart';
import 'fairy.dart';

class _Spec {
  const _Spec(this.main, this.badge, [this.color]);
  final PropKind main;
  final PropKind? badge;
  final Color? color;
}

const _specs = <String, _Spec>{
  'peche_lettres': _Spec(PropKind.fish, PropKind.shell),
  'bulles': _Spec(PropKind.bubble, PropKind.star),
  'train_syllabes': _Spec(PropKind.locomotive, PropKind.wagon),
  'memory_mots': _Spec(PropKind.book, PropKind.heart, Color(0xFFF49AC2)),
  'mot_disparu': _Spec(PropKind.feather, PropKind.magnifier),
  'dragon_sons': _Spec(PropKind.dragon, PropKind.apple),
  'foret_rimes': _Spec(PropKind.tree, PropKind.bell),
  'labyrinthe': _Spec(PropKind.mapPin, PropKind.flower),
  'chasse_tresor': _Spec(PropKind.chestClosed, PropKind.mapPin),
  'coffres_secrets': _Spec(PropKind.chestOpen, PropKind.key),
  'mots_magiques': _Spec(PropKind.lantern, PropKind.star),
  'baguette_tracer': _Spec(PropKind.wand, null),
  'dictee_fee': _Spec(PropKind.feather, PropKind.butterfly, Color(0xFFB49AEB)),
  'atelier_lettres': _Spec(PropKind.key, PropKind.book),
  'puzzle_phrases': _Spec(PropKind.book, PropKind.leaf, Color(0xFF63D9C6)),
  'livre_phrases': _Spec(PropKind.book, PropKind.flower, Color(0xFFFFB74D)),
  'panier_pommes': _Spec(PropKind.basket, PropKind.apple),
  'marchand': _Spec(PropKind.coin5, PropKind.coin2),
  'escaliers': _Spec(PropKind.stairStep, PropKind.star),
  'pont_calculs': _Spec(PropKind.bridgePlank, PropKind.coin1),
  'nombres_chateau': _Spec(PropKind.castleSmall, PropKind.crown),
  'puzzle_geo': _Spec(PropKind.gift, PropKind.leaf),
  'jardin_suites': _Spec(PropKind.flower, PropKind.butterfly),
  'detective': _Spec(PropKind.magnifier, PropKind.star),
  'memory_sonore': _Spec(PropKind.bell, PropKind.heart),
  'histoires': _Spec(PropKind.book, PropKind.moon, Color(0xFF9B7BE0)),
  'ordres_reine': _Spec(PropKind.crown, PropKind.heart),
  'chronologie': _Spec(PropKind.book, PropKind.sun, Color(0xFFA6DB92)),
};

/// Clés de repli (tests : deux jeux n'ont jamais la même).
String activityIconSignature(String id) {
  final s = _specs[id];
  return s == null
      ? id
      : '${s.main.name}+${s.badge?.name}+${s.color?.toARGB32()}';
}

class ActivityIcon extends StatelessWidget {
  const ActivityIcon({
    super.key,
    required this.id,
    required this.size,
    required this.color,
  });
  final String id;
  final double size;

  /// Couleur du médaillon de repli (couleur du lieu).
  final Color color;

  @override
  Widget build(BuildContext context) => GraphicImage(
    'icons/activites/$id',
    size: size,
    semanticLabel: null,
    fallback: (_) => _fallback(),
  );

  Widget _fallback() {
    final spec = _specs[id] ?? const _Spec(PropKind.star, null);
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: const Alignment(-0.3, -0.4),
                  colors: [
                    Colors.white,
                    Color.lerp(Colors.white, color, 0.45)!,
                    Color.lerp(Colors.white, color, 0.7)!,
                  ],
                  stops: const [0, 0.6, 1],
                ),
              ),
            ),
          ),
          Center(
            child: Prop(kind: spec.main, size: size * 0.72, color: spec.color),
          ),
          if (spec.badge != null)
            Positioned(
              right: -size * 0.04,
              bottom: -size * 0.02,
              child: Container(
                width: size * 0.42,
                height: size * 0.42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(color: Fairy.or, width: size * 0.03),
                  boxShadow: Fairy.softShadow(depth: 2, a: 0.18),
                ),
                alignment: Alignment.center,
                child: Prop(kind: spec.badge!, size: size * 0.30),
              ),
            ),
        ],
      ),
    );
  }
}
