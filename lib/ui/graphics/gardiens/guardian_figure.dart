/// Gardiens des mondes (lot 07) : personnages illustrés en calques qui
/// accueillent Kenza dans chaque monde.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../asset_registry.dart';
import '../rig/character_view.dart';
import '../rig/rig_animator.dart';

/// Illustration d'un gardien : rig et taille relative à Kenza (même échelle,
/// spécification REQ-07).
@immutable
class GuardianArt {
  const GuardianArt(this.rig, this.scale);
  final String rig;

  /// Hauteur du personnage rapportée à celle de Kenza.
  final double scale;
}

/// Gardien de chaque monde (identifiant de `storyWorlds`).
const Map<String, GuardianArt> guardianArt = {
  'jardin': GuardianArt('radis_tq', 0.55),
  'foret': GuardianArt('pistache_tq', 0.65),
  'gare': GuardianArt('tchoutchou_tq', 0.9),
  'academie': GuardianArt('virgule_tq', 0.9),
  'bibliotheque': GuardianArt('plume_tq', 0.65),
  'village': GuardianArt('pomme_tq', 0.9),
  'grotte': GuardianArt('lumi_tq', 0.4),
  'ile': GuardianArt('pincon_tq', 0.4),
};

/// Taille d'affichage d'un gardien illustré pour une Kenza haute de
/// [kenzaHeight], ou null si son rig n'est pas livré.
Size? guardianSize(String? world, double kenzaHeight, {AssetRegistry? registry}) {
  final art = guardianArt[world];
  if (art == null) return null;
  final rig = (registry ?? AssetRegistry.instance).rig(art.rig);
  if (rig == null) return null;
  final f = rig.frame ?? const Rect.fromLTRB(0, 0, 1, 1);
  final aspect = (f.width * rig.canvas.width) / (f.height * rig.canvas.height);
  final h = kenzaHeight * art.scale;
  return Size(h * aspect, h);
}

/// Le gardien de [world] est dessiné et a une bouche animée : sans elle, il
/// ne prend pas la parole (jamais de réplique bouche fermée).
bool guardianCanTalk(String? world, {AssetRegistry? registry}) {
  final art = guardianArt[world];
  if (art == null) return false;
  final rig = (registry ?? AssetRegistry.instance).rig(art.rig);
  return rig != null && rig.slots.containsKey('bouche');
}

/// Gardien posé au sol : il salue en arrivant, puis écoute ; bouche animée
/// quand il parle.
class GuardianFigure extends StatefulWidget {
  const GuardianFigure({
    super.key,
    required this.world,
    required this.size,
    required this.fallback,
    this.talking = false,
    this.viseme,
    this.greet = true,
    this.faceLeft = true,
    this.reduceMotion = false,
    this.registry,
  });

  final String world;
  final Size size;
  final WidgetBuilder fallback;
  final bool talking;
  final ValueListenable<String>? viseme;

  /// Salue pendant [greetDuration] à son apparition.
  final bool greet;

  /// Les illustrations regardent vers la droite : retournées par défaut pour
  /// faire face à Kenza, placée à gauche.
  final bool faceLeft;
  final bool reduceMotion;
  final AssetRegistry? registry;

  static const greetDuration = Duration(milliseconds: 1800);

  @override
  State<GuardianFigure> createState() => _GuardianFigureState();
}

class _GuardianFigureState extends State<GuardianFigure> {
  Timer? _timer;
  late bool _waving = widget.greet;

  @override
  void initState() {
    super.initState();
    if (_waving) {
      _timer = Timer(GuardianFigure.greetDuration, () {
        if (mounted) setState(() => _waving = false);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final art = guardianArt[widget.world];
    if (art == null) return widget.fallback(context);
    final mood = _waving
        ? CharacterMood.waving
        : widget.talking
        ? CharacterMood.talking
        : CharacterMood.listening;
    return CharacterView(
      rig: art.rig,
      registry: widget.registry,
      width: widget.size.width,
      height: widget.size.height,
      mood: mood,
      talking: widget.talking,
      viseme: widget.viseme,
      flip: widget.faceLeft,
      reduceMotion: widget.reduceMotion,
      fallback: widget.fallback,
    );
  }
}
