/// Rendu générique d'une [Face] : texte, image de mot, objets, forme.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/pedagogy/exercise.dart';
import '../art/props.dart';
import '../art/shapes.dart';
import '../graphics/asset_registry.dart';
import '../graphics/graphic_image.dart';

const Map<String, Color> namedColors = {
  'red': Color(0xFFE85A71),
  'blue': Color(0xFF4A90E2),
  'yellow': Color(0xFFF7C948),
  'green': Color(0xFF52B788),
  'purple': Color(0xFF9B6BD8),
  'orange': Color(0xFFF79D3E),
  'pink': Color(0xFFF48FB1),
};

PropKind? propByName(String? name) => name == null ? null : PropKind.values.asNameMap()[name];
GeoShape? shapeByName(String? name) => name == null ? null : GeoShape.values.asNameMap()[name];

/// Image d'un mot.
///
/// [code] est soit un identifiant de mot (`w_jus`), soit un code OpenMoji
/// (`1F999`, CC BY-SA 4.0). Une illustration `words/<code>` livrée au registre
/// graphique passe toujours avant l'OpenMoji : les mots illustrés remplacent
/// les pictogrammes au fil des livraisons, sans toucher aux contenus.
class WordPicture extends StatelessWidget {
  final String code;
  final double size;
  final AssetRegistry? registry;
  const WordPicture(this.code, {super.key, this.size = 96, this.registry});

  static String illustrationId(String code) => 'words/$code';

  /// Vrai si le code désigne une illustration (identifiant de mot) et non un OpenMoji.
  static bool isIllustrationCode(String code) => code.startsWith('w_');

  @override
  Widget build(BuildContext context) {
    final reg = registry ?? AssetRegistry.instance;
    final id = illustrationId(code);
    if (isIllustrationCode(code) || reg.has(id)) {
      return GraphicImage(
        id,
        registry: reg,
        width: size,
        height: size,
        fallback: (_) => SizedBox(width: size, height: size),
      );
    }
    return SvgPicture.asset(
      'assets/images/words/$code.svg',
      width: size,
      height: size,
      placeholderBuilder: (_) => SizedBox(width: size, height: size),
    );
  }
}

/// Texte de lecture, police Andika (conçue pour l'apprentissage de la lecture).
class ReadingText extends StatelessWidget {
  final String text;
  final double size;
  final Color color;
  final bool cursive;
  final FontWeight weight;
  const ReadingText(
    this.text, {
    super.key,
    this.size = 40,
    this.color = const Color(0xFF3A2A4A),
    this.cursive = false,
    this.weight = FontWeight.w700,
  });
  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: TextStyle(
      fontFamily: cursive ? 'PlaywriteFR' : 'Andika',
      fontSize: size,
      fontWeight: cursive ? FontWeight.w400 : weight,
      color: color,
      height: cursive ? 1.6 : 1.15,
    ),
  );
}

/// Dessine une Face dans une boîte de taille [size].
class FaceView extends StatelessWidget {
  final Face face;
  final double size;
  final Color textColor;
  final bool showText;
  const FaceView(
    this.face, {
    super.key,
    this.size = 110,
    this.textColor = const Color(0xFF3A2A4A),
    this.showText = true,
  });

  @override
  Widget build(BuildContext context) {
    final parts = <Widget>[];
    if (face.picture != null) {
      parts.add(WordPicture(face.picture!, size: size * (face.text != null && showText ? 0.62 : 0.85)));
    }
    if (face.shape != null) {
      final sh = shapeByName(face.shape);
      if (sh != null) {
        parts.add(GeoShapeWidget(sh, namedColors[face.color] ?? const Color(0xFF9B6BD8), size * 0.7));
      }
    }
    if (face.count != null && face.count! > 0) {
      parts.add(_CountView(count: face.count!, prop: propByName(face.prop) ?? PropKind.star, size: size));
    } else if (face.prop != null && face.shape == null && face.picture == null) {
      final p = propByName(face.prop);
      if (p != null) parts.add(Prop(kind: p, size: size * (face.text != null ? 0.45 : 0.8)));
    }
    if (face.text != null && showText) {
      final len = face.text!.length;
      final fs = (size * (parts.isEmpty ? 0.42 : 0.24) * (len > 6 ? 6 / len : 1)).clamp(14.0, 72.0);
      parts.add(ReadingText(face.text!, size: fs, color: textColor));
    }
    if (parts.isEmpty) return SizedBox(width: size, height: size);
    return SizedBox(
      width: size,
      height: size,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(mainAxisSize: MainAxisSize.min, children: parts),
      ),
    );
  }
}

/// Groupe d'objets disposés comme des constellations de dé jusqu'à 10, en
/// grille au-delà (dénombrement facilité).
class _CountView extends StatelessWidget {
  final int count;
  final PropKind prop;
  final double size;
  const _CountView({required this.count, required this.prop, required this.size});
  @override
  Widget build(BuildContext context) {
    final perRow = count <= 3 ? count : (count <= 4 ? 2 : (count <= 6 ? 3 : (count <= 10 ? 5 : 10)));
    final rows = (count / perRow).ceil();
    final item = (size / (perRow + 0.6)).clamp(10.0, size / 2);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var r = 0; r < rows; r++)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var c = 0; c < perRow && r * perRow + c < count; c++)
                Padding(
                  padding: EdgeInsets.all(item * 0.06),
                  child: Prop(kind: prop, size: item),
                ),
            ],
          ),
      ],
    );
  }
}
