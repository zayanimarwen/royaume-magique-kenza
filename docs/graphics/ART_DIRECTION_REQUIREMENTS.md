# Exigences artistiques — personnages et créatures (V1.1)

Pour : ChatGPT (génération d'images), Marwen (validation, envoi des prompts et des photos de référence), Claude (découpe finale, intégration Flutter, animation).
Ce document vaut **quelle que soit la direction retenue** : la partie 1 est commune, la partie 2 donne le **bloc de style** à coller dans chaque prompt selon la direction choisie (1, 2 ou 3).
La narration (scènes, poses demandées, gardiens) est décrite dans `STORYBOARD.md`.

Rappel de la répartition : ChatGPT fournit des images fixes (PNG à fond transparent). Il ne fournit ni Rive, ni Spine, ni Lottie. Toute animation est construite dans Flutter à partir de **calques séparés** (translation, rotation, échelle, fondu, échange d'images).

---

## Partie 1 — Exigences communes

### 1.1 Formats imposés

| Règle | Valeur |
|---|---|
| Tailles de génération | Uniquement les tailles natives de ChatGPT : **1024×1536** (portrait), **1536×1024** (paysage), **1024×1024** (carré). Ne jamais demander d'agrandissement. |
| Format livré par ChatGPT | PNG 32 bits (RGBA), **vrai fond transparent** |
| Format intégré dans l'app | WebP avec alpha (qualité 90), converti par Claude ; cible ≤ 200 Ko par calque |
| Une seule résolution | Pas de @1x/@2x/@3x : Flutter met à l'échelle |
| Registre (calage) | Tous les calques d'une même pose sont livrés **sur la même toile, à la même position** que dans l'image de pose validée (voir § 1.4). Claude recadre et calcule les points d'ancrage ensuite. |
| Marge de sécurité | 64 px vides sur chaque bord de la toile ; rien ne touche le bord |
| Ligne de sol | Pour les personnages debout : pieds à 90 % de la hauteur de la toile, centrés horizontalement |
| Orientation 3/4 | Toujours dessinée **regard vers la droite de l'écran**. Flutter retourne l'image pour le côté gauche ; aucun élément ne doit donc être asymétrique de façon gênante (pas de texte, pas de badge latéralisé) |
| Texte | **Aucun texte**, lettre, chiffre ou symbole écrit dans les images (même sur un livre, un panneau, une casquette). Flutter les ajoute |
| Ombre au sol | **Pas d'ombre portée au sol** dans les images de personnages (Flutter dessine une ellipse qui suit les sauts) |

Vérification du fond transparent (faite par Claude à la réception, chaque fichier) : le fichier doit être en mode RGBA et les quatre coins doivent avoir un alpha de 0. Un **damier gris et blanc dessiné** dans l'image est un défaut fréquent de génération : le fichier est refusé et redemandé. Pas de halo blanc ou coloré autour des contours (détouré propre, bord antialiasé).

### 1.2 Lumière, ombres, contour, cadrage (communs aux trois directions)

- **Lumière principale en haut à gauche** (environ 45°), pour tous les personnages, objets et décors. Ombres propres sur le côté bas-droit des volumes. Jamais de contre-jour, jamais de lumière par le bas.
- Ombres **sur le personnage uniquement** (ombres propres et ombres de contact entre pièces, ex. bras sur la robe) ; la couleur d'ombre est donnée par le bloc de style de la direction, jamais du noir pur.
- Contour : selon la direction (partie 2), mais **identique pour tous les personnages** d'une même direction (même épaisseur relative, même couleur).
- Cadrage : personnage entier, rien de coupé, centré, marge de sécurité respectée ; vue à hauteur des yeux d'un enfant (pas de plongée ni de contre-plongée).
- Fond : transparent pour toute pièce de personnage ; aucun décor, aucun sol, aucune particule autour (les étincelles sont des particules Flutter).

### 1.3 Cohérence entre les images

ChatGPT n'expose pas de « graine » réutilisable : la cohérence s'obtient par la méthode suivante, à respecter strictement.

1. **Feuille de personnage de référence d'abord** (une par personnage) : sur une toile 1536×1024, le personnage en pose neutre de face, de 3/4 (vers la droite) et, seulement si le tableau § 1.6 l'exige, de profil, plus une rangée de têtes montrant ses expressions. Marwen valide cette feuille avant toute autre image. Elle est rangée dans `docs/graphics/references/<personnage>_reference.png` (dessin, jamais de photo) et **n'est pas embarquée** dans l'application.
2. **ADN du personnage** : un paragraphe de description fixe (§ 1.8), recopié **mot pour mot** dans chaque prompt de ce personnage, avec le bloc de style de la direction, sans jamais les reformuler.
3. Toutes les poses d'un personnage sont produites **dans la même conversation ChatGPT**, en joignant à chaque demande la feuille de référence validée.
4. Une pose est d'abord produite **en entier** (image de pose), validée, puis découpée en calques (§ 1.4).
5. Les échelles internes sont fixes par personnage (même hauteur en pixels dans toutes ses poses : voir les fiches). Les tailles relatives entre personnages sont réglées dans Flutter (tableau § 1.7).
6. Contrôle par Claude à la réception : superposition à 50 % de chaque calque sur l'image de pose ; un décalage visible de plus de 4 px est refusé.

### 1.4 Découpe en calques : méthode « par soustraction »

Pour obtenir des pièces parfaitement calées, on part de l'image de pose validée et on demande à ChatGPT de **la modifier**, une pièce à la fois :

> « Reprends exactement cette image, même toile, même taille, même position. Garde uniquement [le bras droit, de l'épaule à la main]. Complète la partie cachée [le haut du bras sous la manche] sur environ 10 % de sa longueur pour qu'il puisse pivoter. Efface tout le reste. Fond transparent. Ne change ni le style, ni les couleurs, ni l'épaisseur du trait. »

Règles :
- Chaque pièce est **complète** : la partie normalement cachée par une autre pièce est dessinée (ex. haut du bras, cou sous la tête, base de la crinière) pour éviter un trou pendant l'animation.
- Les calques « corps » sont livrés **sans** les pièces mobiles (sans bras, sans tête…).
- Les **expressions** sont des calques posés sur une tête sans traits : yeux + sourcils + nez + bouche + joues roses, sur la même toile.
- Les parties **teintables** (robe, cheveux et peau de Kenza ; crinière, queue et robe du corps de Luna) sont livrées **en couleur par défaut** ; Claude les convertit lui-même en niveaux de gris clairs pour la teinte dans Flutter. ChatGPT ne doit donc pas faire de version grise, mais doit dessiner ces parties **sans motif imprimé** (pas d'étoiles, de fleurs ou de dentelle dans la couleur de la robe : les ornements vont dans le calque « garniture »).

### 1.5 Utilisation des photos réelles de Kenza et Zakaria

- Les photos sont fournies par Marwen **directement dans ChatGPT**, uniquement comme **référence de traits** : couleur et texture des cheveux, coiffure habituelle, teint, couleur des yeux, forme du sourire (fossettes, dents de lait), éventuellement lunettes ou signe distinctif que l'enfant aime.
- Le personnage reste **dessiné, stylisé, non photoréaliste**, dans les proportions de la direction (2,5 à 3,5 têtes de haut). Pas de rendu photo, pas de peau texturée, pas de reproduction fidèle du visage : on doit reconnaître « l'air » de l'enfant, pas un portrait.
- Les photos ne vont **jamais** dans le dépôt, ni dans `docs/`, ni dans un ticket, ni dans un prompt recopié dans le dépôt. Dans le dépôt, l'ADN du personnage décrit les traits par des mots (« cheveux châtain foncé ondulés jusqu'aux épaules »), jamais par une image.
- Prompt conseillé : « Utilise la photo jointe **seulement** pour la couleur des cheveux, la coiffure, le teint et le sourire. Ne reproduis pas le visage photographique : dessine un personnage stylisé selon le style ci-dessous. »
- Personnalisation : le look par défaut de Kenza dans l'app reprendra le préréglage de peau (`AvatarLook.skinPresets`, 7 teintes) et de cheveux (`hairPresets`) le plus proche de ses traits réels ; l'enfant peut toujours changer.

### 1.6 Orientations réellement nécessaires (d'après les écrans des maquettes et le storyboard)

| Écran / scène | Kenza | Luna | Zakaria | Gardiens |
|---|---|---|---|---|
| Carte (accueil) | médaillon portrait (composé dans Flutter à partir de la tête 3/4) | 3/4 debout + bulle « On joue ? » | tour de la carte (décor) | — |
| Consigne en haut des jeux | — | tête seule (composée à partir des calques 3/4) | — | — |
| Jeux (pêche, train, panier…) | 3/4 (pêche : bras qui tient la canne) | 3/4 petite, dans un coin | — | 3/4 (marchand, dragon des sons) |
| Bravo | 3/4 joie (petite) | 3/4 célébration (grande) | — | — |
| Garde-robe | **face** (grande, essayage) | 3/4 petite | — | — |
| Château | 3/4 | 3/4 | — | — |
| Bibliothèque | — | 3/4 | — | Plume 3/4 |
| Scènes narratives | 3/4 | 3/4, vol, couchée | endormi (couché, 3/4), debout 3/4 | 3/4 |

Conclusion : **pas de profil, pas de dos** pour aucun personnage. Face uniquement pour Kenza (garde-robe). Tout le reste en 3/4 vers la droite, retourné par Flutter si besoin.

### 1.7 Tailles relatives (réglées dans Flutter)

Hauteur de référence : Kenza debout = 1,00 (pieds au sommet de la tête, sans couronne).

| Personnage | Hauteur relative |
|---|---|
| Kenza | 1,00 |
| Zakaria debout | 1,15 à 1,30 selon l'âge réel (Marwen indique l'âge ; défaut 1,20) |
| Luna (sabots → pointe de la corne) | 0,85 |
| Fée Virgule, Chef Tchou-Tchou, Madame Pomme | 0,85 à 0,95 |
| Plume (chouette), Pistache (dragon) | 0,60 à 0,70 |
| Monsieur Radis, Étincelle, Pompon | 0,50 à 0,60 |
| Pinçon, Lumi | 0,35 à 0,45 |

### 1.8 Fiches personnages

Convention de nom : `<perso>_<orientation>_<pièce>[_<variante>].png` (livré) → `.webp` (intégré). Minuscules, sans accent, tirets bas. Orientations : `f` (face), `tq` (3/4 vers la droite). Chemin dans le projet : `assets/graphics/characters/<perso>/`.

Points d'ancrage (pivots) : mesurés par Claude sur les calques reçus et stockés dans `assets/graphics/characters/<perso>/rig.json`. Le tableau de chaque fiche dit seulement où chaque pièce doit pivoter, pour que la partie cachée soit bien dessinée.

---

#### A. Princesse Kenza (personnage principal) — 61 fichiers

**Rôle** : héroïne, l'enfant joue Kenza. Elle ne parle pas. Personnalisable (robe 8 couleurs, couronne 4 styles, baguette 4 styles, coiffure 5 styles, peau 7 teintes, cheveux 4+ couleurs : `rewards.dart`, `princess.dart`).

**ADN (à recopier, compléter les crochets d'après les photos)** :
« Kenza, petite princesse de 5 ans, visage rond et joues rondes, grands yeux [couleur] très expressifs, petit nez, sourire [particularité : fossettes / dents de lait], teint [description], cheveux [couleur, texture] ; robe de princesse à manches ballon courtes, corsage ajusté, jupe en cloche jusqu'aux chevilles, petites ballerines ; silhouette ronde et douce d'enfant, pas d'adulte miniature. Couleur de robe par défaut : rose ; garnitures dorées. »

**Proportions** : direction 1 : 3 têtes ; direction 2 : 3,5 têtes ; direction 3 : 2,5 têtes. Hauteur fixe dans toutes les poses : **1 080 px** (pieds → sommet du crâne) sur toile **1024×1536**, pieds à y = 1 380.

**Palette par défaut** : robe rose de la direction (D1 #FF8CC6, D2 #EBA8A6, D3 #FF3FA4), garnitures or (D1 #FFC94A, D2 #DDA641, D3 #FFCB2B), peau et cheveux d'après les photos.

**Expressions** (6, calques de visage) : `sourire` (neutre content, par défaut), `joie` (yeux en arcs fermés, bouche ouverte qui rit), `emerveillee` (yeux grands brillants, bouche en « o »), `concentree` (regard vers le bas, petite moue, bout de langue), `tendresse` (yeux mi-clos, sourire doux), `clignement` (yeux fermés neutres, pour le clignement automatique).

**Poses** : une pose de base par orientation, rendue vivante par les bras interchangeables : bras le long du corps, bras levé (salut, victoire, saut), main qui tient (baguette, canne à pêche, objet), main sur le cœur ; en 3/4 seulement : main tendue (donner la main à Zakaria). La canne à pêche et les objets tenus sont des accessoires séparés (inventaire des objets).

**Pièces à séparer** (pivots) : tête (pivot à la base du cou), corps (torse + jambes + pieds + cou, sans bras ni tête), robe (teintable), garniture de robe (ceinture, col, ornements dorés), bras gauche et droit (pivot à l'épaule, haut du bras complété sous la manche), cheveux arrière (derrière le corps, pivot au sommet du crâne, balancement) et cheveux avant (mèches et frange), couronne (posée sur la tête, ancre au sommet du crâne), baguette (ancre dans la main).

| Fichiers (toile 1024×1536) | `f` | `tq` |
|---|---|---|
| `kenza_<o>_corps` | 1 | 1 |
| `kenza_<o>_tete` (sans traits, sans cheveux) | 1 | 1 |
| `kenza_<o>_robe` (couleur unie par défaut, teintable) | 1 | 1 |
| `kenza_<o>_robe_garniture` | 1 | 1 |
| `kenza_<o>_bras_d_bas`, `_bras_d_haut`, `_bras_d_tenir` | 3 | 3 |
| `kenza_<o>_bras_g_bas`, `_bras_g_haut`, `_bras_g_coeur` | 3 | 3 |
| `kenza_tq_bras_g_tendu` | — | 1 |
| `kenza_<o>_cheveux_<style>_arriere` et `_avant`, styles `long`, `chignon`, `tresses`, `boucles`, `courts` | 10 | 10 |
| `kenza_<o>_expr_<expression>` (6 expressions) | 6 | 6 |
| **Sous-total** | **26** | **27** |

Communs aux deux orientations (toile 1024×1024, objet seul, vue de face légèrement en 3/4) : `kenza_couronne_diademe`, `_royale`, `_fleurs`, `_etoile` (4) ; `kenza_baguette_etoile`, `_coeur`, `_lune`, `_fleur` (4). **Total Kenza : 26 + 27 + 8 = 61 fichiers**, plus 1 feuille de référence (non embarquée).

Priorités : `tq` P0 (jeux, scènes) ; `f` P1 (garde-robe) ; couronnes et baguettes P1.
Hors périmètre volontaire : chaussures, ailes, bijoux visibles dans certaines maquettes n'existent pas dans le catalogue du code (`shopItems`) ; ne pas les produire tant qu'ils ne sont pas ajoutés.

---

#### B. Prince Zakaria (grand frère) — 19 fichiers

**Rôle** : endormi dans la bulle de cristal pendant l'aventure, réveillé au final, second compagnon ensuite (`STORYBOARD.md`). Non personnalisable.

**ADN** : « Zakaria, grand frère de Kenza, garçon de [âge] ans, visage [forme], yeux [couleur], cheveux [couleur, coupe], teint [description], sourire [particularité] ; tenue de prince : tunique bleu [teinte de la direction] à boutons dorés, ceinture, pantalon, bottines, petite cape [couleur], petite couronne dorée simple. Même famille de visage que Kenza (même forme d'yeux, même style), un peu plus grand et plus élancé. »

**Proportions** : une demi-tête de plus que Kenza dans la même direction (D1 3,5 ; D2 4 ; D3 3 têtes). Debout : **1 300 px** sur toile 1024×1536, pieds à y = 1 400.

**Palette** : tunique D1 #8CCBFF, D2 #3F4A74, D3 #5B2DC8 ; cape D1 #B79CFF, D2 #86B5C4, D3 #1FD6C9 ; or comme Kenza.

**Pose endormie** (toile 1536×1024, couché sur le côté, recroquevillé, flottant, la cape comme couverture, un petit coussin serré dans les bras, couronne de travers) : `zakaria_dort_corps`, `zakaria_dort_tete` (sans traits, pivot au cou pour la respiration), expressions `zakaria_dort_expr_sourire`, `_murmure` (bouche qui parle en rêvant), `_baille`, `_oeil_ouvert` → **6 fichiers**.

**Pose debout 3/4** (toile 1024×1536) : `zakaria_tq_corps`, `zakaria_tq_cape` (pivot aux épaules, flotte), `zakaria_tq_tete`, `zakaria_tq_cheveux_avant`, `zakaria_tq_bras_g_bas`, `_bras_g_tendu` (donne la main), `zakaria_tq_bras_d_bas`, `_bras_d_salut`, expressions `zakaria_tq_expr_sourire`, `_rire`, `_surprise`, `_clin_oeil` → **12 fichiers**.

Commun : `zakaria_couronne` (toile 1024×1024) → **1 fichier**.

**Total Zakaria : 19 fichiers** + 1 feuille de référence. Priorités : pose endormie P0 (introduction), debout P1 (final).

**Bulle de cristal** (objet lié, toile 1024×1024, comptée à part : 4 fichiers, P0) : `bulle_arriere` (paroi du fond, très transparente), `bulle_avant` (reflets et irisations, alpha partiel), `bulle_voile` (brume laiteuse intérieure, que Flutter fait disparaître de T0 à T3), `bulle_coussin_nuage` (nuage-socle sous la bulle). Alpha partiel autorisé et nécessaire ici ; pas de fond.

---

#### C. Luna, la licorne magique — 37 fichiers

**Rôle** : compagne qui parle, explique, encourage, raconte. Bouche synchronisée sur la voix (existant). 8 humeurs dans le code : `idle`, `talking`, `listening`, `thinking`, `happy`, `celebrating`, `encouraging`, `sleeping`. Personnalisable : 5 couleurs (nacrée, rose, lavande, océan, arc-en-ciel), 6 accessoires (nœud, petite couronne, couronne de fleurs, écharpe, lunettes, étoile).

**ADN** : « Luna, petite licorne ronde et douce, corps blanc nacré, grosse tête (environ la moitié de sa hauteur sans la corne), grands yeux violets brillants avec reflets, joues roses, petit museau rose, corne dorée en spirale, sabots dorés, crinière et queue pastel en boucles rondes [rose et lavande], pas d'ailes, quatre pattes courtes et rondes. »

**Proportions** : tête ≈ 45 % de la hauteur ; vue 3/4 vers la droite ; hauteur sabots → pointe de la corne **800 px** sur toile **1536×1024**, sabots à y = 920 (90 %).

**Palette par défaut** : corps #FFF7FC, crinière #C6A4FF et #FF9FD2, corne #FFD36B, yeux #4A2A6E, accent #FF6FAE (valeurs actuelles de `LunaLook`) ; à rapprocher de la palette de la direction choisie.

**Expressions** : yeux (6) `ouverts`, `fermes` (clignement, sommeil), `joie` (arcs), `reflexion` (regard en haut, sourcil levé), `ecoute` (grands yeux ronds), `clin` (clin d'œil, encouragement) ; bouches (4, synchronisation labiale) `fermee_sourire`, `mi_ouverte`, `ouverte`, `o`. Les humeurs du code sont des combinaisons yeux + bouche + mouvement (ex. `celebrating` = yeux `joie` + bouche `ouverte` + saut).

**Pièces à séparer** (pivots) : tête (pivot à la base du cou : hochements), corne (base de la corne : brillance), crinière arrière et avant (base sur la nuque : ondulation), queue (base : balancement), 4 pattes (hanche/épaule : marche, sautillement), corps.

| Fichiers | Nombre |
|---|---|
| `luna_tq_corps` (sans tête, pattes, crinière, queue) | 1 |
| `luna_tq_patte_avant_g`, `_avant_d`, `_arriere_g`, `_arriere_d` | 4 |
| `luna_tq_tete` (sans yeux ni bouche) | 1 |
| `luna_tq_corne` | 1 |
| `luna_tq_criniere_arriere_t1`, `_t2`, `luna_tq_criniere_avant_t1`, `_t2`, `luna_tq_queue_t1`, `_t2` (t1/t2 : les deux tons de mèches, teintables séparément) | 6 |
| Jeu arc-en-ciel non teinté : `luna_tq_criniere_arriere_aec`, `_avant_aec`, `luna_tq_queue_aec`, `luna_vol_queue_aec` | 4 |
| `luna_tq_yeux_<6 variantes>` | 6 |
| `luna_tq_bouche_<4 variantes>` | 4 |
| `luna_acc_noeud`, `_couronne`, `_fleurs`, `_echarpe`, `_lunettes`, `_etoile` (sur la toile de Luna, à leur place) | 6 |
| Pose vol (galop en l'air, pattes repliées, réutilise tête, yeux, bouche, crinière) : `luna_vol_corps`, `luna_vol_queue_t1`, `_t2` | 3 |
| Pose couchée (pattes repliées sous elle, pour pause et sommeil) : `luna_couchee_corps` | 1 |
| **Total Luna** | **37** |

Priorité : tout P0 sauf accessoires et jeu arc-en-ciel (P1). + 1 feuille de référence.

---

#### D. Gardiens et personnages secondaires — 69 fichiers (P1), + 14 (P2)

Kit standard d'un gardien (3/4 vers la droite) : `corps` (sans tête ni bras/ailes mobiles), `tete` (sans traits), 3 expressions `expr_sourire`, `expr_parle` (bouche ouverte), `expr_joie`, 2 bras ou ailes `bras_repos` et `bras_salut` (pivot à l'épaule) → **7 fichiers**. Toile 1024×1536 pour les personnages debout, 1024×1024 pour les petits. Hauteur interne : la créature remplit la toile en respectant la marge de 64 px.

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

Personnages des histoires seulement (Noisette, fée Flocon, Mila, Lou, Lina, Toto, la Tortue, les lutins) : pas de calques ; ils apparaissent dans les couvertures et pages d'histoires (inventaire des décors et illustrations, P2).
Créatures d'ambiance (poissons de la pêche, papillons, lucioles, oiseaux) : objets simples sans expressions, traités dans l'inventaire des objets ; les lettres et syllabes portées par les poissons sont dessinées par Flutter.

Feuilles de référence : 1 par gardien (10 en P1, 2 en P2), non embarquées.

### 1.9 Récapitulatif des fichiers

| Personnage | Fichiers app | Priorité |
|---|---|---|
| Kenza | 61 | P0 (3/4), P1 (face, couronnes, baguettes) |
| Luna | 37 | P0 (accessoires et arc-en-ciel : P1) |
| Zakaria | 19 | P0 (endormi), P1 (debout) |
| Bulle de cristal | 4 | P0 |
| Gardiens | 69 | P1 |
| Reine, Marina | 14 | P2 |
| **Total** | **204** | |
| Feuilles de référence (non embarquées) | 15 | avant toute pose |

Ordre de production conseillé : (1) bloc de style choisi + feuilles de référence Kenza, Luna, Zakaria → validation Marwen ; (2) Luna complète ; (3) Kenza 3/4 ; (4) Zakaria endormi + bulle ; (5) Kenza face, Zakaria debout ; (6) gardiens, un par un, feuille de référence d'abord.

### 1.10 Accessibilité (enfant de 5 ans)

- **Silhouette lisible** : chaque personnage doit être reconnaissable en silhouette noire unie à 64 px de haut (test fait par Claude). Pas de détails fins indispensables ; aucun trait plus fin que 4 px sur la toile maîtresse.
- **Contraste** : contour ou bord du personnage contrasté avec le fond (rapport ≥ 3:1 avec les couleurs dominantes de fond de la direction, critère WCAG pour éléments non textuels). En direction 3 (fonds violets sombres), contour encre obligatoire ; en direction 1 (fonds pastel), contour coloré plus sombre que le remplissage.
- **Expressions franches** : grands yeux, bouches simples, émotions lisibles d'un coup d'œil. Pas d'expression ambiguë ou triste ; « encouragement » = sourire + clin d'œil, jamais une moue.
- **Rien d'effrayant** : pas de dents pointues (Pistache a des dents rondes ou aucune), pas d'yeux rouges, pas d'ombre menaçante, pas de griffes.
- **Couleur jamais seule porteuse de sens** : un personnage ne se distingue pas d'un autre seulement par la couleur (forme et silhouette différentes).
- **Éléments tactiles** : quand un personnage est touchable (Luna qui répète la consigne, gardien qui parle), la zone tactile Flutter fait au moins 64×64 dp ; les images ne contiennent pas de bouton dessiné (les boutons sont dans l'interface Flutter).
- **Animations réduites** : chaque pose doit être lisible immobile (le réglage existant coupe les mouvements).

### 1.11 Structure d'un prompt

```
[BLOC DE STYLE de la direction choisie — partie 2, recopié tel quel]
[ADN du personnage — recopié tel quel]
Demande : [feuille de référence | pose entière | pièce à isoler].
Pose / pièce : [description précise, d'après la fiche].
Contraintes : image [1024×1536 | 1536×1024 | 1024×1024], fond transparent réel (pas de damier),
personnage seul, sans décor, sans ombre au sol, sans texte ni lettre ni chiffre,
lumière en haut à gauche, 3/4 tourné vers la droite, marge vide de 64 px sur chaque bord,
pieds à 90 % de la hauteur. Joindre la feuille de référence validée.
```

---

## Partie 2 — Blocs de style par direction

Établis d'après les planches `11_planche_design_system.png` et `planche_ecrans_*.jpg` de `/mnt/project-files/maquettes-v1.1/`. Coller **un seul** bloc, celui de la direction retenue, en tête de chaque prompt.

### Direction 1 — « Royaume enchanté 2,5D »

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

### Direction 2 — « Livre de contes »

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

### Direction 3 — « Aventure cartoon premium »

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

### Ce qui ne change pas d'une direction à l'autre

ADN des personnages (traits, tenues, rôle), nombre et noms des fichiers, tailles de toile, lumière haut-gauche, fond transparent, absence de texte, découpe en calques. Seuls changent le rendu, les proportions (têtes de haut), la palette et le contour, via le bloc de style.
