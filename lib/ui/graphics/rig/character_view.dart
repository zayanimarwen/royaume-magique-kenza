/// Personnage illustré en calques, avec repli sur le dessin programmatique
/// tant que le rig n'est pas complet ou pas encore décodé.
library;

import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../core/audio/lipsync.dart';
import '../asset_registry.dart';
import 'rig_animator.dart';
import 'rig_def.dart';
import 'rig_painter.dart';

class CharacterView extends StatefulWidget {
  const CharacterView({
    super.key,
    required this.rig,
    required this.fallback,
    required this.width,
    required this.height,
    this.mood = CharacterMood.idle,
    this.talking = false,
    this.mouthLevel,
    this.viseme,
    this.reduceMotion = false,
    this.flip = false,
    this.tints = const {},
    this.choices = const {},
    this.registry,
    this.expression,
  });

  /// Identifiant du rig (`luna_tq`, `kenza_tq`…).
  final String rig;

  /// Dessin affiché si le rig est incomplet, et pendant le décodage.
  final WidgetBuilder fallback;

  /// Boîte occupée (identique à celle du dessin de repli, pour que la mise
  /// en page ne change pas). Le personnage y est posé au sol, centré.
  final double width, height;
  final CharacterMood mood;
  final bool talking;
  final ValueListenable<double>? mouthLevel;

  /// Code de visème de la voix en cours ('' = pas de piste phonétique).
  final ValueListenable<String>? viseme;
  final bool reduceMotion;
  final bool flip;
  final Map<String, Color> tints;
  final Map<String, String> choices;

  /// Registre explicite (tests) ; sinon [AssetRegistry.instance].
  final AssetRegistry? registry;

  /// Expression imposée (`baille`, `oeil_ouvert`…), prioritaire sur celle
  /// de l'humeur quand le rig la connaît.
  final String? expression;

  /// Le rig est-il utilisable (toutes les pièces obligatoires livrées) ?
  static bool available(String rig, {AssetRegistry? registry}) => (registry ?? AssetRegistry.instance).rig(rig) != null;

  @override
  State<CharacterView> createState() => _CharacterViewState();
}

class _CharacterViewState extends State<CharacterView> with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _time = ValueNotifier<double>(0);
  late final Ticker _ticker = createTicker((d) => _time.value = d.inMicroseconds / 1e6);
  RigDef? _rig;
  RigAnimator? _animator;
  Map<String, ui.Image>? _images;
  int _generation = 0;
  final MouthBlend _blend = MouthBlend();
  (CharacterMood, double)? _moodChange;

  AssetRegistry get _registry => widget.registry ?? AssetRegistry.instance;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(covariant CharacterView old) {
    super.didUpdateWidget(old);
    if (old.rig != widget.rig || old.registry != widget.registry) _resolve();
    if (old.mood != widget.mood) _moodChange = (old.mood, _time.value);
    _syncTicker();
  }

  void _syncTicker() {
    final run = _images != null && !widget.reduceMotion || (_images != null && widget.talking);
    if (run && !_ticker.isActive) {
      _ticker.start();
    } else if (!run && _ticker.isActive) {
      _ticker.stop();
    }
  }

  Future<void> _resolve() async {
    final gen = ++_generation;
    final reg = _registry;
    final rig = reg.rig(widget.rig);
    _rig = rig;
    _images = null;
    _animator = rig == null ? null : RigAnimator(rig, reg.clips);
    if (rig == null) return;
    final ids = <String>{
      for (final id in rig.allImages) ...[id, '${id}_gris'],
    };
    final out = <String, ui.Image>{};
    for (final id in ids) {
      if (!reg.has(id)) continue;
      final img = await reg.decode(id);
      if (img != null) out[id] = img;
    }
    if (!mounted || gen != _generation) return;
    setState(() => _images = out);
    _syncTicker();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rig = _rig, images = _images, animator = _animator;
    if (rig == null || images == null || animator == null) {
      return widget.fallback(context);
    }
    return RepaintBoundary(
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: CustomPaint(
          painter: RigPainter(
            rig: rig,
            animator: animator,
            registry: _registry,
            images: images,
            time: _time,
            mood: widget.mood,
            talking: widget.talking,
            mouthLevel: widget.mouthLevel,
            viseme: widget.viseme,
            mouthBlend: _blend,
            moodChange: _moodChange,
            reduceMotion: widget.reduceMotion,
            flip: widget.flip,
            tints: widget.tints,
            choices: widget.choices,
            expression: widget.expression,
          ),
        ),
      ),
    );
  }
}
