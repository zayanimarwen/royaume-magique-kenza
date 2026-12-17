# Voix des 4 personnages : échantillons, licences, recommandation

17/12/2026. Fichiers à écouter dans ce dossier :

- `ecouter_kenza.mp3`, `ecouter_zakaria.mp3`, `ecouter_luna.mp3`, `ecouter_narrateur.mp3` : une annonce « Proposition un, deux… » puis la réplique du personnage.
- `scene_4_voix_exemple.mp3` : une petite scène (25 s) avec les 4 voix ensemble (narrateur Tom, Kenza proposition 1, Luna Siwis, Zakaria proposition 2). C'est le meilleur test : on entend si les voix se distinguent.
- `candidats_individuels.zip` : chaque proposition dans son propre fichier MP3.
- `parametres_transformation.json` : les réglages exacts de chaque proposition, pour pouvoir la refaire.

## 1. Le constat, sans détour

1. **Aucune voix d'enfant française libre n'existe.** J'ai vérifié toutes les voix françaises utilisables hors ligne auxquelles j'ai accès : il y a 2 voix de femme (Siwis, Jessica) et 6 voix d'homme adulte (Tom, Pierre, Gilles, CSS10, Miro, MMS). Aucune voix d'enfant, aucune voix de garçon.
2. **Kenza et Zakaria sont donc des voix adultes transformées.** J'utilise la fonction « Change gender » de Praat, un logiciel de phonétique : elle monte la hauteur de la voix et raccourcit le « conduit vocal » simulé (les formants), comme chez un enfant. Kenza vise 300 Hz (une fille de 5 ans parle vers 250-350 Hz), Zakaria vise 210 Hz (un garçon de 11 ans avant la mue parle vers 200-250 Hz).
3. **Je ne peux pas écouter les fichiers.** Mes choix reposent sur des mesures (hauteur, rapport harmoniques/bruit) et sur la littérature, pas sur mon oreille. C'est toi qui dois juger le naturel. Une transformation forte peut donner un son « voix de dessin animé » ou légèrement métallique.
4. **Ces voix sont peu expressives.** Les modèles Piper lisent de façon neutre. On peut jouer sur la vitesse et la hauteur, mais pas obtenir une vraie émotion (rire, chuchotement, surprise).
5. **Siwis reste la voix de Luna et n'est jamais utilisée pour Kenza.** Kokoro, que j'avais testé, n'a qu'une voix française, qui est encore Siwis : je l'ai écartée.

## 2. Les propositions

| Personnage | Proposition | Voix d'origine | Transformation | Hauteur mesurée |
|---|---|---|---|---|
| Kenza | 1 | Jessica | enfant, timbre +17 % | 299 Hz |
| Kenza | 2 | Jessica | enfant plus douce, un peu plus lente | 283 Hz |
| Kenza | 3 | Jessica | plus petite, plus aiguë | 317 Hz |
| Kenza | 4 | Pierre | essai à partir d'une voix d'homme | 300 Hz |
| Zakaria | 1 | Tom | garçon de 11 ans | 211 Hz |
| Zakaria | 2 | Pierre | garçon de 11 ans | 209 Hz |
| Zakaria | 3 | Miro | garçon de 11 ans | 218 Hz |
| Zakaria | 4 | Jessica | voix de femme rendue plus grave (comme les doublages de dessins animés, où les garçons sont souvent joués par des femmes) | 195 Hz |
| Luna | 1 | Siwis | aucune (voix actuelle) | 202 Hz |
| Luna | 2 | Siwis | plus claire et plus chantante | 224 Hz |
| Luna | 3 | Jessica | aucune | 227 Hz |
| Narrateur | 1 | Tom | aucune | 135 Hz |
| Narrateur | 2 | CSS10 | aucune (lecteur de livres audio) | 98 Hz |
| Narrateur | 3 | Pierre | ralentie de 8 % | 132 Hz |
| Narrateur | 4 | Miro | aucune | 103 Hz |
| Narrateur | 5 | Gilles | aucune (qualité basse, 16 kHz) | 100 Hz |
| Narrateur | 6 | MMS (Meta) | aucune (pauses ajoutées à la main) | 104 Hz |

Attention : Gilles et CSS10 sont le même lecteur (corpus CSS10), entraîné deux fois. Si Kenza prend Jessica, ne donne pas Jessica non plus à Luna (proposition Luna 3), sinon les deux voix se ressembleront.

## 3. Ma recommandation, à confirmer à l'oreille

- **Kenza : proposition 1** (Jessica enfant). C'est le meilleur compromis mesuré : la voix d'origine est la plus propre (rapport harmoniques/bruit 16 dB), et la transformation reste modérée.
- **Zakaria : proposition 2** (Pierre garçon). Tom est une voix soufflée (rapport harmoniques/bruit 4 dB), ce qui donne un garçon plus « voilé ».
- **Luna : proposition 1** (Siwis, inchangée). Ses visèmes sont déjà calculés et validés.
- **Narrateur : proposition 1** (Tom) ou **2** (CSS10). Tom est plus chaleureux, CSS10 plus « conteur ».

Avantage technique : la transformation ne change pas la durée des sons. Les horodatages des visèmes de Jessica et de Pierre, déjà calculés, restent donc valables pour Kenza et Zakaria. La synchronisation labiale fonctionne sans nouveau calcul.

## 4. Licences : moteur, modèle et données, séparément

Usage visé : application familiale privée, non commerciale, non publiée. Toutes les options ci-dessous sont compatibles avec cet usage. Elles ne le seraient pas toutes pour une diffusion commerciale.

### Moteurs et outils (logiciels)

| Outil | Rôle | Licence | Conséquence |
|---|---|---|---|
| piper-tts 1.9.2 (OHF-Voice/piper1-gpl) | génère la voix sur ce serveur | GPL-3.0 | aucune pour nous : il ne va pas dans l'application, seuls les MP3 produits y vont |
| espeak-ng | transforme le texte en phonèmes | GPL-3.0 | idem |
| sherpa-onnx 2.0.4 | moteur de CSS10 et MMS | Apache-2.0 | aucune |
| onnxruntime 1.32 | exécution des modèles | MIT | aucune |
| Praat / parselmouth 0.4.7 | transformation enfant et garçon | GPL-3.0 | aucune (outil de production) |

Le son produit par un logiciel GPL n'est pas soumis à la GPL. Ce sont les licences des modèles et des données qui comptent pour les MP3.

### Modèles de voix et données d'entraînement

| Voix | Données | Licence des données | Licence du modèle | Réserve |
|---|---|---|---|---|
| Siwis | SIWIS (Université d'Édimbourg) | CC BY 4.0 | fiche Piper : CC BY 4.0 | affiné à partir de la voix anglaise « lessac », dont le corpus (Blizzard 2013) a une licence restrictive pour la recherche : sans conséquence pour un usage familial, à revoir pour toute diffusion |
| Jessica, Pierre | UPMC / MaryTTS | CC BY-SA 4.0 | idem | même réserve « lessac » ; attribution exigée, partage à l'identique pour les dérivés |
| Tom | corpus de Tjiho | AGPLv3 | AGPLv3 | usage privé sans difficulté ; une diffusion obligerait à publier les sources |
| Gilles | CSS10 français (Kaggle) | CC0 | fiche Piper : CC0 | affiné à partir de la voix anglaise « ryan » |
| CSS10 | CSS10 français (LibriVox) | CC0 selon Kaggle | BSD-3-Clause selon la fiche Neon du même modèle | l'archive téléchargée ne contient aucune licence : « à vérifier » (corrigé dans l'application, qui affichait « Domaine public ») |
| Miro | données **synthétiques** : textes Common Voice relus par un logiciel de clonage à partir d'une voix « donneuse » | non indiquée | CC BY-NC-SA 4.0 (non commercial) | l'identité et le consentement du donneur ne sont pas documentés : je la déconseille |
| MMS (Meta) | Bible lue (projet MMS) | non indiquée séparément | CC BY-NC 4.0 (non commercial) | ignore la ponctuation ; qualité moyenne |

Sources : fiches de modèle Piper incluses dans chaque archive ; [fiche Neon CSS10](https://huggingface.co/neongeckocom/tts-vits-css10-fr) ; [licence MMS fra](https://www.endorlabs.com/ai-model/facebook-mms-tts-fra) ; [méthode des voix « miro »](https://blog.openvoiceos.org/posts/2025-12-09-ast) ; [comparatif des licences des modèles locaux](https://d-central.tech/local-voice-ai-models/).

## 5. Pour aller plus loin (qualité nettement supérieure)

Les modèles récents sont bien plus expressifs. Ils tourneraient une seule fois ici, pour produire les MP3, donc l'application resterait 100 % hors ligne :

- **Chatterbox Multilingual** (Resemble AI, licence MIT) : français, clonage de voix à partir de 10 secondes, réglage de l'intensité émotionnelle. Lent sans carte graphique, mais faisable pour les quelques centaines de répliques des scènes.
- **Kyutai TTS 1.6B en/fr** (poids CC BY 4.0) : très naturel en français, mais lourd sans carte graphique.

Blocage : ces modèles sont hébergés sur Hugging Face, que l'environnement actuel ne peut pas joindre. Je te propose une carte pour autoriser ce site.

Le clonage pose une question de fond : quelle voix cloner ? Il faut un enregistrement dont on a les droits. Une possibilité familiale serait d'enregistrer Kenza et Zakaria eux-mêmes. Dans ce cas, j'appliquerai la même règle qu'aux photos : les enregistrements originaux ne vont jamais dans le dépôt, seules les voix produites y vont. C'est ta décision, je ne le fais pas sans ton accord explicite.
