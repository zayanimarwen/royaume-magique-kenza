/// Zone « stimulus » commune : mot à lire (syllabes colorées sur demande),
/// image, suite logique, bouton d'écoute (jamais en lecture autonome).
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/pedagogy/exercise.dart';
import '../../ui/art/props.dart';
import '../../ui/art/shapes.dart';
import '../../ui/graphics/graphic_image.dart';
import '../../ui/widgets/face_view.dart';
import '../activities.dart';
import 'game_sprites.dart';
import '../bridge.dart';
import '../../ui/design/nav_icon.dart';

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
              // Un objet seul (le trésor du marché…) : dessiné en grand.
              if (st.count == null && st.text == null && st.picture == null && propByName(st.prop) != null)
                Prop(kind: propByName(st.prop)!, size: maxHeight * 0.62),
              if (st.count != null)
                FaceView(
                  Face(count: st.count, prop: st.prop),
                  size: maxHeight * 0.8,
                ),
              if (st.text != null)
                Flexible(
                  child: showSyl
                      ? SyllableText(syl, size: _fontFor(st.text!))
                      : _gapArt(st.text!)
                      ? _GapWord(st.text!, size: _fontFor(st.text!), color: t.ink, reduce: bridge.reduceMotion)
                      : ReadingText(st.text!, size: _fontFor(st.text!), color: t.ink),
                ),
            ],
          );
        },
      );
    }
    // Mot à trou (le mot disparu) : le mot s'écrit sur le parchemin illustré.
    final gapScroll = st?.text != null && _gapArt(st!.text!) && gameArt(_parchemin);
    // Livre des phrases : la phrase s'écrit sur les pages du livre ouvert.
    final book =
        !gapScroll && st?.text != null && bridge.activity.skin == Skin.book && gameArt(_livre) && st!.picture == null;
    // Mots magiques : le mot s'écrit sur l'ardoise magique, cadre de
    // proportions fixes (toile 768 × 448, zone lavande relevée sur l'image).
    final slate =
        !gapScroll &&
        st?.text != null &&
        bridge.activity.skin == Skin.bells &&
        gameArt(_ardoise) &&
        st!.picture == null;
    if (slate) {
      return Container(
        constraints: BoxConstraints(maxHeight: maxHeight),
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: AspectRatio(
          aspectRatio: 768 / 448,
          child: Stack(
            children: [
              Positioned.fill(
                child: GraphicImage(_ardoise, fit: BoxFit.fill, fallback: (_) => const SizedBox()),
              ),
              Align(
                alignment: const Alignment(-0.01, 0.05),
                child: FractionallySizedBox(
                  widthFactor: 0.52,
                  heightFactor: 0.48,
                  child: Center(child: _row(content, canListen, t, st)),
                ),
              ),
            ],
          ),
        ),
      );
    }
    final scroll = gapScroll || book;
    final paper = book ? _livre : _parchemin;
    // Livre des phrases : à chaque nouvelle phrase, la page se tourne
    // (image « page tournée », sans fondu), puis la phrase apparaît.
    final turning = book && !bridge.reduceMotion && gameArt(_page);
    // Marges du papier : le livre a des pages plus hautes que le parchemin.
    final padX = book ? 0.34 : 0.3;
    final padY = book ? 0.14 : 0.12;
    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight, minHeight: math.min(80, maxHeight)),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: scroll
          ? EdgeInsets.symmetric(horizontal: maxHeight * padX, vertical: maxHeight * padY)
          : const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: scroll
          ? null
          : BoxDecoration(
              color: Colors.white.withValues(alpha: 0.93),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: t.secondary, width: 4),
            ),
      child: TweenAnimationBuilder<double>(
        key: ValueKey(st?.text),
        tween: Tween(begin: turning ? 0 : 1, end: 1),
        duration: const Duration(milliseconds: 520),
        builder: (_, v, _) {
          final midTurn = v < 0.6;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              if (scroll)
                Positioned(
                  left: -maxHeight * padX,
                  right: -maxHeight * padX,
                  top: -maxHeight * padY,
                  bottom: -maxHeight * padY,
                  child: GraphicImage(midTurn ? _page : paper, fit: BoxFit.fill, fallback: (_) => const SizedBox()),
                ),
              Opacity(opacity: midTurn ? 0 : 1, child: _row(content, canListen, t, st)),
            ],
          );
        },
      ),
    );
  }

  Widget _row(Widget content, bool canListen, dynamic t, Face? st) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: FittedBox(fit: BoxFit.scaleDown, child: content),
        ),
        if (canListen)
          Padding(
            padding: const EdgeInsets.only(left: 10),
            child: GestureDetector(
              onTap: () => bridge.speak(bridge.exercise.stimulusSpeak ?? st!.speak!),
              child: CircleAvatar(
                radius: 30,
                backgroundColor: t.primary,
                child: const NavIcon(Icons.hearing_rounded, color: Colors.white, size: 32),
              ),
            ),
          ),
      ],
    );
  }

  static const _parchemin = 'games/mot_disparu/mot_disparu_parchemin';
  static const _livre = 'games/livre_phrases/livre_phrases_livre_ouvert';
  static const _page = 'games/livre_phrases/livre_phrases_page_tourne';
  static const _ardoise = 'games/mots_magiques/mots_magiques_ardoise_magique';
  static bool _gapArt(String text) => text.contains('__') && gameArt(_GapWord.hole);

  double _fontFor(String text) {
    final l = text.length;
    if (l <= 6) return 64;
    if (l <= 12) return 48;
    if (l <= 30) return 34;
    return 26;
  }
}

/// Mot dont une syllabe s'est envolée : le trou est un ovale lumineux illustré
/// à la place des tirets.
class _GapWord extends StatelessWidget {
  final String text;
  final double size;
  final Color color;
  final bool reduce;
  const _GapWord(this.text, {required this.size, required this.color, required this.reduce});

  static const hole = 'games/mot_disparu/mot_disparu_trou_magique';

  @override
  Widget build(BuildContext context) {
    final i = text.indexOf('__');
    final before = text.substring(0, i);
    final after = text.substring(i + 2);
    // L'anneau doré seul se perd sur le parchemin crème : un voile lavande
    // en marque le creux.
    final img = SizedBox(
      width: size * 1.5,
      height: size * 0.95,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.elliptical(size * 0.75, size * 0.475)),
                gradient: const RadialGradient(colors: [Color(0xCCB49AEB), Color(0x66B49AEB)]),
              ),
            ),
          ),
          Positioned.fill(
            child: GraphicImage(hole, fit: BoxFit.fill, fallback: (_) => const SizedBox()),
          ),
        ],
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (before.isNotEmpty) ReadingText(before, size: size, color: color),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: size * 0.08),
          child: img,
        ),
        if (after.isNotEmpty) ReadingText(after, size: size, color: color),
      ],
    );
  }
}
