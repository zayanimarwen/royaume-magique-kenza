/// Synchronisation labiale par visèmes (formes de bouche).
///
/// Dix codes communs à tous les personnages :
/// - `X` repos / silence
/// - `M` lèvres fermées (m, b, p)
/// - `F` lèvre inférieure sous les dents (f, v)
/// - `A` grande ouverture (a, an, en)
/// - `E` mi-ouverte étirée (é, è, in)
/// - `I` étirée presque fermée (i, y)
/// - `O` arrondie ouverte (o, on, eu, e muet)
/// - `U` arrondie serrée, en avant (ou, u, w)
/// - `C` lèvres avancées en entonnoir (ch, j)
/// - `S` autres consonnes, dents presque jointes (t, d, s, l, r, k…)
///
/// Les clips embarqués ont une piste calculée hors ligne
/// (tools/audio/build_visemes.py : phonèmes de la voix + alignement sur le
/// fichier audio). La voix du téléphone n'a qu'une estimation à partir de
/// l'orthographe ([estimateFrench]).
library;

/// Codes valides.
const String visemeCodes = 'XMFAEIOUCS';

/// Ordre de repli quand un personnage n'a pas la forme demandée : clés
/// cherchées dans la table `visemes` du rig, de la plus précise à la plus
/// générale (les clés en minuscules sont celles des premiers rigs).
const Map<String, List<String>> visemeFallback = {
  'X': ['X', 'ferme'],
  'M': ['M', 'm', 'ferme'],
  'F': ['F', 'f', 'm', 'ferme'],
  'A': ['A', 'a'],
  'E': ['E', 'e', 'a'],
  'I': ['I', 'i', 'e', 'a'],
  'O': ['O', 'o', 'a'],
  'U': ['U', 'u', 'o', 'a'],
  'C': ['C', 'ch', 'u', 'o', 'a'],
  'S': ['S', 's', 'e', 'ferme'],
};

/// Piste horodatée : suite de (début en ms, code).
class VisemeTrack {
  VisemeTrack(this.starts, this.codes) : assert(starts.length == codes.length);

  /// Début de chaque segment, en millisecondes, croissant.
  final List<int> starts;
  final List<String> codes;

  bool get isEmpty => starts.isEmpty;

  /// Fin du dernier segment parlé (début du `X` final, sinon dernier début).
  int get end => starts.isEmpty ? 0 : starts.last;

  /// Lit le format compact « X0 S70 U273 S309 X441 ». Les jetons invalides
  /// sont ignorés.
  factory VisemeTrack.parse(String s) {
    final starts = <int>[];
    final codes = <String>[];
    for (final tok in s.split(' ')) {
      if (tok.length < 2) continue;
      final c = tok[0];
      if (!visemeCodes.contains(c)) continue;
      final ms = int.tryParse(tok.substring(1));
      if (ms == null || (starts.isNotEmpty && ms < starts.last)) continue;
      starts.add(ms);
      codes.add(c);
    }
    return VisemeTrack(starts, codes);
  }

  /// Code actif à l'instant [ms] (X avant le début et après la fin).
  String at(num ms) {
    if (starts.isEmpty || ms < starts.first) return 'X';
    var lo = 0, hi = starts.length - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (starts[mid] <= ms) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return codes[lo];
  }

  @override
  String toString() =>
      [for (var i = 0; i < starts.length; i++) '${codes[i]}${starts[i]}']
          .join(' ');
}

/// Piste estimée et position de chaque caractère du texte dans la piste
/// (pour se recaler sur les mots annoncés par la synthèse du téléphone).
class EstimatedTrack {
  EstimatedTrack(this.track, this.charMs);
  final VisemeTrack track;

  /// `charMs[i]` = instant (ms) où commence le caractère i du texte.
  final List<int> charMs;
}

const _vowelMs = 105, _consMs = 65, _spaceMs = 25, _pauseMs = 260;

bool _isVowelChar(String c) =>
    c.length == 1 && 'aàâäeéèêëiîïoôöuùûüyœæ'.contains(c);

/// Estimation des formes de bouche d'un texte français à partir de
/// l'orthographe (règles simples : digrammes, nasales, consonnes finales
/// muettes). Approximative par nature : sert uniquement à la voix du
/// téléphone, qui ne donne pas ses phonèmes.
EstimatedTrack estimateFrench(String text) {
  final s = text.toLowerCase();
  final starts = <int>[];
  final codes = <String>[];
  final charMs = List<int>.filled(s.length + 1, 0);
  var t = 0;

  void emit(String code, int dur) {
    if (codes.isNotEmpty && codes.last == code) {
      t += dur;
      return;
    }
    starts.add(t);
    codes.add(code);
    t += dur;
  }

  bool isLetter(String c) => RegExp(r'[a-zàâäéèêëîïôöùûüçœæ]').hasMatch(c);
  String at(int i) => i >= 0 && i < s.length ? s[i] : '';
  bool wordEndAfter(int i) => !isLetter(at(i));

  emit('X', 40);
  var i = 0;
  while (i < s.length) {
    charMs[i] = t;
    final c = s[i];
    final n = at(i + 1), n2 = at(i + 2);
    // Ponctuation et espaces.
    if (!isLetter(c)) {
      if (',.;:!?…—'.contains(c)) {
        emit('X', _pauseMs);
      } else if (c == ' ' || c == '-' || c == '\'' || c == '’') {
        t += _spaceMs;
      }
      i++;
      continue;
    }
    // « -es » final muet (« pommes »).
    if (c == 'e' && n == 's' && wordEndAfter(i + 2) && isLetter(at(i - 2))) {
      i += 2;
      continue;
    }
    // « -ts », « -ds », « -ps » finaux muets (« chats »).
    if ('tdpx'.contains(c) &&
        n == 's' &&
        wordEndAfter(i + 2) &&
        i > 0 &&
        isLetter(at(i - 1))) {
      i += 2;
      continue;
    }
    // Consonnes finales muettes (s, t, d, x, z, p) ; « e » final muet.
    if (wordEndAfter(i + 1) && i > 0 && isLetter(at(i - 1))) {
      if ('stdxzp'.contains(c)) {
        i++;
        continue;
      }
      // « e » final muet, sauf dans les mots courts (le, de, je…).
      if (c == 'e' && isLetter(at(i - 2))) {
        i++;
        continue;
      }
    }
    final two = c + n, three = c + n + n2;
    bool nasalAt(int k) {
      final m = at(k);
      if (m != 'n' && m != 'm') return false;
      final after = at(k + 1);
      return !(_isVowelChar(after) || after == 'n' || after == 'm');
    }

    // Trigrammes et digrammes.
    if (three == 'eau') {
      emit('O', _vowelMs);
      i += 3;
      continue;
    }
    if ((three == 'ain' || three == 'ein') && nasalAt(i + 2)) {
      emit('E', _vowelMs);
      i += 3;
      continue;
    }
    if (two == 'ou' || two == 'où' || two == 'oû') {
      emit('U', _vowelMs);
      i += 2;
      continue;
    }
    if (two == 'oi') {
      emit('U', _consMs);
      emit('A', _vowelMs);
      i += 2;
      continue;
    }
    if (two == 'au') {
      emit('O', _vowelMs);
      i += 2;
      continue;
    }
    if (two == 'ai' || two == 'ei') {
      emit('E', _vowelMs);
      i += 2;
      continue;
    }
    if (two == 'eu' || two == 'œu') {
      emit('O', _vowelMs);
      i += 2;
      continue;
    }
    if (two == 'ch') {
      emit('C', _consMs + 20);
      i += 2;
      continue;
    }
    if (two == 'ph') {
      emit('F', _consMs + 10);
      i += 2;
      continue;
    }
    if (two == 'qu' || two == 'gu' && _isVowelChar(n2)) {
      emit('S', _consMs);
      i += 2;
      continue;
    }
    if (two == 'gn') {
      emit('S', _consMs);
      i += 2;
      continue;
    }
    if ('aeoiuy'.contains(c) && nasalAt(i + 1)) {
      // an/am/en/em → A ; on/om → O ; in/im/un/um/yn → E.
      emit(switch (c) {
        'a' || 'e' => 'A',
        'o' => 'O',
        _ => 'E',
      }, _vowelMs + 15);
      i += 2;
      continue;
    }
    // Lettres seules.
    final String code;
    var dur = _consMs;
    switch (c) {
      case 'a' || 'à' || 'â' || 'ä':
        code = 'A';
        dur = _vowelMs;
      case 'é' || 'è' || 'ê' || 'ë':
        code = 'E';
        dur = _vowelMs;
      case 'e':
        // « e » devant deux consonnes ou une finale prononcée : è ; sinon
        // e muet/caduc, arrondi.
        final closed =
            !_isVowelChar(n) &&
            n.isNotEmpty &&
            isLetter(n) &&
            (!_isVowelChar(n2) && isLetter(n2) || wordEndAfter(i + 2));
        code = closed ? 'E' : 'O';
        dur = closed ? _vowelMs : 70;
      case 'i' || 'î' || 'ï' || 'y':
        code = 'I';
        dur = _vowelMs;
      case 'o' || 'ô' || 'ö':
        code = 'O';
        dur = _vowelMs;
      case 'u' || 'ù' || 'û' || 'ü':
        code = 'U';
        dur = _vowelMs;
      case 'œ' || 'æ':
        code = 'E';
        dur = _vowelMs;
      case 'm' || 'b' || 'p':
        code = 'M';
        dur = _consMs + 10;
      case 'f' || 'v':
        code = 'F';
        dur = _consMs + 10;
      case 'j':
        code = 'C';
        dur = _consMs + 10;
      case 'g' when 'eéèêiîy'.contains(n) && n.isNotEmpty:
        code = 'C';
        dur = _consMs + 10;
      case 'h':
        i++;
        continue;
      case 'w':
        code = 'U';
      default:
        code = 'S';
    }
    emit(code, dur);
    i++;
  }
  charMs[s.length] = t;
  // Caractères absorbés par un digramme : même instant que le précédent.
  for (var k = 1; k < charMs.length; k++) {
    if (charMs[k] < charMs[k - 1]) charMs[k] = charMs[k - 1];
  }
  emit('X', 0);
  return EstimatedTrack(VisemeTrack(starts, codes), charMs);
}

/// Mémoire du changement de forme, pour un fondu court entre deux bouches.
class MouthBlend {
  /// Par défaut : coupe franche d'une forme à l'autre, comme en animation 2D
  /// classique. Un fondu superpose deux bouches (une lèvre fantôme sur le
  /// menton) : signalé par Marwen sur la V6, images 46 et 48.
  MouthBlend({this.fade = 0});

  /// Durée du fondu, en secondes (0 = coupe franche).
  final double fade;
  String _cur = '';
  String _prev = '';
  double _since = -1e9;

  String get current => _cur;
  String get previous => _prev;

  /// Met à jour avec le code du moment [t] (secondes) ; renvoie la part de
  /// la nouvelle forme (0..1).
  double update(String code, double t) {
    if (code != _cur) {
      _prev = _cur;
      _cur = code;
      // Le changement a eu lieu entre deux images : la nouvelle forme est
      // déjà un peu visible dès la première.
      _since = t - fade * 0.35;
    }
    if (fade <= 0) return 1;
    final a = (t - _since) / fade;
    return a < 0 ? 0 : (a > 1 ? 1 : a);
  }
}

