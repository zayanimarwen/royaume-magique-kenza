import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/core/rewards/rewards.dart';
import 'package:royaume_kenza/core/settings/settings.dart';
import 'package:royaume_kenza/screens/child/castle_screen.dart';
import 'package:royaume_kenza/screens/child/garden_screen.dart';
import 'package:royaume_kenza/screens/child/home_screen.dart';
import 'package:royaume_kenza/screens/child/onboarding_screen.dart';
import 'package:royaume_kenza/screens/child/trophies_screen.dart';
import 'package:royaume_kenza/screens/child/widgets/bedtime_ritual.dart';
import 'package:royaume_kenza/screens/child/wardrobe_screen.dart';
import 'package:royaume_kenza/screens/child/widgets/diploma_pdf.dart';

import 'test_app.dart';

Future<void> tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(ValueKey(key));
  await tester.ensureVisible(f);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.tap(f);
  await settle(tester);
}

/// Laisse expirer la sauvegarde différée (600 ms) avant la fin du test.
Future<void> finish(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 1));
  expect(tester.takeException(), isNull);
}

void main() {
  const sizes = {'phone': phone, 'tablet': tablet, 'phone-landscape': Size(844, 390)};

  group('rendu sans débordement', () {
    final screens = <String, (String, Widget Function())>{
      'home': ('/', () => const HomeScreen()),
      'castle': ('/castle', () => const CastleScreen()),
      'garden': ('/garden', () => const GardenScreen()),
      'wardrobe': ('/wardrobe', () => const WardrobeScreen()),
      'trophies': ('/trophies', () => const TrophiesScreen()),
      'onboarding': ('/onboarding', () => const OnboardingScreen()),
    };
    for (final s in screens.entries) {
      for (final z in sizes.entries) {
        testWidgets('${s.key} ${z.key}', (tester) async {
          final app = await makeApp();
          app.rewards.earn(12);
          await pumpScreen(tester, app, s.value.$1, s.value.$2(), size: z.value);
          await settle(tester);
          expect(tester.takeException(), isNull);
          await finish(tester);
        });
      }
    }
    for (final tab in WardrobeTab.values) {
      testWidgets('wardrobe tab ${tab.name} phone', (tester) async {
        final app = await makeApp();
        await pumpScreen(tester, app, '/wardrobe', const WardrobeScreen());
        await tapKey(tester, 'tab_${tab.name}');
        expect(tester.takeException(), isNull);
        await finish(tester);
      });
    }
  });

  group('HomeScreen', () {
    testWidgets('lieux, premier toucher = nom, second = lancement', (tester) async {
      HomeScreen.resetLaunchState();
      final app = await makeApp();
      final avail = app.availableActivities;
      expect(avail, isNotEmpty);
      await pumpScreen(tester, app, '/', const HomeScreen());
      await tapKey(tester, 'catalogue_toggle');
      expect(find.text('Le jardin des lettres'), findsOneWidget);
      final a = avail.first;
      await tapKey(tester, 'act_${a.id}');
      expect(find.text('ROUTE /play/${a.id}'), findsNothing);
      await tapKey(tester, 'act_${a.id}');
      expect(find.text('ROUTE /play/${a.id}'), findsOneWidget);
      await finish(tester);
    });

    testWidgets('seules les activités disponibles sont affichées', (tester) async {
      final app = await makeApp();
      final first = app.availableActivities.first;
      app.updateParent(app.parent.copyWith(disabledActivities: {first.id}));
      await pumpScreen(tester, app, '/', const HomeScreen(), size: tablet);
      await tapKey(tester, 'catalogue_toggle');
      expect(find.byKey(ValueKey('act_${first.id}')), findsNothing);
      expect(find.byKey(ValueKey('act_${app.availableActivities.first.id}')), findsOneWidget);
      await finish(tester);
    });

    testWidgets('jeux encore fermés : cadenas, explication de Luna, pas de lancement', (tester) async {
      HomeScreen.resetLaunchState();
      final app = await makeApp();
      final locked = app.lockedActivities;
      expect(locked, isNotEmpty, reason: 'un profil neuf a des jeux encore fermés');
      final open = {for (final a in app.availableActivities) a.id};
      expect(locked.any((a) => open.contains(a.id)), isFalse);
      await pumpScreen(tester, app, '/', const HomeScreen(), size: tablet);
      await tapKey(tester, 'catalogue_toggle');
      final a = locked.first;
      await tester.ensureVisible(find.byKey(ValueKey('locked_${a.id}')));
      await tapKey(tester, 'locked_${a.id}');
      await tapKey(tester, 'locked_${a.id}');
      expect(find.text('ROUTE /play/${a.id}'), findsNothing);
      expect(app.lockedReason(a), contains('s’ouvrira'));
      // Un jeu désactivé par le parent n'apparaît ni ouvert ni fermé.
      app.updateParent(app.parent.copyWith(disabledActivities: {a.id}));
      expect(app.lockedActivities.any((x) => x.id == a.id), isFalse);
      await finish(tester);
    });

    testWidgets('carte : toucher un lieu, Kenza y marche, le lieu s’ouvre', (tester) async {
      HomeScreen.resetLaunchState();
      final app = await makeApp();
      await pumpScreen(tester, app, '/', const HomeScreen());
      await tapKey(tester, 'place_jardin_lettres');
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 150));
      }
      expect(find.byKey(const ValueKey('panel_jardin_lettres')), findsOneWidget);
      expect(find.byKey(const ValueKey('act_peche_lettres')), findsOneWidget);
      await tapKey(tester, 'place_close');
      expect(find.byKey(const ValueKey('panel_jardin_lettres')), findsNothing);
      await finish(tester);
    });

    testWidgets('carte : le palais mène aux trophées, au jardin, à la garde-robe', (tester) async {
      HomeScreen.resetLaunchState();
      final app = await makeApp();
      await pumpScreen(tester, app, '/', const HomeScreen(), size: tablet);
      await tapKey(tester, 'place_palais_recompenses');
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 150));
      }
      await tapKey(tester, 'extra_trophies');
      expect(find.text('ROUTE /trophies'), findsOneWidget);
      await finish(tester);
    });

    testWidgets('la suggestion de Luna lance l’activité', (tester) async {
      final app = await makeApp();
      final s = app.suggestActivity()!;
      await pumpScreen(tester, app, '/', const HomeScreen());
      await tapKey(tester, 'suggestion_card');
      expect(find.text('ROUTE /play/${s.id}'), findsOneWidget);
      await finish(tester);
    });

    testWidgets('quête du jour : une étoile par jeu fini aujourd’hui, Zakaria après son réveil', (tester) async {
      final app = await makeApp();
      final now = DateTime.now();
      // Compteur d'un autre jour : la quête repart de zéro.
      app.rewards.counters['quest_day'] = 20000101;
      app.rewards.counters['quest_today'] = 2;
      expect(app.questProgress, 0);
      app.rewards.counters['quest_day'] = now.year * 10000 + now.month * 100 + now.day;
      expect(app.questProgress, 2);
      await pumpScreen(tester, app, '/', const HomeScreen());
      expect(find.byKey(const ValueKey('quest_star_on_1')), findsOneWidget);
      expect(find.byKey(const ValueKey('quest_star_off_2')), findsOneWidget);
      expect(find.byKey(const ValueKey('quest_head_luna')), findsOneWidget);
      await tapKey(tester, 'quest_badge');
      await finish(tester);
    });

    testWidgets('avatar → garde-robe, château', (tester) async {
      final app = await makeApp();
      await pumpScreen(tester, app, '/', const HomeScreen());
      await tapKey(tester, 'avatar_button');
      expect(find.text('ROUTE /wardrobe'), findsOneWidget);
      await finish(tester);
    });

    testWidgets('porte parents : appui long seulement', (tester) async {
      final app = await makeApp();
      await pumpScreen(tester, app, '/', const HomeScreen());
      final door = find.byKey(const ValueKey('parents_door'));
      await tester.tap(door);
      await settle(tester);
      expect(find.text('ROUTE /parents'), findsNothing);
      // Appui de 0,7 s : trop court.
      var g = await tester.startGesture(tester.getCenter(door));
      await tester.pump(const Duration(milliseconds: 10));
      await tester.pump(const Duration(milliseconds: 700));
      await g.up();
      await settle(tester);
      expect(find.text('ROUTE /parents'), findsNothing);
      g = await tester.startGesture(tester.getCenter(door));
      await tester.pump(const Duration(milliseconds: 10));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
      await g.up();
      await settle(tester);
      expect(find.text('ROUTE /parents'), findsOneWidget);
      await finish(tester);
    });

    testWidgets('séance longue : bannière de pause non bloquante', (tester) async {
      final app = await makeApp();
      app.updateParent(app.parent.copyWith(sessionLength: SessionLength.libre, breakReminderMinutes: 0));
      app.ensureSession();
      expect(app.sessionTimeUp, isTrue);
      await pumpScreen(tester, app, '/', const HomeScreen());
      expect(find.byKey(const ValueKey('pause_banner')), findsOneWidget);
      expect(find.byKey(const ValueKey('suggestion_card')), findsOneWidget);
      await finish(tester);
    });

    testWidgets('séance longue en mode strict : pause imposée', (tester) async {
      final app = await makeApp();
      app.updateParent(
        app.parent.copyWith(
          sessionLength: SessionLength.libre,
          breakReminderMinutes: 0,
          strictCap: true,
          dailyCapMinutes: 0,
        ),
      );
      app.ensureSession();
      await pumpScreen(tester, app, '/', const HomeScreen(), size: tablet);
      expect(find.byKey(const ValueKey('rest_view')), findsOneWidget);
      expect(find.byKey(const ValueKey('suggestion_card')), findsNothing);
      await finish(tester);
    });

    testWidgets('plafond quotidien atteint : « À demain », pas d’activité', (tester) async {
      final app = await makeApp();
      app.updateParent(app.parent.copyWith(strictCap: true, dailyCapMinutes: 10));
      final now = DateTime.now();
      // Séance datée d'aujourd'hui même juste après minuit.
      final s = app.model.startSession(now);
      s.end = now.add(const Duration(minutes: 15));
      expect(app.dailyCapReached, isTrue);
      await pumpScreen(tester, app, '/', const HomeScreen());
      expect(find.byKey(const ValueKey('rest_view')), findsOneWidget);
      // Rituel du soir : Kenza choisit où Luna dort ; le choix tient la journée.
      expect(bedtimeChoice(app), isNull);
      await tester.ensureVisible(find.byKey(const ValueKey('bed_foret_sons')));
      await tapKey(tester, 'bed_foret_sons');
      expect(bedtimeChoice(app), 1);
      expect(find.text('Bonne nuit !'), findsOneWidget);
      expect(find.text('À demain !'), findsOneWidget);
      expect(find.byKey(const ValueKey('suggestion_card')), findsNothing);
      await tapKey(tester, 'extra_castle');
      expect(find.text('ROUTE /castle'), findsOneWidget);
      await finish(tester);
    });
  });

  group('CastleScreen', () {
    testWidgets('acheter puis retirer/replacer une décoration', (tester) async {
      final app = await makeApp();
      app.rewards.earn(12);
      await pumpScreen(tester, app, '/castle', const CastleScreen());
      expect(find.textContaining('se répare quand Kenza progresse'), findsOneWidget);
      // Trop cher : pas de bouton d'achat, simple indication.
      expect(find.byKey(const ValueKey('buy_deco_feux')), findsNothing);
      await tapKey(tester, 'buy_deco_coeurs');
      expect(app.rewards.owned, contains('deco_coeurs'));
      expect(app.rewards.stars, 2);
      expect(app.rewards.placedDecorations, contains('flags_hearts'));
      await tapKey(tester, 'deco_deco_coeurs');
      expect(app.rewards.placedDecorations, isNot(contains('flags_hearts')));
      await tapKey(tester, 'deco_deco_coeurs');
      expect(app.rewards.placedDecorations, contains('flags_hearts'));
      await finish(tester);
    });
  });

  group('GardenScreen', () {
    testWidgets('choisir puis planter', (tester) async {
      final app = await makeApp();
      app.rewards.earn(6);
      await pumpScreen(tester, app, '/garden', const GardenScreen(), size: tablet);
      // Toucher le jardin sans choix : rien n'est planté.
      await tester.tap(find.byKey(const ValueKey('garden_area')));
      await settle(tester);
      expect(app.rewards.garden, isEmpty);
      await tapKey(tester, 'plant_jar_fleur');
      await tester.tap(find.byKey(const ValueKey('garden_area')));
      await settle(tester);
      expect(app.rewards.garden, hasLength(1));
      expect(app.rewards.garden.first.prop, 'flower');
      expect(app.rewards.stars, 3);
      await tester.tap(find.byKey(const ValueKey('garden_area')), warnIfMissed: false);
      await settle(tester);
      expect(app.rewards.garden, hasLength(2));
      expect(app.rewards.stars, 0);
      // Plus assez d'étoiles : rien ne se passe.
      await tester.tap(find.byKey(const ValueKey('garden_area')));
      await settle(tester);
      expect(app.rewards.garden, hasLength(2));
      await finish(tester);
    });
  });

  group('WardrobeScreen', () {
    testWidgets('équiper, acheter une robe', (tester) async {
      final app = await makeApp();
      app.rewards.earn(8);
      await pumpScreen(tester, app, '/wardrobe', const WardrobeScreen());
      await tapKey(tester, 'item_robe_lilas');
      expect(app.profile.robe, 'robe_lilas');
      expect(find.byKey(const ValueKey('buy_robe_or')), findsNothing);
      await tapKey(tester, 'buy_robe_turquoise');
      expect(app.rewards.owned, contains('robe_turquoise'));
      expect(app.profile.robe, 'robe_turquoise');
      expect(app.rewards.stars, 0);
      await tapKey(tester, 'tab_peau');
      await tapKey(tester, 'skin_0');
      expect(app.profile.skinIndex, 0);
      await finish(tester);
    });

    testWidgets('changer de thème ne touche pas la progression', (tester) async {
      final app = await makeApp();
      final before = jsonEncode(app.model.toJson());
      final rewardsBefore = jsonEncode(app.rewards.toJson());
      await pumpScreen(tester, app, '/wardrobe', const WardrobeScreen(), size: tablet);
      await tapKey(tester, 'tab_themes');
      await tapKey(tester, 'theme_fees');
      expect(app.profile.themeId, 'fees');
      expect(jsonEncode(app.model.toJson()), before);
      expect(jsonEncode(app.rewards.toJson()), rewardsBefore);
      await finish(tester);
    });
  });

  group('TrophiesScreen', () {
    testWidgets('trophées et diplômes', (tester) async {
      final app = await makeApp();
      app.rewards.inc('activities');
      app.rewards.checkTrophies(castleParts: 0, soundsPracticed: 0);
      app.rewards.diplomas.add(const Diploma('dip_test', 'Diplôme du son « a »', 'Kenza sait lire le son « a ».'));
      await pumpScreen(tester, app, '/trophies', const TrophiesScreen());
      expect(find.text('Première aventure'), findsOneWidget);
      expect(find.text('Diplôme du son « a »'), findsOneWidget);
      expect(find.byKey(const ValueKey('print_dip_test')), findsOneWidget);
      await tapKey(tester, 'trophy_tracer');
      await finish(tester);
    });

    test('PDF du diplôme', () async {
      final font = ByteData.sublistView(File('assets/fonts/Andika-Regular.ttf').readAsBytesSync());
      final bytes = await buildDiplomaPdf(
        diploma: const Diploma('d', 'Diplôme du son « ou »', 'Kenza sait lire le son « ou ».'),
        childName: 'Kenza',
        companionName: 'Luna',
        regular: font,
      );
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
      expect(bytes.length, greaterThan(1000));
    });
  });

  group('OnboardingScreen', () {
    for (final z in sizes.entries) {
      testWidgets('parcours complet ${z.key}', (tester) async {
        final app = await makeApp();
        expect(app.profile.onboarded, isFalse);
        await pumpScreen(tester, app, '/onboarding', const OnboardingScreen(), size: z.value);
        await tapKey(tester, 'onb_next');
        await tapKey(tester, 'onb_skin_0');
        expect(app.profile.skinIndex, 0);
        await tapKey(tester, 'onb_next');
        await tapKey(tester, 'onb_hair_1');
        expect(app.profile.hairColorIndex, 1);
        await tapKey(tester, 'onb_next');
        await tapKey(tester, 'onb_robe_lilas');
        expect(app.profile.robe, 'robe_lilas');
        await tapKey(tester, 'onb_next');
        expect(tester.takeException(), isNull);
        await tapKey(tester, 'onb_next');
        expect(app.profile.onboarded, isTrue);
        expect(app.profile.childName, 'Kenza');
        expect(find.text('ROUTE /'), findsOneWidget);
        await finish(tester);
      });
    }

    testWidgets('lien parent', (tester) async {
      final app = await makeApp();
      await pumpScreen(tester, app, '/onboarding', const OnboardingScreen());
      await tapKey(tester, 'onb_parent');
      expect(find.text('ROUTE /parents'), findsOneWidget);
      await finish(tester);
    });
  });
}
