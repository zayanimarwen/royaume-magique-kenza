# Plan d'intégration graphique — architecture proposée (V1.1)

Date : 17/12/2026. Statut : **proposition, rien n'est codé**. Valable quelle que soit la direction artistique retenue (1 « Royaume enchanté 2,5D », 2 « Livre de contes », 3 « Aventure cartoon premium ») : seules les images changent, pas l'architecture.

Prérequis : lire `GRAPHICS_AUDIT.md` (état réel du code, écarts E1–E14).

Principes directeurs :

1. **Intégration lot par lot sans jamais casser l'application.** Chaque point d'affichage actuel (fond, Luna, Kenza, château, `Prop`) consulte un registre ; si l'image manque, il dessine l'art programmatique existant (aucune régression, aucun écran vide).
2. **Une seule résolution embarquée par ressource** ; Flutter réduit au décodage (`cacheWidth`). Pas de variantes 1.5x/2x/3x. **Contrainte de production** (fixée dans `ART_DIRECTION_REQUIREMENTS.md` § 1.1) : ChatGPT ne produit que 1024×1024, 1536×1024 et 1024×1536, sans agrandissement. La « tablette ×2 » (2560×1600 px) n'est donc atteinte que pour les petits éléments ; les décors plein écran sont légèrement agrandis sur tablette (§ 7.1).
3. **Les textes, chiffres, lettres, syllabes, boutons interactifs et éléments dynamiques restent rendus par Flutter**, jamais dans les images.
4. **Toute animation est faite par nous dans Flutter** à partir de calques séparés (aucun Rive/Lottie/Spine fourni par ChatGPT).
5. **Aucune photo réelle de Kenza ou de Zakaria dans le dépôt** (§ 11).

---

## 1. Arborescence `assets/graphics/`

```
assets/graphics/
  manifest.json                     # généré par le script (§ 10), jamais édité à la main
  CREDITS.md                        # provenance par lot (outil, date, lot), licences
  characters/
    luna/        luna_tq_corps.webp, luna_tq_tete.webp, luna_tq_yeux_ouverts.webp, luna_tq_bouche_ouverte.webp…, rig.json
    kenza/       kenza_tq_corps.webp, kenza_tq_cheveux_long_avant.webp, kenza_couronne_diademe.webp…, rig.json
    zakaria/     zakaria_dort_corps.webp, bulle_avant.webp…, rig.json
    pnj/<nom>/   pistache/, radis/, plume/, reine/…  (un dossier par personnage ou gardien)
  worlds/
    carte/                 carte_tile_01.webp, carte_tile_02.webp, scene.json
    chateau_kenza/         chateau_kenza_bg.webp, chateau_kenza_mid.webp, chateau_kenza_near.webp, scene.json
    jardin_lettres/  foret_sons/  gare_syllabes/  academie_ecriture/  bibliotheque/
    village_maths/   grotte_enigmes/  ile_tresors/  palais_recompenses/  tour_zakaria/
  games/
    commun/                carte_choix.webp, carte_dos.webp, case_vide.webp…
    <activity_id>/         peche_lettres/peche_lettres_poisson.webp, train_syllabes/train_syllabes_wagon.webp…
  ui/
    boutons/  cadres/  bulles/  barres/  progression/  fx/      # fx = petits sprites d'effets
  icons/
    activites/<activity_id>.webp   lieux/  trophees/  navigation/  props/<propkind>.webp
  items/
    robes/  couronnes/  baguettes/  coiffures/  luna_accessoires/  decorations_chateau/  jardin/  objets_magiques/
  themes/
    princesses/  licornes/  neiges/  sirenes/  fees/  bonbons/
      ambiance/  (sky.webp, far.webp, fx_*.webp)   worlds/<monde>/… (surcharges)   props/…
  story/
    scenes/<scene_key>/    # castle, garden, sea, sky, snow, forest, cave, library, village, candy
    histoires/<story_id>/  # illustrations propres à une histoire (P2)
    narration/             # bulle de cristal, réveil de Zakaria, clés (cinématiques)
```

Règles :

- **Un dossier = une entrée `assets:` dans `pubspec.yaml`** (Flutter ne parcourt pas les sous-dossiers). Le bloc est **généré** par le script entre deux marqueurs (`# >>> graphics (généré)` / `# <<< graphics`) pour qu'aucun dossier ne soit oublié.
- `themes/<t>/` reproduit l'arborescence standard pour les surcharges (§ 6).
- L'existant reste en place : `assets/images/words/` (OpenMoji, conservé) n'est pas déplacé.
- **À harmoniser** : `ART_DIRECTION_REQUIREMENTS.md` (§ 1.8) range les personnages dans `assets/images/characters/<perso>/`. Ce plan propose une racine unique `assets/graphics/` pour toutes les nouvelles ressources (un seul manifeste, un seul script) ; il faut retenir l'une des deux avant le premier lot.

### Convention de nommage

- Caractères : `[a-z0-9_]` uniquement, pas d'accent, pas d'espace, pas de majuscule. Expression : `^[a-z0-9]+(_[a-z0-9]+)*\.(webp|png|svg)$`.
- **Identifiant = chemin relatif sans extension** : `characters/luna/luna_tq_bouche_ouverte`. Le nom de fichier commence par son sujet (`luna_`, `kenza_`, `peche_lettres_`) pour rester unique même hors de son dossier.
- Suffixes de rôle : `_bg` (fond plein cadre opaque), `_far`, `_mid`, `_near` (plans de parallaxe), `_fg` (premier plan), `_tile_NN` (tuiles), `_icon`.
- Suffixes d'état : `_open` / `_closed`, `_on` / `_off`, `_ruine` / `_restaure`, `_empty` / `_full`.
- Personnages : convention de `ART_DIRECTION_REQUIREMENTS.md` § 1.8, `<perso>_<orientation>_<pièce>[_<variante>]` en français (`f` = face, `tq` = 3/4 droite), ex. `kenza_tq_bras_d_haut`, `luna_tq_yeux_fermes`. La correspondance avec les valeurs stockées par le code est une table du `rig.json` (ex. `HairStyle.bun` → `chignon`, `CrownStyle.tiara` → `diademe`), car les sauvegardes gardent les noms anglais.
- Autres ressources : quand une valeur existe déjà dans le code ou les sauvegardes, on la reprend en snake_case pour une correspondance directe (`icons/props/chest_closed` ↔ `PropKind.chestClosed`, `items/decorations_chateau/pond_swans` ↔ clé `pond_swans`, `icons/activites/peche_lettres` ↔ id d'activité).
- Pas de numéro de version dans le nom : une nouvelle version remplace le fichier sous le même identifiant (historique dans git et `CREDITS.md`).
- Format livré : PNG (ou WebP) ; format embarqué : **WebP** (converti par le script, § 10). SVG accepté seulement pour des icônes plates conformes au § 9.

---

## 2. Registre central d'assets

### 2.1 Manifeste `assets/graphics/manifest.json`

Généré par `tools/graphics/check_assets.py --apply` à partir des fichiers réellement présents. Exemple :

```json
{
  "version": 1,
  "generated": "2027-01-10T14:02:00Z",
  "images": {
    "characters/luna/luna_tq_tete": {
      "path": "assets/graphics/characters/luna/luna_tq_tete.webp",
      "size": [612, 540], "alpha": true, "bytes": 81234,
      "canvasPos": [706, 92],
      "lot": "lot_03", "sha1": "…"
    },
    "icons/activites/peche_lettres": {
      "path": "assets/graphics/icons/activites/peche_lettres.webp",
      "size": [512, 512], "alpha": true, "bytes": 38811,
      "anchor": [0.5, 0.5], "hit": {"circle": [0.5, 0.5, 0.46]}
    },
    "ui/cadres/carte_choix": {
      "path": "assets/graphics/ui/cadres/carte_choix.webp",
      "size": [384, 384], "alpha": true, "slice": [96, 96, 96, 96], "tint": "theme.secondary"
    }
  },
  "scenes": ["worlds/jardin_lettres", "worlds/chateau_kenza"],
  "rigs": ["luna"]
}
```

Champs : `size` (px), `alpha`, `bytes`, `anchor` (point d'ancrage normalisé 0..1, défaut centre ; bas-centre `[0.5, 1]` pour tout ce qui « se pose » au sol), `hit` (zone tactile déclarée : rectangle ou cercle normalisé — on ne teste jamais la transparence au pixel), `slice` (insets 9-slice en px → `Image.centerSlice`), `tint` (calque neutre teinté à l'exécution, § 5.4), `canvasPos` (position d'une partie de personnage dans son canevas de référence, calculée par le script).

Les descriptions de scènes (`worlds/*/scene.json`) et de rigs (`characters/*/rig.json`) sont des JSON écrits et relus par Claude, référencés par le manifeste.

### 2.2 Classe Dart `AssetRegistry` (proposée : `lib/ui/graphics/asset_registry.dart`)

```dart
class GraphicAsset {
  final String id, path;
  final Size size;
  final bool alpha;
  final Alignment anchor;
  final Rect? centerSlice;
  final String? tint;      // 'theme.primary' | 'look.mane1' | null
  final Offset? canvasPos;
}

class AssetRegistry {
  /// Charge manifest.json, scenes et rigs ; recoupe avec AssetManifest
  /// (fichiers réellement embarqués). Ne lève jamais : registre vide en cas d'erreur.
  static Future<AssetRegistry> load(AssetBundle bundle);
  static final AssetRegistry empty;

  GraphicAsset? find(String id, {String? theme});   // résolution avec thème (§ 6)
  bool has(String id, {String? theme});
  ImageProvider? provider(String id, {String? theme, int? cacheWidth});
  SceneDef? scene(String id, {String? theme});       // null si un calque obligatoire manque
  RigDef? rig(String id);                            // null si une partie obligatoire manque
  Future<void> precache(BuildContext context, Iterable<String> ids, {String? theme});
  GraphicsReport get report;                         // livrés / attendus / replis utilisés
}
```

- Chargé dans `main()` à côté de `ContentSources.fromAssets()`, exposé par un `graphicsProvider` Riverpod surchargé dans `ProviderScope` (même schéma que `appProvider`, `lib/app/providers.dart`).
- **Recoupement obligatoire avec `AssetManifest.loadFromAssetBundle(rootBundle)`** : une entrée du manifeste dont le fichier n'est pas embarqué (dossier oublié dans `pubspec.yaml`) est ignorée → repli, au lieu d'une erreur de chargement.
- Manifeste absent ou illisible → `AssetRegistry.empty` → toute l'application tourne sur l'art programmatique actuel.

### 2.3 Repli automatique : points d'insertion uniques

On ne modifie pas les 54 appels `Prop(kind: …)` du code : on modifie **les widgets de base**, qui consultent le registre.

| Widget existant | Comportement proposé | Repli |
|---|---|---|
| `Prop(kind:)` (`props.dart`) | cherche `icons/props/<kind>` | `PropPainter` actuel |
| `SceneryBackground.themed(kind:)` (`scenery.dart`) | devient le repli de `LayeredScene(scene: …)` | `SceneryPainter` actuel |
| `LunaWidget` (`luna.dart`) | `CharacterView(rig: 'luna', …)` si le rig est **complet** | `LunaPainter` actuel |
| `PrincessAvatar` (`princess.dart`) | `CharacterView(rig: 'kenza', …)` si complet | `PrincessPainter` actuel |
| `CastleView` (`castle.dart`) | château en calques si les 24 états + décorations livrées sont présents | `CastlePainter` actuel |
| `RoundIconButton`, `ChoiceCard`, `SpeechBubble`, `StarCounter` | cadres 9-slice / icônes illustrées | `BoxDecoration` actuelles |

Widget générique pour tout nouvel usage :

```dart
GraphicImage('icons/activites/peche_lettres', size: 54,
    fallback: (context) => Prop(kind: PropKind.fish, size: 54));
```

Implémentation : `Image(image: ResizeImage.resizeIfNeeded(cacheW, null, AssetImage(path)), gaplessPlayback: true, errorBuilder: (_, _, _) => fallback(context))` ; si `find` renvoie `null`, `fallback` directement.

Règle de cohérence : **un personnage ou un château n'est jamais mi-illustré, mi-programmatique**. Le rig n'est activé que lorsque toutes ses parties obligatoires sont présentes (`RigDef.required`) ; sinon repli complet. Pour les icônes et objets, le mélange est accepté pendant la transition.

Diagnostic : une ligne « Ressources graphiques : N livrées / M attendues, K replis » dans la section « Sauvegarde et données » de l'espace parents (et la liste détaillée en mode debug) pour que Marwen voie ce qui est intégré.

---

## 3. Système de calques : `LayeredScene`

### 3.1 Pile de calques (de l'arrière vers l'avant)

| # | Calque | Contenu | Rendu |
|---|---|---|---|
| 1 | Fond | `<monde>_bg` plein cadre opaque, ou ciel du thème | `RawImage`/`Image` en `cover` selon la transformation de scène |
| 2 | Plans de parallaxe | `_far`, `_mid`, `_near` : calques transparents, rognés par le script (ou placés par `dest`, § 7.1) | même transformation + décalage de parallaxe ; chaque plan dans un `RepaintBoundary` |
| 3 | Personnages | Luna, Kenza, Zakaria, PNJ (`CharacterView`) | positionnés sur des ancres de la scène |
| 4 | Objets interactifs | portails d'activités, coffres, objets à toucher | **widgets Flutter** positionnés sur ancres, zone tactile ≥ 64 pt déclarée (`hit`) |
| 5 | Effets | particules (étincelles, flocons, bulles, pétales), lueurs | `CustomPainter` + `Canvas.drawAtlas` sur une feuille de sprites `ui/fx/` ; désactivé si `reduceMotion` |
| 6 | Interface Flutter | barres, boutons, textes, bulles de Luna | **hors transformation**, dans `SafeArea`, mise en page Flutter normale |

API proposée :

```dart
LayeredScene(
  scene: 'worlds/jardin_lettres',
  theme: app.theme.id,
  reduceMotion: app.parent.reduceMotion,
  parallax: ParallaxDriver.ambient(),           // ou .scroll(controller) pour la carte
  characters: {'luna': CharacterView(rig: 'luna', mood: mood)},
  objects: {'portail_1': ActivityPortal(id: 'coffres_secrets')},
  fallback: SceneryBackground.themed(kind: t.scene),
  child: SafeArea(child: …),                     // calque 6
)
```

### 3.2 Description de scène (`worlds/<monde>/scene.json`)

```json
{
  "id": "worlds/jardin_lettres",
  "design": [1536, 1024],
  "focus": [0.5, 0.62],
  "extend": {"top": "#BFD9FF", "bottom": "#8FCF8A"},
  "layers": [
    {"img": "worlds/jardin_lettres/jardin_lettres_bg",   "role": "bg",  "parallax": 0.0, "themable": true, "required": true},
    {"img": "worlds/jardin_lettres/jardin_lettres_far",  "role": "far",  "parallax": 0.15, "themable": true},
    {"img": "worlds/jardin_lettres/jardin_lettres_near", "role": "near", "parallax": 0.5}
  ],
  "anchors": {
    "luna":      {"pos": [330, 850], "portrait": [610, 880]},
    "kenza":     {"pos": [480, 860]},
    "portail_1": {"pos": [700, 640], "size": 180},
    "portail_2": {"pos": [980, 680], "size": 180}
  },
  "reserved": {"topPt": 80, "bottomLeftPt": [150, 150]}
}
```

Coordonnées en **pixels du canevas de conception**, qui est la toile native paysage de ChatGPT (1536×1024, rapport 3:2). Les plans `far`/`near` sont livrés **sur la même toile 1536×1024, à leur place** (comme les calques de personnages) ; le script les rogne et enregistre leur position (`canvasPos`) : aucune coordonnée à saisir. Exception : un plan généré isolément porte un champ `"dest": [x, y, largeur, hauteur]`. `reserved` = zones couvertes par l'interface, **en points d'écran** (elles ne bougent pas avec le décor) : barre du haut (60 pt + marges) et Luna en bas à gauche de `GameScreen` (92–130 pt). Aucun élément important du décor ni aucune ancre interactive ne doit s'y trouver une fois la scène projetée.

### 3.3 Transformation, zones de sécurité, responsive

Transformation unique partagée par les calques 1 à 5 (c'est ce qui garde les plans alignés entre eux) :

- échelle `s = max(W / 1536, H / 1024)` (`BoxFit.cover`) ;
- décalage `ox = (W − 1536·s) · fx`, `oy = (H − 1024·s) · fy` où `(fx, fy)` = `focus` de la scène ;
- point de conception `p` → écran `o + s·p` ; parallaxe : `+ parallax · d(t)` (dérive lente ±8 px de conception, période ~20 s, ou défilement de la carte).

Ce qui reste visible du canevas 1536×1024 selon l'écran (orientation libre, `AndroidManifest.xml` n'impose rien) :

| Écran | Rapport | Zone visible du canevas |
|---|---|---|
| Tablette 3:2 paysage | 1,5 | 1536×1024 (tout) |
| Tablette 16:10 paysage | 1,6 | 1536×960 (−32 px en haut et en bas) |
| Tablette 4:3 paysage | 1,33 | 1365×1024 (−85 px à gauche et à droite) |
| Navigateur 16:9 | 1,78 | 1536×864 |
| Téléphone 20:9 paysage | 2,22 | 1536×691 (−166 px en haut et en bas) |
| Tablette 3:4 portrait | 0,75 | 768×1024 |
| Téléphone 9:20 portrait | 0,45 | 461×1024 (bande centrale autour de `focus.x`) |

Zones de sécurité imposées aux illustrateurs (à reporter dans chaque fiche de l'inventaire) :

- **Zone sûre paysage** : rectangle central **1365×691** (x 85→1451, y 166→857, pour `focus` = centre ; décalé avec `focus`) : tout élément identifiable du décor (château, tour, portail, bulle de Zakaria) y est entièrement contenu.
- **Bande portrait** : 461 px centrés sur `focus.x`. Le décor plein cadre n'a pas à y tenir : en portrait, les éléments importants sont des **calques séparés** repositionnés par leurs ancres `portrait` (ou ramenés dans la zone visible avec une marge de 24 pt).
- **Zones réservées** à l'interface : bande haute 80 pt ; coin bas-gauche 150×150 pt (Luna de `GameScreen`) ; vérifiées par test à chaque taille d'écran (§ 10.3).

Letterboxing : pour ce qui doit être vu en entier (illustration d'histoire 3:2, château, diplôme), `BoxFit.contain` centré ; l'espace restant est rempli par les couleurs `extend` de la scène (dégradé), **jamais de bandes noires**. Au-delà d'une échelle physique `s × devicePixelRatio` de 2 (grands écrans Web, 4K), on cesse d'agrandir et on letterboxe, pour éviter le flou.

Interactions : les objets tactiles sont des widgets Flutter placés aux ancres ; la taille tactile ne descend jamais sous 64 pt quelle que soit l'échelle (règle existante de `common.dart`).

### 3.4 Accueil : carte du royaume

L'accueil actuel est une liste (audit § 1). La carte illustrée proposée est un `LayeredScene` à défilement horizontal composé de **tuiles** `worlds/carte/carte_tile_NN` de 1536×1024 qui se raccordent bord à bord (chaque tuile générée en reprenant le bord de la précédente ; raccord vérifié à la relecture), chargées à la demande. La liste actuelle reste le mode de repli et le mode « animations réduites » si on le souhaite.

---

## 4. Correspondance mondes ↔ activités

La répartition fait autorité dans `STORYBOARD.md` (§ 3.2) ; elle est reprise ici pour l'architecture. Elle remplace le champ `scene` aujourd'hui ignoré (E3) par un champ `world` dans `ActivityDef` (dossier `worlds/<world>/`).

| Monde (dossier) | Activités |
|---|---|
| `jardin_lettres` | `peche_lettres`, `coffres_secrets`, `memory_mots` |
| `foret_sons` | `foret_rimes`, `dragon_sons`, `labyrinthe`, `memory_sonore` |
| `gare_syllabes` | `train_syllabes`, `bulles`, `mot_disparu` |
| `academie_ecriture` | `baguette_tracer`, `dictee_fee`, `atelier_lettres`, `puzzle_phrases` |
| `bibliotheque` | `histoires`, `livre_phrases`, `chronologie` |
| `village_maths` | `panier_pommes`, `marchand`, `pont_calculs`, `escaliers`, `nombres_chateau` |
| `grotte_enigmes` | `puzzle_geo`, `jardin_suites`, `detective` |
| `ile_tresors` | `chasse_tresor` (+ révisions espacées ; la « quête du jour » citée par le storyboard **n'existe pas encore** dans le code, audit E7) |
| `chateau_kenza` | `ordres_reine` ; écran Château (12 parties, décorations) |
| `palais_recompenses` | garde-robe, trophées, diplômes, jardin |
| `tour_zakaria` | `mots_magiques` ; bulle de cristal |

Total : 28 activités, chacune dans un seul monde.

## 5. Personnages en calques et rig Dart

### 5.1 Découpage demandé

Chaque personnage est livré **en parties séparées sur un même canevas de référence transparent** (toutes les parties d'un personnage ont exactement la même taille de canevas, chaque partie à sa place) ; le script rogne chaque partie et enregistre sa position (`canvasPos`). C'est la façon la plus sûre d'obtenir des parties alignées.

La liste exacte des fichiers, toiles, pivots et expressions est fixée dans `ART_DIRECTION_REQUIREMENTS.md` (§ 1.8 et fiches A à C, gardiens). Ce plan en reprend les toiles et indique ce que le rig exige :

| Personnage | Toile (ART_DIRECTION) | Obligatoire pour activer le rig | Usage du rig |
|---|---|---|---|
| Luna | 1536×1024, sabots à y = 920 | `luna_tq_corps`, 4 pattes, `luna_tq_tete`, `luna_tq_corne`, crinières avant/arrière, queue, yeux `ouverts` + `fermes`, bouches `fermee_sourire`, `mi_ouverte`, `ouverte`, `o` | Yeux ×6 et bouches ×4 en **emplacements** (échange d'image) ; crinière/queue en deux tons teintables (`_t1`, `_t2`) |
| Kenza | 1024×1536, pieds à y = 1380 | `kenza_tq_corps`, `_tete`, `_robe`, `_robe_garniture`, bras bas ×2, cheveux avant/arrière du style courant, `expr_sourire`, `expr_clignement` | Kenza ne parle pas : les 6 expressions sont des calques de visage complets échangés ; bras interchangeables (bas, haut, tenir, cœur, tendu) |
| Zakaria | endormi 1536×1024 ; debout 1024×1536 ; bulle 1024×1024 | endormi : `zakaria_dort_corps`, `_tete`, `expr_sourire` + bulle (`bulle_arriere`, `bulle_avant`, `bulle_voile`, `bulle_coussin_nuage`) | Respiration, flottement, voile qui s'estompe selon la progression ; `_murmure` pendant les répliques |
| Gardiens et PNJ | 1024×1536 ou 1024×1024 | kit standard : corps, tête, 3 expressions, 2 bras/ailes | `expr_parle` en alternance avec `expr_sourire` quand la voix parle |
| Dragon du tri (Pistache) | 1024×1024 | corps, tête, expressions dont `miam` (gueule grande ouverte) | Le « croque » de `dragon_sons` devient un vrai changement de bouche (E11) |

Rappels côté intégration : les parties d'une pose sont sur la même toile à leur place (le script vérifie l'égalité des toiles et rogne) ; recouvrement aux articulations (environ 10 % de la longueur, demandé dans les prompts) pour qu'aucun trou n'apparaisse en rotation ; pas d'ombre au sol dans les images (Flutter dessine l'ellipse qui suit les sauts, comme `LunaPainter` aujourd'hui) ; orientation 3/4 toujours vers la droite, le côté gauche s'obtient par `scaleX = −1` (attention aux accessoires asymétriques).

### 5.2 Fichier de rig (`characters/<nom>/rig.json`)

```json
{
  "id": "luna",
  "canvas": [1536, 1024],
  "ground": [768, 920],
  "parts": [
    {"id": "queue", "img": "characters/luna/luna_tq_queue_t1", "parent": "corps", "pivot": [470, 610], "z": 0},
    {"id": "corps", "img": "characters/luna/luna_tq_corps", "pivot": [768, 900], "z": 2},
    {"id": "tete", "img": "characters/luna/luna_tq_tete", "parent": "corps", "pivot": [860, 560], "z": 5},
    {"id": "yeux", "slot": ["luna_tq_yeux_ouverts", "luna_tq_yeux_fermes", "luna_tq_yeux_joie", "luna_tq_yeux_reflexion", "luna_tq_yeux_ecoute", "luna_tq_yeux_clin"], "parent": "tete", "z": 7},
    {"id": "bouche", "slot": ["luna_tq_bouche_fermee_sourire", "luna_tq_bouche_mi_ouverte", "luna_tq_bouche_ouverte", "luna_tq_bouche_o"], "parent": "tete", "z": 7}
  ],
  "attach": {"sommet_tete": {"parent": "tete", "pos": [900, 260]}, "cou": {"parent": "corps", "pos": [840, 620]}},
  "tint": {"luna_tq_criniere_avant_t1": "look.mane1", "luna_tq_criniere_avant_t2": "look.mane2", "luna_tq_corps": "look.body"},
  "required": ["queue", "corps", "tete", "yeux", "bouche"]
}
```

Les positions des pivots sont saisies par Claude puis ajustées sur un écran de réglage **réservé au mode debug** (`/debug/rig`, non routé en release) : affichage des pivots, curseurs, export JSON. C'est l'étape où l'alignement des parties générées est vérifié.

### 5.3 Moteur d'animation (proposé : `lib/ui/graphics/rig/`)

- `RigPainter` : un seul `CustomPainter` par personnage qui dessine les parties (`canvas.save/translate/rotate/scale` + `drawImageRect`) dans l'ordre `z`, à partir des `ui.Image` décodées une fois par le registre. Même architecture que `LunaPainter` aujourd'hui, horloge `ArtClock` réutilisée, `RepaintBoundary`.
- `RigClip` : pistes `(partie, propriété ∈ {rotation, dx, dy, scaleX, scaleY, opacité, slot}, images clés, Curve)`, en boucle ou ponctuel.
- `RigController` : superpose des couches (respiration + humeur + clignement + bouche + action ponctuelle) ; rotations/translations additives, échelles multiplicatives.

Couches et valeurs de départ (reprises des réglages actuels de `luna.dart` pour garder le même caractère) :

| Animation | Réalisation | Valeurs |
|---|---|---|
| Respiration | `body.scaleY` 1 ± 0,012 (pivot au sol), `head.dy` ± 6 px | période 3,2 s ; 4,2 s endormie |
| Clignement | emplacement `yeux` : ouverts → fermes (90 ms, avec `scaleY` 0,85 de la tête des yeux pendant la transition pour l'adoucir) → ouverts | intervalle aléatoire 2,5–5,5 s, double clignement 15 % |
| Parole | emplacement `bouche` piloté par `AudioManager.speaking` (`ValueNotifier<bool>`, `audio_manager.dart` l. 48) | à `true` : enchaînement pseudo-aléatoire mi_ouverte / ouverte / o / mi_ouverte… toutes les 90–140 ms, 15 % de fermetures brèves (120 ms) comme les micro-pauses actuelles ; à `false` : retour à `fermee_sourire` en ≤ 80 ms ; léger hochement de tête ±1,5° |
| Écoute (`listening`) | tête inclinée 7°, oreilles vers l'avant | oscillation ±1,4° sur 2,6 s |
| Réflexion (`thinking`) | yeux `reflexion`, tête −4°, bulle de pensée (calque effet) | — |
| Joie (`happy`) | yeux `joie`, petit rebond 8 px | 2 s |
| Célébration (`celebrating`) | saut 16 % de la hauteur, écrasement/étirement à l'atterrissage (scaleY 0,92 / 1,06), étincelles | 0,9 s en boucle |
| Encouragement (`encouraging`) | hochement 3°, yeux `clin` une fois, bouche `fermee_sourire` | période 1,1 s |
| Sommeil (`sleeping`) | pose `luna_couchee_corps`, yeux `fermes`, tête +5°, « zzz » (effet) | respiration 4,2 s |
| Danse (nouveau, fin d'activité) | bascule ±6°, petits sauts, queue ±12° | 0,5 s par pas, 4 s |
| Salut (Kenza, nouveau) | bras droit rotation −20°→+15° | 3 allers-retours |

Les 8 humeurs `LunaMood` existantes sont reprises telles quelles : aucun code d'écran ne change (`GameScreen` passe déjà `mood` et `talking`). `reduceMotion` : ni saut, ni danse, ni balancement, ni particules ; on garde le clignement et une alternance lente de la bouche pendant la parole (à confirmer par Marwen).

**Pas de synchronisation labiale phonétique.** Amélioration possible (P2, non engagée) : les voix étant pré-générées, `tools/audio/` pourrait calculer une enveloppe d'amplitude (RMS toutes les 40 ms) par fichier MP3 ; `AudioManager` exposerait le clip courant et sa position (`onPositionChanged` d'audioplayers) et l'ouverture de bouche suivrait l'enveloppe. La voix système de secours (`flutter_tts`) n'a pas d'enveloppe : retour au cycle pseudo-aléatoire.

### 5.4 Personnalisation (garde-robe) avec des images

Aujourd'hui tout est recolorable (audit § 4.5). Avec des illustrations :

- **Couleurs** (robe : 8 couleurs hex de `shopItems` ; cheveux : 8 ; crinières et corps de Luna : 5 préréglages) : parties livrées **en couleur par défaut, sans motif** (`ART_DIRECTION_REQUIREMENTS.md` § 1.4) ; le script de lot en dérive une version en niveaux de gris clairs (luminance conservée), teintée à l'exécution (`Paint.colorFilter = ColorFilter.mode(couleur, BlendMode.modulate)`). La couleur par défaut s'affiche avec le fichier d'origine ; un seul fichier gris embarqué en plus. Le jeu « arc-en-ciel » de Luna n'est pas teinté (fichiers `_aec`).
- **Formes** (5 coiffures, 4 couronnes, 4 baguettes, 6 accessoires de Luna, 12 décorations du château, 8 objets du jardin) : une image par variante, reliée à la valeur déjà stockée par la table du `rig.json` (`HairStyle.bun` → `kenza_tq_cheveux_chignon_avant`/`_arriere`).
- **Couleur de peau** (7 préréglages) : la teinte de calques donne des résultats médiocres sur la peau. Si Kenza est dessinée d'après sa photo, l'onglet « Couleur de peau » perd son sens. **Décision à prendre par Marwen** : (a) supprimer les onglets peau/cheveux pour Kenza illustrée, ou (b) livrer `kenza_<o>_tete`, bras et corps en 7 variantes (coût ×7 sur ces parties). `ART_DIRECTION_REQUIREMENTS.md` prévoit la teinte de la peau : à tester sur un premier lot avant de généraliser.

### 5.5 Rive : quand et comment

Le Dart rig couvre : rotations, translations, échelles, échanges d'images, teintes. Il ne couvre pas la **déformation de maillage** (crinière ou robe qui ondulent, queue souple) ni l'édition visuelle de machines à états.

- Rive serait utile pour Luna seulement, si le premier essai sur appareil montre un rig trop raide.
- Construction : on importerait **nos propres calques PNG** (les mêmes parties) dans l'éditeur Rive, on y poserait os et maillages, puis on exporterait un `.riv` lu par le paquet `rive` (à ajouter).
- Limites à connaître : l'éditeur Rive est une application graphique avec compte ; le format `.riv` est binaire et **Claude ne peut pas le produire de façon fiable par du code** : l'animation devrait être faite à la main dans l'éditeur. Le moteur Rive ajoute du poids et, sur le Web, un module wasm à mettre en cache pour le hors ligne.
- Recommandation : **pas de Rive en V1.1**. Le rig Dart est le chemin par défaut ; on réévaluera après validation de la DA et des premiers tests.

---

## 6. Thèmes : jeux de ressources avec héritage

Identifiants des thèmes : `princesses`, `licornes`, `neiges`, `sirenes`, `fees`, `bonbons`. Le code actuel a `foret` à la place de `fees` (E10) : migration à prévoir dans `Profile.fromJson` (`'foret'` → `'fees'`) **avant** tout renommage, sinon `themeById` bascule silencieusement l'enfant sur `princesses`.

Résolution d'un identifiant `id` avec le thème `t` (méthode `find`) :

1. `themes/<t>/<id>` (surcharge exacte, ex. `themes/neiges/worlds/jardin_lettres/jardin_lettres_far`) ;
2. pour un calque `themable` de rôle `bg`/`far` : `themes/<t>/ambiance/<rôle>` (ambiance commune du thème) ;
3. `<id>` (ressource par défaut, neutre) ;
4. repli programmatique.

Ce qu'un thème change réellement, pour tenir dans le budget (§ 7) :

- **Ambiance** : ciel/fond lointain (`themes/<t>/ambiance/sky`, `far`), couleurs `extend`, particules propres (pétales et cœurs ; étoiles et arcs-en-ciel ; flocons ; bulles ; poussière de fée ; vermicelles), musique (existant).
- **Habillage** : petits objets de décor posés sur les ancres libres des scènes (`themes/<t>/props/*` : sucres d'orge, coquillages, cristaux de glace, champignons de fée…).
- **Couleurs** : cadres, boutons et rubans d'interface teintés par `KingdomTheme` (`primary`, `secondary`, `accent`) via le champ `tint`.
- **Château** : toits et drapeaux teintés (les 5 `CastlePalette` deviennent des teintes), plus 1 surcharge optionnelle par thème.
- Les plans `mid`/`near` qui portent l'identité d'un monde (la gare, la bibliothèque) **ne sont pas** redessinés par thème : 11 mondes × 6 thèmes × 4 plans serait hors budget.

---

## 7. Performance, mémoire, poids

### 7.1 Dimensions maîtresses (une seule résolution)

| Catégorie | Toile livrée (native ChatGPT) | Taille embarquée | Fond | Poids WebP visé |
|---|---|---|---|---|
| Fond de monde `_bg`, tuile de carte | 1536×1024 | 1536×1024 | opaque | ≤ 450 Ko |
| Plan de parallaxe `_far`/`_mid`/`_near` | 1536×1024 (à sa place) | rogné | transparent | ≤ 300 Ko |
| Calque de personnage | 1024×1536, 1536×1024 ou 1024×1024 (à sa place) | rogné | transparent | ≤ 200 Ko (règle ART_DIRECTION) |
| Icône (activité, lieu, trophée, `Prop`) | 1024×1024 | réduit à 512×512 | transparent | ≤ 60 Ko |
| Objet (garde-robe, jardin, décoration) | 1024×1024 | réduit à 512×512 | transparent | ≤ 60 Ko |
| Cadre d'interface 9-slice | 1024×1024 | réduit à 384×384 | transparent | ≤ 30 Ko |
| Sprite d'effet | 1024×1024 (planche de 16 sprites) | réduit à 128×128 par sprite | transparent | ≤ 10 Ko chacun |
| Illustration d'histoire | 1536×1024 | 1536×1024 | opaque | ≤ 450 Ko |

Conversion : WebP qualité 90 pour les personnages (règle ART_DIRECTION), 85 pour les décors, sans perte pour les aplats si plus léger. Sources PNG conservées hors dépôt (dossier de lot), pas dans l'APK.

Netteté sur tablette : un fond de 1536 px affiché sur 2560 px physiques est agrandi ×1,67, ce qui adoucit les contours (sensible surtout pour la direction 3, contours épais). Parades, par ordre de préférence : (1) plans générés isolément : un plan qui n'occupe que le bas du décor (sol, premier plan) peut être livré seul en remplissant sa propre toile 1536×1024, puis placé dans la scène par un rectangle `dest` (coordonnées de conception) : il garde jusqu'à 2× plus de pixels par point ; (2) éléments nets (portails, personnages, objets) en calques séparés au-dessus d'un fond qui peut rester doux ; (3) agrandissement hors ligne par un outil dédié, à décider par Marwen (non prévu par défaut). Le script n'accepte jamais une image plus petite que sa toile.

### 7.2 Budget de poids embarqué

APK actuel 182 Mo dont ~137 Mo d'audio (images : 1,6 Mo). Budget graphique proposé **≤ 60 Mo** (refus au-delà de 70 Mo) :

| Poste | Estimation |
|---|---|
| 11 mondes (bg + 3 plans) + carte (3 tuiles) | ~13 Mo |
| 6 ambiances de thème (ciel, lointain, particules, props) | ~6 Mo |
| Personnages (Kenza 61, Luna 37, Zakaria ~23 fichiers, ~10 gardiens/PNJ × 7–10) | ~20 Mo |
| Icônes, objets, interface, effets (~250 fichiers) | ~10 Mo |
| Histoires (scènes réutilisées + illustrations propres, P2) | ~8 Mo |
| **Total** | **~57 Mo** |

Le script de lot (§ 10) affiche le total courant et refuse un lot qui ferait dépasser 70 Mo. Remarque hors périmètre : recomprimer l'audio (débit ou format) ferait gagner davantage que n'importe quelle optimisation d'image.

### 7.3 Décodage et mémoire

- Taille décodée = largeur × hauteur × 4 octets : un plein cadre 1536×1024 = **6,3 Mo** en mémoire ; un personnage complet (une vingtaine de calques rognés) ≈ 10–15 Mo. D'où : **un seul plein cadre opaque par scène**, les autres plans rognés ; ciel simple possible en dégradé Flutter.
- **`cacheWidth` systématique** = largeur affichée × `devicePixelRatio`, arrondie au multiple de 64 supérieur, plafonnée à la largeur du fichier (`ResizeImage.resizeIfNeeded`) : utile surtout pour les icônes et objets 512 px affichés à 54–88 pt.
- Budget de mémoire d'images décodées : ≤ 60 Mo par écran sur téléphone, ≤ 100 Mo sur tablette ; le cache d'images Flutter (100 Mo par défaut) n'est pas augmenté.
- **Précache par écran** : à l'entrée de l'accueil, précharger Luna et la scène de l'activité suggérée ; à l'entrée d'un monde, ses calques et les icônes de ses activités (`AssetRegistry.precache`). Rien n'est préchargé au démarrage en dehors de Luna (démarrage rapide).
- Images de personnages : décodées en `ui.Image` une fois (par rig), gardées tant que le personnage est affiché ; échanges de bouche/yeux sans décodage → `gaplessPlayback` inutile dans le rig, mais requis pour `GraphicImage` dont l'image change (coffre fermé → ouvert).
- Parallaxe par `Transform.translate` sur des calques en `RepaintBoundary` : pas de re-dessin du contenu, seulement de la composition.
- Particules : `Canvas.drawAtlas` sur une planche de sprites ; au plus ~60 particules à l'écran.
- Lissage : `FilterQuality.medium` pour les réductions d'images.

### 7.4 Web hors ligne

Le hors ligne Web n'est pas commencé (n° 51). Quand le service worker sera écrit, il devra précacher `assets/graphics/**` (liste tirée de `manifest.json`), en plus de l'audio. Le build Web fait déjà 186 Mo : prévoir un pré-cache en arrière-plan avec indicateur de progression côté parents, ou un pré-cache limité (Luna, accueil, thème courant) puis à la demande.

---

## 8. Contraintes des bibliothèques actuelles (`pubspec.yaml`)

Dépendances graphiques présentes : `flutter_svg ^2.6.0` (verrouillée 2.6.0, s'appuie sur `vector_graphics`), le moteur Flutter (`Image`, `CustomPainter`), `pdf ^3.13.1` (diplômes). **Absents** : `rive`, `lottie`, `flame`, tout paquet de capteurs (pas de parallaxe par inclinaison).

- **flutter_svg** : aucun filtre SVG (`<filter>`, `feTurbulence`, `feGaussianBlur`, `feDisplacementMap`… ignorés) ; aucune animation (SMIL `<animate>`, CSS) ; prise en charge CSS `<style>` limitée ; `<text>` dépend des polices et doit être exclu ; pas d'images matricielles intégrées. Les maquettes SVG de `/root/work/maquettes/` utilisent massivement les filtres (138 `feTurbulence`, 251 `feGaussianBlur`, 46 `feDisplacementMap`) : **elles ne sont pas réutilisables telles quelles dans l'application** ; ce sont des références visuelles. Un SVG n'est accepté que pour une icône plate qui passe la vérification du § 10.
- **`Image.asset`** : PNG, JPEG, WebP (y compris avec transparence), GIF et WebP animés décodés nativement sur Android et sur le Web (CanvasKit) ; AVIF/HEIC non. Les WebP/GIF animés ne se pilotent pas (pas de pause, pas de synchro) : **interdits pour les personnages**.
- **Assets** : dossiers non récursifs dans `pubspec.yaml` (bloc généré, § 1). Les variantes de densité 2.0x/3.0x ne sont pas utilisées (règle de résolution unique).
- **Polices** : Andika et PlaywriteFR restent les seules polices du texte enfant ; aucun texte n'est incrusté dans les images.
- **`material_ui ^1.1.0`** fournit les imports Material du projet : les widgets d'image utilisés sont ceux du SDK.

---

## 9. Règles de format pour les livraisons

- PNG 8 bits/canal RGBA (ou WebP), sRGB, sans profil exotique, sans métadonnées de lieu.
- Fond transparent **réel** (canal alpha), jamais un damier peint.
- Marge transparente de 64 px autour du sujet (aucune oreille, couronne ou queue coupée).
- Dimensions = toile native indiquée par la fiche (1024×1024, 1536×1024 ou 1024×1536), jamais agrandie.
- Calques : même toile pour toutes les parties d'une pose (ou tous les plans d'un décor), chaque partie à sa place.
- SVG (icônes plates uniquement) : sans `<filter>`, `<animate*>`, `<style>`, `<text>`, `<image>`, `<foreignObject>`, `<script>`.
- Aucun texte, chiffre, lettre ou syllabe dans les images (sauf lettrage décoratif explicitement prévu par la fiche, ex. enseigne illisible stylisée).

---

## 10. Processus de livraison par lots

### 10.1 Dépôt

- Marwen dépose chaque lot dans le dossier partagé : `/mnt/project-files/graphics-inbox/lot_NN_AAAAMMJJ/` (fichiers nommés selon l'inventaire, `notes.txt` facultatif). Montage réseau : toujours avec la barre oblique finale, et **pas de recherche récursive** : le script lit seulement le dossier du lot désigné.
- Ce dossier est hors du dépôt git. Les PNG sources y restent (archives).

### 10.2 Script de vérification `tools/graphics/check_assets.py` (à écrire)

Python 3 + Pillow (déjà utilisé par `tools/icons/make_icons.py`). Usage :

```
python3 tools/graphics/check_assets.py /mnt/project-files/graphics-inbox/lot_03_20270110/            # vérifier
python3 tools/graphics/check_assets.py /mnt/project-files/graphics-inbox/lot_03_20270110/ --apply    # intégrer
```

Le script copie d'abord le lot dans un dossier de travail local (le montage réseau est lent), puis contrôle chaque fichier :

| Contrôle | Règle | Échec |
|---|---|---|
| Nommage | expression du § 1 ; identifiant présent dans l'inventaire machine (`docs/graphics/inventory.json`, exporté de l'inventaire des ressources) | rejet |
| Format | PNG/WebP/SVG ; JPEG/HEIC refusés (politique photos, § 11) | rejet |
| SVG | balises interdites du § 9 | rejet |
| Dimensions | = toile native attendue par la fiche (1024×1024, 1536×1024, 1024×1536) ; réduction Lanczos vers la taille embarquée (§ 7.1) ; autre taille → refus | rejet |
| Transparence attendue | mode RGBA ; ≥ 98 % des pixels de la bordure (8 px) à alpha 0 ; pas entièrement opaque | rejet |
| Faux damier | détection d'alternance régulière de deux gris clairs (blocs 8–32 px) dans les zones supposées vides | rejet |
| Opacité attendue | aucun pixel à alpha < 255 | avertissement + aplatissement |
| Marges | boîte englobante du sujet à ≥ 64 px des bords (règle ART_DIRECTION) | avertissement |
| Calques (personnages, plans de décor) | même toile que les autres calques de la pose ; marge vide de 64 px ; rognage automatique ; `canvasPos` enregistré ; version grise dérivée pour les calques teintables | rejet si toile différente |
| Couleur | conversion sRGB 8 bits, suppression des métadonnées EXIF/XMP | — |
| Poids | après WebP, ≤ budget de la catégorie (§ 7.1) ; total projet ≤ 60 Mo | avertissement / rejet au-delà de 60 Mo |
| Doublons | empreinte perceptuelle proche d'un fichier existant sous un autre identifiant | avertissement |

Sorties : `rapport.md` et `planche_contact.png` (chaque image sur damier clair **et** sur fond sombre, avec son identifiant) écrits dans le dossier du lot pour la relecture artistique de Marwen. Code de sortie 0 (conforme), 1 (avertissements), 2 (rejets).

Avec `--apply` (uniquement si code 0 ou 1) : conversion WebP, copie dans `assets/graphics/<chemin>`, régénération de `manifest.json`, du bloc `assets:` de `pubspec.yaml` et de `CREDITS.md` (lot, date, outil de génération).

### 10.3 Intégration et tests

1. Branche `graphics/lot-NN` ; `check_assets.py --apply`.
2. Branchement du code seulement si le lot apporte un nouveau type d'usage (les remplacements simples passent par le registre sans code).
3. `flutter analyze && flutter test`, avec des tests à ajouter :
   - `test/graphics/manifest_test.dart` : chaque entrée du manifeste existe dans `AssetManifest` ; chaque `scene.json` et `rig.json` ne référence que des identifiants connus ; chaque rig déclaré complet l'est vraiment ;
   - repli : registre vide et registre partiel → les écrans s'affichent (étendre `test/art/art_smoke_test.dart` et les tests de mise en page existants) ;
   - `LayeredScene` aux tailles 412×915, 915×412, 800×1280, 1280×800, 1920×1080 : ancres dans la zone visible, cibles tactiles ≥ 64 pt, aucune ancre importante dans `reserved` ;
   - captures d'écran générées par les tests aux mêmes tailles, jointes au compte rendu du lot (relecture visuelle, pas de comparaison bloquante).
4. Validation par Marwen sur téléphone et tablette ; mise à jour de `IMPLEMENTATION_STATUS.md` et de `docs/graphics/LOTS.md` (journal des lots).
5. Remplacement d'une image validée : même identifiant, nouveau lot ; le manifeste garde `lot` et `sha1`.

Ordre technique recommandé des lots (indépendant de la DA) : (1) registre + `GraphicImage` + `Prop` branché + tests, sans aucune image ; (2) icônes des 28 activités et des 5 lieux ; (3) Luna en calques + rig ; (4) `LayeredScene` + château de Kenza + accueil ; (5) mondes un par un ; (6) Kenza, Zakaria, narration ; (7) habillages des mini-jeux ; (8) histoires.

---

## 11. Photos réelles des enfants : jamais dans le dépôt

- Les photos de Kenza et de Zakaria servent uniquement de référence à ChatGPT, transmises directement par Marwen. Elles ne passent ni par le dépôt, ni par `/mnt/project-files/graphics-inbox/`, ni par l'espace de travail de Claude. Les prompts et l'inventaire disent « photo de référence fournie séparément », sans nom de fichier.
- Ajouts prévus au `.gitignore` (aucun JPEG/HEIC n'est suivi aujourd'hui, vérifié avec `git ls-files`) :

```gitignore
# Références photo privées : jamais dans le dépôt
/references/
/graphics_inbox/
**/photos/
**/*photo*.*
*.jpg
*.jpeg
*.JPG
*.JPEG
*.heic
*.HEIC
```

- Contrôle automatique : le script de lot refuse JPEG/HEIC et toute image portant des métadonnées d'appareil photo (EXIF `Make`/`Model`) ; une étape de `ci.yml` lance le même contrôle sur tout le dépôt et échoue si un tel fichier est suivi.
- Les illustrations de Kenza et Zakaria sont des personnages dessinés : on vérifie à la relecture qu'aucune n'est une retouche photographique reconnaissable.
