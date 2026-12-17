# Plan d'intégration graphique — architecture proposée (V1.1)

Date : 17/12/2026. Statut : **proposition, rien n'est codé**. Direction artistique retenue et validée par Marwen le 17/12 : **« Aventure féerique premium »** (chibi 3D stylisé premium, visages stylisés ressemblants, `ART_DIRECTION_REQUIREMENTS.md` § 0). L'architecture ne dépend pas de la direction ; ce qui en dépend (animation de personnages raster 3D, poids) est traité aux § 5.6 et § 7.

Prérequis : lire `GRAPHICS_AUDIT.md` (état réel du code, écarts E1–E14).

Principes directeurs :

1. **Intégration lot par lot sans jamais casser l'application.** Chaque point d'affichage actuel (fond, Luna, Kenza, château, `Prop`) consulte un registre ; si l'image manque, il dessine l'art programmatique existant (aucune régression, aucun écran vide).
2. **Une seule résolution embarquée par ressource** ; Flutter réduit au décodage (`cacheWidth`). Pas de variantes 1.5x/2x/3x. **Contrainte de production** (fixée dans `ART_DIRECTION_REQUIREMENTS.md` § 1.1) : ChatGPT ne produit que 1024×1024, 1536×1024 et 1024×1536, sans agrandissement. La « tablette ×2 » (2560×1600 px) n'est donc atteinte que pour les petits éléments ; les décors plein écran sont légèrement agrandis sur tablette (§ 7.1).
3. **Les textes, chiffres, lettres, syllabes, boutons interactifs et éléments dynamiques restent rendus par Flutter**, jamais dans les images.
4. **Toute animation est faite par nous dans Flutter** à partir de calques séparés (aucun Rive/Lottie/Spine fourni par ChatGPT).
5. **Aucune photo réelle ni illustration de référence de Kenza ou de Zakaria dans le dépôt** (§ 11).
6. **Jamais de GitHub Pages ni de dépôt public** : les personnages illustrés ressemblent à de vrais enfants ; l'application et le dépôt restent privés (§ 11).
7. **Tout devient raster** : PNG livrés → WebP intégrés ; l'art programmatique actuel (`lib/ui/art/`) n'est plus que le repli.

---

## 1. Arborescence `assets/graphics/`

```
assets/graphics/
  ASSETS_MANIFEST.json              # registre embarqué, généré par le script (§ 10), jamais édité à la main
  CREDITS.md                        # provenance par lot (outil, date, lot), licences
  characters/
    luna/        luna_tq_corps.webp, luna_tq_tete.webp, luna_tq_yeux_ouverts.webp, luna_tq_bouche_ouverte.webp, luna_acc_noeud.webp…, luna_tq.rig.json, luna_vol.rig.json, luna_couchee.rig.json
    kenza/       kenza_tq_corps.webp, kenza_tq_cheveux_long_avant.webp, kenza_couronne_diademe.webp, kenza_baguette_etoile.webp…, kenza_tq.rig.json, kenza_f.rig.json
    zakaria/     zakaria_dort_corps.webp, zakaria_tq_lunettes.webp, zakaria_couronne.webp, bulle_avant.webp…, zakaria_tq.rig.json, zakaria_dort.rig.json
    pnj/<nom>/   radis/, pistache/, tchoutchou/, virgule/, plume/, madame_pomme/, lumi/, pincon/, etincelle/, pompon/, reine/, marina/, histoires/
  worlds/
    commun/                ciel_royaume.webp, ciel_soir.webp, premier_plan_royaume.webp
    carte/                 carte_tile_01.webp … carte_tile_03.webp, carte_nuages.webp, scene.json
    chateau_kenza/         chateau_kenza_far.webp, chateau_kenza_near.webp, chateau_socle.webp, chateau_partie_….webp, scene.json
    jardin_lettres/  foret_sons/  gare_syllabes/  academie_ecriture/  bibliotheque/  village_maths/
    grotte_enigmes/  ile_tresors/  palais_recompenses/  tour_zakaria/  tour_zakaria_sommet/
  games/
    commun/                carte_dos.webp, case_vide.webp, tuile_lettre.webp, livre_ouvert.webp…
    <activity_id>/         peche_lettres/peche_lettres_etang.webp, train_syllabes/train_syllabes_rails.webp…
  ui/
    boutons/  cadres/  bulles/  barres/  progression/  fx/      # fx = planches de sprites d'effets
  icons/
    activites/<activity_id>.webp   lieux/  trophees/  navigation/  props/<propkind>.webp   mots/
  items/
    decorations_chateau/  objets_magiques/
  themes/
    princesses/  licornes/  neiges/  sirenes/  fees/  bonbons/
      ambiance/  <t>_ciel.webp, <t>_premier_plan.webp, <t>_particules.webp
      worlds/<monde>/<t>_<monde>_near.webp   worlds/carte/<t>_carte_tile_NN.webp   props/<t>_<objet>.webp
  story/
    scenes/<cle>/          # ciel, neige, bonbons (fonds de page d'histoire manquants ; les autres lieux réutilisent les mondes)
    histoires/<story_id>/  # couvertures des 15 histoires (P2)
    narration/             # fragments, clés, nuages de rêve (cinématiques)
```

Règles :

- **Un dossier = une entrée `assets:` dans `pubspec.yaml`** (Flutter ne parcourt pas les sous-dossiers). Le bloc est **généré** par le script entre deux marqueurs (`# >>> graphics (généré)` / `# <<< graphics`) pour qu'aucun dossier ne soit oublié.
- `themes/<t>/` reproduit l'arborescence standard pour les surcharges (§ 6) ; **chaque fichier de thème commence par le nom du thème** (`neiges_jardin_lettres_near.webp`) pour que tous les noms restent uniques.
- Pas de dossier vide : l'arborescence ci-dessus ne contient que les dossiers de `ASSETS_INVENTORY.csv` (les robes, coiffures et accessoires de Luna sont des calques de `characters/`, les objets du jardin sont des `icons/props/`).
- L'existant reste en place : `assets/images/words/` (OpenMoji, conservé) n'est pas déplacé.
- **Racine unique** `assets/graphics/` pour toutes les nouvelles ressources, personnages compris (`assets/graphics/characters/<perso>/`, comme `ART_DIRECTION_REQUIREMENTS.md` § 1.8) : un seul manifeste, un seul script.

### Convention de nommage

- Caractères : `[a-z0-9_]` uniquement, pas d'accent, pas d'espace, pas de majuscule. Expression : `^[a-z0-9]+(_[a-z0-9]+)*\.(webp|png|svg)$`.
- **Identifiant = chemin relatif sans extension** : `characters/luna/luna_tq_bouche_ouverte`. Le nom de fichier commence par son sujet (`luna_`, `kenza_`, `peche_lettres_`) pour rester unique même hors de son dossier.
- Suffixes de rôle : `_bg` (fond plein cadre opaque), `_far`, `_mid`, `_near` (plans de parallaxe), `_fg` (premier plan), `_tile_NN` (tuiles), `_icon`.
- Suffixes d'état : `_open` / `_closed`, `_on` / `_off`, `_ruine` / `_restaure`, `_empty` / `_full`.
- Personnages : convention de `ART_DIRECTION_REQUIREMENTS.md` § 1.8, `<perso>_<orientation>_<pièce>[_<variante>]` en français (`f` = face, `tq` = 3/4 droite), ex. `kenza_tq_bras_d_haut`, `luna_tq_yeux_fermes`. La correspondance avec les valeurs stockées par le code est une table du fichier de rig (`emplacements`, § 5.2) (ex. `HairStyle.bun` → `chignon`, `CrownStyle.tiara` → `diademe`), car les sauvegardes gardent les noms anglais.
- Autres ressources : quand une valeur existe déjà dans le code ou les sauvegardes, on la reprend en snake_case pour une correspondance directe (`icons/props/chest_closed` ↔ `PropKind.chestClosed`, `items/decorations_chateau/pond_swans` ↔ clé `pond_swans`, `icons/activites/peche_lettres` ↔ id d'activité).
- Pas de numéro de version dans le nom : une nouvelle version remplace le fichier sous le même identifiant (historique dans git et `CREDITS.md`).
- Format livré : PNG (ou WebP) ; format embarqué : **WebP** (converti par le script, § 10). SVG accepté seulement pour des icônes plates conformes au § 9.

---

## 2. Registre central d'assets

### 2.1 Manifeste `assets/graphics/ASSETS_MANIFEST.json`

Un seul nom de manifeste dans tout le projet : `ASSETS_MANIFEST.json`. `docs/graphics/ASSETS_MANIFEST.json` est l'**inventaire attendu** (généré depuis `ASSETS_INVENTORY.csv` par `docs/graphics/tools/build_manifest.py`) ; `assets/graphics/ASSETS_MANIFEST.json` est le **registre embarqué**, généré par `tools/graphics/check_assets.py --apply` à partir des fichiers réellement présents (identifiants et champs repris de l'inventaire, mesures ajoutées). Exemple :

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
    "ui/cadres/cadre_carte": {
      "path": "assets/graphics/ui/cadres/cadre_carte.webp",
      "size": [384, 384], "alpha": true, "slice": [96, 96, 96, 96], "tint": "theme.secondary"
    }
  },
  "scenes": ["worlds/jardin_lettres", "worlds/chateau_kenza"],
  "rigs": ["luna"]
}
```

Champs : `size` (px), `alpha`, `bytes`, `anchor` (point d'ancrage normalisé 0..1, défaut centre ; bas-centre `[0.5, 1]` pour tout ce qui « se pose » au sol), `hit` (zone tactile déclarée : rectangle ou cercle normalisé — on ne teste jamais la transparence au pixel), `slice` (insets 9-slice en px → `Image.centerSlice`), `tint` (calque neutre teinté à l'exécution, § 5.4), `canvasPos` (position d'une partie de personnage dans son canevas de référence, calculée par le script).

Les descriptions de scènes (`worlds/*/scene.json`) et de rigs (`characters/*/*.rig.json`, clips communs `characters/clips_communs.json`) sont des JSON écrits et relus par Claude, référencés par le manifeste.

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
  /// Charge ASSETS_MANIFEST.json, scenes et rigs ; recoupe avec AssetManifest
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
| `CastleView` (`castle.dart`) | château en calques si le socle, la ruine et les 12 parties restaurées sont présents (décorations ajoutées une à une) | `CastlePainter` actuel |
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
| Luna | 1536×1024, sabots à y = 920 | `luna_tq_corps`, 4 pattes, `luna_tq_tete`, `luna_tq_corne`, crinières avant/arrière, queue, yeux `ouverts`, `mi_clos`, `fermes`, bouches `fermee_sourire`, `ouverte`, `mi_ouverte`, `o`, `m` (les 21 calques du lot 01) | Yeux ×8 et bouches ×6 en **emplacements** (échange d'image) ; crinière/queue en deux tons teintables (`_t1`, `_t2`) |
| Kenza | 1024×1536, pieds à y = 1380 | `kenza_tq_corps`, `_tete`, `_robe_haut`, `_robe_bas` et leurs garnitures, `_pied_g`, `_pied_d`, bras bas ×2, cheveux avant/arrière du style courant, yeux `ouverts`, `mi_clos`, `fermes`, bouches `fermee`, `a`, `o`, `e`, `m` (les 20 calques du lot 01) | Yeux ×7 et bouches ×8 en emplacements (Kenza parle dans les scènes narratives) ; bras interchangeables (bas, haut, tenir, cœur, tendu, avant, menton) ; bas de robe et pieds mobiles pour la marche |
| Zakaria | endormi 1536×1024 ; debout 1024×1536 ; bulle 1024×1024 | endormi : `zakaria_dort_corps`, `_tete`, `expr_sourire`, `zakaria_dort_lunettes` + bulle (`bulle_arriere`, `bulle_avant`, `bulle_voile`, `bulle_coussin_nuage`) ; debout : corps, jambes, cape, tête, cheveux avant, bras bas ×2, yeux `ouverts`/`fermes`, bouches de parole, lunettes | Respiration, flottement, voile qui s'estompe selon la progression ; `_murmure` pendant les répliques en dormant ; debout : yeux ×6 et bouches ×6 en emplacements, lunettes au-dessus des yeux |
| Gardiens et PNJ | 1024×1536 ou 1024×1024 | kit standard : corps, tête, 3 expressions, 2 bras/ailes | `expr_parle` en alternance avec `expr_sourire` quand la voix parle |
| Dragon du tri (Pistache) | 1024×1024 | corps, tête, expressions dont `miam` (gueule grande ouverte) | Le « croque » de `dragon_sons` devient un vrai changement de bouche (E11) |

Rappels côté intégration : les parties d'une pose sont sur la même toile à leur place (le script vérifie l'égalité des toiles et rogne) ; recouvrement aux articulations (environ 10 % de la longueur, demandé dans les prompts) pour qu'aucun trou n'apparaisse en rotation ; pas d'ombre au sol dans les images (Flutter dessine l'ellipse qui suit les sauts, comme `LunaPainter` aujourd'hui) ; orientation 3/4 toujours vers la droite, le côté gauche s'obtient par `scaleX = −1` (attention aux accessoires asymétriques).

### 5.2 Fichier de rig (`characters/<nom>/<nom>_<orientation>.rig.json`)

Un fichier par personnage et par orientation (`kenza_tq`, `kenza_f`, `luna_tq`, `luna_vol`, `luna_couchee`, `zakaria_tq`, `zakaria_dort`, un par gardien). Coordonnées **normalisées 0–1 sur la toile de la pose** (les mêmes que les fiches officielles, `ART_DIRECTION_REQUIREMENTS.md` partie 2) ; la position de chaque image rognée dans la toile vient du manifeste (`canvasPos`). Les clips d'animation ne sont pas dans ce fichier : ils sont communs à tous les personnages (§ 5.7.4).

```json
{
  "format": "royaume-rig/1",
  "id": "kenza_tq",
  "personnage": "kenza",
  "canvas": [1024, 1536],
  "sol": [0.500, 0.898],
  "echelle": 1.00,
  "retournable": true,
  "pieces": [
    {"id": "cheveux_arriere", "emplacement": "coiffure_arriere", "parent": "tete",   "pivot": [0.500, 0.240], "z": 0},
    {"id": "bras_g",          "emplacement": "bras_g",           "parent": "corps",  "pivot": [0.600, 0.425], "z": 1},
    {"id": "pied_g",          "emplacement": "chaussure_g",      "parent": "corps",  "pivot": [0.560, 0.840], "z": 2},
    {"id": "corps",           "img": "characters/kenza/kenza_tq_corps",              "pivot": [0.500, 0.898], "z": 3},
    {"id": "pied_d",          "emplacement": "chaussure_d",      "parent": "corps",  "pivot": [0.460, 0.846], "z": 4},
    {"id": "robe_bas",        "emplacement": "robe_bas",         "parent": "corps",  "pivot": [0.500, 0.520], "z": 5, "teinte": "look.dress"},
    {"id": "robe_bas_garn",   "emplacement": "robe_bas_garniture","parent": "robe_bas","pivot": [0.500, 0.520], "z": 6},
    {"id": "robe_haut",       "emplacement": "robe_haut",        "parent": "corps",  "pivot": [0.500, 0.898], "z": 7, "teinte": "look.dress"},
    {"id": "robe_haut_garn",  "emplacement": "robe_haut_garniture","parent": "robe_haut","pivot": [0.500, 0.898], "z": 8},
    {"id": "tete",            "img": "characters/kenza/kenza_tq_tete", "parent": "corps", "pivot": [0.500, 0.414], "z": 9},
    {"id": "yeux",            "emplacement": "yeux",             "parent": "tete",   "z": 10},
    {"id": "bouche",          "emplacement": "bouche",           "parent": "tete",   "z": 11},
    {"id": "cheveux_avant",   "emplacement": "coiffure_avant",   "parent": "tete",   "pivot": [0.500, 0.414], "z": 12},
    {"id": "couronne",        "emplacement": "couronne",         "attache": "sommet_tete", "z": 13},
    {"id": "bras_d",          "emplacement": "bras_d",           "parent": "corps",  "pivot": [0.420, 0.432], "z": 14},
    {"id": "objet_tenu",      "emplacement": "baguette",         "attache": "main_d", "z": 15}
  ],
  "emplacements": {
    "yeux":   {"defaut": "ouverts", "images": {"ouverts": "characters/kenza/kenza_tq_yeux_ouverts", "mi_clos": "…_yeux_mi_clos", "fermes": "…_yeux_fermes", "joie": "…", "surpris": "…", "haut": "…", "bas": "…"}},
    "bouche": {"defaut": "fermee",  "images": {"fermee": "characters/kenza/kenza_tq_bouche_fermee", "a": "…", "o": "…", "e": "…", "m": "…", "rire": "…", "moue": "…", "baille": "…"}},
    "bras_d": {"defaut": "bas", "images": {"bas": "…_bras_d_bas", "haut": "…", "tenir": "…", "avant": "…", "menton": "…"}},
    "bras_g": {"defaut": "bas", "images": {"bas": "…_bras_g_bas", "haut": "…", "coeur": "…", "tendu": "…", "avant": "…"}},
    "coiffure_arriere": {"lien": "look.hairStyle", "images": {"long": "…_cheveux_long_arriere", "bun": "…_cheveux_chignon_arriere", "braids": "…", "curly": "…", "short": "…"}, "teinte": "look.hair"},
    "couronne": {"lien": "look.crown", "images": {"tiara": "characters/kenza/kenza_couronne_diademe", "…": "…"}, "prise": [0.50, 0.70]},
    "baguette": {"lien": "look.wand", "images": {"star": "characters/kenza/kenza_baguette_etoile", "…": "…"}, "prise": [0.50, 0.78]}
  },
  "attaches": {
    "sommet_tete": {"parent": "tete",   "pos": [0.510, 0.215]},
    "main_d":      {"parent": "bras_d", "pos": [0.350, 0.540], "selon": {"tenir": [0.350, 0.540], "haut": [0.330, 0.330]}},
    "cou":         {"parent": "corps",  "pos": [0.500, 0.425]},
    "dos":         {"parent": "corps",  "pos": [0.540, 0.470]}
  },
  "visemes":     {"ferme": "fermee", "m": "m", "e": "e", "a": "a", "o": "o"},
  "expressions": {
    "neutre": {"yeux": "ouverts", "bouche": "fermee"}, "sourire": {"yeux": "ouverts", "bouche": "e"},
    "joie": {"yeux": "joie", "bouche": "rire"},          "surprise": {"yeux": "surpris", "bouche": "o"},
    "reflexion": {"yeux": "haut", "bouche": "moue"},     "tendresse": {"yeux": "mi_clos", "bouche": "fermee"},
    "fatigue": {"yeux": "mi_clos", "bouche": "baille"},  "sommeil": {"yeux": "fermes", "bouche": "fermee"}
  },
  "clips": {"commun": "characters/clips_communs", "remplace": {}},
  "obligatoires": ["corps", "tete", "robe_haut", "robe_bas", "bras_d", "bras_g", "pied_d", "pied_g", "yeux", "bouche", "cheveux_arriere", "cheveux_avant"]
}
```

Règles : une pièce a soit une image fixe (`img`), soit un **emplacement** (`emplacement` → `emplacements`, échange d'image sans décodage) ; `parent` = la pièce suit les transformations de son parent (hiérarchie, comme un squelette simple) ; `attache` = point nommé d'une autre pièce où se pose un objet dessiné sur sa propre toile (`prise` = point de l'objet qui vient sur l'attache) ; `teinte` = filtre de couleur (§ 5.4) ; `obligatoires` = si une pièce manque, le rig n'est pas activé et l'art programmatique s'affiche (repli, § 2.3). Les pivots viennent des fiches officielles, puis Claude les ajuste au pixel près sur l'écran de réglage **réservé au mode debug** (`/debug/rig`, non routé en release : affichage des pivots, curseurs, lecture des clips, export JSON). C'est l'étape où l'alignement des calques générés est vérifié.

### 5.3 Moteur d'animation (proposé : `lib/ui/graphics/rig/`)

- `RigPainter` : un seul `CustomPainter` par personnage qui dessine les parties (`canvas.save/translate/rotate/scale` + `drawImageRect`) dans l'ordre `z`, à partir des `ui.Image` décodées une fois par le registre. Même architecture que `LunaPainter` aujourd'hui, horloge `ArtClock` réutilisée, `RepaintBoundary`.
- `RigClip` : pistes `(partie, propriété ∈ {rotation, dx, dy, scaleX, scaleY, opacité, slot}, images clés, Curve)`, en boucle ou ponctuel.
- `RigController` : superpose des couches (respiration + humeur + clignement + bouche + action ponctuelle) ; rotations/translations additives, échelles multiplicatives.

Couches et valeurs de départ (reprises des réglages actuels de `luna.dart` pour garder le même caractère) :

| Animation | Réalisation | Valeurs |
|---|---|---|
| Respiration | `body.scaleY` 1 ± 0,012 (pivot au sol), `head.dy` ± 6 px | période 3,2 s ; 4,2 s endormie |
| Clignement | emplacement `yeux` : ouverts → fermes (90 ms, avec `scaleY` 0,85 de la tête des yeux pendant la transition pour l'adoucir) → ouverts | intervalle aléatoire 2,5–5,5 s, double clignement 15 % |
| Parole | emplacement `bouche` piloté par l'**enveloppe d'amplitude** de la réplique (voix pré-générées : RMS toutes les 40 ms, calculée hors ligne par `tools/audio/`, position lue par `onPositionChanged`) et, à défaut (voix de secours `flutter_tts`), par `AudioManager.speaking` (`ValueNotifier<bool>`, `audio_manager.dart` l. 48) | 5 formes (fermée, M/B/P, E/I, A, O/U : `ART_DIRECTION_REQUIREMENTS.md` § 2.1) ; sans enveloppe : enchaînement pseudo-aléatoire E/A/O toutes les 90–140 ms, 15 % de fermetures brèves (M, 120 ms) ; fin de parole : retour à la forme fermée en ≤ 80 ms ; léger hochement de tête ±1,5° |
| Écoute (`listening`) | tête inclinée 7°, oreilles vers l'avant | oscillation ±1,4° sur 2,6 s |
| Réflexion (`thinking`) | yeux `reflexion`, tête −4°, bulle de pensée (calque effet) | — |
| Joie (`happy`) | yeux `joie`, petit rebond 8 px | 2 s |
| Célébration (`celebrating`) | saut 16 % de la hauteur, écrasement/étirement à l'atterrissage (scaleY 0,92 / 1,06), étincelles | 0,9 s en boucle |
| Encouragement (`encouraging`) | hochement 3°, yeux `clin` une fois, bouche `fermee_sourire` | période 1,1 s |
| Sommeil (`sleeping`) | pose `luna_couchee_corps`, yeux `fermes`, tête +5°, « zzz » (effet) | respiration 4,2 s |
| Danse (nouveau, fin d'activité) | bascule ±6°, petits sauts, queue ±12° | 0,5 s par pas, 4 s |
| Salut (Kenza, nouveau) | bras droit rotation −20°→+15° | 3 allers-retours |

Les 8 humeurs `LunaMood` existantes sont reprises telles quelles : aucun code d'écran ne change (`GameScreen` passe déjà `mood` et `talking`). `reduceMotion` : ni saut, ni danse, ni balancement, ni particules ; on garde le clignement et une alternance lente de la bouche pendant la parole (à confirmer par Marwen).

**Pas de synchronisation labiale phonétique** (justification : `ART_DIRECTION_REQUIREMENTS.md` § 2.1). La parole suit l'amplitude : `tools/audio/` calcule une enveloppe (RMS toutes les 40 ms, quelques centaines d'octets par fichier) pour chaque MP3 pré-généré ; `AudioManager` expose le clip courant et sa position (`onPositionChanged` d'audioplayers). La voix système de secours (`flutter_tts`) n'a pas d'enveloppe : cycle pseudo-aléatoire. Le même mécanisme sert à Luna, Kenza, Zakaria et aux gardiens.

### 5.4 Personnalisation (garde-robe) avec des images

Aujourd'hui tout est recolorable (audit § 4.5). Avec des illustrations :

- **Couleurs** (robe : 8 couleurs hex de `shopItems` ; cheveux : 8 ; crinières et corps de Luna : 5 préréglages) : parties livrées **en couleur par défaut, sans motif** (`ART_DIRECTION_REQUIREMENTS.md` § 1.4) ; le script de lot en dérive une version en niveaux de gris clairs (luminance conservée), teintée à l'exécution (`Paint.colorFilter = ColorFilter.mode(couleur, BlendMode.modulate)`). La couleur par défaut s'affiche avec le fichier d'origine ; un seul fichier gris embarqué en plus. Le jeu « arc-en-ciel » de Luna n'est pas teinté (fichiers `_aec`).
- **Formes** (5 coiffures, 4 couronnes, 4 baguettes, 6 accessoires de Luna, 12 décorations du château, 8 objets du jardin) : une image par variante, reliée à la valeur déjà stockée par la table du fichier de rig (`HairStyle.bun` → `kenza_tq_cheveux_chignon_avant`/`_arriere`).
- **Couleur de peau** (7 préréglages) : la teinte de calques donne des résultats médiocres sur la peau, surtout en rendu 3D brillant. Kenza étant dessinée d'après les références du parent, l'onglet « Couleur de peau » perd son sens. **Décision ouverte n° 4 (`README.md`)** : (a) supprimer les onglets peau/cheveux pour Kenza illustrée, ou (b) livrer `kenza_<o>_tete`, bras et corps en 7 variantes (coût ×7 sur ces parties). `ART_DIRECTION_REQUIREMENTS.md` prévoit la teinte de la peau : à tester sur un premier lot avant de généraliser.

### 5.5 Rive : quand et comment

Comparaison complète (Flutter pur, Flame, Rive, spritesheets, Spine, Lottie), prix vérifiés et recommandation : § 5.7. En bref : **pas de Rive en V1.1** ; le rig Dart maison est le chemin par défaut ; Rive ne sera envisagé que pour Luna, après l'essai sur appareil du lot 01, et seulement si un humain l'anime dans l'éditeur Rive (Claude ne peut pas produire un `.riv` fiable par du code).

### 5.6 Animer des personnages raster 3D stylisés

Le rendu retenu (3D brillante, ombrages doux, paillettes) ne se déforme pas : on anime par **calques rigides** (rotation, translation, échelle, échange d'image), jamais par déformation de maillage. Les visages sont **stylisés** précisément pour que l'échange d'yeux et de bouches reste naturel (un visage photoréaliste animé par calques paraît dérangeant).

Rig par calques (de l'arrière vers l'avant) :

| Calque | Kenza | Zakaria | Luna | Mouvement |
|---|---|---|---|---|
| Cheveux arrière / crinière arrière, queue | `cheveux_<style>_arriere` | — | `criniere_arriere_t1/t2`, `queue_t1/t2` | balancement ±3° (Kenza), ondulation ±4° et queue ±12° (Luna), en retard de phase sur le corps |
| Corps | `corps`, `robe_haut` + garniture (suivent le torse), `robe_bas` + garniture (pivot à la taille, ±2°), `pied_g`, `pied_d` (pivot cheville) | `corps`, `jambe_g`, `jambe_d` (pivot hanche), `cape` (pivot aux épaules, flotte ±2°) | `corps`, 4 `patte_*` | respiration `scaleY` 1 ± 0,012 au sol ; pieds, jambes et pattes pour la marche et le saut |
| Bras | `bras_*` interchangeables (pivot épaule) | `bras_*` | — | salut, victoire, tenir, cœur, tendre la main |
| Tête | `tete` (pivot base du cou) | `tete` | `tete` + `corne` | hochement ±3°, inclinaison 7° (écoute), dy ±6 px |
| Visage | `yeux_*` (7) + `bouche_*` (8) séparés | `yeux_*` (6) + `bouche_*` (6) + `lunettes` au-dessus | `yeux_*` (8) + `bouche_*` (6) séparés | échange d'image |
| Paupières (clignement) | `yeux_mi_clos` → `yeux_fermes` → `yeux_mi_clos` (140 ms) | idem | idem | toutes les 2,5–5,5 s |
| Bouche (parole) | 5 formes `fermee`, `m`, `e`, `a`, `o` | 5 formes debout ; endormi : `expr_murmure` / `expr_sourire` | 5 formes `fermee_sourire`, `m`, `mi_ouverte`, `ouverte`, `o` | piloté par l'amplitude (§ 5.3) |
| Cheveux avant / crinière avant | `cheveux_<style>_avant` | `cheveux_avant` | `criniere_avant_t1/t2` | suivent la tête, ±2° en retard |
| Accessoires | couronne, baguette (ancres) | couronne (final) | `luna_acc_*` | suivent leur ancre |

**Ce qui reste fixe pour Kenza** : le haut de robe, sa garniture et le collier ne bougent qu'avec le torse ; le bas de robe ne fait que se balancer et rebondir autour de la taille (rotation ±2°, pas de déformation de maillage, pour ne pas étirer les paillettes) ; le diadème et les boucles d'oreilles suivent la tête sans mouvement propre. Son animation vient des bras interchangeables, de la tête, des yeux et de la bouche, des cheveux arrière, du bas de robe, des pieds et des petits sauts.

**Alternative : sprites d'expressions entières.** Si le raccord des calques d'yeux et de bouche sur la tête 3D est visible (ombrage des joues qui ne se fond pas, liseré clair), chaque expression devient une **tête entière** (tête + visage + cheveux avant) échangée d'un bloc, sur la même toile ; la tête sans traits n'est plus affichée. Pour Kenza et Zakaria, il faudrait alors une tête entière par expression **et** par forme de bouche utile (≈ 12 têtes au lieu de 15 calques d'yeux et de bouches), poids plus élevé (≈ 60 Ko par tête au lieu de ≈ 25 Ko par calque) ; pour les gardiens, rien ne change (leurs 3 expressions sont déjà des visages complets) ; pour Luna, on garde yeux et bouches séparés (son museau rond s'y prête bien). La décision se prend au lot 01 (§ 5.7.3), au premier rig affiché sur appareil.

**Qualité visuelle** : `FilterQuality.medium` pour les réductions ; les calques d'un même personnage sont décodés à la même échelle (même `cacheWidth` relatif) pour que les paillettes et reflets ne changent pas de netteté d'un calque à l'autre ; alpha ≥ 250 ramené à 255 à l'intégration (défaut observé dans les PNG de ChatGPT, sinon le personnage paraît très légèrement transparent sur un fond sombre).

### 5.7 Architecture d'animation réutilisable : choix de la technique

Contraintes de départ : les images viennent de ChatGPT (PNG fixes en calques, rendu 3D brillant, jamais de fichier Rive, Spine ou Lottie) ; l'application est en Flutter avec Riverpod et GoRouter, **sans moteur de jeu** aujourd'hui ; cibles Android (y compris d'entrée de gamme, 2 à 3 Go de mémoire) et Web hors ligne ; aucune personne de l'équipe n'anime dans un éditeur spécialisé ; une animation nouvelle ne doit **jamais** exiger une nouvelle illustration.

#### 5.7.1 Comparaison

Prix et licences vérifiés le 17/12/2026 sur les pages officielles (Rive : page de tarifs ; Spine : page d'achat) ; ce qui n'a pas pu être vérifié est marqué « à vérifier ».

| Critère | **Flutter pur** (widgets + `CustomPainter`, rig de calques maison) | **Flame** | **Rive** | **Spritesheets** (images par image) | Spine (pour mémoire) | Lottie (pour mémoire) |
|---|---|---|---|---|---|---|
| Qualité visuelle avec nos PNG | Très bonne pour des calques rigides (rotation, translation, échelle, échange d'image, teinte) ; pas de déformation | Identique (même dessin d'images ; Flame n'ajoute pas d'os ni de maillage) | Meilleure : os, **maillages déformables** (crinière, jupe, queue souples), machines à états | Parfaite image par image **si** chaque image existe ; en pratique impossible à obtenir cohérente de ChatGPT | Meilleure : os, maillages, **skins** (garde-robe) | Faible pour du raster : pensé pour le vectoriel After Effects |
| Performances Android d'entrée de gamme | ≈ 20 `drawImageRect` par personnage et par image : négligeable ; une seule `ui.Image` par calque | Bonnes, mais boucle de jeu permanente (consomme même à l'arrêt si mal réglée) | Bonnes (moteur natif) ; coût de chargement du moteur | Lourdes en mémoire : 12 images × 10 clips × 512 px ≈ 120 Mo décodés par personnage | Bonnes (moteur natif via FFI) | Moyennes avec images incrustées |
| Web (hors ligne) | Aucun surcoût (CanvasKit déjà chargé) | Aucun surcoût notable | Module WebAssembly du moteur à télécharger et à mettre en cache (taille à vérifier) | Poids très élevé | Module WebAssembly (à vérifier) | Paquet léger |
| Complexité d'intégration | Faible : même architecture que `LunaPainter` + `ArtClock` actuels ; un widget ordinaire branché sur Riverpod | Moyenne à forte : `GameWidget`, composants, boucle et cycle de vie parallèles à Riverpod/GoRouter, pour un seul besoin (personnages) | Moyenne : paquet `rive`, fichiers `.riv`, entrées de la machine à états reliées aux humeurs | Faible côté code | Moyenne | Faible |
| Production des animations | **Par Claude, en JSON** (clips communs, § 5.7.4), testées sur l'écran `/debug/rig` | Par Claude, en Dart | **À la main dans l'éditeur Rive** (application graphique avec compte) ; Claude ne peut pas produire un `.riv` fiable par du code | Une illustration par image : ChatGPT ne garde pas la cohérence | À la main dans l'éditeur Spine | Dans After Effects |
| Coût | 0 € de licence ; ≈ 5 à 7 jours de développement (moteur, chargement, écran de réglage, clips) | 0 € (licence MIT) ; même temps que Flutter pur, plus l'adaptation | Plan Free : 0 €, exports pour l'exécution **avec un écran de démarrage Rive** ; plan Cadet : 17 $ par mois ou 108 $ par an et par siège, sans écran de démarrage ; paquet `rive` pour Flutter (0.14.x), licence du paquet à vérifier lors de l'ajout (MIT annoncée) ; + temps d'un animateur humain | Coût de génération énorme et résultat incohérent | Professional 379 $ par utilisateur (entreprises de moins de 500 000 $ de revenus), Enterprise au-delà ; le paquet `spine_flutter` exige une licence Spine | After Effects (abonnement Adobe) ; paquet `lottie` gratuit |
| Compatibilité PNG de ChatGPT | Directe (les calques sur toile commune sont faits pour cela) | Directe | Bonne : on importe les mêmes PNG puis on pose os et maillages | Mauvaise | Bonne (pièces PNG + squelette) | Mauvaise |
| Compatibilité avec le code existant | Totale (aucune dépendance nouvelle ; `LunaMood`, `AudioManager.speaking` déjà prêts) | Nouvelle dépendance structurante | Nouvelle dépendance (moteur natif) ; cohabite avec les widgets | Totale | Nouvelle dépendance native | Nouvelle dépendance |
| Mémoire et poids | Calques rognés WebP : ≈ 1 à 1,5 Mo de fichiers et 10 à 15 Mo décodés par personnage | Idem | Mêmes images + `.riv` + moteur | Très lourd | Atlas + moteur | Variable |
| Garde-robe (échanger coiffures, robes, accessoires) | Native (emplacements du rig, teintes) | À coder | Possible (images échangées par la machine à états ; à concevoir dans l'éditeur) | Multiplie les images par le nombre de tenues | Excellente (skins) | Non |

#### 5.7.2 Recommandation

**V1.1 : rig de calques maison en Flutter pur** (`lib/ui/graphics/rig/`, § 5.3), décrit par un fichier JSON par personnage (§ 5.2) et une **bibliothèque de clips communs** (§ 5.7.4). Raisons :

1. C'est la seule option où **l'équipe actuelle** (Claude pour le code, ChatGPT pour les images, Marwen pour la validation) produit les animations de bout en bout : un clip est du JSON, relu, versionné et testé ; Rive et Spine supposent un animateur humain dans un éditeur.
2. Le rendu retenu (3D brillante, paillettes, ombrages doux) **ne se déforme pas bien** : un maillage qui plie une jupe pailletée étire les paillettes. Des calques rigides bien découpés, avec recouvrements dessinés, donnent le meilleur rapport qualité/risque.
3. Aucune dépendance nouvelle, aucun coût de licence, aucun module WebAssembly supplémentaire pour le Web hors ligne ; même architecture que l'art programmatique actuel (`LunaPainter`, `ArtClock`), donc repli et humeurs existantes réutilisés sans toucher aux écrans.
4. Performances sûres sur Android d'entrée de gamme : une vingtaine d'images par personnage, décodées une fois, dessinées dans un `RepaintBoundary`.
5. Flame n'apporte rien pour des personnages dans une application à écrans (pas d'os, boucle de jeu en plus) ; les spritesheets sont exclues (une illustration par image, incohérentes et lourdes) sauf pour les petits effets (planches de particules, déjà prévues).

**Plus tard (facultatif)** : Rive pour **Luna seule** (crinière et queue souples), si l'essai sur appareil du lot 01 montre un rig trop raide **et** si un humain accepte d'animer dans l'éditeur Rive (plan Cadet pour retirer l'écran de démarrage). On importerait les mêmes calques PNG ; le rig maison reste le repli. Décision à reprendre après la validation V7 du lot 01, pas avant.

#### 5.7.3 Ce que le lot 01 doit prouver sur appareil

Claude monte `luna_tq` (21 calques) et `kenza_tq` (20 calques) dès leur livraison, sur un écran de test réservé au mode debug, et enregistre une courte vidéo sur un Android d'entrée de gamme et sur le Web : respiration, clignement, parole sur une vraie réplique de `dialogues.json` (bouche pilotée par l'amplitude), joie, marche (carte) ; rotation de ±15° de chaque pièce (aucun trou) ; raccord des yeux et des bouches sur la tête (aucune couture visible à 100 %). Mesures notées : temps de décodage, mémoire décodée par personnage, temps par image (objectif ≤ 4 ms de dessin pour deux personnages sur l'appareil d'entrée de gamme), poids WebP réel. Décisions qui en sortent : (a) yeux et bouches séparés ou têtes entières (§ 5.6) ; (b) teinte de la peau acceptable ou non (décision ouverte n° 4 du `README.md`) ; (c) rig maison suffisant ou essai Rive pour Luna.

#### 5.7.4 Clips communs : une animation n'est jamais une illustration

Les clips sont écrits **une fois** dans `assets/graphics/characters/clips_communs.json` et s'appliquent à tout rig par les **identifiants sémantiques des pièces** (`corps`, `tete`, `bras_d`, `bras_g`, `pied_d` / `jambe_d` / `patte_avant_d`…, `robe_bas`, `cheveux_arriere`, `criniere_arriere`, `queue`, `cape`, emplacements `yeux` et `bouche`). Une piste dont la pièce n'existe pas chez un personnage est ignorée ; un rig peut remplacer un clip (`"clips": {"remplace": {"marcher": "luna_marcher"}}`).

Format d'un clip :

```json
{
  "id": "applaudir",
  "duree": 0.9,
  "boucle": true,
  "couche": "action",
  "pistes": [
    {"cible": "bras_d", "emplacement": "avant"},
    {"cible": "bras_g", "emplacement": "avant"},
    {"cible": "bras_d.rotation", "cles": [[0, 0], [0.15, -8], [0.30, 0]], "courbe": "easeInOut", "repete": 3},
    {"cible": "bras_g.rotation", "cles": [[0, 0], [0.15, 8], [0.30, 0]], "courbe": "easeInOut", "repete": 3},
    {"cible": "yeux", "emplacement": "joie"},
    {"cible": "bouche", "emplacement": "rire"},
    {"cible": "corps.dy", "cles": [[0, 0], [0.15, -0.006], [0.30, 0]], "repete": 3}
  ]
}
```

Propriétés animables : `rotation` (degrés, autour du pivot), `dx`, `dy` (fraction de la hauteur de la toile, pour que le même clip marche sur toutes les toiles), `scaleX`, `scaleY`, `opacite`, et `emplacement` (échange d'image). Couches superposées par `RigController` : `fond` (respiration), `humeur` (boucle de l'humeur courante), `clignement`, `parole`, `action` (ponctuelle) ; rotations et translations additives, échelles multiplicatives, l'action prioritaire sur l'humeur pour les emplacements qu'elle touche.

| Clip | Pièces et valeurs (départ, réglées sur appareil) | Durée | Images échangées |
|---|---|---|---|
| `respiration` | `corps.scaleY` 1 ± 0,012 au sol ; `tete.dy` ± 0,004 ; `cheveux_arriere`, `criniere_*`, `queue`, `cape` en retard de phase ±1,5° | 3,2 s en boucle (4,2 s en sommeil) | aucune |
| `clignement` | `yeux` : ouverts → mi_clos (40 ms) → fermes (60 ms) → mi_clos (40 ms) → retour à l'état courant | intervalle 2,5–5,5 s, double 15 % | yeux |
| `parole` | `bouche` suit l'enveloppe d'amplitude (`visemes`, `ART_DIRECTION_REQUIREMENTS.md` § 2.1) ; `tete.rotation` ±1,5° au rythme des syllabes | durée de la réplique | bouche |
| `joie` | `yeux` joie, `bouche` rire ; rebond `corps.dy` −0,008 ; `bras_d` haut | 2 s | yeux, bouche, bras |
| `applaudir` | ci-dessus | 0,9 s × n | bras `avant` |
| `danse` | `corps.rotation` ±6° ; petits sauts `dy` −0,01 ; `robe_bas.rotation` ±3° en opposition ; `queue` ±12° ; `bras_*` haut/bas alternés | 0,5 s par pas, 4 s | bras |
| `reflexion` | `yeux` haut (Luna : reflexion), `bouche` moue ; `tete.rotation` −4° ; `bras_d` menton (Kenza) ; bulle de pensée (effet Flutter) | tant que l'état dure | yeux, bouche, bras |
| `encouragement` | hochement `tete.rotation` 0 → 3° → 0 ; `yeux` clin une fois (Kenza : mi_clos) ; `bouche` fermee | 1,1 s | yeux |
| `sommeil` | `yeux` fermes ; `tete.rotation` +5° ; respiration lente ; « zzz » (effet) ; Luna : rig `luna_couchee` | en boucle | yeux |
| `apparition_magique` | `opacite` 0 → 1 et échelle 0,6 → 1,08 → 1 au sol ; étincelles et anneau lumineux (effets Flutter) ; `yeux` surpris puis ouverts | 0,8 s | yeux |
| `marcher` (carte) | Kenza : `pied_d` / `pied_g` levés en alternance (`dy` −0,008, rotation ±12°), rebond du corps (`dy` −0,006 à chaque pas), `robe_bas.rotation` ±2°, `cheveux_arriere` ±3° ; Zakaria : `jambe_*` ±14° en opposition, `bras_*` ±8° ; Luna : diagonales `patte_avant_d` + `patte_arriere_g` puis l'inverse ±10°, `queue` ±8° ; déplacement du rig par Flutter sur un chemin, retournement selon le sens, échelle 0,9 vers le fond (§ 1.6 d'`ART_DIRECTION_REQUIREMENTS.md`) | 0,45 s par pas | aucune |
| `salut`, `donner_la_main`, `celebration` (saut 16 % avec écrasement 0,92 / 1,06) | comme le § 5.3 | — | bras |

**Règle de production** : on ne demande une nouvelle image à ChatGPT **que si la silhouette voulue n'est atteignable par aucune combinaison** de rotation, translation, échelle et échange des variantes existantes (par exemple un nouveau geste de bras). Tout le reste (nouvelle danse, nouvelle célébration, nouveau rythme) est un clip JSON. Le nombre d'images reste donc fixe (Kenza 3/4 : 43 calques donnent 10 bras × 7 yeux × 8 bouches combinables, plus tous les mouvements), quel que soit le nombre d'animations.

---

## 6. Thèmes : jeux de ressources avec héritage

Identifiants des thèmes : `princesses`, `licornes`, `neiges`, `sirenes`, `fees`, `bonbons`. Le code actuel a `foret` à la place de `fees` (E10) : migration à prévoir dans `Profile.fromJson` (`'foret'` → `'fees'`) **avant** tout renommage, sinon `themeById` bascule silencieusement l'enfant sur `princesses`.

Résolution d'un identifiant `id` avec le thème `t` (méthode `find`) :

1. surcharge exacte : même dossier sous `themes/<t>/`, nom préfixé par le thème (ex. `worlds/jardin_lettres/jardin_lettres_near` → `themes/neiges/worlds/jardin_lettres/neiges_jardin_lettres_near`) ; le registre construit cet identifiant en ajoutant le préfixe `<t>_` au dernier segment ;
2. pour le ciel et le premier plan d'un lieu extérieur : l'ambiance du thème `themes/<t>/ambiance/<t>_ciel` et `<t>_premier_plan` (le thème princesses utilise `worlds/commun/ciel_royaume` et `premier_plan_royaume`) ;
3. `<id>` (ressource par défaut, neutre) ;
4. repli programmatique.

Ce qu'un thème change réellement, pour tenir dans le budget (§ 7) :

- **Ambiance** : ciel et premier plan d'angle (`themes/<t>/ambiance/<t>_ciel`, `<t>_premier_plan`), planche de particules (`<t>_particules`), couleurs `extend`, particules propres (pétales et cœurs ; étoiles et arcs-en-ciel ; flocons ; bulles ; poussière de fée ; vermicelles), musique (existant).
- **Habillage** : petits objets de décor posés sur les ancres libres des scènes (`themes/<t>/props/<t>_*` : sucres d'orge, coquillages, cristaux de glace, champignons de fée…).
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
| Calque de personnage | 1024×1536, 1536×1024 ou 1024×1024 (à sa place) | rogné | transparent | corps, bas de robe, cape ≤ 250 Ko ; tête, haut de robe, cheveux arrière, crinière, queue, ailes, garniture du bas ≤ 120 Ko ; bras, pieds, jambes, pattes, cheveux avant, corne, garniture du haut, accessoires ≤ 80 Ko ; yeux, bouches, expressions, lunettes ≤ 50 Ko |
| Icône (activité, lieu, trophée, `Prop`) | 1024×1024 | réduit à 512×512 | transparent | ≤ 60 Ko |
| Objet (garde-robe, jardin, décoration) | 1024×1024 | réduit à 512×512 | transparent | ≤ 60 Ko |
| Cadre d'interface 9-slice | 1024×1024 | réduit à 384×384 | transparent | ≤ 30 Ko |
| Sprite d'effet | 1024×1024 (planche de 16 sprites) | réduit à 128×128 par sprite | transparent | ≤ 10 Ko chacun |
| Illustration d'histoire | 1536×1024 | 1536×1024 | opaque | ≤ 450 Ko |

Conversion : WebP **qualité 90** pour les personnages, icônes, objets et interface ; **qualité 85** pour les décors plein cadre, les plans de parallaxe, le château et les illustrations opaques ; sans perte pour les aplats si plus léger. Sources PNG conservées hors dépôt (dossier de lot), pas dans l'APK.

Netteté sur tablette : un fond de 1536 px affiché sur 2560 px physiques est agrandi ×1,67, ce qui adoucit les détails (sensible surtout sur les fines paillettes et les reflets du rendu 3D brillant ; les contours doux de la direction retenue le supportent mieux que des contours épais). Parades, par ordre de préférence : (1) plans générés isolément : un plan qui n'occupe que le bas du décor (sol, premier plan) peut être livré seul en remplissant sa propre toile 1536×1024, puis placé dans la scène par un rectangle `dest` (coordonnées de conception) : il garde jusqu'à 2× plus de pixels par point ; (2) éléments nets (portails, personnages, objets) en calques séparés au-dessus d'un fond qui peut rester doux ; (3) agrandissement hors ligne par un outil dédié, à décider par Marwen (non prévu par défaut). Le script n'accepte jamais une image plus petite que sa toile.

### 7.2 Budget de poids embarqué

APK actuel 182 Mo dont ~137 Mo d'audio (images : 1,6 Mo). Budget graphique **≤ 60 Mo de poids réel mesuré** (refus au-delà de 70 Mo).

**Mesure de référence (rendu 3D brillant)** : `kenza_chibi.png` du pack de Marwen encodée en WebP q90 avec Pillow (méthode 6) : 260 Ko à sa taille d'origine (Kenza sur 1 520 px de haut) ; **179 Ko** ramenée à la hauteur standard de 1 080 px (149 Ko en q85, 133 Ko en q80). À cette échelle : robe seule ≈ 114 Ko, tête et cheveux ≈ 59 Ko, haut du corps ≈ 52 Ko ; réduite à 512 px (taille d'une icône) : 48 Ko. La scène de groupe 1536×1024 opaque, très détaillée : 354 Ko en q85. Les plafonds des calques de personnage sont donc fixés par type de pièce (§ 7.1) ; ceux des décors (450 Ko) et des icônes (60 Ko) suffisent.

| Poste (inventaire) | Plafonds | Poids réel estimé |
|---|---|---|
| Personnages (Kenza 83, Luna 41, Zakaria 33, bulle, gardiens, Reine, Marina, personnages d'histoires) | ~23 Mo | ~8 Mo (calques rognés ≈ 35 % du plafond) |
| Mondes, carte, narration, histoires | ~27 Mo | ~21 Mo |
| Thèmes (ambiances P1, surcharges P2) | ~22 Mo | ~18 Mo |
| Icônes, objets, interface, effets | ~13 Mo | ~10 Mo |
| **Total** | **~86 Mo** | **~58 Mo** |

Par priorité (calculé par `docs/graphics/tools/build_manifest.py`, partie chiffrée de `README.md`) : plafonds P0 14,4 Mo, P1 41,2 Mo, P2 30,0 Mo ; poids réel estimé P0 ≈ 8 Mo, P1 ≈ 27 Mo, P2 ≈ 23 Mo. P0 + P1 tiennent dans le budget ; les déclinaisons P2 des thèmes (~18 Mo de plafonds) ne sont engagées que si le poids **mesuré** des lots 01 à 11 laisse la place. Le lot 01 donne la première mesure réelle (41 calques de personnage).

Le script de lot (§ 10) affiche le total courant, avertit au-delà de 60 Mo et refuse un lot qui ferait dépasser 70 Mo. Remarque hors périmètre : recomprimer l'audio (débit ou format) ferait gagner davantage que n'importe quelle optimisation d'image.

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

Le hors ligne Web n'est pas commencé (n° 51). Quand le service worker sera écrit, il devra précacher `assets/graphics/**` (liste tirée de `assets/graphics/ASSETS_MANIFEST.json`), en plus de l'audio. Le build Web fait déjà 186 Mo : prévoir un pré-cache en arrière-plan avec indicateur de progression côté parents, ou un pré-cache limité (Luna, accueil, thème courant) puis à la demande.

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
| Nommage | expression du § 1 ; identifiant présent dans l'inventaire machine `docs/graphics/ASSETS_MANIFEST.json` (généré depuis `ASSETS_INVENTORY.csv`) | rejet |
| Format | PNG/WebP/SVG ; JPEG/HEIC refusés (politique photos, § 11) | rejet |
| SVG | balises interdites du § 9 | rejet |
| Dimensions | = toile native attendue par la fiche (1024×1024, 1536×1024, 1024×1536) ; réduction Lanczos vers la taille embarquée (§ 7.1) ; autre taille → refus | rejet |
| Transparence attendue | mode RGBA ; ≥ 98 % des pixels de la bordure (8 px) à alpha 0 ; pas entièrement opaque ; pas de fond incrusté semi-transparent (cas de `kenza_conte.png` : alpha partiel sur toute la toile) | rejet |
| Opacité du sujet | alpha ≥ 250 ramené à 255 (les PNG de ChatGPT plafonnent souvent à 254) | correction automatique |
| Faux damier | détection d'alternance régulière de deux gris clairs (blocs 8–32 px) dans les zones supposées vides | rejet |
| Opacité attendue | aucun pixel à alpha < 255 | avertissement + aplatissement |
| Marges | boîte englobante du sujet à ≥ 64 px des bords (règle ART_DIRECTION) | avertissement |
| Calques (personnages, plans de décor) | même toile que les autres calques de la pose ; marge vide de 64 px ; rognage automatique ; `canvasPos` enregistré ; version grise dérivée pour les calques teintables | rejet si toile différente |
| Couleur | conversion sRGB 8 bits, suppression des métadonnées EXIF/XMP | — |
| Poids | après WebP, ≤ plafond `poids_max_ko` de l'inventaire (§ 7.1) ; total projet ≤ 60 Mo | avertissement au-delà du plafond ou de 60 Mo ; rejet au-delà de 70 Mo |
| Doublons | empreinte perceptuelle proche d'un fichier existant sous un autre identifiant | avertissement |

Sorties : `rapport.md` et `planche_contact.png` (chaque image sur damier clair **et** sur fond sombre, avec son identifiant) écrits dans le dossier du lot pour la relecture artistique de Marwen. Code de sortie 0 (conforme), 1 (avertissements), 2 (rejets).

Avec `--apply` (uniquement si code 0 ou 1) : conversion WebP (q90 ou q85 selon `format_integration`), copie dans `assets/graphics/<chemin>`, régénération de `assets/graphics/ASSETS_MANIFEST.json`, du bloc `assets:` de `pubspec.yaml` et de `CREDITS.md` (lot, date, outil de génération).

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

## 11. Photos et ressemblance des enfants : jamais dans le dépôt, jamais public

- **Jamais de GitHub Pages ni de dépôt public**, ni aucune autre publication ouverte (lien public, magasin d'applications en accès libre) sans décision explicite de Marwen : les personnages illustrés ressemblent à Kenza et Zakaria (coiffure, teint, sourire, lunettes, tenue). Le dépôt reste privé ; le build Web, s'il est hébergé, l'est derrière un accès restreint. Une étape de `ci.yml` pourra vérifier qu'aucun workflow de déploiement Pages n'est ajouté.
- Les **illustrations de référence du parent** (pack « Aventure féerique premium ») et les feuilles de référence validées restent hors dépôt dans `/mnt/project-files/graphics-references/` (`pack_parent/`, `feuilles/`) ; elles ne sont ni copiées dans `docs/` ni dans `assets/`.

- Les photos de Kenza et de Zakaria servent uniquement de référence à ChatGPT, transmises directement par Marwen. Elles ne passent ni par le dépôt, ni par `/mnt/project-files/graphics-inbox/` ou `graphics-references/`, ni par l'espace de travail de Claude. Les prompts et l'inventaire disent « photo de référence fournie séparément », sans nom de fichier.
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
- Les illustrations de Kenza et Zakaria sont des personnages dessinés au visage stylisé : on vérifie à la relecture qu'aucune n'est une retouche photographique reconnaissable ni un visage quasi photoréaliste (sauf grandes illustrations fixes, `ART_DIRECTION_REQUIREMENTS.md` § 0.1).
