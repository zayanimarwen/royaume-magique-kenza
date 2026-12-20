/// Lecteur de scènes narratives (`assets/story/scenes.json`).
///
/// Chaque réplique est dite par la voix de son personnage ; seule la bouche
/// de celui qui parle suit la piste phonétique. Un appui passe à la réplique
/// suivante. Le décor « tour » est la chambre du sommet (lot 03B), avec la
/// bulle de cristal qui s'éclaircit et, au réveil, se dissout en lumières.
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_controller.dart';
import '../../../app/providers.dart';
import '../../../core/audio/audio_manager.dart';
import '../../../core/story/scene_script.dart';
import '../../../core/story/story.dart';
import '../../../ui/art/luna.dart';
import '../../../ui/art/princess.dart';
import '../../../ui/art/props.dart';
import '../../../ui/art/scenery.dart';
import '../../../ui/design/fairy.dart';
import '../../../ui/design/fete_effects.dart';
import '../../../ui/design/world_backdrop.dart';
import '../../../ui/graphics/asset_registry.dart';
import '../../../ui/graphics/gardiens/guardian_figure.dart';
import '../../../ui/graphics/graphic_image.dart';
import '../../../ui/graphics/layered_scene.dart';
import '../../../ui/graphics/rig/character_view.dart';
import '../../../ui/graphics/rig/rig_animator.dart';
import '../../../ui/graphics/zakaria/crystal_bubble.dart';
import '../map/map_data.dart';
import '../widgets/child_kit.dart';
import '../../../ui/design/nav_icon.dart';

/// Scène à jouer quand la tour change d'étape.
String? sceneForStage(TowerStage s) => switch (s) {
  TowerStage.t0 => null,
  TowerStage.t1 => 'S12',
  TowerStage.t2 => 'S13',
  TowerStage.t3 => 'S14',
  TowerStage.awake => 'S16',
};

/// Étape montée dans une scène (rejouée plus tard, elle garde son étape).
TowerStage? _stageOfScene(String id) => switch (id) {
  'S00' => TowerStage.t0,
  'S12' => TowerStage.t1,
  'S13' => TowerStage.t2,
  'S14' || 'S16' => TowerStage.t3,
  _ => null,
};

/// Visite libre de la tour : une seule réplique de Luna, selon l'étape.
SceneScript visitScript(TowerStage stage) => SceneScript(
  id: 'visite',
  title: 'La tour de Zakaria',
  plans: [
    ScenePlan(
      decor: 'tour',
      cast: [
        const SceneCast(who: 'kenza', x: 0.22, mood: 'listening'),
        SceneCast(
          who: 'zakaria',
          x: 0.55,
          state: stage == TowerStage.awake ? 'eveille' : 'bulle',
          mood: stage == TowerStage.awake ? 'happy' : null,
        ),
        const SceneCast(who: 'luna', x: 0.83, mood: 'happy'),
      ],
      lines: [SceneLine(who: 'luna', text: towerStageLabel(stage))],
    ),
  ],
);

const Map<String, Color> _speakerColor = {
  'kenza': Color(0xFFF49AC2),
  'luna': Color(0xFFB49AEB),
  'zakaria': Color(0xFF6C8BE0),
  'narrateur': Color(0xFFE0A93B),
  'gardien': Color(0xFF5BB08A),
};

const Map<String, String> _speakerName = {
  'kenza': 'Kenza',
  'luna': 'Luna',
  'zakaria': 'Zakaria',
  'narrateur': 'Il était une fois',
};

class ScenePlayerScreen extends ConsumerStatefulWidget {
  const ScenePlayerScreen({super.key, required this.sceneId, this.world});
  final String sceneId;
  final String? world;

  @override
  ConsumerState<ScenePlayerScreen> createState() => _ScenePlayerScreenState();
}

class _ScenePlayerScreenState extends ConsumerState<ScenePlayerScreen> {
  late final AppController app = ref.read(appProvider);
  SceneScript? _script;

  /// Monde de la scène (arrivée, morceau du sort, clé), pour le gardien.
  String? _world;
  int _plan = 0;
  int _line = -1;
  bool _finished = false;
  bool _closing = false;

  /// Expressions imposées (personnage → expression).
  final Map<String, String> _expr = {};

  late TowerStage _bubbleStage;
  bool _popped = false;
  bool _awakeShown = false;

  /// La bulle a fini de se dissoudre.
  bool _bubbleGone = false;
  // Le dormeur disparaît avant que Zakaria debout n'apparaisse : jamais deux
  // Zakaria visibles en même temps.
  bool _sleeperGone = false;
  Completer<void>? _wait;
  int _run = 0;

  bool get _reduce => app.parent.reduceMotion;

  String get _guardianName {
    final g = storyWorlds.where((s) => s.id == _world).firstOrNull?.guardian ?? '';
    return g.isEmpty ? '' : g[0].toUpperCase() + g.substring(1);
  }

  MapPlace? get _guardianPlace {
    final w = _world;
    if (w == null) return null;
    for (final p in mapPlaces) {
      if (p.world == w) return p;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    final current = app.rewards.story.stage;
    final target = _stageOfScene(widget.sceneId) ?? current;
    // S12–S14 : la bulle part de l'étape précédente et s'éclaircit sous nos
    // yeux.
    final growing = {'S12', 'S13', 'S14'}.contains(widget.sceneId);
    _bubbleStage = growing ? TowerStage.values[math.max(0, target.index - 1)] : target;
    _load(target);
  }

  Future<void> _load(TowerStage target) async {
    SceneScript? s;
    if (widget.sceneId == 'visite') {
      s = visitScript(app.rewards.story.stage);
    } else {
      final lib = await SceneLibrary.load();
      s = lib.script(widget.sceneId, world: widget.world);
      _world = lib.worldOfArrival(widget.sceneId) ?? widget.world;
    }
    if (!mounted) return;
    if (s == null || s.plans.isEmpty) {
      _exit();
      return;
    }
    setState(() {
      _script = s;
      _awakeShown = s!.plans.first.cast.any((c) => c.who == 'zakaria' && c.state == 'eveille');
      _popped = _awakeShown;
      _bubbleGone = _awakeShown;
      _sleeperGone = _awakeShown;
    });
    unawaited(_play(target));
  }

  Future<void> _play(TowerStage target) async {
    final run = ++_run;
    final s = _script!;
    for (var p = 0; p < s.plans.length; p++) {
      if (!mounted || run != _run) return;
      final plan = s.plans[p];
      final wasBubble = p > 0 && s.plans[p - 1].cast.any((c) => c.who == 'zakaria' && c.state == 'bulle');
      final nowAwake = plan.cast.any((c) => c.who == 'zakaria' && c.state == 'eveille');
      setState(() {
        _plan = p;
        _line = -1;
      });
      if (wasBubble && nowAwake) {
        // Réveil : la bulle se dissout en lumières, puis Zakaria apparaît.
        setState(() => _popped = true);
        await _pause(_reduce ? 100 : 700);
        if (!mounted || run != _run) return;
        setState(() => _sleeperGone = true);
        await _pause(_reduce ? 100 : 400);
        if (!mounted || run != _run) return;
        setState(() => _awakeShown = true);
        await _pause(_reduce ? 200 : 900);
        if (!mounted || run != _run) return;
        setState(() => _bubbleGone = true);
      } else if (p == 0) {
        await _pause(_reduce ? 150 : 600);
      }
      for (var l = 0; l < plan.lines.length; l++) {
        if (!mounted || run != _run) return;
        final line = plan.lines[l];
        // Un gardien ne parle que s'il est dessiné avec une bouche animée.
        if (line.who == 'gardien' && !guardianCanTalk(_world)) continue;
        setState(() {
          _line = l;
          _expr.addAll(line.expressions);
        });
        // La bulle s'éclaircit pendant la première réplique.
        if (p == 0 && l == 0 && _bubbleStage != target && target != TowerStage.awake) {
          Future<void>.delayed(const Duration(milliseconds: 500), () {
            if (mounted) setState(() => _bubbleStage = target);
          });
        }
        await _say(line);
      }
    }
    if (!mounted || run != _run) return;
    _finish();
  }

  Future<void> _pause(int ms) async {
    final c = _wait = Completer<void>();
    final timer = Timer(Duration(milliseconds: ms), () {
      if (!c.isCompleted) c.complete();
    });
    await c.future;
    timer.cancel();
  }

  /// Dit une réplique ; attend au moins le temps de la lire, interrompue par
  /// un appui.
  Future<void> _say(SceneLine line) async {
    final sw = Stopwatch()..start();
    final c = _wait = Completer<void>();
    unawaited(
      app.audio.sayAs(line.who, line.text).whenComplete(() async {
        final min = (line.text.length * 55).clamp(1400, 5500);
        final rest = min - sw.elapsedMilliseconds;
        if (rest > 0) await Future<void>.delayed(Duration(milliseconds: rest));
        await Future<void>.delayed(const Duration(milliseconds: 350));
        if (!c.isCompleted) c.complete();
      }),
    );
    await c.future;
  }

  void _next() {
    if (_finished) {
      _exit();
      return;
    }
    final c = _wait;
    if (c != null && !c.isCompleted) {
      unawaited(app.audio.stopVoice());
      c.complete();
    }
  }

  void _finish() {
    final id = widget.sceneId;
    app.markSceneSeen(id);
    setState(() => _finished = true);
  }

  void _skipAll() {
    _run++;
    unawaited(app.audio.stopVoice());
    final c = _wait;
    if (c != null && !c.isCompleted) c.complete();
    _finish();
    _exit();
  }

  void _exit() {
    if (_closing) return;
    _closing = true;
    _run++;
    unawaited(app.audio.stopVoice());
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  void dispose() {
    _run++;
    final c = _wait;
    if (c != null && !c.isCompleted) c.complete();
    super.dispose();
  }

  // ------------------------------------------------------------ rendu

  SceneLine? get _current {
    final s = _script;
    if (s == null || _line < 0) return null;
    final lines = s.plans[_plan].lines;
    return _line < lines.length ? lines[_line] : null;
  }

  String? _moodOf(SceneCast c) {
    final line = _current;
    if (line != null && line.who == c.who && line.mood != null) return line.mood;
    if (line != null && line.who == c.who && c.mood == null) return 'talking';
    return c.mood;
  }

  CharacterMood _charMood(String? m) => CharacterMood.values.asNameMap()[m] ?? CharacterMood.idle;

  LunaMood _lunaMood(String? m) =>
      LunaMood.values.asNameMap()[m] ??
      switch (m) {
        'dancing' => LunaMood.celebrating,
        'waving' => LunaMood.happy,
        _ => LunaMood.idle,
      };

  /// Illustration fixe d'un moment clé (retrouvailles) : en paysage, elle
  /// remplit l'écran ; en portrait, elle reste entière (personnages au
  /// centre) au-dessus du sous-titre, sur la même image floutée.
  Widget _fixedIllustration(String id, Widget fallback) {
    if (!AssetRegistry.instance.has(id)) return fallback;
    return LayoutBuilder(
      builder: (context, c) {
        final full = GraphicImage(
          id,
          key: ValueKey('scene_illustration_$id'),
          fit: BoxFit.cover,
          fallback: (_) => fallback,
        );
        if (c.maxWidth >= c.maxHeight * 1.1) return full;
        final panelH = math.max(110.0, c.maxHeight * 0.17);
        return Stack(
          fit: StackFit.expand,
          children: [
            ImageFiltered(
              imageFilter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: ColorFiltered(
                colorFilter: const ColorFilter.mode(Color(0xFFB9A6E0), BlendMode.modulate),
                child: GraphicImage(id, fit: BoxFit.cover, fallback: (_) => fallback),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              bottom: panelH,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(color: const Color(0xFFFFC94A), width: 4),
                        boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 18, offset: Offset(0, 6))],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: GraphicImage(
                          id,
                          key: ValueKey('scene_illustration_$id'),
                          fit: BoxFit.cover,
                          fallback: (_) => fallback,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Décor d'un monde de l'aventure : le fond illustré d'un de ses jeux
  /// (même lieu), sinon le paysage dessiné du thème.
  Widget _worldDecor(String decor, Widget drawn) {
    // Décors de l'histoire hors des mondes : le pré du château (fond des
    // bulles), le même la nuit, et la carte du royaume.
    final fixed = switch (decor) {
      'chateau' || 'chateau_nuit' => 'games/bulles/bulles_fond',
      'carte' => 'worlds/carte/carte_tile_01',
      _ => null,
    };
    if (fixed != null && AssetRegistry.instance.has(fixed)) {
      final img = GraphicImage(fixed, key: ValueKey('scene_decor_$decor'), fit: BoxFit.cover, fallback: (_) => drawn);
      if (decor != 'chateau_nuit') return img;
      // Nuit : le même pré, teinté de bleu.
      return ColorFiltered(colorFilter: const ColorFilter.mode(Color(0xFF6E6FB8), BlendMode.modulate), child: img);
    }
    // Décor propre au monde (lot 06), s'il est livré.
    final own = 'worlds/$decor/${decor}_scene_bg';
    if (AssetRegistry.instance.has(own)) {
      return GraphicImage(own, key: ValueKey('scene_decor_$decor'), fit: BoxFit.cover, fallback: (_) => drawn);
    }
    final sw = storyWorlds.where((w) => w.id == decor).firstOrNull;
    if (sw == null) return drawn;
    for (final a in sw.activities) {
      final owner = illustratedSceneOwner(a, AssetRegistry.instance);
      if (owner == null) continue;
      return GraphicImage(
        'games/$owner/${owner}_fond',
        key: ValueKey('scene_decor_$owner'),
        fit: BoxFit.cover,
        fallback: (_) => drawn,
      );
    }
    return drawn;
  }

  @override
  Widget build(BuildContext context) {
    final t = app.theme;
    final s = _script;
    final plan = s?.plans[_plan];
    final decor = plan?.decor ?? 'tour';
    final background = decor == 'retrouvailles'
        ? _fixedIllustration(
            'story/retrouvailles_illustration',
            SceneryBackground.themed(kind: t.scene, animate: !_reduce),
          )
        : decor == 'tour'
        ? LayeredScene(
            scene: 'worlds/tour_zakaria_sommet',
            reduceMotion: _reduce,
            fallback: SceneryBackground.themed(kind: t.scene, animate: !_reduce),
          )
        : _worldDecor(decor, SceneryBackground.themed(kind: t.scene, animate: !_reduce));
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (did, _) {
        if (!did) _exit();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF39245D),
        body: GestureDetector(
          key: const ValueKey('scene_tap'),
          behavior: HitTestBehavior.opaque,
          onTap: _next,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(child: background),
              // Feux d'artifice dans le ciel, derrière les personnages.
              if (plan?.effect == 'fete' && !_reduce)
                const Positioned.fill(child: FeteEffects(key: ValueKey('scene_feux'), confetti: false)),
              if (plan != null) Positioned.fill(child: _stage(plan, decor == 'tour')),
              SafeArea(child: _hud(decor == 'tour')),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stage(ScenePlan plan, bool tower) => LayoutBuilder(
    builder: (context, c) {
      final w = c.maxWidth, h = c.maxHeight;
      final portrait = h > w;
      final panelH = portrait ? math.max(110.0, h * 0.17) : math.max(84.0, h * 0.17);
      final ground = h - panelH - (portrait ? 18 : 6);
      // À trois personnages debout en portrait, on réduit et on écarte
      // pour qu'aucun ne cache les autres.
      final standing = plan.cast
          .where(
            (c) =>
                c.who == 'kenza' ||
                c.who == 'luna' ||
                (c.who == 'gardien' && _guardianPlace != null) ||
                (c.who == 'zakaria' && c.state == 'eveille' && _awakeShown),
          )
          .length;
      final crowded = portrait && standing >= 3;
      final charH = (portrait ? math.min(h * 0.27, w * 0.62) : math.min(h * 0.52, w * 0.3)) * (crowded ? 0.8 : 1);
      final children = <Widget>[];
      final speaker = _current?.who;
      // Le gardien est dessiné derrière Kenza et Luna (ailes, bras levé).
      final order = [...plan.cast.where((c) => c.who == 'gardien'), ...plan.cast.where((c) => c.who != 'gardien')];
      for (final cast in order) {
        // Fête (lot 09) en paysage : les grappes de ballons du premier plan
        // occupent les bords ; les personnages se resserrent vers le centre.
        final lx = plan.decor == 'fete' ? 0.5 + (cast.x - 0.5) * 0.62 : cast.x;
        final cx = portrait ? (crowded ? 0.06 + 0.86 * cast.x : 0.14 + 0.72 * cast.x) * w : lx * w;
        Widget? body;
        double bw = 0, bh = 0, bottomY = ground;
        switch (cast.who) {
          case 'kenza':
            bh = charH;
            bw = charH * 200 / 280;
            body = PrincessAvatar(
              look: app.profile.avatarLook,
              size: charH,
              animate: !_reduce,
              mood: _charMood(_moodOf(cast)),
              talking: speaker == 'kenza',
            );
          case 'luna':
            bh = bw = charH * 0.92;
            body = Transform.flip(
              flipX: true,
              child: LunaWidget(
                look: app.profile.lunaLook,
                size: bw,
                mood: _lunaMood(_moodOf(cast)),
                talking: speaker == 'luna',
                reduceMotion: _reduce,
              ),
            );
          case 'zakaria':
            if (cast.state == 'eveille' && _awakeShown) {
              bh = charH * 1.12;
              bw = bh * 0.667;
              body = TweenAnimationBuilder<double>(
                key: const ValueKey('zakaria_awake'),
                tween: Tween(begin: _reduce ? 1 : 0, end: 1),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutBack,
                builder: (_, k, child) => Opacity(
                  opacity: k.clamp(0.0, 1.0),
                  child: Transform.scale(scale: 0.85 + 0.15 * k, alignment: Alignment.bottomCenter, child: child),
                ),
                child: CharacterView(
                  rig: 'zakaria_tq',
                  width: bw,
                  height: bh,
                  mood: _charMood(_moodOf(cast)),
                  talking: speaker == 'zakaria',
                  viseme: speaker == 'zakaria' ? AudioManager.viseme : null,
                  reduceMotion: _reduce,
                  fallback: (_) => SizedBox(width: bw, height: bh),
                ),
              );
            }
            // La bulle reste le temps de se dissoudre.
            if (cast.state == 'bulle' || !_bubbleGone) {
              final size = portrait ? math.min(w * 0.92, ground - charH - 70) : math.min(h * 0.72, w * 0.36);
              final bx = portrait ? w / 2 : cx;
              final by = portrait ? ground - charH + size * 0.06 : ground + size * 0.07;
              children.add(
                Positioned(
                  key: const ValueKey('scene_bulle'),
                  left: bx - size / 2,
                  top: by - size,
                  width: size,
                  height: size,
                  child: IgnorePointer(
                    ignoring: true,
                    // Au réveil, le prince couché s'efface quand Zakaria
                    // debout apparaît.
                    child: AnimatedOpacity(
                      opacity: _sleeperGone && cast.state == 'eveille' ? 0 : 1,
                      duration: Duration(milliseconds: _reduce ? 0 : 350),
                      child: CrystalBubble(
                        size: size,
                        stage: _bubbleStage,
                        expression: _expr['zakaria'],
                        talking: speaker == 'zakaria' && cast.state == 'bulle',
                        popped: _popped,
                        reduceMotion: _reduce,
                      ),
                    ),
                  ),
                ),
              );
            }
          case 'gardien':
            final place = _guardianPlace;
            if (place == null) break;
            Widget floatingPlace(double size) => _Floating(
              reduce: _reduce,
              child: GraphicImage(
                place.assetId,
                size: size,
                fallback: (_) => Prop(kind: place.icon, size: size),
              ),
            );
            // Gardien illustré (lot 07), à l'échelle de Kenza ; il salue à
            // chaque plan où il apparaît. Sinon, en attendant son
            // illustration, le lieu du monde flotte entre Kenza et Luna.
            final gs = guardianSize(_world, charH);
            if (gs != null) {
              bw = gs.width;
              bh = gs.height;
              body = GuardianFigure(
                key: ValueKey('gardien_$_plan'),
                world: _world!,
                size: gs,
                talking: speaker == 'gardien',
                viseme: speaker == 'gardien' ? AudioManager.viseme : null,
                reduceMotion: _reduce,
                fallback: (_) => floatingPlace(bh),
              );
            } else {
              bw = bh = charH * 0.8;
              bottomY = ground - charH * 0.12;
              body = floatingPlace(bw);
            }
          default:
            break;
        }
        if (body == null) continue;
        final enter = cast.enter;
        Widget placed = body;
        if (enter != null && !_reduce) {
          placed = TweenAnimationBuilder<double>(
            key: ValueKey('enter_${_plan}_${cast.who}'),
            tween: Tween(begin: 1, end: 0),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (_, k, child) =>
                Transform.translate(offset: Offset((enter == 'gauche' ? -1 : 1) * k * w * 0.5, 0), child: child),
            child: body,
          );
        }
        children.add(
          Positioned(
            key: ValueKey('scene_${cast.who}'),
            left: cx - bw / 2,
            top: bottomY - bh,
            width: bw,
            height: bh,
            child: IgnorePointer(child: placed),
          ),
        );
      }
      // Les personnages au premier plan sont dessinés après la bulle.
      if (plan.effect == 'cle_vole' && tower) {
        children.add(
          Positioned.fill(
            child: IgnorePointer(
              child: _FlyingKey(key: ValueKey('cle_$_plan'), reduce: _reduce),
            ),
          ),
        );
      }
      if (plan.effect == 'objet_magique' && _world != null) {
        children.add(
          Positioned(
            left: w * 0.5 - charH * 0.36,
            top: ground - charH * 1.62,
            width: charH * 0.72,
            height: charH * 0.72,
            child: IgnorePointer(
              child: _MagicObjectReveal(key: ValueKey('objet_$_plan'), world: _world!, reduce: _reduce),
            ),
          ),
        );
      }
      // Confettis illustrés (lot 09) devant les personnages, sous le sous-titre.
      if ((plan.effect == 'fete' || plan.effect == 'confettis') && !_reduce) {
        children.add(const Positioned.fill(child: FeteEffects(key: ValueKey('scene_confettis'), fireworks: false)));
      }
      if (plan.effect == 'bulles' && !_reduce) {
        children.add(Positioned.fill(child: const IgnorePointer(child: _SoapBubbles())));
      }
      // Premier plan du monde (lot 06) : feuillages et objets devant les
      // personnages, collés aux bords, centre vide ; le sous-titre reste
      // au-dessus pour rester lisible.
      final near = 'worlds/${plan.decor}/${plan.decor}_scene_near';
      if (AssetRegistry.instance.has(near)) {
        children.add(
          Positioned.fill(
            child: IgnorePointer(
              child: GraphicImage(near, fit: BoxFit.cover, fallback: (_) => const SizedBox()),
            ),
          ),
        );
      }
      children.add(Positioned(left: 12, right: 12, bottom: 10, height: panelH - 14, child: _subtitle(portrait)));
      return Stack(clipBehavior: Clip.none, children: children);
    },
  );

  Widget _subtitle(bool portrait) {
    final line = _current;
    final color = _speakerColor[line?.who] ?? const Color(0xFFB49AEB);
    return AnimatedSwitcher(
      duration: Duration(milliseconds: _reduce ? 0 : 250),
      child: line == null && !_finished
          ? const SizedBox.shrink()
          : Container(
              key: ValueKey('sub_${_plan}_${_line}_$_finished'),
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              decoration: BoxDecoration(
                color: const Color(0xF2FFF5E3),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: color, width: 3),
                boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 12, offset: Offset(0, 4))],
              ),
              child: _finished
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.touch_app_rounded, color: Color(0xFF8E7CF0), size: 34),
                        const SizedBox(width: 10),
                        Flexible(child: Text('Fin', style: kidText(26, const Color(0xFF39245D)))),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _speakerName[line!.who] ?? (line.who == 'gardien' ? _guardianName : line.who),
                          key: ValueKey('scene_speaker_${line.who}'),
                          style: kidText(MediaQuery.sizeOf(context).shortestSide >= 600 ? 19 : 16, color),
                        ),
                        const SizedBox(height: 2),
                        // Texte posé à la largeur du panneau (retour à la
                        // ligne), réduit seulement s'il dépasse en hauteur.
                        Flexible(
                          child: LayoutBuilder(
                            builder: (context, box) => FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: SizedBox(
                                width: box.maxWidth,
                                child: Text(
                                  line.text,
                                  key: const ValueKey('scene_line'),
                                  style: kidText(
                                    portrait ? 20 : (MediaQuery.sizeOf(context).shortestSide >= 600 ? 26 : 22),
                                    const Color(0xFF39245D),
                                    bold: false,
                                  ).copyWith(fontStyle: line.who == 'narrateur' ? FontStyle.italic : FontStyle.normal),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
    );
  }

  Widget _hud(bool tower) {
    final keys = app.rewards.story.keys;
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FairyRoundButton(
            key: const ValueKey('scene_back'),
            size: 54,
            color: const Color(0xFFB49AEB),
            semanticLabel: 'Retour',
            onTap: _exit,
            icon: const NavIcon(Icons.arrow_back_rounded, color: Colors.white, size: 30),
          ),
          const Spacer(),
          if (tower)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: const Color(0xCCFFF5E3), borderRadius: BorderRadius.circular(20)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < storyWorlds.length; i++)
                    Opacity(
                      opacity: i < keys ? 1 : 0.25,
                      child: const Prop(kind: PropKind.key, size: 24),
                    ),
                ],
              ),
            ),
          const Spacer(),
          FairyRoundButton(
            key: const ValueKey('scene_skip'),
            size: 54,
            color: const Color(0xFFF49AC2),
            semanticLabel: 'Passer l’histoire',
            onTap: _skipAll,
            icon: const Icon(Icons.fast_forward_rounded, color: Colors.white, size: 30),
          ),
        ],
      ),
    );
  }
}

/// Clé de cristal qui vole jusqu'à la bulle.
class _FlyingKey extends StatelessWidget {
  const _FlyingKey({super.key, required this.reduce});
  final bool reduce;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) => TweenAnimationBuilder<double>(
      tween: Tween(begin: reduce ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 1800),
      curve: Curves.easeInOutCubic,
      builder: (_, k, _) {
        final from = Offset(c.maxWidth * 0.2, c.maxHeight * 0.75);
        final to = Offset(c.maxWidth * 0.55, c.maxHeight * 0.42);
        final p = Offset.lerp(from, to, k)! + Offset(0, -math.sin(k * math.pi) * c.maxHeight * 0.18);
        final glow = k > 0.85 ? (1 - (k - 0.85) / 0.15) : 1.0;
        return Stack(
          children: [
            Positioned(
              left: p.dx - 28,
              top: p.dy - 28,
              child: Opacity(
                opacity: glow.clamp(0.0, 1.0),
                child: Transform.rotate(
                  angle: k * math.pi * 2,
                  child: const Prop(kind: PropKind.key, size: 56),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

/// Image de l'objet magique d'un monde (lot de narration, REQ-07) ; une
/// baguette dessinée en attendant l'illustration.
String magicObjectAsset(String world) =>
    'items/objets_magiques/objet_${switch (world) {
      'jardin' => 'arrosoir_lettres',
      'foret' => 'flute_sons',
      'gare' => 'sifflet_or',
      'academie' => 'plume_etoile',
      'bibliotheque' => 'marque_page',
      'village' => 'bourse_enchantee',
      'grotte' => 'lanterne_cristal',
      _ => 'boussole_etoile',
    }}';

/// L'objet magique apparaît dans un halo doré, fait un tour sur lui-même,
/// puis flotte doucement (S15).
class _MagicObjectReveal extends StatefulWidget {
  const _MagicObjectReveal({super.key, required this.world, required this.reduce});
  final String world;
  final bool reduce;
  @override
  State<_MagicObjectReveal> createState() => _MagicObjectRevealState();
}

class _MagicObjectRevealState extends State<_MagicObjectReveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400));

  @override
  void initState() {
    super.initState();
    if (widget.reduce) {
      _c.value = 1;
    } else {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final size = box.biggest.shortestSide;
      final object = GraphicImage(
        magicObjectAsset(widget.world),
        width: size * 0.62,
        height: size * 0.62,
        fallback: (_) => Prop(kind: PropKind.wand, size: size * 0.55),
      );
      return TweenAnimationBuilder<double>(
        // Entrée : l'objet grandit et fait un tour (une seule fois).
        tween: Tween(begin: widget.reduce ? 1 : 0, end: 1),
        duration: const Duration(milliseconds: 1300),
        curve: Curves.easeOutBack,
        builder: (_, k, _) => AnimatedBuilder(
          animation: _c,
          builder: (_, _) {
            final t = _c.value * 2 * math.pi;
            final pulse = widget.reduce ? 1.0 : 0.92 + 0.08 * math.sin(t);
            final float = widget.reduce ? 0.0 : math.sin(t) * size * 0.03;
            return Stack(
              alignment: Alignment.center,
              children: [
                Opacity(
                  opacity: k.clamp(0.0, 1.0),
                  child: Container(
                    width: size * pulse,
                    height: size * pulse,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [Color(0xCCFFF1B8), Color(0x66FFC94A), Color(0x00FFC94A)],
                        stops: [0.0, 0.55, 1.0],
                      ),
                    ),
                  ),
                ),
                Transform.translate(
                  offset: Offset(0, float),
                  child: Transform.scale(
                    scale: k.clamp(0.0, 1.2),
                    child: Transform(
                      alignment: Alignment.center,
                      // Un tour sur l'axe vertical pendant l'entrée.
                      transform: Matrix4.identity()..rotateY((1 - k.clamp(0.0, 1.0)) * 2 * math.pi),
                      child: object,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      );
    },
  );
}

/// Petites bulles de savon qui montent doucement (fête du réveil).
class _SoapBubbles extends StatefulWidget {
  const _SoapBubbles();
  @override
  State<_SoapBubbles> createState() => _SoapBubblesState();
}

class _SoapBubblesState extends State<_SoapBubbles> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, _) => CustomPaint(painter: _BubblesPainter(_c.value)),
  );
}

class _BubblesPainter extends CustomPainter {
  _BubblesPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(11);
    for (var i = 0; i < 22; i++) {
      final speed = 0.6 + rnd.nextDouble() * 0.8;
      final phase = rnd.nextDouble();
      final k = (t * speed + phase) % 1.0;
      final x = size.width * rnd.nextDouble() + math.sin((k + phase) * 6) * 14;
      final y = size.height * (1.05 - k * 1.1);
      final r = 6 + rnd.nextDouble() * 16;
      final a = math.sin(k * math.pi) * 0.75;
      canvas.drawCircle(
        Offset(x, y),
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..color = Colors.white.withValues(alpha: a),
      );
      canvas.drawCircle(
        Offset(x - r * 0.35, y - r * 0.35),
        r * 0.22,
        Paint()..color = Colors.white.withValues(alpha: a * 0.8),
      );
    }
  }

  @override
  bool shouldRepaint(_BubblesPainter o) => o.t != t;
}

/// Lente oscillation verticale (lieu-gardien provisoire).
class _Floating extends StatefulWidget {
  const _Floating({required this.child, required this.reduce});
  final Widget child;
  final bool reduce;

  @override
  State<_Floating> createState() => _FloatingState();
}

class _FloatingState extends State<_Floating> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));

  @override
  void initState() {
    super.initState();
    if (!widget.reduce) _c.repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, child) =>
        Transform.translate(offset: Offset(0, -6 * Curves.easeInOut.transform(_c.value)), child: child),
    child: widget.child,
  );
}
