# Audit graphique du projet existant — Le Royaume Magique de Kenza (V1.0 → V1.1)

Date : 17/12/2026. Fondé sur la lecture du code du dépôt (`main`, arbre propre) ; chaque affirmation cite son fichier. Aucun fichier hors de `docs/graphics/` n'a été modifié.

Abréviations : « art programmatique » = dessin Dart par `CustomPainter` (aucun fichier image) ; « Prop » = icône dessinée de `lib/ui/art/props.dart` (`PropKind`, 41 valeurs).

---

## 0. Écarts et défauts notables (résumé)

| # | Constat (vérifié dans le code) | Fichiers | Effet réel |
|---|---|---|---|
| E1 | **Bouton retour Android : quitte l'application depuis n'importe quel écran.** Toute la navigation utilise `context.go(...)` sur des routes GoRouter toutes **à plat** (aucune route imbriquée) : la pile ne contient jamais qu'une seule page. Le seul `PopScope` du projet (`game_screen.dart`, l. 416) a `canPop: true` sans `onPopInvokedWithResult` : il ne fait rien. Aucun `WillPopScope`, aucun `BackButtonListener`. | `lib/app/router.dart`, `lib/games/game_screen.dart`, `home_screen.dart`, `child_kit.dart` | Retour pendant un jeu, au château, au jardin, à la garde-robe, aux trophées, dans la porte parents ou l'espace parents : GoRouter ne peut rien dépiler → `SystemNavigator.pop` → l'activité Android (`MainActivity`, simple `FlutterActivity`) se termine. L'activité en cours est perdue (pas d'étoiles ; les réponses déjà données sont sauvegardées par `recordAnswer`/`save()` au passage en arrière-plan, `main.dart`). Au relancement : écran d'accueil et nouvel accueil de Luna. Comportement déduit du code et du fonctionnement standard de Flutter : **à confirmer sur appareil** (aucun test ne simule le retour). Seule exception : la page « Ordre d'introduction des sons » ouverte par `Navigator.push` (`pedagogy_section.dart` l. 79) se ferme normalement. Sur le Web, le bouton retour du navigateur fonctionne (chaque `go` crée une entrée d'historique). |
| E2 | Espace parents : l'accès est vérifié **seulement à l'ouverture** de `ParentsHome` (`initState`, `ParentAccess.granted`, validité 30 min, `parents_common.dart`). Si l'appli passe en arrière-plan (bouton Accueil) dans l'espace parents, elle y revient telle quelle au retour, quel que soit le délai. Sur le Web, quitter l'espace parents par le bouton retour du navigateur ne révoque pas l'accès : on y revient sans code pendant 30 min. | `parents_home.dart`, `parents_common.dart` | Un enfant peut retrouver l'espace parents ouvert. |
| E3 | Le champ `scene` des 28 activités (`sea`, `sky`, `cave`, `island`, `tower`, `river`…) **n'est lu nulle part** : l'écran de jeu dessine toujours le décor du thème (`SceneryBackground.themed(kind: t.scene)`, `game_screen.dart` l. 420). | `activities.dart`, `game_screen.dart` | Les 28 activités ont le même fond (celui du thème) ; aucun « lieu » n'est visible pendant le jeu. |
| E4 | 10 habillages (`Skin`) sur 25 n'ont **aucun rendu propre** : `plain`, `book`, `basket`, `dragon`, `cards`, `wand`, `maze`, `puzzle`, `story`, `queen` (aucune référence hors `activities.dart`). La reine des « Ordres de la reine » et le livre du « Mot disparu » / « Livre des phrases » n'apparaissent pas. | `lib/games/mechanics/*` | Habillage purement nominal pour ces activités. |
| E5 | Luna personnalisée (couleurs, accessoire) **non appliquée** dans le labyrinthe et l'escalier : `LunaWidget(...)` y est créé sans `look:` → Luna par défaut. | `maze_mechanic.dart` l. 159, `order_mechanic.dart` l. 385 | Incohérence visible avec la garde-robe. |
| E6 | `IMPLEMENTATION_STATUS.md` n° 22 annonce 18 trophées et 54 objets : le code en contient **17** (`trophies`) et **53** (`shopItems`). | `lib/core/rewards/rewards.dart` | Documentation à corriger. |
| E7 | Le trophée « Quête accomplie » est **inatteignable** : le compteur `quests` n'est incrémenté nulle part ; la « quête facultative » annoncée dans l'en-tête de `rewards.dart` n'existe pas. `seenWorlds` est sérialisé mais jamais utilisé. | `rewards.dart`, `app_controller.dart` | Trophée grisé pour toujours. (`STORYBOARD.md` § 3.2 parle d'une « quête du jour » existante : elle est à créer.) |
| E8 | `IMPLEMENTATION_STATUS.md` n° 40 parle de « décors et personnages SVG originaux » : ce sont des `CustomPainter` Dart (`lib/ui/art/`) ; les seuls SVG sont les 310 OpenMoji. N° 48 cite un réglage de « police » : `display_section.dart` ne propose que animations réduites, syllabes colorées, taille du texte (et le thème). | `lib/ui/art/*`, `display_section.dart` | Documentation à corriger. |
| E9 | Attribution OpenMoji (CC BY-SA 4.0, attribution obligatoire) : uniquement dans le README, qui pointe vers `assets/images/words/LICENSE.txt` alors que le fichier s'appelle `LICENSE_OpenMoji_CC-BY-SA-4.0.txt`. Aucun écran « crédits » dans l'application. | `README.md`, `assets/images/words/` | À régulariser (écran crédits côté parents). |
| E10 | Thèmes : le code a `foret` (« Forêt enchantée »), le brief V1.1 demande « fées ». `themeById` retombe silencieusement sur `princesses` pour un identifiant inconnu : renommer `foret` sans migration changerait le thème de l'enfant sans prévenir. | `lib/app/themes.dart`, `lib/app/profile.dart` | Prévoir une migration `foret → fees`. (`STORYBOARD.md` attribue à tort « fées » à `themes.dart`.) |
| E11 | Le dragon du tri ne s'ouvre pas la bouche (déjà noté au n° 47) : le « croque » est une mise à l'échelle du bac (`_munching`, 500 ms). | `sort_mechanic.dart` | Animation à refaire avec calques. |
| E12 | Ressources audio non utilisées : musiques `lullaby.mp3`, `victory.mp3`, effets `unlock.mp3`, `whoosh.mp3` (aucune référence dans `lib/`). | `assets/audio/` | Poids inutile (faible) ou à brancher sur les nouvelles animations. |
| E13 | Onboarding : « Parent : configurer » mène à `/parents` puis « Retour au jeu » à `/` sans terminer l'onboarding (`onboarded` reste faux) ; la route `/` n'est pas gardée. | `onboarding_screen.dart`, `router.dart` | Onboarding rejoué au lancement suivant. Mineur. |
| E14 | `didChangeAppLifecycleState` traite `inactive` comme une sortie (sauvegarde, `stopAll`, `endSession`). Sur Android, `inactive` survient aussi pour la boîte de permission micro ou le volet de notifications. | `lib/main.dart` | Séances découpées et voix coupée lors d'une demande de permission : à vérifier sur appareil. Hors graphisme, signalé pour mémoire. |

Aucune image de personnage, décor, icône d'activité ou d'interface n'existe aujourd'hui : **tout l'univers visuel est programmatique**, sauf les 310 pictogrammes OpenMoji des mots et les icônes d'application.

---

## 1. Écrans et navigation

Routeur : `lib/app/router.dart`. 9 routes `GoRoute` de premier niveau, `initialLocation` = `/onboarding` si le profil n'est pas initialisé, sinon `/`. Aucune redirection globale, aucune route imbriquée, aucun `ShellRoute`.

| Route | Écran (fichier) | Contenu graphique actuel | Sorties | Retour Android (réel) |
|---|---|---|---|---|
| `/onboarding` | `OnboardingScreen` (`lib/screens/child/onboarding_screen.dart`) | 5 étapes (présentation, peau, cheveux, robe, royaume) ; `SceneryBackground` du thème ; `PrincessAvatar` (salue à la dernière étape) ; `SpeakingLuna` ; `SpeechBubble` ; points de progression ; nuanciers de couleurs. | `go('/')` à la fin ; `go('/parents')` (« Parent : configurer »). Les flèches internes changent d'étape sans route. | Quitte l'appli. |
| `/` | `HomeScreen` (`lib/screens/child/home_screen.dart`) | Malgré le commentaire « carte du royaume », c'est **une liste de cartes** : barre du haut (cadenas parents à appui long 1,5 s, `StarCounter`, médaillon avatar 72 px), carte « Luna te propose » (lueur pulsée, `SpeakingLuna` 112 px, `Prop` de l'activité 64 px, bouton lecture), rangée Château / Jardin / Trophées (pastilles 88 px + `Prop`), 5 cartes-lieux par domaine (`kingdomPlaces` : Jardin des lettres, Forêt des sons, Atelier d'écriture, Bibliothèque enchantée, Île des nombres) contenant les boutons ronds 84 px des activités (`Prop` 54 px + titre). Mise en page 2 colonnes si largeur ≥ 840 px en paysage. Vue « repos » (Luna endormie, « À demain ! ») si plafond atteint. | `go('/play/:id')` (2ᵉ toucher : le 1ᵉʳ fait dire le titre), `go('/castle')`, `go('/garden')`, `go('/trophies')`, `go('/wardrobe')`, `go('/parents')`. | Quitte l'appli (normal ici). |
| `/play/:id` | `GameScreen` (`lib/games/game_screen.dart`) | Fond du thème (pas celui de l'activité, cf. E3) ; barre du haut : Pause 60 px, points de progression 18 px (appui long = signaler), Micro (si activé), Indice (`Prop` loupe), Réécouter (`SpeakerIcon`) ; zone de mécanique ; Luna 92 px (téléphone) / 130 px en bas à gauche, bouche synchronisée sur `audio.speaking` ; voile de pause (Luna endormie 160 px) ; bandeau « Pour l'adulte » ; écran de résultats (`Prop` étoiles 84 px, château, couronne pour trophée, boutons « Encore » / « Retour au royaume »). | `go('/')` ; « Encore » : `pushReplacement('/play/id?n=…')`. | Quitte l'appli, activité perdue (E1). |
| `/castle` | `CastleScreen` (`castle_screen.dart`) | `ChildTopBar` (maison, titre, étoiles) ; `CastleView` (12 parties restaurables, 12 décorations, palette du thème) ; carte d'info ; étagère de décorations à acheter (icônes `Prop` substituts : `fountain` → bulle, `rainbow` → nuage, `statue_unicorn` → baguette…). | `go('/')`. | Quitte l'appli. |
| `/garden` | `GardenScreen` (`garden_screen.dart`) | Fond du thème ; zone tactile où les plantes sont posées (`Prop` 44–84 px centrés au point touché, coordonnées 0..1) ; rangée de 8 éléments à prix. Pas de tri en profondeur (ordre de plantation). Déplacement non fait. | `go('/')`. | Quitte l'appli. |
| `/wardrobe` | `WardrobeScreen` (`wardrobe_screen.dart`) | Aperçu `PrincessAvatar` + Luna ; 9 onglets (robes, couronnes, baguettes, coiffures, peau, cheveux, couleurs de Luna, accessoires de Luna, thème) avec icônes mixtes (icônes Material colorées + `Prop`) ; vignettes d'objets = mini-avatars redessinés. | `go('/')`. | Quitte l'appli. |
| `/trophies` | `TrophiesScreen` (`trophies_screen.dart`) | Grille des 17 trophées (une `Prop` par trophée, grisée si non gagné) ; diplômes imprimables (PDF via `diploma_pdf.dart`, dessin `pdf`). | `go('/')`. | Quitte l'appli. |
| `/parents` | `ParentGateScreen` (`parent_gate.dart`) | Interface Material 3 sobre : `AppBar` avec flèche « Retour au jeu » (`go('/')`), pavé PIN, calculs de secours. | `go('/parents/home')`, `go('/')`. | Quitte l'appli (la flèche de l'AppBar, elle, fonctionne). |
| `/parents/home` | `ParentsHome` (`parents_home.dart`) | 11 sections (tableau de bord, compétences, historique, validation des contenus, signalements, réglages pédagogiques, temps de jeu, audio, affichage, exports, données), `NavigationDrawer` Material. Aucun art enfant ; doit rester sobre. | « Retour au jeu » : `revoke()` + `go('/')`. | Quitte l'appli sans révoquer (sans effet ici car le processus Dart repart de zéro ; voir E2 pour le bouton Accueil). |

Conséquence pour la V1.1 : avant d'ajouter des écrans de monde ou de cinématique, il faut définir une vraie hiérarchie (routes enfants de `/` ou `push`) et un `PopScope`/`BackButtonListener` cohérent (retour = « Retour au royaume » ; en jeu = ouvrir la pause ; jamais de sortie directe de l'appli hors de l'accueil). Ce travail est hors du périmètre graphique mais conditionne la navigation entre mondes.

---

## 2. Les 28 activités (`lib/games/activities.dart`)

Colonnes `scene` et `icon` = valeurs déclarées. Rappel : `scene` n'est jamais rendu (E3) ; `icon` est une `PropKind` affichée sur l'accueil (bouton 84 px, `Prop` 54 px) et dans la carte de suggestion (64 px).

| # | id | Titre | Domaine | Mécanique | Skin | scene | icon | Ce qui est affiché aujourd'hui (au-dessus du fond du thème) |
|---|---|---|---|---|---|---|---|---|
| 1 | `peche_lettres` | La pêche aux lettres | lecture | choice | fishing | sea | fish | Cartes blanches arrondies (`ChoiceCard`) portant une lettre ; `Prop` poisson en haut à droite ; oscillation horizontale ±10 px ; son « splash » à la réussite. Pas d'eau, pas de canne. |
| 2 | `bulles` | Les bulles magiques | lecture | choice | bubbles | sky | bubble | Disques à dégradé radial bleuté (bulles), montée/descente sinusoïdale, grossissement à la réussite, son « pop ». |
| 3 | `train_syllabes` | Le train des syllabes | lecture | order | train | garden | locomotive | `Prop` locomotive + wagons = tuiles colorées (palette `_wagonColors`) à glisser dans des cases ; rail = barre marron 8 px ; le train part vers la droite (`AnimatedSlide` 1,5 s) ; sifflet. |
| 4 | `memory_mots` | Le memory des mots | lecture | pairs | cards | castle | book | Cartes retournées en 3D (`Matrix4.rotationY`) ; dos = couronne + 2 étoiles ; face = mot ou pictogramme OpenMoji. |
| 5 | `mot_disparu` | Le mot disparu | écriture | choice | book | library | feather | Cartes génériques (aucun livre dessiné, E4). |
| 6 | `dragon_sons` | Le dragon des sons | phonologie | sort | dragon | cave | dragon | Pile de cartes (image + mot) ; 2 bacs : `Prop` dragon (graphème du jour) et `Prop` panier (« autre son ») ; « croque » = rebond d'échelle du bac (E11). |
| 7 | `foret_rimes` | La forêt des rimes | phonologie | choice | forest | forest | tree | Cartes + `Prop` arbre derrière. |
| 8 | `labyrinthe` | Le labyrinthe des mots | phonologie | maze | maze | garden | mapPin | Grille de pierres (conteneurs arrondis) portant des mots/images ; jeton Luna (aspect par défaut, E5) qui avance (`AnimatedPositioned`) ; `Prop` château à l'arrivée. |
| 9 | `chasse_tresor` | La chasse au trésor | phonologie | choice | treasure | island | chestClosed | Cartes + `Prop` épingle de carte. Ni île ni carte au trésor. |
| 10 | `coffres_secrets` | Les coffres secrets | lecture | choice | chests | castle | chestOpen | Cartes + `Prop` coffre fermé, qui devient coffre ouvert à la réussite ; son « chest_open ». |
| 11 | `mots_magiques` | La lecture des mots magiques | lecture | choice | bells | tower | bell | Cartes numérotées 1..n avec `Prop` cloche (on écoute chaque cloche) ; variante « Bien lu / À retravailler » validée par l'adulte. |
| 12 | `baguette_tracer` | La baguette magique | écriture | trace | wand | tower | wand | `TracingBoard` : page crème, lignes de cahier, point de départ vert, tracé violet, étincelles dorées/magenta, démonstration animée. Pas de baguette dessinée. |
| 13 | `dictee_fee` | La dictée de la fée | écriture | order | letters | garden | wand | Lettres mobiles (tuiles dégradé blanc → lilas) sur lignes de cahier (`_RuledPainter`). Pas de fée. |
| 14 | `atelier_lettres` | L'atelier des lettres mobiles | écriture | order | letters | library | key | Idem + modèle affiché. |
| 15 | `puzzle_phrases` | Le puzzle des phrases | écriture | order | sentence | library | book | Étiquettes de mots en `Wrap` (rendu par défaut). |
| 16 | `livre_phrases` | Le livre des phrases | compréhension | choice | book | library | book | Phrase + cartes génériques (aucun livre, E4). |
| 17 | `panier_pommes` | Le panier de pommes | maths | quantity | basket | garden | apple | Réservoir de pommes sur fond d'arbre translucide (`Prop` arbre, opacité 0,35) ; `Prop` panier ; pommes à glisser ; secousse si erreur. |
| 18 | `marchand` | Le marchand du château | maths | quantity | merchant | village | coin5 | Bourse de pièces `Prop` coin1/2/5 ; comptoir avec `Prop` cadeau ; son « coin ». Pas de marchand ni d'étal. |
| 19 | `escaliers` | Les escaliers numériques | maths | order | stairs | tower | stairStep | Marches en escalier (tuiles colorées, `Prop` marche), Luna (aspect par défaut, E5) qui monte au sommet à la fin. |
| 20 | `pont_calculs` | Le pont des calculs | maths | choice | bridge | river | bridgePlank | Cartes + `Prop` planche. Ni rivière ni pont. |
| 21 | `nombres_chateau` | Les nombres du château | maths | choice | plain | castle | star | Cartes génériques ; collections d'objets `Prop` en constellations de dé (`_CountView`). |
| 22 | `puzzle_geo` | Le puzzle géométrique | maths | shapes | puzzle | castle | castleSmall | Silhouettes pointillées (`GeoShapePainter`) à remplir avec des formes colorées « 3D douce » ; figures : château, fusée, maison, arbre, bateau, fleur, robot, licorne (`math_generators.dart`). |
| 23 | `jardin_suites` | Le jardin des suites logiques | maths | choice | garden | garden | flower | Suite d'objets/formes dans la zone stimulus + cartes avec `Prop` fleur. |
| 24 | `detective` | Le détective magique | phonologie | choice | detective | village | magnifier | Cartes + `Prop` loupe. |
| 25 | `memory_sonore` | Le memory sonore | phonologie | pairs | cards | castle | bell | Comme n° 4, faces sonores. |
| 26 | `histoires` | Les histoires interactives | compréhension | story | story | library | book | Livre plein écran : illustration = `SceneryBackground` d'une des 6 scènes (`storySceneKind` : `cave`/`forest` → forêt, `sky`/`library` → licornes, `castle`/`garden`/`village` → princesse…) + 2 `Prop` d'ambiance + Kenza et/ou Luna si présents. Les 15 autres personnages des histoires (Marina, Pistache, Mila, Lou, Tortue, Lina, Toto, lutins, Étincelle, Pompon, jardinier, Plume, Pinçon, Flocon, Noisette) **ne sont jamais dessinés**. |
| 27 | `ordres_reine` | Les ordres de la reine | compréhension | instructions | queen | castle | crown | Grille d'objets `Prop` (16 objets : étoile, fleur, couronne, cœur, lune, soleil, pomme, clé, coffre, baguette, papillon, champignon, nuage, coquillage, flocon, bonbon) à toucher dans l'ordre ; numéros de pastille. Aucune reine (E4). |
| 28 | `chronologie` | Le livre en désordre | compréhension | order | events | library | feather | Cartes-événements (texte, fond crème) dans des cases numérotées 1..n ; son « page_turn ». |

Répartition par lieu de l'accueil (champ `domain`) : lecture 6, phonologie 6, écriture 5, compréhension 4, maths 7.

Valeurs `scene` utilisées : `sea` (1), `sky` (1), `garden` (5), `castle` (6), `library` (6), `cave` (1), `forest` (1), `island` (1), `tower` (3), `river` (1), `village` (2). `island`, `tower`, `river` n'existent pas non plus dans `storySceneKind` (repli princesse).

---

## 3. Les 10 mécaniques (`lib/games/mechanics/`)

Aiguillage : `mechanics.dart` (`buildMechanic`, par type d'exercice). Point commun : `GameBridge` (`lib/games/bridge.dart`) expose `theme`, `reduceMotion`, `coloredSyllables`, `speak`, `sfx`, `hintLevel`, `voiceSelection`. Zone stimulus commune : `stimulus.dart` (mot à lire avec syllabes colorées optionnelles, image OpenMoji, suite logique, bouton d'écoute).

| Mécanique | Fichier | Éléments visuels | Animations présentes | Ce qu'il faudrait en images |
|---|---|---|---|---|
| choice | `choice_mechanic.dart` (241 l.) | `ChoiceCard` blanche à bord coloré, `FaceView` (texte Andika, image OpenMoji, forme, collection de `Prop`), `Prop` décorative par skin, bulle radiale (skin bubbles), bouton « C'est celui-là » | 1 `AnimationController` (flottement sinusoïdal par carte), `AnimatedScale`, `AnimatedOpacity` | Supports par skin : poisson porteur de lettre, bulle, coffre fermé/ouvert, cloche, planche, arbre, panneau d'indice, loupe, fleur ; carte générique illustrée |
| order | `order_mechanic.dart` (767 l.) | Cases et pièces glissables (`Draggable`/`DragTarget`), locomotive + wagons, tuiles-lettres, lignes de cahier, marches, cartes-événements numérotées, Luna | `AnimatedSlide` (départ du train), `AnimatedPositioned` (Luna monte), `AnimatedScale` (pièce soulevée), `AnimatedContainer` | Locomotive, wagon vide (le texte reste Flutter), rails, tuile-lettre, cahier, marche, page de livre |
| pairs | `pairs_mechanic.dart` | Cartes retournables, dos couronne + étoiles, faces `FaceView` | Rotation Y 3D, `AnimatedScale` | Dos de carte, cadre de face |
| sort | `sort_mechanic.dart` | Pile de cartes, bacs avec `Prop` (dragon, panier) | Rebond d'échelle « croque », rebond de refus | Dragon en calques (bouche ouverte/fermée), panier, pile |
| trace | `trace_mechanic.dart` + `lib/features/tracing/tracing_board.dart` (600 l.) | Page crème, lignes (`kXHeightY`, `kBaselineY`), départ vert, encre violette, étincelles | Démonstration du tracé, scintillement | Fond de page/ardoise, baguette (curseur), étincelles (sprites) — le tracé reste vectoriel |
| quantity | `quantity_mechanic.dart` (400 l.) | Réservoir (arbre translucide), panier, pommes, pièces 1/2/5, comptoir + cadeau | Secousse (`_Shake`), glisser | Pommier, panier, pommes, pièces, étal et marchand |
| maze | `maze_mechanic.dart` | Grille de pierres, mots, jeton Luna, château d'arrivée | `AnimatedPositioned`, `AnimatedContainer` | Pierres de gué, chemin, château d'arrivée |
| shapes | `shapes_mechanic.dart` (409 l.) + `lib/ui/art/shapes.dart` | 10 `GeoShape` (rond, carré, triangle, rectangle, étoile, cœur, hexagone, ovale, losange, demi-cercle), silhouettes pointillées | `_Bounce`, `AnimatedScale` | Les formes restent vectorielles (pédagogie : formes exactes) ; seul le plateau/cadre peut être illustré |
| story | `story_mechanic.dart` (365 l.) | Cadre de livre, illustration = décor de scène + 2 `Prop` + Kenza/Luna, texte, flèches | Décor animé, Luna animée | Illustrations par page ou par scène, personnages secondaires |
| instructions | `instruction_mechanic.dart` | Grille de 16 objets `Prop`, pastilles numérotées | `AnimatedContainer`, secousse | Reine, objets illustrés |

---

## 4. Art programmatique et composants existants

### 4.1 `lib/ui/art/` (≈ 4 700 lignes de `CustomPainter`)

| Fichier | Contenu | Paramètres / variantes | Animation |
|---|---|---|---|
| `art_common.dart` (320 l.) | Outils : assombrir/éclaircir, contour automatique, dégradés « 3D douce », étoile, cœur, étincelle, nuage, chiffres et « z » dessinés, aléa déterministe, `ArtClock` (un `AnimationController` d'1 h qui fournit des secondes) | — | Horloge partagée |
| `luna.dart` (786 l.) | Licorne Luna : queue, corps, tête, yeux, bouche, corne, accessoires, surcouches (bulle de pensée, étincelles, étoiles, cœur, « zzz ») | `LunaMood` ×8 (idle, talking, listening, thinking, happy, celebrating, encouraging, sleeping) ; `LunaLook` : 6 couleurs (body, mane1, mane2, horn, accent, eye), 5 préréglages ; `LunaAccessory` ×7 (none, bow, crown, flowerCrown, scarf, glasses, star) | Respiration (période 3,2 s ; 4,2 s endormie), clignement (3,7 s + double clignement occasionnel), bouche « parlante » pseudo-aléatoire (sinusoïdes 6 Hz × enveloppe 1,7 Hz + micro-pauses) pilotée par le booléen `talking`, saut (célébration 0,9 s), inclinaisons de tête par humeur, hochement (encouragement). `reduceMotion` → pose fixe. |
| `princess.dart` (769 l.) | Kenza en pied (canevas 200×280) : cheveux arrière, chaussures, jupe festonnée, corsage, bras, baguette, tête, yeux, frange, tresses, couronne | `AvatarLook` : 7 peaux, 8 couleurs de cheveux, 5 coiffures (`HairStyle`), 5 couronnes (`CrownStyle`), 4 baguettes (`WandStyle`), couleurs de robe/accent/baguette | Balancement au repos, bras qui salue (`waving`) |
| `castle.dart` (887 l.) | Château de 0 (ruine) à 12 parties (`castlePartLabels`), 12 décorations (`castleDecorationKeys`), douves, pont-levis, fontaine, arc-en-ciel, feu d'artifice, ballons… | `CastlePalette` ×5 (pink, lilac, sea, snow, candy) pour 6 thèmes (licornes et forêt partagent `lilac`) | Drapeaux, eau, feux d'artifice |
| `scenery.dart` (665 l.) | Fonds plein écran des 6 mondes (`SceneKind`) : dégradé de ciel + couches de collines, nuages, soleil, château lointain, arbres, champignons, algues, coraux, coquillages, sapins, sucettes, cupcakes | Couleurs `defaultSky` / `defaultGround` par monde | Nuages qui dérivent, algues ; `RepaintBoundary` |
| `props.dart` (1 177 l.) | 41 icônes `PropKind` dessinées dans une boîte 100×100 (étoile, cœur, fleur, couronne, pomme, panier, pièces 1/2/5, poisson, bulle, wagon, locomotive, coffres, clé, dragon, arbre, champignon, lune, soleil, nuage, papillon, coquillage, flocon, bonbon, baguette, épingle, cadenas, cadeau, planche, marche, loupe, livre, plume, œuf, feuille, petit château, porte, cloche, lanterne) + libellés français | Couleur principale surchargeable | Aucune (statique) |
| `shapes.dart` (144 l.) | 10 formes géométriques pleines ou en silhouette pointillée | Couleur | Aucune |

Tests : `test/art/art_smoke_test.dart` rend chaque humeur, accessoire, combinaison de coiffure/couronne/baguette, chaque état du château, chaque scène (portrait et statique), chaque `PropKind` et `GeoShape`.

### 4.2 Widgets (`lib/ui/widgets/`, `lib/screens/child/widgets/`)

- `common.dart` : `RoundIconButton` (cible ≥ 64 px, cercle coloré), `SpeakerIcon`, `ChoiceCard`, `StarCounter` (`Prop` étoile 32 px), `PillButton`.
- `face_view.dart` : `WordPicture` (seul usage de `flutter_svg` : `SvgPicture.asset('assets/images/words/<code>.svg')`), `ReadingText` (Andika ou PlaywriteFR pour la cursive), `FaceView`, `_CountView`.
- `child_kit.dart` : `SpeakingLuna` (écoute `audio.speaking`), `SpeechBubble`, `ChildTopBar`, `PriceTag`, `kidText`.
- `diploma_pdf.dart` : diplôme dessiné avec le paquet `pdf` (pas d'image).
- Icônes Material (`Icons.*`) utilisées pour pause, micro, lecture, maison, retour, et dans la garde-robe (robe, visage, main, pinceau) ; espace parents 100 % Material.

### 4.3 Animations présentes (récapitulatif)

8 `AnimationController` au total (`grep`) : `ArtClock` (Luna, princesse, château, décors), lueur de la suggestion (1,6 s, accueil), appui long du cadenas (1,5 s), flottement des choix, tracé. Le reste : widgets implicites (`AnimatedContainer`, `AnimatedScale`, `AnimatedOpacity`, `AnimatedPositioned`, `AnimatedSlide`) et `Matrix4` (cartes). Aucune transition de page personnalisée (transitions GoRouter par défaut). Le réglage parent `reduceMotion` est respecté partout où une animation continue existe.

### 4.4 Thèmes (`lib/app/themes.dart`)

6 `KingdomTheme` : `princesses`, `licornes`, `foret`, `sirenes`, `neiges`, `bonbons`. Chaque thème = `SceneKind` + 5 couleurs (primary, secondary, accent, surface, ink) + `CastlePalette` + musique + nom de monde. Le thème change : le fond de **tous** les écrans enfant, les couleurs des boutons/cartes, la palette du château, la musique. Il ne change pas : Luna, Kenza, les `Prop`, les mécaniques. Choix par l'enfant (onglet « Thème » de la garde-robe) et par le parent (`display_section.dart`).

### 4.5 Récompenses (`lib/core/rewards/rewards.dart`)

- Monnaie unique : étoiles (`starsForActivity` : 1 à 3 par activité, jamais de retrait).
- Boutique : **53 objets** — robes 8 (couleurs hex), couronnes 4, baguettes 4, coiffures 5 (toutes gratuites), couleurs de Luna 5, accessoires de Luna 7, décorations du château 12, jardin 8 (`PropKind` : fleur, arbre, champignon, papillon, lanterne, coquillage, cœur, clochette). Objets à coût 0 possédés d'office.
- Trophées : **17** (`trophies`), icônes `Prop` dans `trophies_screen.dart` ; « quest » inatteignable (E7).
- Diplômes : par son maîtrisé et château complet (`app_controller.dart` l. 457–462), PDF imprimable.
- Château : 12 parties restaurées selon les **vrais progrès** (`castleParts` : 1 point par compétence entraînée + 1 par compétence maîtrisée, `app_controller.dart` l. 411).
- Garde-robe : la princesse (peau, cheveux, coiffure, robe, couronne, baguette) et Luna (couleur, accessoire) sont **entièrement recolorables** car dessinées : contrainte majeure pour le passage à l'illustration (voir plan, § 5).
- Jardin : `GardenItem(prop, x, y)` en coordonnées normalisées, centre de l'objet au point touché.

---

## 5. Ressources existantes

| Ressource | Emplacement | Volume | Format / licence | Usage |
|---|---|---|---|---|
| Pictogrammes des mots | `assets/images/words/` | 310 SVG, 1,6 Mo | OpenMoji, CC BY-SA 4.0 (licence : `LICENSE_OpenMoji_CC-BY-SA-4.0.txt`) ; aucun filtre SVG (vérifié : 0 fichier avec `<filter>`) | Exercices de lecture (code Unicode = nom de fichier, ex. `1F303.svg`, chiffres `0030-FE0F-20E3.svg`) ; champ `picture` de `words.json` |
| Icônes d'application Android | `android/app/src/main/res/mipmap-*` (icône adaptative `anydpi-v26` + PNG par densité) | ~25 Ko en xxxhdpi | PNG générés par `tools/icons/make_icons.py` (Pillow : château + étoile sur fond violet pastel) | Lanceur, écran de démarrage (`drawable/launch_background.xml` : fond `royaume_violet` + premier plan de l'icône) |
| Icônes Web | `web/icons/` (192, 512, maskable 192/512, apple-touch 180), `web/favicon.png` | — | PNG, même générateur | PWA, favicon |
| Polices | `assets/fonts/` | 1,7 Mo | Andika Regular/Bold, Playwrite FR Moderne (SIL OFL 1.1, `OFL.txt`) | Tout le texte enfant (Andika), cursive (PlaywriteFR) |
| Audio | `assets/audio/` | **137 Mo** : TTS 133 Mo (6 voix Piper ; siwis 47 Mo), musique 3,7 Mo (8 pistes), effets 304 Ko (22) | MP3 | Voix de Luna, musiques par thème, effets |
| Contenus | `assets/content/` | 348 Ko | JSON | Curriculum, mots, histoires (15), dialogues… |

Poids : APK universel 182 Mo, build Web 186 Mo (`IMPLEMENTATION_STATUS.md`) ; les images représentent < 1 % du total. Le workflow `android.yml` sait aussi produire des APK `--split-per-abi`, ce qui ne réduit pas les ressources.

---

## 6. Fonctionnalités : implémenté vs restant (graphisme et alentours)

D'après `IMPLEMENTATION_STATUS.md` (49/52 implémentées, 0 validée sur appareil) et vérification dans le code :

| Domaine | Implémenté (code vérifié) | Restant / à corriger |
|---|---|---|
| Personnages | Luna animée 8 humeurs + bouche sur `speaking` ; Kenza personnalisable | Zakaria **absent** (aucune occurrence dans `lib/`, `assets/content/`, `docs/`) ; personnages secondaires des histoires non dessinés ; Luna par défaut dans 2 mécaniques (E5) |
| Mondes | 6 fonds de thème | Aucun des 11 lieux du brief n'a de décor ; accueil = liste, pas de carte ; `scene` des activités ignoré (E3) |
| Narration | — | Histoire de Zakaria, clés/objets magiques, cinématiques : rien n'existe (les récompenses actuelles sont étoiles, château, jardin, trophées, diplômes) |
| Mini-jeux | 10 mécaniques fonctionnelles, 15 habillages réels | 10 habillages nominaux (E4), dragon sans bouche (E11) |
| Récompenses | Boutique, château évolutif, jardin, trophées, diplômes | Quête (E7), déplacement des plantes, profondeur du jardin |
| Navigation | Routes GoRouter | Retour Android (E1), garde de l'espace parents (E2) |
| Web | Build release | Hors ligne non commencé (n° 51) |
| Crédits | README | Écran crédits (E9) |

---

## 7. Décision par ressource : CONSERVER / REMPLACER / CRÉER

| Ressource | Décision | Raison |
|---|---|---|
| Pictogrammes OpenMoji (`assets/images/words/`, 310) | **CONSERVER** | Lisibles, homogènes, liés aux contenus validés par Marwen (champ `picture`) ; les remplacer imposerait de revalider ~1 450 contenus. Ajouter l'attribution dans l'appli (E9). Les remplacer plus tard seulement si la direction artistique choisie jure trop (possible via le registre, mot par mot). |
| Polices Andika et Playwrite FR | **CONSERVER** | Choix pédagogique (Andika conçue pour l'apprentissage de la lecture) ; tout texte reste rendu par Flutter. |
| Audio (voix, musiques, effets) | **CONSERVER** | Hors périmètre ; brancher `unlock`, `whoosh`, `victory`, `lullaby` sur les nouvelles animations (E12). |
| `tracing_board.dart`, `shapes.dart`, `letter_strokes.dart` | **CONSERVER** (vectoriel) | Précision pédagogique (traits, formes exactes) ; seul l'habillage autour (page, baguette, étincelles) devient illustré. |
| `art_common.dart` (`ArtClock`, outils) | **CONSERVER** | Réutilisé par le futur rig et les effets. |
| `scenery.dart` (6 fonds) | **CONSERVER comme repli**, puis **REMPLACER** à l'écran | Devient le repli automatique du `LayeredScene` tant que les décors d'un monde ne sont pas livrés. |
| `luna.dart` (Luna) | **CONSERVER comme repli**, **REMPLACER** par Luna illustrée en calques | La logique d'humeurs (`LunaMood`) et de parole (`speaking`) est réutilisée telle quelle par le rig. |
| `princess.dart` (Kenza) | **CONSERVER comme repli**, **REMPLACER** par Kenza illustrée en calques | Personnalisation à repenser (teinte de calques neutres ou variantes) ; décision de Marwen sur peau/cheveux si Kenza est dessinée d'après photo. |
| `castle.dart` | **CONSERVER comme repli**, **REMPLACER** par un château en calques (12 parties × état ruine/restauré + 12 décorations) | Garder la logique `castleParts` et les clés de décorations (données sauvegardées). |
| `props.dart` (41 `PropKind`) | **CONSERVER comme repli**, **REMPLACER** progressivement (icônes, objets du jardin, objets des consignes, bacs, pièces…) | Le nom `PropKind` sert d'identifiant stable : il est stocké dans les sauvegardes (`GardenItem.prop`) et dans les contenus (`prop: 'dragon'`). |
| Icônes d'activités (champ `icon`) | **REMPLACER** par 28 icônes dédiées (`icons/activites/<id>`) | Aujourd'hui 7 activités partagent `book`/`bell`/`wand`/`feather` : l'enfant non lectrice ne les distingue pas. |
| Icônes Material côté enfant (pause, micro, maison, lecture, garde-robe) | **REMPLACER** | Incohérentes avec l'univers ; à illustrer (le libellé `Semantics` reste). |
| Espace parents (Material 3) | **CONSERVER** | Doit rester sobre et lisible ; au plus, un logo. |
| Icônes d'application et écran de démarrage | **REMPLACER** (une fois la DA choisie) | Régénérer depuis l'illustration finale (le script `make_icons.py` peut être adapté pour partir d'un PNG maître 1024×1024). |
| Fonds des mondes du brief (11 lieux) | **CRÉER** | Inexistants. |
| Zakaria, bulle de cristal, tour de Zakaria | **CRÉER** | Inexistants. |
| Personnages secondaires (reine, marchand, fée, dragon en calques, 15 personnages d'histoires) | **CRÉER** (P1/P2) | Jamais dessinés. |
| Habillages des 10 skins nominaux | **CRÉER** | E4. |
| Carte du royaume (accueil illustré) | **CRÉER** | L'accueil actuel est une liste. |
| Objets de progression narrative (clés, objets magiques) | **CRÉER** | Nouveau système de la V1.1. |
| Éléments d'interface illustrés (boutons ronds, cadres de cartes 9-slice, bulles, barre de progression, étoiles) | **CRÉER** | Remplacent les `Container` décorés. |
| Effets (étincelles, confettis, flocons, bulles, pétales) | **CRÉER** (petits sprites) | Animés par Flutter. |
