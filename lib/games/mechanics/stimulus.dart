/// Zone « stimulus » commune : mot à lire (syllabes colorées sur demande),
/// image, suite logique, bouton d'écoute (jamais en lecture autonome).
library;

import 'package:material_ui/material_ui.dart';

import '../../core/pedagogy/exercise.dart';
import '../../ui/art/props.dart';
import '../../ui/art/shapes.dart';
import '../../ui/widgets/face_view.dart';
import '../bridge.dart';

const syllableColors = [Color(0xFFD6336C), Color(0xFF1C7ED6), Color(0xFF2B8A3E), Color(0xFFE8590C)];

/// Mot écrit en couleurs alternées par syllabe.
class SyllableText extends StatelessWidget {
  final List<String> syllables;
  final double size;
  const SyllableText(this.syllables, {super.key, this.size = 56});
  @override
  Widget build(BuildContext context) => RichText(
    textAlign: TextAlign.center,
    text: TextSpan(
      children: [
        for (var i = 0; i < syllables.length; i++)
          TextSpan(
            text: syllables[i],
            style: TextStyle(
              fontFamily: 'Andika',
              fontSize: size,
              fontWeight: FontWeight.w700,
              color: syllableColors[i % syllableColors.length],
            ),
          ),
      ],
    ),
  );
}

/// Suite logique encodée : « prop:star shape:circle:red ? ».
class PatternRow extends StatelessWidget {
  final String encoded;
  final double size;
  const PatternRow(this.encoded, {super.key, this.size = 56});
  @override
  Widget build(BuildContext context) {
    final tokens = encoded.split(' ').where((t) => t.isNotEmpty).toList();
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 6,
      runSpacing: 6,
      children: [for (final t in tokens) _token(t)],
    );
  }

  Widget _token(String t) {
    if (t == '?') {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFFFC94D), width: 4),
        ),
        child: Center(
          child: Text(
            '?',
            style: TextStyle(fontSize: size * 0.6, fontWeight: FontWeight.w700, color: const Color(0xFFB45BC9)),
          ),
        ),
      );
    }
    final p = t.split(':');
    if (p[0] == 'prop') {
      final k = propByName(p[1]);
      return k == null ? const SizedBox() : Prop(kind: k, size: size);
    }
    if (p[0] == 'shape') {
      final s = shapeByName(p[1]);
      return s == null
          ? const SizedBox()
          : GeoShapeWidget(s, namedColors[p.length > 2 ? p[2] : ''] ?? const Color(0xFF9B6BD8), size);
    }
    return Text(t, style: TextStyle(fontSize: size * 0.5));
  }
}

bool isPatternText(String? t) => t != null && t.contains('?') && (t.contains('prop:') || t.contains('shape:'));

class StimulusArea extends StatelessWidget {
  final GameBridge bridge;
  final double maxHeight;
  const StimulusArea({super.key, required this.bridge, this.maxHeight = 180});

  @override
  Widget build(BuildContext context) {
    final ex = bridge.exercise;
    final st = ex.stimulus;
    final t = bridge.theme;
    final canListen = ex.mode != ReadingMode.autonomous && (ex.stimulusSpeak != null || st?.speak != null);
    if (st == null && !canListen) return const SizedBox(height: 8);
    Widget content;
    if (st == null) {
      content = const Prop(kind: PropKind.bell, size: 90);
    } else if (isPatternText(st.text)) {
      content = PatternRow(st.text!, size: maxHeight * 0.36);
    } else {
      content = ValueListenableBuilder<int>(
        valueListenable: bridge.hintLevel,
        builder: (_, hint, _) {
          final syl = bridge.syllablesOf(ex.itemId);
          final showSyl =
              st.text != null &&
              syl != null &&
              syl.length > 1 &&
              (hint > 0 || bridge.coloredSyllables) &&
              syl.join() == st.text!.replaceAll(' ', '');
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (st.picture != null)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: WordPicture(st.picture!, size: maxHeight * 0.7),
                ),
              if (st.count != null)
                FaceView(
                  Face(count: st.count, prop: st.prop),
                  size: maxHeight * 0.8,
                ),
              if (st.text != null)
                Flexible(
                  child: showSyl
                      ? SyllableText(syl, size: _fontFor(st.text!))
                      : ReadingText(st.text!, size: _fontFor(st.text!), color: t.ink),
                ),
            ],
          );
        },
      );
    }
    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight, minHeight: 80),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.93),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: t.secondary, width: 4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: FittedBox(fit: BoxFit.scaleDown, child: content),
          ),
          if (canListen)
            Padding(
              padding: const EdgeInsets.only(left: 10),
              child: GestureDetector(
                onTap: () => bridge.speak(ex.stimulusSpeak ?? st!.speak!),
                child: CircleAvatar(
                  radius: 30,
                  backgroundColor: t.primary,
                  child: const Icon(Icons.hearing_rounded, color: Colors.white, size: 32),
                ),
              ),
            ),
        ],
      ),
    );
  }

  double _fontFor(String text) {
    final l = text.length;
    if (l <= 6) return 64;
    if (l <= 12) return 48;
    if (l <= 30) return 34;
    return 26;
  }
}
