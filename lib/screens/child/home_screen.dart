/// Accueil de l'enfant : la carte interactive du royaume.
///
/// On fait glisser la carte, on touche un lieu : Kenza et Luna y marchent,
/// puis le lieu s'ouvre avec ses jeux, sa progression dans l'aventure et son
/// gardien. Un mode catalogue (bouton grille) montre tous les jeux d'un coup.
/// Luna propose une activité (épingle dorée sur la carte et bulle en bas).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_controller.dart';
import '../../app/providers.dart';
import '../../app/themes.dart';
import '../../core/story/story.dart';
import '../../games/activities.dart';
import '../../ui/art/luna.dart';
import '../../ui/art/princess.dart';
import '../../ui/art/props.dart';
import '../../ui/art/scenery.dart';
import '../../ui/design/activity_icon.dart';
import '../../ui/design/fairy.dart';
import '../../ui/graphics/asset_registry.dart';
import '../../ui/graphics/graphic_image.dart';
import '../../ui/widgets/common.dart';
import '../../ui/widgets/quit_dialog.dart';
import 'map/kingdom_map.dart';
import 'map/map_data.dart';
import 'widgets/bedtime_ritual.dart';
import 'widgets/child_kit.dart';
import 'widgets/quest_badge.dart';
import '../../ui/design/nav_icon.dart';

PropKind propOf(String name) => PropKind.values.asNameMap()[name] ?? PropKind.star;

/// Accueil de Luna : une seule fois par lancement de l'application.
bool _welcomedThisLaunch = false;

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  /// Pour les tests : rejouer l'accueil comme au lancement.
  @visibleForTesting
  static void resetLaunchState() {
    _welcomedThisLaunch = false;
    KingdomMap.resetAvatar();
  }

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  /// Boutons déjà présentés par Luna (1er toucher = nom, 2e = lancement).
  final Set<String> _introduced = {};
  final GlobalKey<KingdomMapState> _mapKey = GlobalKey();
  String? _pauseText;
  String? _restText;
  MapPlace? _open;
  bool _catalogue = false;

  AppController get app => ref.read(appProvider);

  @override
  void initState() {
    super.initState();
    final app = ref.read(appProvider);
    final greet = !_welcomedThisLaunch;
    _welcomedThisLaunch = true;
    final welcome = greet
        ? app.dialogue.welcome(
            DateTime.now(),
            firstTime: app.model.history.isEmpty,
            returning: app.model.sessions.isNotEmpty,
          )
        : null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      safeAudio(() => app.audio.playMusic(app.theme.music));
      if (!greet) return;
      // L'histoire d'abord : ouverture, repos ou retour de Luna.
      final scene = app.launchScene(DateTime.now(), resting: _blocked(app));
      if (scene != null) {
        app.markSceneSeen(scene);
        context.push('/scene/$scene');
        return;
      }
      if (_blocked(app)) {
        lunaSay(app, _restLine(app));
      } else {
        lunaSay(app, welcome);
      }
    });
  }

  String? _restLine(AppController app) =>
      _restText ??= app.lunaLine(app.dailyCapReached ? 'session_cap_reached' : 'pause_start');

  /// Pause imposée : plafond quotidien strict, ou séance terminée en mode
  /// strict tant que la pause (20 min, délai d'une nouvelle séance) n'est pas faite.
  bool _blocked(AppController app) {
    if (app.dailyCapReached) return true;
    if (!app.parent.strictCap || !app.sessionTimeUp) return false;
    final last = app.model.sessions.isEmpty ? null : app.model.sessions.last.end;
    return last != null && DateTime.now().difference(last).inMinutes < 20;
  }

  void _play(String id) {
    safeAudio(() => app.audio.stopVoice());
    context.go('/play/$id');
  }

  void _tapActivity(ActivityDef a) {
    if (_introduced.contains(a.id)) {
      _play(a.id);
    } else {
      setState(() => _introduced.add(a.id));
      lunaSay(app, a.title);
    }
  }

  /// Château, jardin, trophées, garde-robe : sans risque, on y va directement.
  void _tapPlace(String key, String spoken, String route) {
    lunaSay(app, spoken);
    context.go(route);
  }

  List<ActivityDef> _activitiesOf(MapPlace p) {
    final ids = activitiesOfPlace(p);
    return [
      for (final a in app.availableActivities)
        if (ids.contains(a.id)) a,
    ];
  }

  List<ActivityDef> _lockedOf(MapPlace p) {
    final ids = activitiesOfPlace(p);
    return [
      for (final a in app.lockedActivities)
        if (ids.contains(a.id)) a,
    ];
  }

  void _tapLocked(ActivityDef a) => lunaSay(app, app.lockedReason(a));

  void _onMapTap(MapPlace p) {
    setState(() => _open = null);
    lunaSay(app, p.name);
  }

  void _onArrive(MapPlace p) {
    if (p.kind == PlaceKind.tower) {
      final keys = app.rewards.story.keys;
      final left = storyWorlds.length - keys;
      lunaSay(
        app,
        left <= 0
            ? 'Zakaria est réveillé ! Merci Kénza !'
            : 'Zakaria dort dans sa bulle de cristal. Chaque clé le réveille un peu. Il nous manque $left clé${left > 1 ? 's' : ''}.',
      );
    }
    setState(() => _open = p);
    // Premier passage dans un monde : Luna et le gardien accueillent Kenza.
    final w = p.world;
    final scene = w == null ? null : app.arrivalScene(w);
    if (scene != null) {
      app.markSceneSeen(scene);
      safeAudio(() => app.audio.stopVoice());
      context.push('/scene/$scene');
    }
  }

  Set<String> _disabledPlaces() => {
    for (final p in mapPlaces)
      if (p.kind == PlaceKind.world && _activitiesOf(p).isEmpty && _lockedOf(p).isEmpty) p.id,
  };

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    final t = app.theme;
    final blocked = _blocked(app);
    // Retour Android depuis l'accueil : fermer le lieu ouvert, puis
    // confirmation avant de quitter.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (_open != null || _catalogue) {
          setState(() {
            _open = null;
            _catalogue = false;
          });
          return;
        }
        if (await confirmQuit(context, color: t.primary)) await quitApp();
      },
      child: Scaffold(
        body: blocked
            ? _RestBackground(
                app: app,
                dusk: app.dailyCapReached,
                child: SafeArea(
                  child: Column(
                    children: [
                      _TopBar(app: app, onCatalogue: null),
                      Expanded(child: _restView(app)),
                    ],
                  ),
                ),
              )
            : _kingdom(app),
      ),
    );
  }

  Widget _kingdom(AppController app) {
    final suggestion = app.suggestActivity();
    final suggestedPlace = suggestion == null ? null : placeOfActivity(suggestion.id);
    final showPause = app.sessionTimeUp;
    if (showPause) _pauseText ??= app.lunaLine('pause_suggest');
    final pad = MediaQuery.paddingOf(context);
    return LayoutBuilder(
      builder: (context, c) {
        final portrait = c.maxHeight > c.maxWidth * 1.15;
        final compact = c.maxHeight < 500;
        return Stack(
          children: [
            Positioned.fill(
              child: KingdomMap(
                key: _mapKey,
                app: app,
                suggested: suggestedPlace?.id,
                disabled: _disabledPlaces(),
                onTap: _onMapTap,
                onArrive: _onArrive,
                topInset: portrait ? pad.top + 70 : 0,
                bottomInset: portrait ? 150 + pad.bottom : 0,
              ),
            ),
            if (_catalogue) Positioned.fill(child: _catalogueView(app, pad, compact)),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: SafeArea(
                bottom: false,
                child: _TopBar(
                  app: app,
                  onCatalogue: () => setState(() {
                    _catalogue = !_catalogue;
                    _open = null;
                  }),
                  catalogueOn: _catalogue,
                ),
              ),
            ),
            if (!_catalogue && _open == null && !(showPause && _pauseText != null))
              Positioned(
                top: pad.top + (compact || c.maxWidth < 520 ? 62 : 74),
                left: 10 + pad.left,
                child: QuestBadge(app: app, compact: compact || c.maxWidth < 520),
              ),
            if (showPause && _pauseText != null && !_catalogue)
              Positioned(
                top: pad.top + 74,
                left: 12,
                right: 12,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: _PauseBanner(app: app, text: _pauseText!, onListen: () => lunaSay(app, _pauseText)),
                  ),
                ),
              ),
            if (!_catalogue && _open == null)
              Positioned(
                left: 10 + pad.left,
                bottom: 8 + pad.bottom,
                right: portrait ? 10 + pad.right : null,
                child: _SuggestionCard(
                  app: app,
                  def: suggestion,
                  compact: compact || c.maxWidth < 520,
                  onPlay: _play,
                  onShow: suggestedPlace == null || c.maxWidth < 520
                      ? null
                      : () => _mapKey.currentState?.goTo(suggestedPlace),
                ),
              ),
            if (_open != null) ...[
              Positioned.fill(
                child: GestureDetector(
                  key: const ValueKey('place_scrim'),
                  onTap: () => setState(() => _open = null),
                  child: ColoredBox(color: Fairy.nuit.withValues(alpha: 0.18)),
                ),
              ),
              Positioned(
                left: portrait ? 8 : null,
                right: 8 + pad.right,
                bottom: 8 + pad.bottom,
                width: portrait ? null : (c.maxWidth * 0.46).clamp(340, 520),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: c.maxHeight - pad.top - pad.bottom - (portrait ? 120 : 84)),
                  child: _PlacePanel(
                    key: ValueKey('panel_${_open!.id}'),
                    app: app,
                    place: _open!,
                    activities: _activitiesOf(_open!),
                    locked: _lockedOf(_open!),
                    introduced: _introduced,
                    onActivity: _tapActivity,
                    onLocked: _tapLocked,
                    onExtra: _tapPlace,
                    onClose: () => setState(() => _open = null),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  // ---------------------------------------------------------------- catalogue

  Widget _catalogueView(AppController app, EdgeInsets pad, bool compact) {
    final t = app.theme;
    final groups = <(MapPlace, List<ActivityDef>)>[
      for (final p in mapPlaces)
        if (_activitiesOf(p).isNotEmpty || _lockedOf(p).isNotEmpty) (p, _activitiesOf(p)),
    ];
    return Container(
      key: const ValueKey('catalogue'),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Fairy.creme.withValues(alpha: 0.92),
            Color.lerp(Fairy.creme, t.secondary, 0.25)!.withValues(alpha: 0.95),
          ],
        ),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(12 + pad.left, pad.top + 80, 12 + pad.right, 24 + pad.bottom),
        child: LayoutBuilder(
          builder: (context, c) {
            final cols = c.maxWidth >= 1000 ? 3 : (c.maxWidth >= 640 ? 2 : 1);
            final w = (c.maxWidth - (cols - 1) * 14) / cols;
            return Wrap(
              spacing: 14,
              runSpacing: 18,
              children: [
                for (final (p, acts) in groups)
                  SizedBox(
                    width: w,
                    child: _PlaceGroup(
                      app: app,
                      place: p,
                      activities: acts,
                      locked: _lockedOf(p),
                      introduced: _introduced,
                      onActivity: _tapActivity,
                      onLocked: _tapLocked,
                    ),
                  ),
                if (groups.isEmpty) _NoActivities(theme: t),
              ],
            );
          },
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- repos

  Widget _restView(AppController app) {
    final t = app.theme;
    final daily = app.dailyCapReached;
    final line = _restLine(app);
    return SingleChildScrollView(
      key: const ValueKey('rest_view'),
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            children: [
              LunaWidget(look: app.profile.lunaLook, size: 190, mood: LunaMood.sleeping),
              const SizedBox(height: 12),
              FairyRibbon(text: daily ? 'À demain !' : 'C’est l’heure de la pause', color: t.primary, fontSize: 30),
              const SizedBox(height: 14),
              if (line != null) SpeechBubble(text: line, theme: t),
              // Fin de journée : Kenza choisit où Luna dort ce soir.
              if (daily) ...[const SizedBox(height: 16), BedtimeRitual(app: app)],
              const SizedBox(height: 18),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 14,
                runSpacing: 12,
                children: [
                  _ExtraButton(
                    app: app,
                    k: 'castle',
                    label: 'Château',
                    icon: PropKind.castleSmall,
                    route: '/castle',
                    onTap: _tapPlace,
                  ),
                  _ExtraButton(
                    app: app,
                    k: 'garden',
                    label: 'Jardin',
                    icon: PropKind.flower,
                    route: '/garden',
                    onTap: _tapPlace,
                  ),
                  _ExtraButton(
                    app: app,
                    k: 'trophies',
                    label: 'Trophées',
                    icon: PropKind.crown,
                    route: '/trophies',
                    onTap: _tapPlace,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Fond du repos : le pré du château illustré (au crépuscule en fin de
/// journée), sinon le paysage dessiné du thème.
class _RestBackground extends StatelessWidget {
  const _RestBackground({required this.app, required this.dusk, required this.child});
  final AppController app;
  final bool dusk;
  final Widget child;

  static const _art = 'games/bulles/bulles_fond';

  @override
  Widget build(BuildContext context) {
    final drawn = SceneryBackground.themed(kind: app.theme.scene, animate: !app.parent.reduceMotion, child: child);
    if (!AssetRegistry.instance.has(_art)) return drawn;
    final img = GraphicImage(_art, fit: BoxFit.cover, fallback: (_) => const SizedBox());
    return Stack(
      fit: StackFit.expand,
      children: [
        if (dusk)
          ColorFiltered(colorFilter: const ColorFilter.mode(Color(0xFFB7A6E6), BlendMode.modulate), child: img)
        else
          img,
        child,
      ],
    );
  }
}

// ------------------------------------------------------------------ barre du haut

class _TopBar extends StatelessWidget {
  const _TopBar({required this.app, required this.onCatalogue, this.catalogueOn = false});
  final AppController app;
  final VoidCallback? onCatalogue;
  final bool catalogueOn;

  @override
  Widget build(BuildContext context) {
    final t = app.theme;
    final story = app.rewards.story;
    final compact = MediaQuery.sizeOf(context).width < 520;
    final av = compact ? 54.0 : 64.0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 10, 4),
      child: Row(
        children: [
          const ParentsDoor(),
          if (onCatalogue != null) ...[
            const SizedBox(width: 4),
            FairyRoundButton(
              key: const ValueKey('catalogue_toggle'),
              size: compact ? 50 : 58,
              color: catalogueOn ? Fairy.or : t.primary,
              semanticLabel: catalogueOn ? 'Revenir à la carte' : 'Tous les jeux',
              onTap: onCatalogue,
              icon: Icon(catalogueOn ? Icons.map_rounded : Icons.apps_rounded, color: Colors.white, size: 32),
            ),
          ],
          const Spacer(),
          FairyCounter(
            icon: const Prop(kind: PropKind.key, size: 30),
            value: story.keys,
            theme: t,
            compact: compact,
            semanticLabel: '${story.keys} clés de cristal',
          ),
          SizedBox(width: compact ? 5 : 8),
          StarCounter(stars: app.rewards.stars, theme: t, compact: compact),
          SizedBox(width: compact ? 5 : 8),
          Semantics(
            button: true,
            label: 'Ma garde-robe',
            child: GestureDetector(
              key: const ValueKey('avatar_button'),
              onTap: () => context.go('/wardrobe'),
              child: Container(
                width: av,
                height: av,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: Fairy.goldGradient,
                  boxShadow: Fairy.softShadow(depth: 4),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [Colors.white, Color.lerp(Fairy.creme, t.secondary, 0.4)!]),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: OverflowBox(
                    maxHeight: 110,
                    maxWidth: 110 * 200 / 280,
                    alignment: Alignment.topCenter,
                    child: PrincessAvatar(look: app.profile.avatarLook, size: 110, animate: false),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Porte des parents : petit cadenas discret, appui long de 1,5 s.
class ParentsDoor extends StatefulWidget {
  const ParentsDoor({super.key});
  @override
  State<ParentsDoor> createState() => _ParentsDoorState();
}

class _ParentsDoorState extends State<ParentsDoor> with SingleTickerProviderStateMixin {
  late final AnimationController _hold = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) {
        _hold.reset();
        context.go('/parents');
      }
    });

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  void _cancel() {
    if (_hold.status != AnimationStatus.completed) _hold.reset();
  }

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF6B5B7A);
    return Semantics(
      button: true,
      label: 'Espace parents (appui long)',
      child: Listener(
        key: const ValueKey('parents_door'),
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) => _hold.forward(from: 0),
        onPointerUp: (_) => _cancel(),
        onPointerCancel: (_) => _cancel(),
        child: SizedBox(
          width: 56,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 40,
                height: 40,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedBuilder(
                      animation: _hold,
                      builder: (_, _) => CircularProgressIndicator(
                        value: _hold.value,
                        strokeWidth: 3,
                        color: ink.withValues(alpha: 0.7),
                        backgroundColor: Colors.transparent,
                      ),
                    ),
                    Icon(Icons.lock_rounded, size: 20, color: ink.withValues(alpha: 0.75)),
                  ],
                ),
              ),
              Text('appui long', style: TextStyle(fontSize: 9, color: ink.withValues(alpha: 0.8))),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ suggestion

/// Luna propose une activité : Luna, bulle avec l'icône du jeu, bouton
/// « jouer ». Toucher la bulle montre le lieu sur la carte.
class _SuggestionCard extends StatefulWidget {
  final AppController app;
  final ActivityDef? def;
  final bool compact;
  final void Function(String id) onPlay;
  final VoidCallback? onShow;
  const _SuggestionCard({
    required this.app,
    required this.def,
    required this.onPlay,
    this.onShow,
    this.compact = false,
  });
  @override
  State<_SuggestionCard> createState() => _SuggestionCardState();
}

class _SuggestionCardState extends State<_SuggestionCard> with SingleTickerProviderStateMixin {
  late final AnimationController _glow = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  @override
  void initState() {
    super.initState();
    if (!widget.app.parent.reduceMotion) _glow.repeat(reverse: true);
  }

  @override
  void dispose() {
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final t = app.theme;
    final d = widget.def;
    final luna = widget.compact ? 84.0 : 112.0;
    final place = d == null ? null : placeOfActivity(d.id);
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SpeakingLuna(app: app, size: luna, mood: d == null ? LunaMood.thinking : LunaMood.happy),
        Flexible(
          child: Padding(
            padding: EdgeInsets.only(bottom: luna * 0.35),
            child: Semantics(
              button: d != null,
              label: d == null ? app.profile.companionName : 'Suggestion de ${app.profile.companionName} : ${d.title}',
              child: GestureDetector(
                key: const ValueKey('suggestion_card'),
                onTap: d == null ? null : () => widget.onPlay(d.id),
                child: AnimatedBuilder(
                  animation: _glow,
                  builder: (_, child) => DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Fairy.or.withValues(alpha: 0.25 + 0.35 * _glow.value),
                          blurRadius: 10 + 14 * _glow.value,
                        ),
                      ],
                    ),
                    child: child,
                  ),
                  child: FairyBubble(
                    padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                    child: d == null
                        ? ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 260),
                            child: Text(
                              'Demande à un parent de choisir des activités.',
                              style: kidText(17, t.ink, bold: false),
                            ),
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ActivityIcon(
                                id: d.id,
                                size: widget.compact ? 52 : 64,
                                color: place?.color ?? t.secondary,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 220),
                                  child: Text(
                                    d.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: fairyTitle(widget.compact ? 17 : 20, t.ink),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (widget.onShow != null) ...[
                                FairyRoundButton(
                                  key: const ValueKey('suggestion_show'),
                                  size: 48,
                                  ring: false,
                                  color: Fairy.turquoise,
                                  semanticLabel: 'Montrer sur la carte',
                                  onTap: widget.onShow,
                                  icon: const Icon(Icons.place_rounded, color: Colors.white, size: 26),
                                ),
                                const SizedBox(width: 6),
                              ],
                              FairyRoundButton(
                                size: widget.compact ? 56 : 64,
                                color: t.primary,
                                semanticLabel: 'Jouer',
                                onTap: () => widget.onPlay(d.id),
                                icon: NavIcon(
                                  Icons.play_arrow_rounded,
                                  color: Colors.white,
                                  size: widget.compact ? 34 : 40,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------ lieu ouvert

class _PlacePanel extends StatelessWidget {
  const _PlacePanel({
    super.key,
    required this.app,
    required this.place,
    required this.activities,
    this.locked = const [],
    this.onLocked,
    required this.introduced,
    required this.onActivity,
    required this.onExtra,
    required this.onClose,
  });

  final AppController app;
  final MapPlace place;
  final List<ActivityDef> activities;
  final List<ActivityDef> locked;
  final void Function(ActivityDef)? onLocked;
  final Set<String> introduced;
  final void Function(ActivityDef) onActivity;
  final void Function(String key, String spoken, String route) onExtra;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final t = app.theme;
    final story = app.rewards.story;
    final world = place.storyWorld;
    final extras = <Widget>[
      if (place.kind == PlaceKind.castle)
        _ExtraButton(
          app: app,
          k: 'castle',
          label: 'Mon château',
          icon: PropKind.castleSmall,
          route: '/castle',
          onTap: onExtra,
        ),
      if (place.kind == PlaceKind.tower)
        _ExtraButton(
          app: app,
          k: 'tower',
          label: 'Monter dans la tour',
          icon: PropKind.lantern,
          route: '/scene/visite',
          onTap: onExtra,
        ),
      if (place.kind == PlaceKind.palace) ...[
        _ExtraButton(
          app: app,
          k: 'trophies',
          label: 'Trophées',
          icon: PropKind.crown,
          route: '/trophies',
          onTap: onExtra,
        ),
        _ExtraButton(app: app, k: 'garden', label: 'Jardin', icon: PropKind.flower, route: '/garden', onTap: onExtra),
        _ExtraButton(
          app: app,
          k: 'book',
          label: 'Livre de l’aventure',
          icon: PropKind.book,
          route: '/book',
          onTap: onExtra,
        ),
        _ExtraButton(
          app: app,
          k: 'wardrobe',
          label: 'Garde-robe',
          icon: PropKind.gift,
          route: '/wardrobe',
          onTap: onExtra,
        ),
      ],
    ];
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: app.parent.reduceMotion ? Duration.zero : Fairy.medium,
      curve: Curves.easeOutBack,
      builder: (_, v, child) => Transform.translate(
        offset: Offset(0, 40 * (1 - v)),
        child: Opacity(opacity: v.clamp(0, 1), child: child),
      ),
      child: FairyPanel(
        tint: place.color,
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: FairyRibbon(
                      text: place.name,
                      color: Color.lerp(place.color, t.primary, 0.35)!,
                      fontSize: 22,
                    ),
                  ),
                ),
                FairyRoundButton(
                  key: const ValueKey('place_close'),
                  size: 50,
                  ring: false,
                  color: const Color(0xFFB7A8CF),
                  semanticLabel: 'Fermer',
                  onTap: onClose,
                  icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
                ),
              ],
            ),
            if (world != null) ...[
              const SizedBox(height: 6),
              _WorldProgress(
                fragments: story.fragmentsOf(world.id),
                hasKey: story.hasKey(world.id),
                guardian: world.guardian,
                theme: t,
              ),
            ],
            if (place.kind == PlaceKind.tower) ...[
              const SizedBox(height: 6),
              _TowerProgress(keys: story.keys, total: storyWorlds.length, theme: t),
            ],
            const SizedBox(height: 10),
            Flexible(
              child: SingleChildScrollView(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 12,
                  children: [
                    ...extras,
                    for (final a in activities)
                      _ActivityButton(
                        def: a,
                        color: place.color,
                        theme: t,
                        introduced: introduced.contains(a.id),
                        onTap: () => onActivity(a),
                      ),
                    for (final a in locked)
                      _ActivityButton(
                        def: a,
                        color: place.color,
                        theme: t,
                        introduced: false,
                        locked: true,
                        onTap: () => onLocked?.call(a),
                      ),
                    if (activities.isEmpty && locked.isEmpty && extras.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text('Ce lieu ouvrira bientôt.', style: kidText(17, t.ink, bold: false)),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fragments du sort (3 pierres) et clé de cristal du monde.
class _WorldProgress extends StatelessWidget {
  const _WorldProgress({required this.fragments, required this.hasKey, required this.guardian, required this.theme});
  final int fragments;
  final bool hasKey;
  final String guardian;
  final KingdomTheme theme;

  @override
  Widget build(BuildContext context) => Semantics(
    label: hasKey ? 'Clé de cristal trouvée' : '$fragments fragments sur 3',
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: AnimatedContainer(
              duration: Fairy.medium,
              width: 26,
              height: 26,
              transform: Matrix4.rotationZ(0.785),
              transformAlignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                gradient: i < fragments
                    ? const LinearGradient(colors: [Color(0xFFE9DEFF), Fairy.lavande, Color(0xFF8E7CF0)])
                    : null,
                color: i < fragments ? null : const Color(0xFFE6E0EE),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: Fairy.softShadow(depth: 2, a: 0.14),
              ),
            ),
          ),
        const SizedBox(width: 10),
        Opacity(
          opacity: hasKey ? 1 : 0.3,
          child: const Prop(kind: PropKind.key, size: 38),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            guardian,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: kidText(15, theme.ink.withValues(alpha: 0.75), bold: false),
          ),
        ),
      ],
    ),
  );
}

class _TowerProgress extends StatelessWidget {
  const _TowerProgress({required this.keys, required this.total, required this.theme});
  final int keys, total;
  final KingdomTheme theme;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$keys clés sur $total',
    child: Wrap(
      alignment: WrapAlignment.center,
      spacing: 4,
      runSpacing: 4,
      children: [
        for (var i = 0; i < total; i++)
          Opacity(
            opacity: i < keys ? 1 : 0.25,
            child: const Prop(kind: PropKind.key, size: 34),
          ),
      ],
    ),
  );
}

class _PlaceGroup extends StatelessWidget {
  const _PlaceGroup({
    required this.app,
    required this.place,
    required this.activities,
    this.locked = const [],
    this.onLocked,
    required this.introduced,
    required this.onActivity,
  });
  final AppController app;
  final MapPlace place;
  final List<ActivityDef> activities;
  final List<ActivityDef> locked;
  final void Function(ActivityDef)? onLocked;
  final Set<String> introduced;
  final void Function(ActivityDef) onActivity;

  @override
  Widget build(BuildContext context) {
    final t = app.theme;
    return FairyPanel(
      tint: place.color,
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: FairyRibbon(text: place.name, color: Color.lerp(place.color, t.primary, 0.35)!, fontSize: 20),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 10,
            children: [
              for (final a in activities)
                _ActivityButton(
                  def: a,
                  color: place.color,
                  theme: t,
                  introduced: introduced.contains(a.id),
                  onTap: () => onActivity(a),
                ),
              for (final a in locked)
                _ActivityButton(
                  def: a,
                  color: place.color,
                  theme: t,
                  introduced: false,
                  locked: true,
                  onTap: () => onLocked?.call(a),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActivityButton extends StatefulWidget {
  final ActivityDef def;
  final Color color;
  final KingdomTheme theme;
  final bool introduced;
  final bool locked;
  final VoidCallback onTap;
  const _ActivityButton({
    required this.def,
    required this.color,
    required this.theme,
    required this.introduced,
    this.locked = false,
    required this.onTap,
  });

  @override
  State<_ActivityButton> createState() => _ActivityButtonState();
}

class _ActivityButtonState extends State<_ActivityButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final on = widget.introduced;
    return Semantics(
      button: true,
      label: widget.locked ? '${widget.def.title} (bientôt)' : widget.def.title,
      child: GestureDetector(
        key: ValueKey(widget.locked ? 'locked_${widget.def.id}' : 'act_${widget.def.id}'),
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        onTap: widget.onTap,
        child: SizedBox(
          width: 112,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: _down ? 0.93 : (on ? 1.06 : 1),
                duration: Fairy.fast,
                child: Container(
                  width: 96,
                  height: 96,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: on ? Fairy.goldGradient : const LinearGradient(colors: [Colors.white, Fairy.creme]),
                    boxShadow: [
                      ...Fairy.softShadow(depth: 5, a: 0.2),
                      if (on) BoxShadow(color: Fairy.or.withValues(alpha: 0.65), blurRadius: 18),
                    ],
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      if (widget.locked)
                        Opacity(
                          opacity: 0.55,
                          child: ColorFiltered(
                            colorFilter: const ColorFilter.matrix(_greyMatrix),
                            child: ActivityIcon(id: widget.def.id, size: 86, color: widget.color),
                          ),
                        )
                      else
                        ActivityIcon(id: widget.def.id, size: 86, color: widget.color),
                      if (widget.locked)
                        Positioned(
                          right: -4,
                          bottom: -4,
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: Fairy.lavande,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                            ),
                            child: const Icon(Icons.lock_rounded, color: Colors.white, size: 22),
                          ),
                        ),
                      if (on)
                        Positioned(
                          right: -4,
                          bottom: -4,
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: widget.theme.primary,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                            ),
                            child: const NavIcon(Icons.play_arrow_rounded, color: Colors.white, size: 26),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                widget.def.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: kidText(13.5, widget.theme.ink.withValues(alpha: widget.locked ? 0.55 : 1), bold: false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Désaturation (luminance Rec. 709) pour les jeux encore fermés.
const List<double> _greyMatrix = [
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0, //
  0, 0, 0, 1, 0,
];

class _ExtraButton extends StatelessWidget {
  const _ExtraButton({
    required this.app,
    required this.k,
    required this.label,
    required this.icon,
    required this.route,
    required this.onTap,
  });
  final AppController app;
  final String k, label, route;
  final PropKind icon;
  final void Function(String key, String spoken, String route) onTap;

  @override
  Widget build(BuildContext context) {
    final t = app.theme;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        key: ValueKey('extra_$k'),
        onTap: () => onTap('extra_$k', label, route),
        child: SizedBox(
          width: 112,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 96,
                height: 96,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: Fairy.goldGradient,
                  boxShadow: Fairy.softShadow(depth: 5, a: 0.2),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: const Alignment(-0.3, -0.4),
                      colors: [Colors.white, Color.lerp(Colors.white, t.primary, 0.4)!],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Prop(kind: icon, size: 60),
                ),
              ),
              const SizedBox(height: 5),
              Text(label, textAlign: TextAlign.center, style: fairyTitle(16, t.ink)),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoActivities extends StatelessWidget {
  final KingdomTheme theme;
  const _NoActivities({required this.theme});
  @override
  Widget build(BuildContext context) => FairyPanel(
    child: Text(
      'Aucune activité n’est ouverte pour l’instant. Un parent peut les choisir dans l’espace parents.',
      style: kidText(16, theme.ink, bold: false),
    ),
  );
}

// ------------------------------------------------------------------ pause

class _PauseBanner extends StatelessWidget {
  final AppController app;
  final String text;
  final VoidCallback onListen;
  const _PauseBanner({required this.app, required this.text, required this.onListen});

  @override
  Widget build(BuildContext context) {
    final t = app.theme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        key: const ValueKey('pause_banner'),
        onTap: onListen,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: t.secondary, width: 3),
          ),
          child: Row(
            children: [
              LunaWidget(look: app.profile.lunaLook, size: 64, mood: LunaMood.encouraging, reduceMotion: true),
              const SizedBox(width: 8),
              Expanded(child: Text(text, style: kidText(17, t.ink, bold: false))),
              const SpeakerIcon(size: 28, color: Color(0xFF6B5B7A)),
            ],
          ),
        ),
      ),
    );
  }
}
