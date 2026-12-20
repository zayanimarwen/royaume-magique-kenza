/// Mécanique « remettre dans l'ordre » avec ses habillages : train des
/// syllabes, lettres mobiles, puzzle de phrases, escalier des nombres,
/// livre en désordre.
///
/// Interaction double pour la motricité fine : glisser-déposer OU toucher
/// (toucher une pièce = elle va dans la première case libre ; toucher une case
/// remplie = la pièce revient). Vérification automatique quand toutes les
/// cases sont remplies ; les pièces mal placées sont signalées doucement puis
/// reviennent. Après 3 vérifications ratées, une pièce est posée en aide.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/themes.dart';
import '../../core/pedagogy/exercise.dart';
import '../../ui/art/luna.dart';
import '../../ui/art/props.dart';
import '../../ui/graphics/graphic_image.dart';
import '../../ui/widgets/face_view.dart';
import '../activities.dart';
import '../bridge.dart';
import 'game_sprites.dart';
import 'stimulus.dart';
import '../../ui/design/nav_icon.dart';

/// Graine stable (indépendante de la plateforme et de l'exécution) pour des
/// mélanges reproductibles.
int stableSeed(String s) {
  var h = 17;
  for (final c in s.codeUnits) {
    h = (h * 31 + c) & 0x3FFFFFFF;
  }
  return h;
}

/// Orange doux pour signaler une pièce mal placée (jamais de rouge).
const misplacedColor = Color(0xFFFFA94D);

const _wagonColors = [Color(0xFF8FC8FF), Color(0xFFFFB3C7), Color(0xFFB7E07A), Color(0xFFFFD36E), Color(0xFFC9A7FF)];
const _magnetColors = [Color(0xFFE8590C), Color(0xFF1C7ED6), Color(0xFF2B8A3E), Color(0xFFD6336C), Color(0xFF7048E8)];

class _Piece {
  final int id;
  final Face face;
  final bool real;
  const _Piece(this.id, this.face, this.real);
}

class _Drag {
  final int pieceId;
  final int? fromSlot;
  const _Drag(this.pieceId, this.fromSlot);
}

class OrderMechanic extends StatefulWidget {
  final GameBridge bridge;
  const OrderMechanic({super.key, required this.bridge});
  @override
  State<OrderMechanic> createState() => _OrderMechanicState();
}

class _OrderMechanicState extends State<OrderMechanic> {
  late final List<_Piece> _pool;
  late final List<int?> _slots;
  final Set<int> _locked = {};
  final Set<int> _misplaced = {};
  int _wrongChecks = 0;
  bool _assisted = false;
  bool _busy = false;
  bool _done = false;
  int? _glow;
  Timer? _returnTimer;

  GameBridge get b => widget.bridge;
  OrderExercise get ex => b.exercise as OrderExercise;
  Skin get skin => b.activity.skin;
  String get _aid => b.activity.id;
  bool get _letterArt => skin == Skin.letters && LetterTileSprite.availableFor(_aid);
  bool get _fairy => _aid == 'dictee_fee' && FairySprite.available;
  bool get _stairArt => skin == Skin.stairs && StairStepSprite.available;
  bool get _puzzleArt => _aid == 'puzzle_phrases' && skin == Skin.sentence && PuzzlePieceSprite.available;
  KingdomTheme get t => b.theme;
  int get n => ex.pieces.length;

  @override
  void initState() {
    super.initState();
    final pieces = [
      for (var i = 0; i < ex.pieces.length; i++) _Piece(i, ex.pieces[i], true),
      for (var i = 0; i < ex.distractors.length; i++) _Piece(ex.pieces.length + i, ex.distractors[i], false),
    ];
    final seed = stableSeed('${ex.prompt}|${ex.pieces.map((f) => f.key).join(',')}');
    pieces.shuffle(math.Random(seed));
    // Jamais déjà rangé : on échange deux vraies pièces si besoin.
    final realOrder = [
      for (final p in pieces)
        if (p.real) p.face.key,
    ];
    if (n > 1 && realOrder.join('\u0000') == ex.pieces.map((f) => f.key).join('\u0000')) {
      final a = pieces.indexWhere((p) => p.real);
      final c = pieces.indexWhere((p) => p.real && p.face.key != pieces[a].face.key);
      if (c >= 0) {
        final tmp = pieces[a];
        pieces[a] = pieces[c];
        pieces[c] = tmp;
      }
    }
    _pool = pieces;
    _slots = List<int?>.filled(n, null);
    b.hintLevel.addListener(_updateGlow);
    _updateGlow(rebuild: false);
  }

  @override
  void dispose() {
    b.hintLevel.removeListener(_updateGlow);
    _returnTimer?.cancel();
    super.dispose();
  }

  // ---------------------------------------------------------------- logique

  _Piece _piece(int id) => _pool.firstWhere((p) => p.id == id);
  bool _placed(int id) => _slots.contains(id);
  String _target(int slot) => ex.pieces[slot].key;
  bool get _canSpeakPieces => ex.mode != ReadingMode.autonomous;

  void _updateGlow({bool rebuild = true}) {
    int? g;
    if (b.hintLevel.value > 0 && !_done) {
      final slot = _slots.indexWhere((s) => s == null);
      if (slot >= 0) {
        for (final p in _pool) {
          if (!_placed(p.id) && p.face.key == _target(slot)) {
            g = p.id;
            break;
          }
        }
      }
    }
    if (g == _glow) return;
    if (rebuild && mounted) {
      setState(() => _glow = g);
    } else {
      _glow = g;
    }
  }

  String get _placeSfx => switch (skin) {
    Skin.train => 'train_chug',
    Skin.stairs => 'step',
    Skin.events => 'page_turn',
    _ => 'snap',
  };

  void _place(int pieceId, int slot, {int? fromSlot}) {
    if (_busy || _done || _locked.contains(slot)) return;
    final occupant = _slots[slot];
    if (occupant == pieceId) return;
    setState(() {
      final prev = fromSlot ?? _slots.indexOf(pieceId);
      if (prev >= 0) _slots[prev] = null;
      _slots[slot] = pieceId;
      // Échange entre deux cases ; sinon l'occupant retourne dans la réserve.
      if (occupant != null && prev >= 0) _slots[prev] = occupant;
    });
    b.sfx(_placeSfx);
    _updateGlow();
    _maybeCheck();
  }

  void _tapPiece(int pieceId) {
    if (_busy || _done || _placed(pieceId)) return;
    final p = _piece(pieceId);
    if (skin != Skin.events && _canSpeakPieces && p.face.speak != null) b.speak(p.face.speak!);
    final slot = _slots.indexWhere((s) => s == null);
    if (slot >= 0) _place(pieceId, slot);
  }

  void _tapSlot(int slot) {
    if (_busy || _done || _locked.contains(slot) || _slots[slot] == null) return;
    setState(() => _slots[slot] = null);
    b.sfx('tap');
    _updateGlow();
  }

  void _returnToTray(int slot) => _tapSlot(slot);

  void _maybeCheck() {
    if (_done || _busy || _slots.any((s) => s == null)) return;
    final wrong = [
      for (var i = 0; i < n; i++)
        if (_piece(_slots[i]!).face.key != _target(i)) i,
    ];
    if (wrong.isEmpty) {
      setState(() {
        _done = true;
        _glow = null;
      });
      if (skin == Skin.train) b.sfx('train_whistle');
      b.finish(errors: _wrongChecks, assisted: _assisted);
      return;
    }
    _wrongChecks++;
    setState(() {
      _busy = true;
      _misplaced
        ..clear()
        ..addAll(wrong);
    });
    b.mistake();
    _returnTimer = Timer(const Duration(milliseconds: 1100), () {
      if (!mounted) return;
      setState(() {
        for (final i in _misplaced) {
          if (!_locked.contains(i)) _slots[i] = null;
        }
        _misplaced.clear();
        _busy = false;
        if (_wrongChecks >= 3) _assist(wrong.first);
      });
      _updateGlow();
      _maybeCheck();
    });
  }

  /// Aide visuelle : pose la bonne pièce dans la première case fautive.
  void _assist(int slot) {
    if (_slots[slot] != null) return;
    _Piece? best;
    for (final p in _pool) {
      if (!_placed(p.id) && p.face.key == _target(slot) && (best == null || (p.real && !best.real))) best = p;
    }
    if (best == null) return;
    _slots[slot] = best.id;
    _locked.add(slot);
    _assisted = true;
    b.sfx('magic_wand');
  }

  // ------------------------------------------------------------------ rendu

  String get _model => ex.pieces.map((f) => f.text ?? '').join(ex.joiner);

  bool get _showModel =>
      skin == Skin.letters && ex.showModel && ex.stimulus?.text != _model && _model.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final h = box.maxHeight;
        final hasStim = ex.stimulus != null || (ex.mode != ReadingMode.autonomous && ex.stimulusSpeak != null);
        // Téléphone en paysage : la consigne passe à gauche, le train garde
        // toute la hauteur (sinon wagons et pancartes deviennent minuscules).
        if ((skin == Skin.train || skin == Skin.letters) && hasStim && !_showModel && w > h * 1.5 && h < 460) {
          final side = (w * 0.26).clamp(150.0, 240.0);
          final geo = _Geo.compute(this, w - side, h, false);
          return Row(
            children: [
              SizedBox(
                width: side,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_fairy) FairySprite(height: math.min(h * 0.32, 130.0), reduceMotion: b.reduceMotion),
                      StimulusArea(bridge: b, maxHeight: math.min(h * (_fairy ? 0.4 : 0.55), 170.0)),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    Expanded(flex: 5, child: _board(geo)),
                    Expanded(flex: 4, child: _tray(geo)),
                  ],
                ),
              ),
            ],
          );
        }
        final stimH = hasStim ? (h * 0.22).clamp(92.0, 170.0) : 0.0;
        final modelH = _showModel ? (h * 0.1).clamp(40.0, 72.0) : 0.0;
        final rest = math.max(120.0, h - stimH - modelH - (hasStim ? 12 : 8));
        final landscapeEvents = skin == Skin.events && w > h;
        final geo = _Geo.compute(this, w, rest, landscapeEvents);
        final board = _board(geo);
        final tray = _tray(geo);
        return Column(
          children: [
            if (hasStim && _fairy)
              SizedBox(
                height: stimH,
                child: Row(
                  children: [
                    FairySprite(height: stimH, reduceMotion: b.reduceMotion),
                    Expanded(
                      child: StimulusArea(bridge: b, maxHeight: stimH),
                    ),
                  ],
                ),
              )
            else if (hasStim)
              StimulusArea(bridge: b, maxHeight: stimH)
            else
              const SizedBox(height: 8),
            if (_showModel)
              SizedBox(
                height: modelH,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: ReadingText(_model, size: modelH * 0.8, color: t.ink),
                ),
              ),
            Expanded(
              child: landscapeEvents
                  ? Row(
                      children: [
                        Expanded(child: tray),
                        Expanded(child: board),
                      ],
                    )
                  : Column(
                      children: [
                        Expanded(flex: skin == Skin.events ? 1 : 5, child: board),
                        Expanded(flex: skin == Skin.events ? 1 : 4, child: tray),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _fit(Widget child) => Padding(
    padding: const EdgeInsets.all(6),
    child: Center(
      child: FittedBox(fit: BoxFit.scaleDown, child: child),
    ),
  );

  // ---- plateau

  Widget _board(_Geo g) {
    switch (skin) {
      case Skin.train:
        final row = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: _trainArt
                      ? LocomotiveSprite(
                          height: WagonSprite.heightFor(g.tileW) * 1.4,
                          rolling: _done && !b.reduceMotion,
                        )
                      : Prop(kind: PropKind.locomotive, size: g.tileH * 1.25),
                ),
                for (final f in ex.fixedPrefix ?? const <Face>[]) _gap(_fixedTile(f, g)),
                for (var i = 0; i < n; i++) _gap(_slot(i, g)),
                for (final f in ex.fixedSuffix ?? const <Face>[]) _gap(_fixedTile(f, g)),
              ],
            ),
            if (!_trainArt)
              Container(
                height: 8,
                width: g.tileW * (n + (ex.fixedPrefix?.length ?? 0) + (ex.fixedSuffix?.length ?? 0) + 1.6) + 16,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(color: const Color(0xFF9C6B4E), borderRadius: BorderRadius.circular(4)),
              ),
          ],
        );
        return _fit(
          AnimatedSlide(
            // La locomotive illustrée regarde à gauche : le train part à gauche.
            offset: _done && !b.reduceMotion ? Offset(_trainArt ? -1.8 : 1.8, 0) : Offset.zero,
            duration: const Duration(milliseconds: 1500),
            curve: Curves.easeInCubic,
            child: row,
          ),
        );
      case Skin.letters:
        return _fit(
          CustomPaint(
            painter: _RuledPainter(t.secondary),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: g.tileH * 0.08),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final f in ex.fixedPrefix ?? const <Face>[]) _gap(_fixedTile(f, g)),
                  for (var i = 0; i < n; i++) _gap(_slot(i, g)),
                  for (final f in ex.fixedSuffix ?? const <Face>[]) _gap(_fixedTile(f, g)),
                ],
              ),
            ),
          ),
        );
      case Skin.stairs:
        return _fit(_stairs(g));
      case Skin.events:
        return _fit(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < n; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (ChronoBadge.available)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChronoBadge(number: i + 1, size: 62, ink: t.ink),
                        )
                      else
                        Container(
                          width: 48,
                          height: 48,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            color: t.primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                          child: Center(
                            child: Text(
                              '${i + 1}',
                              style: const TextStyle(
                                fontFamily: 'Andika',
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      _slot(i, g),
                    ],
                  ),
                ),
            ],
          ),
        );
      default: // Skin.sentence et autres
        return _fit(
          SizedBox(
            width: g.wrapWidth,
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 12,
              children: [
                for (final f in ex.fixedPrefix ?? const <Face>[]) _fixedTile(f, g),
                for (var i = 0; i < n; i++) _slot(i, g),
                for (final f in ex.fixedSuffix ?? const <Face>[]) _fixedTile(f, g),
              ],
            ),
          ),
        );
    }
  }

  Widget _gap(Widget w) => Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: w);

  Widget _stairs(_Geo g) {
    final luna = g.tileH * 1.3;
    final rise = g.tileH * 0.45;
    final width = luna + n * (g.tileW + 6);
    final height = n * rise + g.tileH + luna + 8;
    final topLeft = luna + (n - 1) * (g.tileW + 6) + (g.tileW - luna) / 2;
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i < n; i++)
            Positioned(
              left: luna + i * (g.tileW + 6),
              bottom: 0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _slot(i, g),
                  if (_stairArt)
                    _stoneRiser(g.tileW, (i + 1) * rise, g.tileH)
                  else
                    Container(
                      width: g.tileW,
                      height: (i + 1) * rise,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [t.secondary.withValues(alpha: 0.75), t.primary.withValues(alpha: 0.55)],
                        ),
                        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(8)),
                      ),
                    ),
                ],
              ),
            ),
          // L'étoile du sommet attend Luna en haut des marches ; elle la cueille.
          if (_stairArt && gameArt(StairStepSprite.star))
            Positioned(
              left: topLeft + (luna - g.tileH) / 2,
              bottom: n * rise + g.tileH + luna * 0.55,
              child: IgnorePointer(
                child: AnimatedScale(
                  scale: _done ? 1.35 : 1,
                  duration: b.reduceMotion ? Duration.zero : const Duration(milliseconds: 900),
                  curve: Curves.easeOutBack,
                  child: GraphicImage(
                    StairStepSprite.star,
                    width: g.tileH,
                    height: g.tileH,
                    fallback: (_) => const SizedBox(),
                  ),
                ),
              ),
            ),
          AnimatedPositioned(
            duration: b.reduceMotion ? Duration.zero : const Duration(milliseconds: 1300),
            curve: Curves.easeOutBack,
            left: _done ? topLeft : 0,
            bottom: _done ? n * rise + g.tileH : 0,
            child: IgnorePointer(
              child: LunaWidget(
                size: luna,
                mood: _done ? LunaMood.celebrating : LunaMood.idle,
                reduceMotion: b.reduceMotion,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Pied de marche en pierres roses : la même marche répétée, sans nombre.
  Widget _stoneRiser(double w, double h, double stepH) => ClipRect(
    child: SizedBox(
      width: w,
      height: h,
      child: OverflowBox(
        alignment: Alignment.topCenter,
        maxHeight: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var k = 0; k < (h / (stepH * 0.8)).ceil() + 1; k++)
              Align(
                heightFactor: 0.8,
                alignment: Alignment.topCenter,
                child: Opacity(opacity: 0.82, child: StairStepSprite(size: Size(w, stepH))),
              ),
          ],
        ),
      ),
    ),
  );

  // ---- réserve

  Widget _tray(_Geo g) {
    return DragTarget<_Drag>(
      onWillAcceptWithDetails: (d) => d.data.fromSlot != null && !_busy && !_done,
      onAcceptWithDetails: (d) => _returnToTray(d.data.fromSlot!),
      builder: (context, cand, _) => Container(
        margin: const EdgeInsets.fromLTRB(10, 4, 10, 8),
        decoration: BoxDecoration(
          color: t.surface.withValues(alpha: cand.isNotEmpty ? 0.85 : 0.55),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: t.secondary.withValues(alpha: 0.5), width: 2),
        ),
        child: _fit(
          SizedBox(
            width: g.trayWidth,
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [for (final p in _pool) _trayPiece(p, g)],
            ),
          ),
        ),
      ),
    );
  }

  Widget _trayPiece(_Piece p, _Geo g) {
    final size = g.sizeOf(p.face);
    if (_placed(p.id)) return _ghost(size);
    final tile = _tile(p.face, size, glow: _glow == p.id);
    final enabled = !_busy && !_done;
    final tappable = GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => _tapPiece(p.id), child: tile);
    if (!enabled) return tappable;
    return Draggable<_Drag>(
      data: _Drag(p.id, null),
      feedback: _feedback(p.face, size),
      childWhenDragging: _ghost(size),
      child: tappable,
    );
  }

  Widget _feedback(Face f, Size size) => Material(
    color: Colors.transparent,
    child: Transform.scale(scale: 1.08, child: _tile(f, size, lifted: true)),
  );

  Widget _ghost(Size size) => Container(
    width: size.width,
    height: size.height,
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.25),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: t.secondary.withValues(alpha: 0.35), width: 2),
    ),
  );

  // ---- cases

  Widget _slot(int i, _Geo g) {
    final id = _slots[i];
    final size = g.slotSize;
    return DragTarget<_Drag>(
      onWillAcceptWithDetails: (d) => !_busy && !_done && !_locked.contains(i) && d.data.fromSlot != i,
      onAcceptWithDetails: (d) => _place(d.data.pieceId, i, fromSlot: d.data.fromSlot),
      builder: (context, cand, _) {
        final hover = cand.isNotEmpty;
        if (id == null) return _emptySlot(i, size, hover);
        final p = _piece(id);
        final tile = _tile(
          p.face,
          size,
          misplaced: _misplaced.contains(i),
          locked: _locked.contains(i),
          hover: hover,
          placed: true,
          slot: i,
        );
        final tappable = GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => _tapSlot(i), child: tile);
        if (_busy || _done || _locked.contains(i)) return tappable;
        return Draggable<_Drag>(
          data: _Drag(id, i),
          feedback: _feedback(p.face, size),
          childWhenDragging: _emptySlot(i, size, false),
          child: tappable,
        );
      },
    );
  }

  Widget _emptySlot(int i, Size size, bool hover) {
    final border = hover ? t.accent : t.secondary.withValues(alpha: 0.8);
    switch (skin) {
      case Skin.train when _trainArt:
        return _wagonBox(
          size,
          WagonSprite(width: size.width, dim: !hover, glow: hover ? t.accent : null, child: const SizedBox()),
        );
      case Skin.train:
        return _wagonShape(
          size,
          body: Colors.white.withValues(alpha: hover ? 0.9 : 0.55),
          border: border,
          child: const SizedBox(),
        );
      case Skin.letters when _letterArt:
        return Opacity(
          opacity: hover ? 0.8 : 0.6,
          child: LetterTileSprite(
            activity: _aid,
            size: size,
            glow: hover ? t.accent : null,
            label: (_, _) => const SizedBox(),
          ),
        );
      case Skin.stairs when _stairArt:
        return StairStepSprite(size: size, glow: hover ? t.accent : null, opacity: hover ? 0.75 : 0.45);
      case _ when _puzzleArt:
        return PuzzlePieceSprite(
          kind: _kindOf(i),
          size: size,
          glow: hover ? t.accent : null,
          opacity: hover ? 0.8 : 0.6,
        );
      case Skin.letters:
        return Container(
          width: size.width,
          height: size.height,
          decoration: BoxDecoration(
            color: hover ? t.accent.withValues(alpha: 0.25) : Colors.white.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(14),
            border: Border(bottom: BorderSide(color: t.ink.withValues(alpha: 0.7), width: 5)),
          ),
        );
      default:
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: size.width,
          height: size.height,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: hover ? 0.9 : 0.5),
            borderRadius: BorderRadius.circular(skin == Skin.stairs ? 10 : 18),
            border: Border.all(color: border, width: hover ? 5 : 3),
          ),
        );
    }
  }

  // ---- tuiles

  Widget _fixedTile(Face f, _Geo g) => Opacity(opacity: 0.85, child: _tile(f, g.sizeOf(f), fixed: true));

  Widget _tile(
    Face f,
    Size size, {
    bool glow = false,
    bool misplaced = false,
    bool locked = false,
    bool hover = false,
    bool lifted = false,
    bool placed = false,
    bool fixed = false,
    int? slot,
  }) {
    final outline = misplaced
        ? misplacedColor
        : locked
        ? t.accent
        : glow || hover
        ? t.accent
        : null;
    final shadow = [
      BoxShadow(color: const Color(0x33000000), blurRadius: lifted ? 16 : 8, offset: Offset(0, lifted ? 8 : 4)),
      if (glow) BoxShadow(color: t.accent.withValues(alpha: 0.9), blurRadius: 22, spreadRadius: 4),
    ];
    Widget body;
    switch (skin) {
      case Skin.train when _trainArt:
        final sw = size.width / 480;
        // Sur téléphone, le cartouche du wagon est trop petit pour une enfant
        // de 5 ans : la syllabe voyage alors sur une pancarte posée sur le wagon.
        final cargo = WagonSprite.slot.height * sw < 30;
        body = _wagonBox(
          size,
          WagonSprite(
            width: size.width,
            glow: outline ?? (lifted ? t.accent : null),
            dim: fixed,
            rolling: _done && !b.reduceMotion,
            child: cargo
                ? const SizedBox.shrink()
                : _label(f, WagonSprite.slot.width * sw, WagonSprite.slot.height * sw, t.ink),
          ),
        );
        if (cargo) {
          final ch = size.height - WagonSprite.heightFor(size.width) * 0.55;
          body = Stack(
            clipBehavior: Clip.none,
            children: [
              body,
              Positioned(
                left: size.width * 0.1,
                top: 0,
                child: Opacity(
                  opacity: fixed ? 0.7 : 1,
                  child: Container(
                    width: size.width * 0.8,
                    height: ch,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF5E3),
                      borderRadius: BorderRadius.circular(ch * 0.28),
                      border: Border.all(color: outline ?? const Color(0xFFFFC94A), width: outline != null ? 4 : 3),
                      boxShadow: [
                        const BoxShadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(0, 3)),
                        if (outline != null) BoxShadow(color: outline.withValues(alpha: 0.7), blurRadius: 14),
                      ],
                    ),
                    child: _label(f, size.width * 0.7, ch * 0.78, t.ink),
                  ),
                ),
              ),
            ],
          );
        }
      case Skin.train:
        body = _wagonShape(
          size,
          body: fixed ? const Color(0xFFE0E0E0) : _wagonColors[stableSeed(f.key) % _wagonColors.length],
          border: outline ?? Colors.white,
          shadow: shadow,
          child: _label(f, size.width * 0.86, size.height * 0.56, t.ink),
        );
      case Skin.letters when _letterArt:
        final color = fixed ? t.ink.withValues(alpha: 0.6) : _magnetColors[stableSeed(f.key) % _magnetColors.length];
        body = LetterTileSprite(
          activity: _aid,
          size: size,
          dim: fixed,
          glow: outline ?? (lifted ? t.accent : null),
          label: (w, h) => _label(f, w, h, color),
        );
      case _ when _puzzleArt:
        body = PuzzlePieceSprite(
          kind: slot == null ? 1 : _kindOf(slot),
          size: size,
          glow: outline ?? (lifted ? t.accent : null),
          opacity: fixed ? 0.8 : 1,
          child: _label(f, size.width, size.height * 0.62, t.ink),
        );
      case Skin.letters:
        final color = fixed ? t.ink.withValues(alpha: 0.6) : _magnetColors[stableSeed(f.key) % _magnetColors.length];
        body = Container(
          width: size.width,
          height: size.height,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFFFFF), Color(0xFFF1ECF7)],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: outline ?? color.withValues(alpha: 0.5), width: outline != null ? 5 : 3),
            boxShadow: shadow,
          ),
          child: Center(child: _label(f, size.width * 0.84, size.height * 0.8, color)),
        );
      case Skin.stairs when _stairArt:
        final face = StairStepSprite.faceOf(size);
        body = StairStepSprite(
          size: size,
          glow: outline ?? (lifted ? t.accent : null),
          child: _label(f, face.width * 0.92, face.height * 0.96, t.ink),
        );
      case Skin.stairs:
        body = Container(
          width: size.width,
          height: size.height,
          decoration: BoxDecoration(
            color: placed ? t.accent : const Color(0xFFFFF3C4),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: outline ?? Colors.white, width: outline != null ? 5 : 3),
            boxShadow: shadow,
          ),
          child: Stack(
            children: [
              Positioned(
                right: 4,
                top: 4,
                child: Prop(kind: PropKind.stairStep, size: size.height * 0.28),
              ),
              Center(child: _label(f, size.width * 0.8, size.height * 0.7, t.ink)),
            ],
          ),
        );
      case Skin.events:
        final canSpeak = ex.mode != ReadingMode.autonomous && (f.speak ?? f.text) != null && !lifted;
        body = Container(
          width: size.width,
          height: size.height,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFDF6),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: outline ?? t.secondary, width: outline != null ? 5 : 3),
            boxShadow: shadow,
          ),
          child: Row(
            children: [
              Expanded(child: _longText(f, size.height - 16)),
              if (canSpeak)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => b.speak(f.speak ?? f.text!),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: CircleAvatar(
                      radius: 24,
                      backgroundColor: t.primary,
                      child: const NavIcon(Icons.volume_up_rounded, color: Colors.white, size: 26),
                    ),
                  ),
                ),
            ],
          ),
        );
      default:
        body = Container(
          width: size.width,
          height: size.height,
          decoration: BoxDecoration(
            color: fixed ? const Color(0xFFEDE7F3) : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: outline ?? t.secondary, width: outline != null ? 5 : 3),
            boxShadow: shadow,
          ),
          child: Center(child: _label(f, size.width * 0.88, size.height * 0.7, t.ink)),
        );
    }
    return AnimatedScale(
      scale: glow && !b.reduceMotion ? 1.1 : 1,
      duration: const Duration(milliseconds: 300),
      child: body,
    );
  }

  Widget _label(Face f, double w, double h, Color color) {
    if (f.text == null || f.picture != null || f.count != null) {
      return FaceView(f, size: math.min(w, h), textColor: color);
    }
    return SizedBox(
      width: w,
      height: h,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          f.text!,
          style: TextStyle(
            fontFamily: 'Andika',
            fontSize: h * 0.82,
            fontWeight: FontWeight.w700,
            color: color,
            height: 1.1,
          ),
        ),
      ),
    );
  }

  Widget _longText(Face f, double h) => LayoutBuilder(
    builder: (context, c) => SizedBox(
      height: h,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: SizedBox(
          width: c.maxWidth,
          child: f.text != null
              ? Text(
                  f.text!,
                  style: TextStyle(
                    fontFamily: 'Andika',
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: t.ink,
                    height: 1.2,
                  ),
                )
              : FaceView(f, size: h),
        ),
      ),
    ),
  );

  bool get _trainArt => skin == Skin.train && LocomotiveSprite.available;

  /// Forme de la pièce de puzzle selon sa place dans la phrase.
  int _kindOf(int slot) {
    final first = (ex.fixedPrefix?.isEmpty ?? true) && slot == 0;
    final last = (ex.fixedSuffix?.isEmpty ?? true) && slot == _slots.length - 1;
    return first ? 0 : (last ? 2 : 1);
  }

  /// Wagon illustré posé en bas de sa case (la case garde sa taille).
  Widget _wagonBox(Size size, Widget wagon) => SizedBox(
    width: size.width,
    height: size.height,
    child: Align(alignment: Alignment.bottomCenter, child: wagon),
  );

  Widget _wagonShape(
    Size size, {
    required Color body,
    required Color border,
    required Widget child,
    List<BoxShadow>? shadow,
  }) {
    final wheel = size.height * 0.24;
    return SizedBox(
      width: size.width,
      height: size.height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            bottom: wheel * 0.55,
            child: Container(
              decoration: BoxDecoration(
                color: body,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16), bottom: Radius.circular(8)),
                border: Border.all(color: border, width: 4),
                boxShadow: shadow,
              ),
              child: Center(child: child),
            ),
          ),
          for (final x in [0.2, 0.8])
            Positioned(
              left: size.width * x - wheel / 2,
              bottom: 0,
              child: Container(
                width: wheel,
                height: wheel,
                decoration: BoxDecoration(
                  color: const Color(0xFF5A4A63),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFD9D2E0), width: wheel * 0.18),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Géométrie calculée selon l'habillage et la place disponible.
class _Geo {
  final double tileW, tileH;
  final double wrapWidth, trayWidth;
  final Size slotSize;
  final Size Function(Face) sizeOf;
  _Geo(this.tileW, this.tileH, this.wrapWidth, this.trayWidth, this.slotSize, this.sizeOf);

  static _Geo compute(_OrderMechanicState s, double w, double h, bool landscapeEvents) {
    final ex = s.ex;
    final nAll = ex.pieces.length + (ex.fixedPrefix?.length ?? 0) + (ex.fixedSuffix?.length ?? 0);
    final boardH = h * 5 / 9;
    final usableW = w - 24;
    switch (s.skin) {
      case Skin.train:
        // Wagons illustrés : plus plats que les wagons dessinés, donc plus larges.
        final art = s._trainArt;
        final tw = (usableW / (nAll + 1.5) - 8).clamp(64.0, art ? 210.0 : 150.0);
        final th = math.min(tw * 0.85, boardH * 0.7).clamp(64.0, art ? 180.0 : 130.0);
        // Le wagon illustré (roues comprises) doit tenir dans la hauteur de la
        // case, sinon il déborde du bac en paysage sur téléphone.
        final sz = Size(art ? math.min(tw, th / 0.56) : tw, th);
        return _Geo(sz.width, th, usableW, usableW, sz, (_) => sz);
      case Skin.letters:
        final side = math.min(usableW / nAll - 10, boardH * 0.7).clamp(64.0, 110.0);
        final sz = Size(side, side * 1.1);
        return _Geo(side, side * 1.1, usableW, usableW, sz, (_) => sz);
      case Skin.stairs when s._stairArt:
        // Marche illustrée : un peu plus large que haute, le nombre reste grand.
        final tw = ((usableW - 90) / ex.pieces.length - 8).clamp(72.0, 150.0);
        final th = math.min(tw * 0.68, boardH / (ex.pieces.length * 0.45 + 2.5)).clamp(52.0, 96.0);
        final sz = Size(tw, th);
        return _Geo(tw, th, usableW, usableW, sz, (_) => sz);
      case Skin.stairs:
        final tw = ((usableW - 90) / ex.pieces.length - 8).clamp(64.0, 120.0);
        final th = math.min(tw * 0.75, boardH / (ex.pieces.length * 0.45 + 2.5)).clamp(64.0, 96.0);
        final sz = Size(tw, th);
        return _Geo(tw, th, usableW, usableW, sz, (_) => sz);
      case Skin.events:
        final colW = landscapeEvents ? w / 2 - 24 : usableW;
        final cardW = (colW - 60).clamp(220.0, 640.0);
        final avail = landscapeEvents ? h - 16 : h / 2 - 16;
        final cardH = ((avail - ex.pieces.length * 10) / ex.pieces.length).clamp(64.0, 120.0);
        final sz = Size(cardW, cardH);
        return _Geo(cardW, cardH, colW, cardW + 10, sz, (_) => sz);
      default:
        final fs = w > 700 ? 34.0 : 26.0;
        final cardH = math.max(64.0, fs * 2.2);
        final knob = s._puzzleArt ? PuzzlePieceSprite.extraWidth(cardH) : 0.0;
        double widthOf(Face f) => ((f.text?.length ?? 3) * fs * 0.62 + 36 + knob).clamp(72.0, usableW);
        final all = [...ex.pieces, ...ex.distractors];
        final slotW = all.map(widthOf).fold<double>(72, math.max);
        return _Geo(slotW, cardH, usableW, usableW, Size(slotW, cardH), (f) => Size(widthOf(f), cardH));
    }
  }
}

/// Lignes d'écriture (style cahier) derrière les lettres mobiles.
class _RuledPainter extends CustomPainter {
  final Color color;
  _RuledPainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final base = Paint()
      ..color = color.withValues(alpha: 0.9)
      ..strokeWidth = 3;
    final light = Paint()
      ..color = color.withValues(alpha: 0.35)
      ..strokeWidth = 2;
    canvas.drawLine(Offset(0, size.height * 0.12), Offset(size.width, size.height * 0.12), light);
    canvas.drawLine(Offset(0, size.height * 0.5), Offset(size.width, size.height * 0.5), light);
    canvas.drawLine(Offset(0, size.height * 0.9), Offset(size.width, size.height * 0.9), base);
  }

  @override
  bool shouldRepaint(_RuledPainter old) => old.color != color;
}
