// Moteur graphique : registre, repli, rig, scène. Aucune vraie illustration
// n'est encore livrée : les tests utilisent des images synthétiques.
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royaume_kenza/ui/art/luna.dart';
import 'package:royaume_kenza/ui/art/props.dart';
import 'package:royaume_kenza/ui/graphics/asset_registry.dart';
import 'package:royaume_kenza/ui/graphics/graphic_image.dart';
import 'package:royaume_kenza/ui/graphics/layered_scene.dart';
import 'package:royaume_kenza/ui/graphics/rig/character_view.dart';
import 'package:royaume_kenza/ui/graphics/rig/rig_animator.dart';
import 'package:royaume_kenza/ui/graphics/rig/rig_def.dart';
import 'package:royaume_kenza/ui/graphics/rig/rig_painter.dart';
import 'package:royaume_kenza/ui/graphics/scene_def.dart';

/// PNG 1×1 transparent.
final Uint8List png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

class MemBundle extends CachingAssetBundle {
  MemBundle(this.files);
  final Map<String, Uint8List> files;
  @override
  Future<ByteData> load(String key) async {
    final f = files[key];
    if (f == null) throw FlutterError('absent : $key');
    return ByteData.sublistView(f);
  }
}

Map<String, dynamic> img(
  String id, {
  List<num> rect = const [0, 0, 100, 100],
}) => {
  'path': 'assets/graphics/$id.webp',
  'size': [1, 1],
  'canvasRect': rect,
};

/// Rig minimal de Luna : corps, tête (enfant du corps), yeux et bouche.
Map<String, dynamic> lunaRig({
  List<String> required = const ['corps', 'tete', 'yeux', 'bouche'],
}) => {
  'format': 'royaume-rig/1',
  'id': 'luna_tq',
  'personnage': 'luna',
  'canvas': [1536, 1024],
  'sol': [0.5, 0.9],
  'pieces': [
    {
      'id': 'corps',
      'img': 'characters/luna/luna_tq_corps',
      'pivot': [0.5, 0.9],
      'z': 1,
    },
    {
      'id': 'tete',
      'img': 'characters/luna/luna_tq_tete',
      'parent': 'corps',
      'pivot': [0.6, 0.5],
      'z': 2,
    },
    {'id': 'yeux', 'emplacement': 'yeux', 'parent': 'tete', 'z': 3},
    {'id': 'bouche', 'emplacement': 'bouche', 'parent': 'tete', 'z': 4},
  ],
  'emplacements': {
    'yeux': {
      'defaut': 'ouverts',
      'images': {
        'ouverts': 'characters/luna/luna_tq_yeux_ouverts',
        'fermes': 'characters/luna/luna_tq_yeux_fermes',
        'mi_clos': 'characters/luna/luna_tq_yeux_mi_clos',
      },
    },
    'bouche': {
      'defaut': 'fermee_sourire',
      'images': {
        'fermee_sourire': 'characters/luna/luna_tq_bouche_fermee_sourire',
        'ouverte': 'characters/luna/luna_tq_bouche_ouverte',
        'o': 'characters/luna/luna_tq_bouche_o',
        'mi_ouverte': 'characters/luna/luna_tq_bouche_mi_ouverte',
        'm': 'characters/luna/luna_tq_bouche_m',
      },
    },
  },
  'visemes': {
    'ferme': 'fermee_sourire',
    'm': 'm',
    'e': 'mi_ouverte',
    'a': 'ouverte',
    'o': 'o',
  },
  'expressions': {
    'neutre': {'yeux': 'ouverts', 'bouche': 'fermee_sourire'},
    'sommeil': {'yeux': 'fermes'},
  },
  'obligatoires': required,
};

const lunaImages = [
  'characters/luna/luna_tq_corps',
  'characters/luna/luna_tq_tete',
  'characters/luna/luna_tq_yeux_ouverts',
  'characters/luna/luna_tq_yeux_fermes',
  'characters/luna/luna_tq_yeux_mi_clos',
  'characters/luna/luna_tq_bouche_fermee_sourire',
  'characters/luna/luna_tq_bouche_ouverte',
  'characters/luna/luna_tq_bouche_o',
  'characters/luna/luna_tq_bouche_mi_ouverte',
  'characters/luna/luna_tq_bouche_m',
];

AssetRegistry registryWith(
  List<String> ids, {
  Map<String, Object?> rigs = const {},
  Map<String, Object?> scenes = const {},
}) {
  final files = {for (final id in ids) 'assets/graphics/$id.webp': png};
  return AssetRegistry.fromData(
    manifest: {
      'attendues': 662,
      'images': {for (final id in ids) id: img(id)},
    },
    rigJson: rigs,
    sceneJson: scenes,
    available: files.keys.toSet(),
    bundle: MemBundle(files),
  );
}

void main() {
  tearDown(() => AssetRegistry.current.value = AssetRegistry.empty);

  group('registre', () {
    test(
      'le manifeste embarqué se lit et chaque fichier déclaré existe',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        final reg = await AssetRegistry.load(rootBundle);
        expect(reg.expected, 615);
        expect(reg.report.summary, contains('/ 615 attendues'));
        final luna = reg.rig('luna_tq');
        expect(
          luna,
          isNotNull,
          reason: 'rig de Luna livré et complet (lot 01)',
        );
        expect(luna!.rotationLimits['tete'], lessThanOrEqualTo(5));
        expect(luna.frame, isNotNull);
      },
    );

    test(
      'manifeste absent ou illisible → registre vide, sans erreur',
      () async {
        expect((await AssetRegistry.load(MemBundle({}))).isEmpty, isTrue);
        final bad = MemBundle({
          kGraphicsManifest: Uint8List.fromList(utf8.encode('{pas du json')),
        });
        expect((await AssetRegistry.load(bad)).isEmpty, isTrue);
      },
    );

    test('une entrée dont le fichier n’est pas embarqué est ignorée', () {
      final reg = AssetRegistry.fromData(
        manifest: {
          'images': {
            'icons/props/star': img('icons/props/star'),
            'icons/props/heart': img('icons/props/heart'),
          },
        },
        available: {'assets/graphics/icons/props/star.webp'},
      );
      expect(reg.has('icons/props/star'), isTrue);
      expect(reg.has('icons/props/heart'), isFalse);
    });

    test('surcharge de thème, puis ressource neutre ; replis comptés', () {
      final reg = registryWith([
        'worlds/jardin/jardin_near',
        'themes/neiges/worlds/jardin/neiges_jardin_near',
      ]);
      expect(
        AssetRegistry.themedId('worlds/jardin/jardin_near', 'neiges'),
        'themes/neiges/worlds/jardin/neiges_jardin_near',
      );
      expect(
        reg.find('worlds/jardin/jardin_near', theme: 'neiges')!.id,
        'themes/neiges/worlds/jardin/neiges_jardin_near',
      );
      expect(
        reg.find('worlds/jardin/jardin_near', theme: 'bonbons')!.id,
        'worlds/jardin/jardin_near',
      );
      expect(reg.find('icons/props/star'), isNull);
      expect(reg.report.fallbacks, contains('icons/props/star'));
    });

    test('9-slice et zone tactile lus depuis le manifeste', () {
      final a = GraphicAsset.fromJson('ui/cadres/cadre', {
        'path': 'p.webp',
        'size': [384, 384],
        'slice': [96, 96, 96, 96],
        'hit': {
          'circle': [0.5, 0.5, 0.46],
        },
        'canvasPos': [10, 20],
      })!;
      expect(a.centerSlice, const Rect.fromLTRB(96, 96, 288, 288));
      expect(a.hitCircle, (0.5, 0.5, 0.46));
      expect(a.canvasRect, const Rect.fromLTWH(10, 20, 384, 384));
    });
  });

  group('rig', () {
    test(
      'un rig incomplet n’est jamais activé (pas de personnage mi-illustré)',
      () {
        final partial = registryWith(
          lunaImages.where((i) => !i.endsWith('_tete')).toList(),
          rigs: {'characters/luna/luna_tq': lunaRig()},
        );
        expect(partial.rig('luna_tq'), isNull);
        expect(
          partial.report.fallbacks,
          contains('characters/luna/luna_tq_tete'),
        );
        final full = registryWith(
          lunaImages,
          rigs: {'characters/luna/luna_tq': lunaRig()},
        );
        expect(full.rig('luna_tq'), isNotNull);
      },
    );

    test('les clips communs ignorent les pièces absentes et superposent les couches', () {
      final rig = RigDef.fromJson(lunaRig())!;
      final anim = RigAnimator(rig, builtinClips);
      final p = anim.poseAt(0.8, mood: CharacterMood.celebrating);
      expect(
        p.xf.containsKey('bras_d'),
        isFalse,
        reason: 'Luna n’a pas de bras',
      );
      expect(p.of('racine').dy, lessThan(0), reason: 'saut');
      expect(p.of('corps').scaleY, greaterThan(1), reason: 'respiration');
      final still = anim.poseAt(
        0.8,
        mood: CharacterMood.celebrating,
        reduceMotion: true,
      );
      expect(still.xf, isEmpty);
    });

    test('clignement : yeux fermés au moins une fois par cycle de 4 s, jamais en dormant', () {
      final anim = RigAnimator(RigDef.fromJson(lunaRig())!, builtinClips);
      for (var cycle = 0; cycle < 20; cycle++) {
        var closed = false;
        for (var t = cycle * 4.0; t < cycle * 4.0 + 4; t += 0.01) {
          if (anim.poseAt(t).slots['yeux'] == 'fermes') closed = true;
        }
        expect(closed, isTrue, reason: 'cycle $cycle');
      }
      for (var t = 0.0; t < 8; t += 0.05) {
        expect(
          anim.poseAt(t, mood: CharacterMood.sleeping).slots['yeux'],
          'fermes',
        );
      }
    });

    test('parole : la bouche change de forme, puis se referme', () {
      final anim = RigAnimator(RigDef.fromJson(lunaRig())!, builtinClips);
      final shapes = {
        for (var t = 0.0; t < 3; t += 0.05)
          anim.poseAt(t, talking: true).slots['bouche'],
      };
      expect(shapes.length, greaterThanOrEqualTo(3));
      expect(anim.poseAt(1.0).slots['bouche'], 'fermee_sourire');
      expect(
        anim.poseAt(1.0, talking: true, mouthLevel: 0.0).slots['bouche'],
        'fermee_sourire',
      );
      expect(
        {'ouverte', 'o'},
        contains(anim.poseAt(1.0, talking: true, mouthLevel: 0.9).slots['bouche']),
      );
      expect(
        anim.poseAt(1.0, talking: true, mouthLevel: 0.25).slots['bouche'],
        'mi_ouverte',
      );
    });

    test('visèmes : forme exacte, repli, fondu, silence', () {
      final anim = RigAnimator(RigDef.fromJson(lunaRig())!, builtinClips);
      String? at(String v) => anim.poseAt(1.0, talking: true, viseme: v).slots['bouche'];
      expect(at('A'), 'ouverte');
      expect(at('M'), 'm');
      expect(at('X'), 'fermee_sourire');
      // Pas de forme I, U, F, C ni S dans ce rig : repli.
      expect(at('I'), 'mi_ouverte');
      expect(at('U'), 'o');
      expect(at('F'), 'm');
      expect(at('C'), 'o');
      // Sans parole, la piste n'agit pas (un autre personnage parle).
      expect(anim.poseAt(1.0, viseme: 'A').slots['bouche'], 'fermee_sourire');
      final p = anim.poseAt(1.0, talking: true, viseme: 'O', prevViseme: 'A', mouthBlend: 0.25);
      expect(p.slots['bouche'], 'o');
      expect(p.fades['bouche']!.$1, 'ouverte');
      expect(p.fades['bouche']!.$2, closeTo(0.75, 1e-9));
      expect(anim.poseAt(1.0, talking: true, viseme: 'O', prevViseme: 'A', mouthBlend: 1).fades, isEmpty);
    });

    test('une pièce enfant suit la rotation de son parent', () {
      final rig = RigDef.fromJson(lunaRig())!;
      final pose = RigPose({'corps': const PieceXf(rotation: 90)}, const {});
      final geo = RigGeometry(
        rig,
        pose,
        (_) => const Rect.fromLTWH(0, 0, 100, 100),
      );
      // Le pivot du corps est (768, 921.6) ; un point de la tête placé à
      // 100 px à droite du pivot passe 100 px en dessous après 90°.
      final m = geo.world('tete');
      final p = MatrixUtils.transformPoint(m, const Offset(868, 921.6));
      expect(p.dx, closeTo(768, 0.01));
      expect(p.dy, closeTo(1021.6, 0.01));
    });

    test('un clip du fichier commun remplace le clip intégré', () {
      final reg = AssetRegistry.fromData(
        manifest: const {'images': {}},
        clipsJson: {
          'clips': [
            {
              'id': 'joie',
              'duree': 2,
              'pistes': [
                {
                  'piece': 'tete',
                  'prop': 'rotation',
                  'cles': [
                    [0, 0],
                    [1, 10],
                  ],
                  'courbe': 'lineaire',
                },
              ],
            },
          ],
        },
      );
      expect(reg.clips['joie']!.duration, 2);
      expect(reg.clips['joie']!.tracks.single.valueAt(0.5), closeTo(5, 1e-9));
      expect(reg.clips['respiration'], isNotNull);
    });
  });

  group('scène', () {
    final def = SceneDef.fromJson('worlds/jardin', {
      'focus': [0.5, 0.62],
      'layers': [
        {'img': 'worlds/jardin/jardin_bg', 'required': true},
      ],
      'anchors': {
        'luna': {
          'pos': [330, 850],
          'portrait': [610, 880],
        },
        'portail': {
          'pos': [1500, 40],
          'size': 180,
        },
      },
    })!;

    test(
      'cover : un seul facteur d’échelle, décalage selon le point focal',
      () {
        final tf = SceneTransform.cover(def, const Size(915, 412));
        expect(tf.scale, closeTo(math.max(915 / 1536, 412 / 1024), 1e-9));
        expect(tf.offset.dx, closeTo(0, 1e-9));
        expect(tf.offset.dy, closeTo((412 - 1024 * tf.scale) * 0.62, 1e-9));
      },
    );

    test('ancres : position portrait et maintien dans l’écran', () {
      final land = SceneTransform.cover(def, const Size(1280, 800));
      final port = SceneTransform.cover(def, const Size(412, 915));
      expect(
        port.anchor(def.anchors['luna']!),
        isNot(land.anchor(def.anchors['luna']!)),
      );
      for (final tf in [
        land,
        port,
        SceneTransform.cover(def, const Size(1920, 1080)),
      ]) {
        final p = tf.anchor(def.anchors['portail']!);
        expect(p.dx, inInclusiveRange(24, tf.screen.width - 24));
        expect(p.dy, inInclusiveRange(24, tf.screen.height - 24));
      }
      expect(land.inReserved(const Offset(500, 10), def), isTrue);
      expect(land.inReserved(const Offset(40, 790), def), isTrue);
      expect(land.inReserved(const Offset(640, 400), def), isFalse);
    });

    testWidgets('calque obligatoire manquant → décor actuel', (tester) async {
      final reg = registryWith(
        const [],
        scenes: {
          'worlds/jardin': {
            'layers': [
              {'img': 'worlds/jardin/jardin_bg', 'required': true},
            ],
          },
        },
      );
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: LayeredScene(
            scene: 'worlds/jardin',
            registry: reg,
            fallback: const ColoredBox(
              key: Key('repli'),
              color: Color(0xFF00FF00),
            ),
          ),
        ),
      );
      expect(find.byKey(const Key('repli')), findsOneWidget);
    });

    testWidgets(
      'scène complète → calques en images, personnages sur leurs ancres',
      (tester) async {
        final reg = registryWith(
          ['worlds/jardin/jardin_bg'],
          scenes: {
            'worlds/jardin': {
              'layers': [
                {'img': 'worlds/jardin/jardin_bg', 'required': true},
              ],
              'anchors': {
                'luna': {
                  'pos': [330, 850],
                },
              },
            },
          },
        );
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: LayeredScene(
              scene: 'worlds/jardin',
              registry: reg,
              reduceMotion: true,
              fallback: const SizedBox(key: Key('repli')),
              characters: const {'luna': SizedBox(key: Key('luna'))},
            ),
          ),
        );
        expect(find.byKey(const Key('repli')), findsNothing);
        expect(find.byType(Image), findsOneWidget);
        expect(find.byKey(const Key('luna')), findsOneWidget);
      },
    );
  });

  group('branchement des widgets existants', () {
    testWidgets(
      'Prop : dessin actuel sans illustration, image dès qu’elle est livrée',
      (tester) async {
        Widget app() => const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(child: Prop(kind: PropKind.star, size: 60)),
        );
        await tester.pumpWidget(app());
        expect(find.byType(Image), findsNothing);
        AssetRegistry.current.value = registryWith(['icons/props/star']);
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(app());
        expect(find.byType(Image), findsOneWidget);
        expect(tester.getSize(find.byType(GraphicImage)), const Size(60, 60));
      },
    );

    testWidgets('Prop : les pièces de monnaie gardent leur valeur dessinée', (
      tester,
    ) async {
      AssetRegistry.current.value = registryWith(['icons/props/coin']);
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Prop(kind: PropKind.coin2),
        ),
      );
      expect(find.byType(Image), findsNothing);
    });

    testWidgets(
      'Luna : rig complet → calques, même boîte que le dessin actuel',
      (tester) async {
        Widget app() => const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(child: LunaWidget(size: 150, reduceMotion: true)),
        );
        await tester.pumpWidget(app());
        final before = tester.getSize(find.byType(LunaWidget));
        expect(find.byType(CharacterView), findsNothing);

        final reg = registryWith(
          lunaImages,
          rigs: {'characters/luna/luna_tq': lunaRig()},
        );
        // Le décodage réel des images se fait hors de l'horloge simulée.
        final dec = await tester.runAsync(
          () => Future.wait(lunaImages.map(reg.decode)),
        );
        expect(dec!.every((i) => i != null), isTrue, reason: 'images décodées');
        AssetRegistry.current.value = reg;
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(app());
        expect(find.byType(CharacterView), findsOneWidget);
        // Les futures déjà résolues hors horloge simulée se propagent dans la
        // vraie boucle : on la laisse tourner, puis on redessine.
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
        expect(
          find.byWidgetPredicate(
            (w) => w is CustomPaint && w.painter is RigPainter,
          ),
          findsOneWidget,
        );
        expect(
          find.byWidgetPredicate(
            (w) => w is CustomPaint && w.painter is LunaPainter,
          ),
          findsNothing,
        );
        expect(tester.getSize(find.byType(LunaWidget)), before);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('rig : états vides, limites, cadre', () {
    final def = RigDef.fromJson({
      'id': 'x_tq',
      'personnage': 'x',
      'canvas': [100, 200],
      'sol': [0.5, 1.0],
      'pieces': [
        {
          'id': 'corps',
          'img': 'c',
          'z': 0,
          'pivot': [0.5, 0.9],
        },
        {
          'id': 'tete',
          'img': 't',
          'z': 1,
          'parent': 'corps',
          'pivot': [0.5, 0.5],
        },
        {
          'id': 'yeux',
          'emplacement': 'yeux',
          'z': 2,
          'parent': 'tete',
          'pivot': [0.5, 0.5],
        },
      ],
      'emplacements': {
        'yeux': {
          'defaut': 'ouverts',
          'images': {'ouverts': '', 'fermes': 'y_f'},
        },
      },
      'obligatoires': ['corps', 'tete', 'yeux'],
      'limites_rotation': {'tete': 2.5},
      'cadre': [0.1, 0.0, 0.9, 1.0],
    })!;

    test('un état vide ne dessine rien mais existe', () {
      final s = def.slots['yeux']!;
      expect(s.imageFor('ouverts'), isNull);
      expect(s.imageFor('fermes'), 'y_f');
      expect(s.hasState('ouverts'), isTrue);
      expect(s.hasState('mi_clos'), isFalse);
    });

    test('un emplacement vide par défaut ne manque pas', () {
      expect(def.missingRequired((id) => id == 'c' || id == 't'), isEmpty);
      expect(def.missingRequired((id) => id == 'c'), ['t']);
      expect(def.allImages, {'c', 't', 'y_f'});
    });

    test('limites de rotation et cadre lus', () {
      expect(def.rotationLimits, {'tete': 2.5});
      expect(def.frame, const Rect.fromLTRB(0.1, 0.0, 0.9, 1.0));
    });
  });
}
