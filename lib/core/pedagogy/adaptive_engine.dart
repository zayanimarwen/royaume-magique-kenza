/// Moteur pédagogique adaptatif : déterministe, local, explicable.
///
/// Rôle : décider quelle compétence travailler dans une activité, à quelle
/// difficulté, quand introduire une nouvelle correspondance, quand réviser.
/// Chaque choix est journalisé avec sa raison (affichée dans l'espace parents).
library;

import 'dart:math' as math;

import 'content.dart';
import 'content_bank.dart';
import 'curriculum.dart';
import 'learner_model.dart';

enum Bucket { acquisition, revision, decouverte }

const bucketLabels = {
  Bucket.acquisition: 'en cours d’apprentissage',
  Bucket.revision: 'révision espacée prévue',
  Bucket.decouverte: 'nouvelle notion',
};

class EngineConfig {
  /// Ordre des correspondances (modifiable par le parent).
  final List<String> readingOrder;
  final Set<Domain> enabledDomains;

  /// Compétences ciblées par le parent (« sons à travailler »).
  final Set<String> focusSkills;

  /// Compétences exclues par le parent.
  final Set<String> disabledSkills;

  /// -1 plus facile, 0 normal, +1 plus difficile.
  final int difficultyOffset;
  final double acquisitionRatio, revisionRatio, discoveryRatio;

  /// Niveau maximum proposé : GS, CP ou CE1.
  final String maxLevel;

  /// Correspondances en cours d'acquisition simultanément.
  final int maxActiveNew;

  const EngineConfig({
    required this.readingOrder,
    this.enabledDomains = const {
      Domain.lecture,
      Domain.phonologie,
      Domain.ecriture,
      Domain.comprehension,
      Domain.maths,
    },
    this.focusSkills = const {},
    this.disabledSkills = const {},
    this.difficultyOffset = 0,
    this.acquisitionRatio = 0.6,
    this.revisionRatio = 0.25,
    this.discoveryRatio = 0.15,
    this.maxLevel = 'CE1',
    this.maxActiveNew = 2,
  });

  EngineConfig copyWith({
    List<String>? readingOrder,
    Set<Domain>? enabledDomains,
    Set<String>? focusSkills,
    Set<String>? disabledSkills,
    int? difficultyOffset,
    String? maxLevel,
    double? acquisitionRatio,
    double? revisionRatio,
    double? discoveryRatio,
  }) =>
      EngineConfig(
        readingOrder: readingOrder ?? this.readingOrder,
        enabledDomains: enabledDomains ?? this.enabledDomains,
        focusSkills: focusSkills ?? this.focusSkills,
        disabledSkills: disabledSkills ?? this.disabledSkills,
        difficultyOffset: difficultyOffset ?? this.difficultyOffset,
        acquisitionRatio: acquisitionRatio ?? this.acquisitionRatio,
        revisionRatio: revisionRatio ?? this.revisionRatio,
        discoveryRatio: discoveryRatio ?? this.discoveryRatio,
        maxLevel: maxLevel ?? this.maxLevel,
        maxActiveNew: maxActiveNew,
      );
}

const _levelRank = {'GS': 0, 'CP': 1, 'CE1': 2};

class SkillPick {
  final String skillId;
  final Bucket bucket;
  final int difficulty; // 1..3
  final String reason;
  const SkillPick(this.skillId, this.bucket, this.difficulty, this.reason);
}

class AdaptiveEngine {
  final Curriculum curriculum;
  final ContentBank bank;
  final LearnerModel model;
  EngineConfig config;

  AdaptiveEngine({
    required this.curriculum,
    required this.bank,
    required this.model,
    required this.config,
  });

  MasteryRules get rules => model.rules;

  List<String> get readingOrder => curriculum.normalizeReadingOrder(config.readingOrder);

  // ---------------------------------------------------------------- lecture

  /// Correspondances introduites (dans l'ordre réglé + celles déclarées connues).
  Set<String> introducedReading() {
    final order = readingOrder;
    final n = math.min(math.max(model.introducedReadingCount, 1), order.length);
    final out = <String>{...order.take(n)};
    for (final s in model.skills.values) {
      if (s.parentMarkedKnown && curriculum.skills[s.skillId]?.isReading == true) out.add(s.skillId);
    }
    return out;
  }

  /// Correspondances introduites mais pas encore suffisamment entraînées.
  /// Les voyelles du démarrage ([startupCount]) sont supposées connues en
  /// grande section : elles restent entraînées mais ne bloquent pas l'arrivée
  /// des premières consonnes (sinon aucune syllabe CV n'est lisible au départ).
  List<String> activeAcquisitions() => [
        for (final (i, id) in readingOrder.take(math.max(model.introducedReadingCount, 1)).indexed)
          if (i >= startupCount && !model.state(id).practiced(rules)) id,
      ];

  static const int startupCount = 6;

  /// Introduit de nouvelles correspondances quand les précédentes sont entraînées.
  /// Retourne les compétences nouvellement introduites.
  List<String> updateIntroductions() {
    final order = readingOrder;
    final added = <String>[];
    if (model.introducedReadingCount < 1) model.introducedReadingCount = 1;
    // Démarrage : les 6 premières (voyelles) sont introduites d'emblée car
    // l'enfant lit déjà des syllabes simples ; le parent peut affiner.
    if (model.introducedReadingCount < startupCount && model.history.isEmpty) {
      model.introducedReadingCount = math.min(startupCount, order.length);
    }
    var guard = 0;
    while (model.introducedReadingCount < order.length && guard++ < order.length) {
      // On saute les correspondances déclarées connues.
      final next = order[model.introducedReadingCount];
      if (model.state(next).parentMarkedKnown || config.disabledSkills.contains(next)) {
        model.introducedReadingCount++;
        continue;
      }
      if (activeAcquisitions().length >= config.maxActiveNew) break;
      if (!_levelAllowed(next)) break;
      model.introducedReadingCount++;
      model.state(next).introducedSession ??= model.currentSession;
      added.add(next);
    }
    return added;
  }

  bool _levelAllowed(String skillId) {
    final s = curriculum.skills[skillId];
    if (s == null) return false;
    return (_levelRank[s.level] ?? 0) <= (_levelRank[config.maxLevel] ?? 2);
  }

  /// Structures syllabiques accessibles selon les consonnes connues.
  Set<String> allowedStructures(Set<String> known) {
    final consonants = known.where((id) {
      final u = curriculum.units.values.where((u) => u.skill == id);
      return u.isNotEmpty && u.first.type == UnitType.consonant;
    }).length;
    final out = {'struct.cv'};
    if (consonants >= 3) out.add('struct.vc');
    if (consonants >= 6) out.add('struct.cvc');
    final stops = ['gpc.p', 'gpc.t', 'gpc.b', 'gpc.d', 'gpc.c', 'gpc.g', 'gpc.f', 'gpc.v'];
    if (known.contains('gpc.r') && known.contains('gpc.l') && stops.where(known.contains).length >= 2) {
      out.add('struct.ccv');
      if (out.contains('struct.cvc')) out.add('struct.ccvc');
    }
    return out;
  }

  Set<String> knownForDecoding() {
    final known = introducedReading();
    return {...known, ...allowedStructures(known)};
  }

  bool decodable(ReadingItem item, [Set<String>? known]) {
    final k = known ?? knownForDecoding();
    return item.requiredSkills.every(k.contains);
  }

  // ------------------------------------------------------------ autres domaines

  bool _prereqsOk(Skill s) {
    for (final p in s.prerequisites) {
      final ps = curriculum.skills[p];
      if (ps == null) continue;
      if (ps.isReading) {
        if (!introducedReading().contains(p)) return false;
      } else if (ps.kind == SkillKind.struct) {
        if (!knownForDecoding().contains(p)) return false;
      } else if (!model.state(p).practiced(rules)) {
        return false;
      }
    }
    return true;
  }

  /// Compétences accessibles (prérequis, niveau, domaines, réglages parent).
  List<Skill> unlockedSkills({Set<SkillKind>? kinds}) {
    final known = knownForDecoding();
    final out = <Skill>[];
    for (final s in curriculum.skills.values) {
      if (kinds != null && !kinds.contains(s.kind)) continue;
      if (config.disabledSkills.contains(s.id)) continue;
      if (!config.enabledDomains.contains(s.domain)) continue;
      if (!_levelAllowed(s.id)) continue;
      if (s.isReading) {
        if (!known.contains(s.id)) continue;
      } else if (s.kind == SkillKind.struct) {
        if (!known.contains(s.id)) continue;
      } else if (!_prereqsOk(s)) {
        continue;
      }
      out.add(s);
    }
    return out;
  }

  // -------------------------------------------------------------- sélection

  Bucket bucketOf(String skillId) {
    final st = model.state(skillId);
    if (st.reviewDue(model.currentSession) && st.practiced(rules)) return Bucket.revision;
    if (st.attempts == 0) return Bucket.decouverte;
    if (!st.practiced(rules) || st.struggling()) return Bucket.acquisition;
    return Bucket.revision;
  }

  int reviewsThisSession() => model.decisions
      .where((d) => d.session == model.currentSession && d.reason.startsWith('Révision'))
      .length;

  /// Difficulté 1..3 selon l'entraînement, ajustée par le réglage parent.
  int difficultyFor(String skillId) {
    final p = model.state(skillId).practice;
    final base = p < 0.4 ? 1 : (p < 0.75 ? 2 : 3);
    return (base + config.difficultyOffset).clamp(1, 3);
  }

  /// Compétences confondues avec [skillId] (pour choisir les distracteurs).
  List<String> confusionsOf(String skillId) {
    final out = <String, int>{};
    model.pairConfusions.forEach((pair, n) {
      final p = pair.split('|');
      if (p.contains(skillId)) {
        final other = p[0] == skillId ? p[1] : p[0];
        out[other] = n;
      }
    });
    final l = out.keys.toList()..sort((a, b) => out[b]!.compareTo(out[a]!));
    return l;
  }

  math.Random rngFor(String activityId) => math.Random(
      Object.hash(model.currentSession, model.history.length, model.decisions.length, activityId) & 0x7fffffff);

  /// Choisit la compétence à travailler parmi [candidates] (compatibles avec
  /// l'activité). Déterministe pour un état donné. Journalise la décision.
  SkillPick pick(String activityId, List<String> candidates, {bool log = true}) {
    if (candidates.isEmpty) {
      throw StateError('Aucune compétence disponible pour $activityId');
    }
    final rng = rngFor(activityId);
    final buckets = <Bucket, List<String>>{for (final b in Bucket.values) b: []};
    for (final id in candidates) {
      buckets[bucketOf(id)]!.add(id);
    }
    if (reviewsThisSession() >= rules.maxReviewsPerSession && buckets[Bucket.acquisition]!.isNotEmpty) {
      buckets[Bucket.revision]!.clear();
    }
    final ratios = {
      Bucket.acquisition: config.acquisitionRatio,
      Bucket.revision: config.revisionRatio,
      Bucket.decouverte: config.discoveryRatio,
    };
    final available = [for (final b in Bucket.values) if (buckets[b]!.isNotEmpty) b];
    final total = available.fold<double>(0, (s, b) => s + ratios[b]!);
    var r = rng.nextDouble() * total;
    var bucket = available.first;
    for (final b in available) {
      r -= ratios[b]!;
      if (r <= 0) {
        bucket = b;
        break;
      }
    }
    final pool = buckets[bucket]!;
    // Pondération : cibles du parent x3, difficultés et confusions x2,
    // compétence vue récemment /2 pour varier.
    final weights = <double>[];
    final lastSkills = model.history.reversed.take(8).expand((a) => a.skills).toSet();
    for (final id in pool) {
      final st = model.state(id);
      var w = 1.0;
      if (config.focusSkills.contains(id)) w *= 3;
      if (st.struggling()) w *= 2;
      if (st.confusions.values.fold<int>(0, (a, b) => a + b) >= 2) w *= 2;
      if (bucket == Bucket.acquisition && activeAcquisitions().contains(id)) w *= 1.5;
      if (lastSkills.contains(id)) w *= 0.5;
      weights.add(w);
    }
    final wsum = weights.fold<double>(0, (a, b) => a + b);
    var x = rng.nextDouble() * wsum;
    var chosen = pool.last;
    for (var i = 0; i < pool.length; i++) {
      x -= weights[i];
      if (x <= 0) {
        chosen = pool[i];
        break;
      }
    }
    final reason = explain(chosen, bucket);
    final pickResult = SkillPick(chosen, bucket, difficultyFor(chosen), reason);
    if (log) {
      model.addDecision(EngineDecision(DateTime.now(), model.currentSession, activityId, chosen, reason));
    }
    return pickResult;
  }

  String explain(String skillId, Bucket bucket) {
    final st = model.state(skillId);
    final label = curriculum.skills[skillId]?.label ?? skillId;
    final parts = <String>[];
    switch (bucket) {
      case Bucket.revision:
        parts.add('Révision de « $label » (étape ${st.reviewStage} de révision espacée)');
      case Bucket.acquisition:
        parts.add('« $label » en cours d’apprentissage (entraînement ${(st.practice * 100).round()} %)');
      case Bucket.decouverte:
        parts.add('Découverte de « $label »');
    }
    if (config.focusSkills.contains(skillId)) parts.add('ciblé par le parent');
    if (st.struggling()) parts.add('difficultés récentes');
    final conf = confusionsOf(skillId);
    if (conf.isNotEmpty) {
      final other = curriculum.skills[conf.first]?.label ?? conf.first;
      final n = model.pairConfusions[([skillId, conf.first]..sort()).join('|')] ?? 0;
      parts.add('confondu avec « $other » $n fois');
    }
    return parts.join(', ');
  }

  /// Recommandations de révision pour le parent (données réelles).
  List<String> recommendations() {
    final out = <String>[];
    final pairs = model.pairConfusions.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    for (final e in pairs.take(3)) {
      if (e.value < 2) continue;
      final p = e.key.split('|').map((id) => curriculum.skills[id]?.label ?? id).toList();
      out.add('Confusion fréquente entre « ${p[0]} » et « ${p[1]} » (${e.value} fois) : '
          'proposer des jeux d’écoute et des paires minimales.');
    }
    for (final s in model.skills.values) {
      if (s.struggling()) {
        out.add('« ${curriculum.skills[s.skillId]?.label ?? s.skillId} » : réussites récentes faibles, '
            'à retravailler avec aide.');
      }
    }
    final due = model.skills.values.where((s) => s.reviewDue(model.currentSession + 1)).length;
    if (due > 0) out.add('$due notion(s) à réviser lors de la prochaine séance (révision espacée).');
    final unvalidated = bank.words.where((w) => !bank.isEvaluative(w.id)).length;
    if (unvalidated > 0) {
      out.add('$unvalidated mots ne sont pas encore validés manuellement : '
          'ils ne comptent pas pour la maîtrise. Utilisez « Validation des contenus ».');
    }
    return out;
  }
}
