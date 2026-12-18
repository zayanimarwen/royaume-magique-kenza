/// Objets illustrés des mini-jeux (lot 04) : poisson, bulle, champignon…
///
/// Chaque objet n'est utilisé que si ses images sont dans le registre ; sinon
/// la mécanique garde son habillage dessiné (tests, lots pas encore livrés).
/// Le texte (lettre, syllabe, mot) n'est jamais dans l'image : il est posé
/// par Flutter dans la zone vierge prévue par l'illustration.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../core/pedagogy/exercise.dart';
import '../../ui/graphics/asset_registry.dart';
import '../../ui/graphics/graphic_image.dart';
import '../../ui/widgets/face_view.dart';

bool gameArt(String id) => AssetRegistry.instance.has(id);

Widget _img(String id, {double? width, double? height, BoxFit fit = BoxFit.fill}) =>
    GraphicImage(id, width: width, height: height, fit: fit, fallback: (_) => const SizedBox());

/// Contenu d'un choix posé dans une zone vierge : une lettre ou une syllabe
/// seule est écrite en grand ; une image ou un mot passe par [FaceView].
Widget faceInSlot(Face face, double w, double h, Color ink) {
  final text = face.text;
  if (text != null && face.picture == null && face.prop == null && face.count == null && face.shape == null) {
    final len = text.characters.length;
    final fs = math.min(h * 0.78, w * (len <= 2 ? 0.62 : 1.5 / len));
    return SizedBox(
      width: w,
      height: h,
      child: Center(
        child: ReadingText(text, size: fs, color: ink),
      ),
    );
  }
  return SizedBox(
    width: w,
    height: h,
    child: FittedBox(child: FaceView(face, size: 110, textColor: ink)),
  );
}

// ------------------------------------------------------------------ poisson

/// Poisson de la pêche aux lettres : queue qui bat, nageoire dorsale, ventre
/// clair où s'écrit la lettre. Assemblage recalé sur les anneaux d'attache
/// (boîte de dessin 560 × 325, toiles ChatGPT de 512 × 384).
class FishSprite extends StatelessWidget {
  const FishSprite({super.key, required this.width, required this.child, this.phase = 0});

  final double width;
  final Widget child;

  /// Phase de nage, de 0 à 1 (la queue bat six fois par cycle).
  final double phase;

  static const _dir = 'games/peche_lettres/peche_lettres_poisson';
  static bool get available => gameArt('${_dir}_corps') && gameArt('${_dir}_queue');
  static const designW = 560.0, designH = 325.0;

  /// Zone vierge du ventre, dans la boîte de dessin.
  static const belly = Rect.fromLTWH(250, 128, 190, 135);

  @override
  Widget build(BuildContext context) {
    final s = width / designW;
    Widget part(String name, double x, double y) => Positioned(
      left: x * s,
      top: y * s,
      child: _img('${_dir}_$name', width: 512 * s, height: 384 * s),
    );
    return SizedBox(
      width: width,
      height: designH * s,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (gameArt('${_dir}_nageoire')) part('nageoire', 107, -90),
          Positioned(
            left: -84 * s,
            top: 3 * s,
            child: Transform.rotate(
              // Pivot = anneau d'attache de la queue (297, 197 sur 512 × 384).
              alignment: const Alignment(297 / 256 - 1, 197 / 192 - 1),
              angle: math.sin(phase * 2 * math.pi * 6) * 0.16,
              child: _img('${_dir}_queue', width: 512 * s, height: 384 * s),
            ),
          ),
          part('corps', 70, -20),
          Positioned(
            left: belly.left * s,
            top: belly.top * s,
            width: belly.width * s,
            height: belly.height * s,
            child: child,
          ),
        ],
      ),
    );
  }
}

/// Ronds dans l'eau sous un poisson.
class WaterRings extends StatelessWidget {
  const WaterRings({super.key, required this.width, this.opacity = 0.7});
  final double width;
  final double opacity;
  static const id = 'games/peche_lettres/peche_lettres_ronds_eau';
  @override
  Widget build(BuildContext context) => Opacity(
    opacity: opacity,
    child: _img(id, width: width, height: width / 2),
  );
}

// ------------------------------------------------------------------- bulle

/// Bulle magique : transparente, avec un voile clair derrière la syllabe
/// pour qu'elle se lise sur n'importe quel décor. Quand elle est trouvée,
/// elle éclate (deux images) puis laisse des étincelles autour du texte.
class BubbleSprite extends StatelessWidget {
  const BubbleSprite({super.key, required this.size, required this.child, this.popped = false, this.reduce = false});

  final double size;
  final Widget child;
  final bool popped;
  final bool reduce;

  static const _dir = 'games/bulles/bulles';
  static bool get available => gameArt('${_dir}_bulle');

  @override
  Widget build(BuildContext context) {
    final veil = Container(
      width: size * 0.64,
      height: size * 0.64,
      decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.62)),
    );
    if (!popped) {
      return SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            veil,
            _img('${_dir}_bulle', width: size, height: size),
            child,
          ],
        ),
      );
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reduce ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 520),
      builder: (_, t, _) {
        final frame = t < 0.3 ? '${_dir}_bulle_eclat_1' : (t < 0.6 ? '${_dir}_bulle_eclat_2' : null);
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (frame != null) _img(frame, width: size, height: size),
              if (t >= 0.45)
                Opacity(
                  opacity: ((t - 0.45) / 0.3).clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: 0.7 + 0.5 * t,
                    child: _img('${_dir}_etincelles', width: size, height: size),
                  ),
                ),
              Container(
                width: size * 0.7,
                height: size * 0.7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFFF3C4).withValues(alpha: 0.9),
                  boxShadow: const [BoxShadow(color: Color(0x66FFC94A), blurRadius: 18)],
                ),
              ),
              child,
            ],
          ),
        );
      },
    );
  }
}

// --------------------------------------------------------------- champignon

/// Champignon chanteur de la forêt des rimes, posé à côté d'une carte.
class MushroomSprite extends StatelessWidget {
  const MushroomSprite({super.key, required this.height, this.singing = false, this.phase = 0});

  final double height;
  final bool singing;
  final double phase;

  static const _dir = 'games/foret_rimes/foret_rimes';
  static bool get available => gameArt('${_dir}_champignon');

  @override
  Widget build(BuildContext context) {
    final w = height * 0.8;
    final note = math.sin(phase * 2 * math.pi * 3);
    return SizedBox(
      width: w,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _img(singing ? '${_dir}_champignon_chante' : '${_dir}_champignon', width: w, height: height),
          if (singing)
            Positioned(
              left: -w * 0.25,
              top: -height * (0.12 + 0.05 * note),
              child: Transform.rotate(
                angle: note * 0.2,
                child: _img('${_dir}_note_musique', width: w * 0.36, height: w * 0.36),
              ),
            ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------- dragon

/// Bébé dragon du « dragon des sons », en calques : ailes (battement), queue
/// (balancement), corps (respiration), tête (repos / bouche ouverte quand il
/// mange / contente). Boîte de dessin 1024 × 1100 ; toiles ChatGPT 1024².
/// Tête recalée à 85 % et remontée de 160 px pour que son cou entre dans le
/// col du corps.
class DragonSprite extends StatefulWidget {
  const DragonSprite({super.key, required this.height, this.eating = false, this.happy = false, this.reduce = false});

  final double height;
  final bool eating;
  final bool happy;
  final bool reduce;

  static const _dir = 'games/dragon_sons/dragon_sons_dragon';
  static bool get available => gameArt('${_dir}_corps') && gameArt('${_dir}_tete');
  static const designW = 1024.0, designH = 1100.0;

  @override
  State<DragonSprite> createState() => _DragonSpriteState();
}

class _DragonSpriteState extends State<DragonSprite> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 3));

  @override
  void initState() {
    super.initState();
    if (!widget.reduce) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.height / DragonSprite.designH;
    const d = DragonSprite._dir;
    final head = widget.eating ? '${d}_tete_bouche_ouverte' : (widget.happy ? '${d}_tete_contente' : '${d}_tete');
    return SizedBox(
      width: DragonSprite.designW * s,
      height: widget.height,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) {
          final p = _c.value * 2 * math.pi;
          final flap = math.sin(p * 2);
          Widget layer(String id, {double y = 120, double x = 0, double size = 1024}) => Positioned(
            left: x * s,
            top: y * s,
            child: _img(id, width: size * s, height: size * s),
          );
          return Stack(
            clipBehavior: Clip.none,
            children: [
              // Ailes : léger battement (une seule image pour les deux ailes).
              Positioned(
                left: 0,
                top: 120 * s,
                child: Transform(
                  alignment: const Alignment(0, -0.02),
                  transform: Matrix4.diagonal3Values(1 + 0.05 * flap, 1 - 0.03 * flap, 1),
                  child: _img('${d}_ailes', width: 1024 * s, height: 1024 * s),
                ),
              ),
              // Queue : balancement autour de sa base (vers 600, 760).
              Positioned(
                left: 0,
                top: 120 * s,
                child: Transform.rotate(
                  alignment: const Alignment(600 / 512 - 1, 760 / 512 - 1),
                  angle: math.sin(p) * 0.09,
                  child: _img('${d}_queue', width: 1024 * s, height: 1024 * s),
                ),
              ),
              layer('${d}_corps'),
              // Tête : petit hochement ; plus marqué quand il mange.
              Positioned(
                left: 77 * s,
                top: (-40 + (widget.eating ? -18 : 6 * math.sin(p))) * s,
                child: Transform.rotate(
                  alignment: const Alignment(0, 0.6),
                  angle: widget.eating ? -0.05 : 0.025 * math.sin(p),
                  child: _img(head, width: 870 * s, height: 870 * s),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Panier de tri du dragon des sons (« autre son »).
class SortBasketSprite extends StatelessWidget {
  const SortBasketSprite({super.key, required this.size});
  final double size;
  static const id = 'games/dragon_sons/dragon_sons_panier_tri';
  static bool get available => gameArt(id);
  @override
  Widget build(BuildContext context) => _img(id, width: size, height: size);
}

// -------------------------------------------------------------------- train

/// Roues qui tournent pendant [rolling] (départ du train).
class _Wheel extends StatelessWidget {
  const _Wheel(this.id, this.size, this.rolling);
  final String id;
  final double size;
  final bool rolling;
  @override
  Widget build(BuildContext context) {
    final wheel = _img(id, width: size, height: size);
    if (!rolling) return wheel;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: -5),
      duration: const Duration(milliseconds: 1500),
      curve: Curves.easeInCubic,
      builder: (_, turns, child) => Transform.rotate(angle: turns * 2 * math.pi, child: child),
      child: wheel,
    );
  }
}

/// Locomotive du train des syllabes (tournée vers la gauche) : trois grandes
/// roues derrière les arches, fumée quand le train part.
/// Boîte de dessin = toile ChatGPT 768 × 512.
class LocomotiveSprite extends StatelessWidget {
  const LocomotiveSprite({super.key, required this.height, this.rolling = false});
  final double height;
  final bool rolling;

  static const _dir = 'games/train_syllabes/train_syllabes';
  static bool get available => gameArt('${_dir}_locomotive') && gameArt('${_dir}_wagon');

  @override
  Widget build(BuildContext context) {
    final s = height / 512;
    return SizedBox(
      width: 768 * s,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final cx in const [292.0, 460.0, 612.0])
            Positioned(
              left: (cx - 66) * s,
              top: (445 - 66) * s,
              child: _Wheel('${_dir}_locomotive_roue', 132 * s, rolling),
            ),
          _img('${_dir}_locomotive', width: 768 * s, height: height),
          if (rolling)
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 1400),
              builder: (_, t, _) => Stack(
                clipBehavior: Clip.none,
                children: [
                  for (var k = 0; k < 3; k++)
                    if (t > k * 0.2)
                      Positioned(
                        left: (150 + (t - k * 0.2) * 260) * s,
                        top: (-60 - (t - k * 0.2) * 160) * s,
                        child: Opacity(
                          opacity: (1 - (t - k * 0.2)).clamp(0.0, 1.0),
                          child: _img('${_dir}_fumee', width: (150 + k * 30) * s, height: (150 + k * 30) * s),
                        ),
                      ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Wagon illustré : la syllabe s'écrit dans le cartouche crème.
/// Toile 512 × 384 ; wagon utile 16–495 × 93–295, cartouche 120,165 – 390,260.
class WagonSprite extends StatelessWidget {
  const WagonSprite({
    super.key,
    required this.width,
    required this.child,
    this.rolling = false,
    this.glow,
    this.dim = false,
  });

  final double width;
  final Widget child;
  final bool rolling;
  final Color? glow;
  final bool dim;

  static const _dir = 'games/train_syllabes/train_syllabes';

  /// Hauteur utile (wagon + roues) pour une largeur donnée.
  static double heightFor(double width) => width * 250 / 480;

  /// Cartouche du texte, en fractions de la largeur utile.
  static const slot = Rect.fromLTWH(120, 165, 270, 95);

  @override
  Widget build(BuildContext context) {
    final s = width / 480;
    return SizedBox(
      width: width,
      height: heightFor(width),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Halo qui épouse la silhouette du wagon (et non un rectangle).
          if (glow != null)
            Positioned(
              left: -16 * s,
              top: -93 * s,
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 6 + 10 * s, sigmaY: 6 + 10 * s),
                child: ColorFiltered(
                  colorFilter: ColorFilter.mode(glow!, BlendMode.srcIn),
                  child: Transform.scale(
                    scale: 1.06,
                    child: _img('${_dir}_wagon', width: 512 * s, height: 384 * s),
                  ),
                ),
              ),
            ),
          for (final cx in const [150.0, 360.0])
            Positioned(
              left: (cx - 16 - 50) * s,
              top: (300 - 93 - 50) * s,
              child: _Wheel('${_dir}_wagon_roue', 100 * s, rolling),
            ),
          Positioned(
            left: -16 * s,
            top: -93 * s,
            child: Opacity(
              opacity: dim ? 0.55 : 1,
              child: _img('${_dir}_wagon', width: 512 * s, height: 384 * s),
            ),
          ),
          Positioned(
            left: (slot.left - 16) * s,
            top: (slot.top - 93) * s,
            width: slot.width * s,
            height: slot.height * s,
            child: child,
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------------- coffre

/// Coffre des coffres secrets : fermé, puis ouvert sur la bonne réponse.
/// Le contenu s'écrit dans le cartouche lavande (même place sur les deux
/// toiles 512 × 448, relevée sur les images). La clé se pose sur la serrure
/// du coffre choisi.
class ChestSprite extends StatelessWidget {
  const ChestSprite({super.key, required this.width, required this.child, this.open = false, this.keyed = false});

  final double width;
  final Widget child;
  final bool open;
  final bool keyed;

  static const _dir = 'games/coffres_secrets/coffres_secrets';
  static bool get available => gameArt('${_dir}_coffre_ferme') && gameArt('${_dir}_coffre_ouvert');
  static double heightFor(double width) => width * 448 / 512;

  /// Cartouche commun aux deux états (intersection des deux relevés).
  static const slot = Rect.fromLTRB(118, 184, 400, 274);

  @override
  Widget build(BuildContext context) {
    final s = width / 512;
    return SizedBox(
      width: width,
      height: heightFor(width),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Les deux toiles partagent la base et la charnière : on change
          // d'image d'un coup, sans fondu (un fondu montrerait deux couvercles).
          _img(open ? '${_dir}_coffre_ouvert' : '${_dir}_coffre_ferme', width: width, height: heightFor(width)),
          Positioned(
            left: slot.left * s,
            top: slot.top * s,
            width: slot.width * s,
            height: slot.height * s,
            child: child,
          ),
          if (keyed && !open && gameArt('${_dir}_cle'))
            Positioned(
              left: 268 * s,
              top: 250 * s,
              child: Transform.rotate(
                angle: -0.5,
                child: _img('${_dir}_cle', width: 150 * s, height: 150 * s),
              ),
            ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------------- cloche

/// Cloche des mots magiques. Le battant (toile séparée, même cadrage 512 × 640)
/// est descendu de 24 px et découpé dans l'ouverture de la cloche : seule sa
/// boule dépasse sous la robe, comme une vraie cloche vue de face.
class BellSprite extends StatelessWidget {
  const BellSprite({super.key, required this.height, this.swing = 0});

  final double height;

  /// Angle du balancement, en radians (0 au repos).
  final double swing;

  static const _dir = 'games/mots_magiques/mots_magiques';
  static bool get available => gameArt('${_dir}_cloche');
  static double widthFor(double height) => height * 512 / 640;

  @override
  Widget build(BuildContext context) {
    final s = height / 640;
    final w = widthFor(height);
    return SizedBox(
      width: w,
      height: height,
      child: Transform.rotate(
        // La cloche entière oscille autour de son anneau ; le battant, en
        // retard, oscille un peu plus fort.
        angle: swing * 0.35,
        alignment: const Alignment(0, -0.62),
        child: Stack(
          children: [
            _img('${_dir}_cloche', width: w, height: height),
            if (gameArt('${_dir}_cloche_battant'))
              Positioned.fill(
                child: ClipPath(
                  clipper: _BellMouth(),
                  child: Transform.rotate(
                    angle: swing,
                    alignment: Alignment(0, (400 / 640) * 2 - 1),
                    child: Transform.translate(
                      offset: Offset(0, 24 * s),
                      child: _img('${_dir}_cloche_battant', width: w, height: height),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Ouverture de la cloche (ellipse relevée sur la toile 512 × 640).
class _BellMouth extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final sx = size.width / 512, sy = size.height / 640;
    return Path()..addOval(Rect.fromLTRB(104 * sx, 428 * sy, 408 * sx, 520 * sy));
  }

  @override
  bool shouldReclip(_BellMouth oldClipper) => false;
}

// ------------------------------------------------------------------ lettres mobiles

/// Tuile de lettre illustrée (cube de l'atelier, tuile de la fée) : la lettre
/// s'écrit dans la zone crème ; l'image garde ses proportions, posée en bas.
class LetterTileSprite extends StatelessWidget {
  final String activity;
  final Size size;
  final Widget Function(double w, double h) label;
  final Color? glow;
  final bool dim;
  const LetterTileSprite({
    super.key,
    required this.activity,
    required this.size,
    required this.label,
    this.glow,
    this.dim = false,
  });

  static String? idFor(String activity) => switch (activity) {
    'atelier_lettres' => 'games/atelier_lettres/atelier_lettres_cube_lettre',
    'dictee_fee' => 'games/dictee_fee/dictee_fee_tuile_lettre',
    _ => null,
  };
  static bool availableFor(String activity) {
    final id = idFor(activity);
    return id != null && gameArt(id);
  }

  /// Zone crème (fraction de l'image carrée), mesurée sur les fichiers du lot 04C.
  static Rect _zone(String activity) => activity == 'atelier_lettres'
      ? const Rect.fromLTRB(0.19, 0.27, 0.81, 0.83)
      : const Rect.fromLTRB(0.18, 0.22, 0.81, 0.81);

  @override
  Widget build(BuildContext context) {
    final side = math.min(size.width, size.height);
    final z = _zone(activity);
    return SizedBox(
      width: size.width,
      height: size.height,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: SizedBox.square(
          dimension: side,
          child: Stack(
            children: [
              if (glow != null)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(side * 0.18),
                      boxShadow: [BoxShadow(color: glow!.withValues(alpha: 0.85), blurRadius: 16, spreadRadius: 2)],
                    ),
                  ),
                ),
              Positioned.fill(
                child: Opacity(
                  opacity: dim ? 0.7 : 1,
                  child: _img(idFor(activity)!, fit: BoxFit.contain),
                ),
              ),
              Positioned(
                left: z.left * side,
                top: z.top * side,
                width: z.width * side,
                height: z.height * side,
                child: Center(child: label(z.width * side * 0.92, z.height * side * 0.9)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// La fée de la dictée : ailes qui battent derrière elle (toile commune 512 × 640).
class FairySprite extends StatefulWidget {
  final double height;
  final bool reduceMotion;
  const FairySprite({super.key, required this.height, this.reduceMotion = false});
  static const _dir = 'games/dictee_fee/dictee_fee_fee';
  static bool get available => gameArt(_dir) && gameArt('${_dir}_ailes');
  @override
  State<FairySprite> createState() => _FairySpriteState();
}

class _FairySpriteState extends State<FairySprite> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  @override
  void initState() {
    super.initState();
    if (!widget.reduceMotion) _c.repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.height, w = h * 512 / 640;
    return SizedBox(
      width: w,
      height: h,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final v = Curves.easeInOut.transform(_c.value);
          return Stack(
            children: [
              // Les ailes battent autour de leur attache (milieu du dos).
              Positioned.fill(
                child: Transform(
                  alignment: const Alignment(0.03, -0.24),
                  transform: Matrix4.diagonal3Values(1 - 0.22 * v, 1, 1),
                  child: _img('${FairySprite._dir}_ailes'),
                ),
              ),
              Positioned.fill(
                child: Transform.translate(offset: Offset(0, -h * 0.012 * v), child: _img(FairySprite._dir)),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ------------------------------------------------------------------ puzzle des phrases

/// Pièce de puzzle illustrée (début : tenon à droite ; milieu ; fin : encoche
/// à gauche). Étirée en 9-slice : tenon et encoche gardent leur forme.
class PuzzlePieceSprite extends StatelessWidget {
  final int kind; // 0 début, 1 milieu, 2 fin
  final Size size;
  final Widget? child;
  final Color? glow;
  final double opacity;
  const PuzzlePieceSprite({super.key, required this.kind, required this.size, this.child, this.glow, this.opacity = 1});

  static const _dir = 'games/puzzle_phrases/puzzle_phrases_piece';
  static bool get available => gameArt('${_dir}_debut') && gameArt('${_dir}_milieu') && gameArt('${_dir}_fin');
  static String _id(int k) => '${_dir}_${const ['debut', 'milieu', 'fin'][k]}';

  /// Largeur supplémentaire à prévoir pour le tenon et l'encoche.
  static double extraWidth(double h) => h * 0.95;

  @override
  Widget build(BuildContext context) {
    final a = AssetRegistry.instance.find(_id(kind));
    final ih = a?.size.height ?? 160.0;
    final sl = a?.centerSlice;
    final iw = a?.size.width ?? 476.0;
    final k = size.height / ih;
    final left = (sl?.left ?? 70) * k, right = (iw - (sl?.right ?? iw - 90)) * k;
    return SizedBox(
      width: size.width,
      height: size.height,
      child: Stack(
        children: [
          if (glow != null)
            Positioned(
              left: left * 0.4,
              right: right * 0.6,
              top: 4,
              bottom: 4,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(size.height * 0.2),
                  boxShadow: [BoxShadow(color: glow!.withValues(alpha: 0.85), blurRadius: 14, spreadRadius: 2)],
                ),
              ),
            ),
          Positioned.fill(
            child: Opacity(
              opacity: opacity,
              child: FittedBox(
                fit: BoxFit.fill,
                child: SizedBox(width: size.width / k, height: ih, child: _img(_id(kind))),
              ),
            ),
          ),
          if (child != null)
            Positioned(
              left: left * 0.75,
              right: right * 0.85,
              top: size.height * 0.16,
              bottom: size.height * 0.18,
              child: Center(child: child),
            ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ livre en désordre

/// Médaillon illustré où s'écrit le numéro de l'étape (chronologie).
class ChronoBadge extends StatelessWidget {
  final int number;
  final double size;
  final Color ink;
  const ChronoBadge({super.key, required this.number, required this.size, required this.ink});
  static const id = 'games/chronologie/chronologie_vignette';
  static bool get available => gameArt(id);
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Stack(
      children: [
        Positioned(
          left: size * 0.2,
          top: size * 0.3,
          width: size * 0.6,
          height: size * 0.48,
          child: DecoratedBox(
            decoration: BoxDecoration(color: const Color(0xFFFFF5E3), borderRadius: BorderRadius.circular(size * 0.16)),
          ),
        ),
        Positioned.fill(child: _img(id)),
        Positioned(
          left: 0,
          right: 0,
          top: size * 0.28,
          height: size * 0.52,
          child: Center(
            child: Text(
              '$number',
              style: TextStyle(fontFamily: 'Andika', fontSize: size * 0.36, fontWeight: FontWeight.w700, color: ink),
            ),
          ),
        ),
      ],
    ),
  );
}
