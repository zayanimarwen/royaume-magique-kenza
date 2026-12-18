part of 'castle.dart';

/// Château illustré (lot 05) : calques recadrés posés dans une toile
/// 1536×1024 (champ `canvasRect` du manifeste).
///
/// Ordre, de l'arrière vers l'avant : lointain, socle, morceaux de ruine encore
/// debout, pièces réparées, fontaine endormie, décorations, premier plan.
/// Chaque morceau de ruine disparaît avec la pièce qui le remplace ; les trous
/// des pièces (fenêtres, piliers) sont déjà comblés en « endormi » à
/// l'empaquetage, si bien qu'aucune étape ne laisse voir le ciel à travers.
class IllustratedCastle extends StatefulWidget {
  const IllustratedCastle({
    super.key,
    required this.restoredParts,
    required this.decorations,
    required this.palette,
    this.clock,
    this.scenery = true,
  });

  final int restoredParts;
  final Set<String> decorations;
  final CastlePalette palette;

  /// Horloge des animations ; null = image fixe (mouvement réduit).
  final ArtClock? clock;

  /// Collines lointaines et fleurs du premier plan.
  final bool scenery;

  static const Size canvas = Size(1536, 1024);
  static const _dir = 'worlds/chateau/chateau_';

  static const partNames = [
    '01_porte',
    '02_mur_gauche',
    '03_mur_droite',
    '04_tour_gauche',
    '05_tour_droite',
    '06_donjon',
    '07_toits',
    '08_fenetres',
    '09_pont_levis',
    '10_drapeaux',
    '11_fontaine',
    '12_arc_en_ciel',
  ];

  /// Morceaux de ruine : chacun disparaît quand la pièce de même numéro est réparée.
  static const ruinPieces = [1, 2, 3, 4, 5, 6, 8, 9];

  static String part(int n) => '$_dir${'partie_'}${partNames[n - 1]}';
  static String ruin(int n) => '${_dir}ruine_${n.toString().padLeft(2, '0')}';

  static bool available([AssetRegistry? registry]) {
    final r = registry ?? AssetRegistry.instance;
    return r.has('${_dir}socle') && r.has(part(1)) && r.has(part(12)) && r.has(ruin(6));
  }

  /// Drapeaux illustrés : réparés, ou achetés une fois les toits en place
  /// (les mâts reposent sur les toits).
  static bool flagsVisible(int restored, Set<String> deco) =>
      restored >= 10 || (restored >= 7 && (deco.contains('flags_hearts') || deco.contains('flags_stars')));

  /// Décorations illustrées (lot 05B) : surimpressions sur la toile du château.
  /// Les feux d'artifice sont découpés en 4 gerbes qui scintillent chacune.
  static const decoImages = <String, String>{
    'flags_hearts': 'drapeaux_coeurs',
    'flags_stars': 'drapeaux_etoiles',
    'lanterns': 'lanternes',
    'flower_boxes': 'jardinieres',
    'garland': 'guirlande',
    'balloons': 'ballons',
    'topiary': 'buissons_tailles',
    'pond_swans': 'cygnes',
    'statue_unicorn': 'statue_licorne',
  };
  static const fireworkBursts = 4;

  static String deco(String key) => '${_dir}deco_${decoImages[key]}';
  static String firework(int i) => '${_dir}deco_feux_artifice_$i';

  /// Vrai si la décoration [key] a son illustration au registre.
  static bool hasDecoImage(String key, [AssetRegistry? registry]) {
    final r = registry ?? AssetRegistry.instance;
    if (key == 'fireworks') return r.has(firework(1));
    final img = decoImages[key];
    return img != null && r.has(deco(key));
  }

  /// Drapeau à emblème choisi (les cœurs l'emportent si les deux sont achetés).
  static String? flagEmblem(Set<String> deco) => deco.contains('flags_hearts')
      ? 'flags_hearts'
      : deco.contains('flags_stars')
      ? 'flags_stars'
      : null;

  /// Décorations qui restent dessinées par [CastlePainter] : celles sans
  /// illustration, et les petits mâts provisoires tant que les toits manquent.
  static Set<String> paintedDecorations(int restored, Set<String> deco, [AssetRegistry? registry]) => {
    for (final k in deco)
      if (!hasDecoImage(k, registry) || ((k == 'flags_hearts' || k == 'flags_stars') && !flagsVisible(restored, deco)))
        k,
  };

  static bool fountainVisible(int restored, Set<String> deco) => restored >= 11 || deco.contains('fountain');
  static bool rainbowVisible(int restored, Set<String> deco) => restored >= 12 || deco.contains('rainbow');

  @override
  State<IllustratedCastle> createState() => _IllustratedCastleState();
}

class _IllustratedCastleState extends State<IllustratedCastle> with SingleTickerProviderStateMixin {
  /// Apparition des pièces réparées pendant que l'écran est ouvert.
  late final AnimationController _appear = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  int _from = -1;

  @override
  void didUpdateWidget(covariant IllustratedCastle old) {
    super.didUpdateWidget(old);
    if (widget.restoredParts > old.restoredParts && widget.clock != null) {
      _from = old.restoredParts;
      _appear.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _appear.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        const cv = IllustratedCastle.canvas;
        var w = c.maxWidth;
        var h = c.maxHeight;
        if (!w.isFinite && !h.isFinite) w = cv.width / 4;
        if (!w.isFinite) w = h * cv.width / cv.height;
        if (!h.isFinite) h = w * cv.height / cv.width;
        final s = math.min(w / cv.width, h / cv.height);
        final box = Size(cv.width * s, cv.height * s);
        return SizedBox(
          width: c.maxWidth.isFinite ? c.maxWidth : box.width,
          height: c.maxHeight.isFinite ? c.maxHeight : box.height,
          child: Center(
            child: SizedBox.fromSize(
              size: box,
              child: AnimatedBuilder(animation: _appear, builder: (context, _) => _layers(context, s, box)),
            ),
          ),
        );
      },
    );
  }

  Widget _layers(BuildContext context, double s, Size box) {
    final reg = AssetRegistry.instance;
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 2.0;
    final restored = widget.restoredParts;
    final deco = widget.decorations;
    final animating = _appear.isAnimating && _from >= 0;
    final t = Curves.easeInOut.transform(_appear.value);

    bool appearing(int n) => animating && n > _from && n <= restored;

    /// La pièce nouvelle se peint d'abord par-dessus la ruine, encore opaque
    /// (jamais de trou à travers lequel voir le fond) ; puis les restes de
    /// ruine qui dépassent s'effacent.
    double partOpacity(int n) => appearing(n) ? math.min(1.0, t * 2) : 1.0;
    final ruinFade = math.max(0.0, 1 - (t - 0.5) * 2).clamp(0.0, 1.0);

    Widget layer(String id, {double opacity = 1, double grow = 0}) {
      final a = reg.find(id);
      final r = a?.canvasRect;
      if (a == null || r == null || opacity <= 0) return const SizedBox.shrink();
      final rect = Rect.fromLTWH(r.left * s, r.top * s, r.width * s, r.height * s);
      Widget img = Image(
        image: reg.provider(id, cacheWidth: (rect.width * dpr).ceil().clamp(1, a.size.width.ceil()))!,
        fit: BoxFit.fill,
        gaplessPlayback: true,
        excludeFromSemantics: true,
      );
      if (opacity < 1) img = Opacity(opacity: opacity, child: img);
      if (grow > 0) img = Transform.scale(scale: 1 + grow, alignment: Alignment.bottomCenter, child: img);
      return Positioned.fromRect(key: ValueKey(id), rect: rect, child: img);
    }

    final clock = widget.clock;

    /// Calque de décoration animé par l'horloge (immobile en mouvement réduit).
    Widget moving(String id, ({double dx, double dy, double scale, double opacity}) Function(double t) motion) {
      if (clock == null) return layer(id);
      return AnimatedBuilder(
        key: ValueKey('anim_$id'),
        animation: clock.controller,
        builder: (context, _) {
          final m = motion(clock.seconds);
          final base = layer(id, opacity: m.opacity);
          if (base is! Positioned) return const SizedBox.shrink();
          return Positioned(
            left: base.left! + m.dx * s,
            top: base.top! + m.dy * s,
            width: base.width,
            height: base.height,
            child: Transform.scale(scale: m.scale, child: base.child),
          );
        },
      );
    }

    final children = <Widget>[];
    // Feux d'artifice : derrière tout le château (ciel).
    if (deco.contains('fireworks') && IllustratedCastle.hasDecoImage('fireworks', reg)) {
      for (var i = 1; i <= IllustratedCastle.fireworkBursts; i++) {
        children.add(
          moving(IllustratedCastle.firework(i), (t) {
            final ph = ((t / 2.6) + i * 0.27) % 1.0;
            final pulse = math.sin(ph * math.pi);
            return (dx: 0, dy: 0, scale: 0.86 + 0.14 * pulse, opacity: 0.35 + 0.65 * pulse);
          }),
        );
      }
    }
    if (widget.scenery) children.add(layer('${IllustratedCastle._dir}far'));
    children.add(layer('${IllustratedCastle._dir}socle'));
    for (final n in IllustratedCastle.ruinPieces) {
      if (n > restored) {
        children.add(layer(IllustratedCastle.ruin(n)));
      } else if (appearing(n)) {
        children.add(layer(IllustratedCastle.ruin(n), opacity: ruinFade));
      }
    }
    for (var n = 1; n <= castlePartCount; n++) {
      final visible = switch (n) {
        10 => IllustratedCastle.flagsVisible(restored, deco),
        11 => IllustratedCastle.fountainVisible(restored, deco),
        12 => IllustratedCastle.rainbowVisible(restored, deco),
        _ => n <= restored,
      };
      if (!visible) continue;
      if (n == 11 && appearing(11)) {
        // Sous la fontaine qui se colore, la fontaine de pierre reste en place.
        children.add(layer('${IllustratedCastle._dir}fontaine_endormie', opacity: ruinFade));
      }
      final o = partOpacity(n);
      // Drapeaux à emblème : l'illustration remplace les drapeaux standard (mêmes mâts, jamais les deux).
      final emblem = n == 10 ? IllustratedCastle.flagEmblem(deco) : null;
      final id = emblem != null && IllustratedCastle.hasDecoImage(emblem, reg)
          ? IllustratedCastle.deco(emblem)
          : IllustratedCastle.part(n);
      children.add(layer(id, opacity: o, grow: o < 1 ? 0.06 * (1 - o) : 0));
    }
    if (!IllustratedCastle.fountainVisible(restored, deco)) {
      children.add(layer('${IllustratedCastle._dir}fontaine_endormie'));
    }
    // Décorations illustrées, devant leur support.
    for (final k in const ['statue_unicorn', 'topiary', 'flower_boxes', 'garland', 'lanterns']) {
      if (deco.contains(k) && IllustratedCastle.hasDecoImage(k, reg)) children.add(layer(IllustratedCastle.deco(k)));
    }
    if (deco.contains('pond_swans') && IllustratedCastle.hasDecoImage('pond_swans', reg)) {
      children.add(
        moving(
          IllustratedCastle.deco('pond_swans'),
          (t) => (dx: 5 * math.sin(2 * math.pi * t / 6), dy: 0.0, scale: 1.0, opacity: 1.0),
        ),
      );
    }
    if (deco.contains('balloons') && IllustratedCastle.hasDecoImage('balloons', reg)) {
      children.add(
        moving(
          IllustratedCastle.deco('balloons'),
          (t) => (dx: 0.0, dy: 4 * math.sin(2 * math.pi * t / 3.2), scale: 1.0, opacity: 1.0),
        ),
      );
    }
    children.add(
      Positioned.fill(
        child: IgnorePointer(
          child: clock == null
              ? CustomPaint(painter: _decor(null))
              : AnimatedBuilder(
                  animation: clock.controller,
                  builder: (context, _) => CustomPaint(painter: _decor(clock.seconds)),
                ),
        ),
      ),
    );
    if (animating) {
      children.add(
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: _SparklePainter(t: _appear.value)),
          ),
        ),
      );
    }
    if (widget.scenery) children.add(layer('${IllustratedCastle._dir}near'));
    return Stack(clipBehavior: Clip.none, children: children);
  }

  CastlePainter _decor(double? seconds) => CastlePainter(
    restored: widget.restoredParts,
    decorations: IllustratedCastle.paintedDecorations(widget.restoredParts, widget.decorations),
    palette: widget.palette,
    t: seconds,
    illustrated: true,
  );
}

/// Pluie d'étincelles sur le château pendant qu'une pièce apparaît.
class _SparklePainter extends CustomPainter {
  _SparklePainter({required this.t});
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(7);
    final fade = t < 0.8 ? 1.0 : (1 - t) / 0.2;
    for (var i = 0; i < 26; i++) {
      final x = (0.18 + 0.64 * rnd.nextDouble()) * size.width;
      final y0 = (0.15 + 0.55 * rnd.nextDouble()) * size.height;
      final ph = (t * 1.6 + rnd.nextDouble()) % 1.0;
      final y = y0 + ph * size.height * 0.08;
      final r = size.width * (0.006 + 0.01 * math.sin(ph * math.pi));
      final col = i.isEven ? const Color(0xFFFFE27A) : const Color(0xFFFFFFFF);
      canvas.drawPath(artSparklePath(Offset(x, y), r), artFillPaint(artAlpha(col, fade * math.sin(ph * math.pi))));
    }
  }

  @override
  bool shouldRepaint(covariant _SparklePainter old) => old.t != t;
}

/// Petit château de l'écran de fin de partie : il passe de [before] à
/// [after] pièces sous les yeux de l'enfant (étincelles).
class CastleRestoreBadge extends StatefulWidget {
  const CastleRestoreBadge({
    super.key,
    required this.before,
    required this.after,
    required this.fallback,
    this.width = 96,
    this.reduceMotion = false,
    this.delay = const Duration(milliseconds: 1300),
  });

  final int before, after;
  final Widget fallback;
  final double width;
  final bool reduceMotion;
  final Duration delay;

  @override
  State<CastleRestoreBadge> createState() => _CastleRestoreBadgeState();
}

class _CastleRestoreBadgeState extends State<CastleRestoreBadge> with SingleTickerProviderStateMixin {
  late final ArtClock _clock = ArtClock(this, running: !widget.reduceMotion);
  late int _shown = widget.reduceMotion ? widget.after : widget.before;

  @override
  void initState() {
    super.initState();
    if (!widget.reduceMotion) {
      Future.delayed(widget.delay, () {
        if (mounted) setState(() => _shown = widget.after);
      });
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!IllustratedCastle.available()) return widget.fallback;
    return SizedBox(
      width: widget.width,
      height: widget.width * IllustratedCastle.canvas.height / IllustratedCastle.canvas.width,
      child: IllustratedCastle(
        restoredParts: _shown.clamp(0, castlePartCount),
        decorations: const {},
        palette: CastlePalette.pink,
        clock: widget.reduceMotion ? null : _clock,
        scenery: false,
      ),
    );
  }
}
