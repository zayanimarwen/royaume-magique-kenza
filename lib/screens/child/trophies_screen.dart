/// Salle des trophées : trophées gagnés (avec la date), les autres en douces
/// silhouettes (description lue sur demande, sans pression), diplômes
/// imprimables et vrais compteurs.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_controller.dart';
import '../../app/providers.dart';
import '../../core/rewards/rewards.dart';
import '../../ui/art/props.dart';
import '../../ui/art/scenery.dart';
import '../../ui/graphics/graphic_image.dart';
import '../../ui/widgets/common.dart';
import 'widgets/child_kit.dart';
import 'widgets/diploma_pdf.dart';

const trophyIcons = <String, PropKind>{
  'first_game': PropKind.star,
  'ten_games': PropKind.mapPin,
  'fifty_games': PropKind.crown,
  'persevere': PropKind.heart,
  'first_story': PropKind.book,
  'five_stories': PropKind.book,
  'tracer': PropKind.wand,
  'reader': PropKind.magnifier,
  'counter': PropKind.coin5,
  'sounds5': PropKind.bell,
  'sounds15': PropKind.bell,
  'castle_half': PropKind.castleSmall,
  'castle_full': PropKind.castleSmall,
  'decorator': PropKind.lantern,
  'gardener': PropKind.flower,
  'quest': PropKind.key,
  'writer': PropKind.feather,
};

class TrophiesScreen extends ConsumerStatefulWidget {
  const TrophiesScreen({super.key});
  @override
  ConsumerState<TrophiesScreen> createState() => _TrophiesScreenState();
}

class _TrophiesScreenState extends ConsumerState<TrophiesScreen> {
  String? _printing;

  @override
  void initState() {
    super.initState();
    final app = ref.read(appProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final n = app.rewards.trophiesWon.length;
      lunaSay(
        app,
        n == 0
            ? 'Voici la salle des trophées. Ils arriveront en jouant, ${app.profile.childName}.'
            : 'Voici tes trophées, ${app.profile.childName} !',
      );
    });
  }

  Future<void> _print(AppController app, Diploma d) async {
    setState(() => _printing = d.id);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await printDiploma(diploma: d, childName: app.profile.childName, companionName: app.profile.companionName);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Impossible de partager le diplôme : $e')));
    } finally {
      if (mounted) setState(() => _printing = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    final t = app.theme;
    final r = app.rewards;
    return Scaffold(
      body: SceneryBackground.themed(
        kind: t.scene,
        animate: !app.parent.reduceMotion,
        illustration: 'games/mot_disparu/mot_disparu_fond',
        child: SafeArea(
          child: Column(
            children: [
              ChildTopBar(app: app, title: 'Mes trophées'),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Counters(app: app),
                      const SizedBox(height: 14),
                      _Panel(
                        app: app,
                        title: 'Trophées (${r.trophiesWon.length} / ${trophies.length})',
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          alignment: WrapAlignment.center,
                          children: [
                            for (final tr in trophies) _TrophyTile(app: app, trophy: tr, won: r.trophiesWon[tr.id]),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      _Panel(
                        app: app,
                        title: 'Diplômes',
                        child: r.diplomas.isEmpty
                            ? Text(
                                'Un diplôme arrive quand ${app.profile.childName} sait vraiment lire un son '
                                '(vérifié sur des mots), ou quand le château est entièrement réparé.',
                                style: kidText(15, t.ink, bold: false),
                              )
                            : Column(
                                children: [
                                  for (final d in r.diplomas)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 10),
                                      child: Row(
                                        children: [
                                          const Prop(kind: PropKind.feather, size: 44),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(d.title, style: kidText(17, t.ink)),
                                                Text(d.description, style: kidText(13, t.ink, bold: false)),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          PillButton(
                                            key: ValueKey('print_${d.id}'),
                                            label: _printing == d.id ? '…' : 'Imprimer',
                                            color: t.primary,
                                            leading: const Icon(Icons.print_rounded, color: Colors.white),
                                            onTap: _printing == null ? () => _print(app, d) : null,
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  final AppController app;
  final String title;
  final Widget child;
  const _Panel({required this.app, required this.title, required this.child});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(26),
      border: Border.all(color: app.theme.secondary, width: 3),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: kidText(22, app.theme.ink)),
        const SizedBox(height: 10),
        child,
      ],
    ),
  );
}

class _Counters extends StatelessWidget {
  final AppController app;
  const _Counters({required this.app});
  @override
  Widget build(BuildContext context) {
    final r = app.rewards;
    final t = app.theme;
    Widget c(String label, int n, PropKind icon) => GestureDetector(
      onTap: () => lunaSay(app, '$label : $n'),
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: t.accent, width: 3),
        ),
        child: Column(
          children: [
            Prop(kind: icon, size: 40),
            Text('$n', style: kidText(28, t.ink)),
            Text(label, textAlign: TextAlign.center, style: kidText(13, t.ink, bold: false)),
          ],
        ),
      ),
    );
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      children: [
        c('Activités terminées', r.count('activities'), PropKind.star),
        c('Histoires', r.count('stories'), PropKind.book),
        c('Lettres tracées', r.count('traced'), PropKind.wand),
        c('Mots lus', r.count('read'), PropKind.magnifier),
        c('Étoiles gagnées', r.totalStarsEarned, PropKind.star),
      ],
    );
  }
}

/// Médaille d'un trophée : illustration du lot 10 si elle est au registre,
/// sinon l'objet vectoriel. Non gagné : en gris, estompé (silhouette douce).
class TrophyMedal extends StatelessWidget {
  final String id;
  final double size;
  final bool won;
  const TrophyMedal({super.key, required this.id, required this.size, this.won = true});

  static const List<double> _grey = [
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0,
  ];

  @override
  Widget build(BuildContext context) {
    final kind = trophyIcons[id] ?? PropKind.star;
    Widget img = GraphicImage(
      'trophees/trophee_$id',
      size: size,
      fallback: (_) => Opacity(
        opacity: won ? 1 : 0.35,
        child: Prop(kind: kind, size: size * 0.8, color: won ? null : const Color(0xFFB9B3C4)),
      ),
    );
    if (!won) {
      img = Opacity(
        opacity: 0.45,
        child: ColorFiltered(colorFilter: const ColorFilter.matrix(_grey), child: img),
      );
    }
    return SizedBox.square(
      dimension: size,
      child: Center(child: img),
    );
  }
}

class _TrophyTile extends StatelessWidget {
  final AppController app;
  final Trophy trophy;
  final DateTime? won;
  const _TrophyTile({required this.app, required this.trophy, required this.won});

  @override
  Widget build(BuildContext context) {
    final t = app.theme;
    final isWon = won != null;
    return Semantics(
      button: true,
      label: '${trophy.label}. ${trophy.description}',
      child: GestureDetector(
        key: ValueKey('trophy_${trophy.id}'),
        onTap: () => lunaSay(app, isWon ? '${trophy.label} ! ${trophy.description}' : trophy.description),
        child: Container(
          width: 140,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isWon ? Color.lerp(Colors.white, t.accent, 0.25) : Colors.white.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: isWon ? t.accent : const Color(0x22000000), width: isWon ? 4 : 2),
          ),
          child: Column(
            children: [
              TrophyMedal(id: trophy.id, size: 84, won: isWon),
              const SizedBox(height: 4),
              Text(
                trophy.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: kidText(14, t.ink.withValues(alpha: isWon ? 1 : 0.6), bold: isWon),
              ),
              if (isWon) Text(frenchDate(won!), style: kidText(12, t.ink, bold: false)),
            ],
          ),
        ),
      ),
    );
  }
}
