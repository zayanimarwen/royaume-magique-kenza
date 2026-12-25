/// Gestionnaire audio centralisé : voix (clips pré-générés ou synthèse du
/// système), musique et effets, avec file d'attente, priorité, baisse de la
/// musique pendant la parole et arrêt immédiat.
library;

import 'dart:async';
import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'lipsync.dart';
import 'speech_pieces.dart';

import 'package:flutter_tts/flutter_tts.dart';

import '../settings/settings.dart';

/// Voix embarquée décrite dans assets/audio/tts/voices.json.
class VoiceInfo {
  final String id;
  final String label;
  final String license;
  final bool reference;
  const VoiceInfo(this.id, this.label, this.license, this.reference);
}

/// Normalisation identique à tools/audio/render_tts.py (le texte des JSON est
/// déjà en NFC) : espaces fusionnés et rognés.
String normalizeSpeech(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();

String _sha16(String s) => sha1.convert(utf8.encode(s)).toString().substring(0, 16);

String textKey(String text) => _sha16(normalizeSpeech(text));
String ipaKey(String ipa, [String? example]) =>
    'ph_${_sha16('ipa:${normalizeSpeech(ipa)}${example == null ? '' : '|ex:${normalizeSpeech(example)}'}')}';
String emphasisKey(String skill, String spokenWord) => 'em_${_sha16('emph:$skill:${normalizeSpeech(spokenWord)}')}';

class AudioManager {
  AudioSettings _settings;
  AudioSettings get settings => _settings;

  late final AudioPlayer _voice = AudioPlayer(playerId: 'voice');
  late final AudioPlayer _music = AudioPlayer(playerId: 'music');
  late final List<AudioPlayer> _sfx = List.generate(3, (i) => AudioPlayer(playerId: 'sfx$i'));
  int _sfxNext = 0;
  late final FlutterTts _tts = FlutterTts();

  /// Vrai quand Luna parle (pour l'animation de la bouche).
  final ValueNotifier<bool> speaking = ValueNotifier(false);

  /// Volume de la voix en cours (0..1), pour ouvrir la bouche des
  /// personnages au rythme de la parole ; -1 quand il n'est pas connu
  /// (voix du téléphone, enregistrement du parent) : la bouche bouge alors
  /// selon un motif régulier. Suit le volume, pas les sons prononcés.
  static final ValueNotifier<double> voiceLevel = ValueNotifier(-1);

  /// Forme de bouche de la voix en cours (code de visème, voir
  /// lipsync.dart) ; '' quand aucune piste phonétique n'est disponible
  /// (enregistrement du parent) : on retombe alors sur [voiceLevel].
  static final ValueNotifier<String> viseme = ValueNotifier('');

  /// Avance de la bouche sur le son (ms) : l'œil perçoit un léger retard de
  /// l'image comme une désynchronisation, une avance de 30 à 50 ms non.
  static const int visemeLeadMs = 40;

  /// Enveloppes par voix (`envelopes.json`, un chiffre 0..9 par tranche).
  final Map<String, Future<Map<String, String>>> _envelopes = {};
  int _envStepMs = 40;
  Timer? _levelTimer;

  /// Pistes de visèmes par voix (`visemes.json`).
  final Map<String, Future<Map<String, String>>> _visemeFiles = {};
  Timer? _mouthTimer;
  int _mouthGen = 0;

  /// Synthèse du téléphone : piste estimée et horloge recalée sur les mots.
  EstimatedTrack? _ttsTrack;
  final Stopwatch _ttsClock = Stopwatch();
  int _ttsBaseMs = 0;

  /// Dernière consigne (bouton « réécouter »).
  List<String> lastInstruction = const [];

  final Map<String, Set<String>> _manifests = {};

  /// Voix des personnages des scènes (`assets/audio/cast/cast.json`) :
  /// répliques enregistrées par personnage, et hauteur de la voix du
  /// téléphone en repli.
  final Map<String, Set<String>> _castClips = {};
  final Map<String, double> _castPitch = {};
  final Map<String, double> _castRate = {};
  final List<VoiceInfo> voices = [];
  Map<String, String> pronunciations = {'Kenza': 'Kénza'};

  /// Résout `§phoneme:skill` etc. (fourni par l'application : accès au référentiel).
  String? Function(String skillId)? ipaOfSkill;
  String? Function(String skillId)? exampleOfSkill;

  /// Audio personnalisé par le parent (base64) pour un texte donné.
  String? Function(String text)? customAudioFor;

  int _generation = 0;
  String? _musicTrack;
  bool _ttsReady = false;
  List<Map<String, String>> systemVoices = [];

  AudioManager(this._settings, {this.silent = false});

  /// Mode muet (tests, plateformes sans audio) : aucun appel aux greffons.
  final bool silent;

  Future<void> init() async {
    try {
      final idx = jsonDecode(await rootBundle.loadString('assets/audio/tts/voices.json')) as List;
      for (final v in idx) {
        final m = v as Map<String, dynamic>;
        voices.add(
          VoiceInfo(
            m['id'] as String,
            m['label'] as String,
            (m['license'] ?? '') as String,
            (m['reference'] ?? false) as bool,
          ),
        );
      }
      for (final v in voices) {
        try {
          final man =
              jsonDecode(await rootBundle.loadString('assets/audio/tts/${v.id}/manifest.json')) as Map<String, dynamic>;
          _manifests[v.id] = (man['entries'] as Map<String, dynamic>).keys.toSet();
        } catch (e) {
          debugPrint('Manifeste audio absent pour ${v.id}: $e');
        }
      }
    } catch (e) {
      debugPrint('Index des voix absent: $e');
    }
    await _loadCast();
    try {
      await _music.setReleaseMode(ReleaseMode.loop);
      await _voice.setReleaseMode(ReleaseMode.stop);
      final ctx = AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build();
      await AudioPlayer.global.setAudioContext(ctx);
    } catch (_) {}
    await _initTts();
  }

  Future<void> _loadCast() async {
    try {
      final j = jsonDecode(await rootBundle.loadString('assets/audio/cast/cast.json')) as Map<String, dynamic>;
      ((j['personnages'] ?? const {}) as Map).forEach((who, v) {
        if (v is! Map) return;
        _castPitch['$who'] = (v['pitch'] as num?)?.toDouble() ?? 1.0;
        _castRate['$who'] = (v['rate'] as num?)?.toDouble() ?? 1.0;
      });
      ((j['fichiers'] ?? const {}) as Map).forEach((who, keys) {
        if (keys is List) _castClips['$who'] = {for (final k in keys) '$k'};
      });
    } catch (e) {
      debugPrint('Voix des personnages absentes: $e');
    }
  }

  /// Fichier de la réplique [text] dite par [who], ou null.
  String? castAsset(String who, String text) {
    final key = textKey(speakForm(text));
    return (_castClips[who]?.contains(key) ?? false) ? 'audio/cast/$who/$key.mp3' : null;
  }

  /// Réplique d'un personnage de scène (kenza, zakaria, luna, narrateur).
  /// Ordre : voix propre du personnage ; pour Luna et le narrateur, la voix
  /// choisie par le parent ; sinon la voix du téléphone, à la hauteur du
  /// personnage (Kenza n'emprunte jamais la voix de Luna).
  Future<void> sayAs(String who, String text) async {
    if (silent) return;
    final gen = ++_generation;
    await _voice.stop();
    if (_ttsReady) await _tts.stop();
    if (!_settings.masterOn || !_settings.voiceOn) {
      speaking.value = false;
      return;
    }
    _setSpeaking(true);
    try {
      final own = castAsset(who, text);
      if (own != null) {
        final track = await _visemesFor(own);
        await _playAndWait(
          AssetSource(own),
          gen,
          envelope: track == null ? await _envelopeFor(own) : null,
          track: track,
        );
        return;
      }
      if (who == 'luna') {
        await _speakOne(text, gen);
        return;
      }
      if (who == 'narrateur') {
        // Le narrateur a sa propre voix, jamais celle de Luna.
        final asset = narratorAsset(text);
        if (asset != null) {
          final track = await _visemesFor(asset);
          await _playAndWait(
            AssetSource(asset),
            gen,
            envelope: track == null ? await _envelopeFor(asset) : null,
            track: track,
          );
          return;
        }
      }
      final spoken = speakForm(text);
      if (spoken.isEmpty || !_ttsReady) return;
      try {
        await _tts.setPitch(_castPitch[who] ?? 1.08);
        _startTtsMouth(spoken);
        await _tts.speak(spoken);
      } catch (_) {
      } finally {
        _stopMouth();
        try {
          await _tts.setPitch(1.08);
        } catch (_) {}
      }
    } finally {
      if (gen == _generation) _setSpeaking(false);
    }
  }

  Future<void> _initTts() async {
    try {
      await _tts.awaitSpeakCompletion(true);
      await _tts.setLanguage('fr-FR');
      final vs = await _tts.getVoices;
      if (vs is List) {
        systemVoices = [
          for (final v in vs)
            if (v is Map && '${v['locale']}'.toLowerCase().startsWith('fr'))
              {'name': '${v['name']}', 'locale': '${v['locale']}'},
        ];
      }
      _tts.setStartHandler(() {
        _ttsBaseMs = 0;
        _ttsClock
          ..reset()
          ..start();
      });
      // Chaque mot annoncé recale l'horloge de la piste estimée.
      _tts.setProgressHandler((text, start, end, word) {
        final est = _ttsTrack;
        if (est == null || start < 0 || start >= est.charMs.length) return;
        _ttsBaseMs = est.charMs[start];
        _ttsClock
          ..reset()
          ..start();
      });
      _ttsReady = true;
      await _applyTts();
    } catch (e) {
      debugPrint('Synthèse vocale du système indisponible: $e');
    }
  }

  Future<void> _applyTts() async {
    if (!_ttsReady) return;
    try {
      // Android : 0.5 = débit normal ; web : 1.0 = normal.
      final base = kIsWeb ? 1.0 : 0.5;
      await _tts.setSpeechRate(base * _settings.speechRate * 0.92);
      await _tts.setVolume(_voiceVol());
      await _tts.setPitch(1.08);
      final name = _settings.systemVoiceName;
      if (name != null) {
        final v = systemVoices.where((v) => v['name'] == name).firstOrNull;
        if (v != null) await _tts.setVoice(v);
      }
    } catch (_) {}
  }

  bool get hasSystemTts => _ttsReady;
  bool hasClip(String key) => _manifests.values.any((m) => m.contains(key));
  int clipCount(String voice) => _manifests[voice]?.length ?? 0;

  double _voiceVol() => _settings.masterOn ? (_settings.masterVolume * _settings.voiceVolume).clamp(0.0, 1.0) : 0;
  double _musicVol({bool ducked = false}) => _settings.masterOn && _settings.musicOn
      ? (_settings.masterVolume * _settings.musicVolume * (ducked ? 0.35 : 1)).clamp(0.0, 1.0)
      : 0;
  double _sfxVol() =>
      _settings.masterOn && _settings.sfxOn ? (_settings.masterVolume * _settings.sfxVolume).clamp(0.0, 1.0) : 0;

  Future<void> applySettings(AudioSettings s) async {
    if (silent) {
      _settings = s;
      return;
    }

    final wasVoice = _settings.voiceOn && _settings.masterOn;
    _settings = s;
    if (!s.masterOn || !s.voiceOn) {
      if (wasVoice) await stopVoice();
    }
    if (!s.masterOn || !s.musicOn) {
      await _music.pause();
    } else if (_musicTrack != null) {
      await _music.setVolume(_musicVol(ducked: speaking.value));
      if (_music.state != PlayerState.playing) await _playMusic(_musicTrack!);
    }
    await _voice.setVolume(_voiceVol());
    await _voice.setPlaybackRate(s.speechRate);
    await _applyTts();
  }

  String speakForm(String text) {
    var out = text;
    pronunciations.forEach((written, spoken) {
      out = out.replaceAllMapped(
        RegExp('\\b${RegExp.escape(written)}\\b', caseSensitive: false),
        (m) => m.group(0)![0] == m.group(0)![0].toUpperCase() ? spoken : spoken.toLowerCase(),
      );
    });
    return out;
  }

  /// Texte lisible pour un segment spécial (pour la synthèse du système).
  String _fallbackText(String seg) {
    if (seg.startsWith('§phoneme:') || seg.startsWith('§phonemeex:')) {
      final skill = seg.substring(seg.indexOf(':') + 1);
      final ex = exampleOfSkill?.call(skill);
      return ex == null ? '' : 'comme dans $ex';
    }
    if (seg.startsWith('§ipa:')) return seg.substring(seg.indexOf('|') + 1);
    if (seg.startsWith('§emph:')) return seg.split(':').skip(2).join(':');
    return seg;
  }

  /// Voix du narrateur des scènes : Tom (voix masculine posée), ou Pierre
  /// si le parent a déjà choisi Tom pour Luna.
  static String narratorVoiceFor(String lunaVoice) => lunaVoice == 'tom' ? 'pierre' : 'tom';

  /// Réplique du narrateur dans sa voix, sans repli sur une autre voix
  /// embarquée (elle pourrait être celle de Luna) : sinon, la voix du téléphone.
  String? narratorAsset(String text) {
    if (_settings.voiceId == 'system') return null;
    final voice = narratorVoiceFor(_settings.voiceId);
    final key = textKey(speakForm(text));
    return (_manifests[voice]?.contains(key) ?? false) ? 'audio/tts/$voice/$key.mp3' : null;
  }

  /// Fichier d'asset pour un segment, ou null.
  String? resolveAsset(String seg) {
    final voice = _settings.voiceId;
    String? find(String key, {bool referenceOnly = false}) {
      if (!referenceOnly && voice != 'system' && (_manifests[voice]?.contains(key) ?? false)) {
        return 'audio/tts/$voice/$key.mp3';
      }
      for (final v in voices.where((v) => v.reference)) {
        if (_manifests[v.id]?.contains(key) ?? false) return 'audio/tts/${v.id}/$key.mp3';
      }
      return null;
    }

    if (seg.startsWith('§phoneme:')) {
      final ipa = ipaOfSkill?.call(seg.substring(9));
      return ipa == null || ipa.isEmpty ? null : find(ipaKey(ipa), referenceOnly: true);
    }
    if (seg.startsWith('§phonemeex:')) {
      final skill = seg.substring(11);
      final ipa = ipaOfSkill?.call(skill);
      final ex = exampleOfSkill?.call(skill);
      return ipa == null || ex == null ? null : find(ipaKey(ipa, ex), referenceOnly: true);
    }
    if (seg.startsWith('§ipa:')) {
      final ipa = seg.substring(5, seg.indexOf('|'));
      return find(ipaKey(ipa), referenceOnly: true);
    }
    if (seg.startsWith('§emph:')) {
      final parts = seg.split(':');
      final skill = parts[1];
      final word = parts.skip(2).join(':');
      return find(emphasisKey(skill, speakForm(word)), referenceOnly: true) ?? find(textKey(speakForm(word)));
    }
    return find(textKey(speakForm(seg)));
  }

  /// Phrase fabriquée par un jeu et absente des enregistrements (« Combien
  /// font 12 + 7 ? », « « la » et « lo » sont différents. ») : suite de clips
  /// enregistrés (texte fixe et nombres dans la voix choisie, syllabes et mots
  /// entre guillemets dans la voix choisie ou la voix de référence, syllabes
  /// détachées et lettres épelées dans la voix de référence), ou null
  /// s'il manque un morceau (la voix du téléphone prend alors la phrase entière).
  List<String>? composeAssets(String text) {
    final voice = _settings.voiceId;
    final own = _manifests[voice];
    if (voice == 'system' || own == null) return null;
    final pieces = splitSpeech(speakForm(text));
    if (pieces.isEmpty) return null;
    final out = <String>[];
    for (final p in pieces) {
      final key = textKey(p.text);
      String? a;
      if (p.kind != PieceKind.spelled && own.contains(key)) {
        a = 'audio/tts/$voice/$key.mp3';
      } else if (p.kind == PieceKind.quoted || p.kind == PieceKind.spelled) {
        for (final v in voices.where((v) => v.reference)) {
          if (_manifests[v.id]?.contains(key) ?? false) {
            a = 'audio/tts/${v.id}/$key.mp3';
            break;
          }
        }
      }
      if (a == null) return null;
      out.add(a);
    }
    return out;
  }

  /// Parle une suite de segments, en interrompant toute parole en cours.
  /// [instruction] : mémorisée pour « réécouter ».
  Future<void> say(List<String> segments, {bool instruction = false}) async {
    if (silent) {
      if (instruction) lastInstruction = segments;
      return;
    }

    if (instruction) lastInstruction = segments;
    final gen = ++_generation;
    await _voice.stop();
    if (_ttsReady) await _tts.stop();
    if (!_settings.masterOn || !_settings.voiceOn) {
      speaking.value = false;
      return;
    }
    _setSpeaking(true);
    try {
      for (final seg in segments) {
        if (gen != _generation) return;
        if (seg.trim().isEmpty) continue;
        if (seg.startsWith('§pause:')) {
          await Future.delayed(Duration(milliseconds: int.tryParse(seg.substring(7)) ?? 300));
          continue;
        }
        await _speakOne(seg, gen);
      }
    } finally {
      if (gen == _generation) _setSpeaking(false);
    }
  }

  Future<void> sayOne(String text, {bool instruction = false}) => say([text], instruction: instruction);

  Future<void> repeatInstruction() => say(lastInstruction);

  Future<void> _speakOne(String seg, int gen) async {
    final custom = customAudioFor?.call(seg.startsWith('§') ? _fallbackText(seg) : seg);
    if (custom != null) {
      await _playAndWait(BytesSource(base64Decode(custom)), gen);
      return;
    }
    final asset = _settings.voiceId == 'system' && !seg.startsWith('§') ? null : resolveAsset(seg);
    if (asset != null) {
      final track = await _visemesFor(asset);
      await _playAndWait(
        AssetSource(asset),
        gen,
        envelope: track == null ? await _envelopeFor(asset) : null,
        track: track,
      );
      return;
    }
    if (!seg.startsWith('§') && _settings.voiceId != 'system') {
      final parts = composeAssets(seg);
      if (parts != null) {
        for (final a in parts) {
          if (gen != _generation) return;
          final track = await _visemesFor(a);
          await _playAndWait(
            AssetSource(a),
            gen,
            envelope: track == null ? await _envelopeFor(a) : null,
            track: track,
          );
        }
        return;
      }
    }
    final text = speakForm(_fallbackText(seg));
    if (text.isEmpty || !_ttsReady) return;
    try {
      _startTtsMouth(text);
      await _tts.speak(text);
    } catch (_) {
    } finally {
      _stopMouth();
    }
  }

  /// Piste de visèmes d'un fichier `audio/tts/<voix>/<clé>.mp3`, ou null.
  Future<VisemeTrack?> _visemesFor(String asset) async {
    final parts = asset.split('/');
    if (parts.length != 4) return null;
    final voice = '${parts[1]}/${parts[2]}';
    final key = parts[3].replaceAll('.mp3', '');
    final all = await _visemeFiles.putIfAbsent(voice, () async {
      try {
        final j = jsonDecode(await rootBundle.loadString('assets/audio/$voice/visemes.json'));
        return (j['v'] as Map).cast<String, String>();
      } catch (_) {
        return const <String, String>{};
      }
    });
    final raw = all[key];
    if (raw == null) return null;
    final t = VisemeTrack.parse(raw);
    return t.isEmpty ? null : t;
  }

  /// Bouche pilotée par la position réelle du lecteur : interpolation par
  /// chronomètre entre deux lectures de position (toutes les 200 ms).
  void _startMouth(VisemeTrack track) {
    _stopMouth();
    final gen = ++_mouthGen;
    final rate = _settings.speechRate <= 0 ? 1.0 : _settings.speechRate;
    final clock = Stopwatch()..start();
    var base = 0;
    var ticks = 0;
    viseme.value = 'X';
    _mouthTimer = Timer.periodic(const Duration(milliseconds: 20), (_) {
      final pos = base + clock.elapsedMilliseconds * rate + visemeLeadMs;
      viseme.value = track.at(pos);
      if (++ticks % 10 == 0) {
        _voice.getCurrentPosition().then((p) {
          if (gen != _mouthGen || p == null || p.inMilliseconds <= 0) return;
          base = p.inMilliseconds;
          clock
            ..reset()
            ..start();
        }, onError: (_) {});
      }
    });
  }

  /// Bouche de la synthèse du téléphone : piste estimée depuis le texte,
  /// recalée sur chaque mot quand le système les annonce.
  void _startTtsMouth(String text) {
    _stopMouth();
    final est = estimateFrench(text);
    _ttsTrack = est;
    _ttsBaseMs = 0;
    _ttsClock
      ..reset()
      ..start();
    final rate = _settings.speechRate <= 0 ? 1.0 : _settings.speechRate;
    viseme.value = 'X';
    _mouthTimer = Timer.periodic(const Duration(milliseconds: 20), (_) {
      final pos = _ttsBaseMs + _ttsClock.elapsedMilliseconds * rate + visemeLeadMs;
      // Au-delà de la fin estimée, on garde la bouche entrouverte tant que
      // le système parle encore (fin réelle inconnue).
      viseme.value = pos > est.track.end ? 'E' : est.track.at(pos);
    });
  }

  void _stopMouth() {
    _mouthGen++;
    _mouthTimer?.cancel();
    _mouthTimer = null;
    _ttsTrack = null;
    viseme.value = '';
  }

  /// Enveloppe d'un fichier `audio/tts/<voix>/<clé>.mp3`, ou null.
  Future<String?> _envelopeFor(String asset) async {
    final parts = asset.split('/');
    if (parts.length != 4) return null;
    final voice = '${parts[1]}/${parts[2]}';
    final key = parts[3].replaceAll('.mp3', '');
    final env = await _envelopes.putIfAbsent(voice, () async {
      try {
        final j = jsonDecode(await rootBundle.loadString('assets/audio/$voice/envelopes.json'));
        _envStepMs = (j['pas_ms'] as num?)?.toInt() ?? 40;
        return (j['e'] as Map).cast<String, String>();
      } catch (_) {
        return const <String, String>{};
      }
    });
    return env[key];
  }

  void _startLevel(String? envelope) {
    _levelTimer?.cancel();
    if (envelope == null || envelope.isEmpty) {
      voiceLevel.value = -1;
      return;
    }
    final clock = Stopwatch()..start();
    final rate = _settings.speechRate <= 0 ? 1.0 : _settings.speechRate;
    voiceLevel.value = 0;
    _levelTimer = Timer.periodic(const Duration(milliseconds: 40), (_) {
      final i = (clock.elapsedMilliseconds * rate / _envStepMs).floor();
      voiceLevel.value = i < envelope.length ? (envelope.codeUnitAt(i) - 48) / 9 : 0;
    });
  }

  void _stopLevel() {
    _levelTimer?.cancel();
    _levelTimer = null;
    voiceLevel.value = -1;
  }

  Future<void> _playAndWait(Source src, int gen, {String? envelope, VisemeTrack? track}) async {
    final done = Completer<void>();
    late StreamSubscription sub;
    sub = _voice.onPlayerComplete.listen((_) {
      if (!done.isCompleted) done.complete();
    });
    try {
      await _voice.setVolume(_voiceVol());
      await _voice.setPlaybackRate(_settings.speechRate);
      await _voice.play(src);
      if (track != null) {
        _startMouth(track);
      } else {
        _startLevel(envelope);
      }
      await done.future.timeout(const Duration(seconds: 40), onTimeout: () {});
    } catch (e) {
      debugPrint('Lecture audio impossible: $e');
    } finally {
      _stopLevel();
      _stopMouth();
      await sub.cancel();
    }
  }

  void _setSpeaking(bool v) {
    speaking.value = v;
    if (_musicTrack != null && _settings.musicOn && _settings.masterOn) {
      _music.setVolume(_musicVol(ducked: v));
    }
  }

  /// Arrêt immédiat de la parole (changement d'écran, son coupé).
  Future<void> stopVoice() async {
    if (silent) return;

    _generation++;
    _stopLevel();
    _stopMouth();
    _setSpeaking(false);
    try {
      await _voice.stop();
      if (_ttsReady) await _tts.stop();
    } catch (_) {}
  }

  Future<void> playMusic(String track) async {
    if (silent) return;

    if (_musicTrack == track && _music.state == PlayerState.playing) return;
    _musicTrack = track;
    await _playMusic(track);
  }

  Future<void> _playMusic(String track) async {
    if (!_settings.masterOn || !_settings.musicOn) return;
    try {
      await _music.stop();
      await _music.setVolume(_musicVol(ducked: speaking.value));
      await _music.play(AssetSource('audio/music/$track.mp3'));
    } catch (e) {
      debugPrint('Musique impossible: $e');
    }
  }

  Future<void> stopMusic() async {
    if (silent) return;

    _musicTrack = null;
    await _music.stop();
  }

  Future<void> sfx(String name) async {
    if (silent) return;

    if (!_settings.masterOn || !_settings.sfxOn) return;
    final p = _sfx[_sfxNext];
    _sfxNext = (_sfxNext + 1) % _sfx.length;
    try {
      await p.stop();
      await p.setVolume(_sfxVol());
      await p.play(AssetSource('audio/sfx/$name.mp3'));
    } catch (_) {}
  }

  /// Arrête tout (mise en pause de l'application, porte parents…).
  Future<void> stopAll() async {
    if (silent) return;

    await stopVoice();
    await _music.pause();
  }

  Future<void> resume() async {
    if (silent) return;

    if (_musicTrack != null) await _playMusic(_musicTrack!);
  }
}
