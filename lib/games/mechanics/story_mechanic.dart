/// Mécanique « histoire » : livre illustré plein écran.
///
/// * Mode écoute (`narrated`) : Luna lit le titre puis chaque page et tourne
///   la page à la fin de la lecture ; bouton pause / reprendre ; flèches.
/// * Mode lecture : l'enfant lit seule, aucune lecture automatique ; le bouton
///   « Écouter la page » existe mais marque l'histoire comme aidée.
///
/// Après la dernière page : « Fin », puis [GameBridge.finish] ; l'hôte enchaîne
/// les questions et la remise en ordre.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/pedagogy/content.dart';
import '../../core/pedagogy/exercise.dart';
import '../../ui/art/luna.dart';
import '../../ui/art/princess.dart';
import '../../ui/art/props.dart';
import '../../ui/art/scenery.dart';
import '../../ui/widgets/common.dart';
import '../../ui/widgets/face_view.dart';
import '../../ui/graphics/graphic_image.dart';
import '../bridge.dart';
import 'game_sprites.dart';
import '../../ui/design/nav_icon.dart';

/// Décor de chaque scène d'histoire.
SceneKind storySceneKind(String scene) => switch (scene) {
  'forest' || 'cave' => SceneKind.forest,
  'sea' => SceneKind.mermaid,
  'snow' => SceneKind.snow,
  'candy' => SceneKind.candy,
  'sky' || 'library' => SceneKind.unicorn,
  _ => SceneKind.princess, // castle, garden, village
};

/// Petits objets qui habillent chaque scène.
List<PropKind> storySceneProps(String scene) => switch (scene) {
  'castle' => const [PropKind.castleSmall, PropKind.crown],
  'forest' => const [PropKind.mushroom, PropKind.butterfly],
  'sea' => const [PropKind.shell, PropKind.fish],
  'snow' => const [PropKind.snowflake, PropKind.snowflake],
  'candy' => const [PropKind.candy, PropKind.heart],
  'garden' => const [PropKind.flower, PropKind.butterfly],
  'sky' => const [PropKind.cloud, PropKind.star],
  'village' => const [PropKind.lantern, PropKind.door],
  'cave' => const [PropKind.lantern, PropKind.chestClosed],
  'library' => const [PropKind.book, PropKind.feather],
  _ => const [PropKind.star, PropKind.flower],
};

class StoryMechanic extends ConsumerStatefulWidget {
  final GameBridge bridge;

  /// Source des histoires ; par défaut la banque de contenus de l'application.
  final Story? Function(String id)? storyLookup;
  const StoryMechanic({super.key, required this.bridge, this.storyLookup});
  @override
  ConsumerState<StoryMechanic> createState() => _StoryMechanicState();
}

class _StoryMechanicState extends ConsumerState<StoryMechanic> {
  Story? _story;
  LunaLook _lunaLook = const LunaLook();
  AvatarLook _avatarLook = const AvatarLook();
  int _page = -1; // -1 : couverture ; pages.length : « Fin »
  late bool _playing;
  bool _assisted = false;
  bool _finished = false;
  int _run = 0;
  bool _turning = false;
  Timer? _turnTimer;

  // Livre illustré (lot 04C) : la page qui tourne remplace le livre ouvert
  // pendant un instant, sans fondu (les deux images ne se superposent pas).
  static const _livre = 'games/histoires/histoires_livre_ouvert';
  static const _tourne = 'games/histoires/histoires_page_tourne';
  static const _couverture = 'games/histoires/histoires_livre_couverture';
  static const _veilleuse = 'games/histoires/histoires_veilleuse';
  bool get _bookArt => gameArt(_livre) && gameArt(_tourne);

  StoryExercise get ex => widget.bridge.exercise as StoryExercise;
  bool get _narrated => ex.narrated;
  int get _count => _story?.pages.length ?? 0;

  @override
  void initState() {
    super.initState();
    final lookup = widget.storyLookup;
    if (lookup != null) {
      _story = lookup(ex.storyId);
    } else {
      final app = ref.read(appProvider);
      _story = app.bank.story(ex.storyId);
      _lunaLook = app.profile.lunaLook;
      _avatarLook = app.profile.avatarLook;
    }
    _playing = _narrated && _story != null;
    if (_playing) WidgetsBinding.instance.addPostFrameCallback((_) => _autoRun());
  }

  @override
  void dispose() {
    _run++;
    _turnTimer?.cancel();
    super.dispose();
  }

  String _textOf(int page) => page < 0 ? _story!.title : _story!.pages[page].text;

  /// Lecture automatique : lit la page, attend la fin de la voix, tourne.
  Future<void> _autoRun() async {
    final run = ++_run;
    bool alive() => mounted && run == _run && _playing && !_finished;
    while (alive()) {
      await widget.bridge.speak(_textOf(_page));
      if (!alive()) return;
      await Future<void>.delayed(Duration(milliseconds: widget.bridge.reduceMotion ? 300 : 700));
      if (!alive()) return;
      _turn(1);
    }
  }

  void _turn(int delta) {
    if (_finished) return;
    final next = (_page + delta).clamp(-1, _count);
    if (next == _page) return;
    setState(() {
      _page = next;
      _turning = _bookArt && !widget.bridge.reduceMotion;
    });
    _turnTimer?.cancel();
    if (_turning) {
      _turnTimer = Timer(const Duration(milliseconds: 380), () {
        if (mounted) setState(() => _turning = false);
      });
    }
    widget.bridge.sfx('page_turn');
    if (next == _count) _end();
  }

  void _manualTurn(int delta) {
    _run++; // annule la lecture en cours
    _turn(delta);
    if (_playing && !_finished) _autoRun();
  }

  void _togglePlay() {
    setState(() => _playing = !_playing);
    if (_playing) {
      _autoRun();
    } else {
      _run++;
    }
  }

  void _listenPage() {
    if (_finished) return;
    setState(() => _assisted = true);
    widget.bridge.speak(_textOf(_page));
  }

  Future<void> _end() async {
    _finished = true;
    _run++;
    await Future<void>.delayed(const Duration(milliseconds: 1600));
    if (!mounted) return;
    widget.bridge.finish(assisted: !_narrated && _assisted);
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.bridge.theme;
    final story = _story;
    if (story == null) {
      return Center(child: ReadingText('Cette histoire est introuvable.', size: 28, color: t.ink));
    }
    final reduce = widget.bridge.reduceMotion;
    return LayoutBuilder(
      builder: (context, box) {
        final landscape = box.maxWidth > box.maxHeight * 1.1;
        if (landscape && _bookArt && _page >= 0 && _page < _count) {
          return Column(
            children: [
              Expanded(child: _bookSpread(story.pages[_page])),
              if (!_finished) _controls(),
            ],
          );
        }
        final Widget content;
        if (_page < 0) {
          content = _cover(story, landscape);
        } else if (_page >= _count) {
          content = _theEnd();
        } else {
          content = _pageView(story.pages[_page], landscape);
        }
        return Column(
          children: [
            Expanded(
              child: AnimatedSwitcher(
                duration: Duration(milliseconds: reduce ? 0 : 420),
                // L'ancienne page s'efface avant que la nouvelle n'apparaisse :
                // jamais deux textes superposés.
                switchInCurve: const Interval(0.5, 1, curve: Curves.easeOut),
                switchOutCurve: const Interval(0.5, 1, curve: Curves.easeIn),
                child: KeyedSubtree(key: ValueKey('page$_page'), child: content),
              ),
            ),
            if (!_finished) _controls(),
          ],
        );
      },
    );
  }

  Widget _controls() {
    final t = widget.bridge.theme;
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          RoundIconButton(
            key: const ValueKey('story_prev'),
            semanticLabel: 'Page précédente',
            color: t.secondary,
            size: 72,
            icon: const NavIcon(Icons.arrow_back_rounded, color: Colors.white, size: 40),
            onTap: _page <= -1 ? null : () => _manualTurn(-1),
          ),
          const SizedBox(width: 18),
          if (_narrated)
            RoundIconButton(
              key: const ValueKey('story_pause'),
              semanticLabel: _playing ? 'Pause' : 'Continuer',
              color: t.accent,
              size: 72,
              icon: NavIcon(_playing ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.white, size: 40),
              onTap: _togglePlay,
            )
          else
            Flexible(
              child: PillButton(
                key: const ValueKey('story_listen'),
                label: 'Écouter la page',
                color: t.accent,
                leading: const NavIcon(Icons.hearing_rounded, color: Colors.white, size: 30),
                onTap: _listenPage,
              ),
            ),
          const SizedBox(width: 18),
          RoundIconButton(
            key: const ValueKey('story_next'),
            semanticLabel: 'Page suivante',
            color: t.primary,
            size: 72,
            icon: const NavIcon(Icons.arrow_forward_rounded, color: Colors.white, size: 40),
            onTap: () => _manualTurn(1),
          ),
        ],
      ),
    );
  }

  Widget _frame({required Widget child, Color? border}) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(30),
      border: Border.all(color: border ?? Colors.white, width: 5),
      boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 12, offset: Offset(0, 5))],
    ),
    child: ClipRRect(borderRadius: BorderRadius.circular(25), child: child),
  );

  Widget _illustration(String scene) {
    final story = _story!;
    final reduce = widget.bridge.reduceMotion;
    final ids = story.characters.map((c) => c.id).toSet();
    final props = storySceneProps(scene);
    return _frame(
      child: SceneryBackground.themed(
        kind: storySceneKind(scene),
        animate: !reduce,
        child: LayoutBuilder(
          builder: (context, b) {
            final h = b.maxHeight;
            final w = b.maxWidth;
            final p = math.min(w, h) * 0.2;
            return Stack(
              children: [
                Positioned(
                  left: w * 0.06,
                  top: h * 0.06,
                  child: Prop(kind: props[0], size: p),
                ),
                Positioned(
                  right: w * 0.06,
                  top: h * 0.1,
                  child: Prop(kind: props[1], size: p * 0.8),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: h * 0.04,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (ids.contains('kenza'))
                        PrincessAvatar(look: _avatarLook, size: math.min(h * 0.62, w * 0.5), animate: !reduce),
                      if (ids.contains('luna'))
                        LunaWidget(look: _lunaLook, size: math.min(h * 0.5, w * 0.42), reduceMotion: reduce),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  double _fontFor(String text, bool landscape) {
    if (_narrated) return landscape ? 24 : 20; // compréhension orale : texte discret
    final base = landscape ? 44.0 : 32.0;
    final l = text.length;
    if (l > 140) return base * 0.62;
    if (l > 80) return base * 0.78;
    return base;
  }

  Widget _textCard(String text, bool landscape) {
    final t = widget.bridge.theme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBF2),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: t.secondary, width: 4),
      ),
      child: Center(
        child: SingleChildScrollView(
          child: ReadingText(
            text,
            size: _fontFor(text, landscape),
            color: t.ink,
            weight: _narrated ? FontWeight.w500 : FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _pageView(StoryPage page, bool landscape) {
    if (landscape) {
      return Row(
        children: [
          Expanded(flex: 5, child: _illustration(page.scene)),
          const SizedBox(width: 14),
          Expanded(flex: 4, child: _textCard(page.text, true)),
        ],
      );
    }
    return Column(
      children: [
        Expanded(flex: 5, child: _illustration(page.scene)),
        const SizedBox(height: 10),
        Expanded(flex: _narrated ? 2 : 3, child: _textCard(page.text, false)),
      ],
    );
  }

  /// Double page du livre illustré : image à gauche, texte à droite
  /// (zones des pages mesurées sur histoires_livre_ouvert, 1536 × 1024).
  Widget _bookSpread(StoryPage page) {
    final t = widget.bridge.theme;
    return Center(
      child: AspectRatio(
        aspectRatio: 1536 / 1024,
        child: LayoutBuilder(
          builder: (context, c) {
            final w = c.maxWidth, h = c.maxHeight;
            Rect area(double l, double tp, double r, double b) => Rect.fromLTRB(l * w, tp * h, r * w, b * h);
            final left = area(0.14, 0.15, 0.475, 0.74);
            final right = area(0.535, 0.15, 0.865, 0.74);
            final text = page.text;
            return Stack(
              children: [
                Positioned.fill(
                  child: GraphicImage(_turning ? _tourne : _livre, fit: BoxFit.fill, fallback: (_) => const SizedBox()),
                ),
                Positioned.fromRect(
                  rect: left,
                  child: KeyedSubtree(key: ValueKey('img$_page'), child: _illustration(page.scene)),
                ),
                if (!_turning)
                  Positioned.fromRect(
                    rect: right,
                    child: Center(
                      child: SingleChildScrollView(
                        child: ReadingText(
                          text,
                          size: math.min(_fontFor(text, true), right.height * 0.16),
                          color: t.ink,
                          weight: _narrated ? FontWeight.w500 : FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _cover(Story story, bool landscape) {
    final t = widget.bridge.theme;
    final title = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBF2),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: t.accent, width: 5),
      ),
      // Le titre doit se voir en entier sans défiler (téléphone en paysage).
      child: LayoutBuilder(
        builder: (context, box) {
          final h = box.maxHeight.isFinite ? box.maxHeight : 300.0;
          final font = math.min(landscape ? 46.0 : 32.0, math.max(20.0, h * 0.2));
          final book = math.min(landscape ? 80.0 : 48.0, h * (gameArt(_couverture) ? 0.22 : 0.28));
          return Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (gameArt(_couverture))
                    GraphicImage(
                      _couverture,
                      width: book * 2.2,
                      height: book * 1.65,
                      fit: BoxFit.contain,
                      fallback: (_) => Prop(kind: PropKind.book, size: book),
                    )
                  else
                    Prop(kind: PropKind.book, size: book),
                  SizedBox(height: h * 0.03),
                  ReadingText(story.title, size: font, color: t.ink),
                ],
              ),
            ),
          );
        },
      ),
    );
    if (landscape) {
      return Row(
        children: [
          Expanded(flex: 5, child: _illustration(story.scene)),
          const SizedBox(width: 14),
          Expanded(flex: 4, child: title),
        ],
      );
    }
    return Column(
      children: [
        Expanded(flex: 5, child: _illustration(story.scene)),
        const SizedBox(height: 10),
        Expanded(flex: 3, child: title),
      ],
    );
  }

  Widget _theEnd() {
    final t = widget.bridge.theme;
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Prop(kind: PropKind.star, size: 70),
                SizedBox(width: 10),
                Prop(kind: PropKind.star, size: 100),
                SizedBox(width: 10),
                Prop(kind: PropKind.star, size: 70),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                ReadingText('Fin', size: 96, color: t.primary),
                if (gameArt(_veilleuse)) ...[
                  const SizedBox(width: 16),
                  GraphicImage(
                    _veilleuse,
                    width: 80,
                    height: 120,
                    fit: BoxFit.contain,
                    fallback: (_) => const SizedBox(),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
