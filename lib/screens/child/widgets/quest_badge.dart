/// Quête du jour sur la carte : trois étoiles qui s'allument une à une, un
/// jeu terminé = une étoile. Luna la présente ; après son réveil, c'est
/// Zakaria qui lance son « défi du grand frère » (STORYBOARD § S17).
///
/// Sans pression : rien ne se perd si la quête n'est pas finie, pas de série
/// de jours à tenir, pas de rappel.
library;

import 'package:material_ui/material_ui.dart';

import '../../../app/app_controller.dart';
import '../../../core/story/story.dart';
import '../../../ui/art/props.dart';
import '../../../ui/design/fairy.dart';
import '../../../ui/graphics/graphic_image.dart';
import 'child_kit.dart';

/// Ce que dit Zakaria (voix provisoire du téléphone, en attendant le choix de
/// sa voix) selon le nombre de jeux finis aujourd'hui.
String zakariaQuestLine(int done) => switch (done) {
  0 => 'Mon défi du jour : trois jeux ! Chaque jeu allume une étoile.',
  1 => 'Une étoile ! Encore deux jeux, petite sœur.',
  2 => 'Plus qu’un jeu pour réussir mon défi !',
  _ => 'Défi réussi ! Je suis fier de toi, petite sœur !',
};

class QuestBadge extends StatelessWidget {
  const QuestBadge({super.key, required this.app, this.compact = false});
  final AppController app;
  final bool compact;

  bool get _zakaria => app.rewards.story.stage == TowerStage.awake;

  void _speak() {
    final done = app.questProgress;
    if (_zakaria) {
      safeAudio(() => app.audio.sayAs('zakaria', zakariaQuestLine(done)));
    } else {
      lunaSayContext(app, done >= 3 ? 'quest_today_done' : 'quest_today_$done');
    }
  }

  @override
  Widget build(BuildContext context) {
    final done = app.questProgress;
    final complete = done >= 3;
    final h = compact ? 46.0 : 54.0;
    final star = h * 0.56;
    final zak = _zakaria;
    final head = zak ? 'characters/zakaria/zakaria_tq_tete' : 'characters/luna/luna_tq_tete';
    return Semantics(
      button: true,
      label: '${zak ? 'Défi de Zakaria' : 'Quête du jour'} : $done jeu${done > 1 ? 'x' : ''} sur 3',
      child: GestureDetector(
        key: const ValueKey('quest_badge'),
        onTap: _speak,
        child: Container(
          height: h,
          padding: EdgeInsets.fromLTRB(3, 3, h * 0.2, 3),
          decoration: BoxDecoration(
            color: const Color(0xF2FFF5E3),
            borderRadius: BorderRadius.circular(h / 2),
            border: Border.all(color: complete ? Fairy.or : const Color(0xFFD9C8F5), width: complete ? 3 : 2),
            boxShadow: [
              ...Fairy.softShadow(depth: 3),
              if (complete) BoxShadow(color: Fairy.or.withValues(alpha: 0.55), blurRadius: 14),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Médaillon de celui qui lance la quête.
              Container(
                width: h - 6,
                height: h - 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [Colors.white, zak ? const Color(0xFFCDE6FF) : const Color(0xFFF3E6FF)],
                  ),
                  border: Border.all(color: Fairy.or, width: 2),
                ),
                clipBehavior: Clip.antiAlias,
                // Cadré sur le visage (la tête de Luna porte aussi la corne et
                // le cou) : image agrandie autour des yeux.
                child: Transform.scale(
                  scale: zak ? 1.25 : 1.3,
                  alignment: zak ? const Alignment(0.3, 0.0) : const Alignment(0.2, 0.1),
                  child: GraphicImage(
                    head,
                    key: ValueKey('quest_head_${zak ? 'zakaria' : 'luna'}'),
                    width: h - 6,
                    height: h - 6,
                    fit: BoxFit.cover,
                    alignment: zak ? const Alignment(0.3, 0.0) : const Alignment(0.2, 0.1),
                    fallback: (_) => Prop(kind: zak ? PropKind.crown : PropKind.wand, size: h * 0.6),
                  ),
                ),
              ),
              SizedBox(width: h * 0.12),
              for (var i = 0; i < 3; i++)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: h * 0.03),
                  child: i < done
                      ? Prop(key: ValueKey('quest_star_on_$i'), kind: PropKind.star, size: star)
                      : Opacity(
                          key: ValueKey('quest_star_off_$i'),
                          opacity: 0.35,
                          child: ColorFiltered(
                            colorFilter: const ColorFilter.matrix([
                              0.33, 0.33, 0.33, 0, 0, //
                              0.33, 0.33, 0.33, 0, 0, //
                              0.33, 0.33, 0.33, 0, 0, //
                              0, 0, 0, 1, 0, //
                            ]),
                            child: Prop(kind: PropKind.star, size: star),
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
