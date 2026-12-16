/// Répliques de Luna : choix déterministe selon le contexte, sans répétition
/// immédiate, variables remplies uniquement avec des valeurs réelles.
library;

class DialogueEngine {
  final Map<String, List<String>> lines;
  String childName;
  String companionName;
  final Map<String, int> _cursor = {};
  final Map<String, String> _last = {};

  DialogueEngine(this.lines, {required this.childName, required this.companionName});

  bool has(String context) => (lines[context] ?? const []).isNotEmpty;

  /// Réplique pour [context]. Les répliques contenant une variable absente de
  /// [vars] (hors {name}/{companion}) sont ignorées : jamais de valeur inventée.
  String? line(String context, {Map<String, Object> vars = const {}}) {
    final all = lines[context] ?? const [];
    final usable = all.where((l) {
      for (final m in RegExp(r'\{(\w+)\}').allMatches(l)) {
        final v = m.group(1)!;
        if (v == 'name' || v == 'companion') continue;
        if (!vars.containsKey(v)) return false;
      }
      return true;
    }).toList();
    if (usable.isEmpty) return null;
    var i = (_cursor[context] ?? (context.hashCode & 0xff)) % usable.length;
    if (usable.length > 1 && usable[i] == _last[context]) i = (i + 1) % usable.length;
    _cursor[context] = i + 1 + (usable.length > 3 ? (i % 2) : 0);
    final raw = usable[i];
    _last[context] = raw;
    return fill(raw, vars);
  }

  String fill(String raw, [Map<String, Object> vars = const {}]) {
    var out = raw.replaceAll('{name}', childName).replaceAll('{companion}', companionName);
    vars.forEach((k, v) => out = out.replaceAll('{$k}', '$v'));
    return out;
  }

  /// Accueil selon l'heure et l'historique.
  String? welcome(DateTime now, {required bool firstTime, required bool returning}) {
    if (firstTime) return line('welcome_first');
    if (returning && has('welcome_back') && now.millisecond % 2 == 0) return line('welcome_back');
    final h = now.hour;
    if (h < 12) return line('welcome_morning');
    if (h < 18) return line('welcome_afternoon');
    return line('welcome_evening');
  }
}
