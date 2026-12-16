/// Reconnaissance vocale facultative.
///
/// * Android : reconnaissance du système en mode **sur l'appareil**
///   (`onDevice: true`) ; si l'appareil ne sait pas le faire, la fonction est
///   indisponible plutôt que d'envoyer la voix à un serveur.
/// * Web : la reconnaissance du navigateur peut envoyer l'audio à un serveur ;
///   elle n'est activée que si le parent l'a explicitement autorisé.
/// * Aucun enregistrement n'est conservé ; le micro n'écoute jamais pendant
///   que Luna parle.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

class SpeechService {
  final SpeechToText _stt = SpeechToText();
  bool _initialized = false;
  bool available = false;
  String? lastError;
  final ValueNotifier<bool> listening = ValueNotifier(false);

  /// Initialise à la première utilisation seulement (permission demandée à ce moment).
  Future<bool> ensureReady({required bool allowCloud}) async {
    if (kIsWeb && !allowCloud) {
      lastError = 'Sur le web, la reconnaissance passe par le navigateur : autorisation parentale requise.';
      return false;
    }
    if (_initialized) return available;
    _initialized = true;
    try {
      available = await _stt.initialize(
        onError: (e) => lastError = e.errorMsg,
        onStatus: (s) => listening.value = s == 'listening',
      );
    } catch (e) {
      available = false;
      lastError = '$e';
    }
    return available;
  }

  /// Écoute une réponse courte. Renvoie la transcription finale ou null.
  Future<String?> listenOnce({Duration max = const Duration(seconds: 6)}) async {
    if (!available) return null;
    final done = Completer<String?>();
    try {
      await _stt.listen(
        onResult: (SpeechRecognitionResult r) {
          if (r.finalResult && !done.isCompleted) done.complete(r.recognizedWords);
        },
        listenOptions: SpeechListenOptions(
          onDevice: !kIsWeb,
          partialResults: false,
          cancelOnError: true,
          listenFor: max,
          pauseFor: const Duration(seconds: 2),
          localeId: 'fr_FR',
        ),
      );
    } catch (e) {
      lastError = '$e';
      return null;
    }
    final out = await done.future.timeout(max + const Duration(seconds: 2), onTimeout: () => null);
    await stop();
    return out;
  }

  Future<void> stop() async {
    try {
      await _stt.stop();
    } catch (_) {}
    listening.value = false;
  }
}
