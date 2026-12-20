/// Mécanique « tracer » : la baguette magique montre le tracé, puis l'enfant
/// trace au doigt (validation tolérante, aide automatique après 3 essais).
library;

import 'package:material_ui/material_ui.dart';

import '../../core/pedagogy/exercise.dart';
import '../../features/tracing/tracing_board.dart';
import '../../ui/graphics/graphic_image.dart';
import '../../ui/widgets/common.dart';
import '../bridge.dart';
import 'game_sprites.dart';
import '../../ui/design/nav_icon.dart';

const _feedbackSpeech = {
  'start_here': 'Commence sur le point vert.',
  'follow_direction': 'Suis la flèche, dans le bon sens.',
  'stay_on_path': 'Reste bien sur le chemin de la lettre.',
  'complete_stroke': 'Va jusqu’au bout du trait.',
};

class TraceMechanic extends StatefulWidget {
  final GameBridge bridge;
  const TraceMechanic({super.key, required this.bridge});
  @override
  State<TraceMechanic> createState() => _TraceMechanicState();
}

class _TraceMechanicState extends State<TraceMechanic> {
  static const _wand = 'games/baguette_tracer/baguette_tracer_baguette';
  static const _start = 'games/baguette_tracer/baguette_tracer_point_depart';
  final _board = GlobalKey<TracingBoardState>();
  int _failures = 0;

  TraceExercise get ex => widget.bridge.exercise as TraceExercise;

  LetterStyle get style => switch (ex.style) {
    'capitale' => LetterStyle.capitale,
    'cursive' => LetterStyle.cursive,
    _ => LetterStyle.script,
  };

  @override
  Widget build(BuildContext context) {
    final t = widget.bridge.theme;
    return Column(
      children: [
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 1,
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: t.secondary, width: 5),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: TracingBoard(
                    key: _board,
                    letter: ex.letter.toLowerCase(),
                    style: style,
                    reduceMotion: widget.bridge.reduceMotion,
                    inkColor: t.primary,
                    wand: gameArt(_wand) ? const _Wand() : null,
                    startMarker: gameArt(_start) ? GraphicImage(_start, fallback: (_) => const SizedBox()) : null,
                    guideColor: t.secondary.withValues(alpha: 0.35),
                    onFeedback: (k) {
                      _failures++;
                      widget.bridge.sfx('soft_retry');
                      final s = _feedbackSpeech[k];
                      if (s != null) widget.bridge.speak(s);
                    },
                    onFinished: (o) {
                      widget.bridge.sfx('magic_wand');
                      widget.bridge.finish(errors: _failures > 0 ? 1 : 0, assisted: o.assisted);
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: PillButton(
            label: 'Revoir la baguette',
            color: t.primary,
            leading: const NavIcon(Icons.auto_fix_high_rounded, color: Colors.white),
            onTap: () => _board.currentState?.playDemo(),
          ),
        ),
      ],
    );
  }
}

/// Baguette illustrée et sa traînée d'étoiles (la pointe est en haut à droite).
class _Wand extends StatelessWidget {
  const _Wand();
  static const _dust = 'games/baguette_tracer/baguette_tracer_poussiere_etoiles';
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final s = c.maxWidth;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          if (gameArt(_dust))
            Positioned(
              left: s * 0.32,
              top: -s * 0.12,
              child: Transform.rotate(
                angle: -0.55,
                child: Opacity(
                  opacity: 0.9,
                  child: GraphicImage(_dust, width: s * 0.8, height: s * 0.8, fallback: (_) => const SizedBox()),
                ),
              ),
            ),
          Positioned.fill(child: GraphicImage(_TraceMechanicState._wand, fallback: (_) => const SizedBox())),
        ],
      );
    },
  );
}
