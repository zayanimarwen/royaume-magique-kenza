/// Découpage d'une phrase générée par les jeux en morceaux enregistrables.
///
/// Les jeux fabriquent leurs consignes à la volée (« Combien font 4 + 1 ? »,
/// « « la » et « lo » sont différents. », « Lis une syllabe à la fois :
/// pa – ra – pluie. »). Quand la phrase entière n'est pas enregistrée,
/// l'application l'assemble à partir de morceaux :
/// - les passages entre guillemets (syllabes, mots) : clip du mot ou de la
///   syllabe, dans la voix de Luna ou la voix de référence ;
/// - les nombres : clip du nombre seul ;
/// - les syllabes détachées (« pa – ra – pluie ») et les lettres épelées
///   (« s’écrit r o s e ») : voix de référence seulement, la seule qui
///   prononce les syllabes à partir de l'API phonétique ;
/// - le texte fixe entre les deux : clip du fragment.
///
/// Le même découpage sert à l'inventaire des phrases à enregistrer
/// (test_render/speech_inventory_test.dart) : il doit rester identique des
/// deux côtés.
library;

enum PieceKind { text, quoted, number, spelled }

class SpeechPiece {
  final PieceKind kind;
  final String text;
  const SpeechPiece(this.kind, this.text);

  @override
  String toString() => '${kind.name}:$text';
}

// 1 guillemets, 2 nombre, 3 syllabes détachées par des tirets, 4 lettres épelées.
final _piecesRe = RegExp(r'«\s*([^»]*?)\s*»|(\d+)|([^\s:,.;!?–«»]+(?: – [^\s:,.;!?–«»]+)+)|(?<=écrit )((?:[^\s.,]{1,3} )+[^\s.,]{1,3})(?=[.,!?]|$)');
// Suite de syllabes isolées dites l'une après l'autre (« chu. chu. »).
final _syllableRun = RegExp(r'^(?:[^\s.,!?]{1,4}[.,!?] ?){2,}$');
final _letters = RegExp(r'[A-Za-zÀ-ÖØ-öø-ÿœŒæÆ]');

/// Symboles des calculs dits en toutes lettres.
String speechSymbols(String s) => s
    .replaceAll(' + ', ' plus ')
    .replaceAll(' − ', ' moins ')
    .replaceAll(' - ', ' moins ')
    .replaceAll(' × ', ' fois ')
    .replaceAll(' = ', ' égale ');

/// Vrai si [text] entier est une suite de syllabes ou de lettres isolées :
/// à dire avec la voix de référence.
bool isSpelledSpeech(String text) {
  final t = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (_syllableRun.hasMatch(t)) return true;
  final p = splitSpeech(t);
  return p.length == 1 && p.first.kind == PieceKind.spelled;
}

/// Morceaux de [text], dans l'ordre. Les fragments sans lettre (ponctuation
/// seule) sont omis. Liste vide si la phrase n'a ni guillemets, ni nombre, ni
/// syllabes détachées : elle ne peut pas être assemblée.
List<SpeechPiece> splitSpeech(String text) {
  final t = speechSymbols(text);
  if (!_piecesRe.hasMatch(t)) return const [];
  final out = <SpeechPiece>[];
  void fixed(String s) {
    final f = s.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (f.isNotEmpty && _letters.hasMatch(f)) out.add(SpeechPiece(PieceKind.text, f));
  }

  var last = 0;
  for (final m in _piecesRe.allMatches(t)) {
    fixed(t.substring(last, m.start));
    if (m.group(1) != null) {
      final q = m.group(1)!.trim();
      if (q.isNotEmpty) out.add(SpeechPiece(PieceKind.quoted, q));
    } else if (m.group(2) != null) {
      out.add(SpeechPiece(PieceKind.number, m.group(2)!));
    } else {
      out.add(SpeechPiece(PieceKind.spelled, (m.group(3) ?? m.group(4))!.trim()));
    }
    last = m.end;
  }
  fixed(t.substring(last));
  return out;
}
