# État d'implémentation — Le Royaume Magique de Kenza V1.0

Dernière mise à jour : 16/12/2026 (session 1).

## Définition des statuts

| Statut | Sens |
|---|---|
| Non commencé | Rien n'existe. |
| En développement | Du code existe mais la fonctionnalité n'est pas utilisable de bout en bout. |
| Implémenté | Utilisable de bout en bout dans l'application, sans test automatique dédié. |
| Testé | Implémenté et couvert par des tests automatiques qui passent (`flutter test`). |
| Validé | Testé et vérifié par un humain sur un vrai appareil. |
| Bloqué | Impossible à terminer pour une raison externe (documentée). |

**Aucune fonctionnalité n'est « Validé » à ce jour** : l'application n'a encore tourné sur aucun téléphone. Les tests automatiques s'exécutent dans un environnement Flutter sans son ni micro : la lecture audio réelle, la reconnaissance vocale et le rendu sur écran physique restent à vérifier sur appareil.

## Synthèse

| | Nombre | % |
|---|---|---|
| Fonctionnalités recensées | 52 | 100 % |
| Implémentées (Implémenté + Testé) | 49 | **94 %** |
| Testées automatiquement | 43 | **83 %** |
| Validées sur appareil | 0 | 0 % |
| En développement | 2 | 4 % |
| Non commencées | 1 | 2 % |
| Bloquées | 0 | 0 % |

Tests : 553 tests automatiques, tous passent (`flutter test`, 16/12/2026). `flutter analyze` : aucun problème.

Build : web release compilé localement. APK : compilé par GitHub Actions (voir « État des builds »).

## P0 — Indispensables

| # | Fonctionnalité | Statut | Fichiers | Tests | Reste à faire |
|---|---|---|---|---|---|
| 1 | Compagnon Luna animée et parlante (humeurs, bouche synchronisée sur la voix) | Testé | `lib/ui/art/`, `lib/screens/child/widgets/child_kit.dart`, `lib/core/audio/audio_manager.dart` | `test/art/`, `test/screens_child/` | Vérifier la synchro bouche/voix sur appareil. |
| 2 | Lecture automatique des questions et consignes | Testé | `lib/games/game_screen.dart` (`_present`), réglage `autoReadQuestions` | `test/integration/all_activities_test.dart` (lancement réel), tests mécaniques | Audio réel à écouter sur appareil. |
| 3 | Encouragements et corrections vocaux contextualisés (299 répliques, 45 contextes) | Testé | `assets/content/dialogues.json`, `lib/core/dialogue/dialogue_engine.dart`, `game_screen.dart` (`submit`) | `tools/check_content.py`, tests écrans | — |
| 4 | Paramètres audio complets (général, voix, musique, effets, vitesse, choix de voix parmi 6) | Testé | `lib/core/settings/settings.dart`, `lib/screens/parents/sections/audio_section.dart` | `test/parents/parents_widget_test.dart` (persistance) | — |
| 5 | Moteur pédagogique adaptatif déterministe (acquisition/révision/découverte, décisions expliquées) | Testé | `lib/core/pedagogy/adaptive_engine.dart`, `learner_model.dart` | `test/pedagogy/learner_model_test.dart`, `test/integration/` | Tests unitaires dédiés au choix des compétences (`pick`). |
| 6 | Progression automatique de la difficulté (3 niveaux, repli si contenus insuffisants) | Testé | `adaptive_engine.dart`, `app_controller.dart` (`startActivity`) | `test/integration/all_activities_test.dart` (profil avancé) | — |
| 7 | Lecture des lettres, syllabes, mots et pseudo-mots | Testé | `lib/core/pedagogy/generators/reading_generators.dart`, contenus | `test/integration/` | — |
| 8 | Apprentissage progressif des sons complexes (ordre CSEN, 103 compétences, ≤ 2 acquisitions actives) | Testé | `assets/content/curriculum.json`, `adaptive_engine.dart` | `test/integration/`, `learner_model_test.dart` | — |
| 9 | Écriture et tracé interactif (capitales, script, cursive, contrôle du sens des traits) | Testé | `lib/features/tracing/`, `lib/games/mechanics/trace_mechanic.dart` | `test/tracing/` (175 tests) | Essai au doigt sur tablette. |
| 10 | Mathématiques (30 modèles, GS → CE1) | Testé | `lib/core/pedagogy/generators/math_generators.dart` | `test/pedagogy/math_generators_test.dart` | — |
| 11 | Compréhension orale et écrite | Testé | `comprehension_generators.dart`, `story_mechanic.dart`, `instruction_mechanic.dart` | `test/pedagogy/comprehension_generators_test.dart`, `test/mechanics2/` | — |
| 12 | Sauvegarde automatique (à chaque réponse, en arrière-plan, à la fermeture) | Testé | `lib/core/storage/local_store.dart`, `app_controller.dart` (`scheduleSave`), `main.dart` | `learner_model_test.dart` (aller-retour JSON), `test/parents/` | Test de coupure brutale sur appareil. |
| 13 | Espace parents fonctionnel (code PIN haché, calcul, 11 sections) | Testé | `lib/screens/parents/` | `test/parents/` (22 tests) | — |
| 14 | Fonctionnement hors ligne (Android) | Implémenté | Tout est embarqué ; `android/app/src/release/AndroidManifest.xml` retire INTERNET | — | Essai en mode avion. Web : voir n° 51. |
| 15 | Application Android et Web responsive | Testé | `android/`, `web/`, `.github/workflows/` | Tests de mise en page téléphone/tablette/paysage dans chaque dossier de tests | Premier essai sur téléphone. |

## P1 — Première livraison

| # | Fonctionnalité | Statut | Fichiers | Tests | Reste à faire |
|---|---|---|---|---|---|
| 16 | ≥ 20 activités éducatives : **28** | Testé | `lib/games/activities.dart` | `test/integration/all_activities_test.dart` (chaque activité lancée dans le vrai écran de jeu, profil neuf et avancé) | — |
| 17 | ≥ 8 mécaniques distinctes : **10** (choix, tracé, ordre, paires, tri, quantité, labyrinthe, formes, histoire, consignes) | Testé | `lib/games/mechanics/` | `test/mechanics/`, `test/mechanics2/` | — |
| 18 | Six thèmes visuels interchangeables | Testé | `lib/app/themes.dart` | `test/screens_child/` (changement de thème sans perte de données) | — |
| 19 | Château évolutif et personnalisable | Testé | `lib/screens/child/castle_screen.dart` | `test/screens_child/` | — |
| 20 | Personnalisation de Luna (couleurs, accessoires) | Testé | `wardrobe_screen.dart` | `test/screens_child/` | — |
| 21 | Personnalisation de l'avatar de Kenza (robes, couronnes, baguettes, coiffures, peau, cheveux) | Testé | `wardrobe_screen.dart` | `test/screens_child/` | — |
| 22 | Étoiles (monnaie unique), 18 trophées, 54 objets, diplôme PDF | Testé | `lib/core/rewards/rewards.dart`, `trophies_screen.dart`, `diploma_pdf.dart` | `test/screens_child/` | — |
| 23 | Jardin (planter avec ses étoiles) | Testé | `garden_screen.dart` | `test/screens_child/` | Déplacer les plantes : non fait. |
| 24 | Histoires interactives (15 : 8 à écouter, 7 à lire) | Testé | `assets/content/stories.json`, `story_mechanic.dart` | `test/mechanics2/story_mechanic_test.dart` | — |
| 25 | Dictées | Testé | `reading_generators.dart` (`dictation`), activité `dictee_fee` | `test/integration/` | — |
| 26 | Lettres mobiles | Testé | `order_mechanic.dart`, activité `lettres_mobiles` | `test/mechanics/order_mechanic_test.dart` | — |
| 27 | Répétition espacée (en séances : 1, 2, 4, 7, 12, 20) | Testé | `learner_model.dart`, `adaptive_engine.dart` | `learner_model_test.dart` | — |
| 28 | Détection des difficultés et des confusions (par compétence et par paire b/d…) | Testé | `learner_model.dart`, `dashboard_section.dart` | `learner_model_test.dart` | — |
| 29 | Tableau de bord parental détaillé (données réelles uniquement) | Testé | `dashboard_section.dart`, `skills_section.dart`, `history_section.dart` | `test/parents/` | — |
| 30 | Sélection manuelle des compétences (cibler, désactiver, déclarer connue, ordre de lecture) | Testé | `skills_section.dart`, `pedagogy_section.dart` | `test/parents/` | — |
| 31 | Export et restauration des résultats (sauvegarde complète JSON) | Testé | `data_section.dart`, `local_store.dart` | `test/parents/` | Essai de restauration sur un autre appareil. |
| 32 | Gestion du temps de jeu (durée de séance, pause, plafond quotidien strict) | Testé | `playtime_section.dart`, `app_controller.dart`, `home_screen.dart` | `test/screens_child/` (pause, « À demain ») | — |
| 33 | Module « Validation des contenus » (4 statuts, écoute, correction, remplacement audio, filtres, validation groupée, anomalies) | Testé | `validation_section.dart`, `content_bank.dart` | `test/parents/`, `test/integration/validation_mastery_test.dart` | ~1 450 contenus à valider par Marwen. |
| 34 | Contenus non validés exclus de la maîtrise | Testé | `app_controller.dart` (`recordAnswer`), `learner_model.dart` | `validation_mastery_test.dart`, `learner_model_test.dart` | — |
| 35 | Contrôles automatiques des contenus (décomposition, images, audio présent, anomalies) | Testé | `tools/check_content.py`, `content_bank.dart` | CI (`ci.yml`) | — |
| 36 | Prononciation du prénom (« Kenza » écrit, « Kénza » dit) | Testé | `render_tts.py`, `audio_manager.dart` (`pronunciations`) | écoute validée par Marwen | — |
| 37 | Sons étirés pour distinguer les sons (« pouuule ») | En développement | `tools/audio/render_emphasis.py` | — | 1re version jugée trop forte par Marwen ; réglage léger/moyen en attente de son choix, puis régénération des 3 509 extraits. |
| 38 | Signalement d'un exercice incorrect depuis le jeu, traitement côté parents | Testé | `app_controller.dart` (`reportExercise`, `resolveReport`), `reports_section.dart` | `test/parents/` | — |
| 39 | Accueil initial (prénom, avatar, création du code parent) | Testé | `onboarding_screen.dart` | `test/screens_child/` | — |
| 40 | Illustrations : 310 pictogrammes OpenMoji (CC BY-SA), décors et personnages SVG originaux | Testé | `assets/images/words/`, `lib/ui/art/` | `test/art/` | — |
| 41 | Musiques (8) et effets sonores (22) originaux générés | Implémenté | `assets/audio/music/`, `assets/audio/sfx/`, `tools/audio/` | — | Écoute sur appareil. |

## P2 — Si réalisable

| # | Fonctionnalité | Statut | Fichiers | Tests | Reste à faire |
|---|---|---|---|---|---|
| 42 | Reconnaissance vocale locale à ensemble fermé (sur l'appareil sous Android) | Implémenté | `lib/core/speech/` | `closed_set` couvert indirectement | Fiabilité réelle à mesurer sur le téléphone ; si mauvaise, désactiver seulement elle. Ne sert jamais à noter. |
| 43 | Réponses orales aux questions (choix parmi les propositions) | Implémenté | `game_screen.dart` (`_listen`) | — | Idem. |
| 44 | Commandes vocales (répète, indice, pause, suivant, recommencer…) | Implémenté | `closed_set.dart`, `game_screen.dart` | — | Idem. |
| 45 | Export PDF et CSV | Testé | `lib/features/reports/` | `test/parents/reports_test.dart` | — |
| 46 | Fiches pédagogiques imprimables (tracé script et cursive, mots et pseudo-mots) | Testé | `pdf_report.dart`, `exports_section.dart` | `reports_test.dart` | — |
| 47 | Animations avancées (Luna, décors, cartes retournées, dragon) | Implémenté | `lib/ui/art/`, mécaniques | tests de mise en page | Bouche du dragon qui ne s'ouvre pas (tri). |
| 48 | Personnalisation graphique approfondie (taille du texte, syllabes colorées, animations réduites, police) | Testé | `display_section.dart` | `test/parents/` | — |
| 49 | Enregistrement facultatif de la voix des parents | En développement | `validation_section.dart` (remplacement par un fichier audio) | `test/parents/` (remplacement) | Remplacer un son par un fichier fonctionne ; **l'enregistrement direct au micro n'est pas fait** (nécessite un paquet d'enregistrement). |
| 50 | Lecture à voix haute validée par le parent | Testé | `game_screen.dart` (`_isParentCheck`), `app_controller.dart` (`parentValidation`) | `test/integration/` | — |
| 51 | Version web hors ligne (installable, cache complet) | Non commencé | `web/` | — | Service worker personnalisé à écrire. |
| 52 | CI GitHub Actions (analyse, tests, contenus, web, APK, Release sur tag) | Testé | `.github/workflows/` | exécutions GitHub Actions | Clé de signature stable (4 secrets) à ajouter. |

## Limites de contenu connues (détectées automatiquement)

Le test `all_activities_test.dart` écarte les compétences pour lesquelles une activité ne peut pas générer d'exercice, faute de mots illustrés. Ces 15 combinaisons ne sont jamais proposées à Kenza (l'activité utilise les autres sons) :

- Labyrinthe des mots : gn, x, ph, y.
- Chasse au trésor (« commence par ») : e (le), on, in, au, eau, s = z, gn, er, x, ain, y.

Les combler demande d'ajouter des mots illustrés commençant par ces sons.

## État des builds

| Cible | État |
|---|---|
| `flutter analyze` | Aucun problème |
| `flutter test` | 553 tests, tous réussis |
| Web release (local) | Compilé (186 Mo, dont 137 Mo d'audio) |
| APK Android | Compilé par GitHub Actions le 16/12/2026 (APK universel, 182 Mo, signé avec la clé de debug). Jamais installé sur un téléphone à ce jour. |

## Reprendre le travail

1. `git clone` du dépôt, Flutter 3.50.3.
2. Lire ce fichier, puis `docs/BUILD.md`, `docs/AUDIO.md`, `docs/CONTENT_SPEC.md`.
3. `flutter analyze && flutter test`.
4. Prochaines tâches : sons étirés (choix léger/moyen) ; enregistrement micro de la voix parent ; service worker web ; mots illustrés pour les sons manquants ; essais sur appareil.
