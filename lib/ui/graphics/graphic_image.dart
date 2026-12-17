/// Image du registre avec repli : le seul widget à utiliser pour afficher
/// une illustration remplaçable.
library;

import 'package:flutter/widgets.dart';

import 'asset_registry.dart';

class GraphicImage extends StatelessWidget {
  const GraphicImage(
    this.id, {
    super.key,
    required this.fallback,
    this.size,
    this.width,
    this.height,
    this.theme,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.tint,
    this.semanticLabel,
    this.registry,
  });

  final String id;
  final WidgetBuilder fallback;

  /// Côté d'un carré ; sinon [width] et [height].
  final double? size;
  final double? width, height;
  final String? theme;
  final BoxFit fit;

  /// Partie de l'image gardée quand [fit] la recadre.
  final Alignment alignment;

  /// Couleur appliquée en modulation (calques neutres teintés).
  final Color? tint;
  final String? semanticLabel;
  final AssetRegistry? registry;

  @override
  Widget build(BuildContext context) {
    final reg = registry ?? AssetRegistry.instance;
    final w = size ?? width, h = size ?? height;
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 2.0;
    final cacheW = w == null || !w.isFinite ? null : (w * dpr).ceil();
    final asset = reg.find(id, theme: theme);
    if (asset == null) return fallback(context);
    // Un cadre 9-slice garde sa taille d'origine (insets en pixels du fichier).
    final img = reg.provider(id, theme: theme, cacheWidth: asset.centerSlice == null ? cacheW : null)!;
    Widget out = Image(
      image: img,
      width: w,
      height: h,
      fit: fit,
      alignment: alignment,
      gaplessPlayback: true,
      centerSlice: asset.centerSlice,
      color: tint,
      colorBlendMode: tint == null ? null : BlendMode.modulate,
      semanticLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
      errorBuilder: (c, _, _) => fallback(c),
    );
    if (w != null || h != null) out = SizedBox(width: w, height: h, child: out);
    return out;
  }
}
