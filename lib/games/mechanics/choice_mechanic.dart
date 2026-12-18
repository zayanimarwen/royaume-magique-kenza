/// Mécanique « choisir » avec ses habillages : poissons qui nagent, bulles qui
/// montent, coffres qui s'ouvrent, cloches à écouter, planches du pont…
///
/// Règle d'interaction : si un choix se prononce (Face.speak), le premier
/// toucher le fait entendre et le sélectionne, puis l'enfant confirme avec le
/// bouton « C'est celui-là ». Sinon, un toucher répond directement.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/pedagogy/exercise.dart';
import '../../ui/art/props.dart';
import '../../ui/widgets/common.dart';
import '../../ui/widgets/face_view.dart';
import '../activities.dart';
import '../bridge.dart';
import '../../ui/graphics/graphic_image.dart';
import 'game_sprites.dart';
import 'stimulus.dart';

class ChoiceMechanic extends StatefulWidget {
  final GameBridge bridge;
  const ChoiceMechanic({super.key, required this.bridge});
  @override
  State<ChoiceMechanic> createState() => _ChoiceMechanicState();
}

class _ChoiceMechanicState extends State<ChoiceMechanic> with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  final Set<int> _wrong = {};
  final Set<int> _found = {};
  int? _selected;
  bool _revealed = false;
  bool _done = false;

  ChoiceExercise get ex => widget.bridge.exercise as ChoiceExercise;
  Skin get skin => widget.bridge.activity.skin;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(seconds: 6));
    if (!widget.bridge.reduceMotion) _anim.repeat();
    widget.bridge.voiceSelection.addListener(_onVoice);
  }

  @override
  void dispose() {
    widget.bridge.voiceSelection.removeListener(_onVoice);
    _anim.dispose();
    super.dispose();
  }

  void _onVoice() {
    final i = widget.bridge.voiceSelection.value;
    if (i != null && i >= 0 && i < ex.choices.length) _answer(i);
  }

  bool get _needsConfirm => ex.choices.any((c) => c.face.speak != null && c.face.text == null);

  Future<void> _tap(int i) async {
    if (_done || _wrong.contains(i) || _found.contains(i)) return;
    final c = ex.choices[i];
    widget.bridge.sfx(skin == Skin.bubbles ? 'pop' : 'tap');
    if (c.face.speak != null && (_needsConfirm || ex.mode == ReadingMode.listening && c.face.text == null)) {
      setState(() => _selected = i);
      await widget.bridge.speak(c.face.speak!);
      return;
    }
    await _answer(i);
  }

  Future<void> _answer(int i) async {
    if (_done) return;
    final c = ex.choices[i];
    if (ex.multiple) {
      if (c.correct) {
        setState(() => _found.add(i));
        widget.bridge.sfx('star');
        if (_found.length == ex.correctCount) {
          _done = true;
          widget.bridge.finish(errors: _wrong.length);
        }
      } else {
        setState(() => _wrong.add(i));
        widget.bridge.mistake(confusedWith: c.skill);
      }
      return;
    }
    final correctSkill = ex.choices.firstWhere((x) => x.correct, orElse: () => c).skill;
    final v = await widget.bridge.submit(
      c.correct,
      confusedWith: c.correct || c.skill == correctSkill ? null : c.skill,
      response: c.face.text ?? c.itemId,
    );
    if (!mounted) return;
    setState(() {
      _selected = null;
      switch (v) {
        case Verdict.correct:
          _found.add(i);
          _done = true;
          if (skin == Skin.chests) widget.bridge.sfx('chest_open');
          if (skin == Skin.fishing) widget.bridge.sfx('splash');
        case Verdict.retry:
          _wrong.add(i);
        case Verdict.reveal:
          _wrong.add(i);
          _revealed = true;
          _done = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.bridge.theme;
    return LayoutBuilder(
      builder: (context, box) {
        final n = ex.choices.length;
        // Téléphone en paysage : consigne à gauche, choix sur toute la hauteur
        // (sinon cartes et cloches deviennent trop petites pour un doigt d'enfant).
        // Le mot à trou (parchemin) reste au-dessus : il doit rester grand.
        final gapWord = ex.stimulus?.text?.contains('__') ?? false;
        final side = !gapWord && box.maxWidth > box.maxHeight * 1.5 && box.maxHeight < 460
            ? (box.maxWidth * (skin == Skin.book ? 0.4 : 0.28)).clamp(150.0, skin == Skin.book ? 340.0 : 250.0)
            : 0.0;
        final areaW = box.maxWidth - side;
        // Tablette : la place ne manque pas, cartes et consigne grandissent
        // (sinon tout reste groupé au milieu d'un grand décor vide).
        final roomy = box.maxWidth >= 700 && box.maxHeight >= 700;
        final stimH = side > 0
            ? math.min(170.0, box.maxHeight * 0.55)
            : math.min(roomy ? 250.0 : 200.0, box.maxHeight * 0.32);
        final areaH = box.maxHeight - (side > 0 ? 0 : stimH) - (_needsConfirm ? 90 : 20);
        final perRow = n <= 3 ? n : (areaW > areaH * 1.2 ? n : 2);
        final rows = (n / perRow).ceil();
        final cardSide = math.min((areaW - 40) / perRow - 16, areaH / rows - 20).clamp(70.0, roomy ? 290.0 : 220.0);
        final stim = StimulusArea(bridge: widget.bridge, maxHeight: stimH);
        final body = Column(
          children: [
            if (side == 0) stim,
            Expanded(
              child: Stack(
                children: [
                  if (_rod) _rodWidget(math.min(areaH * 0.5, box.maxWidth * 0.42)),
                  // Chasse au trésor : les indices sont posés sur la carte au trésor.
                  if (skin == Skin.treasure && gameArt(_carte))
                    Positioned.fill(
                      child: IgnorePointer(
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: GraphicImage(_carte, fit: BoxFit.contain, fallback: (_) => const SizedBox()),
                        ),
                      ),
                    ),
                  Center(
                    child: AnimatedBuilder(
                      animation: _anim,
                      builder: (_, _) => Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 16,
                        runSpacing: 16,
                        children: [for (var i = 0; i < n; i++) _choice(i, cardSide, t)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_needsConfirm)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: PillButton(
                  label: 'C’est celui-là !',
                  color: t.primary,
                  leading: const Icon(Icons.check_circle_rounded, color: Colors.white, size: 30),
                  onTap: _selected == null || _done ? null : () => _answer(_selected!),
                ),
              ),
          ],
        );
        if (side == 0) return body;
        return Row(
          children: [
            SizedBox(
              width: side,
              child: Center(child: stim),
            ),
            Expanded(child: body),
          ],
        );
      },
    );
  }

  static const _canne = 'games/peche_lettres/peche_lettres_canne_magique';
  static const _pelle = 'games/chasse_tresor/chasse_tresor_pelle';
  static const _croix = 'games/chasse_tresor/chasse_tresor_croix_tresor';
  static const _cadre = 'games/livre_phrases/livre_phrases_cadre_image';
  static const _carte = 'games/chasse_tresor/chasse_tresor_carte_tresor';
  bool get _rod => skin == Skin.fishing && FishSprite.available && gameArt(_canne);

  /// Canne à pêche magique tenue au bord de l'étang : elle se balance
  /// doucement et se relève quand Kenza attrape le bon poisson.
  Widget _rodWidget(double size) {
    final caught = _found.isNotEmpty;
    return Positioned(
      left: 0,
      top: 0,
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _anim,
          builder: (_, c) => Transform.rotate(
            alignment: const Alignment(-0.8, 0.8),
            angle:
                (caught ? -0.18 : 0) +
                (widget.bridge.reduceMotion ? 0 : math.sin(_anim.value * 2 * math.pi * 3) * 0.03),
            child: c,
          ),
          child: GraphicImage(
            _canne,
            width: size,
            height: size,
            fit: BoxFit.contain,
            fallback: (_) => const SizedBox(),
          ),
        ),
      ),
    );
  }

  Widget _choice(int i, double side, dynamic t) {
    final c = ex.choices[i];
    final phase = (_anim.value + i * 0.23) % 1.0;
    final reduce = widget.bridge.reduceMotion;
    final dy = reduce ? 0.0 : math.sin(phase * 2 * math.pi) * 6;
    final isWrong = _wrong.contains(i);
    final isFound = _found.contains(i) || (_revealed && c.correct);
    final selected = _selected == i;
    // Dans le cadre fleuri du livre, le contenu doit rester à l'intérieur du cadre.
    final inFrame = skin == Skin.book && gameArt(_cadre);
    final content = FaceView(c.face, size: side * (inFrame ? 0.6 : 0.78), textColor: t.ink as Color);
    Widget card;
    switch (skin) {
      case Skin.fishing when FishSprite.available:
        card = _fish(i, side, phase, t, isWrong, isFound, selected);
      case Skin.fishing:
        card = _decorated(i, side, content, PropKind.fish, t, isWrong, isFound, selected, propBehind: true);
      case Skin.bubbles when BubbleSprite.available:
        card = _stateWrap(
          BubbleSprite(
            size: side,
            popped: isFound,
            reduce: reduce,
            child: faceInSlot(c.face, side * 0.6, side * 0.5, t.ink as Color),
          ),
          isWrong,
          selected,
        );
      case Skin.bubbles:
        card = _bubble(side, content, isWrong, isFound, selected);
      case Skin.chests when ChestSprite.available:
        // L'image reste sur la carte (l'enfant doit la voir pour choisir) ;
        // le coffre illustré, posé sur la carte, reçoit la clé quand on le
        // choisit et s'ouvre sur la bonne réponse.
        card = _decorated(
          i,
          side,
          content,
          null,
          t,
          isWrong,
          isFound,
          selected,
          art: ChestSprite(width: side * 0.6, open: isFound, keyed: selected, child: const SizedBox()),
        );
      case Skin.chests:
        card = _decorated(
          i,
          side,
          content,
          isFound ? PropKind.chestOpen : PropKind.chestClosed,
          t,
          isWrong,
          isFound,
          selected,
          propBehind: false,
        );
      case Skin.bells when BellSprite.available:
        // La cloche sonne (balancement amorti) quand on l'écoute ou qu'elle
        // est la bonne ; le numéro reste sous la cloche pour les plus jeunes.
        final ringing = (selected || isFound) && !reduce;
        // La cloche occupe le haut de la toile (y 76–507 sur 640) : on la
        // dessine plus grande que la case et on pose le numéro sur sa lèvre.
        card = _stateWrap(
          SizedBox(
            width: side,
            height: side,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                Positioned(
                  top: -side * 0.12,
                  child: BellSprite(
                    height: side * 1.12,
                    swing: ringing ? math.sin(phase * 2 * math.pi * 18) * 0.32 : 0,
                  ),
                ),
                Positioned(
                  top: side * 0.76,
                  child: Container(
                    width: side * 0.3,
                    height: side * 0.2,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isFound ? const Color(0xFFFFF3C4) : Colors.white.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(side),
                      border: Border.all(color: selected ? t.primary as Color : t.secondary as Color, width: 3),
                    ),
                    child: FittedBox(
                      child: Text(
                        '${i + 1}',
                        style: TextStyle(fontFamily: 'Andika', fontWeight: FontWeight.w700, color: t.ink as Color),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          isWrong,
          selected,
        );
      case Skin.bells:
        card = _decorated(
          i,
          side,
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Prop(kind: PropKind.bell, size: side * 0.5),
                Text(
                  '${i + 1}',
                  style: TextStyle(
                    fontFamily: 'Andika',
                    fontSize: side * 0.2,
                    fontWeight: FontWeight.w700,
                    color: t.ink as Color,
                  ),
                ),
              ],
            ),
          ),
          null,
          t,
          isWrong,
          isFound,
          selected,
        );
      case Skin.bridge:
        card = _decorated(i, side, content, PropKind.bridgePlank, t, isWrong, isFound, selected, propBehind: true);
      case Skin.forest when MushroomSprite.available:
        card = _decorated(
          i,
          side,
          content,
          null,
          t,
          isWrong,
          isFound,
          selected,
          art: MushroomSprite(height: side * 0.62, singing: isFound, phase: phase),
        );
      case Skin.forest:
        card = _decorated(i, side, content, PropKind.tree, t, isWrong, isFound, selected, propBehind: true);
      case Skin.treasure when gameArt(_pelle) && gameArt(_croix):
        // Une pelle attend sur chaque indice ; la croix du trésor marque le bon.
        card = _decorated(
          i,
          side,
          content,
          null,
          t,
          isWrong,
          isFound,
          selected,
          art: GraphicImage(
            isFound ? _croix : _pelle,
            width: side * 0.62,
            height: side * 0.62,
            fit: BoxFit.contain,
            fallback: (_) => const SizedBox(),
          ),
        );
      case Skin.treasure:
        card = _decorated(i, side, content, PropKind.mapPin, t, isWrong, isFound, selected, propBehind: false);
      case Skin.book when gameArt(_cadre):
        card = Stack(
          clipBehavior: Clip.none,
          children: [
            _decorated(i, side, content, null, t, isWrong, isFound, selected),
            Positioned(
              left: -side * 0.12,
              top: -side * 0.12,
              width: side * 1.24,
              height: side * 1.24,
              child: IgnorePointer(
                child: GraphicImage(_cadre, fit: BoxFit.fill, fallback: (_) => const SizedBox()),
              ),
            ),
          ],
        );
      case Skin.detective:
        card = _decorated(i, side, content, PropKind.magnifier, t, isWrong, isFound, selected, propBehind: false);
      case Skin.garden:
        card = _decorated(i, side, content, PropKind.flower, t, isWrong, isFound, selected, propBehind: false);
      default:
        card = _decorated(i, side, content, null, t, isWrong, isFound, selected);
    }
    final rising = skin == Skin.bubbles && !reduce;
    return Transform.translate(
      offset: Offset(skin == Skin.fishing && !reduce ? math.sin(phase * 2 * math.pi) * 10 : 0, rising ? dy * 1.6 : dy),
      child: GestureDetector(onTap: () => _tap(i), child: card),
    );
  }

  Widget _decorated(
    int i,
    double side,
    Widget content,
    PropKind? prop,
    dynamic t,
    bool wrong,
    bool found,
    bool selected, {
    bool propBehind = false,
    Widget? art,
  }) {
    final base = ChoiceCard(
      onTap: null,
      width: side,
      height: side,
      color: found ? const Color(0xFFFFF3C4) : Colors.white.withValues(alpha: 0.95),
      border: selected ? t.primary as Color : t.secondary as Color,
      highlighted: found || selected,
      dimmed: wrong,
      child: content,
    );
    if (art != null) {
      return Stack(
        clipBehavior: Clip.none,
        children: [
          base,
          Positioned(
            right: -side * 0.16,
            top: -side * 0.3,
            child: IgnorePointer(child: art),
          ),
        ],
      );
    }
    if (prop == null) return base;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        base,
        Positioned(
          right: propBehind ? -side * 0.08 : side * 0.02,
          top: propBehind ? -side * 0.14 : -side * 0.18,
          child: IgnorePointer(
            child: Prop(kind: prop, size: side * 0.34),
          ),
        ),
      ],
    );
  }

  /// États communs aux objets illustrés : réponse écartée estompée, choix
  /// sélectionné un peu plus gros avec un halo.
  Widget _stateWrap(Widget child, bool wrong, bool selected) => AnimatedOpacity(
    duration: const Duration(milliseconds: 300),
    opacity: wrong ? 0.3 : 1,
    child: AnimatedScale(duration: const Duration(milliseconds: 250), scale: selected ? 1.08 : 1, child: child),
  );

  Widget _fish(int i, double side, double phase, dynamic t, bool wrong, bool found, bool selected) {
    final c = ex.choices[i];
    final s = side / FishSprite.designW;
    // Le poisson attrapé saute : un halo resté dans l'eau ferait une tache.
    final glow = selected && !found;
    return _stateWrap(
      SizedBox(
        width: side,
        height: side * 0.78,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Positioned(
              bottom: 0,
              child: WaterRings(width: side * 0.8, opacity: found ? 1 : 0.6),
            ),
            if (glow)
              Positioned(
                top: side * 0.12,
                child: Container(
                  width: side * 0.7,
                  height: side * 0.36,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(side),
                    boxShadow: [
                      BoxShadow(
                        color: (found ? const Color(0xFFFFC94A) : t.primary as Color).withValues(alpha: 0.7),
                        blurRadius: 28,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
            _leap(
              found && !widget.bridge.reduceMotion,
              side,
              FishSprite(
                width: side,
                phase: wrong ? 0 : phase,
                child: faceInSlot(c.face, FishSprite.belly.width * s, FishSprite.belly.height * s, t.ink as Color),
              ),
            ),
          ],
        ),
      ),
      wrong,
      selected,
    );
  }

  /// Le poisson attrapé saute hors de l'eau en tournant, puis replonge.
  Widget _leap(bool on, double side, Widget fish) {
    if (!on) return fish;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeInOut,
      builder: (_, v, c) => Transform.translate(
        offset: Offset(0, -side * 0.55 * math.sin(math.pi * v)),
        child: Transform.rotate(angle: -0.45 * math.sin(2 * math.pi * v), child: c),
      ),
      child: fish,
    );
  }

  Widget _bubble(double side, Widget content, bool wrong, bool found, bool selected) => AnimatedOpacity(
    duration: const Duration(milliseconds: 300),
    opacity: wrong ? 0.3 : 1,
    child: AnimatedScale(
      duration: const Duration(milliseconds: 300),
      scale: found ? 1.15 : (selected ? 1.06 : 1),
      child: Container(
        width: side,
        height: side,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            center: const Alignment(-0.35, -0.4),
            colors: found
                ? const [Color(0xFFFFFDE7), Color(0xFFFFE082)]
                : const [Color(0xFFFFFFFF), Color(0xCCB3E5FC), Color(0x998EC5FC)],
          ),
          border: Border.all(color: selected ? const Color(0xFFB45BC9) : Colors.white, width: 4),
          boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 10)],
        ),
        child: Center(child: content),
      ),
    ),
  );
}
