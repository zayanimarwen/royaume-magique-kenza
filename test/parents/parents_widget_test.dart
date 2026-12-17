import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royaume_kenza/app/app_controller.dart';
import 'package:royaume_kenza/app/providers.dart';
import 'package:royaume_kenza/core/pedagogy/content.dart';
import 'package:royaume_kenza/core/settings/settings.dart';
import 'package:royaume_kenza/core/storage/local_store.dart';
import 'package:royaume_kenza/screens/parents/parent_gate.dart';
import 'package:royaume_kenza/screens/parents/parents_common.dart';
import 'package:royaume_kenza/screens/parents/parents_home.dart';
import 'package:shared_preferences/shared_preferences.dart';

const phone = Size(400, 860);
const tablet = Size(1280, 860);

Future<AppController> _makeApp([Map<String, Object> prefs = const {}]) async {
  SharedPreferences.setMockInitialValues(prefs);
  final store = await LocalStore.open();
  dynamic j(String f) => jsonDecode(File('assets/content/$f').readAsStringSync());
  final sources = ContentSources(
    curriculum: j('curriculum.json') as Map<String, dynamic>,
    words: [...j('words.json') as List, ...j('words_sentences.json') as List],
    pseudo: j('pseudowords.json') as List,
    sentences: j('sentences.json') as List,
    stories: j('stories.json') as List,
    dialogues: j('dialogues.json') as Map<String, dynamic>,
  );
  final app = AppController(store: store, sources: sources, enableAudio: false);
  await app.init();
  return app;
}

Future<AppController> _pump(
  WidgetTester tester,
  Size size, {
  String initial = '/parents',
  ParentSection? section,
  Map<String, Object> prefs = const {},
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final app = await _makeApp(prefs);
  final router = GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('ACCUEIL ENFANT')),
      ),
      GoRoute(path: '/parents', builder: (_, _) => const ParentGateScreen()),
      GoRoute(
        path: '/parents/home',
        builder: (_, _) => ParentsHome(initial: section ?? ParentSection.dashboard),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [appProvider.overrideWith((ref) => app)],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pump();
  return app;
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _finish(WidgetTester tester) async {
  // Laisse expirer la sauvegarde différée et les SnackBars.
  await tester.pump(const Duration(seconds: 5));
  await tester.pump(const Duration(seconds: 5));
}

Future<void> _type(WidgetTester tester, String digits) async {
  for (final d in digits.split('')) {
    await tester.tap(find.byKey(ValueKey('gate_key_$d')));
    await tester.pump();
  }
}

Future<void> _scrollTo(WidgetTester tester, Finder f) async {
  await tester.scrollUntilVisible(
    f,
    200,
    scrollable: find
        .descendant(of: find.byKey(const ValueKey('section_body')), matching: find.byType(Scrollable))
        .first,
  );
  await tester.pump();
}

void main() {
  setUp(ParentAccess.revoke);

  for (final size in [phone, tablet]) {
    final label = size == phone ? 'téléphone' : 'tablette';

    testWidgets('porte : création du code puis ouverture de l’espace ($label)', (tester) async {
      final app = await _pump(tester, size);
      expect(find.text('Créer le code parent'), findsOneWidget);
      await _type(tester, '12');
      await tester.tap(find.byKey(const ValueKey('gate_ok')));
      await tester.pump();
      expect(find.textContaining('4 à 6 chiffres'), findsWidgets);
      await _type(tester, '34');
      await tester.tap(find.byKey(const ValueKey('gate_ok')));
      await tester.pump();
      expect(find.text('Confirmer le code parent'), findsOneWidget);
      await _type(tester, '1234');
      await tester.tap(find.byKey(const ValueKey('gate_ok')));
      await _settle(tester);
      expect(app.parent.pin, isNotEmpty);
      expect(app.parent.pin, isNot('1234'), reason: 'le code est stocké sous forme d’empreinte');
      expect(pinMatches(app.parent.pin, '1234'), isTrue);
      expect(find.text('Tableau de bord'), findsWidgets);
      expect(find.textContaining('Pas encore de données'), findsWidgets);
      await _finish(tester);
    });

    testWidgets('validation : filtre et validation groupée ($label)', (tester) async {
      ParentAccess.grant();
      final app = await _pump(tester, size, initial: '/parents/home', section: ParentSection.validation);
      expect(app.bank.statusOf('p_lifo'), isNot(ContentStatus.valide));
      // Filtre par type : pseudo-mots.
      await tester.tap(find.byKey(const ValueKey('validation_kind')));
      await _settle(tester);
      await tester.tap(find.text('Pseudo-mot').last);
      await _settle(tester);
      await tester.enterText(find.byKey(const ValueKey('validation_search')), 'lifo');
      await _settle(tester);
      await _scrollTo(tester, find.byKey(const ValueKey('entry_p_lifo')));
      expect(find.byKey(const ValueKey('entry_p_lifo')), findsOneWidget);
      expect(find.byKey(const ValueKey('entry_w_ami')), findsNothing);
      final shown = app.bank
          .reviewEntries()
          .where((e) => e.kind == ContentKind.pseudo && (e.text.contains('lifo') || (e.detail ?? '').contains('lifo')))
          .map((e) => e.id)
          .toList();
      await _scrollTo(tester, find.byKey(const ValueKey('validate_filtered')));
      await tester.tap(find.byKey(const ValueKey('validate_filtered')));
      await _settle(tester);
      expect(find.textContaining('Valider ${shown.length} élément(s)'), findsWidgets);
      await tester.tap(find.byKey(const ValueKey('confirm_ok')));
      await _settle(tester);
      for (final id in shown) {
        expect(app.bank.statusOf(id), ContentStatus.valide);
      }
      // Sélection multiple : deux mots.
      await _scrollTo(tester, find.byKey(const ValueKey('validation_search')));
      await tester.enterText(find.byKey(const ValueKey('validation_search')), '');
      await tester.tap(find.byKey(const ValueKey('validation_kind')));
      await _settle(tester);
      await tester.tap(find.text('Mot').last);
      await _settle(tester);
      final words = app.bank.words.take(2).map((w) => w.id).toList();
      for (final id in words) {
        await _scrollTo(tester, find.byKey(ValueKey('select_$id')));
        await tester.tap(find.byKey(ValueKey('select_$id')));
        await tester.pump();
      }
      expect(find.text('2 élément(s) sélectionné(s)'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('validate_selection')));
      await _settle(tester);
      for (final id in words) {
        expect(app.bank.statusOf(id), ContentStatus.valide);
      }
      await _finish(tester);
    });

    testWidgets('validation : une unité inconnue affiche l’erreur ($label)', (tester) async {
      ParentAccess.grant();
      final app = await _pump(tester, size, initial: '/parents/home', section: ParentSection.validation);
      await tester.enterText(find.byKey(const ValueKey('validation_search')), 'p_lifo');
      await _settle(tester);
      await _scrollTo(tester, find.byKey(const ValueKey('menu_p_lifo')));
      await tester.tap(find.byKey(const ValueKey('menu_p_lifo')));
      await _settle(tester);
      await tester.tap(find.text('Corriger…'));
      await _settle(tester);
      await tester.enterText(find.byKey(const ValueKey('correct_gpcs')), 'l.i/f.zzz');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('correct_save')));
      await tester.pump();
      final err = tester.widget<Text>(find.byKey(const ValueKey('correct_error')));
      expect(err.data, contains('Unité inconnue « zzz »'));
      expect(app.overrides['p_lifo'], isNull, reason: 'rien n’est enregistré si la décomposition est invalide');
      // Correction valide : enregistrée.
      await tester.enterText(find.byKey(const ValueKey('correct_gpcs')), 'l.i/f.o');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('correct_save')));
      await _settle(tester);
      expect(app.overrides['p_lifo']?.gpcs, 'l.i/f.o');
      await _finish(tester);
    });

    testWidgets('réglages persistés ($label)', (tester) async {
      ParentAccess.grant();
      final app = await _pump(tester, size, initial: '/parents/home', section: ParentSection.audio);
      expect(app.audioSettings.musicOn, isTrue);
      await tester.tap(find.byKey(const ValueKey('audio_music')));
      await tester.pump();
      expect(app.audioSettings.musicOn, isFalse);
      await _scrollTo(tester, find.byKey(const ValueKey('audio_mic')));
      await tester.tap(find.byKey(const ValueKey('audio_mic')));
      await tester.pump();
      expect(app.audioSettings.microphoneOn, isTrue);
      await _finish(tester);
    });
  }

  testWidgets('navigation et réglages pédagogiques / temps / affichage (téléphone)', (tester) async {
    ParentAccess.grant();
    final app = await _pump(tester, phone, initial: '/parents/home');
    Future<void> open(String label) async {
      await tester.tap(find.byTooltip('Open navigation menu'));
      await _settle(tester);
      await tester.tap(find.text(label).last);
      await _settle(tester);
    }

    await open('Réglages pédagogiques');
    await tester.tap(find.byKey(const ValueKey('domain_maths')));
    await tester.pump();
    expect(app.parent.enabledDomains.contains('maths'), isFalse);
    expect(app.engine.config.enabledDomains.map((d) => d.name), isNot(contains('maths')));

    await open('Temps de jeu');
    await tester.tap(find.byKey(const ValueKey('session_min30')));
    await tester.pump();
    expect(app.parent.sessionLength, SessionLength.min30);
    await tester.tap(find.byKey(const ValueKey('strict_cap')));
    await tester.pump();
    expect(app.parent.strictCap, isTrue);

    await open('Accessibilité et affichage');
    await tester.tap(find.byKey(const ValueKey('reduce_motion')));
    await tester.pump();
    expect(app.parent.reduceMotion, isTrue);
    await _scrollTo(tester, find.byKey(const ValueKey('theme_fees')));
    await tester.tap(find.byKey(const ValueKey('theme_fees')));
    await tester.pump();
    expect(app.profile.themeId, 'fees');

    await open('Compétences');
    expect(find.textContaining('Règle de maîtrise'), findsOneWidget);
    await open('Historique');
    expect(find.text('Pas encore de données.'), findsOneWidget);
    await open('Sauvegarde et données');
    await _scrollTo(tester, find.text('Supprimer toutes les données'));
    expect(find.text('Supprimer toutes les données'), findsOneWidget);

    // Persistance réelle après la sauvegarde différée.
    await tester.pump(const Duration(seconds: 1));
    final saved = app.store.readDoc('settings')!;
    expect(ParentSettings.fromJson(saved['parent'] as Map<String, dynamic>).strictCap, isTrue);

    await tester.tap(find.byKey(const ValueKey('back_to_game')));
    await _settle(tester);
    expect(find.text('ACCUEIL ENFANT'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('porte : code + calcul, blocage 30 s après 3 échecs', (tester) async {
    await _pump(
      tester,
      phone,
      prefs: {
        'rk.settings': jsonEncode({
          'audio': <String, dynamic>{},
          'parent': {'pin': hashPin('2468')},
        }),
      },
    );
    expect(find.text('Espace parents'), findsOneWidget);
    int answer() {
      final label = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data ?? '')
          .firstWhere((t) => t.startsWith('Combien font'));
      final m = RegExp(r'(\d+) × (\d+)').firstMatch(label)!;
      return int.parse(m.group(1)!) * int.parse(m.group(2)!);
    }

    for (var i = 0; i < 3; i++) {
      await _type(tester, '1111');
      await tester.tap(find.byKey(const ValueKey('gate_ok')));
      await tester.pump();
      await _type(tester, '${answer()}');
      await tester.tap(find.byKey(const ValueKey('gate_ok')));
      await tester.pump();
    }
    expect(find.textContaining('Réessayez dans'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('gate_key_2')));
    await tester.pump();
    expect(find.text('••'), findsNothing, reason: 'clavier bloqué');
    await tester.pump(const Duration(seconds: 31));
    expect(find.textContaining('Réessayez dans'), findsNothing);
    // Bon code mais mauvais calcul : refusé.
    await _type(tester, '2468');
    await tester.tap(find.byKey(const ValueKey('gate_ok')));
    await tester.pump();
    await _type(tester, '${answer() + 1}');
    await tester.tap(find.byKey(const ValueKey('gate_ok')));
    await tester.pump();
    expect(find.text('Résultat du calcul incorrect.'), findsOneWidget);
    // Bon code et bon calcul.
    await _type(tester, '2468');
    await tester.tap(find.byKey(const ValueKey('gate_ok')));
    await tester.pump();
    await _type(tester, '${answer()}');
    await tester.tap(find.byKey(const ValueKey('gate_ok')));
    await _settle(tester);
    expect(find.text('Tableau de bord'), findsWidgets);
    await _finish(tester);
  });

  for (final size in [phone, tablet]) {
    testWidgets('toutes les sections s’affichent avec des données réelles (${size.width})', (tester) async {
      ParentAccess.grant();
      final app = await _pump(tester, size, initial: '/parents/home');
      // Données réelles : une activité jouée via le contrôleur.
      final def = app.availableActivities.first;
      final run = app.startActivity(def)!;
      for (final ex in run.exercises) {
        app.recordAnswer(run: run, ex: ex, correct: true, attemptNumber: 1);
      }
      app.recordAnswer(run: run, ex: run.exercises.first, correct: false, attemptNumber: 1, hints: 1);
      app.finishActivity(run);
      app.reportExercise(activityId: def.id, itemId: 'w_ami', prompt: 'Consigne de test', note: 'image fausse');
      await tester.pump();
      for (final s in ParentSection.values) {
        if (size == phone) {
          await tester.tap(find.byTooltip('Open navigation menu'));
          await _settle(tester);
        }
        await tester.tap(
          find.descendant(of: find.byKey(const ValueKey('parents_menu')), matching: find.textContaining(s.label)).first,
        );
        await _settle(tester);
        expect(find.text(s.label), findsWidgets);
        // Défilement complet de la section (détecte les débordements).
        final scrollable = find
            .descendant(of: find.byKey(const ValueKey('section_body')), matching: find.byType(Scrollable))
            .first;
        await tester.drag(scrollable, const Offset(0, -3000));
        await _settle(tester);
      }
      expect(app.model.history, isNotEmpty);
      // Signalement : marquer comme traité.
      if (size == phone) {
        await tester.tap(find.byTooltip('Open navigation menu'));
        await _settle(tester);
      }
      await tester.tap(
        find
            .descendant(of: find.byKey(const ValueKey('parents_menu')), matching: find.textContaining('Signalements'))
            .first,
      );
      await _settle(tester);
      expect(find.textContaining('Consigne de test'), findsOneWidget);
      await tester.tap(find.text('Marquer comme traité'));
      await _settle(tester);
      expect(app.reports, isEmpty);
      expect(find.text('Aucun signalement.'), findsOneWidget);
      await _finish(tester);
    });
  }

  testWidgets('accès direct sans la porte : retour à la porte', (tester) async {
    await _pump(tester, phone, initial: '/parents/home');
    await _settle(tester);
    expect(find.text('Créer le code parent'), findsOneWidget);
    await _finish(tester);
  });
}
