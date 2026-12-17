/// Rituel de fin de journée (plafond quotidien atteint) : Kenza choisit où
/// Luna dormira ce soir. La fin de séance devient un moment doux au lieu
/// d'une coupure. Le choix est gardé pour la journée ; il ne rapporte rien
/// (pas de récompense, pas de série à tenir).
library;

import 'package:material_ui/material_ui.dart';

import '../../../app/app_controller.dart';
import '../../../ui/art/props.dart';
import '../../../ui/design/fairy.dart';
import '../../../ui/graphics/graphic_image.dart';
import '../../../ui/graphics/zakaria/zakaria_tower.dart';
import '../map/map_data.dart';
import 'child_kit.dart';

/// Lits possibles : lieu de la carte (illustration) et réplique de Luna.
const bedtimeSpots = [
  ('chateau_kenza', 'Au château', 'bedtime_castle'),
  ('foret_sons', 'Dans la forêt', 'bedtime_forest'),
  ('tour_zakaria', 'Dans la tour', 'bedtime_tower'),
];

int _today() {
  final now = DateTime.now();
  return now.year * 10000 + now.month * 100 + now.day;
}

/// Lit choisi aujourd'hui (index dans [bedtimeSpots]), sinon `null`.
int? bedtimeChoice(AppController app) =>
    app.rewards.count('luna_bed_day') == _today() ? app.rewards.count('luna_bed') : null;

class BedtimeRitual extends StatefulWidget {
  const BedtimeRitual({super.key, required this.app});
  final AppController app;

  @override
  State<BedtimeRitual> createState() => _BedtimeRitualState();
}

class _BedtimeRitualState extends State<BedtimeRitual> {
  AppController get app => widget.app;

  void _choose(int i) {
    app.rewards.counters['luna_bed_day'] = _today();
    app.rewards.counters['luna_bed'] = i;
    app.scheduleSave();
    setState(() {});
    lunaSayContext(app, bedtimeSpots[i].$3);
  }

  @override
  Widget build(BuildContext context) {
    final t = app.theme;
    final chosen = bedtimeChoice(app);
    final compact = MediaQuery.sizeOf(context).width < 520;
    final side = compact ? 88.0 : 112.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          key: const ValueKey('bedtime_question'),
          onTap: () => lunaSayContext(app, 'bedtime_question'),
          child: SpeechBubble(
            text: chosen == null ? 'Où est-ce que je dors ce soir ? Choisis pour moi !' : 'Bonne nuit !',
            theme: t,
            fontSize: compact ? 18 : 20,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: compact ? 10 : 18,
          runSpacing: 10,
          children: [for (var i = 0; i < bedtimeSpots.length; i++) _spot(i, side, chosen)],
        ),
      ],
    );
  }

  Widget _spot(int i, double side, int? chosen) {
    final t = app.theme;
    final (placeId, label, _) = bedtimeSpots[i];
    final place = mapPlaces.where((p) => p.id == placeId).firstOrNull;
    final on = chosen == i;
    final dim = chosen != null && !on;
    return Semantics(
      button: true,
      selected: on,
      label: label,
      child: GestureDetector(
        key: ValueKey('bed_$placeId'),
        onTap: () => _choose(i),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 250),
          opacity: dim ? 0.55 : 1,
          child: SizedBox(
            width: side + 16,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: side,
                  height: side,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: on ? Fairy.goldGradient : null,
                    color: on ? null : Colors.white.withValues(alpha: 0.85),
                    boxShadow: [
                      ...Fairy.softShadow(depth: 4),
                      if (on) BoxShadow(color: Fairy.or.withValues(alpha: 0.6), blurRadius: 18),
                    ],
                  ),
                  child: Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(colors: [Color(0xFFF4ECFF), Color(0xFFD8CCF6)]),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (placeId == 'tour_zakaria' && towerLayersAvailable())
                          SizedBox(
                            width: side * 0.8,
                            height: side * 0.8,
                            child: ZakariaTowerArt(stage: app.rewards.story.stage, reduceMotion: true),
                          )
                        else if (place != null)
                          GraphicImage(
                            place.assetId,
                            size: side * 0.78,
                            fallback: (_) => Prop(kind: place.icon, size: side * 0.6),
                          ),
                        if (on)
                          Positioned(
                            right: side * 0.04,
                            top: side * 0.02,
                            child: Prop(kind: PropKind.moon, size: side * 0.3),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(label, textAlign: TextAlign.center, style: kidText(side < 100 ? 15 : 17, t.ink)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
