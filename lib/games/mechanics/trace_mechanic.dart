/// Mécanique « tracer » : la baguette magique montre le tracé, puis l'enfant
/// trace au doigt (validation tolérante, aide automatique après 3 essais).
library;

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/pedagogy/exercise.dart';
import '../../features/tracing/letter_strokes.dart';
import '../../features/tracing/tracing_board.dart';
import '../../ui/widgets/common.dart';
import '../bridge.dart';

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
    return Column(children: [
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
          leading: const Icon(Icons.auto_fix_high_rounded, color: Colors.white),
          onTap: () => _board.currentState?.playDemo(),
        ),
      ),
    ]);
  }
}
