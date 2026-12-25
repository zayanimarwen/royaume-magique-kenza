# Voix de synthèse embarquées

Les phrases sont pré-générées hors ligne avec Piper (via sherpa-onnx). Licences
des données d'entraînement, d'après la fiche (MODEL_CARD) de chaque modèle :

| Dossier | Modèle | Données | Licence indiquée |
|---|---|---|---|
| luna | Supertonic 3 (Supertone), style F5 | — | modèle OpenRAIL-M, code MIT ; restrictions d'usage de la licence OpenRAIL-M (pas d'usage trompeur ou nuisible) |
| siwis | fr_FR-siwis-medium | SIWIS French Speech Synthesis Database | CC BY 4.0 |
| pierre, jessica | fr_FR-upmc-medium | upmc-pierre-data (MaryTTS) | CC BY-SA 4.0 |
| gilles | fr_FR-gilles-low | French single speaker speech dataset (Kaggle) | CC0 |
| tom | fr_FR-tom-medium | French-tts-model-piper (Tjiho) | AGPLv3 |
| css10 | vits-coqui-fr-css10 | CSS10 (français) | non indiquée dans l'archive : à vérifier avant toute diffusion hors du cadre familial |

## Voix des personnages des scènes (assets/audio/cast/)

| Personnage | Moteur | Voix de référence | Licences |
|---|---|---|---|
| narrateur | Chatterbox Multilingual (Resemble AI, ONNX) | locuteur 9834 du corpus CML-TTS (via kyutai/tts-voices) | moteur et poids MIT ; extrait de référence CC BY 4.0 (CML-TTS) |
| kenza | Chatterbox Multilingual | locuteur 10179 du corpus CML-TTS, rendu enfantin (Praat « Change gender ») | MIT ; CC BY 4.0 (CML-TTS) |
| gardien | Supertonic 3 (styles M2–M5, F1–F4) | — | modèle OpenRAIL-M, code MIT |

Aucune voix réelle d'enfant n'est utilisée. Les répliques de la voix de Luna
dans les jeux (« generated », « piece », « number ») viennent de
tools/audio/generated_speech.json (test_render/speech_inventory_test.dart).
