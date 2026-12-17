// Moteur narratif : fragments, clés, réveil de Zakaria, objets magiques.
import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/app/profile.dart';
import 'package:royaume_kenza/app/themes.dart';
import 'package:royaume_kenza/core/rewards/rewards.dart';
import 'package:royaume_kenza/core/story/story.dart';
import 'package:royaume_kenza/games/activities.dart';

import '../screens_child/test_app.dart';

StoryInputs inputs({
  Set<String> practiced = const {},
  Set<String> mastered = const {},
  Map<String, int> counters = const {},
  int sounds = 0,
  Set<String> structures = const {'struct.cv'},
  int reviewed = 0,
  Set<String> disabled = const {},
}) => StoryInputs(
  practiced: practiced.contains,
  mastered: mastered.contains,
  count: (k) => counters[k] ?? 0,
  soundsPracticed: sounds,
  allowedStructures: structures,
  readingSkills: const [
    'gpc.a', 'gpc.i', 'gpc.o', 'gpc.u', 'gpc.e_acute', 'gpc.ou', 'gpc.l', 'gpc.r', 'gpc.f', 'gpc.s', //
    'gpc.ch', 'gpc.v', 'gpc.j', 'gpc.e_schwa', 'gpc.m', 'gpc.n',
  ],
  reviewedSkills: reviewed,
  disabledWorlds: disabled,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('chaque activité appartient à un seul monde ; les mondes ne citent que des activités existantes', () {
    final ids = {for (final a in activities) a.id};
    final seen = <String>{};
    for (final w in storyWorlds) {
      for (final a in w.activities) {
        expect(ids, contains(a), reason: '${w.id} : $a');
        expect(seen.add(a), isTrue, reason: '$a dans deux mondes');
      }
      expect(w.allFragments, hasLength(3));
    }
    expect(storyWorlds, hasLength(8));
    // Château, palais et tour n'ont pas de clé.
    expect(worldOfActivity('ordres_reine'), isNull);
    expect(worldOfActivity('mots_magiques'), isNull);
  });

  test('fragment 1 = première activité du monde ; les voyelles de départ ne comptent pas', () {
    final s = StoryState();
    var ev = updateStory(s, inputs(counters: {'world_jardin': 1}, practiced: {'gpc.a', 'gpc.i', 'gpc.o', 'gpc.u'}));
    expect(ev.whereType<FragmentFound>().map((e) => '${e.world}.${e.index}'), ['jardin.1']);
    ev = updateStory(s, inputs(counters: {'world_jardin': 2}, practiced: {'gpc.a', 'gpc.l', 'gpc.r', 'gpc.f'}));
    expect(ev.whereType<FragmentFound>().single.index, 2);
    expect(s.hasKey('jardin'), isFalse);
  });

  test('fragments dans l’ordre : le 3 n’arrive pas avant le 2', () {
    final s = StoryState();
    // Les conditions du fragment 3 de la grotte sans celles du fragment 1.
    updateStory(s, inputs(practiced: {'math.formes', 'math.motifs'}, counters: {'act_detective': 3}));
    expect(s.fragmentsOf('grotte'), 0);
    final ev = updateStory(
      s,
      inputs(practiced: {'math.formes', 'math.motifs'}, counters: {'act_detective': 3, 'world_grotte': 3}),
    );
    expect(ev.whereType<FragmentFound>().map((e) => e.index), [1, 2, 3]);
    expect(ev.whereType<KeyObtained>().single.world, 'grotte');
  });

  test('rien ne se perd : un fragment reste même si le progrès recule', () {
    final s = StoryState();
    updateStory(s, inputs(counters: {'world_ile': 1}, practiced: {'phono.syllabes'}));
    expect(s.fragmentsOf('ile'), 2);
    final ev = updateStory(s, inputs());
    expect(ev, isEmpty);
    expect(s.fragmentsOf('ile'), 2);
  });

  test('réveil de Zakaria : étapes à 2, 4, 6 et 8 clés ; événement à chaque passage', () {
    expect([for (var k = 0; k <= 8; k++) towerStageFor(k).index], [0, 0, 1, 1, 2, 2, 3, 3, 4]);
    final s = StoryState(gifted: {'jardin'});
    final ev = updateStory(s, inputs(disabled: {'foret'}));
    expect(ev.whereType<KeyObtained>().single.gifted, isTrue);
    expect(ev.whereType<TowerStageChanged>().single.stage, TowerStage.t1);
    expect(updateStory(s, inputs(disabled: {'foret'})), isEmpty);
  });

  test('objet magique = maîtrise, en bonus, sans être nécessaire à la clé', () {
    final s = StoryState();
    final ev = updateStory(s, inputs(mastered: {'phono.attaque'}));
    expect(ev.whereType<MagicObjectFound>().single.world, 'ile');
    expect(s.hasKey('ile'), isFalse);
  });

  test('sauvegarde : l’aventure survit à l’export JSON des récompenses', () {
    final r = RewardsState();
    r.story.fragments.addAll({'jardin.1', 'jardin.2'});
    r.story.magic.add('foret');
    r.story.scenes.add('S00');
    final back = RewardsState.fromJson(r.toJson());
    expect(back.story.fragments, {'jardin.1', 'jardin.2'});
    expect(back.story.magic, {'foret'});
    expect(back.story.scenes, {'S00'});
    // Ancienne sauvegarde sans aventure : état vide, sans erreur.
    expect(RewardsState.fromJson(const {}).story.keys, 0);
  });

  test('contrôleur : terminer une activité du jardin donne le premier fragment et compte la quête du jour', () async {
    final app = await makeApp();
    final def = activities.firstWhere((a) => a.id == 'peche_lettres');
    expect(app.availableActivities.map((a) => a.id), contains('peche_lettres'));
    for (var n = 1; n <= 3; n++) {
      final run = app.startActivity(def)!;
      for (final ex in run.exercises) {
        app.recordAnswer(run: run, ex: ex, correct: true, attemptNumber: 1);
      }
      final res = app.finishActivity(run);
      if (n == 1) {
        expect(res.story.whereType<FragmentFound>().map((e) => '${e.world}.${e.index}'), contains('jardin.1'));
      }
    }
    expect(app.rewards.count('world_jardin'), 3);
    expect(app.rewards.count('act_peche_lettres'), 3);
    expect(app.rewards.count('quests'), 1);
    expect(app.rewards.trophiesWon.containsKey('quest'), isTrue);
  });

  test('thème « foret » d’une ancienne sauvegarde → « fees », sans retomber sur les princesses', () {
    expect(Profile.fromJson(const {'theme': 'foret'}).themeId, 'fees');
    expect(themeById('foret').id, 'fees');
    expect(themeById('fees').label, 'Forêt des fées');
  });
}
