/// Espace parents : tableau de bord, compétences, historique, validation des
/// contenus, signalements, réglages, exports et données.
///
/// Interface adulte sobre (Material 3). Toutes les valeurs affichées viennent
/// des données réellement enregistrées sur l'appareil.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import 'parents_common.dart';
import 'sections/audio_section.dart';
import 'sections/dashboard_section.dart';
import 'sections/data_section.dart';
import 'sections/display_section.dart';
import 'sections/exports_section.dart';
import 'sections/history_section.dart';
import 'sections/pedagogy_section.dart';
import 'sections/playtime_section.dart';
import 'sections/reports_section.dart';
import 'sections/skills_section.dart';
import 'sections/validation_section.dart';

enum ParentSection {
  dashboard('Tableau de bord', Icons.dashboard_outlined),
  skills('Compétences', Icons.school_outlined),
  history('Historique', Icons.history),
  validation('Validation des contenus', Icons.fact_check_outlined),
  reports('Signalements', Icons.flag_outlined),
  pedagogy('Réglages pédagogiques', Icons.tune),
  playtime('Temps de jeu', Icons.timer_outlined),
  audio('Audio et voix', Icons.record_voice_over_outlined),
  display('Accessibilité et affichage', Icons.accessibility_new),
  exports('Exports et fiches', Icons.print_outlined),
  data('Sauvegarde et données', Icons.storage_outlined);

  final String label;
  final IconData icon;
  const ParentSection(this.label, this.icon);
}

class ParentsHome extends ConsumerStatefulWidget {
  final ParentSection initial;
  const ParentsHome({super.key, this.initial = ParentSection.dashboard});
  @override
  ConsumerState<ParentsHome> createState() => _ParentsHomeState();
}

class _ParentsHomeState extends ConsumerState<ParentsHome> with WidgetsBindingObserver {
  late ParentSection _section = widget.initial;
  String? _validationQuery;
  int _validationKey = 0;
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (!ParentAccess.granted) {
      // Accès direct sans passer par la porte : retour à la porte.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go('/parents');
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Quitter l'espace parents, par n'importe quel chemin, le referme.
    ParentAccess.revoke();
    super.dispose();
  }

  /// L'application passe en arrière-plan : l'espace parents se referme et
  /// l'enfant retrouve le jeu au retour.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden || state == AppLifecycleState.paused) {
      ParentAccess.revoke();
      if (mounted) context.go('/');
    }
  }

  void _select(ParentSection s, {bool closeDrawer = false}) {
    setState(() => _section = s);
    if (closeDrawer) _scaffoldKey.currentState?.closeDrawer();
  }

  void _openInValidation(String itemId) {
    setState(() {
      _validationQuery = itemId;
      _validationKey++;
      _section = ParentSection.validation;
    });
  }

  void _backToGame() {
    ParentAccess.revoke();
    context.go('/');
  }

  Widget _body() => KeyedSubtree(key: const ValueKey('section_body'), child: _sectionWidget());

  Widget _sectionWidget() => switch (_section) {
    ParentSection.dashboard => const DashboardSection(),
    ParentSection.skills => const SkillsSection(),
    ParentSection.history => const HistorySection(),
    ParentSection.validation => ValidationSection(
      key: ValueKey('validation_$_validationKey'),
      initialQuery: _validationQuery,
    ),
    ParentSection.reports => ReportsSection(onOpenItem: _openInValidation),
    ParentSection.pedagogy => const PedagogySection(),
    ParentSection.playtime => const PlaytimeSection(),
    ParentSection.audio => const AudioSection(),
    ParentSection.display => const DisplaySection(),
    ParentSection.exports => const ExportsSection(),
    ParentSection.data => const DataSection(),
  };

  Widget _menu({required bool inDrawer}) {
    final app = ref.watch(appProvider);
    return NavigationDrawer(
      key: const ValueKey('parents_menu'),
      selectedIndex: _section.index,
      onDestinationSelected: (i) => _select(ParentSection.values[i], closeDrawer: inDrawer),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 16, 16, 10),
          child: Text('Espace parents — ${app.profile.childName}', style: Theme.of(context).textTheme.titleSmall),
        ),
        for (final s in ParentSection.values)
          NavigationDrawerDestination(
            icon: Icon(s.icon),
            label: Flexible(
              child: Text(
                s == ParentSection.reports && app.reports.isNotEmpty ? '${s.label} (${app.reports.length})' : s.label,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        const Divider(indent: 28, endIndent: 28),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: OutlinedButton.icon(
            onPressed: _backToGame,
            icon: const Icon(Icons.videogame_asset_outlined),
            label: const Text('Retour au jeu'),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 840;
    final appBar = AppBar(
      title: Text(_section.label),
      automaticallyImplyLeading: !wide,
      actions: [
        TextButton.icon(
          key: const ValueKey('back_to_game'),
          onPressed: _backToGame,
          icon: const Icon(Icons.videogame_asset_outlined),
          label: const Text('Retour au jeu'),
        ),
        const SizedBox(width: 8),
      ],
    );
    final theme = ThemeData(
      useMaterial3: true,
      colorSchemeSeed: const Color(0xFF5B3C88),
      fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
    );
    // Retour Android : ferme d'abord le menu (géré par Flutter), puis
    // ressort de l'espace parents vers le jeu (jamais vers la porte).
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _backToGame();
      },
      child: Theme(
        data: theme,
        child: Builder(
          builder: (context) {
            if (wide) {
              return Scaffold(
                key: _scaffoldKey,
                appBar: appBar,
                body: Row(
                  children: [
                    SizedBox(width: 300, child: _menu(inDrawer: false)),
                    const VerticalDivider(width: 1),
                    Expanded(child: _body()),
                  ],
                ),
              );
            }
            return Scaffold(key: _scaffoldKey, appBar: appBar, drawer: _menu(inDrawer: true), body: _body());
          },
        ),
      ),
    );
  }
}
