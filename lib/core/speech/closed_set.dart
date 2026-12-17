/// Interprétation à ensemble fermé d'une transcription vocale.
///
/// La reconnaissance vocale n'est JAMAIS utilisée pour noter la lecture :
/// elle ne sert qu'aux commandes, aux nombres et aux choix parmi quelques
/// réponses affichées. Une transcription incertaine renvoie `null` et
/// l'enfant est invitée à réessayer ou à toucher l'écran, sans pénalité.
library;

enum VoiceCommand { repete, encore, indice, aide, jeNeSaisPas, oui, non, pause, suivant, recommencer }

const voiceCommandPhrases = <VoiceCommand, List<String>>{
  VoiceCommand.repete: ['repete', 'repeter', 'tu peux repeter', 'redis', 're dis'],
  VoiceCommand.encore: ['encore', 'encore une fois'],
  VoiceCommand.indice: ['indice', 'un indice', 'donne moi un indice'],
  VoiceCommand.aide: ['aide moi', 'aide', 'au secours', 'aidez moi'],
  VoiceCommand.jeNeSaisPas: ['je ne sais pas', 'je sais pas', 'sais pas', 'chais pas'],
  VoiceCommand.oui: ['oui', 'ouais', 'd accord', 'ok'],
  VoiceCommand.non: ['non', 'nan'],
  VoiceCommand.pause: ['pause', 'stop', 'arrete', 'on arrete'],
  VoiceCommand.suivant: ['suivant', 'la suite', 'apres', 'on continue', 'continue'],
  VoiceCommand.recommencer: ['recommencer', 'recommence', 'on recommence'],
};

const _numberWords = <String, int>{
  'zero': 0,
  'un': 1,
  'une': 1,
  'deux': 2,
  'trois': 3,
  'quatre': 4,
  'cinq': 5,
  'six': 6,
  'sept': 7,
  'huit': 8,
  'neuf': 9,
  'dix': 10,
  'onze': 11,
  'douze': 12,
  'treize': 13,
  'quatorze': 14,
  'quinze': 15,
  'seize': 16,
  'dix sept': 17,
  'dix huit': 18,
  'dix neuf': 19,
  'vingt': 20,
};

String normalizeTranscript(String s) {
  const from = 'àâäáãéèêëíìîïóòôöõúùûüçñœæ';
  const to = 'aaaaaeeeeiiiiooooouuuucnoa';
  final lower = s.toLowerCase();
  final b = StringBuffer();
  for (final ch in lower.split('')) {
    final i = from.indexOf(ch);
    b.write(i >= 0 ? to[i] : ch);
  }
  return b.toString().replaceAll(RegExp(r"[^a-z0-9 ]"), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Nombre entendu (chiffres ou mots), ou null.
int? parseNumber(String transcript) {
  final t = normalizeTranscript(transcript);
  final digits = RegExp(r'\b(\d{1,3})\b').firstMatch(t);
  if (digits != null) return int.parse(digits.group(1)!);
  // Plus long d'abord (« dix sept » avant « dix »).
  final keys = _numberWords.keys.toList()..sort((a, b) => b.length.compareTo(a.length));
  for (final k in keys) {
    if (RegExp('\\b$k\\b').hasMatch(t)) return _numberWords[k];
  }
  return null;
}

VoiceCommand? parseCommand(String transcript) {
  final t = normalizeTranscript(transcript);
  // Les plus longues expressions d'abord (« je ne sais pas » contient « pas »).
  final entries = [
    for (final e in voiceCommandPhrases.entries)
      for (final p in e.value) (p, e.key),
  ]..sort((a, b) => b.$1.length.compareTo(a.$1.length));
  for (final (p, c) in entries) {
    if (t == p || RegExp('\\b$p\\b').hasMatch(t)) return c;
  }
  return null;
}

/// Choix parmi des libellés affichés : correspondance exacte d'un libellé
/// complet (normalisé). Ambiguïté (deux libellés trouvés) = incertain.
int? matchChoice(String transcript, List<String> labels) {
  final t = normalizeTranscript(transcript);
  if (t.isEmpty) return null;
  final hits = <int>[];
  for (var i = 0; i < labels.length; i++) {
    final l = normalizeTranscript(labels[i]);
    if (l.isEmpty) continue;
    if (t == l || RegExp('\\b${RegExp.escape(l)}\\b').hasMatch(t)) hits.add(i);
  }
  if (hits.length == 1) return hits.first;
  // Nombre affiché comme libellé.
  final n = parseNumber(t);
  if (n != null) {
    final idx = [
      for (var i = 0; i < labels.length; i++)
        if (labels[i].trim() == '$n') i,
    ];
    if (idx.length == 1) return idx.first;
  }
  return null;
}
