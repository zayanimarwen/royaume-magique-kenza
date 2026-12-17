/// Carte du royaume : écran principal de l'enfant. Suggestion de Luna,
/// activités groupées par lieu, château / jardin / trophées, porte parents.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_controller.dart';
import '../../app/providers.dart';
import '../../app/themes.dart';
import '../../core/pedagogy/curriculum.dart';
import '../../games/activities.dart';
import '../../ui/art/luna.dart';
import '../../ui/art/princess.dart';
import '../../ui/art/props.dart';
import '../../ui/art/scenery.dart';
import '../../ui/widgets/common.dart';
import '../../ui/widgets/quit_dialog.dart';
import 'widgets/child_kit.dart';

/// Un lieu du royaume par domaine.
class KingdomPlace {
  final Domain domain;
  final String name;
  final PropKind icon;
  final Color color;
  const KingdomPlace(this.domain, this.name, this.icon, this.color);
}

const kingdomPlaces = <KingdomPlace>[
  KingdomPlace(Domain.lecture, 'Jardin des lettres', PropKind.flower, Color(0xFFFF8FC1)),
  KingdomPlace(Domain.phonologie, 'Forêt des sons', PropKind.tree, Color(0xFF5DBB7E)),
  KingdomPlace(Domain.ecriture, 'Atelier d’écriture', PropKind.feather, Color(0xFFB07CE8)),
  KingdomPlace(Domain.comprehension, 'Bibliothèque enchantée', PropKind.book, Color(0xFFFFB74D)),
  KingdomPlace(Domain.maths, 'Île des nombres', PropKind.shell, Color(0xFF4FC3D9)),
];

PropKind propOf(String name) => PropKind.values.asNameMap()[name] ?? PropKind.star;

/// Accueil de Luna : une seule fois par lancement de l'application.
bool _welcomedThisLaunch = false;

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  /// Pour les tests : rejouer l'accueil comme au lancement.
  @visibleForTesting
  static void resetLaunchState() => _welcomedThisLaunch = false;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  /// Boutons déjà présentés par Luna (1er toucher = nom, 2e = lancement).
  final Set<String> _introduced = {};
  String? _pauseText;
  String? _restText;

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

  /// Château, jardin, trophées : sans risque, on y va directement
  /// (Luna nomme le lieu pour la petite lectrice).
  void _tapPlace(String key, String spoken, String route) {
    lunaSay(app, spoken);
    context.go(route);
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    final t = app.theme;
    final blocked = _blocked(app);
    // Retour Android depuis l'accueil : confirmation avant de quitter.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await confirmQuit(context, color: t.primary)) await quitApp();
      },
      child: Scaffold(
        body: SceneryBackground.themed(
          kind: t.scene,
          animate: !app.parent.reduceMotion,
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, c) {
                final wide = c.maxWidth >= 840 && c.maxWidth > c.maxHeight;
                return Column(
                  children: [
                    _TopBar(app: app),
                    Expanded(child: blocked ? _restView(app, wide) : _mapView(app, wide)),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- carte

  Widget _mapView(AppController app, bool wide) {
    final t = app.theme;
    final avail = app.availableActivities;
    final suggestion = app.suggestActivity();
    final showPause = app.sessionTimeUp;
    if (showPause) _pauseText ??= app.lunaLine('pause_suggest');
    final places = <Widget>[
      for (final p in kingdomPlaces)
        if (avail.any((a) => a.domain == p.domain))
          _PlaceCard(
            place: p,
            theme: t,
            activities: [
              for (final a in avail)
                if (a.domain == p.domain) a,
            ],
            introduced: _introduced,
            onTap: _tapActivity,
          ),
    ];
    final suggestionCard = _SuggestionCard(app: app, def: suggestion, onPlay: _play);
    final pause = showPause && _pauseText != null
        ? _PauseBanner(app: app, text: _pauseText!, onListen: () => lunaSay(app, _pauseText))
        : null;
    final extras = _ExtrasRow(app: app, introduced: _introduced, onTap: _tapPlace);
    if (wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 400,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 4, 8, 24),
              child: Column(children: [?pause, suggestionCard, const SizedBox(height: 16), extras]),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(8, 4, 16, 24),
              child: LayoutBuilder(
                builder: (context, c) {
                  final cols = c.maxWidth >= 760 ? 2 : 1;
                  final w = (c.maxWidth - (cols - 1) * 14) / cols;
                  return Wrap(
                    spacing: 14,
                    runSpacing: 14,
                    children: [
                      for (final p in places) SizedBox(width: w, child: p),
                      if (places.isEmpty) _NoActivities(theme: t),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
      child: Column(
        children: [
          ?pause,
          suggestionCard,
          const SizedBox(height: 14),
          extras,
          const SizedBox(height: 14),
          for (final p in places) Padding(padding: const EdgeInsets.only(bottom: 14), child: p),
          if (places.isEmpty) _NoActivities(theme: t),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- repos

  Widget _restView(AppController app, bool wide) {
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
              LunaWidget(look: app.profile.lunaLook, size: wide ? 220 : 170, mood: LunaMood.sleeping),
              const SizedBox(height: 12),
              Text(
                daily ? 'À demain !' : 'C’est l’heure de la pause',
                textAlign: TextAlign.center,
                style: kidText(34, t.ink),
              ),
              const SizedBox(height: 10),
              if (line != null) SpeechBubble(text: line, theme: t),
              const SizedBox(height: 18),
              _ExtrasRow(app: app, introduced: _introduced, onTap: _tapPlace),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ barre du haut

class _TopBar extends StatelessWidget {
  final AppController app;
  const _TopBar({required this.app});

  @override
  Widget build(BuildContext context) {
    final t = app.theme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 10, 4),
      child: Row(
        children: [
          const ParentsDoor(),
          const Spacer(),
          StarCounter(stars: app.rewards.stars, theme: t),
          const SizedBox(width: 10),
          Semantics(
            button: true,
            label: 'Ma garde-robe',
            child: GestureDetector(
              key: const ValueKey('avatar_button'),
              onTap: () => context.go('/wardrobe'),
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: t.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: t.accent, width: 4),
                  boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(0, 3))],
                ),
                clipBehavior: Clip.antiAlias,
                child: ClipOval(
                  child: OverflowBox(
                    maxHeight: 120,
                    maxWidth: 120 * 200 / 280,
                    alignment: Alignment.topCenter,
                    child: PrincessAvatar(look: app.profile.avatarLook, size: 120, animate: false),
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

class _SuggestionCard extends StatefulWidget {
  final AppController app;
  final ActivityDef? def;
  final void Function(String id) onPlay;
  const _SuggestionCard({required this.app, required this.def, required this.onPlay});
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
    return Semantics(
      button: d != null,
      label: d == null ? app.profile.companionName : 'Suggestion de ${app.profile.companionName} : ${d.title}',
      child: GestureDetector(
        key: const ValueKey('suggestion_card'),
        onTap: d == null ? null : () => widget.onPlay(d.id),
        child: AnimatedBuilder(
          animation: _glow,
          builder: (_, child) => Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [t.surface, Color.lerp(t.surface, t.secondary, 0.35)!]),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: t.accent, width: 5),
              boxShadow: [
                BoxShadow(
                  color: t.accent.withValues(alpha: 0.35 + 0.4 * _glow.value),
                  blurRadius: 14 + 16 * _glow.value,
                ),
              ],
            ),
            child: child,
          ),
          child: Row(
            children: [
              SpeakingLuna(app: app, size: 112, mood: d == null ? LunaMood.thinking : LunaMood.happy),
              const SizedBox(width: 6),
              Expanded(
                child: d == null
                    ? Text('Demande à un parent de choisir des activités.', style: kidText(18, t.ink, bold: false))
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${app.profile.companionName} te propose :',
                            textAlign: TextAlign.center,
                            style: kidText(15, t.ink, bold: false),
                          ),
                          const SizedBox(height: 4),
                          Prop(kind: propOf(d.icon), size: 64),
                          const SizedBox(height: 4),
                          Text(
                            d.title,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: kidText(19, t.ink),
                          ),
                        ],
                      ),
              ),
              if (d != null)
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: t.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 44),
                ),
            ],
          ),
        ),
      ),
    );
  }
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

// ------------------------------------------------------------------ lieux

class _PlaceCard extends StatelessWidget {
  final KingdomPlace place;
  final KingdomTheme theme;
  final List<ActivityDef> activities;
  final Set<String> introduced;
  final void Function(ActivityDef) onTap;
  const _PlaceCard({
    required this.place,
    required this.theme,
    required this.activities,
    required this.introduced,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.82),
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: place.color, width: 4),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Prop(kind: place.icon, size: 36),
            const SizedBox(width: 8),
            Expanded(child: Text(place.name, style: kidText(20, theme.ink))),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 10,
          children: [
            for (final a in activities)
              _ActivityButton(
                def: a,
                color: place.color,
                theme: theme,
                introduced: introduced.contains(a.id),
                onTap: () => onTap(a),
              ),
          ],
        ),
      ],
    ),
  );
}

class _ActivityButton extends StatelessWidget {
  final ActivityDef def;
  final Color color;
  final KingdomTheme theme;
  final bool introduced;
  final VoidCallback onTap;
  const _ActivityButton({
    required this.def,
    required this.color,
    required this.theme,
    required this.introduced,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: def.title,
    child: GestureDetector(
      key: ValueKey('act_${def.id}'),
      onTap: onTap,
      child: SizedBox(
        width: 100,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: Color.lerp(Colors.white, color, 0.35),
                shape: BoxShape.circle,
                border: Border.all(color: introduced ? theme.accent : Colors.white, width: introduced ? 6 : 4),
                boxShadow: [
                  BoxShadow(
                    color: introduced ? theme.accent.withValues(alpha: 0.7) : const Color(0x33000000),
                    blurRadius: introduced ? 16 : 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Prop(kind: propOf(def.icon), size: 54),
                  if (introduced)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        decoration: BoxDecoration(color: theme.primary, shape: BoxShape.circle),
                        child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 26),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              def.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: kidText(13, theme.ink, bold: false),
            ),
          ],
        ),
      ),
    ),
  );
}

class _NoActivities extends StatelessWidget {
  final KingdomTheme theme;
  const _NoActivities({required this.theme});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.85), borderRadius: BorderRadius.circular(20)),
    child: Text(
      'Aucune activité n’est ouverte pour l’instant. Un parent peut les choisir dans l’espace parents.',
      style: kidText(16, theme.ink, bold: false),
    ),
  );
}

// ------------------------------------------------------------------ château, jardin, trophées

class _ExtrasRow extends StatelessWidget {
  final AppController app;
  final Set<String> introduced;
  final void Function(String key, String spoken, String route) onTap;
  const _ExtrasRow({required this.app, required this.introduced, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = app.theme;
    Widget btn(String key, String label, PropKind icon, String route, Color color) {
      final k = 'extra_$key';
      final on = introduced.contains(k);
      return Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          key: ValueKey(k),
          onTap: () => onTap(k, label, route),
          child: SizedBox(
            width: 100,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(color: on ? t.accent : Colors.white, width: on ? 6 : 4),
                    boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 4))],
                  ),
                  child: Center(child: Prop(kind: icon, size: 58)),
                ),
                const SizedBox(height: 4),
                Text(label, textAlign: TextAlign.center, style: kidText(16, t.ink)),
              ],
            ),
          ),
        ),
      );
    }

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 10,
      children: [
        btn('castle', 'Château', PropKind.castleSmall, '/castle', Color.lerp(Colors.white, t.primary, 0.45)!),
        btn('garden', 'Jardin', PropKind.flower, '/garden', Color.lerp(Colors.white, const Color(0xFF5DBB7E), 0.5)!),
        btn('trophies', 'Trophées', PropKind.crown, '/trophies', Color.lerp(Colors.white, t.accent, 0.5)!),
      ],
    );
  }
}
