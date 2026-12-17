# Ressources graphiques — inventaire et production (V1.1)

Dossier de travail pour Marwen (validation, envoi des prompts à ChatGPT), ChatGPT (images) et Claude (vérification, intégration Flutter, animation). Direction artistique **validée par Marwen le 17/12** : **« Aventure féerique premium »** (personnages jouables en chibi 3D stylisé premium, palette officielle de 8 couleurs, scènes narratives en rendu cartoon cinématographique plus détaillé : `ART_DIRECTION_REQUIREMENTS.md` § 0). Toutes les ressources sont des images matricielles (PNG livrés → WebP intégrés) ; l'art programmatique actuel reste le repli.

**Première étape : lot 01 « Validation des personnages »** (54 ressources) : propositions de visage stylisé de Kenza et de Zakaria, fiches de référence officielles des trois personnages (turnaround face / 3/4 / profil / dos, planche d'expressions, planche bouches + yeux), poses 3/4 de Luna et de Kenza et leur première découpe test en calques, montée sur appareil par Claude. Rien d'autre n'est lancé avant sa validation (procédure et critères : `IMAGE_GENERATION_PROMPTS.md`, lot 01).

**Confidentialité** : les personnages ressemblent à de vrais enfants. Dépôt **privé**, aucun hébergement public (ni GitHub Pages, ni dépôt public) sans validation de Marwen (`GRAPHICS_INTEGRATION_PLAN.md` § 11). Les images de référence du parent et les fiches de référence ne sont jamais copiées dans le dépôt : pack du parent dans `/mnt/project-files/graphics-references/pack_parent/`, fiches validées dans `/mnt/project-files/graphics-references/feuilles/`, poses et compositions dans le dossier du lot (`/mnt/project-files/graphics-inbox/lot_NN_AAAAMMJJ/poses/` et `compositions/`), tous hors dépôt.

## Fichiers

| Fichier | Rôle |
|---|---|
| `GRAPHICS_AUDIT.md` | État réel du code (écrans, 28 activités, 10 mécaniques, art programmatique, écarts E1–E14). |
| `GRAPHICS_INTEGRATION_PLAN.md` | Architecture d'intégration : arborescence `assets/graphics/`, registre et repli, calques, **format du fichier de rig** (§ 5.2), **choix de la technique d'animation et clips communs** (§ 5.7), thèmes, budget, livraison par lots. |
| `STORYBOARD.md` | Narration validée (réveil de Zakaria, sommeil enchanté), mondes, **chapitres apprentissage + aventure** (§ 3.5), déclencheurs, scènes S00–S19 ; l'alternative « prison » est écartée (annexe). |
| `ART_DIRECTION_REQUIREMENTS.md` | Direction validée et bloc [STYLE] définitif, règles de dessin, fiches des personnages avec leurs descriptions définitives ([DESCRIPTION_KENZA], [DESCRIPTION_ZAKARIA], [DESCRIPTION_LUNA], gardiens) et, en **partie 2, les fiches de référence officielles** (vues, proportions, pivots, expressions, bouches et yeux, emplacements interchangeables, alignement des calques). |
| `ASSETS_INVENTORY.csv` | **Source unique** de l'inventaire : une ligne par ressource (séparateur « ; », UTF-8 avec BOM, s'ouvre directement dans Excel). |
| `ASSETS_MANIFEST.json` | Même inventaire en JSON, **généré** depuis le CSV (ne pas modifier à la main). |
| `IMAGE_GENERATION_PROMPTS.md` | Prompts prêts à coller dans ChatGPT (bloc de style et descriptions déjà insérés), en commençant par le **lot 01** (un prompt complet par ressource, procédure de validation et critères d'acceptation), puis par lot et par famille. **Généré** : ne pas le modifier à la main. |
| `tools/build_prompts.py` | Génère `IMAGE_GENERATION_PROMPTS.md` à partir du CSV et des blocs marqués `<!-- bloc:… -->` d'`ART_DIRECTION_REQUIREMENTS.md` : modifier ces blocs ou ce script, puis régénérer. |
| `tools/build_manifest.py` | Vérifie le CSV et régénère le JSON et la partie chiffrée de ce README. |
| `tools/seed_inventory.py` | A servi à écrire la toute première version du CSV ; ne plus le relancer (il écrase le CSV, option `--force` obligatoire ; il ne connaît pas les lots actuels). |

Après toute modification du CSV ou des blocs : `python3 docs/graphics/tools/build_prompts.py` puis `python3 docs/graphics/tools/build_manifest.py` (Python 3 seul, sans dépendance). Le script refuse d'écrire s'il trouve une erreur et contrôle : en-tête exact, identifiants, fichiers et chemins uniques, nommage `[a-z0-9_]`, toiles natives ChatGPT (1024×1024, 1536×1024, 1024×1536), chemin = `assets/graphics/<id>.webp`, dépendances existantes et jamais dans un lot postérieur, couverture du code (28 activités, 10 mécaniques, 41 `PropKind`, 53 objets de la boutique, 17 trophées, 12 décorations, 6 thèmes, écrans, scènes S00–S19), présence de chaque ressource dans un prompt, concordance CSV ↔ JSON. `--check` vérifie sans rien écrire (utilisable en intégration continue).

## Conventions de l'inventaire

- **Identifiant** = chemin relatif sous `assets/graphics/` sans extension (plan § 1), par exemple `characters/luna/luna_tq_corps`. **Fichier livré** = dernier segment + `.png` (`luna_tq_corps.png`) ; fichier intégré = même nom en `.webp`. Les ressources non embarquées ont un identifiant `references/…` (propositions de visage, fiches de référence officielles, feuilles des gardiens, planches de style, poses maîtresses, compositions de décor) ou `app/…` (sources de l'icône Android, converties par `tools/icons/make_icons.py`).
- **Dimensions** : toujours la toile livrée par ChatGPT ; la taille embarquée (réduction à 512 px des icônes, à 384 px des cadres, rognage des calques) est dans `format_integration`. Une seule résolution par ressource.
- **WebP à l'intégration** : qualité 90 pour personnages, icônes, objets et interface ; 85 pour les décors plein cadre et les plans (plan § 7.1).
- **Ancrage** : `x/y` normalisés 0–1 dans la toile livrée, suivis d'un commentaire. `0.000/0.000 … (canvasPos)` = calque livré à sa place sur une toile commune : Claude le rogne et enregistre sa position. Les pivots des pièces de Kenza, Zakaria et Luna sont dans `ART_DIRECTION_REQUIREMENTS.md` partie 2.
- **`ecran_ou_jeu`** : jetons contrôlés : écrans (`accueil`, `jeu`, `resultats`, `pause`, `chateau`, `jardin`, `garde_robe`, `trophees`, `onboarding`, `lancement`, `parents_porte`, `parents`, `tour`, `monde`, `histoire`), `act:<id d'activité>`, `meca:<mécanique>`, `monde:<lieu>`, `theme:<thème>`, scènes `S00`…`S19`, `production`.
- **États des objets interactifs** (normal, sélectionné, correct, incorrect) : faits par Flutter (halo teinté, échelle, secousse, étincelles), sans image distincte, sauf quand l'état change réellement la forme : coffre fermé / ouvert, fleur-lettre en bouton / ouverte, cinq états de la tour, château en ruine / restauré.
- **Animations** : jamais une illustration par mouvement ; les mouvements sont des clips JSON communs appliqués aux calques (plan § 5.7.4). Une nouvelle image n'est demandée que pour une silhouette qu'aucune combinaison des calques existants ne permet.

## Décisions prises dans l'inventaire

1. **Mutualiser plutôt que multiplier** (colonne `mutualise_avec`) : un seul poisson, un seul wagon, une seule marche, une seule pièce (`coin` pour `coin1`, `coin2`, `coin5` : teinte et taille par Flutter, valeur écrite par Flutter), une seule clé de cristal (`icons/props/key`, teintée par monde, sert aussi d'objet « clé »), un seul éclat de fragment, une seule grappe de cristaux, un seul champignon chantant, une seule pierre de gué : versions en niveaux de gris dérivées par Claude et recolorées par Flutter. La couronne royale et la baguette étoile de Kenza remplacent les `PropKind` `crown` et `wand` ; le repère `lieu_chateau_kenza` remplace `castleSmall` ; le rig de Pistache remplace `dragon`. Les 8 objets du jardin sont les icônes `PropKind` correspondantes. Les vignettes de la garde-robe et de l'étagère du château sont les calques eux-mêmes, rognés ; les vignettes de thème sont les ciels réduits. Flèche retour et pointe de bulle par symétrie ; étoile vide et trophée non gagné par désaturation.
2. **Château** : un seul calque « ruine » recouvert pièce par pièce par les 12 parties restaurées, plus un socle (14 fichiers au lieu des 24 états évoqués au plan § 2.3).
3. **Thèmes — ce qui change réellement** : en P1, le ciel et l'horizon (`<t>_ciel`, derrière tous les lieux extérieurs), un premier plan d'angle (`<t>_premier_plan`) et une planche de particules par thème ; le thème princesses est l'ensemble par défaut (`worlds/commun/ciel_royaume`, `premier_plan_royaume`, `ui/fx/particules_royaume`). En P2, le premier plan de chacun des 7 lieux extérieurs et les 3 tuiles de carte sont redessinés par thème, plus 3 objets d'habillage par thème. Les intérieurs (académie, bibliothèque, grotte, palais, sommet de la tour) ne sont pas redessinés : teinte, particules et objets du thème suffisent. Les plans médians, qui portent l'identité d'un lieu, ne changent pas (plan § 6). Les surcharges commencent par le nom du thème (`neiges_jardin_lettres_near`) pour que tous les noms de fichiers restent uniques : le registre retire ce préfixe pour retrouver la ressource par défaut.
4. **Images des mots : les 310 OpenMoji sont conservés** (liés à ~1 450 contenus validés ou à valider, jeu homogène, licence CC BY-SA déjà en place, aucun coût de production). P2 au plus : 8 mots du merveilleux redessinés dans le style du royaume (fée, prince, princesse, lutin, dragon, licorne, magicien, sirène). Les pictogrammes de nombres (touches 0–9) contiennent un chiffre écrit : ils seront remplacés par les constellations de dé que Flutter dessine déjà (`_CountView`), sans image nouvelle.
5. **Diamants** : absents du code (monnaie unique : les étoiles, `rewards.dart`) et du storyboard ; non produits. L'éclat de cristal (`story/narration/fragment_sort`) joue le rôle de « gemme » visible.
6. **Peau de Kenza** : l'inventaire suit `ART_DIRECTION_REQUIREMENTS.md` (teinte des calques de peau par Flutter, testée sur la découpe test du lot 01) ; l'alternative du plan § 5.4 (7 variantes de tête, de corps et de bras) n'est pas inventoriée. Décision ouverte n° 3.
7. **Ressources non embarquées** : 27 planches de référence (11 fiches officielles de Kenza, Zakaria et Luna au lot 01, 12 feuilles de gardiens, 4 planches de style) vont **hors dépôt** dans `/mnt/project-files/graphics-references/feuilles/` ; les poses maîtresses et compositions de décor, indispensables au contrôle des calques, restent dans le dossier du lot hors dépôt. Jamais de photo ni d'illustration de référence du parent dans le dépôt.
8. **Personnages** (fichiers embarqués, identiques à `ART_DIRECTION_REQUIREMENTS.md` § 1.9) : Kenza 83, Luna 41, Zakaria 33, bulle 4, gardiens 69, Reine et Marina 14 ; s'y ajoutent 8 personnages d'histoires en une seule image (P2). Hausse par rapport à la version précédente (61, 37, 21) : visage en **yeux + bouches séparés** (parole et clignement pour les trois personnages), **robe en haut et bas** (balancement de la jupe), **pieds ou jambes séparés** (marche sur la carte), bras « applaudir » et « réflexion ».
9. **Lot 01 redéfini** (« Validation des personnages ») : uniquement les propositions de visage, les fiches officielles et une découpe test de Luna 3/4 (21 calques) et de Kenza 3/4 (20 calques), qui sont de vrais calques du jeu. Tout l'ancien lot 01 (planches de style, reste de Luna et de Kenza 3/4, carte, icônes, interface, application) devient le lot 02, et les lots suivants sont décalés d'un rang (lot 13 au plus).
10. **Pas de sprite de profil ni de dos** : profil et dos servent seulement de référence (turnaround) ; les déplacements sur la carte se font en 3/4 retourné, avec un clip de marche (`ART_DIRECTION_REQUIREMENTS.md` § 1.6).
11. **Plafonds de poids** des calques de personnage fixés par type de pièce d'après une mesure (WebP q90 de `kenza_chibi.png` ramenée à 1 080 px : 179 Ko pour Kenza entière ; robe seule ≈ 114 Ko ; tête et cheveux ≈ 59 Ko) : 250 Ko corps, bas de robe, cape ; 120 Ko tête, haut de robe, cheveux arrière, crinière, queue, ailes, garniture ; 80 Ko bras, pieds, jambes, pattes, cheveux avant, corne, garniture du haut, accessoires ; 50 Ko yeux, bouches, expressions, lunettes ; 160 Ko personnages d'histoires. Décors (450 Ko opaque q85) et icônes (60 Ko à 512 px) inchangés.

## Harmonisations entre documents

- Chemin des personnages : `assets/graphics/characters/<perso>/` (gardiens : `characters/pnj/<nom>/`) partout ; fichiers de rig `<perso>_<orientation>.rig.json` et clips communs `characters/clips_communs.json` (plan § 5.2 et § 5.7.4).
- Nom du manifeste : `ASSETS_MANIFEST.json` partout : `docs/graphics/ASSETS_MANIFEST.json` = inventaire attendu (généré depuis le CSV) ; `assets/graphics/ASSETS_MANIFEST.json` = registre embarqué des fichiers réellement livrés (généré par `tools/graphics/check_assets.py --apply`).
- Surcharges de thème : identifiant `themes/<t>/…` et nom de fichier préfixé par le thème (`neiges_ciel`, `neiges_jardin_lettres_near`).
- Qualité WebP : q90 personnages, icônes, objets et interface ; q85 décors plein cadre, plans de parallaxe, château et illustrations opaques.
- Fiches de référence des trois personnages : identifiants `references/<p>_visage_propositions`, `_turnaround`, `_expressions`, `_bouches_yeux` (l'ancien `references/<p>_reference` est remplacé par `_turnaround` ; les gardiens gardent `references/<gardien>_reference`).
- Bouches de parole : cinq formes partout (fermée, M/B/P, E/I, A, O/U), pilotées par l'amplitude de la voix (`ART_DIRECTION_REQUIREMENTS.md` § 2.1, plan § 5.3).
- Château en 14 fichiers + 12 décorations ; contrôle de poids du script de lot : avertissement au-delà de 60 Mo, refus au-delà de 70 Mo.

## Décisions

### Closes (validées par Marwen le 17/12)

- Direction « Aventure féerique premium » et palette officielle **définitives**.
- Personnages jouables en **chibi 3D stylisé premium**, visages simplifiés et expressifs mais ressemblants ; **Kenza chibi = référence principale** (la 2,5D est écartée) ; **Zakaria exactement dans le même style** ; **Luna garde son identité**.
- Scènes narratives en **rendu cartoon cinématographique plus détaillé**, cohérent avec les versions jouables.
- **Aucun texte, prénom, bouton ni compteur** dans les images ; dialogues affichés et dits par l'application.
- Narration : **réveiller Zakaria** (sommeil enchanté, bulle de cristal) ; l'alternative « prison » est écartée (annexe du `STORYBOARD.md`).
- Dépôt privé, pas d'hébergement public sans validation.
- Animation V1.1 : **rig de calques maison en Flutter** (recommandation du plan § 5.7.2, à confirmer par l'essai sur appareil du lot 01).

### Ouvertes (à soumettre à Marwen)

1. **Choix des visages stylisés** : Marwen choisit l'une des trois propositions pour Kenza (01.01) puis pour Zakaria (01.05) ; rien d'autre n'est lancé avant ces validations.
2. ~~Âge et taille de Zakaria~~ **CLOS (17/12)** : Zakaria a 11 ans, Kenza 5 ans ; 4 têtes, 1,30 × la hauteur de Kenza (ART § 2.3). Ancienne note : un âge précis change seulement le réglage de taille dans Flutter.
3. **CLOS (17/12) : option (a) retenue, traits, teint et cheveux de Kenza conservés.** Peau et cheveux personnalisables pour une Kenza ressemblante : (a) retirer les onglets « Couleur de peau » et « Couleur des cheveux » pour l'héroïne illustrée et garder coiffures, robes, couronnes, baguettes (recommandé) ; (b) garder la teinte par Flutter (inventaire actuel, testée sur la découpe du lot 01) ; (c) 7 variantes de tête, corps et bras (coût ×7, non inventorié).
4. **Voix de Kenza et de Zakaria** dans les scènes : voix d'enfant de synthèse, voix enregistrée par la famille, ou répliques rapportées par Luna (`STORYBOARD.md` § 3.5). En attendant : bulle affichée et voix existante.
5. **Yeux et bouches séparés ou têtes entières** : décidé sur la découpe test du lot 01 (raccord de teinte sur la tête 3D, plan § 5.6).
6. **Rive plus tard pour Luna** : seulement si l'essai sur appareil montre un rig trop raide et si un humain anime dans l'éditeur Rive (plan § 5.7.2).
7. **Rôle de la Reine** (P2) : maman-reine ou reine des fées. `[DESCRIPTION_REINE]` reste à écrire avant le lot 12.
8. **Couronne de Zakaria** : absente de la référence (il porte un blason à couronne sur l'épaule). `zakaria_couronne` est gardée pour le final (S16) ; à supprimer si Marwen préfère Zakaria sans couronne.
9. **Révélation finale (Pompon)** : facultative, à valider (`STORYBOARD.md` § 1.1).

<!-- >>> généré par tools/build_manifest.py -->
## Totaux (calculés par `tools/build_manifest.py`, ne pas modifier à la main)

Lignes de l'inventaire : **677**, dont **676 ressources uniques à produire** (614 embarquées dans l'application, 62 non embarquées : feuilles de référence, poses maîtresses, compositions de décor, sources de l'icône Android) et 1 ressource existante conservée (310 pictogrammes OpenMoji, une ligne).

### Par catégorie et par priorité (ressources à produire)

| Catégorie | P0 | P1 | P2 | Total |
|---|---|---|---|---|
| `personnage` | 94 | 146 | 22 | 262 |
| `theme` | 0 | 15 | 68 | 83 |
| `decor` | 7 | 39 | 0 | 46 |
| `objet` | 1 | 34 | 0 | 35 |
| `icone_activite` | 28 | 0 | 0 | 28 |
| `reference` | 14 | 11 | 2 | 27 |
| `chateau` | 0 | 26 | 0 | 26 |
| `narration` | 9 | 12 | 1 | 22 |
| `pose_maitresse` | 5 | 13 | 2 | 20 |
| `mini_jeu` | 0 | 19 | 0 | 19 |
| `recompense` | 0 | 17 | 2 | 19 |
| `histoire` | 0 | 0 | 18 | 18 |
| `icone_navigation` | 7 | 9 | 1 | 17 |
| `ui` | 8 | 9 | 0 | 17 |
| `composition_decor` | 1 | 11 | 0 | 12 |
| `icone_lieu` | 10 | 0 | 0 | 10 |
| `illustration_pedagogique` | 0 | 0 | 8 | 8 |
| `app` | 3 | 0 | 2 | 5 |
| `fx` | 1 | 1 | 0 | 2 |
| **Total** | **188** | **362** | **126** | **676** |

Statut par rapport à l'existant : créer 435, remplacer 241, conserver 1.

Poids embarqué maximal (somme des plafonds `poids_max_ko`, WebP) : P0 15.1 Mo, P1 41.4 Mo, P2 30.0 Mo, total 86.6 Mo. Poids réel estimé (calques de personnage à 35 % de leur plafond, autres ressources à 80 %, d'après la mesure du plan § 7.2) : P0 8.6 Mo, P1 27.1 Mo, P2 22.8 Mo, total 58.5 Mo. Budget du plan (§ 7.2) : 60 Mo de poids réel mesuré, refus au-delà de 70 Mo. Les plafonds P0 + P1 (56.6 Mo, estimés à 35.7 Mo réels) tiennent dans le budget ; les déclinaisons P2 (surtout les thèmes) ne sont engagées que si le poids mesuré des lots 01 à 11 le permet.

### Ordre de production par lots

Chaque lot est intégrable seul : un rig (personnage, château) n'est activé que si toutes ses parties obligatoires sont présentes, sinon l'art programmatique actuel s'affiche (repli du registre, plan § 2.3). Les dépendances d'une ressource sont toujours dans le même lot ou dans un lot antérieur (vérifié par le script).

| Lot | Nom | À produire | Embarquées | Priorités | Poids max | Objectif |
|---|---|---|---|---|---|---|
| lot_00 | Existant conservé | 0 | 0 | — | 0.0 Mo | Ressources déjà présentes et gardées telles quelles (rien à produire). |
| lot_01 | Validation des personnages | 67 | 54 | P0 66 / P1 1 | 4.6 Mo | Uniquement ce qu'il faut pour valider Kenza, Zakaria et Luna avant toute autre image : propositions de visage stylisé (Kenza, Zakaria), fiches de référence officielles (turnaround, planche d'expressions, planche bouches + yeux) des trois personnages, et première découpe test en calques (Luna 3/4 et Kenza 3/4) pour valider la méthode d'animation sur appareil. |
| lot_02 | Accueil et compagnons | 119 | 111 | P0 106 / P1 13 | 9.3 Mo | Planches de style, Luna complète (hors garde-robe), Kenza de 3/4 complète, carte du royaume avec les lieux et la tour, 28 icônes d'activités, navigation, interface de base, logo et icône de l'application. |
| lot_03 | Zakaria et la tour | 66 | 60 | P0 16 / P1 50 | 6.5 Mo | Zakaria, bulle de cristal, scènes de la tour, fragments, objets magiques, Pompon : débloque S00 et S10–S16. |
| lot_04 | Objets, trophées et onglets | 57 | 57 | P1 57 | 3.2 Mo | Remplacer les 41 PropKind (35 images), les 18 trophées, le badge de diplôme et les onglets de la garde-robe. |
| lot_05 | Garde-robe et palais | 64 | 60 | P1 64 | 6.6 Mo | Kenza de face, couronnes, baguettes, accessoires et Luna arc-en-ciel, palais des récompenses, jardin, Étincelle. |
| lot_06 | Château de Kenza | 31 | 29 | P1 31 | 5.6 Mo | Château en calques (socle, ruine, 12 parties, 12 décorations), décor du château, tapis des ordres de la reine. |
| lot_07 | Jardin des lettres et forêt des sons | 37 | 31 | P1 37 | 4.3 Mo | Deux premiers mondes, Monsieur Radis, Pistache, objets de la pêche, du memory, des rimes et du labyrinthe. |
| lot_08 | Gare des syllabes et académie | 32 | 26 | P1 32 | 3.7 Mo | Mondes 3 et 4, Chef Tchou-Tchou, fée Virgule, rails, supports d'écriture communs. |
| lot_09 | Bibliothèque et village | 30 | 24 | P1 30 | 4.1 Mo | Mondes 5 et 6, Plume, Madame Pomme, livre ouvert, pommier, étal, rivière. |
| lot_10 | Grotte et île | 30 | 24 | P1 30 | 3.9 Mo | Mondes 7 et 8, Lumi, Pinçon, plateau des formes, parterre, carte au trésor. |
| lot_11 | Ambiances des thèmes | 17 | 17 | P1 17 | 4.9 Mo | Ciel, premier plan et particules des 6 thèmes : le thème change vraiment l'extérieur. |
| lot_12 | Personnages et histoires (P2) | 54 | 50 | P2 54 | 11.7 Mo | La Reine, Marina, personnages et couvertures des 15 histoires, scènes manquantes, mots du merveilleux, diplôme, carte de la saison 2. |
| lot_13 | Déclinaisons complètes (P2) | 72 | 71 | P2 72 | 18.3 Mo | Premiers plans et carte redessinés par thème, objets d'habillage des thèmes, icône monochrome, écran de chargement, trophée de quête, imprimer. |

### Couverture du code et du storyboard

Nombre de ressources de l'inventaire qui servent à chaque élément (colonne `ecran_ou_jeu`). Le script échoue si un élément n'a aucune ressource.

**Activités (`lib/games/activities.dart`)** : `peche_lettres` 7, `bulles` 5, `train_syllabes` 15, `memory_mots` 14, `mot_disparu` 5, `dragon_sons` 15, `foret_rimes` 6, `labyrinthe` 7, `chasse_tresor` 13, `coffres_secrets` 6, `mots_magiques` 7, `baguette_tracer` 18, `dictee_fee` 15, `atelier_lettres` 8, `puzzle_phrases` 6, `livre_phrases` 5, `panier_pommes` 14, `marchand` 14, `escaliers` 6, `pont_calculs` 6, `nombres_chateau` 9, `puzzle_geo` 5, `jardin_suites` 7, `detective` 12, `memory_sonore` 7, `histoires` 41, `ordres_reine` 28, `chronologie` 7.

**Mécaniques (`lib/games/mechanics/`)** : `choice` 39, `order` 49, `pairs` 16, `sort` 24, `trace` 4, `quantity` 9, `maze` 39, `shapes` 3, `story` 40, `instructions` 26.

**Écrans** : `lancement` 5, `onboarding` 130, `accueil` 220, `jeu` 155, `resultats` 112, `pause` 37, `chateau` 129, `jardin` 21, `garde_robe` 122, `trophees` 44, `parents_porte` 2, `parents` 2, `tour` 63, `monde` 245, `histoire` 33.

**Mondes** : `chateau_kenza` 30, `jardin_lettres` 20, `foret_sons` 21, `gare_syllabes` 19, `academie_ecriture` 12, `bibliotheque` 11, `village_maths` 20, `grotte_enigmes` 12, `ile_tresors` 25, `palais_recompenses` 9, `tour_zakaria` 14.

**Thèmes** : `princesses` 7, `licornes` 16, `neiges` 16, `sirenes` 16, `fees` 16, `bonbons` 16.

**Scènes du storyboard** : `S00` 141, `S01` 100, `S02` 66, `S03` 63, `S04` 63, `S05` 61, `S06` 63, `S07` 62, `S08` 62, `S09` 52, `S10` 76, `S11` 116, `S12` 100, `S13` 101, `S14` 103, `S15` 105, `S16` 145, `S17` 27, `S18` 103, `S19` 33.

<!-- <<< généré -->
