# Ressources graphiques — inventaire et production (V1.1)

Dossier de travail pour Marwen (validation, envoi des prompts à ChatGPT), ChatGPT (images) et Claude (vérification, intégration Flutter). Valable pour les trois directions artistiques.

## Fichiers

| Fichier | Rôle |
|---|---|
| `GRAPHICS_AUDIT.md` | État réel du code (écrans, 28 activités, 10 mécaniques, art programmatique, écarts E1–E14). |
| `GRAPHICS_INTEGRATION_PLAN.md` | Architecture d'intégration : arborescence `assets/graphics/`, registre et repli, calques, thèmes, budget, livraison par lots. |
| `STORYBOARD.md` | Narration (réveil de Zakaria), mondes, déclencheurs, scènes S00–S19. |
| `ART_DIRECTION_REQUIREMENTS.md` | Règles de dessin, fiches personnages (nombre de fichiers), blocs de style des trois directions. |
| `ASSETS_INVENTORY.csv` | **Source unique** de l'inventaire : une ligne par ressource (séparateur « ; », UTF-8 avec BOM, s'ouvre directement dans Excel). |
| `ASSETS_MANIFEST.json` | Même inventaire en JSON, **généré** depuis le CSV (ne pas modifier à la main). |
| `IMAGE_GENERATION_PROMPTS.md` | Prompts prêts à coller dans ChatGPT, par lot et par famille, avec les identifiants produits. |
| `tools/build_manifest.py` | Vérifie le CSV et régénère le JSON et la partie chiffrée de ce README. |
| `tools/seed_inventory.py` | A servi à écrire la première version du CSV ; ne plus le relancer (il écrase le CSV, option `--force` obligatoire). |

Après toute modification du CSV : `python3 docs/graphics/tools/build_manifest.py` (Python 3 seul, sans dépendance). Le script refuse d'écrire s'il trouve une erreur et contrôle : en-tête exact, identifiants, fichiers et chemins uniques, nommage `[a-z0-9_]`, toiles natives ChatGPT (1024×1024, 1536×1024, 1024×1536), chemin = `assets/graphics/<id>.webp`, dépendances existantes et jamais dans un lot postérieur, couverture du code (28 activités, 10 mécaniques, 41 `PropKind`, 53 objets de la boutique, 17 trophées, 12 décorations, 6 thèmes, écrans, scènes S00–S19), présence de chaque ressource dans un prompt, concordance CSV ↔ JSON. `--check` vérifie sans rien écrire (utilisable en intégration continue).

## Conventions de l'inventaire

- **Identifiant** = chemin relatif sous `assets/graphics/` sans extension (plan § 1), par exemple `characters/luna/luna_tq_corps`. **Fichier livré** = dernier segment + `.png` (`luna_tq_corps.png`) ; fichier intégré = même nom en `.webp`. Les ressources non embarquées ont un identifiant `references/…` (feuilles de référence, planches de style, poses maîtresses, compositions de décor) ou `app/…` (sources de l'icône Android, converties par `tools/icons/make_icons.py`).
- **Dimensions** : toujours la toile livrée par ChatGPT ; la taille embarquée (réduction à 512 px des icônes, à 384 px des cadres, rognage des calques) est dans `format_integration`. Une seule résolution par ressource.
- **WebP à l'intégration** : qualité 90 pour personnages, icônes, objets et interface ; 85 pour les décors plein cadre et les plans (plan § 7.1).
- **Ancrage** : `x/y` normalisés 0–1 dans la toile livrée, suivis d'un commentaire. `0.000/0.000 … (canvasPos)` = calque livré à sa place sur une toile commune : Claude le rogne et enregistre sa position.
- **`ecran_ou_jeu`** : jetons contrôlés : écrans (`accueil`, `jeu`, `resultats`, `pause`, `chateau`, `jardin`, `garde_robe`, `trophees`, `onboarding`, `lancement`, `parents_porte`, `parents`, `tour`, `monde`, `histoire`), `act:<id d'activité>`, `meca:<mécanique>`, `monde:<lieu>`, `theme:<thème>`, scènes `S00`…`S19`, `production`.
- **États des objets interactifs** (normal, sélectionné, correct, incorrect) : faits par Flutter (halo teinté, échelle, secousse, étincelles), sans image distincte, sauf quand l'état change réellement la forme : coffre fermé / ouvert, fleur-lettre en bouton / ouverte, cinq états de la tour, château en ruine / restauré.

## Décisions prises dans l'inventaire

1. **Mutualiser plutôt que multiplier** (colonne `mutualise_avec`) : un seul poisson, un seul wagon, une seule marche, une seule pièce (`coin` pour `coin1`, `coin2`, `coin5` : teinte et taille par Flutter, valeur écrite par Flutter), une seule clé de cristal (`icons/props/key`, teintée par monde, sert aussi d'objet « clé »), un seul éclat de fragment, une seule grappe de cristaux, un seul champignon chantant, une seule pierre de gué : versions en niveaux de gris dérivées par Claude et recolorées par Flutter. La couronne royale et la baguette étoile de Kenza remplacent les `PropKind` `crown` et `wand` ; le repère `lieu_chateau_kenza` remplace `castleSmall` ; le rig de Pistache remplace `dragon`. Les 8 objets du jardin sont les icônes `PropKind` correspondantes. Les vignettes de la garde-robe et de l'étagère du château sont les calques eux-mêmes, rognés ; les vignettes de thème sont les ciels réduits. Flèche retour et pointe de bulle par symétrie ; étoile vide et trophée non gagné par désaturation.
2. **Château** : un seul calque « ruine » recouvert pièce par pièce par les 12 parties restaurées, plus un socle (14 fichiers au lieu des 24 états évoqués au plan § 2.3).
3. **Thèmes — ce qui change réellement** : en P1, le ciel et l'horizon (`<t>_ciel`, derrière tous les lieux extérieurs), un premier plan d'angle (`<t>_premier_plan`) et une planche de particules par thème ; le thème princesses est l'ensemble par défaut (`worlds/commun/ciel_royaume`, `premier_plan_royaume`, `ui/fx/particules_royaume`). En P2, le premier plan de chacun des 7 lieux extérieurs et les 3 tuiles de carte sont redessinés par thème, plus 3 objets d'habillage par thème. Les intérieurs (académie, bibliothèque, grotte, palais, sommet de la tour) ne sont pas redessinés : teinte, particules et objets du thème suffisent. Les plans médians, qui portent l'identité d'un lieu, ne changent pas (plan § 6). Les surcharges commencent par le nom du thème (`neiges_jardin_lettres_near`) pour que tous les noms de fichiers restent uniques : le registre retire ce préfixe pour retrouver la ressource par défaut.
4. **Images des mots : les 310 OpenMoji sont conservés** (liés à ~1 450 contenus validés ou à valider, jeu homogène, licence CC BY-SA déjà en place, aucun coût de production). P2 au plus : 8 mots du merveilleux redessinés dans le style du royaume (fée, prince, princesse, lutin, dragon, licorne, magicien, sirène), parce que ce sont eux qui côtoient les personnages illustrés et qu'OpenMoji y est le plus éloigné du style ; château, couronne et trésor réutilisent des ressources existantes. Les pictogrammes de nombres (touches 0–9) contiennent un chiffre écrit : ils seront remplacés par les constellations de dé que Flutter dessine déjà (`_CountView`), sans image nouvelle. Remplacement mot par mot via le registre, sans toucher aux contenus.
5. **Diamants** : absents du code (monnaie unique : les étoiles, `rewards.dart`) et du storyboard ; non produits. L'éclat de cristal (`story/narration/fragment_sort`) joue le rôle de « gemme » visible.
6. **Peau de Kenza** : l'inventaire suit `ART_DIRECTION_REQUIREMENTS.md` (teinte des calques de peau par Flutter, à tester sur le lot 01) ; l'alternative du plan § 5.4 (7 variantes de tête, de corps et de bras) multiplierait ces fichiers par 7 et n'est pas inventoriée.
7. **Ressources non embarquées** : les 15 feuilles de personnages et 4 planches de style vont dans `docs/graphics/references/` (règle d'ART § 1.3) ; les poses maîtresses et compositions de décor, indispensables au contrôle des calques, restent dans le dossier du lot hors dépôt (`/mnt/project-files/graphics-inbox/lot_NN_…/poses/` et `compositions/`). Jamais de photo nulle part.
8. **Personnages** : nombres de fichiers identiques à `ART_DIRECTION_REQUIREMENTS.md` (Kenza 61, Luna 37, Zakaria 19, bulle 4, gardiens 69, Reine et Marina 14) ; s'y ajoutent 8 personnages d'histoires en une seule image (P2).

<!-- >>> généré par tools/build_manifest.py -->
## Totaux (calculés par `tools/build_manifest.py`, ne pas modifier à la main)

Lignes de l'inventaire : **615**, dont **614 ressources uniques à produire** (560 embarquées dans l'application, 54 non embarquées : feuilles de référence, poses maîtresses, compositions de décor, sources de l'icône Android) et 1 ressource existante conservée (310 pictogrammes OpenMoji, une ligne).

### Par catégorie et par priorité (ressources à produire)

| Catégorie | P0 | P1 | P2 | Total |
|---|---|---|---|---|
| `personnage` | 60 | 126 | 22 | 208 |
| `theme` | 0 | 15 | 68 | 83 |
| `decor` | 7 | 39 | 0 | 46 |
| `objet` | 1 | 34 | 0 | 35 |
| `icone_activite` | 28 | 0 | 0 | 28 |
| `chateau` | 0 | 26 | 0 | 26 |
| `narration` | 9 | 12 | 1 | 22 |
| `pose_maitresse` | 5 | 13 | 2 | 20 |
| `mini_jeu` | 0 | 19 | 0 | 19 |
| `recompense` | 0 | 17 | 2 | 19 |
| `reference` | 6 | 11 | 2 | 19 |
| `histoire` | 0 | 0 | 18 | 18 |
| `icone_navigation` | 7 | 9 | 1 | 17 |
| `ui` | 8 | 9 | 0 | 17 |
| `composition_decor` | 1 | 11 | 0 | 12 |
| `icone_lieu` | 10 | 0 | 0 | 10 |
| `illustration_pedagogique` | 0 | 0 | 8 | 8 |
| `app` | 3 | 0 | 2 | 5 |
| `fx` | 1 | 1 | 0 | 2 |
| **Total** | **146** | **342** | **126** | **614** |

Statut par rapport à l'existant : créer 359, remplacer 255, conserver 1.

Poids embarqué maximal (somme des plafonds `poids_max_ko`, WebP) : P0 19.1 Mo, P1 51.7 Mo, P2 31.1 Mo, total 101.9 Mo. Budget du plan (§ 7.2) : 60 Mo, refus au-delà de 70 Mo. Les plafonds P0 + P1 (70.8 Mo) dépassent le budget : ce sont des maxima (un calque rogné pèse en pratique 20 à 50 % de son plafond), mais le poids réel doit être mesuré dès le lot 01 avant d'engager les déclinaisons P2.

### Ordre de production par lots

Chaque lot est intégrable seul : un rig (personnage, château) n'est activé que si toutes ses parties obligatoires sont présentes, sinon l'art programmatique actuel s'affiche (repli du registre, plan § 2.3). Les dépendances d'une ressource sont toujours dans le même lot ou dans un lot antérieur (vérifié par le script).

| Lot | Nom | À produire | Embarquées | Priorités | Poids max | Objectif |
|---|---|---|---|---|---|---|
| lot_00 | Existant conservé | 0 | 0 | — | 0.0 Mo | Ressources déjà présentes et gardées telles quelles (rien à produire). |
| lot_01 | Accueil et compagnons | 142 | 131 | P0 130 / P1 12 | 17.0 Mo | Refonte visible immédiate : Luna complète (hors garde-robe), Kenza de 3/4, carte du royaume avec les lieux et la tour, 28 icônes d'activités, navigation, interface de base, logo et icône de l'application. |
| lot_02 | Objets, trophées et onglets | 58 | 57 | P1 58 | 3.2 Mo | Remplacer les 41 PropKind (35 images), les 18 trophées, le badge de diplôme et les onglets de la garde-robe. |
| lot_03 | Garde-robe et palais | 58 | 54 | P1 58 | 10.4 Mo | Kenza de face, couronnes, baguettes, accessoires et Luna arc-en-ciel, palais des récompenses, jardin, Étincelle. |
| lot_04 | Château de Kenza | 31 | 29 | P1 31 | 5.6 Mo | Château en calques (socle, ruine, 12 parties, 12 décorations), décor du château, tapis des ordres de la reine. |
| lot_05 | Zakaria et la tour | 53 | 46 | P0 16 / P1 37 | 7.8 Mo | Zakaria, bulle de cristal, scènes de la tour, fragments, objets magiques, Pompon : débloque S00 et S10–S16. |
| lot_06 | Jardin des lettres et forêt des sons | 37 | 31 | P1 37 | 6.0 Mo | Deux premiers mondes, Monsieur Radis, Pistache, objets de la pêche, du memory, des rimes et du labyrinthe. |
| lot_07 | Gare des syllabes et académie | 32 | 26 | P1 32 | 5.2 Mo | Mondes 3 et 4, Chef Tchou-Tchou, fée Virgule, rails, supports d'écriture communs. |
| lot_08 | Bibliothèque et village | 30 | 24 | P1 30 | 5.5 Mo | Mondes 5 et 6, Plume, Madame Pomme, livre ouvert, pommier, étal, rivière. |
| lot_09 | Grotte et île | 30 | 24 | P1 30 | 5.1 Mo | Mondes 7 et 8, Lumi, Pinçon, plateau des formes, parterre, carte au trésor. |
| lot_10 | Ambiances des thèmes | 17 | 17 | P1 17 | 4.9 Mo | Ciel, premier plan et particules des 6 thèmes : le thème change vraiment l'extérieur. |
| lot_11 | Personnages et histoires (P2) | 54 | 50 | P2 54 | 12.8 Mo | La Reine, Marina, personnages et couvertures des 15 histoires, scènes manquantes, mots du merveilleux, diplôme, carte de la saison 2. |
| lot_12 | Déclinaisons complètes (P2) | 72 | 71 | P2 72 | 18.3 Mo | Premiers plans et carte redessinés par thème, objets d'habillage des thèmes, icône monochrome, écran de chargement, trophée de quête, imprimer. |

### Couverture du code et du storyboard

Nombre de ressources de l'inventaire qui servent à chaque élément (colonne `ecran_ou_jeu`). Le script échoue si un élément n'a aucune ressource.

**Activités (`lib/games/activities.dart`)** : `peche_lettres` 7, `bulles` 5, `train_syllabes` 15, `memory_mots` 14, `mot_disparu` 5, `dragon_sons` 15, `foret_rimes` 6, `labyrinthe` 7, `chasse_tresor` 13, `coffres_secrets` 6, `mots_magiques` 7, `baguette_tracer` 18, `dictee_fee` 15, `atelier_lettres` 8, `puzzle_phrases` 6, `livre_phrases` 5, `panier_pommes` 14, `marchand` 14, `escaliers` 6, `pont_calculs` 6, `nombres_chateau` 9, `puzzle_geo` 5, `jardin_suites` 7, `detective` 12, `memory_sonore` 7, `histoires` 41, `ordres_reine` 28, `chronologie` 7.

**Mécaniques (`lib/games/mechanics/`)** : `choice` 39, `order` 39, `pairs` 16, `sort` 24, `trace` 4, `quantity` 9, `maze` 29, `shapes` 3, `story` 40, `instructions` 26.

**Écrans** : `lancement` 5, `onboarding` 90, `accueil` 185, `jeu` 121, `resultats` 78, `pause` 27, `chateau` 95, `jardin` 21, `garde_robe` 106, `trophees` 44, `parents_porte` 2, `parents` 2, `tour` 49, `monde` 245, `histoire` 33.

**Mondes** : `chateau_kenza` 30, `jardin_lettres` 20, `foret_sons` 21, `gare_syllabes` 19, `academie_ecriture` 12, `bibliotheque` 11, `village_maths` 20, `grotte_enigmes` 12, `ile_tresors` 25, `palais_recompenses` 9, `tour_zakaria` 14.

**Thèmes** : `princesses` 7, `licornes` 16, `neiges` 16, `sirenes` 16, `fees` 16, `bonbons` 16.

**Scènes du storyboard** : `S00` 106, `S01` 66, `S02` 42, `S03` 39, `S04` 39, `S05` 37, `S06` 39, `S07` 38, `S08` 38, `S09` 42, `S10` 66, `S11` 106, `S12` 65, `S13` 66, `S14` 68, `S15` 95, `S16` 97, `S17` 14, `S18` 69, `S19` 23.

<!-- <<< généré -->
