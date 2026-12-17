# Exigences artistiques — personnages et créatures (V1.1)

Pour : ChatGPT (génération d'images), Marwen (validation, envoi des prompts et des images de référence), Claude (découpe finale, intégration Flutter, animation).
La direction artistique est **choisie et validée par Marwen le 17/12** : « Aventure féerique premium » (section 0). Les **fiches de référence officielles** de Kenza, Zakaria et Luna (partie 2) sont produites et validées **avant toute pose** (lot 01 « Validation des personnages »). La partie 1 donne les règles communes et les fiches des personnages ; les trois directions de départ sont conservées en annexe, **non retenues**.
La narration (scènes, poses demandées, gardiens) est décrite dans `STORYBOARD.md`.

Rappel de la répartition : ChatGPT fournit des images fixes (PNG à fond transparent). Il ne fournit ni Rive, ni Spine, ni Lottie. Toute animation est construite dans Flutter à partir de **calques séparés** (translation, rotation, échelle, fondu, échange d'images). Toutes les ressources deviennent des images matricielles (PNG livrés → WebP intégrés) ; le dessin programmatique actuel (`lib/ui/art/`) reste seulement le **repli** quand une image manque.

---

## 0. Direction retenue : Aventure féerique premium

### 0.1 Décision

Source : pack de références envoyé par Marwen (illustrations `kenza_chibi.png`, `kenza_2_5D.png`, `kenza_conte.png`, `kenza_zakaria_luna.png`, palette `palette.json`).

**Validé par Marwen le 17/12 (décisions closes)** : direction « Aventure féerique premium » et palette officielle définitives ; personnages jouables en **chibi 3D stylisé premium**, visages simplifiés et expressifs mais ressemblants ; **Kenza chibi = référence principale** (la 2,5D est écartée) ; **Zakaria exactement dans le même style** ; **Luna garde son identité** (licorne « peluche » de la scène de groupe) ; scènes narratives en **rendu cartoon cinématographique plus détaillé**, cohérent avec les versions jouables ; **aucun texte, prénom, bouton ni compteur dans les images** (les dialogues sont affichés et dits par l'application) ; narration « réveiller Zakaria » (sommeil enchanté).

- **Rendu** : 3D stylisée brillante, type film d'animation familial ; matières satinées et pailletées, or poli, pierres en cœur ; lumière chaude et dorée ; décors féeriques (château lavande à toits violets et dorures, cascade, pont arrondi, arbres en fleurs roses, papillons, ciel bleu clair).
- **Palette officielle** (8 couleurs, `palette.json`) : Lavande `#B49AEB`, Rose royal `#F49AC2`, Or magique `#FFC94A`, Turquoise `#63D9C6`, Bleu ciel `#8CCBFF`, Vert féerique `#A6DB92`, Violet nuit `#39245D`, Crème `#FFF5E3`.
- **Kenza de référence : la version chibi** (`kenza_chibi.png` : grosse tête, lisible en petit ; **3,5 têtes** mesurées sur l'illustration, sommet des cheveux → menton = 1 tête). Décision close : la version 2,5D n'est plus une alternative.
- **Visages stylisés pour tous les personnages du jeu** (sprites, calques, icônes) : les visages des illustrations de référence sont quasi photoréalistes. Les personnages du jeu gardent la ressemblance par la **coiffure, la couleur et la texture des cheveux, le teint, la forme du sourire, les lunettes et la tenue**, mais leur visage est **stylisé** façon film d'animation 3D (très grands yeux expressifs, nez minuscule, bouche simple, peau lisse). Raisons : (1) l'animation par calques (yeux, paupières, bouche échangés) d'un visage photoréaliste produit un effet dérangeant ; (2) ChatGPT ne garde pas un visage réaliste identique sur des dizaines de poses et de calques, alors qu'un visage stylisé se reproduit fidèlement. La stylisation se fait **une fois**, au lot 01 de `IMAGE_GENERATION_PROMPTS.md` (trois propositions de visage, Marwen en choisit une), et les fiches de référence officielles qui en sortent (partie 2) font foi.
- **Exception** : le **rendu cartoon cinématographique plus détaillé** (visages un peu plus fins, lumière plus travaillée, décor riche) est réservé aux **grandes illustrations fixes** de l'histoire (couvertures et scènes plein cadre, écran titre), qui ne sont jamais découpées ni animées par calques. Les personnages y restent **reconnaissables comme leurs versions jouables** (même coiffure, mêmes couleurs, même tenue, mêmes proportions à ±10 %). Toujours un dessin, jamais une retouche de photo.

### 0.2 Bloc [STYLE] définitif (à coller tel quel en tête de chaque prompt)

<!-- bloc:STYLE (lu par le générateur de IMAGE_GENERATION_PROMPTS.md : ne pas changer ce marqueur) -->
```text
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
```

Pour les illustrations fixes plein cadre (exception du § 0.1), les prompts ajoutent après le bloc : « Exception illustration fixe : rendu cartoon cinématographique plus détaillé, visages un peu plus détaillés mais identiques aux fiches de référence, toujours dessinés. »

Correspondance indicative de la palette :

| Couleur | Usages principaux |
|---|---|
| Lavande `#B49AEB` | murs du château, crinière de Luna (2e ton), cadres d'interface, ciel du soir |
| Rose royal `#F49AC2` | robe de Kenza par défaut, crinière de Luna (1er ton), fleurs, boutons principaux |
| Or magique `#FFC94A` | dorures, diadème, corne de Luna, étoiles, clés, trophées |
| Turquoise `#63D9C6` | eau, cascade, cristal, accents de réussite |
| Bleu ciel `#8CCBFF` | ciel, bulle de cristal, accents froids |
| Vert féerique `#A6DB92` | herbe, feuillages, collines |
| Violet nuit `#39245D` | ombres les plus sombres, contours d'interface, toits sombres |
| Crème `#FFF5E3` | fonds clairs d'interface, lumières, pelage de Luna dans la lumière |

### 0.3 Images de référence du parent : traitement

- Les illustrations du pack ressemblent à de vrais enfants. **Elles ne sont jamais copiées dans le dépôt** (ni `docs/`, ni `assets/`, ni ticket, ni capture), ni publiées. Elles restent dans le dossier de travail hors dépôt **`/mnt/project-files/graphics-references/`** :
  - `pack_parent/` : le pack de Marwen tel qu'envoyé (01_Illustrations, 02_Maquettes_Claude, 03_Palette) ;
  - `feuilles/` : les fiches de référence officielles validées (lot 01 : propositions de visage, turnaround, planche d'expressions, planche bouches + yeux de chaque personnage ; puis une feuille par gardien) et les planches de style ;
  - les poses maîtresses et compositions de décor restent dans le dossier de chaque lot (`/mnt/project-files/graphics-inbox/lot_NN_…/poses/` et `compositions/`).
- Dans le dépôt, les personnages sont décrits **par des mots** (fiches ci-dessous), jamais par une image ni un nom de fichier de photo.
- Les images de référence sont jointes par Marwen **directement dans la conversation ChatGPT**, à chaque prompt de personnage (règle des prompts).
- Constats techniques sur le pack (à ne pas reproduire dans les livraisons) :
  - `kenza_chibi.png` et `kenza_2_5D.png` (1024×1536) ont un vrai canal alpha propre ; l'opacité maximale est 254 au lieu de 255 (défaut de ChatGPT) : le script de lot ramène tout alpha ≥ 250 à 255.
  - `kenza_conte.png` n'a **pas de vraie transparence** : un fond papier crème-rosé est incrusté avec un alpha partiel sur toute la toile (aucun pixel à alpha 0). Inutilisable comme sprite ; c'est exactement le défaut que le contrôle « fond transparent » refuse.
  - `kenza_zakaria_luna.png` (1536×1024, opaque) contient des **prénoms incrustés** dans des cartouches : interdit dans toute ressource livrée (les textes sont faits par Flutter). Elle sert seulement de référence d'apparence pour Zakaria et Luna, et de référence d'ambiance pour les décors.
  - Aucun sprite individuel de Zakaria n'est fourni : ses fiches de référence sont produites au lot 01.

---

## Partie 1 — Exigences communes

### 1.1 Formats imposés

| Règle | Valeur |
|---|---|
| Tailles de génération | Uniquement les tailles natives de ChatGPT : **1024×1536** (portrait), **1536×1024** (paysage), **1024×1024** (carré). Ne jamais demander d'agrandissement. |
| Format livré par ChatGPT | PNG 32 bits (RGBA), **vrai fond transparent** |
| Format intégré dans l'app | WebP avec alpha converti par Claude : **qualité 90** pour personnages, icônes, objets et interface ; **qualité 85** pour les décors plein cadre et les plans de parallaxe |
| Poids maximal d'un calque de personnage (WebP q90, rogné) | grand calque (corps, bas de robe, cape) **250 Ko** ; tête, haut de robe, cheveux arrière, crinière, queue, ailes, garniture du bas **120 Ko** ; bras, pieds, jambes, pattes, cheveux avant, corne, garniture du haut, accessoires **80 Ko** ; yeux, bouches, expressions, lunettes **50 Ko** (mesure : Kenza chibi entière à 1 080 px de haut = 179 Ko en q90) |
| Une seule résolution | Pas de @1x/@2x/@3x : Flutter met à l'échelle |
| Registre (calage) | Tous les calques d'une même pose sont livrés **sur la même toile, à la même position** que dans l'image de pose validée (voir § 1.4). Claude recadre et calcule les points d'ancrage ensuite. |
| Marge de sécurité | 64 px vides sur chaque bord de la toile ; rien ne touche le bord |
| Ligne de sol | Pour les personnages debout : pieds à 90 % de la hauteur de la toile, centrés horizontalement |
| Orientation 3/4 | Toujours dessinée **regard vers la droite de l'écran**. Flutter retourne l'image pour le côté gauche ; aucun élément ne doit donc être asymétrique de façon gênante (pas de texte ; le blason de Zakaria porte un motif symétrique, son retournement ne gêne pas) |
| Texte | **Aucun texte**, lettre, chiffre, prénom ou symbole écrit dans les images (même sur un livre, un panneau, une casquette, un cartouche). Flutter les ajoute |
| Ombre au sol | **Pas d'ombre portée au sol** dans les images de personnages (Flutter dessine une ellipse qui suit les sauts) |

Vérification du fond transparent (faite par Claude à la réception, chaque fichier) : le fichier doit être en mode RGBA et les quatre coins doivent avoir un alpha de 0. Un **damier gris et blanc dessiné** ou un **fond incrusté semi-transparent** (cas de `kenza_conte.png`) est refusé et redemandé. Pas de halo blanc ou coloré autour des contours (détouré propre, bord antialiasé).

### 1.2 Lumière, ombres, contour, cadrage

- **Lumière principale chaude en haut à gauche** (environ 45°), pour tous les personnages, objets et décors. Ombres propres sur le côté bas-droit des volumes. Jamais de contre-jour, jamais de lumière par le bas.
- Ombres **sur le personnage uniquement** (ombres propres et ombres de contact entre pièces, ex. bras sur la robe), teintées violet nuit `#39245D` à faible opacité, jamais du noir pur.
- Contour : pas de trait noir ; fin liseré un ton plus sombre que la zone, **identique pour tous les personnages**.
- Cadrage : personnage entier, rien de coupé, centré, marge de sécurité respectée ; vue à hauteur des yeux d'un enfant (pas de plongée ni de contre-plongée).
- Fond : transparent pour toute pièce de personnage ; aucun décor, aucun sol, aucune particule autour (les étincelles sont des particules Flutter).

### 1.3 Cohérence entre les images

ChatGPT n'expose pas de « graine » réutilisable : la cohérence s'obtient par la méthode suivante, à respecter strictement.

1. **Fiches de référence officielles d'abord** : pour Kenza, Zakaria et Luna, trois planches 1536×1024 (turnaround face / 3/4 / profil / dos, planche d'expressions, planche bouches + yeux : partie 2), précédées pour Kenza et Zakaria des **propositions de visage stylisé**. Marwen les valide avant toute autre image (lot 01). Elles sont rangées **hors dépôt** dans `/mnt/project-files/graphics-references/feuilles/` (§ 0.3) et **ne sont pas embarquées** dans l'application. Pour un gardien : une feuille de référence `<gardien>_reference.png` (face, 3/4, expressions).
2. **Description du personnage** : un paragraphe fixe (`[DESCRIPTION_KENZA]`, `[DESCRIPTION_ZAKARIA]`, `[DESCRIPTION_LUNA]`, `[DESCRIPTION_<GARDIEN>]`, § 1.8), recopié **mot pour mot** dans chaque prompt de ce personnage, avec le bloc [STYLE], sans jamais les reformuler.
3. Toutes les poses d'un personnage sont produites **dans la même conversation ChatGPT**, en joignant **à chaque demande** la feuille de référence validée (et l'image de pose validée pour les calques).
4. Une pose est d'abord produite **en entier** (image de pose), validée, puis découpée en calques (§ 1.4).
5. Les échelles internes sont fixes par personnage (même hauteur en pixels dans toutes ses poses : voir les fiches). Les tailles relatives entre personnages sont réglées dans Flutter (tableau § 1.7).
6. Contrôle par Claude à la réception : superposition à 50 % de chaque calque sur l'image de pose ; un décalage visible de plus de 4 px est refusé.

### 1.4 Découpe en calques : méthode « par soustraction »

Pour obtenir des pièces parfaitement calées, on part de l'image de pose validée et on demande à ChatGPT de **la modifier**, une pièce à la fois :

> « Reprends exactement cette image, même toile, même taille, même position. Garde uniquement [le bras droit, de l'épaule à la main]. Complète la partie cachée [le haut du bras sous la manche] sur environ 10 % de sa longueur pour qu'il puisse pivoter. Efface tout le reste. Fond transparent. Ne change ni le style, ni les couleurs, ni la lumière. »

Règles :
- Chaque pièce est **complète** : la partie normalement cachée par une autre pièce est dessinée (ex. haut du bras, cou sous la tête, base de la crinière) pour éviter un trou pendant l'animation.
- Les calques « corps » sont livrés **sans** les pièces mobiles (sans bras, sans tête…).
- Les **expressions** sont des combinaisons de deux calques posés sur une tête sans yeux ni bouche (nez et joues restent dans la tête) : **yeux** (avec sourcils, paupières et une pastille de peau fondue autour) et **bouche** (avec une pastille de peau fondue), sur la même toile (partie 2). En rendu 3D brillant, l'ombrage des joues doit se fondre dans la tête : les yeux et bouches sont donc demandés **par variante sur la tête validée** (méthode B des prompts) et Claude vérifie le raccord de teinte sur la découpe test du lot 01. Si le raccord n'est pas propre, on passe aux expressions en têtes entières (`GRAPHICS_INTEGRATION_PLAN.md` § 5.6), décidé au lot 01.
- Les parties **teintables** (robe et cheveux de Kenza ; crinière, queue et pelage de Luna) sont livrées **en couleur par défaut** ; Claude les convertit lui-même en niveaux de gris clairs pour la teinte dans Flutter. ChatGPT ne doit donc pas faire de version grise, mais doit dessiner ces parties **sans motif imprimé** (les paillettes fines sont acceptées car elles suivent la luminance ; les nœuds, broderies, volutes dorées et fleurs vont dans le calque « garniture »).

### 1.5 Utilisation des photos et des illustrations de référence

- Les **photos** de Kenza et Zakaria ont servi à Marwen à obtenir les illustrations du pack ; elles ne sont plus nécessaires. Si une ressemblance se perd, Marwen peut les rejoindre **directement dans ChatGPT**, uniquement comme référence de traits : couleur et texture des cheveux, coiffure, teint, forme du sourire, lunettes.
- Les **illustrations du pack** (§ 0.3) sont jointes aux propositions de visage et aux turnarounds du lot 01 pour fixer l'apparence ; ensuite, seules les **fiches de référence stylisées validées** sont jointes aux prompts suivants.
- Le personnage reste **stylisé, non photoréaliste** dans tous les sprites et calques. On doit reconnaître « l'air » de l'enfant (coiffure, cheveux, teint, sourire, lunettes, tenue), pas un portrait.
- Photos et illustrations de référence ne vont **jamais** dans le dépôt, ni dans `docs/`, ni dans un ticket, ni dans un prompt recopié dans le dépôt.
- Personnalisation : le look par défaut de Kenza reprend les préréglages les plus proches de la référence : peau `AvatarLook.skinPresets[2]` (`#EBB894`, teint de référence mesuré vers `#E8A98A`), cheveux `hairPresets[1]` (`#3B2620`, brun foncé ; référence vers `#2F1C14`). Garder ou retirer les onglets peau et cheveux pour une Kenza ressemblante est une **décision ouverte** (`README.md`).

### 1.6 Orientations réellement nécessaires (d'après les écrans des maquettes et le storyboard)

| Écran / scène | Kenza | Luna | Zakaria | Gardiens |
|---|---|---|---|---|
| Carte (accueil) | médaillon portrait (composé dans Flutter à partir de la tête 3/4) ; **se déplace** d'un lieu à l'autre en 3/4 (retourné selon le sens) | 3/4 debout + bulle de parole (texte Flutter), suit Kenza en trottinant ou en volant | tour de la carte (décor) ; après le final, suit Kenza en 3/4 | — |
| Consigne en haut des jeux | — | tête seule (composée à partir des calques 3/4) | — | — |
| Jeux (pêche, train, panier…) | 3/4 (pêche : bras qui tient la canne) | 3/4 petite, dans un coin | — | 3/4 (marchand, dragon des sons) |
| Bravo | 3/4 joie (petite) | 3/4 célébration (grande) | — | — |
| Garde-robe | **face** (grande, essayage) | 3/4 petite | — | — |
| Château | 3/4 | 3/4 | — | — |
| Bibliothèque | — | 3/4 | — | Plume 3/4 |
| Scènes narratives | 3/4 | 3/4, vol, couchée | endormi (couché, 3/4), debout 3/4 | 3/4 |

Conclusion : **pas de sprite de profil ni de dos dans le jeu** pour aucun personnage. Face uniquement pour Kenza (garde-robe). Tout le reste en 3/4 vers la droite, retourné par Flutter (`scaleX = −1`) pour aller vers la gauche.

**Décision sur les déplacements (carte et scènes)** : les vues de profil et de dos de la fiche turnaround (partie 2) servent **de référence de volume** (arrière de la coiffure, nœud du dos de la robe, cape, queue de Luna), pas de sprites. Raisons : (1) la carte défile horizontalement (3 tuiles, plan § 3.4) et les trajets d'un lieu à l'autre durent 0,8 à 1,5 s : le personnage se déplace surtout de gauche à droite, ce que le 3/4 retourné couvre ; un trajet « vers le fond » (la tour, en haut de la carte) se fait en 3/4 avec une légère réduction d'échelle (0,9) et un fondu, convention habituelle des jeux chibi ; (2) un sprite de dos ou de profil exigerait un rig complet de plus par personnage (≈ 25 à 40 calques chacun, ×3 personnages, avec ses propres coiffures et robes pour la garde-robe), pour quelques secondes à l'écran ; (3) la marche chibi en 3/4 (rebond du corps, pas alternés des pieds ou des pattes, balancement de jupe) est lisible à la taille d'affichage de la carte (60 à 120 pt). **Réouverture** : si un écran futur montre un personnage qui s'éloigne longtemps (par exemple une scène où Kenza entre dans la tour), une seule image fixe de dos sera demandée (illustration de scène, pas de rig).

### 1.7 Tailles relatives (réglées dans Flutter)

Hauteur de référence : Kenza debout = 1,00 (pieds au sommet de la tête, sans diadème).

| Personnage | Hauteur relative |
|---|---|
| Kenza | 1,00 |
| Zakaria debout | **1,30** (Zakaria a 11 ans, Kenza 5 ans : décision de Marwen du 17/12) |
| Luna (sabots → pointe de la corne) | 0,85 |
| Fée Virgule, Chef Tchou-Tchou, Madame Pomme | 0,85 à 0,95 |
| Plume (chouette), Pistache (dragon) | 0,60 à 0,70 |
| Monsieur Radis, Étincelle, Pompon | 0,50 à 0,60 |
| Pinçon, Lumi | 0,35 à 0,45 |

### 1.8 Fiches personnages

Convention de nom : `<perso>_<orientation>_<pièce>[_<variante>].png` (livré) → `.webp` (intégré). Minuscules, sans accent, tirets bas. Orientations : `f` (face), `tq` (3/4 vers la droite). Chemin dans le projet : **`assets/graphics/characters/<perso>/`** (gardiens : `assets/graphics/characters/pnj/<nom>/`).

Points d'ancrage (pivots) : mesurés par Claude sur les calques reçus et stockés dans `assets/graphics/characters/<perso>/<perso>_<orientation>.rig.json` (format : `GRAPHICS_INTEGRATION_PLAN.md` § 5.2). Le tableau de chaque fiche dit seulement où chaque pièce doit pivoter, pour que la partie cachée soit bien dessinée.

---

#### A. Princesse Kenza (personnage principal) — 83 fichiers

**Rôle** : héroïne, l'enfant joue Kenza. Elle ne parle pas pendant les exercices ; dans les scènes narratives, elle dit de courtes répliques (voix de l'application). Personnalisable (robe 8 couleurs, couronne 4 styles, baguette 4 styles, coiffure 5 styles, peau 7 teintes, cheveux 4+ couleurs : `rewards.dart`, `princess.dart`).

**Référence** : `kenza_chibi.png` du pack (Kenza de face, légèrement de 3/4, tenant sa jupe des deux mains, grand sourire), stylisée au lot 01 ; fiche officielle : partie 2, § 2.2.

**[DESCRIPTION_KENZA]** (à recopier mot pour mot) :

<!-- bloc:DESCRIPTION_KENZA -->
```text
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
```

**Proportions** : 3,5 têtes (chibi), détail chiffré au § 2.2. Hauteur fixe dans toutes les poses : **1 080 px** (pieds → sommet du crâne) sur toile **1024×1536**, pieds à y = 1 380 ; la jupe (environ 600 px de large bras le long du corps, 720 px tenue écartée) tient dans la toile avec la marge.

**Palette par défaut** : robe Rose royal `#F49AC2`, garnitures Or magique `#FFC94A`, nœuds rose plus soutenu, pierres roses ; peau et cheveux d'après la référence (§ 1.5).

**Ce qui fait partie du look fixe** (non personnalisable, dessiné dans les calques de base) : boucles d'oreilles (calque tête), collier (calque corps), bracelets (calques bras), ballerines (calque corps). Le diadème à cœur est la couronne par défaut (`kenza_couronne_diademe`).

**Expressions** : combinaisons d'un calque d'**yeux** (avec sourcils) et d'un calque de **bouche**, posés sur la tête sans traits (planche officielle : § 2.2). En 3/4 : yeux `ouverts`, `mi_clos`, `fermes`, `joie` (arcs), `surpris`, `haut` (réflexion, regarder la tour), `bas` (concentration) ; bouches `fermee` (sourire de repos), `a`, `o`, `e`, `m` (parole), `rire`, `moue` (réflexion), `baille` (fatigue). De face (garde-robe) : yeux `ouverts`, `mi_clos`, `fermes`, `joie`, `surpris` ; bouches `fermee`, `rire`, `o`. Kenza **parle** dans les scènes narratives (courtes répliques dites par l'application, `STORYBOARD.md` § 4) : sa bouche suit l'amplitude de la voix comme celle de Luna.

**Poses** : une pose de base par orientation, rendue vivante par les bras interchangeables : bras le long du corps, bras levé (salut, victoire, saut), main qui tient (baguette, canne à pêche, objet), main sur le cœur ; en 3/4 seulement : main tendue (donner la main à Zakaria), avant-bras devant la poitrine (applaudir, des deux côtés), main sous le menton (réflexion). La canne à pêche et les objets tenus sont des accessoires séparés (inventaire des objets).

**Pièces à séparer** (pivots et coordonnées : § 2.2) : tête (base du cou), corps (cou, torse et jambes jusqu'aux chevilles, sans bras, tête ni pieds), haut de robe et sa garniture (corsage, manches ballon, ceinture, nœud de taille), bas de robe et sa garniture (jupe et jupon, pivot à la taille : balancement), pieds gauche et droit (ballerines, pivot à la cheville : pas de marche), bras gauche et droit (pivot à l'épaule, haut du bras complété sous la manche), cheveux arrière (derrière le corps, balancement) et cheveux avant (mèches et frange), yeux, bouche, couronne (ancre au sommet du crâne), baguette (ancre dans la main).

| Fichiers (toile 1024×1536) | `f` | `tq` |
|---|---|---|
| `kenza_<o>_corps` | 1 | 1 |
| `kenza_<o>_tete` (sans yeux, sans bouche, sans cheveux ; nez et joues compris) | 1 | 1 |
| `kenza_<o>_robe_haut`, `_robe_bas` (couleur unie par défaut, teintables) | 2 | 2 |
| `kenza_<o>_robe_haut_garniture`, `_robe_bas_garniture` | 2 | 2 |
| `kenza_<o>_pied_g`, `_pied_d` (emplacement « chaussures » : ballerines) | 2 | 2 |
| `kenza_<o>_bras_d_bas`, `_bras_d_haut`, `_bras_d_tenir` | 3 | 3 |
| `kenza_<o>_bras_g_bas`, `_bras_g_haut`, `_bras_g_coeur` | 3 | 3 |
| `kenza_tq_bras_g_tendu`, `_bras_d_avant`, `_bras_g_avant`, `_bras_d_menton` | — | 4 |
| `kenza_<o>_cheveux_<style>_arriere` et `_avant`, styles `long` (coiffure de référence : mi-longs ondulés demi-attachés), `chignon`, `tresses`, `boucles`, `courts` | 10 | 10 |
| `kenza_<o>_yeux_<état>` (`f` : 5 états ; `tq` : 7) | 5 | 7 |
| `kenza_<o>_bouche_<forme>` (`f` : 3 formes ; `tq` : 8) | 3 | 8 |
| **Sous-total** | **32** | **43** |

Communs aux deux orientations (toile 1024×1024, objet seul, vue de face légèrement en 3/4) : `kenza_couronne_diademe` (diadème doré à cœur rose de la référence), `_royale`, `_fleurs`, `_etoile` (4) ; `kenza_baguette_etoile` (étoile dorée à nœud lavande, vue dans `kenza_conte.png`), `_coeur`, `_lune`, `_fleur` (4). **Total Kenza : 32 + 43 + 8 = 83 fichiers**, plus 6 fiches de référence (non embarquées : propositions de visage, turnaround, expressions, bouches + yeux, et les poses maîtresses).

Priorités : `tq` P0 (jeux, scènes ; 20 calques découpés dès le lot 01 comme test de méthode, le reste au lot 02) ; `f` P1 (garde-robe, lot 04) ; couronnes et baguettes P1.
Hors périmètre volontaire : chaussures, ailes et bijoux **à choisir** n'existent pas dans le catalogue du code (`shopItems`) ; ne pas les produire comme objets séparés tant qu'ils ne sont pas ajoutés.

---

#### B. Prince Zakaria (grand frère) — 33 fichiers

**Rôle** : endormi dans la bulle de cristal pendant l'aventure, réveillé au final, second compagnon ensuite (`STORYBOARD.md`). Non personnalisable.

**Référence** : Zakaria dans la scène de groupe `kenza_zakaria_luna.png` (debout, bras croisés, sourire calme), seule image disponible ; aucun sprite individuel fourni. Ses fiches de référence stylisées sont produites au lot 01, après celles de Kenza (même famille de visage, exactement le même style) ; fiche officielle : partie 2, § 2.3.

**[DESCRIPTION_ZAKARIA]** (à recopier mot pour mot) :

<!-- bloc:DESCRIPTION_ZAKARIA -->
```text
Zakaria, grand frère de Kenza, garçon de 11 ans nettement plus grand que sa sœur de 5 ans (environ 4 têtes de haut, silhouette plus élancée), en 3D stylisée, même famille de visage stylisé que Kenza : grands yeux brun foncé à deux reflets, sourcils bruns droits, petit nez, sourire calme et bienveillant bouche fermée, joues légèrement rosées ; teint doré clair comme sa sœur ; cheveux brun foncé courts et épais, un peu en bataille sur le dessus, petite mèche sur le front, côtés courts ; lunettes à fine monture transparente gris clair, verres sans reflet qui laissent bien voir les yeux ; tenue de prince : tunique bleu roi satinée à col montant crème, passepoils et broderies de feuillages dorés sur la poitrine, fermoir doré à pierre bleue au col, manches crème à brassards bleu roi bordés d'or, ceinture de cuir brun à grande boucle dorée carrée, pantalon bleu roi à bandes dorées, bottines brunes ; cape bleu roi doublée de violet prune, bordée d'un galon doré, attachée aux deux épaules ; blason en écu bleu bordé d'or orné d'une petite couronne dorée sur l'épaule ; pas de couronne sur la tête.
```

**Proportions** : 4 têtes, détail chiffré au § 2.3. Debout : **1 300 px** sur toile 1024×1536, pieds à y = 1 400 Il est dessiné à 1 300 px pour tenir dans la toile avec la marge ; Flutter l'agrandit de 1,08 pour obtenir 1,30 × la hauteur de Kenza (1 300 × 1,08 = 1 404 ≈ 1,30 × 1 080).

**Palette** : tunique et cape bleu roi (proche `#2E4AA8`, hors palette officielle : couleur propre du personnage), doublure violet prune (proche `#5A2A6E`), or `#FFC94A`, col et manches crème `#FFF5E3`, cuir brun.

**Lunettes** : calque séparé (`zakaria_dort_lunettes`, `zakaria_tq_lunettes`) posé **au-dessus** des expressions, pour que la monture reste identique quelle que soit l'expression.

**Pose endormie** (toile 1536×1024, couché sur le côté, recroquevillé, flottant, la cape comme couverture, un petit coussin serré dans les bras, lunettes un peu de travers) : `zakaria_dort_corps`, `zakaria_dort_tete` (sans traits ni lunettes, pivot au cou pour la respiration), expressions `zakaria_dort_expr_sourire`, `_murmure` (bouche qui parle en rêvant), `_baille`, `_oeil_ouvert`, `zakaria_dort_lunettes` → **7 fichiers**.

**Pose debout 3/4** (toile 1024×1536 ; pivots : § 2.3) : `zakaria_tq_corps` (sans tête, bras ni jambes), `zakaria_tq_jambe_g`, `_jambe_d` (pivot à la hanche : marche), `zakaria_tq_cape` (pivot aux épaules, flotte ; porte le blason), `zakaria_tq_tete`, `zakaria_tq_cheveux_avant`, `zakaria_tq_bras_g_bas`, `_bras_g_tendu` (donne la main), `_bras_g_avant`, `zakaria_tq_bras_d_bas`, `_bras_d_salut`, `_bras_d_avant` (applaudir), yeux `zakaria_tq_yeux_ouverts`, `_mi_clos`, `_fermes`, `_joie`, `_surpris`, `_clin`, bouches `zakaria_tq_bouche_fermee`, `_a`, `_o`, `_e`, `_m`, `_rire`, `zakaria_tq_lunettes` (au-dessus des yeux) → **25 fichiers**.

Commun : `zakaria_couronne` (toile 1024×1024 ; absente de la référence, posée seulement au final : décision ouverte) → **1 fichier**.

**Total Zakaria : 33 fichiers** + 4 fiches de référence (propositions de visage, turnaround, expressions, bouches + yeux) et 2 poses maîtresses, non embarquées. Priorités : pose endormie P0 (introduction), debout P1 (final).

**Bulle de cristal** (objet lié, toile 1024×1024, comptée à part : 4 fichiers, P0) : `bulle_arriere` (paroi du fond, très transparente), `bulle_avant` (reflets et irisations bleu ciel et lavande, alpha partiel), `bulle_voile` (brume laiteuse intérieure, que Flutter fait disparaître de T0 à T3), `bulle_coussin_nuage` (nuage-socle sous la bulle). Alpha partiel autorisé et nécessaire ici ; pas de fond.

---

#### C. Luna, la licorne magique — 41 fichiers

**Rôle** : compagne qui parle, explique, encourage, raconte. Bouche synchronisée sur la voix (existant). 8 humeurs dans le code : `idle`, `talking`, `listening`, `thinking`, `happy`, `celebrating`, `encouraging`, `sleeping`. Personnalisable : 5 couleurs (nacrée, rose, lavande, océan, arc-en-ciel), 6 accessoires (nœud, petite couronne, couronne de fleurs, écharpe, lunettes, étoile).

**Référence** : Luna dans la scène de groupe `kenza_zakaria_luna.png` (licorne « peluche » 3D, de 3/4, bouche ouverte joyeuse). Très adaptée à l'animation par calques : formes rondes, yeux et bouche bien séparés du reste du visage.

**[DESCRIPTION_LUNA]** (à recopier mot pour mot) :

<!-- bloc:DESCRIPTION_LUNA -->
```text
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
```

**Proportions** : tête ≈ 45 % de la hauteur ; vue 3/4 vers la droite ; hauteur sabots → pointe de la corne **800 px** sur toile **1536×1024**, sabots à y = 920 (90 %).

**Palette par défaut** : pelage `#FFF7FC`, crinière Rose royal `#F49AC2` et Lavande `#B49AEB`, corne et sabots Or magique `#FFC94A`, yeux `#4A2A6E`, accent `#FF6FAE`. Les valeurs actuelles de `LunaLook` (crinière `#C6A4FF` et `#FF9FD2`, corne `#FFD36B`) sont à aligner sur la palette officielle lors de l'intégration.

**Ce qui fait partie du look fixe** : fleur à l'oreille (calque tête), collier à cœur (calque corps). Les 6 accessoires personnalisables s'ajoutent par-dessus.

**Expressions** (planche officielle : § 2.4) : yeux (8) `ouverts`, `mi_clos` (clignement, fatigue, fierté), `fermes` (clignement, sommeil), `joie` (arcs), `reflexion` (regard en haut, sourcil levé), `ecoute` (grands yeux ronds, surprise), `clin` (clin d'œil, encouragement), `brillants` (reflets en étoile, émerveillement) ; bouches (6) `fermee_sourire` (fermée), `ouverte` (A), `o` (O/U), `mi_ouverte` (E/I), `m` (M/B/P), `rire`. Les humeurs du code sont des combinaisons yeux + bouche + mouvement (ex. `celebrating` = yeux `joie` + bouche `rire` + saut ; fierté = yeux `mi_clos` + `fermee_sourire` + tête levée de 6°).

**Pièces à séparer** (pivots, coordonnées : § 2.4) : tête (pivot à la base du cou : hochements), corne (base de la corne : brillance), crinière arrière et avant (base sur la nuque : ondulation), queue (base : balancement), 4 pattes (hanche/épaule : marche, sautillement), corps.

| Fichiers | Nombre |
|---|---|
| `luna_tq_corps` (sans tête, pattes, crinière, queue ; avec le collier) | 1 |
| `luna_tq_patte_avant_g`, `_avant_d`, `_arriere_g`, `_arriere_d` | 4 |
| `luna_tq_tete` (sans yeux ni bouche ; avec la fleur) | 1 |
| `luna_tq_corne` | 1 |
| `luna_tq_criniere_arriere_t1`, `_t2`, `luna_tq_criniere_avant_t1`, `_t2`, `luna_tq_queue_t1`, `_t2` (t1 rose / t2 lavande, teintables séparément) | 6 |
| Jeu arc-en-ciel non teinté : `luna_tq_criniere_arriere_aec`, `_avant_aec`, `luna_tq_queue_aec`, `luna_vol_queue_aec` | 4 |
| `luna_tq_yeux_<8 variantes>` | 8 |
| `luna_tq_bouche_<6 variantes>` | 6 |
| `luna_acc_noeud`, `_couronne`, `_fleurs`, `_echarpe`, `_lunettes`, `_etoile` (sur la toile de Luna, à leur place) | 6 |
| Pose vol (galop en l'air, pattes repliées, réutilise tête, yeux, bouche, crinière) : `luna_vol_corps`, `luna_vol_queue_t1`, `_t2` | 3 |
| Pose couchée (pattes repliées sous elle, pour pause et sommeil) : `luna_couchee_corps` | 1 |
| **Total Luna** | **41** |

Priorité : tout P0 sauf accessoires et jeu arc-en-ciel (P1) ; 21 calques de la pose debout découpés dès le lot 01 (test de méthode). + 3 fiches de référence (turnaround, expressions, bouches + yeux) et 3 poses maîtresses, non embarquées.

---

#### D. Gardiens et personnages secondaires — 69 fichiers (P1), + 14 (P2)

Kit standard d'un gardien (3/4 vers la droite) : `corps` (sans tête ni bras/ailes mobiles), `tete` (sans traits), 3 expressions `expr_sourire`, `expr_parle` (bouche ouverte), `expr_joie`, 2 bras ou ailes `bras_repos` et `bras_salut` (pivot à l'épaule) → **7 fichiers**. Toile 1024×1536 pour les personnages debout, 1024×1024 pour les petits. Hauteur interne : la créature remplit la toile en respectant la marge de 64 px. Même rendu que Luna : 3D stylisée, matières douces, visages à grands yeux.

| Gardien | Lieu | Apparence (ADN court) | Toile | Pièces | Fichiers |
|---|---|---|---|---|---|
| Monsieur Radis | Jardin des lettres | Radis rose rond avec fanes vertes en « cheveux », petits bras et pieds, tablier de jardinier, chapeau de paille ; arrosoir tenu dans `bras_repos` | 1024×1024 | kit standard | 7 |
| Pistache | Forêt des sons | Bébé dragon vert pistache, ventre crème, petites ailes, crête ronde, très gentil, joues roses | 1024×1024 | corps, tête, 4 expressions (`sourire`, `parle`, `miam` gueule grande ouverte pour `dragon_sons`, `hoquet`), 2 bras, `queue` (pivot base), `ailes` (battement) | 10 |
| Chef Tchou-Tchou | Gare des syllabes | Blaireau rond, casquette de chef de gare **sans inscription**, veste bleue à boutons dorés, sifflet doré tenu dans `bras_salut` | 1024×1536 | kit standard | 7 |
| Fée Virgule | Académie de l'écriture | Petite fée souriante, robe lilas, cheveux en chignon tenu par une plume, longue plume-baguette à pointe étoilée, ailes transparentes | 1024×1536 | kit standard + `ailes` (battement) | 8 |
| Plume | Bibliothèque | Chouette ronde couleur caramel, petites lunettes rondes, écharpe, air savant et doux ; ailes servent de bras | 1024×1024 | kit standard (ailes = bras) | 7 |
| Madame Pomme | Village des maths | Hérissonne ronde, piquants doux et arrondis, tablier rouge à poche, foulard ; pomme tenue dans `bras_salut` | 1024×1536 | kit standard | 7 |
| Lumi | Grotte des énigmes | Luciole ronde et mignonne, grosse tête, loupe tenue devant elle (dans le corps), abdomen lumineux jaune | 1024×1024 | corps, tête, 3 expressions, `ailes`, `lumiere` (halo de l'abdomen, alpha partiel, pulsé par Flutter) | 7 |
| Pinçon | Île aux trésors | Petit crabe orange, yeux sur pédoncules, très expressif | 1024×1024 | corps (yeux inclus dans les expressions), 3 expressions, `pince_repos`, `pince_clac` | 6 |
| Étincelle | Palais des récompenses | Petite étoile jaune dorée à cinq branches arrondies, visage au centre, deux bras-branches mobiles | 1024×1024 | corps, 3 expressions, 2 bras | 6 |
| Pompon | Tour de Zakaria | Petit nuage blanc tout rond et moelleux, joues roses, petits bras flous intégrés | 1024×1024 | corps, 3 expressions (`sourire`, `chante` bouche en o, `rire`) | 4 |
| **Sous-total P1** | | | | | **69** |
| La Reine (P2) | Château | À valider par Marwen (maman-reine ou reine des fées) | 1024×1536 | kit standard | 7 |
| Marina (P2) | Île aux trésors | Petite sirène, queue turquoise, cheveux roux, coquillages | 1024×1536 | kit standard (bras), queue dans le corps | 7 |

**Descriptions à recopier mot pour mot** (une ligne par gardien ; le générateur des prompts lit ce bloc) :

<!-- bloc:DESCRIPTIONS_GARDIENS -->
```text
DESCRIPTION_RADIS : Monsieur Radis, gardien du jardin des lettres, en 3D stylisée douce : radis rose rond et brillant avec des fanes vertes en guise de cheveux, grands yeux expressifs, joues roses, petits bras et petits pieds, tablier de jardinier vert féerique, chapeau de paille ; air accueillant.
DESCRIPTION_PISTACHE : Pistache, bébé dragon de la forêt des sons, en 3D stylisée douce : petit dragon rond vert pistache, ventre crème, petites ailes arrondies, crête ronde et souple, très grands yeux gentils, joues roses, dents rondes ou absentes, aucune griffe ; air très gentil et un peu maladroit.
DESCRIPTION_TCHOUTCHOU : Chef Tchou-Tchou, chef de gare des syllabes, en 3D stylisée douce : blaireau rond et jovial au pelage gris et blanc, grands yeux expressifs, casquette de chef de gare bleue sans aucune inscription, veste bleue à boutons dorés, sifflet doré.
DESCRIPTION_VIRGULE : Fée Virgule, fée de l'académie de l'écriture, en 3D stylisée douce : petite fée souriante au visage stylisé à grands yeux, robe lilas satinée, cheveux en chignon tenu par une plume, longue plume-baguette à pointe étoilée dorée, ailes transparentes irisées.
DESCRIPTION_PLUME : Plume, chouette bibliothécaire, en 3D stylisée douce : chouette ronde au plumage caramel très doux, grands yeux ronds, petites lunettes rondes dorées, écharpe lavande, air savant et doux ; ses ailes servent de bras.
DESCRIPTION_MADAME_POMME : Madame Pomme, marchande du village des mathématiques, en 3D stylisée douce : hérissonne ronde aux piquants doux et arrondis, grands yeux gentils, tablier rouge à poche, foulard rose royal noué sur la tête.
DESCRIPTION_LUMI : Lumi, luciole détective de la grotte des énigmes, en 3D stylisée douce : luciole ronde et mignonne à grosse tête et grands yeux, petites ailes transparentes, loupe dorée tenue devant elle, abdomen lumineux jaune doré.
DESCRIPTION_PINCON : Pinçon, petit crabe de l'île aux trésors, en 3D stylisée douce : petit crabe orange brillant tout rond, grands yeux sur pédoncules, deux pinces arrondies, très expressif, aucune pointe agressive.
DESCRIPTION_ETINCELLE : Étincelle, gardienne du palais des récompenses, en 3D stylisée douce : petite étoile or magique à cinq branches arrondies et brillantes, visage stylisé au centre à grands yeux, deux branches qui servent de bras.
DESCRIPTION_POMPON : Pompon, petit nuage de la tour de Zakaria, en 3D stylisée douce : petit nuage blanc tout rond et moelleux comme une peluche, grands yeux doux, joues roses, petits bras flous intégrés au nuage.
DESCRIPTION_MARINA : Marina, petite sirène de l'île aux trésors, en 3D stylisée douce : petite sirène au visage stylisé à grands yeux, queue turquoise brillante à écailles douces, longs cheveux roux ondulés, bijoux de coquillages nacrés.
```

`[DESCRIPTION_REINE]` n'est pas figée : le rôle de la Reine (maman-reine ou reine des fées) est une décision ouverte (`README.md`).

Personnages des histoires seulement (Noisette, fée Flocon, Mila, Lou, Lina, Toto, la Tortue, les lutins) : pas de calques ; ils apparaissent dans les couvertures et pages d'histoires (inventaire des décors et illustrations, P2).
Créatures d'ambiance (poissons de la pêche, papillons, lucioles, oiseaux) : objets simples sans expressions, traités dans l'inventaire des objets ; les lettres et syllabes portées par les poissons sont dessinées par Flutter.

Feuilles de référence : 1 par gardien (10 en P1, 2 en P2), non embarquées, rangées hors dépôt (§ 0.3).

### 1.9 Récapitulatif des fichiers

| Personnage | Fichiers app | Priorité |
|---|---|---|
| Kenza | 83 | P0 (3/4), P1 (face, couronnes, baguettes) |
| Luna | 41 | P0 (accessoires et arc-en-ciel : P1) |
| Zakaria | 33 | P0 (endormi, lunettes comprises), P1 (debout, couronne) |
| Bulle de cristal | 4 | P0 |
| Gardiens | 69 | P1 |
| Reine, Marina | 14 | P2 |
| **Total** | **244** | |
| Fiches et feuilles de référence (non embarquées, hors dépôt) : 11 pour Kenza, Zakaria et Luna (lot 01) + 12 gardiens | 23 | avant toute pose |

Ordre de production : (1) **lot 01 « Validation des personnages »** : propositions de visage, fiches officielles des trois personnages (partie 2), poses 3/4 de Luna et de Kenza et leur première découpe test, montée par Claude sur appareil → validation Marwen ; (2) lot 02 : planches de style, Luna et Kenza 3/4 complètes ; (3) Kenza de face (lot 04) ; (4) Zakaria endormi + bulle, Zakaria debout (lot 06) ; (5) gardiens, un par un, feuille de référence d'abord.

### 1.10 Accessibilité (enfant de 5 ans)

- **Silhouette lisible** : chaque personnage doit être reconnaissable en silhouette noire unie à 64 px de haut (test fait par Claude). Pas de détails fins indispensables ; aucun trait plus fin que 4 px sur la toile maîtresse. La version chibi de Kenza est retenue notamment pour cette lisibilité en petit.
- **Contraste** : bord du personnage contrasté avec le fond (rapport ≥ 3:1 avec les couleurs dominantes de fond, critère WCAG pour éléments non textuels). Les fonds étant clairs et lumineux (lavande, bleu ciel, crème), le fin liseré sombre et l'ombre violet nuit des volumes assurent ce contraste ; Luna (blanche) sur fond crème est le cas à tester en priorité.
- **Expressions franches** : grands yeux, bouches simples, émotions lisibles d'un coup d'œil. Pas d'expression ambiguë ou triste ; « encouragement » = sourire + clin d'œil, jamais une moue.
- **Rien d'effrayant** : pas de dents pointues (Pistache a des dents rondes ou aucune), pas d'yeux rouges, pas d'ombre menaçante, pas de griffes, pas de visage « presque humain » figé (raison de la stylisation).
- **Couleur jamais seule porteuse de sens** : un personnage ne se distingue pas d'un autre seulement par la couleur (forme et silhouette différentes).
- **Éléments tactiles** : quand un personnage est touchable (Luna qui répète la consigne, gardien qui parle), la zone tactile Flutter fait au moins 64×64 dp ; les images ne contiennent pas de bouton dessiné (les boutons sont dans l'interface Flutter).
- **Animations réduites** : chaque pose doit être lisible immobile (le réglage existant coupe les mouvements).

### 1.11 Structure d'un prompt

```
[STYLE — bloc définitif du § 0.2, recopié tel quel]
[DESCRIPTION du personnage — recopiée telle quelle]
Demande : [feuille de référence | pose entière | pièce à isoler].
Pose / pièce : [description précise, d'après la fiche].
Contraintes : image [1024×1536 | 1536×1024 | 1024×1024], fond transparent réel (pas de damier),
personnage seul, sans décor, sans ombre au sol, sans texte ni lettre ni chiffre ni prénom,
lumière en haut à gauche, 3/4 tourné vers la droite, marge vide de 64 px sur chaque bord,
pieds à 90 % de la hauteur.
Joindre : la feuille de référence validée du personnage (et l'image de pose validée pour un calque).
```

Les prompts de `IMAGE_GENERATION_PROMPTS.md` ont déjà ces textes insérés.

---

## Partie 2 — Fiches de référence officielles (Kenza, Zakaria, Luna)

À produire et faire valider par Marwen **avant toute pose** : c'est tout le lot 01 « Validation des personnages » (`IMAGE_GENERATION_PROMPTS.md`, lot 01, avec ses critères d'acceptation). Une fois validées, ces fiches font foi : chaque prompt de personnage les joint, et Claude contrôle chaque calque livré par rapport à elles.

### 2.1 Règles communes aux fiches

**Contenu de la fiche officielle d'un personnage** (trois planches, plus les propositions de visage pour Kenza et Zakaria) :

| Planche | Identifiant (inventaire) | Toile | Contenu |
|---|---|---|---|
| Propositions de visage (Kenza, Zakaria) | `references/<p>_visage_propositions` | 1536×1024 | 3 têtes et épaules de 3/4, de la plus proche de l'illustration du parent (1) à la plus stylisée (3) ; Marwen en choisit une |
| Turnaround | `references/<p>_turnaround` | 1536×1024 | 4 vues en pied dans cet ordre : **face, 3/4 vers la droite, profil vers la droite, dos**, même hauteur, même ligne de sol |
| Planche d'expressions | `references/<p>_expressions` | 1536×1024 | têtes de 3/4 sur une grille régulière (§ 2.2 à 2.4) |
| Planche bouches + yeux | `references/<p>_bouches_yeux` | 1536×1024 | la même tête de 3/4 répétée, seule la bouche ou les yeux changent ; grille de 5 colonnes × 3 rangées |

**Emplacement de travail** : `/mnt/project-files/graphics-references/feuilles/<identifiant sans references/>.png`, **hors dépôt** (jamais dans git, jamais dans `assets/`, jamais embarqué : les personnages ressemblent à de vrais enfants, § 0.3). Les études refusées restent à côté, suffixées `_refus_NN`.

**Grilles des planches** (toile 1536×1024, marge 64 px) :
- Turnaround : ligne de sol commune à **y = 960** ; personnage centré dans sa colonne ; colonnes indiquées par personnage ; aucun trait de repère, aucune ombre au sol, aucun texte.
- Expressions : 2 rangées, centres des têtes à **y = 288** et **y = 736** ; 5 colonnes (Kenza, Zakaria : centres x = 205, 486, 768, 1050, 1331) ou 6 colonnes (Luna : x = 181, 416, 650, 885, 1120, 1354) ; toutes les têtes à la même taille et au même angle de 3/4.
- Bouches + yeux : 5 colonnes (x = 205, 486, 768, 1050, 1331) × 3 rangées (y = 213, 512, 811), dans l'ordre de lecture de la liste du personnage, cases restantes vides. La tête est **identique au pixel près** d'une case à l'autre (même dessin copié), seules la zone de la bouche ou celle des yeux changent.

**Vues de profil et de dos** : références de volume seulement (arrière de la coiffure, nœud du dos de la robe, cape, queue). **Aucun sprite de profil ni de dos n'est produit pour le jeu** (décision et justification : § 1.6).

**Conventions de nommage des calques** : `<perso>_<orientation>_<pièce>[_<côté>][_<variante>].png`, minuscules sans accent, tirets bas. Orientations : `tq` (3/4 vers la droite), `f` (face, Kenza seulement), `dort` (Zakaria endormi), `vol` et `couchee` (Luna). Côtés : `d` / `g` = droite / gauche **du personnage** ; en 3/4 vers la droite, le côté droit du personnage est le plus proche (premier plan), le côté gauche est au fond. Yeux : `<perso>_<o>_yeux_<état>` ; bouches : `<perso>_<o>_bouche_<forme>`. Accessoires communs : `<perso>_<accessoire>_<variante>` (`kenza_couronne_diademe`, `luna_acc_noeud`).

**Formes de bouche pour la parole** (les mêmes pour les trois personnages) :

| Forme | Kenza, Zakaria | Luna (noms existants) | Quand (amplitude de la voix, enveloppe RMS par tranche de 40 ms) |
|---|---|---|---|
| Fermée | `bouche_fermee` | `bouche_fermee_sourire` | silence, fin de réplique, repos |
| M/B/P | `bouche_m` | `bouche_m` | creux bref entre deux syllabes (amplitude qui retombe sous 15 % pendant 40 à 120 ms) |
| E/I | `bouche_e` | `bouche_mi_ouverte` | amplitude faible à moyenne (15 à 45 %) |
| A | `bouche_a` | `bouche_ouverte` | amplitude forte (plus de 45 %) |
| O/U | `bouche_o` | `bouche_o` | remplace A ou E/I sur environ une syllabe sur quatre (choix pseudo-aléatoire stable par réplique), pour varier |

**Pourquoi l'amplitude et pas la phonétique** : la bouche d'un chibi affiché à 60–180 pt mesure 6 à 20 pt de large ; à cette taille, la différence entre un « o » phonétiquement juste et un « o » placé au rythme des syllabes ne se voit pas, alors que le **rythme** (ouverture sur les syllabes, fermeture dans les silences) se voit très bien. L'amplitude se calcule hors ligne sur les voix pré-générées (`tools/audio/`, une enveloppe JSON de quelques centaines d'octets par fichier) et fonctionne aussi en direct sur la voix de secours (`flutter_tts` : pas d'enveloppe, donc cycle pseudo-aléatoire actuel). Une synchronisation phonétique hors ligne (par exemple l'outil libre Rhubarb Lip Sync, avec son reconnaisseur « phonétique » indépendant de la langue) produirait les **mêmes cinq formes** : on pourra l'essayer plus tard sans rien redessiner. Elle n'est pas retenue en V1.1 (outil de plus dans la chaîne, qualité non vérifiée sur la voix française, gain invisible à la taille d'affichage).

**États des yeux pour le clignement** : `ouverts` → `mi_clos` (40 ms) → `fermes` (60 ms) → `mi_clos` (40 ms) → `ouverts`, toutes les 2,5 à 5,5 s, double clignement 15 % du temps. Le regard gauche/droite n'est **pas** dessiné : en 3/4, regarder vers l'autre côté de l'écran = retourner le personnage ; regarder l'enfant = `ouverts` ; regarder la tour ou l'exercice = `haut` / `bas` (Kenza) ou `reflexion` (Luna). Les calques d'yeux comprennent les sourcils, les paupières et une **pastille de peau fondue** autour (bord progressif sur 12 px) pour que le raccord avec la tête sans traits soit invisible ; idem pour les bouches.

**Contraintes d'alignement des calques** (vérifiées par le script de lot, plan § 10) :
1. **Même toile** que la pose maîtresse (1024×1536 pour Kenza et Zakaria debout, 1536×1024 pour Luna et Zakaria endormi), **même origine** (coin haut gauche), **aucun recadrage** par ChatGPT ni par Marwen : Claude rogne lui-même et enregistre `canvasPos`.
2. Chaque calque superposé à la pose à 50 % tombe à sa place à **4 px près**.
3. **Pivot noté** : chaque pièce mobile a son pivot dans les tableaux ci-dessous (coordonnées normalisées x/y de 0 à 1 sur la toile de la pose 3/4) ; Claude l'ajuste au pixel près dans le fichier de rig sur l'écran de réglage (plan § 5.2).
4. **Recouvrements cachés dessinés** : la partie normalement cachée par une autre pièce est complétée sur au moins 10 % de la longueur de la pièce (haut du bras sous la manche, cou sous la tête, haut de jupe sous le corsage, cheville dans la jupe, base des mèches, haut des pattes dans le corps), pour qu'aucun trou n'apparaisse jusqu'à ±15° de rotation.
5. **Marge de 64 px** vide sur chaque bord de toute toile ; rien ne touche le bord.
6. Calques sans ombre portée au sol, sans fond, sans damier ; alpha ≥ 250 ramené à 255 par le script ; aucune pièce ne contient de pixel d'une autre pièce (sauf la pastille de peau des yeux et bouches).

**Formats** : PNG RGBA 8 bits sRGB, fond transparent réel, tailles natives ChatGPT uniquement (§ 1.1). Fiches de référence : jamais converties, jamais embarquées. Calques : WebP q90 à l'intégration, plafonds de poids du § 1.1.

**Tailles relatives** (réglées dans Flutter, § 1.7) : Kenza 1,00 ; Zakaria 1,30 (dessiné à 1 300 px, agrandi ×1,08 par Flutter) ; Luna 0,85 (sabots → pointe de la corne ; 0,70 jusqu'au sommet de la tête). Kenza (1 080 px) et Zakaria (1 300 px) sont dessinés **à la même échelle de pixels** ; Luna (800 px) est dessinée à 0,871 de cette échelle et Flutter l'agrandit de 1,148 pour la mettre à 0,85. Le contrôle se fait par Claude sur un montage des trois poses 3/4 validées (aucune image à générer pour cela). Les turnarounds n'ont pas besoin d'être à la même échelle entre personnages (chaque planche a sa propre hauteur, imposée par la place disponible).

### 2.2 Kenza — fiche officielle

**Turnaround** (`references/kenza_turnaround`) : hauteur **600 px** (sommet des cheveux → plante des pieds, sans diadème), sol à y = 960 ; colonnes centrées à x = 240 (face), 592 (3/4), 944 (profil), 1296 (dos), largeur de colonne 352 px ; bras le long du corps, expression neutre souriante (yeux `ouverts`, bouche `fermee`), robe et accessoires de la description. Dos : demi-queue et mèches du dos, nœud de la ceinture, fermeture du corsage.

**Proportions** (mesurées sur `kenza_chibi.png`, 1 tête = sommet des cheveux → menton) :

| Mesure | Valeur |
|---|---|
| Hauteur totale | **3,5 têtes** (pose 3/4 : 1 080 px, 1 tête = 309 px) |
| Largeur de la tête avec cheveux | 1,3 tête ; largeur du visage 0,8 tête |
| Ligne des yeux | à **53 %** de la hauteur de la tête depuis le sommet ; hauteur d'un œil 0,16 tête |
| Bouche | à 85 % de la hauteur de la tête |
| Largeur d'épaules (articulation à articulation, vue de face) | 0,75 tête ; 1,0 tête manches ballon comprises |
| Taille (ceinture) | à 1,62 tête du sommet (46 % de la hauteur) |
| Ourlet de la jupe | à 86 % de la hauteur ; largeur de jupe bras le long du corps 0,55 × hauteur (≈ 600 px en pose) |
| Bras le long du corps | le poignet arrive à la taille (chibi) |
| Taille relative | 1,00 (référence) |

**Pivots et articulations** (pose de référence 3/4, toile 1024×1536, x/y normalisés ; entre parenthèses les pixels) :

| Point | x | y | Rôle |
|---|---|---|---|
| Sol (centre des pieds) | 0,500 | 0,898 (1 380) | origine du personnage, respiration (`scaleY` au sol) |
| Sommet du crâne (cheveux) | 0,505 | 0,195 (300) | — |
| Ancre couronne `sommet_tete` | 0,510 | 0,215 (330) | couronne, attachée à la tête |
| Pivot cheveux arrière | 0,500 | 0,240 (369) | balancement ±3° |
| Ligne des yeux (centre des deux yeux) | 0,530 | 0,302 (464) | calques `yeux_*` |
| Bouche | 0,535 | 0,367 (564) | calques `bouche_*` |
| Menton | 0,525 | 0,396 (609) | — |
| **Pivot tête** (base du cou) | 0,500 | 0,414 (636) | hochement, inclinaison, levée vers la tour |
| Épaule droite (premier plan) | 0,420 | 0,432 (663) | pivot `bras_d_*` |
| Épaule gauche (fond) | 0,600 | 0,425 (653) | pivot `bras_g_*` |
| Coude droit / gauche (bras bas) | 0,380 / 0,630 | 0,505 / 0,500 | repère (pas d'articulation : bras interchangeables) |
| Poignet droit / gauche (bras bas) | 0,370 / 0,640 | 0,560 / 0,555 | repère |
| Ancre `main_d` (bras `tenir`) | 0,350 | 0,540 | baguette, canne à pêche, objets tenus (attache dans le calque de bras) |
| **Pivot bas de robe** (taille) | 0,500 | 0,520 (799) | balancement ±2°, rebond `scaleY` 0,97–1,03 |
| Cheville droite (premier plan) | 0,460 | 0,846 (1 300) | pivot `pied_d` |
| Cheville gauche (fond) | 0,560 | 0,840 (1 290) | pivot `pied_g` |
| Ancre `dos` (ailes, futur) | 0,540 | 0,470 | emplacement « ailes de fée » |

**Planche d'expressions** (`references/kenza_expressions`, 9 têtes, tête de 200 px de haut) : neutre (`ouverts` + `fermee`), sourire (`ouverts` + `e` : sourire qui montre les dents du haut, celui de la référence ; la même bouche sert au E/I), joie (`joie` + `rire`), rire (`joie` + `rire`, tête renversée de 5°), surprise (`surpris` + `o`), réflexion (`haut` + `moue`), tendresse / encouragement (`mi_clos` + `fermee`), fatigue (`mi_clos` + `baille`), sommeil (`fermes` + `fermee`). Aucune expression triste, fâchée ou apeurée.

**Planche bouches + yeux** (`references/kenza_bouches_yeux`, tête de 200 px) : bouches `fermee`, `a`, `o`, `e`, `m`, `rire`, `moue`, `baille` (yeux `ouverts`), puis yeux `ouverts`, `mi_clos`, `fermes`, `joie`, `surpris`, `haut`, `bas` (bouche `fermee`), 15 cases.

**Ordre Z des calques** (de l'arrière vers l'avant, pose 3/4) : cheveux arrière → bras gauche (fond) → pied gauche → corps → pied droit → bas de robe → garniture du bas → haut de robe → garniture du haut → tête → yeux → bouche → cheveux avant → couronne → bras droit (premier plan) → objet tenu. Les bras `avant`, `coeur` et `menton` passent devant le haut de robe ; le bras gauche `avant` reste derrière le bras droit.

**Emplacements interchangeables** (calques par emplacement, contraintes d'ajustement) :

| Emplacement | Calques | Contraintes d'ajustement |
|---|---|---|
| Coiffure arrière / avant | `cheveux_<style>_arriere`, `_avant` (5 styles) | dessinés sur la toile de la pose, à leur place ; recouvrent entièrement la ligne des cheveux de la tête sans traits ; ne dépassent pas le sommet du crâne de plus de 120 px ni la marge ; ne cachent jamais les yeux (frange au-dessus de la ligne des sourcils) ; l'arrière passe sous les épaules |
| Couronne | `kenza_couronne_<style>` (4, toile 1024×1024) | objet centré, base de la couronne au point (0,50 ; 0,70) de sa toile, largeur de base 0,55 à 0,65 tête ; posée par Flutter sur l'ancre `sommet_tete`, inclinaison de la tête comprise |
| Robe haut | `robe_haut` + `robe_haut_garniture` | teinte des 8 couleurs de la boutique (calque gris), garniture non teintée ; même encolure, même ligne de taille (y 0,520 ± 8 px) pour tout modèle futur |
| Robe bas | `robe_bas` + `robe_bas_garniture` | ceinture à y 0,520 ± 8 px, largeur à la taille ± 8 px, ourlet entre y 0,80 et 0,83 (les chevilles restent visibles et identiques pour toutes les robes) |
| Chaussures | `pied_g`, `pied_d` | ballerines par défaut ; tout modèle futur garde la cheville au même pivot et la semelle sur y 0,898 ; aucun talon |
| Ailes de fée | (aucun fichier en V1.1 : absentes du catalogue `shopItems`) | emplacement réservé : ancre `dos`, derrière le corps et devant les cheveux arrière ; envergure ≤ 1,6 tête ; ne masquent pas les bras |
| Baguette | `kenza_baguette_<style>` (4, toile 1024×1024) | objet vertical, poignée en bas ; le point de prise (0,50 ; 0,78 de sa toile) se pose sur l'ancre `main_d` |
| Accessoires | collier, boucles d'oreilles, bracelets : **fixes** (dans le corps, la tête, les bras) | un accessoire futur (broche, sac) s'attache à `cou` (0,50 ; 0,425) ou `main_d`, sur sa propre toile 1024×1024 |

### 2.3 Zakaria — fiche officielle

**Turnaround** (`references/zakaria_turnaround`) : exactement le même style et la même famille de visage que Kenza ; hauteur **840 px**, sol à y = 960 ; colonnes centrées à x = 240, 592, 944, 1296 ; face, 3/4, profil, dos (cape entière, galon doré) ; bras le long du corps (pas croisés), sourire calme, lunettes. Le blason est sur l'**épaule droite** du personnage (comme la référence) et reste du même côté dans toutes les vues.

**Proportions** :

| Mesure | Valeur |
|---|---|
| Hauteur totale | **4 têtes** (pose 3/4 : 1 300 px, 1 tête = 325 px, soit 1,05 × la tête de Kenza) |
| Largeur de la tête avec cheveux | 1,05 tête ; visage 0,8 tête |
| Ligne des yeux (et des lunettes) | à **52 %** de la hauteur de la tête |
| Bouche | à 82 % de la hauteur de la tête |
| Largeur d'épaules (articulation à articulation, face) | 1,0 tête ; 1,15 tête avec la cape |
| Entrejambe | à 2,5 têtes du sommet ; jambes 1,5 tête |
| Taille relative | 1,30 × Kenza (11 ans ; décision close) |

**Pivots** (pose 3/4, toile 1024×1536) :

| Point | x | y | Rôle |
|---|---|---|---|
| Sol | 0,500 | 0,911 (1 400) | origine |
| Sommet du crâne | 0,500 | 0,065 (100) | ancre `sommet_tete` (couronne du final) à y 0,080 |
| Ligne des yeux / lunettes | 0,530 | 0,175 (269) | `yeux_*`, `lunettes` |
| Bouche | 0,535 | 0,238 (366) | `bouche_*` |
| **Pivot tête** (base du cou) | 0,500 | 0,290 (445) | tête, cheveux avant, yeux, bouche, lunettes |
| Pivot cape (attaches aux épaules) | 0,500 | 0,305 | cape ±2° |
| Épaule droite (premier plan) / gauche (fond) | 0,410 / 0,600 | 0,315 / 0,310 | pivots `bras_d_*`, `bras_g_*` |
| Coude droit / gauche | 0,380 / 0,630 | 0,430 / 0,425 | repère |
| Poignet droit / gauche | 0,370 / 0,640 | 0,530 / 0,525 | repère ; ancre `main_g` du bras tendu |
| Hanche droite / gauche | 0,460 / 0,550 | 0,585 / 0,580 | pivots `jambe_d`, `jambe_g` |
| Genou droit / gauche | 0,460 / 0,550 | 0,740 / 0,735 | repère |
| Cheville droite / gauche | 0,460 / 0,550 | 0,885 / 0,880 | repère |

**Planche d'expressions** (`references/zakaria_expressions`, 9 têtes de 210 px, lunettes comprises) : neutre (`ouverts` + `fermee`), sourire (`ouverts` + `e`, sourire plus large qui montre un peu les dents), joie (`joie` + `e`), rire (`joie` + `rire`), surprise (`surpris` + `o`), réflexion (`ouverts` regard en haut + `fermee`, main non dessinée), encouragement (`clin` + `fermee`), fatigue (`mi_clos` + `a` bâillement doux), sommeil (`fermes`, lunettes un peu de travers, sourire).

**Planche bouches + yeux** (`references/zakaria_bouches_yeux`) : bouches `fermee`, `a`, `o`, `e`, `m`, `rire` (yeux `ouverts`), puis yeux `ouverts`, `mi_clos`, `fermes`, `joie`, `surpris`, `clin` (bouche `fermee`), 12 cases, **lunettes identiques dans toutes les cases** (calque séparé dans le jeu, au-dessus des yeux).

**Ordre Z** : cape (pan arrière) → bras gauche → jambe gauche → corps → jambe droite → tête → yeux → bouche → lunettes → cheveux avant → couronne (final) → bras droit.

**Emplacements** : non personnalisable. Calques fixes séparés : `lunettes` (même pivot que la tête, toujours au-dessus des yeux), `cape` (porte le blason), `couronne` (final seulement, décision ouverte).

### 2.4 Luna — fiche officielle

**Turnaround** (`references/luna_turnaround`) : identité de la scène de groupe conservée ; hauteur **390 px** (sabots → pointe de la corne), sol à y = 960 ; face centrée à x = 172, 3/4 à x = 514, profil à x = 974, dos à x = 1346 (le profil et le 3/4, plus longs, ont des colonnes plus larges) ; debout, yeux ouverts, bouche fermée souriante.

**Proportions** :

| Mesure | Valeur |
|---|---|
| Hauteur (sabots → pointe de la corne) | pose 3/4 : 800 px |
| Corne | 17 % de la hauteur (136 px), dorée torsadée |
| Tête (sans la corne) | **45 %** de la hauteur sans corne (≈ 300 px) |
| Ligne des yeux | à 50 % de la hauteur de la tête ; yeux = 0,22 tête de haut |
| Pattes | 25 % de la hauteur (épaule → sabot ≈ 200 px), courtes et rondes |
| Longueur du corps (poitrail → croupe) | ≈ 0,6 × la hauteur |
| Taille relative | 0,85 × Kenza (0,70 jusqu'au sommet de la tête) |

**Pivots** (pose 3/4, toile 1536×1024) :

| Point | x | y | Rôle |
|---|---|---|---|
| Sol (centre) | 0,500 | 0,898 (920) | origine, respiration |
| Pointe de la corne | 0,655 | 0,117 (120) | — |
| Base de la corne | 0,625 | 0,270 | pivot `corne` (brillance) |
| Ancre `sommet_tete` | 0,620 | 0,260 | accessoires de tête (nœud, couronne, fleurs) |
| Pivot crinière (nuque) | 0,530 | 0,330 | crinières avant et arrière, ondulation ±4° |
| Ligne des yeux | 0,660 | 0,400 | `yeux_*` |
| Museau / bouche | 0,710 | 0,490 | `bouche_*` |
| **Pivot tête** (base du cou) | 0,560 | 0,550 | hochement, inclinaison (écoute 7°) |
| Ancre `cou` | 0,560 | 0,560 | collier, écharpe |
| Épaule avant droite (premier plan) / gauche (fond) | 0,550 / 0,600 | 0,700 / 0,680 | pivots `patte_avant_d`, `_avant_g` |
| Hanche arrière droite / gauche | 0,360 / 0,400 | 0,690 / 0,670 | pivots `patte_arriere_d`, `_arriere_g` |
| Base de la queue | 0,310 | 0,600 | pivot `queue_*`, balancement ±12° |

**Planche d'expressions** (`references/luna_expressions`, 11 têtes de 170 px, 6 + 5) : neutre (`ouverts` + `fermee_sourire`), sourire (`ouverts` + `ouverte`, bouche ouverte joyeuse de la référence), joie (`joie` + `ouverte`), rire (`joie` + `rire`), surprise (`ecoute` + `o`), réflexion (`reflexion` + `fermee_sourire`), encouragement (`clin` + `fermee_sourire`), fatigue (`mi_clos` + `mi_ouverte`), sommeil (`fermes` + `fermee_sourire`), **fierté** (`mi_clos` + `fermee_sourire`, menton levé), **émerveillement** (`brillants` + `o`).

**Planche bouches + yeux** (`references/luna_bouches_yeux`) : bouches `fermee_sourire`, `ouverte` (A), `o`, `mi_ouverte` (E/I), `m`, `rire`, puis yeux `ouverts`, `mi_clos`, `fermes`, `joie`, `reflexion`, `ecoute`, `clin`, `brillants`, 14 cases.

**Ordre Z** : queue → patte arrière gauche → patte avant gauche → crinière arrière → corps → patte arrière droite → patte avant droite → tête → yeux → bouche → corne → crinière avant → accessoires.

**Emplacements interchangeables** :

| Emplacement | Calques | Contraintes |
|---|---|---|
| Crinière et queue (2 tons) | `criniere_arriere_t1/t2`, `criniere_avant_t1/t2`, `queue_t1/t2` ; jeu arc-en-ciel `_aec` | t1 = mèches roses, t2 = mèches lavande, **mêmes contours** pour que la superposition reconstitue la crinière ; teintes des 5 couleurs par Flutter ; l'arc-en-ciel remplace t1 + t2 par un seul calque non teinté |
| Couleur du pelage | `corps`, `tete`, pattes | teinte légère par Flutter (pelage presque blanc, les 5 préréglages restent pastel) |
| Accessoires | `luna_acc_noeud`, `_couronne`, `_fleurs`, `_echarpe`, `_lunettes`, `_etoile` | dessinés **sur la toile de la pose debout**, à leur place ; attachés à `sommet_tete` (nœud, couronne, fleurs, étoile), `cou` (écharpe) ou à la ligne des yeux (lunettes) ; ne cachent ni les yeux ni la corne ; un seul accessoire de tête à la fois |
| Fleur de l'oreille, collier à cœur | fixes (dans `tete` et `corps`) | — |


---

## Annexe — Directions de départ (non retenues)

Établies d'après les planches `11_planche_design_system.png` et `planche_ecrans_*.jpg` de `/mnt/project-files/maquettes-v1.1/`. **Non retenues** : conservées pour mémoire seulement ; ne pas les coller dans les prompts.

### Direction 1 — « Royaume enchanté 2,5D » (non retenue)

Proportions de Kenza : 3 têtes ; Zakaria 3,5. Robe par défaut #FF8CC6, tunique de Zakaria #8CCBFF, cape #B79CFF.

```
STYLE : illustration 2,5D pour enfants, volumes doux et arrondis comme des jouets en vinyle mat
ou en pâte à modeler lisse, ombrage lisse en dégradés doux, petits reflets brillants ronds
sur les volumes (joues, corne, couronne), personnages « chibi » de 3 têtes de haut (Kenza),
grands yeux brillants à deux reflets blancs.
PALETTE : lavande #B79CFF, rose bonbon #FF8CC6, menthe #7FE0C4, bleu ciel #8CCBFF,
jaune beurre #FFE08A, or étoile #FFC94A, herbe #A6E98C, corail #FF8A7A ;
traits et ombres les plus sombres : encre violette #4A2F7A, ombre froide #5B3D9A.
LUMIÈRE : principale en haut à gauche, douce ; léger liseré de lumière rosée sur le bord droit ;
ombres propres violet froid #5B3D9A à faible opacité, jamais noires.
CONTOUR : pas de contour noir ; contour fin coloré, un ton plus sombre que la couleur de la zone,
ou encre violette #4A2F7A très fine sur les éléments clairs.
MATIÈRES : vinyle mat, sucre glace, nuage, or poli doux.
À ÉVITER : photoréalisme, textures bruitées, grain, noir pur, contours épais noirs,
ombres dures, couleurs saturées fluo, rendu 3D réaliste avec reflets d'environnement.
```

### Direction 2 — « Livre de contes » (non retenue)

Proportions de Kenza : 3,5 têtes ; Zakaria 4. Robe par défaut #EBA8A6, tunique de Zakaria #3F4A74, cape #86B5C4.

```
STYLE : illustration de livre de contes pour enfants, aquarelle douce et gouache légère,
trait d'encre sépia fin et légèrement irrégulier fait main, couleurs posées en lavis
avec de légères variations de pigment, personnages de 3,5 têtes de haut, yeux simples et doux
(points brillants), joues rosées au lavis.
PALETTE : crème papier #F7EEDB, parchemin #E6D2AC, encre sépia #5A3B2A, rose poudré #EBA8A6,
corail #EE8466, ocre doré #DDA641, vert sauge #9CB48A, bleu nuit doux #3F4A74,
bleu lagon #86B5C4, lavande #B8A5D8, bois #B98458, blanc licorne #FFFBF3.
LUMIÈRE : douce en haut à gauche ; ombres en lavis transparent (sépia ou lavande dilués),
pas de reflets brillants.
CONTOUR : trait encre sépia #5A3B2A, épaisseur moyenne régulière, légèrement vibrant.
MATIÈRES : papier aquarelle, tissu, bois peint. Grain de papier seulement À L'INTÉRIEUR
des formes peintes, jamais sur le fond transparent ni en dehors du trait.
À ÉVITER : dégradés numériques lisses, brillance, néon, couleurs saturées, contour noir,
texture papier ou taches d'aquarelle autour du personnage (halo sur le fond transparent).
```

### Direction 3 — « Aventure cartoon premium » (non retenue)

Proportions de Kenza : 2,5 têtes ; Zakaria 3. Robe par défaut #FF3FA4, tunique de Zakaria #5B2DC8, cape #1FD6C9.

```
STYLE : cartoon premium pour enfants, formes rondes et dynamiques, gros contours, aplats
de couleurs vives, ombrage « cel » en deux tons à bord net, reflet blanc net sur les volumes
brillants, personnages de 2,5 têtes de haut, très grands yeux expressifs à gros reflets,
poses énergiques et joyeuses.
PALETTE : violet nuit #1E0F4A, violet royal #5B2DC8, encre #2B1660, turquoise #1FD6C9,
magenta #FF3FA4, jaune soleil #FFCB2B, vert pomme #8EDB2E, ciel #5ED0FF, orange #FF8A2A,
lilas #E9DCFF, crème #FFF5DE, bois #C97A3D.
LUMIÈRE : en haut à gauche, franche ; un ton d'ombre net (couleur de base assombrie vers le violet),
un reflet blanc net ; jamais d'ombre grise ou noire.
CONTOUR : contour extérieur épais couleur encre #2B1660 (environ 8 px sur une toile 1024),
contours intérieurs plus fins (environ 4 px) de la même couleur.
MATIÈRES : plastique laqué, bonbon, tissu satiné, or brillant.
À ÉVITER : dégradés flous, pastels délavés, textures, aquarelle, contours fins ou absents,
réalisme, détails minuscules.
```
