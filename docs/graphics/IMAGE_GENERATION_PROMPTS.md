# Prompts de génération d'images (ChatGPT) — V1.1

Pour : Marwen (envoi des prompts à ChatGPT, validation), Claude (vérification et intégration). Direction retenue : **« Aventure féerique premium »** (`ART_DIRECTION_REQUIREMENTS.md` § 0).
Chaque prompt indique les identifiants de `ASSETS_INVENTORY.csv` qu'il produit. Toutes les ressources à produire de l'inventaire sont couvertes (contrôlé par `tools/build_manifest.py`).

## Mode d'emploi

**Textes déjà insérés** : chaque prompt contient le bloc de style définitif (`ART_DIRECTION_REQUIREMENTS.md` § 0.2) et, pour un personnage, sa description définitive (§ 1.8, fiches A à D), recopiés mot pour mot : ne pas les reformuler. Seuls restent à remplacer :

- `[SUJET]` : la dernière colonne du tableau qui suit le prompt (une image par ligne), ou la ligne « — Pour … » correspondante ;
- `[N]` (lot 01 seulement, prompts 01.02 et 01.06) : le numéro de la proposition de visage choisie par Marwen ;
- `[DESCRIPTION_REINE]` : pas encore figée, le rôle de la Reine est une décision ouverte (`README.md`). Écrire sa description dans `ART_DIRECTION_REQUIREMENTS.md` (fiche D) avant le lot 12.

**Images à joindre** : à **chaque** prompt de personnage, joindre dans ChatGPT les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage ; pour un calque, aussi l'image de pose validée). Pour les propositions de visage et les turnarounds du lot 01 seulement, joindre les illustrations du pack de Marwen indiquées. Pour les décors, icônes, objets et interface : la planche de style ou l'image validée indiquée dans le prompt.

**Ordre** : commencer par le **lot 01 « Validation des personnages »** (visages stylisés, fiches de référence officielles de Kenza, Zakaria et Luna, première découpe test), avec sa procédure de validation ; rien d'autre n'est lancé avant sa validation finale. Puis suivre les lots dans l'ordre (lot 02 → lot 13) ; dans un lot, toujours (1) la feuille de référence ou la planche de style, validée par Marwen ; (2) l'image de pose entière ou la composition de décor, validée ; (3) les calques, plans ou objets un par un. Une conversation ChatGPT par famille (Luna, Kenza, Zakaria, chaque gardien, icônes, objets, interface, chaque monde, château, thèmes).

**Images de référence et photos** : les illustrations du pack de Marwen et les photos ne vont **jamais** dans le dépôt, ni dans ce document, ni dans une note : elles restent hors dépôt dans `/mnt/project-files/graphics-references/pack_parent/` et sont jointes directement dans ChatGPT. Les photos ne sont plus nécessaires (le pack fixe l'apparence) ; si une ressemblance se perd, les rejoindre avec la phrase « Utilise la photo jointe seulement pour la couleur des cheveux, la coiffure, le teint et le sourire. Ne reproduis pas le visage photographique : garde le visage stylisé de la feuille de référence. » Après le lot 01, les images s'appuient sur les fiches de référence stylisées, jamais sur une photo ni sur une illustration quasi réaliste.

**Vérifier avant de livrer** (chaque image) :

1. Taille exacte : 1024×1024, 1536×1024 ou 1024×1536 comme indiqué (pas de capture d'écran : télécharger l'original PNG).
2. Fond : transparent réel quand c'est demandé (ouvrir l'image sur un fond sombre : aucun damier gris et blanc, aucun fond clair incrusté, aucun halo clair autour du sujet).
3. Marge : rien ne touche le bord (64 px vides) ; personnage entier, oreilles, diadème et queue comprises.
4. Aucun texte, aucune lettre, aucun chiffre, aucun prénom, même décoratif.
5. Visage stylisé conforme à la feuille de référence (jamais photographique) ; lumière en haut à gauche ; même rendu, mêmes matières et mêmes couleurs que la référence validée.
6. Calques : posés sur l'image de pose à 50 % d'opacité dans une visionneuse, ils tombent à leur place (Claude refait ce contrôle à 4 px près).

**Livrer à Claude** : déposer les PNG dans `/mnt/project-files/graphics-inbox/lot_NN_AAAAMMJJ/` (NN = numéro du lot), nommés **exactement** comme la colonne « Fichier à livrer » (`fichier` de l'inventaire), sans sous-dossier, sauf les images de pose dans `poses/` et les compositions de décor dans `compositions/`. Les feuilles de référence et planches de style validées vont dans `/mnt/project-files/graphics-references/feuilles/` (hors dépôt, jamais dans git). Facultatif : `notes.txt` (images refaites, remarques). Une image refaite garde le même nom. Claude lance ensuite `tools/graphics/check_assets.py` (plan § 10) et renvoie un rapport et une planche contact.

**Si ChatGPT** dessine un damier, refuse la transparence, ajoute un prénom ou décale une pièce : répondre « Le fond doit être réellement transparent (canal alpha), sans damier ni fond incrusté », « Retire tout texte et tout prénom » ou « Reprends l'image jointe au pixel près, même position » et redemander ; ne jamais retoucher à la main les proportions.

## Lot 01 — Validation des personnages (avant toute autre image)

**Contenu** : uniquement ce qu'il faut pour valider Kenza, Zakaria et Luna (54 ressources) : propositions de visage stylisé (Kenza, Zakaria), fiches de référence officielles des trois personnages (turnaround, planche d'expressions, planche bouches + yeux : `ART_DIRECTION_REQUIREMENTS.md` partie 2), poses 3/4 de Luna et de Kenza, puis une **première découpe test en calques** de ces deux poses (21 calques de Luna, 20 de Kenza) pour valider la méthode d'animation sur appareil. Rien d'autre n'est lancé avant la validation finale de ce lot.

**Où ranger** : les propositions et les fiches validées dans `/mnt/project-files/graphics-references/feuilles/` (hors dépôt, jamais dans git, jamais embarquées) ; les poses dans `/mnt/project-files/graphics-inbox/lot_01_AAAAMMJJ/poses/` ; les calques test dans `/mnt/project-files/graphics-inbox/lot_01_AAAAMMJJ/` (même dossier que tout lot). Une conversation ChatGPT par personnage : « Kenza », « Zakaria », « Luna ».

**Images du parent** : le pack (`kenza_chibi.png`, `kenza_zakaria_luna.png`) reste hors dépôt dans `/mnt/project-files/graphics-references/pack_parent/01_Illustrations/` ; Marwen le joint directement dans ChatGPT quand le prompt le demande. Ne jamais déposer une image du pack ni une photo dans le dépôt.

### Procédure de validation

Chaque étape attend la validation de Marwen avant la suivante (« V » = point de validation). Claude contrôle les critères mesurables dès la livraison et renvoie un rapport ; Marwen juge la ressemblance et le style.

| Étape | Prompts | Validation |
|---|---|---|
| 1. Visage de Kenza | 01.01 | **V1** : Marwen choisit la proposition 1, 2 ou 3 (ou demande une retouche) |
| 2. Fiches de Kenza | 01.02, 01.03, 01.04 | **V2** : critères T, E, B ci-dessous ; la fiche fait foi pour toute la suite |
| 3. Visage puis fiches de Zakaria | 01.05 → choix → 01.06, 01.07, 01.08 | **V3** (choix du visage), **V4** (fiches) : même style que Kenza |
| 4. Fiches de Luna | 01.09, 01.10, 01.11 | **V5** : identité de la scène de groupe conservée |
| 5. Poses 3/4 | 01.12 (Luna), 01.14 (Kenza) | **V6** : critères P |
| 6. Découpe test | 01.13.xx (Luna), 01.15.xx (Kenza) | critères L, contrôlés par Claude au fur et à mesure |
| 7. Essai sur appareil (Claude) | — | montage des deux rigs dans Flutter (plan § 5.7), clips respiration, clignement, parole sur une vraie réplique, joie, marche ; captures vidéo sur Android d'entrée de gamme et sur le Web ; décision « yeux et bouches séparés » ou « têtes entières » ; poids mesuré. **V7** : Marwen valide la méthode → lancement du lot 02 |

> **Tolérance réelle (à lire avant de juger une image).** ChatGPT ne place pas un personnage au pixel près. Les positions, hauteurs et marges chiffrées ci-dessous sont des **cibles** : Claude recentre, remet à l'échelle et réaligne automatiquement chaque image livrée (script de lot) avant tout contrôle de position. Une image n'est refusée que pour ce qu'un script ne peut pas corriger : style, ressemblance, couleurs, cohérence entre vues, texte incrusté, fond non transparent, partie du personnage coupée par le bord, calque qui ne se superpose pas à la pose même après recalage.

**Critères communs (toutes les images du lot, vérifiés par Claude)** :

- C1 Taille exacte indiquée (1536×1024 ou 1024×1536), PNG original téléchargé (pas de capture d'écran).
- C2 PNG RGBA, les quatre coins à alpha 0 (pour une fiche, fond blanc uni toléré) ; aucun damier dessiné, aucun fond incrusté semi-transparent.
- C3 Marge : la boîte englobante des pixels d'alpha > 8 reste à au moins 64 px de chaque bord.
- C4 Aucun texte, chiffre, numéro, prénom, étiquette (contrôle visuel de Claude et de Marwen).
- C5 Visage stylisé (jamais photographique), lumière en haut à gauche, ombres violet nuit, pas d'ombre au sol, pas de halo clair sur fond sombre.
- C6 Couleurs : robe de Kenza à ΔE ≤ 8 du Rose royal `#F49AC2`, or à ΔE ≤ 8 de `#FFC94A`, crinière de Luna rose et lavande de la palette, tunique de Zakaria bleu roi ; mêmes couleurs dans toutes les cases (écart ΔE ≤ 5 entre deux vues d'une même zone).

**Critères par type de fiche** :

| Code | Type | Critères d'acceptation (vérifiables) |
|---|---|---|
| V | Propositions de visage | 3 têtes et épaules de 3/4 vers la droite, centres à x = 288, 768, 1 248 (± 40 px), séparées d'au moins 64 px ; même coiffure, même teint, même tenue dans les trois ; gradation visible de 1 (proche de l'illustration) à 3 (plus stylisée) ; yeux ≥ 18 % de la hauteur de la tête ; Marwen reconnaît l'enfant dans au moins une proposition. |
| T | Turnaround | 4 vues dans l'ordre face, 3/4, profil, dos, centrées sur les colonnes indiquées (± 24 px) ; pieds (ou sabots) de chaque vue sur y = 960 (± 4 px) ; hauteur de chaque vue égale à la valeur demandée (± 2 %) ; proportions de la partie 2 respectées : Kenza 3,5 têtes (± 0,15), Zakaria 4 têtes (± 0,15), tête de Luna 45 % (± 3 points) de la hauteur sans corne ; ligne des yeux à la position indiquée (± 2 % de la tête) ; détails identiques d'une vue à l'autre (diadème, boucles d'oreilles, blason sur l'épaule droite, fleur à l'oreille de Luna, collier) ; profil et dos cohérents avec la face (volume des cheveux, nœud du dos, cape, queue). |
| E | Planche d'expressions | nombre de têtes demandé, dans l'ordre, centrées sur la grille (± 24 px) ; toutes les têtes à la même hauteur (± 2 %) et au même angle de 3/4 ; chaque expression reconnaissable sans légende à 128 px de haut (test de Claude : planche réduite, Marwen nomme chaque expression) ; aucune expression triste, fâchée ou effrayée ; visage identique à la fiche turnaround validée. |
| B | Planche bouches + yeux | cases dans l'ordre de la liste, grille 5 × 3 (± 24 px) ; **en dehors de la zone de la bouche ou des yeux, la tête est identique d'une case à l'autre** (Claude superpose les cases : moins de 3 % de pixels différents hors de ces zones) ; les cinq bouches de parole (fermée, M, E/I, A, O/U) se distinguent à 64 px de haut de tête ; les trois états de clignement (ouverts, mi-clos, fermés) s'enchaînent sans changer la forme de l'œil. |
| P | Pose 3/4 | toile et position exactes (Kenza : 1 080 px de haut, pieds à y = 1 380 ; Luna : 800 px, sabots à y = 920 ; ± 4 px) ; centrée horizontalement (± 16 px) ; identique à la vue 3/4 du turnaround validé ; yeux ouverts, bouche fermée souriante ; bras ou pattes bien détachés du corps (au moins 12 px d'écart visible) pour faciliter la découpe. |
| L | Calque de la découpe test | même toile que la pose, rien recadré ; superposé à la pose à 50 %, il tombe à sa place à 4 px près ; la partie cachée est complétée (au moins 10 % de la longueur de la pièce) ; aucun pixel d'une autre pièce ; tous les calques empilés dans l'ordre Z reconstituent la pose (écart moyen ≤ 6 niveaux sur 255 hors des zones complétées) ; rotation de ±15° autour du pivot indiqué sans trou visible ; yeux et bouches : raccord de teinte invisible à 100 % sur la tête. |

**En cas d'échec** : redemander l'image avec la phrase de correction du mode d'emploi ; au bout de trois essais sur un même calque, Claude le découpe lui-même dans la pose (méthode de secours, à noter dans `notes.txt`).

### Kenza (conversation « Kenza »)

#### 01.01 — Kenza : trois propositions de visage stylisé

Produit : `references/kenza_visage_propositions`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : l'illustration kenza_chibi.png du pack de Marwen (référence principale).
Demande : étude de stylisation du visage (fiche de référence, non destinée à l'application).
Garde de l'image jointe : la coiffure, la couleur et la texture des cheveux, le teint, la forme du grand sourire qui montre les dents du
haut, le diadème, les boucles d'oreilles cœur et le haut de la robe. Change uniquement le rendu du visage : remplace le rendu quasi
photographique par un visage de personnage chibi de film d'animation 3D stylisé premium (très grands yeux brun foncé expressifs à deux
reflets, nez minuscule, bouche simple, peau lisse), simplifié mais ressemblant : on doit reconnaître l'enfant.
Composition : image paysage 1536×1024 ; trois propositions de tête et d'épaules de 3/4 tournées vers la droite, côte à côte, centrées à
x = 288, 768 et 1248 px, à mi-hauteur, même taille (tête d'environ 420 px de haut), bien séparées ; de gauche à droite, de la plus proche
de l'illustration (1) à la plus stylisée (3).
Expression : grand sourire joyeux. Vue : 3/4 vers la droite, à hauteur des yeux. Éclairage : principal chaud en haut à gauche.
CONTRAINTES : image de 1536×1024 px exactement (taille native). Marge vide de 64 px sur chaque bord. Aucun numéro sous les têtes.
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
Fond transparent réel de préférence ; un fond blanc uni est accepté pour cette fiche de référence seulement (elle n'est jamais embarquée). Aucun repère, aucune grille, aucun trait de construction dessiné.
À ÉVITER : texte, lettres, chiffres, numéros de case, étiquettes, prénoms, cartouches, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure, visage photoréaliste ou peau texturée, expression triste, fâchée ou effrayée, personnage qui change d'une case à l'autre (coiffure, couleur, tenue, taille de la tête), détails plus fins que 4 px.
```

#### 01.02 — Kenza : fiche turnaround (face, 3/4, profil, dos)

Produit : `references/kenza_turnaround`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : la proposition de visage choisie par Marwen (image 01.01, en indiquant « la proposition [N] ») et l'illustration kenza_chibi.png.
Demande : fiche turnaround officielle de Kenza (référence de personnage, non destinée à l'application).
Visage : exactement celui de la proposition [N]. Proportions : chibi, 3,5 têtes de haut (une tête = du sommet des cheveux au menton) ;
ligne des yeux à 53 % de la hauteur de la tête ; épaules étroites (0,75 tête) ; taille à 46 % de la hauteur ; jupe en cloche jusqu'aux
chevilles ; les poignets arrivent à la taille.
Composition : image paysage 1536×1024 ; quatre vues en pied de Kenza, de gauche à droite : FACE, 3/4 tournée vers la droite, PROFIL tourné
vers la droite, DOS ; centrées à x = 240, 592, 944 et 1296 px ; les quatre exactement à la même hauteur (600 px du sommet des cheveux à la
plante des pieds, diadème en plus) et les pieds sur la même ligne horizontale à 960 px du haut ; aucune vue ne déborde de sa colonne de
352 px.
Pose : debout, droite, bras le long du corps, mains ouvertes, pieds joints, expression neutre souriante (yeux ouverts, bouche fermée
souriante). Dans la vue de dos : demi-queue et mèches du dos, nœud de la ceinture, fermeture du corsage. Mêmes couleurs, même diadème,
mêmes boucles d'oreilles, même collier dans les quatre vues.
Éclairage : identique pour les quatre vues, principal en haut à gauche. Pas d'ombre au sol.
CONTRAINTES : image de 1536×1024 px exactement (taille native, sans agrandissement). Marge vide de 64 px sur chaque bord.
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
Fond transparent réel de préférence ; un fond blanc uni est accepté pour cette fiche de référence seulement (elle n'est jamais embarquée). Aucun repère, aucune grille, aucun trait de construction dessiné.
À ÉVITER : texte, lettres, chiffres, numéros de case, étiquettes, prénoms, cartouches, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure, visage photoréaliste ou peau texturée, expression triste, fâchée ou effrayée, personnage qui change d'une case à l'autre (coiffure, couleur, tenue, taille de la tête), détails plus fins que 4 px.
```

#### 01.03 — Kenza : planche d'expressions

Produit : `references/kenza_expressions`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : la fiche turnaround de Kenza validée (01.02).
Demande : planche d'expressions officielle de Kenza (référence, non destinée à l'application).
Composition : image paysage 1536×1024 ; neuf têtes de Kenza de 3/4 tournées vers la droite, avec le haut du cou, même taille (environ
200 px du sommet des cheveux au menton), même angle, même coiffure, même diadème ; rangée du haut centrée à y = 288 (cinq têtes à
x = 205, 486, 768, 1050, 1331), rangée du bas centrée à y = 736 (quatre têtes à x = 205, 486, 768, 1050).
Ordre des expressions : 1 neutre (yeux ouverts, bouche fermée souriante) ; 2 sourire (grand sourire qui montre les dents du haut, comme la
référence) ; 3 joie (yeux en arcs fermés, sourire ouvert) ; 4 rire (yeux en arcs, bouche grande ouverte, tête légèrement renversée) ;
5 surprise joyeuse (yeux grands et ronds, sourcils levés, bouche en petit o) ; 6 réflexion (regard levé vers le haut, petite moue sur le
côté) ; 7 tendresse et encouragement (yeux mi-clos, sourire doux) ; 8 fatigue (yeux mi-clos, petit bâillement) ; 9 sommeil (yeux fermés
en courbes douces, sourire paisible).
Éclairage identique pour toutes les têtes, principal en haut à gauche.
CONTRAINTES : image de 1536×1024 px exactement. Marge vide de 64 px sur chaque bord. Aucune légende.
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
Fond transparent réel de préférence ; un fond blanc uni est accepté pour cette fiche de référence seulement (elle n'est jamais embarquée). Aucun repère, aucune grille, aucun trait de construction dessiné.
À ÉVITER : texte, lettres, chiffres, numéros de case, étiquettes, prénoms, cartouches, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure, visage photoréaliste ou peau texturée, expression triste, fâchée ou effrayée, personnage qui change d'une case à l'autre (coiffure, couleur, tenue, taille de la tête), détails plus fins que 4 px.
```

#### 01.04 — Kenza : planche bouches + yeux (parole et clignement)

Produit : `references/kenza_bouches_yeux`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : la fiche turnaround et la planche d'expressions de Kenza validées.
Demande : planche bouches + yeux officielle de Kenza (référence, non destinée à l'application), pour l'animation de la parole et du
clignement.
Composition : image paysage 1536×1024 ; la MÊME tête de Kenza de 3/4 vers la droite (environ 200 px de haut), répétée 15 fois sur une
grille de 5 colonnes (x = 205, 486, 768, 1050, 1331) et 3 rangées (y = 213, 512, 811). La tête, les cheveux, le diadème, l'angle et la
lumière sont identiques au pixel près dans toutes les cases ; seule la bouche ou seuls les yeux changent.
Cases 1 à 8, yeux ouverts, bouches : 1 fermée souriante ; 2 A, bien ouverte ; 3 O/U, arrondie ; 4 E/I, entrouverte et étirée, dents du
haut visibles ; 5 M/B/P, lèvres serrées ; 6 rire, grande ouverte ; 7 petite moue de réflexion ; 8 bâillement ovale.
Cases 9 à 15, bouche fermée souriante, yeux : 9 ouverts ; 10 mi-clos (paupières à moitié baissées) ; 11 fermés en courbes douces ;
12 joie, en arcs ; 13 surpris, grands ronds ; 14 regard vers le haut ; 15 regard vers le bas.
Les bouches restent petites et simples (style chibi), dans la même zone du visage ; les yeux gardent la même forme et la même taille de
l'état ouvert à l'état fermé.
CONTRAINTES : image de 1536×1024 px exactement. Marge vide de 64 px sur chaque bord. Aucune légende ni numéro.
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
Fond transparent réel de préférence ; un fond blanc uni est accepté pour cette fiche de référence seulement (elle n'est jamais embarquée). Aucun repère, aucune grille, aucun trait de construction dessiné.
À ÉVITER : texte, lettres, chiffres, numéros de case, étiquettes, prénoms, cartouches, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure, visage photoréaliste ou peau texturée, expression triste, fâchée ou effrayée, personnage qui change d'une case à l'autre (coiffure, couleur, tenue, taille de la tête), détails plus fins que 4 px.
```

### Zakaria (conversation « Zakaria »)

#### 01.05 — Zakaria : trois propositions de visage stylisé

Produit : `references/zakaria_visage_propositions`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Zakaria, grand frère de Kenza, garçon de 11 ans nettement plus grand que sa sœur de 5 ans (environ 4 têtes de haut, silhouette plus élancée), en 3D stylisée, même famille de visage stylisé que Kenza : grands yeux brun foncé à deux reflets, sourcils bruns droits, petit nez, sourire calme et bienveillant bouche fermée, joues légèrement rosées ; teint doré clair comme sa sœur ; cheveux brun foncé courts et épais, un peu en bataille sur le dessus, petite mèche sur le front, côtés courts ; lunettes à fine monture transparente gris clair, verres sans reflet qui laissent bien voir les yeux ; tenue de prince : tunique bleu roi satinée à col montant crème, passepoils et broderies de feuillages dorés sur la poitrine, fermoir doré à pierre bleue au col, manches crème à brassards bleu roi bordés d'or, ceinture de cuir brun à grande boucle dorée carrée, pantalon bleu roi à bandes dorées, bottines brunes ; cape bleu roi doublée de violet prune, bordée d'un galon doré, attachée aux deux épaules ; blason en écu bleu bordé d'or orné d'une petite couronne dorée sur l'épaule ; pas de couronne sur la tête.
Joindre : la scène de groupe kenza_zakaria_luna.png du pack de Marwen et la fiche turnaround de Kenza validée (01.02).
Demande : étude de stylisation du visage (fiche de référence, non destinée à l'application). Dans la scène jointe, ne prends que le grand
garçon à lunettes à gauche ; ignore la fillette, la licorne, le décor et les cartouches de prénom.
Garde : sa coiffure, la couleur de ses cheveux, son teint, son sourire calme, ses lunettes à fine monture transparente, le col et la
tunique. Donne-lui exactement le même style que la Kenza de la fiche jointe (même rendu 3D stylisé premium, même forme d'yeux, même peau
lisse), simplifié mais ressemblant.
Composition : image paysage 1536×1024 ; trois propositions de tête et d'épaules de 3/4 tournées vers la droite, centrées à x = 288, 768 et
1248 px, même taille (tête d'environ 420 px de haut), bien séparées ; de gauche à droite, de la plus proche de la scène de groupe (1) à la
plus stylisée (3).
Expression : sourire calme et bienveillant. Éclairage : principal chaud en haut à gauche ; verres des lunettes sans reflet.
CONTRAINTES : image de 1536×1024 px exactement. Marge vide de 64 px sur chaque bord. Aucun prénom, aucun cartouche, aucun numéro.
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
Fond transparent réel de préférence ; un fond blanc uni est accepté pour cette fiche de référence seulement (elle n'est jamais embarquée). Aucun repère, aucune grille, aucun trait de construction dessiné.
À ÉVITER : texte, lettres, chiffres, numéros de case, étiquettes, prénoms, cartouches, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure, visage photoréaliste ou peau texturée, expression triste, fâchée ou effrayée, personnage qui change d'une case à l'autre (coiffure, couleur, tenue, taille de la tête), détails plus fins que 4 px.
```

#### 01.06 — Zakaria : fiche turnaround (face, 3/4, profil, dos)

Produit : `references/zakaria_turnaround`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Zakaria, grand frère de Kenza, garçon de 11 ans nettement plus grand que sa sœur de 5 ans (environ 4 têtes de haut, silhouette plus élancée), en 3D stylisée, même famille de visage stylisé que Kenza : grands yeux brun foncé à deux reflets, sourcils bruns droits, petit nez, sourire calme et bienveillant bouche fermée, joues légèrement rosées ; teint doré clair comme sa sœur ; cheveux brun foncé courts et épais, un peu en bataille sur le dessus, petite mèche sur le front, côtés courts ; lunettes à fine monture transparente gris clair, verres sans reflet qui laissent bien voir les yeux ; tenue de prince : tunique bleu roi satinée à col montant crème, passepoils et broderies de feuillages dorés sur la poitrine, fermoir doré à pierre bleue au col, manches crème à brassards bleu roi bordés d'or, ceinture de cuir brun à grande boucle dorée carrée, pantalon bleu roi à bandes dorées, bottines brunes ; cape bleu roi doublée de violet prune, bordée d'un galon doré, attachée aux deux épaules ; blason en écu bleu bordé d'or orné d'une petite couronne dorée sur l'épaule ; pas de couronne sur la tête.
Joindre : la proposition de visage choisie par Marwen (image 01.05, « la proposition [N] »), la fiche turnaround de Kenza validée et la
scène de groupe kenza_zakaria_luna.png (pour la tenue).
Demande : fiche turnaround officielle de Zakaria (référence, non destinée à l'application), exactement dans le même style que celle de Kenza.
Visage : exactement celui de la proposition [N]. Proportions : 4 têtes de haut (une tête = du sommet des cheveux au menton), silhouette
plus élancée que Kenza, épaules de 1 tête ; ligne des yeux et des lunettes à 52 % de la hauteur de la tête ; jambes de 1,5 tête.
Composition : image paysage 1536×1024 ; quatre vues en pied, de gauche à droite : FACE, 3/4 tourné vers la droite, PROFIL tourné vers la
droite, DOS (cape entière avec son galon doré) ; centrées à x = 240, 592, 944 et 1296 px ; les quatre exactement à la même hauteur (840 px
du sommet des cheveux à la semelle) et les pieds sur la même ligne horizontale à 960 px du haut ; aucune vue ne déborde de sa colonne de
352 px.
Pose : debout, droit, bras le long du corps (pas croisés), sourire calme, lunettes. Le blason à couronne est sur son épaule droite dans
toutes les vues où elle est visible.
Éclairage : identique pour les quatre vues, principal en haut à gauche. Pas d'ombre au sol.
CONTRAINTES : image de 1536×1024 px exactement. Marge vide de 64 px sur chaque bord. Aucun prénom, aucun cartouche.
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
Fond transparent réel de préférence ; un fond blanc uni est accepté pour cette fiche de référence seulement (elle n'est jamais embarquée). Aucun repère, aucune grille, aucun trait de construction dessiné.
À ÉVITER : texte, lettres, chiffres, numéros de case, étiquettes, prénoms, cartouches, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure, visage photoréaliste ou peau texturée, expression triste, fâchée ou effrayée, personnage qui change d'une case à l'autre (coiffure, couleur, tenue, taille de la tête), détails plus fins que 4 px.
```

#### 01.07 — Zakaria : planche d'expressions

Produit : `references/zakaria_expressions`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Zakaria, grand frère de Kenza, garçon de 11 ans nettement plus grand que sa sœur de 5 ans (environ 4 têtes de haut, silhouette plus élancée), en 3D stylisée, même famille de visage stylisé que Kenza : grands yeux brun foncé à deux reflets, sourcils bruns droits, petit nez, sourire calme et bienveillant bouche fermée, joues légèrement rosées ; teint doré clair comme sa sœur ; cheveux brun foncé courts et épais, un peu en bataille sur le dessus, petite mèche sur le front, côtés courts ; lunettes à fine monture transparente gris clair, verres sans reflet qui laissent bien voir les yeux ; tenue de prince : tunique bleu roi satinée à col montant crème, passepoils et broderies de feuillages dorés sur la poitrine, fermoir doré à pierre bleue au col, manches crème à brassards bleu roi bordés d'or, ceinture de cuir brun à grande boucle dorée carrée, pantalon bleu roi à bandes dorées, bottines brunes ; cape bleu roi doublée de violet prune, bordée d'un galon doré, attachée aux deux épaules ; blason en écu bleu bordé d'or orné d'une petite couronne dorée sur l'épaule ; pas de couronne sur la tête.
Joindre : la fiche turnaround de Zakaria validée (01.06).
Demande : planche d'expressions officielle de Zakaria (référence, non destinée à l'application).
Composition : image paysage 1536×1024 ; neuf têtes de 3/4 tournées vers la droite avec le haut du cou et le col, même taille (environ
210 px du sommet des cheveux au menton), mêmes lunettes ; rangée du haut à y = 288 (x = 205, 486, 768, 1050, 1331), rangée du bas à
y = 736 (x = 205, 486, 768, 1050).
Ordre : 1 neutre (yeux ouverts, bouche fermée) ; 2 sourire (sourire plus large qui montre un peu les dents) ; 3 joie (yeux en arcs, sourire) ;
4 rire (yeux en arcs, grand rire) ; 5 surprise joyeuse (sourcils levés, bouche en o) ; 6 réflexion (regard vers le haut, bouche fermée) ;
7 encouragement (clin d'œil, sourire) ; 8 fatigue (yeux mi-clos, petit bâillement) ; 9 sommeil (yeux fermés, sourire paisible, lunettes un
peu de travers).
Éclairage identique pour toutes les têtes. Les lunettes gardent exactement la même forme dans toutes les têtes.
CONTRAINTES : image de 1536×1024 px exactement. Marge vide de 64 px sur chaque bord. Aucune légende.
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
Fond transparent réel de préférence ; un fond blanc uni est accepté pour cette fiche de référence seulement (elle n'est jamais embarquée). Aucun repère, aucune grille, aucun trait de construction dessiné.
À ÉVITER : texte, lettres, chiffres, numéros de case, étiquettes, prénoms, cartouches, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure, visage photoréaliste ou peau texturée, expression triste, fâchée ou effrayée, personnage qui change d'une case à l'autre (coiffure, couleur, tenue, taille de la tête), détails plus fins que 4 px.
```

#### 01.08 — Zakaria : planche bouches + yeux

Produit : `references/zakaria_bouches_yeux`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Zakaria, grand frère de Kenza, garçon de 11 ans nettement plus grand que sa sœur de 5 ans (environ 4 têtes de haut, silhouette plus élancée), en 3D stylisée, même famille de visage stylisé que Kenza : grands yeux brun foncé à deux reflets, sourcils bruns droits, petit nez, sourire calme et bienveillant bouche fermée, joues légèrement rosées ; teint doré clair comme sa sœur ; cheveux brun foncé courts et épais, un peu en bataille sur le dessus, petite mèche sur le front, côtés courts ; lunettes à fine monture transparente gris clair, verres sans reflet qui laissent bien voir les yeux ; tenue de prince : tunique bleu roi satinée à col montant crème, passepoils et broderies de feuillages dorés sur la poitrine, fermoir doré à pierre bleue au col, manches crème à brassards bleu roi bordés d'or, ceinture de cuir brun à grande boucle dorée carrée, pantalon bleu roi à bandes dorées, bottines brunes ; cape bleu roi doublée de violet prune, bordée d'un galon doré, attachée aux deux épaules ; blason en écu bleu bordé d'or orné d'une petite couronne dorée sur l'épaule ; pas de couronne sur la tête.
Joindre : la fiche turnaround et la planche d'expressions de Zakaria validées.
Demande : planche bouches + yeux officielle de Zakaria (référence, non destinée à l'application).
Composition : image paysage 1536×1024 ; la MÊME tête de 3/4 vers la droite (environ 210 px de haut), répétée 12 fois sur une grille de
5 colonnes (x = 205, 486, 768, 1050, 1331) et 3 rangées (y = 213, 512, 811), dans l'ordre de lecture ; tête, cheveux, lunettes, angle et
lumière identiques au pixel près ; seule la bouche ou seuls les yeux changent.
Cases 1 à 6, yeux ouverts, bouches : 1 fermée, sourire calme ; 2 A, ouverte ; 3 O/U, arrondie ; 4 E/I, entrouverte et étirée ; 5 M/B/P,
lèvres serrées ; 6 rire.
Cases 7 à 12, bouche fermée, yeux : 7 ouverts ; 8 mi-clos ; 9 fermés ; 10 joie, en arcs ; 11 surpris ; 12 clin d'œil (œil du premier plan
fermé). Les lunettes restent identiques et laissent voir les yeux dans toutes les cases.
CONTRAINTES : image de 1536×1024 px exactement. Marge vide de 64 px sur chaque bord. Aucune légende ni numéro.
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
Fond transparent réel de préférence ; un fond blanc uni est accepté pour cette fiche de référence seulement (elle n'est jamais embarquée). Aucun repère, aucune grille, aucun trait de construction dessiné.
À ÉVITER : texte, lettres, chiffres, numéros de case, étiquettes, prénoms, cartouches, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure, visage photoréaliste ou peau texturée, expression triste, fâchée ou effrayée, personnage qui change d'une case à l'autre (coiffure, couleur, tenue, taille de la tête), détails plus fins que 4 px.
```

### Luna (conversation « Luna »)

#### 01.09 — Luna : fiche turnaround (face, 3/4, profil, dos)

Produit : `references/luna_turnaround`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : la scène de groupe kenza_zakaria_luna.png du pack de Marwen (n'en prendre que la licorne : ignorer les enfants, le décor et les
cartouches de prénom) et la fiche turnaround de Kenza validée (même rendu).
Demande : fiche turnaround officielle de Luna (référence, non destinée à l'application). Luna garde exactement l'identité de la licorne
de la scène jointe.
Proportions : tête égale à 45 % de la hauteur sans la corne ; corne dorée de 17 % de la hauteur totale ; pattes courtes et rondes
(25 % de la hauteur) ; corps rond ; pas d'ailes.
Composition : image paysage 1536×1024 ; quatre vues debout, de gauche à droite : FACE (centrée à x = 172), 3/4 tournée vers la droite
(x = 514), PROFIL tourné vers la droite (x = 974), DOS (x = 1346) ; les quatre exactement à la même hauteur (390 px des sabots à la pointe
de la corne), sabots sur la même ligne horizontale à 960 px du haut.
Pose : debout, quatre sabots au sol, yeux ouverts, bouche fermée souriante. Vue de dos : queue en boucles, crinière qui tombe sur l'encolure.
Fleur à l'oreille et collier à cœur visibles et identiques dans toutes les vues où ils sont visibles.
Éclairage identique pour les quatre vues, principal en haut à gauche. Pas d'ombre au sol.
CONTRAINTES : image de 1536×1024 px exactement. Marge vide de 64 px sur chaque bord. Aucun prénom, aucun cartouche.
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
Fond transparent réel de préférence ; un fond blanc uni est accepté pour cette fiche de référence seulement (elle n'est jamais embarquée). Aucun repère, aucune grille, aucun trait de construction dessiné.
À ÉVITER : texte, lettres, chiffres, numéros de case, étiquettes, prénoms, cartouches, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure, visage photoréaliste ou peau texturée, expression triste, fâchée ou effrayée, personnage qui change d'une case à l'autre (coiffure, couleur, tenue, taille de la tête), détails plus fins que 4 px.
```

#### 01.10 — Luna : planche d'expressions

Produit : `references/luna_expressions`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : la fiche turnaround de Luna validée (01.09).
Demande : planche d'expressions officielle de Luna (référence, non destinée à l'application).
Composition : image paysage 1536×1024 ; onze têtes de Luna de 3/4 tournées vers la droite, avec la corne, la crinière et le haut de
l'encolure, même taille (environ 170 px du haut de la tête au bas du museau), même angle ; rangée du haut à y = 288 (six têtes à
x = 181, 416, 650, 885, 1120, 1354), rangée du bas à y = 736 (cinq têtes à x = 181, 416, 650, 885, 1120).
Ordre : 1 neutre (yeux ouverts, bouche fermée souriante) ; 2 sourire (bouche ouverte joyeuse, comme la scène jointe) ; 3 joie (yeux en
arcs, bouche ouverte) ; 4 rire (yeux en arcs, grande bouche ouverte, petite langue rose) ; 5 surprise (grands yeux ronds, bouche en o) ;
6 réflexion (regard vers le haut, un sourcil levé) ; 7 encouragement (clin d'œil, sourire) ; 8 fatigue (yeux mi-clos) ; 9 sommeil (yeux
fermés en courbes douces, sourire) ; 10 fierté (yeux mi-clos satisfaits, sourire fermé, menton levé) ; 11 émerveillement (très grands
yeux brillants à reflets en étoile, bouche en o).
Éclairage identique pour toutes les têtes.
CONTRAINTES : image de 1536×1024 px exactement. Marge vide de 64 px sur chaque bord. Aucune légende.
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
Fond transparent réel de préférence ; un fond blanc uni est accepté pour cette fiche de référence seulement (elle n'est jamais embarquée). Aucun repère, aucune grille, aucun trait de construction dessiné.
À ÉVITER : texte, lettres, chiffres, numéros de case, étiquettes, prénoms, cartouches, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure, visage photoréaliste ou peau texturée, expression triste, fâchée ou effrayée, personnage qui change d'une case à l'autre (coiffure, couleur, tenue, taille de la tête), détails plus fins que 4 px.
```

#### 01.11 — Luna : planche bouches + yeux

Produit : `references/luna_bouches_yeux`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : la fiche turnaround et la planche d'expressions de Luna validées.
Demande : planche bouches + yeux officielle de Luna (référence, non destinée à l'application).
Composition : image paysage 1536×1024 ; la MÊME tête de Luna de 3/4 vers la droite (environ 170 px de haut), répétée 14 fois sur une grille
de 5 colonnes (x = 205, 486, 768, 1050, 1331) et 3 rangées (y = 213, 512, 811), dans l'ordre de lecture ; tête, crinière, corne, angle et
lumière identiques au pixel près ; seule la bouche ou seuls les yeux changent.
Cases 1 à 6, yeux ouverts, bouches sur le museau : 1 fermée souriante ; 2 A, grande ouverte ; 3 O/U, en o ; 4 E/I, mi-ouverte ; 5 M/B/P,
lèvres serrées, joues un peu gonflées ; 6 rire, petite langue rose.
Cases 7 à 14, bouche fermée souriante, yeux : 7 ouverts ; 8 mi-clos ; 9 fermés ; 10 joie, en arcs ; 11 réflexion, regard en haut ;
12 écoute, grands ronds ; 13 clin d'œil ; 14 brillants, reflets en étoile.
CONTRAINTES : image de 1536×1024 px exactement. Marge vide de 64 px sur chaque bord. Aucune légende ni numéro.
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
Fond transparent réel de préférence ; un fond blanc uni est accepté pour cette fiche de référence seulement (elle n'est jamais embarquée). Aucun repère, aucune grille, aucun trait de construction dessiné.
À ÉVITER : texte, lettres, chiffres, numéros de case, étiquettes, prénoms, cartouches, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure, visage photoréaliste ou peau texturée, expression triste, fâchée ou effrayée, personnage qui change d'une case à l'autre (coiffure, couleur, tenue, taille de la tête), détails plus fins que 4 px.
```

### Poses 3/4 et première découpe test (Luna, puis Kenza)

Les calques de la découpe test sont de vrais calques du jeu (ils ne seront pas refaits s'ils sont acceptés). Ordre : la pose, puis les pièces isolées (« pièce isolée »), puis les variantes (yeux et bouches). Claude monte les deux rigs dès que les pièces obligatoires sont là (plan § 5.7).

#### 01.12 — Luna : image de pose entière, debout de 3/4

Produit : `references/poses/luna_tq_pose`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : la fiche turnaround et la planche bouches + yeux de Luna validées.
Demande : image de pose entière de référence (servira à découper les calques ; non embarquée).
Pose : Luna debout de 3/4 tournée vers la droite, exactement comme la vue 3/4 de la fiche turnaround ; quatre sabots au sol, les quatre pattes
bien visibles et légèrement écartées (au moins 12 px entre deux pattes), tête légèrement levée, yeux ouverts, bouche fermée souriante,
crinière rose et lavande, queue en boucles bien détachée de la croupe.
Proportions et position : hauteur des sabots à la pointe de la corne 800 px ; sabots à 920 px du haut de l'image ; centrée horizontalement
(centre du corps vers x = 768) ; tête vers x = 860 à 1100 ; base de la queue vers (476, 614) px.
Éclairage : principal chaud en haut à gauche. Pas d'ombre au sol.
CONTRAINTES : image de 1536×1024 px exactement (taille native). PNG à fond transparent réel (canal alpha ; aucun damier). Marge vide de 64 px
sur chaque bord. Aucun texte. Bord net sans halo.
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.13.01 — luna_tq_corps.png — pièce isolée

Produit : `characters/luna/luna_tq_corps`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : (1) l'image de pose validée luna_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1536×1024 px, même position, même échelle, au pixel près. Garde uniquement : Corps de Luna de 3/4 vers la droite sans tête, pattes, crinière ni queue : ventre rond au pelage blanc de peluche, collier doré à pendentif cœur violet au cou, attaches des pattes et du cou complétées.
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : sol (0,500 ; 0,898), soit (768, 920) px.
Parties cachées : complète le haut des quatre pattes, la base du cou sous la tête, la nuque sous la crinière et la croupe sous la queue.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1536×1024 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.13.02 — luna_tq_patte_avant_g.png — pièce isolée

Produit : `characters/luna/luna_tq_patte_avant_g`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : (1) l'image de pose validée luna_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1536×1024 px, même position, même échelle, au pixel près. Garde uniquement : Patte avant gauche (côté du fond) de Luna seule, courte et ronde, sabot doré, haut de la patte complété dans le corps (pivot hanche ou épaule).
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : épaule avant gauche (0,600 ; 0,680), soit (922, 696) px.
Parties cachées : complète le haut de la patte dans le corps sur 10 % de sa longueur.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1536×1024 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.13.03 — luna_tq_patte_avant_d.png — pièce isolée

Produit : `characters/luna/luna_tq_patte_avant_d`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : (1) l'image de pose validée luna_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1536×1024 px, même position, même échelle, au pixel près. Garde uniquement : Patte avant droite (côté du spectateur) de Luna seule, courte et ronde, sabot doré, haut de la patte complété dans le corps (pivot hanche ou épaule).
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : épaule avant droite (0,550 ; 0,700), soit (845, 717) px.
Parties cachées : complète le haut de la patte dans le corps sur 10 % de sa longueur.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1536×1024 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.13.04 — luna_tq_patte_arriere_g.png — pièce isolée

Produit : `characters/luna/luna_tq_patte_arriere_g`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : (1) l'image de pose validée luna_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1536×1024 px, même position, même échelle, au pixel près. Garde uniquement : Patte arrière gauche de Luna seule, courte et ronde, sabot doré, haut de la patte complété dans le corps (pivot hanche ou épaule).
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : hanche arrière gauche (0,400 ; 0,670), soit (614, 686) px.
Parties cachées : complète le haut de la patte dans le corps sur 10 % de sa longueur.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1536×1024 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.13.05 — luna_tq_patte_arriere_d.png — pièce isolée

Produit : `characters/luna/luna_tq_patte_arriere_d`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : (1) l'image de pose validée luna_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1536×1024 px, même position, même échelle, au pixel près. Garde uniquement : Patte arrière droite de Luna seule, courte et ronde, sabot doré, haut de la patte complété dans le corps (pivot hanche ou épaule).
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : hanche arrière droite (0,360 ; 0,690), soit (553, 707) px.
Parties cachées : complète le haut de la patte dans le corps sur 10 % de sa longueur.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1536×1024 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.13.06 — luna_tq_tete.png — pièce isolée

Produit : `characters/luna/luna_tq_tete`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : (1) l'image de pose validée luna_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1536×1024 px, même position, même échelle, au pixel près. Garde uniquement : Tête de Luna sans yeux ni bouche : grosse tête ronde au pelage de peluche blanc, oreilles pointues à intérieur rose, fleur rose à cœur doré à la base d'une oreille, joues roses, museau rond rose pâle, cou complété (pivot à la base du cou).
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : base du cou (0,560 ; 0,550), soit (860, 563) px.
Parties cachées : complète le cou sous la tête sur 10 % et la base de la corne ; la zone des yeux et de la bouche est un pelage lisse uni (sans yeux, sans sourcils, sans bouche), museau et joues roses gardés.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1536×1024 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.13.07 — luna_tq_corne.png — pièce isolée

Produit : `characters/luna/luna_tq_corne`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : (1) l'image de pose validée luna_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1536×1024 px, même position, même échelle, au pixel près. Garde uniquement : Corne dorée torsadée brillante de Luna seule, base complétée sous la crinière.
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : base de la corne (0,625 ; 0,270), soit (960, 276) px.
Parties cachées : complète la base de la corne dans la crinière.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1536×1024 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.13.08 — luna_tq_criniere_arriere_t1.png — pièce isolée

Produit : `characters/luna/luna_tq_criniere_arriere_t1`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : (1) l'image de pose validée luna_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1536×1024 px, même position, même échelle, au pixel près. Garde uniquement : Luna : mèches arrière de la crinière, sur la nuque, seulement les mèches du premier ton (mèches roses), à leur place exacte.
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : nuque (0,530 ; 0,330), soit (814, 338) px.
Parties cachées : complète la base des mèches sous la tête.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1536×1024 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.13.09 — luna_tq_criniere_arriere_t2.png — pièce isolée

Produit : `characters/luna/luna_tq_criniere_arriere_t2`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : (1) l'image de pose validée luna_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1536×1024 px, même position, même échelle, au pixel près. Garde uniquement : Luna : mèches arrière de la crinière, sur la nuque, seulement les mèches du second ton (mèches lavande), à leur place exacte.
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : nuque (0,530 ; 0,330), soit (814, 338) px.
Parties cachées : complète la base des mèches sous la tête.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1536×1024 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.13.10 — luna_tq_criniere_avant_t1.png — pièce isolée

Produit : `characters/luna/luna_tq_criniere_avant_t1`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : (1) l'image de pose validée luna_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1536×1024 px, même position, même échelle, au pixel près. Garde uniquement : Luna : mèches avant de la crinière et toupet, seulement les mèches du premier ton (mèches roses), à leur place exacte.
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : nuque (0,530 ; 0,330), soit (814, 338) px.
Parties cachées : complète la base des mèches sur la tête.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1536×1024 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.13.11 — luna_tq_criniere_avant_t2.png — pièce isolée

Produit : `characters/luna/luna_tq_criniere_avant_t2`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : (1) l'image de pose validée luna_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1536×1024 px, même position, même échelle, au pixel près. Garde uniquement : Luna : mèches avant de la crinière et toupet, seulement les mèches du second ton (mèches lavande), à leur place exacte.
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : nuque (0,530 ; 0,330), soit (814, 338) px.
Parties cachées : complète la base des mèches sur la tête.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1536×1024 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.13.12 — luna_tq_queue_t1.png — pièce isolée

Produit : `characters/luna/luna_tq_queue_t1`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : (1) l'image de pose validée luna_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1536×1024 px, même position, même échelle, au pixel près. Garde uniquement : Luna : queue en boucles rondes, seulement les mèches du premier ton (mèches roses), à leur place exacte.
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : base de la queue (0,310 ; 0,600), soit (476, 614) px.
Parties cachées : complète la base de la queue dans la croupe.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1536×1024 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.13.13 — luna_tq_queue_t2.png — pièce isolée

Produit : `characters/luna/luna_tq_queue_t2`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : (1) l'image de pose validée luna_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1536×1024 px, même position, même échelle, au pixel près. Garde uniquement : Luna : queue en boucles rondes, seulement les mèches du second ton (mèches lavande), à leur place exacte.
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : base de la queue (0,310 ; 0,600), soit (476, 614) px.
Parties cachées : complète la base de la queue dans la croupe.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1536×1024 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.13.14 — luna_tq_yeux_ouverts.png — pièce isolée

Produit : `characters/luna/luna_tq_yeux_ouverts`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : (1) l'image de pose validée luna_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée ; (4) le calque de tête validé de cette découpe.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1536×1024 px, même position, même échelle, au pixel près. Garde uniquement : Yeux de Luna seuls : grands yeux violets ouverts avec reflets (défaut), posés exactement sur la tête sans traits.
Efface tout le reste (fond transparent réel).
Pivot : aucun pivot propre : le calque suit la tête ; sa zone est centrée sur la ligne des yeux (0,660 ; 0,400), soit (1014, 410) px.
Parties cachées : garde autour une pastille de peau (ou de pelage) de la tête, au bord progressif sur 12 px, qui recouvre exactement la zone lisse de la tête sans traits : la teinte et l'ombrage de cette pastille sont ceux de la tête validée, pour un raccord invisible.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1536×1024 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.13.15 — luna_tq_bouche_fermee_sourire.png — pièce isolée

Produit : `characters/luna/luna_tq_bouche_fermee_sourire`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : (1) l'image de pose validée luna_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée ; (4) le calque de tête validé de cette découpe.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1536×1024 px, même position, même échelle, au pixel près. Garde uniquement : Bouche de Luna seule : bouche fermée souriante (repos), sur le museau, à sa place exacte.
Efface tout le reste (fond transparent réel).
Pivot : aucun pivot propre : le calque suit la tête ; sa zone est centrée sur la museau (0,710 ; 0,490), soit (1091, 502) px.
Parties cachées : garde autour une pastille de peau (ou de pelage) de la tête, au bord progressif sur 12 px, qui recouvre exactement la zone lisse de la tête sans traits : la teinte et l'ombrage de cette pastille sont ceux de la tête validée, pour un raccord invisible.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1536×1024 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.13.16 — luna_tq_yeux_mi_clos.png — variante sur la toile de la pose

Produit : `characters/luna/luna_tq_yeux_mi_clos`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : (1) l'image de pose validée luna_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée ; (4) le calque de tête validé de cette découpe.
Demande : dessiner une variante sur la même toile que l'image de pose jointe.
Même toile de 1536×1024 px, même échelle, même tête au même endroit au pixel près. Dessine uniquement : Yeux de Luna seuls : yeux mi-clos, paupières à moitié baissées, longs cils (clignement, fatigue, fierté), posés exactement sur la tête sans traits. La forme est exactement celle de la case correspondante de la planche bouches + yeux validée. Rien d'autre sur l'image (fond transparent réel).
Pivot : aucun pivot propre : le calque suit la tête ; sa zone est centrée sur la ligne des yeux (0,660 ; 0,400), soit (1014, 410) px.
Parties cachées : garde autour une pastille de peau (ou de pelage) de la tête, au bord progressif sur 12 px, qui recouvre exactement la zone lisse de la tête sans traits : la teinte et l'ombrage de cette pastille sont ceux de la tête validée, pour un raccord invisible.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1536×1024 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.13.17 — luna_tq_yeux_fermes.png — variante sur la toile de la pose

Produit : `characters/luna/luna_tq_yeux_fermes`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : (1) l'image de pose validée luna_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée ; (4) le calque de tête validé de cette découpe.
Demande : dessiner une variante sur la même toile que l'image de pose jointe.
Même toile de 1536×1024 px, même échelle, même tête au même endroit au pixel près. Dessine uniquement : Yeux de Luna seuls : yeux fermés en courbes douces (clignement, sommeil), posés exactement sur la tête sans traits. La forme est exactement celle de la case correspondante de la planche bouches + yeux validée. Rien d'autre sur l'image (fond transparent réel).
Pivot : aucun pivot propre : le calque suit la tête ; sa zone est centrée sur la ligne des yeux (0,660 ; 0,400), soit (1014, 410) px.
Parties cachées : garde autour une pastille de peau (ou de pelage) de la tête, au bord progressif sur 12 px, qui recouvre exactement la zone lisse de la tête sans traits : la teinte et l'ombrage de cette pastille sont ceux de la tête validée, pour un raccord invisible.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1536×1024 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.13.18 — luna_tq_bouche_ouverte.png — variante sur la toile de la pose

Produit : `characters/luna/luna_tq_bouche_ouverte`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : (1) l'image de pose validée luna_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée ; (4) le calque de tête validé de cette découpe.
Demande : dessiner une variante sur la même toile que l'image de pose jointe.
Même toile de 1536×1024 px, même échelle, même tête au même endroit au pixel près. Dessine uniquement : Bouche de Luna seule : bouche grande ouverte, sur le museau, à sa place exacte. La forme est exactement celle de la case correspondante de la planche bouches + yeux validée. Rien d'autre sur l'image (fond transparent réel).
Pivot : aucun pivot propre : le calque suit la tête ; sa zone est centrée sur la museau (0,710 ; 0,490), soit (1091, 502) px.
Parties cachées : garde autour une pastille de peau (ou de pelage) de la tête, au bord progressif sur 12 px, qui recouvre exactement la zone lisse de la tête sans traits : la teinte et l'ombrage de cette pastille sont ceux de la tête validée, pour un raccord invisible.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1536×1024 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.13.19 — luna_tq_bouche_o.png — variante sur la toile de la pose

Produit : `characters/luna/luna_tq_bouche_o`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : (1) l'image de pose validée luna_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée ; (4) le calque de tête validé de cette découpe.
Demande : dessiner une variante sur la même toile que l'image de pose jointe.
Même toile de 1536×1024 px, même échelle, même tête au même endroit au pixel près. Dessine uniquement : Bouche de Luna seule : bouche en o, sur le museau, à sa place exacte. La forme est exactement celle de la case correspondante de la planche bouches + yeux validée. Rien d'autre sur l'image (fond transparent réel).
Pivot : aucun pivot propre : le calque suit la tête ; sa zone est centrée sur la museau (0,710 ; 0,490), soit (1091, 502) px.
Parties cachées : garde autour une pastille de peau (ou de pelage) de la tête, au bord progressif sur 12 px, qui recouvre exactement la zone lisse de la tête sans traits : la teinte et l'ombrage de cette pastille sont ceux de la tête validée, pour un raccord invisible.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1536×1024 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.13.20 — luna_tq_bouche_mi_ouverte.png — variante sur la toile de la pose

Produit : `characters/luna/luna_tq_bouche_mi_ouverte`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : (1) l'image de pose validée luna_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée ; (4) le calque de tête validé de cette découpe.
Demande : dessiner une variante sur la même toile que l'image de pose jointe.
Même toile de 1536×1024 px, même échelle, même tête au même endroit au pixel près. Dessine uniquement : Bouche de Luna seule : bouche mi-ouverte, sur le museau, à sa place exacte. La forme est exactement celle de la case correspondante de la planche bouches + yeux validée. Rien d'autre sur l'image (fond transparent réel).
Pivot : aucun pivot propre : le calque suit la tête ; sa zone est centrée sur la museau (0,710 ; 0,490), soit (1091, 502) px.
Parties cachées : garde autour une pastille de peau (ou de pelage) de la tête, au bord progressif sur 12 px, qui recouvre exactement la zone lisse de la tête sans traits : la teinte et l'ombrage de cette pastille sont ceux de la tête validée, pour un raccord invisible.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1536×1024 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.13.21 — luna_tq_bouche_m.png — variante sur la toile de la pose

Produit : `characters/luna/luna_tq_bouche_m`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : (1) l'image de pose validée luna_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée ; (4) le calque de tête validé de cette découpe.
Demande : dessiner une variante sur la même toile que l'image de pose jointe.
Même toile de 1536×1024 px, même échelle, même tête au même endroit au pixel près. Dessine uniquement : Bouche de Luna seule : lèvres serrées souriantes M/B/P, joues un peu gonflées, sur le museau, à sa place exacte. La forme est exactement celle de la case correspondante de la planche bouches + yeux validée. Rien d'autre sur l'image (fond transparent réel).
Pivot : aucun pivot propre : le calque suit la tête ; sa zone est centrée sur la museau (0,710 ; 0,490), soit (1091, 502) px.
Parties cachées : garde autour une pastille de peau (ou de pelage) de la tête, au bord progressif sur 12 px, qui recouvre exactement la zone lisse de la tête sans traits : la teinte et l'ombrage de cette pastille sont ceux de la tête validée, pour un raccord invisible.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1536×1024 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.13.22 — luna_tq_bouche_i.png — variante sur la toile de la pose

Produit : `characters/luna/luna_tq_bouche_i`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : (1) l'image de pose validée luna_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée ; (4) le calque de tête validé de cette découpe.
Demande : dessiner une variante sur la même toile que l'image de pose jointe.
Même toile de 1536×1024 px, même échelle, même tête au même endroit au pixel près. Dessine uniquement : Bouche de Luna seule : lèvres étirées presque fermées, fine rangée de dents (son I) — visème de synchronisation labiale, posée exactement sur la tête. La forme est exactement celle de la case correspondante de la planche bouches + yeux validée. Rien d'autre sur l'image (fond transparent réel).
Pivot : aucun pivot propre : le calque suit la tête ; sa zone est centrée sur la museau (0,710 ; 0,490), soit (1091, 502) px.
Parties cachées : garde autour une pastille de peau (ou de pelage) de la tête, au bord progressif sur 12 px, qui recouvre exactement la zone lisse de la tête sans traits : la teinte et l'ombrage de cette pastille sont ceux de la tête validée, pour un raccord invisible.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1536×1024 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.13.23 — luna_tq_bouche_u.png — variante sur la toile de la pose

Produit : `characters/luna/luna_tq_bouche_u`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : (1) l'image de pose validée luna_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée ; (4) le calque de tête validé de cette découpe.
Demande : dessiner une variante sur la même toile que l'image de pose jointe.
Même toile de 1536×1024 px, même échelle, même tête au même endroit au pixel près. Dessine uniquement : Bouche de Luna seule : lèvres arrondies en petit cercle avancé (sons OU, U) — visème de synchronisation labiale, posée exactement sur la tête. La forme est exactement celle de la case correspondante de la planche bouches + yeux validée. Rien d'autre sur l'image (fond transparent réel).
Pivot : aucun pivot propre : le calque suit la tête ; sa zone est centrée sur la museau (0,710 ; 0,490), soit (1091, 502) px.
Parties cachées : garde autour une pastille de peau (ou de pelage) de la tête, au bord progressif sur 12 px, qui recouvre exactement la zone lisse de la tête sans traits : la teinte et l'ombrage de cette pastille sont ceux de la tête validée, pour un raccord invisible.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1536×1024 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.13.24 — luna_tq_bouche_f.png — variante sur la toile de la pose

Produit : `characters/luna/luna_tq_bouche_f`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : (1) l'image de pose validée luna_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée ; (4) le calque de tête validé de cette découpe.
Demande : dessiner une variante sur la même toile que l'image de pose jointe.
Même toile de 1536×1024 px, même échelle, même tête au même endroit au pixel près. Dessine uniquement : Bouche de Luna seule : dents du haut sur la lèvre inférieure (sons F, V) — visème de synchronisation labiale, posée exactement sur la tête. La forme est exactement celle de la case correspondante de la planche bouches + yeux validée. Rien d'autre sur l'image (fond transparent réel).
Pivot : aucun pivot propre : le calque suit la tête ; sa zone est centrée sur la museau (0,710 ; 0,490), soit (1091, 502) px.
Parties cachées : garde autour une pastille de peau (ou de pelage) de la tête, au bord progressif sur 12 px, qui recouvre exactement la zone lisse de la tête sans traits : la teinte et l'ombrage de cette pastille sont ceux de la tête validée, pour un raccord invisible.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1536×1024 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.13.25 — luna_tq_bouche_ch.png — variante sur la toile de la pose

Produit : `characters/luna/luna_tq_bouche_ch`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : (1) l'image de pose validée luna_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée ; (4) le calque de tête validé de cette découpe.
Demande : dessiner une variante sur la même toile que l'image de pose jointe.
Même toile de 1536×1024 px, même échelle, même tête au même endroit au pixel près. Dessine uniquement : Bouche de Luna seule : lèvres en entonnoir, dents presque jointes (sons CH, J) — visème de synchronisation labiale, posée exactement sur la tête. La forme est exactement celle de la case correspondante de la planche bouches + yeux validée. Rien d'autre sur l'image (fond transparent réel).
Pivot : aucun pivot propre : le calque suit la tête ; sa zone est centrée sur la museau (0,710 ; 0,490), soit (1091, 502) px.
Parties cachées : garde autour une pastille de peau (ou de pelage) de la tête, au bord progressif sur 12 px, qui recouvre exactement la zone lisse de la tête sans traits : la teinte et l'ombrage de cette pastille sont ceux de la tête validée, pour un raccord invisible.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1536×1024 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.13.26 — luna_tq_bouche_s.png — variante sur la toile de la pose

Produit : `characters/luna/luna_tq_bouche_s`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : (1) l'image de pose validée luna_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée ; (4) le calque de tête validé de cette découpe.
Demande : dessiner une variante sur la même toile que l'image de pose jointe.
Même toile de 1536×1024 px, même échelle, même tête au même endroit au pixel près. Dessine uniquement : Bouche de Luna seule : bouche à peine entrouverte, dents jointes (sons S, T, D, L, R, K) — visème de synchronisation labiale, posée exactement sur la tête. La forme est exactement celle de la case correspondante de la planche bouches + yeux validée. Rien d'autre sur l'image (fond transparent réel).
Pivot : aucun pivot propre : le calque suit la tête ; sa zone est centrée sur la museau (0,710 ; 0,490), soit (1091, 502) px.
Parties cachées : garde autour une pastille de peau (ou de pelage) de la tête, au bord progressif sur 12 px, qui recouvre exactement la zone lisse de la tête sans traits : la teinte et l'ombrage de cette pastille sont ceux de la tête validée, pour un raccord invisible.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1536×1024 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.13.27 — luna_tq_dos.png — pièce isolée

Produit : `characters/luna/luna_tq_dos`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : (1) l'image de pose validée luna_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1536×1024 px, même position, même échelle, au pixel près. Garde uniquement : Dessous du cou et du haut du dos de Luna, lisse, sans crinière (tiré de la retouche luna_tq_edit_sans_criniere) : calque placé sous le corps pour combler le vide quand la crinière ondule ou que la tête penche.
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : sol (0,500 ; 0,898), soit (768, 920) px.
Parties cachées : cou et haut du dos lisses, sans crinière, dessinés SOUS le corps : ne se voient que si la crinière ou la tête bougent.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1536×1024 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.14 — Kenza : image de pose entière, debout de 3/4

Produit : `references/poses/kenza_tq_pose`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : la fiche turnaround et la planche bouches + yeux de Kenza validées.
Demande : image de pose entière de référence (servira à découper les calques ; non embarquée).
Pose : Kenza debout de 3/4 tournée vers la droite, exactement comme la vue 3/4 de la fiche turnaround ; bras le long du corps, légèrement
écartés de la robe (au moins 12 px de vide visible entre le bras et la jupe), pieds légèrement écartés, yeux ouverts, bouche fermée
souriante ; robe rose royal (corsage, manches ballon, jupe à volants, garnitures dorées) ; cheveux de la référence (mi-longs ondulés
demi-attachés) ; sans diadème ni baguette (ils sont posés à part).
Proportions et position : 3,5 têtes ; hauteur des pieds au sommet des cheveux 1080 px ; pieds à 1380 px du haut de l'image ; centrée
horizontalement (x = 512) ; ligne des yeux vers y = 464 ; base du cou vers y = 636 ; taille vers y = 799 ; ourlet de la jupe vers
y = 1236.
Éclairage : principal chaud en haut à gauche. Pas d'ombre au sol.
CONTRAINTES : image de 1024×1536 px exactement (taille native). PNG à fond transparent réel (canal alpha ; aucun damier). Marge vide de 64 px
sur chaque bord. Aucun texte. Bord net sans halo.
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.15.01 — kenza_tq_cheveux_long_arriere.png — pièce isolée

Produit : `characters/kenza/kenza_tq_cheveux_long_arriere`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : (1) l'image de pose validée kenza_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1024×1536 px, même position, même échelle, au pixel près. Garde uniquement : Coiffure cheveux longs de Kenza de 3/4 tournée vers la droite, partie arrière (derrière le corps, pivot au sommet du crâne), couleur de cheveux de référence unie sans reflets imprimés.
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : pivot des cheveux arrière (0,500 ; 0,240), soit (512, 369) px.
Parties cachées : complète la masse des cheveux cachée par la tête et le corps.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1024×1536 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.15.02 — kenza_tq_corps.png — pièce isolée

Produit : `characters/kenza/kenza_tq_corps`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : (1) l'image de pose validée kenza_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1024×1536 px, même position, même échelle, au pixel près. Garde uniquement : Corps de Kenza de 3/4 tournée vers la droite sans tête, sans bras et sans pieds : cou, torse et jambes jusqu'aux chevilles sous la robe (recouvrement de 10 % sous le col et dans les ballerines), collier doré à pendentif cœur — teint doré clair de la fiche de référence.
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : sol (0,500 ; 0,898), soit (512, 1380) px.
Parties cachées : dessine le cou et l'encolure, et les jambes du bas de la jupe jusqu'aux chevilles ; sous la robe, complète une silhouette simple de torse et de jambes en justaucorps rose pâle uni (on ne la verra que si la robe bouge) ; aucun pied.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1024×1536 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.15.03 — kenza_tq_pied_g.png — pièce isolée

Produit : `characters/kenza/kenza_tq_pied_g`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : (1) l'image de pose validée kenza_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1024×1536 px, même position, même échelle, au pixel près. Garde uniquement : Pied gauche (côté du fond en 3/4) de Kenza de 3/4 tournée vers la droite : cheville et ballerine rose pailletée à nœud, cheville complétée de 10 % vers le haut sous la jupe (pivot à la cheville).
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : cheville gauche (0,560 ; 0,840), soit (573, 1290) px.
Parties cachées : complète la cheville vers le haut sous la jupe sur 10 % de la hauteur du pied.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1024×1536 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.15.04 — kenza_tq_pied_d.png — pièce isolée

Produit : `characters/kenza/kenza_tq_pied_d`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : (1) l'image de pose validée kenza_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1024×1536 px, même position, même échelle, au pixel près. Garde uniquement : Pied droit (côté du premier plan en 3/4) de Kenza de 3/4 tournée vers la droite : cheville et ballerine rose pailletée à nœud, cheville complétée de 10 % vers le haut sous la jupe (pivot à la cheville).
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : cheville droite (0,460 ; 0,846), soit (471, 1300) px.
Parties cachées : complète la cheville vers le haut sous la jupe sur 10 % de la hauteur du pied.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1024×1536 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.15.05 — kenza_tq_robe_bas.png — pièce isolée

Produit : `characters/kenza/kenza_tq_robe_bas`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : (1) l'image de pose validée kenza_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1024×1536 px, même position, même échelle, au pixel près. Garde uniquement : Bas de la robe de Kenza de 3/4 tournée vers la droite : jupe en cloche jusqu'aux chevilles à volants superposés et jupon de tulle rose pâle, satin rose royal pailleté uni par défaut, sans nœud ni bordure dorée (dans la garniture), haut de la jupe complété de 10 % au-dessus de la taille, sous le haut de robe.
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : taille (0,500 ; 0,520), soit (512, 799) px.
Parties cachées : complète le haut de la jupe au-dessus de la taille sous le corsage, et l'arrière de la jupe derrière les jambes.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1024×1536 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.15.06 — kenza_tq_robe_bas_garniture.png — pièce isolée

Produit : `characters/kenza/kenza_tq_robe_bas_garniture`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : (1) l'image de pose validée kenza_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1024×1536 px, même position, même échelle, au pixel près. Garde uniquement : Garnitures du bas de la robe de Kenza de 3/4 tournée vers la droite seules : bordures dorées des volants et petits nœuds roses à cœur doré de la jupe, à leur place exacte.
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : taille (0,500 ; 0,520), soit (512, 799) px.
Parties cachées : aucune partie cachée à compléter.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1024×1536 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.15.07 — kenza_tq_robe_haut.png — pièce isolée

Produit : `characters/kenza/kenza_tq_robe_haut`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : (1) l'image de pose validée kenza_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1024×1536 px, même position, même échelle, au pixel près. Garde uniquement : Haut de la robe de Kenza de 3/4 tournée vers la droite : corsage ajusté à encolure en cœur, sans les manches (les manches ballon font partie des calques de bras), satin rose royal pailleté uni par défaut, sans ornement (ornements dans la garniture), bord bas complété de 10 % sous la taille (recouvrement avec le bas de robe).
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : sol (0,500 ; 0,898) : suit le corps.
Parties cachées : complète le bas du corsage sous la ceinture sur 10 % et les emmanchures sous les manches.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1024×1536 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.15.08 — kenza_tq_robe_haut_garniture.png — pièce isolée

Produit : `characters/kenza/kenza_tq_robe_haut_garniture`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : (1) l'image de pose validée kenza_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1024×1536 px, même position, même échelle, au pixel près. Garde uniquement : Garnitures du haut de la robe de Kenza de 3/4 tournée vers la droite seules : liserés et volutes dorés du corsage, ceinture dorée et nœud rose à cœur doré de la taille, à leur place exacte.
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : sol (0,500 ; 0,898) : suit le corps.
Parties cachées : complète la ceinture derrière le bras du premier plan.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1024×1536 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.15.09 — kenza_tq_bras_d_bas.png — pièce isolée

Produit : `characters/kenza/kenza_tq_bras_d_bas`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : (1) l'image de pose validée kenza_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1024×1536 px, même position, même échelle, au pixel près. Garde uniquement : Bras droit le long du corps de Kenza de 3/4 tournée vers la droite, manche ballon comprise, haut du bras complété sous la manche sur 10 % de sa longueur (pivot à l'épaule).
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : épaule droite (0,420 ; 0,432), soit (430, 663) px.
Parties cachées : complète le haut du bras et de la manche ballon dans l'épaule sur 10 % de la longueur du bras.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1024×1536 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.15.10 — kenza_tq_bras_g_bas.png — pièce isolée

Produit : `characters/kenza/kenza_tq_bras_g_bas`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : (1) l'image de pose validée kenza_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1024×1536 px, même position, même échelle, au pixel près. Garde uniquement : Bras gauche le long du corps de Kenza de 3/4 tournée vers la droite, manche ballon comprise, haut du bras complété sous la manche sur 10 % de sa longueur (pivot à l'épaule).
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : épaule gauche (0,600 ; 0,425), soit (614, 653) px.
Parties cachées : complète le haut du bras et de la manche derrière le corps sur 10 % de la longueur.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1024×1536 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.15.11 — kenza_tq_avant_bras_d.png — pièce isolée

Produit : `characters/kenza/kenza_tq_avant_bras_d`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : (1) l'image de pose validée kenza_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1024×1536 px, même position, même échelle, au pixel près. Garde uniquement : Avant-bras droit de Kenza (coude arrondi, poignet, bracelet, main), découpé dans la pose : segment enfant du bras, pivot au coude.
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : coude (0,367 ; 0,550), soit (376, 845) px.
Parties cachées : coude arrondi, complété sur un disque de 27 px autour du pivot.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1024×1536 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.15.12 — kenza_tq_avant_bras_g.png — pièce isolée

Produit : `characters/kenza/kenza_tq_avant_bras_g`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : (1) l'image de pose validée kenza_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1024×1536 px, même position, même échelle, au pixel près. Garde uniquement : Avant-bras gauche de Kenza (coude arrondi, poignet, bracelet, main), découpé dans la pose : segment enfant du bras, pivot au coude.
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : coude (0,648 ; 0,548), soit (664, 842) px.
Parties cachées : coude arrondi, complété sur un disque de 27 px autour du pivot.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1024×1536 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.15.13 — kenza_tq_tete.png — pièce isolée

Produit : `characters/kenza/kenza_tq_tete`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : (1) l'image de pose validée kenza_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1024×1536 px, même position, même échelle, au pixel près. Garde uniquement : Tête de Kenza de 3/4 tournée vers la droite sans traits du visage et sans cheveux : grosse tête ronde de chibi, joues rondes, oreilles avec petites boucles cœur roses — cou complété sous le menton (pivot à la base du cou).
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : base du cou (0,500 ; 0,414), soit (512, 636) px.
Parties cachées : complète le cou sous le menton sur 10 % ; crâne entier sous les cheveux ; la zone des yeux, des sourcils et de la bouche est une peau lisse unie (sans yeux, sans sourcils, sans bouche), nez et joues roses gardés, oreilles avec les boucles d'oreilles cœur.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1024×1536 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.15.14 — kenza_tq_cheveux_long_avant.png — pièce isolée

Produit : `characters/kenza/kenza_tq_cheveux_long_avant`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : (1) l'image de pose validée kenza_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1024×1536 px, même position, même échelle, au pixel près. Garde uniquement : Coiffure cheveux longs de Kenza de 3/4 tournée vers la droite, mèches avant et frange, couleur de cheveux de référence unie sans reflets imprimés.
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : base du cou (0,500 ; 0,414) : suit la tête.
Parties cachées : complète la base des mèches sous le diadème absent et sur le crâne.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1024×1536 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.15.15 — kenza_tq_yeux_ouverts.png — pièce isolée

Produit : `characters/kenza/kenza_tq_yeux_ouverts`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : (1) l'image de pose validée kenza_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée ; (4) le calque de tête validé de cette découpe.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1024×1536 px, même position, même échelle, au pixel près. Garde uniquement : Yeux de Kenza de 3/4 tournée vers la droite seuls, avec sourcils et une pastille de peau fondue autour (paupières comprises) : yeux ouverts, regard vers l'avant, sourcils doux — posés exactement sur la tête sans traits.
Efface tout le reste (fond transparent réel).
Pivot : aucun pivot propre : le calque suit la tête ; sa zone est centrée sur la ligne des yeux (0,530 ; 0,302), soit (543, 464) px.
Parties cachées : garde autour une pastille de peau (ou de pelage) de la tête, au bord progressif sur 12 px, qui recouvre exactement la zone lisse de la tête sans traits : la teinte et l'ombrage de cette pastille sont ceux de la tête validée, pour un raccord invisible.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1024×1536 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.15.16 — kenza_tq_bouche_fermee.png — pièce isolée

Produit : `characters/kenza/kenza_tq_bouche_fermee`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : (1) l'image de pose validée kenza_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée ; (4) le calque de tête validé de cette découpe.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1024×1536 px, même position, même échelle, au pixel près. Garde uniquement : Bouche de Kenza de 3/4 tournée vers la droite seule, avec une pastille de peau fondue autour : bouche fermée souriante (repos, sourire) — posée exactement sur la tête sans traits.
Efface tout le reste (fond transparent réel).
Pivot : aucun pivot propre : le calque suit la tête ; sa zone est centrée sur la bouche (0,535 ; 0,367), soit (548, 564) px.
Parties cachées : garde autour une pastille de peau (ou de pelage) de la tête, au bord progressif sur 12 px, qui recouvre exactement la zone lisse de la tête sans traits : la teinte et l'ombrage de cette pastille sont ceux de la tête validée, pour un raccord invisible.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1024×1536 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.15.17 — kenza_tq_yeux_mi_clos.png — variante sur la toile de la pose

Produit : `characters/kenza/kenza_tq_yeux_mi_clos`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : (1) l'image de pose validée kenza_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée ; (4) le calque de tête validé de cette découpe.
Demande : dessiner une variante sur la même toile que l'image de pose jointe.
Même toile de 1024×1536 px, même échelle, même tête au même endroit au pixel près. Dessine uniquement : Yeux de Kenza de 3/4 tournée vers la droite seuls, avec sourcils et une pastille de peau fondue autour (paupières comprises) : yeux mi-clos (paupières à moitié baissées) : clignement, tendresse, fatigue — posés exactement sur la tête sans traits. La forme est exactement celle de la case correspondante de la planche bouches + yeux validée. Rien d'autre sur l'image (fond transparent réel).
Pivot : aucun pivot propre : le calque suit la tête ; sa zone est centrée sur la ligne des yeux (0,530 ; 0,302), soit (543, 464) px.
Parties cachées : garde autour une pastille de peau (ou de pelage) de la tête, au bord progressif sur 12 px, qui recouvre exactement la zone lisse de la tête sans traits : la teinte et l'ombrage de cette pastille sont ceux de la tête validée, pour un raccord invisible.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1024×1536 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.15.18 — kenza_tq_yeux_fermes.png — variante sur la toile de la pose

Produit : `characters/kenza/kenza_tq_yeux_fermes`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : (1) l'image de pose validée kenza_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée ; (4) le calque de tête validé de cette découpe.
Demande : dessiner une variante sur la même toile que l'image de pose jointe.
Même toile de 1024×1536 px, même échelle, même tête au même endroit au pixel près. Dessine uniquement : Yeux de Kenza de 3/4 tournée vers la droite seuls, avec sourcils et une pastille de peau fondue autour (paupières comprises) : yeux fermés en courbes douces vers le bas : clignement, sommeil — posés exactement sur la tête sans traits. La forme est exactement celle de la case correspondante de la planche bouches + yeux validée. Rien d'autre sur l'image (fond transparent réel).
Pivot : aucun pivot propre : le calque suit la tête ; sa zone est centrée sur la ligne des yeux (0,530 ; 0,302), soit (543, 464) px.
Parties cachées : garde autour une pastille de peau (ou de pelage) de la tête, au bord progressif sur 12 px, qui recouvre exactement la zone lisse de la tête sans traits : la teinte et l'ombrage de cette pastille sont ceux de la tête validée, pour un raccord invisible.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1024×1536 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.15.19 — kenza_tq_bouche_a.png — variante sur la toile de la pose

Produit : `characters/kenza/kenza_tq_bouche_a`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : (1) l'image de pose validée kenza_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée ; (4) le calque de tête validé de cette découpe.
Demande : dessiner une variante sur la même toile que l'image de pose jointe.
Même toile de 1024×1536 px, même échelle, même tête au même endroit au pixel près. Dessine uniquement : Bouche de Kenza de 3/4 tournée vers la droite seule, avec une pastille de peau fondue autour : bouche ouverte en A (parole, amplitude forte) — posée exactement sur la tête sans traits. La forme est exactement celle de la case correspondante de la planche bouches + yeux validée. Rien d'autre sur l'image (fond transparent réel).
Pivot : aucun pivot propre : le calque suit la tête ; sa zone est centrée sur la bouche (0,535 ; 0,367), soit (548, 564) px.
Parties cachées : garde autour une pastille de peau (ou de pelage) de la tête, au bord progressif sur 12 px, qui recouvre exactement la zone lisse de la tête sans traits : la teinte et l'ombrage de cette pastille sont ceux de la tête validée, pour un raccord invisible.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1024×1536 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.15.20 — kenza_tq_bouche_o.png — variante sur la toile de la pose

Produit : `characters/kenza/kenza_tq_bouche_o`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : (1) l'image de pose validée kenza_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée ; (4) le calque de tête validé de cette découpe.
Demande : dessiner une variante sur la même toile que l'image de pose jointe.
Même toile de 1024×1536 px, même échelle, même tête au même endroit au pixel près. Dessine uniquement : Bouche de Kenza de 3/4 tournée vers la droite seule, avec une pastille de peau fondue autour : bouche en petit o (surprise, son O/U) — posée exactement sur la tête sans traits. La forme est exactement celle de la case correspondante de la planche bouches + yeux validée. Rien d'autre sur l'image (fond transparent réel).
Pivot : aucun pivot propre : le calque suit la tête ; sa zone est centrée sur la bouche (0,535 ; 0,367), soit (548, 564) px.
Parties cachées : garde autour une pastille de peau (ou de pelage) de la tête, au bord progressif sur 12 px, qui recouvre exactement la zone lisse de la tête sans traits : la teinte et l'ombrage de cette pastille sont ceux de la tête validée, pour un raccord invisible.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1024×1536 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.15.21 — kenza_tq_bouche_e.png — variante sur la toile de la pose

Produit : `characters/kenza/kenza_tq_bouche_e`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : (1) l'image de pose validée kenza_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée ; (4) le calque de tête validé de cette découpe.
Demande : dessiner une variante sur la même toile que l'image de pose jointe.
Même toile de 1024×1536 px, même échelle, même tête au même endroit au pixel près. Dessine uniquement : Bouche de Kenza de 3/4 tournée vers la droite seule, avec une pastille de peau fondue autour : bouche entrouverte étirée en E/I (parole, amplitude moyenne) — posée exactement sur la tête sans traits. La forme est exactement celle de la case correspondante de la planche bouches + yeux validée. Rien d'autre sur l'image (fond transparent réel).
Pivot : aucun pivot propre : le calque suit la tête ; sa zone est centrée sur la bouche (0,535 ; 0,367), soit (548, 564) px.
Parties cachées : garde autour une pastille de peau (ou de pelage) de la tête, au bord progressif sur 12 px, qui recouvre exactement la zone lisse de la tête sans traits : la teinte et l'ombrage de cette pastille sont ceux de la tête validée, pour un raccord invisible.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1024×1536 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.15.22 — kenza_tq_bouche_m.png — variante sur la toile de la pose

Produit : `characters/kenza/kenza_tq_bouche_m`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : (1) l'image de pose validée kenza_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée ; (4) le calque de tête validé de cette découpe.
Demande : dessiner une variante sur la même toile que l'image de pose jointe.
Même toile de 1024×1536 px, même échelle, même tête au même endroit au pixel près. Dessine uniquement : Bouche de Kenza de 3/4 tournée vers la droite seule, avec une pastille de peau fondue autour : lèvres serrées M/B/P (parole, consonne fermée) — posée exactement sur la tête sans traits. La forme est exactement celle de la case correspondante de la planche bouches + yeux validée. Rien d'autre sur l'image (fond transparent réel).
Pivot : aucun pivot propre : le calque suit la tête ; sa zone est centrée sur la bouche (0,535 ; 0,367), soit (548, 564) px.
Parties cachées : garde autour une pastille de peau (ou de pelage) de la tête, au bord progressif sur 12 px, qui recouvre exactement la zone lisse de la tête sans traits : la teinte et l'ombrage de cette pastille sont ceux de la tête validée, pour un raccord invisible.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1024×1536 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.15.23 — kenza_tq_bouche_i.png — variante sur la toile de la pose

Produit : `characters/kenza/kenza_tq_bouche_i`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : (1) l'image de pose validée kenza_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée ; (4) le calque de tête validé de cette découpe.
Demande : dessiner une variante sur la même toile que l'image de pose jointe.
Même toile de 1024×1536 px, même échelle, même tête au même endroit au pixel près. Dessine uniquement : Bouche de Kenza de 3/4 tournée vers la droite seule, avec une pastille de peau fondue autour : lèvres étirées presque fermées, fine rangée de dents (son I) — visème de synchronisation labiale, posée exactement sur la tête. La forme est exactement celle de la case correspondante de la planche bouches + yeux validée. Rien d'autre sur l'image (fond transparent réel).
Pivot : aucun pivot propre : le calque suit la tête ; sa zone est centrée sur la bouche (0,535 ; 0,367), soit (548, 564) px.
Parties cachées : garde autour une pastille de peau (ou de pelage) de la tête, au bord progressif sur 12 px, qui recouvre exactement la zone lisse de la tête sans traits : la teinte et l'ombrage de cette pastille sont ceux de la tête validée, pour un raccord invisible.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1024×1536 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.15.24 — kenza_tq_bouche_u.png — variante sur la toile de la pose

Produit : `characters/kenza/kenza_tq_bouche_u`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : (1) l'image de pose validée kenza_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée ; (4) le calque de tête validé de cette découpe.
Demande : dessiner une variante sur la même toile que l'image de pose jointe.
Même toile de 1024×1536 px, même échelle, même tête au même endroit au pixel près. Dessine uniquement : Bouche de Kenza de 3/4 tournée vers la droite seule, avec une pastille de peau fondue autour : lèvres arrondies en petit cercle avancé (sons OU, U) — visème de synchronisation labiale, posée exactement sur la tête. La forme est exactement celle de la case correspondante de la planche bouches + yeux validée. Rien d'autre sur l'image (fond transparent réel).
Pivot : aucun pivot propre : le calque suit la tête ; sa zone est centrée sur la bouche (0,535 ; 0,367), soit (548, 564) px.
Parties cachées : garde autour une pastille de peau (ou de pelage) de la tête, au bord progressif sur 12 px, qui recouvre exactement la zone lisse de la tête sans traits : la teinte et l'ombrage de cette pastille sont ceux de la tête validée, pour un raccord invisible.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1024×1536 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.15.25 — kenza_tq_bouche_f.png — variante sur la toile de la pose

Produit : `characters/kenza/kenza_tq_bouche_f`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : (1) l'image de pose validée kenza_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée ; (4) le calque de tête validé de cette découpe.
Demande : dessiner une variante sur la même toile que l'image de pose jointe.
Même toile de 1024×1536 px, même échelle, même tête au même endroit au pixel près. Dessine uniquement : Bouche de Kenza de 3/4 tournée vers la droite seule, avec une pastille de peau fondue autour : dents du haut sur la lèvre inférieure (sons F, V) — visème de synchronisation labiale, posée exactement sur la tête. La forme est exactement celle de la case correspondante de la planche bouches + yeux validée. Rien d'autre sur l'image (fond transparent réel).
Pivot : aucun pivot propre : le calque suit la tête ; sa zone est centrée sur la bouche (0,535 ; 0,367), soit (548, 564) px.
Parties cachées : garde autour une pastille de peau (ou de pelage) de la tête, au bord progressif sur 12 px, qui recouvre exactement la zone lisse de la tête sans traits : la teinte et l'ombrage de cette pastille sont ceux de la tête validée, pour un raccord invisible.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1024×1536 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.15.26 — kenza_tq_bouche_ch.png — variante sur la toile de la pose

Produit : `characters/kenza/kenza_tq_bouche_ch`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : (1) l'image de pose validée kenza_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée ; (4) le calque de tête validé de cette découpe.
Demande : dessiner une variante sur la même toile que l'image de pose jointe.
Même toile de 1024×1536 px, même échelle, même tête au même endroit au pixel près. Dessine uniquement : Bouche de Kenza de 3/4 tournée vers la droite seule, avec une pastille de peau fondue autour : lèvres en entonnoir, dents presque jointes (sons CH, J) — visème de synchronisation labiale, posée exactement sur la tête. La forme est exactement celle de la case correspondante de la planche bouches + yeux validée. Rien d'autre sur l'image (fond transparent réel).
Pivot : aucun pivot propre : le calque suit la tête ; sa zone est centrée sur la bouche (0,535 ; 0,367), soit (548, 564) px.
Parties cachées : garde autour une pastille de peau (ou de pelage) de la tête, au bord progressif sur 12 px, qui recouvre exactement la zone lisse de la tête sans traits : la teinte et l'ombrage de cette pastille sont ceux de la tête validée, pour un raccord invisible.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1024×1536 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.15.27 — kenza_tq_bouche_s.png — variante sur la toile de la pose

Produit : `characters/kenza/kenza_tq_bouche_s`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : (1) l'image de pose validée kenza_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée ; (4) le calque de tête validé de cette découpe.
Demande : dessiner une variante sur la même toile que l'image de pose jointe.
Même toile de 1024×1536 px, même échelle, même tête au même endroit au pixel près. Dessine uniquement : Bouche de Kenza de 3/4 tournée vers la droite seule, avec une pastille de peau fondue autour : bouche à peine entrouverte, dents jointes (sons S, T, D, L, R, K) — visème de synchronisation labiale, posée exactement sur la tête. La forme est exactement celle de la case correspondante de la planche bouches + yeux validée. Rien d'autre sur l'image (fond transparent réel).
Pivot : aucun pivot propre : le calque suit la tête ; sa zone est centrée sur la bouche (0,535 ; 0,367), soit (548, 564) px.
Parties cachées : garde autour une pastille de peau (ou de pelage) de la tête, au bord progressif sur 12 px, qui recouvre exactement la zone lisse de la tête sans traits : la teinte et l'ombrage de cette pastille sont ceux de la tête validée, pour un raccord invisible.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1024×1536 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.15.28 — kenza_tq_mains_jointes.png — pièce isolée

Produit : `characters/kenza/kenza_tq_mains_jointes`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : (1) l'image de pose validée kenza_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1024×1536 px, même position, même échelle, au pixel près. Garde uniquement : Les deux bras de Kenza pliés, paumes jointes devant la poitrine (applaudissement), manches ballon comprises, tirés de la retouche kenza_tq_edit_mains_jointes : calque qui remplace les quatre segments de bras pendant la célébration.
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : sol (0,500 ; 0,898), soit (512, 1380) px.
Parties cachées : les deux bras pliés, paumes jointes devant la poitrine ; manches ballon attachées aux épaules ; remplace les quatre segments de bras.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1024×1536 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 01.15.29 — kenza_tq_bras_g_haut_manche.png — pièce isolée

Produit : `characters/kenza/kenza_tq_bras_g_haut_manche`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : (1) l'image de pose validée kenza_tq_pose.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée.
Demande : isoler une pièce de l'image de pose jointe (méthode par soustraction).
Reprends exactement cette image : même toile de 1024×1536 px, même position, même échelle, au pixel près. Garde uniquement : Manche ballon du bras levé de Kenza (salut), séparée du bras pour suivre la couleur de la robe.
Efface tout le reste (fond transparent réel).
Pivot : la pièce tournera autour de ce point : épaule gauche (0,617 ; 0,503), soit (632, 772) px.
Parties cachées : manche ballon seule du bras levé, teintée avec la robe.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de 1024×1536 px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

## Lot 02 — Accueil et compagnons

### Planches de style (à valider en premier)

#### 02.01 — vue type du royaume (style des décors)

Produit : `references/planche_decor_style`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : planche de style des décors, non destinée à l'application.
Sujet : une vue type du royaume de conte pour enfants de 5 ans : colline douce au premier plan, chemin clair qui serpente,
arbres ronds, petit château rose et lavande au loin, ciel du matin avec nuages ronds.
Composition : paysage, horizon au tiers bas, profondeur en trois plans nets (lointain, médian, premier plan), ambiance calme et joyeuse.
CONTRAINTES : image de 1536×1024 px exactement (paysage, taille native), pleine et opaque. Tout élément important dans le rectangle central x 85→1451, y 166→857 (les bords peuvent être recadrés selon l'écran). Rien d'important dans la bande haute de 80 px ni dans le coin bas gauche (environ 150×150 px) : l'interface s'y place. Aucun texte, aucune lettre, aucun chiffre, aucune enseigne lisible. Lumière principale en haut à gauche. Pas de personnage.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 02.02 — planche de style des icônes

Produit : `references/planche_icones_style`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : planche de style d'icônes pour une application d'apprentissage pour enfants de 5 ans.
Sujet : six icônes isolées, alignées sur deux rangées de trois, même taille visuelle et même cadrage : une canne à pêche avec un
poisson qui saute, une petite locomotive, trois bulles de savon, un livre ouvert, un panier de pommes, une cloche dorée.
Chaque icône est un objet seul, vu de face légèrement en 3/4, formes simples et rondes, lisible en très petit.
CONTRAINTES : image de 1536×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Les six objets sont bien séparés les uns des autres (au moins 64 px entre eux).
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 02.03 — planche de style de l'interface

Produit : `references/planche_ui_style`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : planche de style d'éléments d'interface pour enfants, sans aucun texte.
Sujet, côte à côte et bien séparés : un bouton rond bombé, une carte de choix arrondie vide, une bulle de parole vide,
une barre de progression à moitié remplie, une étoile dorée, un ruban de titre vide.
Joindre la planche d'icônes validée : même lumière, même matière, même épaisseur de contour.
CONTRAINTES : image de 1536×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

### Luna (conversation « Luna »)

#### 02.04 — images de pose de Luna en vol et couchée

Produit : `references/poses/luna_vol_pose`, `references/poses/luna_couchee_pose`.

Une image par pose, avec la ligne correspondante à la place de [SUJET].

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Demande : image de pose entière, même échelle que la pose debout validée (jointe).
[SUJET]
— Pour references/poses/luna_vol_pose : Luna en vol, galop en l'air, pattes repliées sous elle, crinière et queue étirées vers l'arrière, joie.
— Pour references/poses/luna_couchee_pose : Luna couchée, pattes repliées sous elle, yeux fermés souriants, tête posée.
CONTRAINTES : image de 1536×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 02.05.1b — variantes dessinées sur la toile de la pose debout (joindre la pose validée et la feuille de référence)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : dessiner une variante sur la même toile que l'image de pose validée jointe.
Même toile, même taille, même échelle, même point d'attache que dans l'image de pose (épaule, sommet du crâne, visage ou cou au même endroit au pixel près). Dessine uniquement [SUJET]. Rien d'autre sur l'image. Même style, mêmes couleurs, même épaisseur de trait que la pose validée.
CONTRAINTES : image de 1536×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/luna/luna_tq_yeux_joie` | luna_tq_yeux_joie.png | 1536×1024 | Yeux de Luna seuls : yeux en arcs de joie, posés exactement sur la tête sans traits |
| `characters/luna/luna_tq_yeux_reflexion` | luna_tq_yeux_reflexion.png | 1536×1024 | Yeux de Luna seuls : regard vers le haut, un sourcil levé, posés exactement sur la tête sans traits |
| `characters/luna/luna_tq_yeux_ecoute` | luna_tq_yeux_ecoute.png | 1536×1024 | Yeux de Luna seuls : grands yeux ronds attentifs, posés exactement sur la tête sans traits |
| `characters/luna/luna_tq_yeux_clin` | luna_tq_yeux_clin.png | 1536×1024 | Yeux de Luna seuls : clin d'œil (encouragement), posés exactement sur la tête sans traits |
| `characters/luna/luna_tq_yeux_brillants` | luna_tq_yeux_brillants.png | 1536×1024 | Yeux de Luna seuls : très grands yeux violets brillants à reflets en étoile (émerveillement), posés exactement sur la tête sans traits |
| `characters/luna/luna_tq_bouche_rire` | luna_tq_bouche_rire.png | 1536×1024 | Bouche de Luna seule : grande bouche ouverte qui rit, petite langue rose visible (comme la scène de groupe du parent), sur le museau, à sa place exacte |

#### 02.05.2a — pièces isolées de la pose vol (joindre l'image de pose validée)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : isoler une pièce de l'image de pose validée jointe.
Reprends exactement cette image : même toile, même taille, même position, même échelle. Garde uniquement [SUJET]. Complète la partie normalement cachée par les autres pièces sur environ 10 % de sa longueur (attache, haut du bras, cou, base des mèches) pour qu'elle puisse pivoter sans trou. Efface tout le reste. Ne change ni le style, ni les couleurs, ni l'épaisseur du trait, ni la position.
CONTRAINTES : image de 1536×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/luna/luna_vol_corps` | luna_vol_corps.png | 1536×1024 | Corps de Luna en pose de vol (galop en l'air, pattes repliées sous elle), sans tête ni crinière ni queue |
| `characters/luna/luna_vol_queue_t1` | luna_vol_queue_t1.png | 1536×1024 | Queue de Luna en vol, étirée vers l'arrière, mèches du ton 1 seulement |
| `characters/luna/luna_vol_queue_t2` | luna_vol_queue_t2.png | 1536×1024 | Queue de Luna en vol, étirée vers l'arrière, mèches du ton 2 seulement |

#### 02.05.3a — pièces isolées de la pose couchée (joindre l'image de pose validée)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : isoler une pièce de l'image de pose validée jointe.
Reprends exactement cette image : même toile, même taille, même position, même échelle. Garde uniquement [SUJET]. Complète la partie normalement cachée par les autres pièces sur environ 10 % de sa longueur (attache, haut du bras, cou, base des mèches) pour qu'elle puisse pivoter sans trou. Efface tout le reste. Ne change ni le style, ni les couleurs, ni l'épaisseur du trait, ni la position.
CONTRAINTES : image de 1536×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/luna/luna_couchee_corps` | luna_couchee_corps.png | 1536×1024 | Corps de Luna couchée, pattes repliées sous elle, pour la pause et le sommeil — tête rattachée par le rig |

### Kenza de 3/4 (conversation « Kenza »)

Les fiches de référence officielles de Kenza et la pose 3/4 (`references/poses/kenza_tq_pose`) sont produites et validées au lot 01, avec les 20 premiers calques ; joindre la fiche turnaround, la planche bouches + yeux et la pose validées à chaque prompt de Kenza.

#### 02.06b — variantes dessinées sur la toile de la pose Kenza 3/4 (joindre la pose validée et la feuille de référence)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : dessiner une variante sur la même toile que l'image de pose validée jointe.
Même toile, même taille, même échelle, même point d'attache que dans l'image de pose (épaule, sommet du crâne, visage ou cou au même endroit au pixel près). Dessine uniquement [SUJET]. Rien d'autre sur l'image. Même style, mêmes couleurs, même épaisseur de trait que la pose validée.
CONTRAINTES : image de 1024×1536 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/kenza/kenza_tq_bras_d_haut` | kenza_tq_bras_d_haut.png | 1024×1536 | Bras droit levé (salut, victoire, saut) de Kenza de 3/4 tournée vers la droite, manche ballon comprise, haut du bras complété sous la manche sur 10 % de sa longueur (pivot à l'épaule) |
| `characters/kenza/kenza_tq_bras_d_tenir` | kenza_tq_bras_d_tenir.png | 1024×1536 | Bras droit plié, main fermée qui tient un objet (baguette, canne à pêche) de Kenza de 3/4 tournée vers la droite, manche ballon comprise, haut du bras complété sous la manche sur 10 % de sa longueur (pivot à l'épaule) |
| `characters/kenza/kenza_tq_bras_g_haut` | kenza_tq_bras_g_haut.png | 1024×1536 | Bras gauche levé de Kenza de 3/4 tournée vers la droite, manche ballon comprise, haut du bras complété sous la manche sur 10 % de sa longueur (pivot à l'épaule) |
| `characters/kenza/kenza_tq_bras_g_coeur` | kenza_tq_bras_g_coeur.png | 1024×1536 | Bras gauche replié, main posée sur le cœur de Kenza de 3/4 tournée vers la droite, manche ballon comprise, haut du bras complété sous la manche sur 10 % de sa longueur (pivot à l'épaule) |
| `characters/kenza/kenza_tq_bras_g_tendu` | kenza_tq_bras_g_tendu.png | 1024×1536 | Bras gauche tendu vers l'avant, main ouverte pour donner la main à Zakaria de Kenza de 3/4 tournée vers la droite, manche ballon comprise, haut du bras complété sous la manche sur 10 % de sa longueur (pivot à l'épaule) |
| `characters/kenza/kenza_tq_cheveux_chignon_arriere` | kenza_tq_cheveux_chignon_arriere.png | 1024×1536 | Coiffure chignon de Kenza de 3/4 tournée vers la droite, partie arrière (derrière le corps, pivot au sommet du crâne), couleur de cheveux de référence unie sans reflets imprimés |
| `characters/kenza/kenza_tq_cheveux_chignon_avant` | kenza_tq_cheveux_chignon_avant.png | 1024×1536 | Coiffure chignon de Kenza de 3/4 tournée vers la droite, mèches avant et frange, couleur de cheveux de référence unie sans reflets imprimés |
| `characters/kenza/kenza_tq_cheveux_tresses_arriere` | kenza_tq_cheveux_tresses_arriere.png | 1024×1536 | Coiffure deux tresses de Kenza de 3/4 tournée vers la droite, partie arrière (derrière le corps, pivot au sommet du crâne), couleur de cheveux de référence unie sans reflets imprimés |
| `characters/kenza/kenza_tq_cheveux_tresses_avant` | kenza_tq_cheveux_tresses_avant.png | 1024×1536 | Coiffure deux tresses de Kenza de 3/4 tournée vers la droite, mèches avant et frange, couleur de cheveux de référence unie sans reflets imprimés |
| `characters/kenza/kenza_tq_cheveux_boucles_arriere` | kenza_tq_cheveux_boucles_arriere.png | 1024×1536 | Coiffure boucles de Kenza de 3/4 tournée vers la droite, partie arrière (derrière le corps, pivot au sommet du crâne), couleur de cheveux de référence unie sans reflets imprimés |
| `characters/kenza/kenza_tq_cheveux_boucles_avant` | kenza_tq_cheveux_boucles_avant.png | 1024×1536 | Coiffure boucles de Kenza de 3/4 tournée vers la droite, mèches avant et frange, couleur de cheveux de référence unie sans reflets imprimés |
| `characters/kenza/kenza_tq_cheveux_courts_arriere` | kenza_tq_cheveux_courts_arriere.png | 1024×1536 | Coiffure cheveux courts de Kenza de 3/4 tournée vers la droite, partie arrière (derrière le corps, pivot au sommet du crâne), couleur de cheveux de référence unie sans reflets imprimés |
| `characters/kenza/kenza_tq_cheveux_courts_avant` | kenza_tq_cheveux_courts_avant.png | 1024×1536 | Coiffure cheveux courts de Kenza de 3/4 tournée vers la droite, mèches avant et frange, couleur de cheveux de référence unie sans reflets imprimés |
| `characters/kenza/kenza_tq_yeux_joie` | kenza_tq_yeux_joie.png | 1024×1536 | Yeux de Kenza de 3/4 tournée vers la droite seuls, avec sourcils et une pastille de peau fondue autour (paupières comprises) : yeux en arcs fermés vers le haut (joie, rire) — posés exactement sur la tête sans traits |
| `characters/kenza/kenza_tq_yeux_surpris` | kenza_tq_yeux_surpris.png | 1024×1536 | Yeux de Kenza de 3/4 tournée vers la droite seuls, avec sourcils et une pastille de peau fondue autour (paupières comprises) : yeux grands ouverts et ronds, sourcils levés (surprise, émerveillement) — posés exactement sur la tête sans traits |
| `characters/kenza/kenza_tq_yeux_haut` | kenza_tq_yeux_haut.png | 1024×1536 | Yeux de Kenza de 3/4 tournée vers la droite seuls, avec sourcils et une pastille de peau fondue autour (paupières comprises) : regard levé vers le haut, sourcils levés (réflexion, regarder la tour) — posés exactement sur la tête sans traits |
| `characters/kenza/kenza_tq_yeux_bas` | kenza_tq_yeux_bas.png | 1024×1536 | Yeux de Kenza de 3/4 tournée vers la droite seuls, avec sourcils et une pastille de peau fondue autour (paupières comprises) : regard vers le bas (concentration sur l'exercice) — posés exactement sur la tête sans traits |
| `characters/kenza/kenza_tq_bouche_rire` | kenza_tq_bouche_rire.png | 1024×1536 | Bouche de Kenza de 3/4 tournée vers la droite seule, avec une pastille de peau fondue autour : bouche grande ouverte qui rit, dents du haut visibles (joie, rire) — posée exactement sur la tête sans traits |
| `characters/kenza/kenza_tq_bouche_moue` | kenza_tq_bouche_moue.png | 1024×1536 | Bouche de Kenza de 3/4 tournée vers la droite seule, avec une pastille de peau fondue autour : petite moue de réflexion, coin de la bouche relevé — posée exactement sur la tête sans traits |
| `characters/kenza/kenza_tq_bouche_baille` | kenza_tq_bouche_baille.png | 1024×1536 | Bouche de Kenza de 3/4 tournée vers la droite seule, avec une pastille de peau fondue autour : bâillement, bouche ovale ouverte (fatigue) — posée exactement sur la tête sans traits |
| `characters/kenza/kenza_tq_bras_d_avant` | kenza_tq_bras_d_avant.png | 1024×1536 | Bras droit (premier plan) de Kenza de 3/4 vers la droite, avant-bras ramené devant la poitrine, main ouverte paume vers le centre (applaudir, tenir contre soi), manche ballon comprise, haut du bras complété sous la manche sur 10 % de sa longueur (pivot à l'épaule) |
| `characters/kenza/kenza_tq_mains_jointes` | kenza_tq_mains_jointes.png | 1024×1536 | Les deux bras de Kenza pliés, paumes jointes devant la poitrine (applaudissement), manches ballon comprises, tirés de la retouche kenza_tq_edit_mains_jointes : calque qui remplace les quatre segments de bras pendant la célébration |
| `characters/kenza/kenza_tq_bras_g_avant` | kenza_tq_bras_g_avant.png | 1024×1536 | Bras gauche (fond) de Kenza de 3/4 vers la droite, avant-bras ramené devant la poitrine, main ouverte paume vers le centre (applaudir), manche ballon comprise, haut du bras complété sous la manche sur 10 % de sa longueur (pivot à l'épaule) |
| `characters/kenza/kenza_tq_bras_d_menton` | kenza_tq_bras_d_menton.png | 1024×1536 | Bras droit (premier plan) de Kenza de 3/4 vers la droite, main posée sous le menton, index sur la joue (réflexion), manche ballon comprise, haut du bras complété sous la manche sur 10 % de sa longueur (pivot à l'épaule) |

Note pour les coiffures autres que « long » : si la variante ne tombe pas juste, demander d'abord la pose entière avec la nouvelle coiffure (même toile), puis isoler `_arriere` et `_avant` par le prompt de soustraction.

### Carte du royaume, lieux et tour

#### 02.07 — ciel commun du royaume

Produit : `worlds/commun/ciel_royaume`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : fond de ciel plein cadre, utilisé derrière tous les lieux extérieurs. Joindre la vue type validée.
Sujet : ciel clair du matin en dégradé doux, nuages ronds et moelleux, horizon bas (vers 75 % de la hauteur) fait de collines très
lointaines et pâles. Aucun bâtiment, aucun arbre au premier plan, aucun personnage.
CONTRAINTES : image de 1536×1024 px exactement (paysage, taille native), pleine et opaque. Tout élément important dans le rectangle central x 85→1451, y 166→857 (les bords peuvent être recadrés selon l'écran). Rien d'important dans la bande haute de 80 px ni dans le coin bas gauche (environ 150×150 px) : l'interface s'y place. Aucun texte, aucune lettre, aucun chiffre, aucune enseigne lisible. Lumière principale en haut à gauche. Pas de personnage. Le bas de l'image (sous l'horizon) sera recouvert par les plans du décor : il peut rester simple.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 02.08.01 — tuile 01 de la carte

Produit : `worlds/carte/carte_tile_01`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : tuile 01 sur 3 d'une carte du royaume qui défile horizontalement. Joindre la vue type validée.
Sujet : Tuile 1/3 de la carte du royaume vue de haut en perspective douce, partie ouest : château de Kenza sur sa colline, jardin des lettres en fleurs, début du chemin — terrain, chemins sinueux, rivière, collines — les bâtiments ne sont que des emplacements plats (ils sont des calques séparés) — raccord bord à bord exact avec la tuile voisine
Composition : vue de haut en perspective douce (environ 35°), terrain continu, chemin clair qui traverse la tuile de gauche à droite à
mi-hauteur, emplacements plats et dégagés (petites clairières rondes) là où seront posés les bâtiments : ne dessine aucun bâtiment.
CONTRAINTES : image de 1536×1024 px exactement (paysage, taille native), pleine et opaque. Tout élément important dans le rectangle central x 85→1451, y 166→857 (les bords peuvent être recadrés selon l'écran). Rien d'important dans la bande haute de 80 px ni dans le coin bas gauche (environ 150×150 px) : l'interface s'y place. Aucun texte, aucune lettre, aucun chiffre, aucune enseigne lisible. Lumière principale en haut à gauche. Pas de personnage. Le bord droit doit pouvoir se raccorder à une tuile suivante.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 02.08.02 — tuile 02 de la carte

Produit : `worlds/carte/carte_tile_02`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : tuile 02 sur 3 d'une carte du royaume qui défile horizontalement. Joindre la vue type validée et la tuile précédente : les 64 px de son bord droit doivent se prolonger exactement dans le bord gauche de cette tuile.
Sujet : Tuile 2/3 de la carte du royaume vue de haut en perspective douce, partie centrale : forêt enchantée des sons, gare des syllabes avec ses rails, académie de magie, bibliothèque, au centre la tour de Zakaria — terrain, chemins sinueux, rivière, collines — les bâtiments ne sont que des emplacements plats (ils sont des calques séparés) — raccord bord à bord exact avec la tuile voisine
Composition : vue de haut en perspective douce (environ 35°), terrain continu, chemin clair qui traverse la tuile de gauche à droite à
mi-hauteur, emplacements plats et dégagés (petites clairières rondes) là où seront posés les bâtiments : ne dessine aucun bâtiment.
CONTRAINTES : image de 1536×1024 px exactement (paysage, taille native), pleine et opaque. Tout élément important dans le rectangle central x 85→1451, y 166→857 (les bords peuvent être recadrés selon l'écran). Rien d'important dans la bande haute de 80 px ni dans le coin bas gauche (environ 150×150 px) : l'interface s'y place. Aucun texte, aucune lettre, aucun chiffre, aucune enseigne lisible. Lumière principale en haut à gauche. Pas de personnage. Le bord droit doit pouvoir se raccorder à une tuile suivante.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 02.08.03 — tuile 03 de la carte

Produit : `worlds/carte/carte_tile_03`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : tuile 03 sur 3 d'une carte du royaume qui défile horizontalement. Joindre la vue type validée et la tuile précédente : les 64 px de son bord droit doivent se prolonger exactement dans le bord gauche de cette tuile.
Sujet : Tuile 3/3 de la carte du royaume vue de haut en perspective douce, partie est : village des mathématiques, grotte des énigmes dans la falaise, île aux trésors dans la mer, palais des récompenses — terrain, chemins sinueux, rivière, collines — les bâtiments ne sont que des emplacements plats (ils sont des calques séparés) — raccord bord à bord exact avec la tuile voisine
Composition : vue de haut en perspective douce (environ 35°), terrain continu, chemin clair qui traverse la tuile de gauche à droite à
mi-hauteur, emplacements plats et dégagés (petites clairières rondes) là où seront posés les bâtiments : ne dessine aucun bâtiment.
CONTRAINTES : image de 1536×1024 px exactement (paysage, taille native), pleine et opaque. Tout élément important dans le rectangle central x 85→1451, y 166→857 (les bords peuvent être recadrés selon l'écran). Rien d'important dans la bande haute de 80 px ni dans le coin bas gauche (environ 150×150 px) : l'interface s'y place. Aucun texte, aucune lettre, aucun chiffre, aucune enseigne lisible. Lumière principale en haut à gauche. Pas de personnage. Le bord droit doit pouvoir se raccorder à une tuile suivante.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 02.09 — nuages au-dessus de la carte

Produit : `worlds/carte/carte_nuages`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : calque de nuages à superposer à la carte. Sujet : nuages ronds blancs et légers, en haut et en bas de l'image, centre entièrement vide.
CONTRAINTES : image de 1536×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Nuages partiellement transparents acceptés.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 02.10 — repères des lieux sur la carte

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : repère illustré d'un lieu de la carte, comme une petite maquette posée sur la carte. Joindre la planche d'icônes et la tuile de carte validées.
Sujet : [SUJET]
Cadrage : vue en 3/4 plongée légère, objet entier, centré, base posée à 90 % de la hauteur.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Lisible réduit à 80 px.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `icons/lieux/lieu_chateau_kenza` | lieu_chateau_kenza.png | 1024×1024 | Repère illustré de lieu, vu en 3/4 plongée légère comme sur une maquette : Château de Kenza : château rose et lavande à tours rondes et toits pointus sur sa colline — posé sur une petite pastille de terrain ronde |
| `icons/lieux/lieu_jardin_lettres` | lieu_jardin_lettres.png | 1024×1024 | Repère illustré de lieu, vu en 3/4 plongée légère comme sur une maquette : Jardin des lettres : arche de fleurs, parterres de grandes fleurs-lettres en boutons, cabane de jardinier — posé sur une petite pastille de terrain ronde |
| `icons/lieux/lieu_foret_sons` | lieu_foret_sons.png | 1024×1024 | Repère illustré de lieu, vu en 3/4 plongée légère comme sur une maquette : Forêt enchantée des sons : bosquet d'arbres ronds, gros champignons chantants, notes de musique — posé sur une petite pastille de terrain ronde |
| `icons/lieux/lieu_gare_syllabes` | lieu_gare_syllabes.png | 1024×1024 | Repère illustré de lieu, vu en 3/4 plongée légère comme sur une maquette : Gare des syllabes : petite gare ronde avec horloge sans chiffres, quai et locomotive — posé sur une petite pastille de terrain ronde |
| `icons/lieux/lieu_academie_ecriture` | lieu_academie_ecriture.png | 1024×1024 | Repère illustré de lieu, vu en 3/4 plongée légère comme sur une maquette : Académie de magie de l'écriture : bâtisse à tourelle en forme d'encrier, plume géante sur le toit — posé sur une petite pastille de terrain ronde |
| `icons/lieux/lieu_bibliotheque` | lieu_bibliotheque.png | 1024×1024 | Repère illustré de lieu, vu en 3/4 plongée légère comme sur une maquette : Bibliothèque enchantée : bâtiment en forme de pile de livres colorés, fenêtre ronde lumineuse — posé sur une petite pastille de terrain ronde |
| `icons/lieux/lieu_village_maths` | lieu_village_maths.png | 1024×1024 | Repère illustré de lieu, vu en 3/4 plongée légère comme sur une maquette : Village des mathématiques : trois maisons rondes, étal de marché à auvent, pommier — posé sur une petite pastille de terrain ronde |
| `icons/lieux/lieu_grotte_enigmes` | lieu_grotte_enigmes.png | 1024×1024 | Repère illustré de lieu, vu en 3/4 plongée légère comme sur une maquette : Grotte des énigmes : entrée de grotte arrondie dans un rocher violet, cristaux lumineux, lucioles — posé sur une petite pastille de terrain ronde |
| `icons/lieux/lieu_ile_tresors` | lieu_ile_tresors.png | 1024×1024 | Repère illustré de lieu, vu en 3/4 plongée légère comme sur une maquette : Île aux trésors : petite île de sable, palmier, coffre, vaguelettes autour — posé sur une petite pastille de terrain ronde |
| `icons/lieux/lieu_palais_recompenses` | lieu_palais_recompenses.png | 1024×1024 | Repère illustré de lieu, vu en 3/4 plongée légère comme sur une maquette : Palais des récompenses : petit palais doré à coupole, rubans et étoile au sommet — posé sur une petite pastille de terrain ronde |

#### 02.11 — tour de Zakaria, état T0

Produit : `worlds/tour_zakaria/tour_zakaria_t0`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : la tour de Zakaria, objet seul. Joindre la vue type validée.
Sujet : Tour de Zakaria, haute tour ronde de conte, état T0 : brume mauve enroulée autour de toute la tour, fenêtres éteintes, petites étoiles autour, bulle laiteuse visible au sommet — même cadrage et même silhouette pour les 5 états
Cadrage : tour entière, centrée, pied de la tour à 95 % de la hauteur, la tour occupe environ 80 % de la hauteur ; même cadrage pour les 5 états.
Ton : jolie et apaisée, jamais sinistre (brume mauve lumineuse, étoiles, lucioles).
CONTRAINTES : image de 1024×1536 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 02.12 — tour de Zakaria, états T1 à T4

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : reprends exactement l'image de la tour T0 jointe (même toile, même tour, même position, même échelle) et change seulement son état.
Nouvel état : [SUJET]
CONTRAINTES : image de 1024×1536 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `worlds/tour_zakaria/tour_zakaria_t1` | tour_zakaria_t1.png | 1024×1536 | Tour de Zakaria, haute tour ronde de conte, état T1 : la brume a quitté le bas de la tour, fleurs au pied, une fenêtre allumée, bulle translucide — même cadrage et même silhouette pour les 5 états |
| `worlds/tour_zakaria/tour_zakaria_t2` | tour_zakaria_t2.png | 1024×1536 | Tour de Zakaria, haute tour ronde de conte, état T2 : brume à mi-hauteur, lianes fleuries le long des murs, deux fenêtres allumées, bulle transparente à reflets arc-en-ciel — même cadrage et même silhouette pour les 5 états |
| `worlds/tour_zakaria/tour_zakaria_t3` | tour_zakaria_t3.png | 1024×1536 | Tour de Zakaria, haute tour ronde de conte, état T3 : il ne reste qu'un petit nuage rond au sommet, drapeaux qui se lèvent, bulle très fine et irisée — même cadrage et même silhouette pour les 5 états |
| `worlds/tour_zakaria/tour_zakaria_t4` | tour_zakaria_t4.png | 1024×1536 | Tour de Zakaria, haute tour ronde de conte, état T4 : tour lumineuse sans brume, guirlandes de fanions et de lumières, toutes les fenêtres allumées, sommet ouvert — même cadrage et même silhouette pour les 5 états |

### Icônes, navigation, interface, application

#### 02.13 — 28 icônes d'activités (toutes différentes)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : icône d'activité pour une application d'apprentissage d'enfants de 5 ans. Joindre la planche d'icônes validée : même famille.
Sujet : [SUJET]
Cadrage : objet seul centré, vu de face légèrement en 3/4, occupe environ 75 % de l'image, sans cadre ni pastille de fond.
Silhouette simple, reconnaissable en noir à 64 px ; couleurs franches ; deux ou trois éléments au plus.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `icons/activites/peche_lettres` | peche_lettres.png | 1024×1024 | Icône de l'activité « peche_lettres » : canne à pêche courbée dont le fil tient un poisson orange qui saute hors d'une vaguelette — objet seul, sans cadre, sans texte ni lettre ni chiffre, lisible à 54 pt |
| `icons/activites/bulles` | bulles.png | 1024×1024 | Icône de l'activité « bulles » : trois bulles de savon irisées de tailles différentes qui montent, la plus grosse avec un reflet en étoile — objet seul, sans cadre, sans texte ni lettre ni chiffre, lisible à 54 pt |
| `icons/activites/train_syllabes` | train_syllabes.png | 1024×1024 | Icône de l'activité « train_syllabes » : petite locomotive ronde de 3/4 tirant un wagon, panache de fumée en nuages ronds — objet seul, sans cadre, sans texte ni lettre ni chiffre, lisible à 54 pt |
| `icons/activites/memory_mots` | memory_mots.png | 1024×1024 | Icône de l'activité « memory_mots » : deux cartes à jouer inclinées : l'une montre son dos à couronne, l'autre une pomme rouge — objet seul, sans cadre, sans texte ni lettre ni chiffre, lisible à 54 pt |
| `icons/activites/mot_disparu` | mot_disparu.png | 1024×1024 | Icône de l'activité « mot_disparu » : livre ouvert dont un petit nuage magique s'échappe de la page de droite, laissant une ligne vide en pointillés — objet seul, sans cadre, sans texte ni lettre ni chiffre, lisible à 54 pt |
| `icons/activites/dragon_sons` | dragon_sons.png | 1024×1024 | Icône de l'activité « dragon_sons » : tête de Pistache le bébé dragon vert, gueule ronde ouverte qui croque une carte blanche — objet seul, sans cadre, sans texte ni lettre ni chiffre, lisible à 54 pt |
| `icons/activites/foret_rimes` | foret_rimes.png | 1024×1024 | Icône de l'activité « foret_rimes » : deux champignons jumeaux à chapeau rouge à pois qui chantent, deux notes de musique entre eux — objet seul, sans cadre, sans texte ni lettre ni chiffre, lisible à 54 pt |
| `icons/activites/labyrinthe` | labyrinthe.png | 1024×1024 | Icône de l'activité « labyrinthe » : chemin de pierres plates qui serpente entre des buissons jusqu'à un petit drapeau — objet seul, sans cadre, sans texte ni lettre ni chiffre, lisible à 54 pt |
| `icons/activites/chasse_tresor` | chasse_tresor.png | 1024×1024 | Icône de l'activité « chasse_tresor » : parchemin de carte au trésor déroulé avec un chemin en pointillés qui mène à un petit coffre — objet seul, sans cadre, sans texte ni lettre ni chiffre, lisible à 54 pt |
| `icons/activites/coffres_secrets` | coffres_secrets.png | 1024×1024 | Icône de l'activité « coffres_secrets » : petit coffre en bois entrouvert d'où sort une lumière dorée, une clé dans la serrure — objet seul, sans cadre, sans texte ni lettre ni chiffre, lisible à 54 pt |
| `icons/activites/mots_magiques` | mots_magiques.png | 1024×1024 | Icône de l'activité « mots_magiques » : cloche dorée qui tinte au centre d'une spirale d'étincelles violettes — objet seul, sans cadre, sans texte ni lettre ni chiffre, lisible à 54 pt |
| `icons/activites/baguette_tracer` | baguette_tracer.png | 1024×1024 | Icône de l'activité « baguette_tracer » : baguette magique à étoile qui laisse une traînée lumineuse ondulée en vague — objet seul, sans cadre, sans texte ni lettre ni chiffre, lisible à 54 pt |
| `icons/activites/dictee_fee` | dictee_fee.png | 1024×1024 | Icône de l'activité « dictee_fee » : petite aile de fée transparente à côté d'une tuile vierge, trois arcs sonores qui sortent de l'aile — objet seul, sans cadre, sans texte ni lettre ni chiffre, lisible à 54 pt |
| `icons/activites/atelier_lettres` | atelier_lettres.png | 1024×1024 | Icône de l'activité « atelier_lettres » : trois tuiles de bois vierges de couleurs différentes empilées en désordre, petites étincelles — objet seul, sans cadre, sans texte ni lettre ni chiffre, lisible à 54 pt |
| `icons/activites/puzzle_phrases` | puzzle_phrases.png | 1024×1024 | Icône de l'activité « puzzle_phrases » : deux pièces de puzzle allongées en forme d'étiquettes qui s'emboîtent — objet seul, sans cadre, sans texte ni lettre ni chiffre, lisible à 54 pt |
| `icons/activites/livre_phrases` | livre_phrases.png | 1024×1024 | Icône de l'activité « livre_phrases » : gros livre fermé à couverture violette ornée d'une étoile dorée, ruban marque-page rose — objet seul, sans cadre, sans texte ni lettre ni chiffre, lisible à 54 pt |
| `icons/activites/panier_pommes` | panier_pommes.png | 1024×1024 | Icône de l'activité « panier_pommes » : panier en osier débordant de pommes rouges et vertes — objet seul, sans cadre, sans texte ni lettre ni chiffre, lisible à 54 pt |
| `icons/activites/marchand` | marchand.png | 1024×1024 | Icône de l'activité « marchand » : petit étal de marché à auvent rayé avec une bourse et trois pièces dorées devant — objet seul, sans cadre, sans texte ni lettre ni chiffre, lisible à 54 pt |
| `icons/activites/escaliers` | escaliers.png | 1024×1024 | Icône de l'activité « escaliers » : escalier de cinq marches de couleurs différentes qui montent vers une étoile — objet seul, sans cadre, sans texte ni lettre ni chiffre, lisible à 54 pt |
| `icons/activites/pont_calculs` | pont_calculs.png | 1024×1024 | Icône de l'activité « pont_calculs » : petit pont de planches arqué au-dessus d'un ruisseau bleu — objet seul, sans cadre, sans texte ni lettre ni chiffre, lisible à 54 pt |
| `icons/activites/nombres_chateau` | nombres_chateau.png | 1024×1024 | Icône de l'activité « nombres_chateau » : tour de château ronde avec une bannière montrant cinq points disposés comme sur un dé — objet seul, sans cadre, sans texte ni lettre ni chiffre, lisible à 54 pt |
| `icons/activites/puzzle_geo` | puzzle_geo.png | 1024×1024 | Icône de l'activité « puzzle_geo » : triangle, cercle et carré colorés assemblés en petite maison — objet seul, sans cadre, sans texte ni lettre ni chiffre, lisible à 54 pt |
| `icons/activites/jardin_suites` | jardin_suites.png | 1024×1024 | Icône de l'activité « jardin_suites » : rangée de fleurs alternées tulipe, marguerite, tulipe, marguerite dans un parterre — objet seul, sans cadre, sans texte ni lettre ni chiffre, lisible à 54 pt |
| `icons/activites/detective` | detective.png | 1024×1024 | Icône de l'activité « detective » : grande loupe au-dessus de petites empreintes de pattes en étoile — objet seul, sans cadre, sans texte ni lettre ni chiffre, lisible à 54 pt |
| `icons/activites/memory_sonore` | memory_sonore.png | 1024×1024 | Icône de l'activité « memory_sonore » : deux cartes à jouer : l'une avec une clochette, l'autre avec un petit haut-parleur et des ondes — objet seul, sans cadre, sans texte ni lettre ni chiffre, lisible à 54 pt |
| `icons/activites/histoires` | histoires.png | 1024×1024 | Icône de l'activité « histoires » : livre ouvert d'où surgit en relief un petit château avec des étoiles — objet seul, sans cadre, sans texte ni lettre ni chiffre, lisible à 54 pt |
| `icons/activites/ordres_reine` | ordres_reine.png | 1024×1024 | Icône de l'activité « ordres_reine » : couronne de reine posée sur un coussin rouge, parchemin roulé scellé à côté — objet seul, sans cadre, sans texte ni lettre ni chiffre, lisible à 54 pt |
| `icons/activites/chronologie` | chronologie.png | 1024×1024 | Icône de l'activité « chronologie » : trois petites cartes en éventail montrant une graine, une pousse puis une fleur, reliées par une flèche courbe — objet seul, sans cadre, sans texte ni lettre ni chiffre, lisible à 54 pt |

#### 02.14 — pictogrammes des boutons de navigation

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : pictogramme de bouton, posé ensuite sur un bouton rond coloré. Joindre la planche d'interface validée.
Sujet : [SUJET]
Cadrage : pictogramme centré occupant environ 60 % de l'image, formes épaisses et arrondies, très lisible à 30 pt.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `icons/navigation/nav_maison` | nav_maison.png | 1024×1024 | Pictogramme de bouton : petite maison-château rose à porte ronde (bouton accueil de ChildTopBar) — dessiné en blanc crème avec contour et ombre propre, posé par Flutter sur le bouton rond teinté |
| `icons/navigation/nav_fleche` | nav_fleche.png | 1024×1024 | Pictogramme de bouton : grosse flèche ronde et douce pointant vers la droite (suivant) — la flèche retour est la même image retournée par Flutter — dessiné en blanc crème avec contour et ombre propre, posé par Flutter sur le bouton rond teinté |
| `icons/navigation/nav_pause` | nav_pause.png | 1024×1024 | Pictogramme de bouton : deux barres verticales arrondies dans une goutte de lune — dessiné en blanc crème avec contour et ombre propre, posé par Flutter sur le bouton rond teinté |
| `icons/navigation/nav_lecture` | nav_lecture.png | 1024×1024 | Pictogramme de bouton : triangle de lecture arrondi avec une petite étoile — dessiné en blanc crème avec contour et ombre propre, posé par Flutter sur le bouton rond teinté |
| `icons/navigation/nav_haut_parleur` | nav_haut_parleur.png | 1024×1024 | Pictogramme de bouton : haut-parleur rond avec trois ondes sonores (réécouter, carte sonore) — dessiné en blanc crème avec contour et ombre propre, posé par Flutter sur le bouton rond teinté |
| `icons/navigation/nav_micro` | nav_micro.png | 1024×1024 | Pictogramme de bouton : petit micro rond rose sur pied (reconnaissance vocale) — dessiné en blanc crème avec contour et ombre propre, posé par Flutter sur le bouton rond teinté |
| `icons/navigation/nav_oreille` | nav_oreille.png | 1024×1024 | Pictogramme de bouton : oreille ronde avec deux ondes (écouter la consigne) — dessiné en blanc crème avec contour et ombre propre, posé par Flutter sur le bouton rond teinté |
| `icons/navigation/nav_rejouer` | nav_rejouer.png | 1024×1024 | Pictogramme de bouton : flèche circulaire qui fait le tour d'une étoile (rejouer) — dessiné en blanc crème avec contour et ombre propre, posé par Flutter sur le bouton rond teinté |
| `icons/navigation/nav_valider` | nav_valider.png | 1024×1024 | Pictogramme de bouton : coche ronde et épaisse dans un cercle vert doux (« C'est celui-là ») — dessiné en blanc crème avec contour et ombre propre, posé par Flutter sur le bouton rond teinté |
| `icons/navigation/nav_baguette_demo` | nav_baguette_demo.png | 1024×1024 | Pictogramme de bouton : baguette magique d'où sortent trois étincelles (« Montre-moi ») — dessiné en blanc crème avec contour et ombre propre, posé par Flutter sur le bouton rond teinté |
| `icons/navigation/nav_acheter` | nav_acheter.png | 1024×1024 | Pictogramme de bouton : petit panier de boutique avec une étoile dorée — dessiné en blanc crème avec contour et ombre propre, posé par Flutter sur le bouton rond teinté |

#### 02.15 — éléments d'interface

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : élément d'interface seul, vide, sans aucun texte. Joindre la planche d'interface validée.
Sujet : [SUJET]
Cadrage : élément centré ; pour les cadres étirables, coins et bordure dans les 96 px depuis chaque bord et centre parfaitement uni
(il sera étiré par l'application) ; couleur unie claire quand l'élément est teinté par l'application.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `ui/cadres/cadre_carte` | cadre_carte.png | 1024×1024 | Carte de choix arrondie blanche crème, bord épais coloré uni et léger volume, centre uni — aucun texte |
| `ui/cadres/cadre_panneau` | cadre_panneau.png | 1024×1024 | Panneau d'information arrondi crème avec liseré doré fin et léger relief — aucun texte |
| `ui/cadres/cadre_medaillon` | cadre_medaillon.png | 1024×1024 | Médaillon rond doré à perles, centre vide transparent (avatar ou tête de Luna composés par Flutter) — aucun texte |
| `ui/cadres/cadre_fenetre_recompense` | cadre_fenetre_recompense.png | 1024×1024 | Grande fenêtre de récompense en parchemin crème bordé d'or, ruban en haut sans texte, petites étoiles aux coins — aucun texte |
| `ui/cadres/ruban_titre` | ruban_titre.png | 1024×1024 | Ruban de titre horizontal rose à bouts fourchus, uni au centre (le titre est écrit par Flutter) — aucun texte |
| `ui/cadres/etiquette_prix` | etiquette_prix.png | 1024×1024 | Petite étiquette de prix arrondie avec un œillet et une ficelle, unie (prix et étoile ajoutés par Flutter) — aucun texte |
| `ui/bulles/bulle_parole` | bulle_parole.png | 1024×1024 | Bulle de parole ronde blanche à bord doux, sans pointe (la pointe est un calque séparé) — aucun texte |
| `ui/bulles/bulle_parole_pointe` | bulle_parole_pointe.png | 1024×1024 | Pointe de bulle de parole seule, courbée vers le bas à gauche, même couleur et même bord que la bulle — aucun texte |
| `ui/bulles/bulle_pensee` | bulle_pensee.png | 1024×1024 | Bulle de pensée en nuage blanc avec deux petits ronds qui descendent — aucun texte |
| `ui/boutons/bouton_rond` | bouton_rond.png | 1024×1024 | Bouton rond bombé de couleur unie claire, reflet en haut à gauche, liseré plus foncé — aucun texte |
| `ui/boutons/bouton_pilule` | bouton_pilule.png | 1024×1024 | Bouton en pilule bombé de couleur unie, reflet en haut — aucun texte |
| `ui/barres/barre_fond` | barre_fond.png | 1024×1024 | Rail de barre de progression arrondi en creux, crème avec liseré — aucun texte |
| `ui/barres/barre_remplissage` | barre_remplissage.png | 1024×1024 | Remplissage de barre de progression arrondi, couleur unie avec reflet — aucun texte |
| `ui/barres/pastille_progression` | pastille_progression.png | 1024×1024 | Petite pastille ronde bombée unie (points de progression de 18 px) — aucun texte |
| `ui/progression/rayons_lumiere` | rayons_lumiere.png | 1024×1024 | Rayons de lumière dorés doux qui partent du centre en éventail circulaire, alpha partiel — aucun texte |

#### 02.16 — planche d'effets

Produit : `ui/fx/fx_commun`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : planche de petits sprites d'effets. Joindre la planche d'interface validée.
Sujet : Planche de 16 petits sprites d'effets en grille 4×4 régulière (cases de 256 px, sujet centré dans chaque case, 32 px vides autour) : étincelle à 4 branches, étoile, cœur, 3 confettis (rond, rectangle, spirale), bulle de savon, note de musique, goutte d'eau, bouffée de fumée ronde, étoile zzz, halo doux, éclat de cristal, pétale, feuille, paillette
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Grille régulière : chaque sprite reste dans sa case de 256 px, aucun ne touche sa voisine.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 02.17 — étoile (compteur et résultats)

Produit : `icons/props/star`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : objet seul. Joindre la planche d'icônes validée.
Sujet : Objet « star » : étoile dorée à cinq branches arrondies, reflet brillant — seul, centré, vu de face légèrement en 3/4, sans texte
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 02.18 — emblème de l'application

Produit : `ui/logo_embleme`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : emblème de l'application, sans aucun texte (le titre est écrit par l'application). Joindre la feuille de Luna et la planche d'icônes validées.
Sujet : Emblème du Royaume Magique de Kenza sans aucun texte : petit château rose sur un nuage, étoile dorée au-dessus, Luna en petit à côté — le titre est écrit par Flutter
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 02.19 — icône Android adaptative (premier plan puis arrière-plan)

Produit : `app/icone_app_premier_plan`, `app/icone_app_arriere_plan`.

Une image par couche, avec la ligne correspondante à la place de [SUJET].

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : couche d'icône adaptative Android. Joindre l'emblème validé.
[SUJET]
— Pour icone_app_premier_plan : château rose et étoile dorée simplifiés de l'emblème, formes épaisses, entièrement contenus dans le cercle
  central de 676 px de diamètre, reste de l'image transparent. Aucun texte.
— Pour icone_app_arriere_plan : plein cadre opaque, dégradé violet pastel doux avec quelques étoiles très discrètes, aucun élément important.
CONTRAINTES : 1024×1024 px exactement ; premier plan en PNG à fond transparent réel ; arrière-plan opaque ; lumière en haut à gauche ; aucun texte.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 02.20 — planche de style des objets

Produit : `references/planche_objets_style`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : planche de style d'objets (non destinée à l'application). Joindre la planche d'icônes validée.
Sujet : huit objets isolés sur deux rangées : étoile dorée, cœur rose, pomme rouge, coffre en bois fermé, clé de cristal, clochette dorée,
lanterne ronde, coquillage nacré ; même taille visuelle, même lumière, bien séparés.
CONTRAINTES : image de 1536×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

## Lot 03 — Zakaria et la tour

Les fiches de référence officielles de Zakaria (`references/zakaria_turnaround`, `references/zakaria_expressions`, `references/zakaria_bouches_yeux`) sont produites au lot 01. Les joindre à chaque prompt de Zakaria.

#### 03.02 — images de pose de Zakaria

Produit : `references/poses/zakaria_dort_pose`, `references/poses/zakaria_tq_pose`.

Une image par pose.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Zakaria, grand frère de Kenza, garçon de 11 ans nettement plus grand que sa sœur de 5 ans (environ 4 têtes de haut, silhouette plus élancée), en 3D stylisée, même famille de visage stylisé que Kenza : grands yeux brun foncé à deux reflets, sourcils bruns droits, petit nez, sourire calme et bienveillant bouche fermée, joues légèrement rosées ; teint doré clair comme sa sœur ; cheveux brun foncé courts et épais, un peu en bataille sur le dessus, petite mèche sur le front, côtés courts ; lunettes à fine monture transparente gris clair, verres sans reflet qui laissent bien voir les yeux ; tenue de prince : tunique bleu roi satinée à col montant crème, passepoils et broderies de feuillages dorés sur la poitrine, fermoir doré à pierre bleue au col, manches crème à brassards bleu roi bordés d'or, ceinture de cuir brun à grande boucle dorée carrée, pantalon bleu roi à bandes dorées, bottines brunes ; cape bleu roi doublée de violet prune, bordée d'un galon doré, attachée aux deux épaules ; blason en écu bleu bordé d'or orné d'une petite couronne dorée sur l'épaule ; pas de couronne sur la tête.
Demande : image de pose entière. Joindre la feuille de référence validée.
[SUJET]
— Pour zakaria_dort_pose (1536×1024) : endormi, couché sur le côté et recroquevillé, flottant, la cape comme couverture, un petit coussin
  serré dans les bras, lunettes un peu de travers, yeux fermés, sourire paisible ; centré.
— Pour zakaria_tq_pose (1024×1536) : debout de 3/4 vers la droite, comme la vue 3/4 du turnaround, bras le long du corps légèrement écartés, jambes légèrement écartées, yeux ouverts, bouche fermée souriante, lunettes, cape entière visible ; 4 têtes, hauteur 1300 px, pieds à 1400 px du haut, centré.
CONTRAINTES : taille indiquée exactement ; fond transparent réel ; marge vide de 64 px ; aucun texte ; pas d'ombre au sol ; lumière en haut à gauche.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 03.03.1a — pièces isolées de la pose endormie (joindre l'image de pose validée)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Zakaria, grand frère de Kenza, garçon de 11 ans nettement plus grand que sa sœur de 5 ans (environ 4 têtes de haut, silhouette plus élancée), en 3D stylisée, même famille de visage stylisé que Kenza : grands yeux brun foncé à deux reflets, sourcils bruns droits, petit nez, sourire calme et bienveillant bouche fermée, joues légèrement rosées ; teint doré clair comme sa sœur ; cheveux brun foncé courts et épais, un peu en bataille sur le dessus, petite mèche sur le front, côtés courts ; lunettes à fine monture transparente gris clair, verres sans reflet qui laissent bien voir les yeux ; tenue de prince : tunique bleu roi satinée à col montant crème, passepoils et broderies de feuillages dorés sur la poitrine, fermoir doré à pierre bleue au col, manches crème à brassards bleu roi bordés d'or, ceinture de cuir brun à grande boucle dorée carrée, pantalon bleu roi à bandes dorées, bottines brunes ; cape bleu roi doublée de violet prune, bordée d'un galon doré, attachée aux deux épaules ; blason en écu bleu bordé d'or orné d'une petite couronne dorée sur l'épaule ; pas de couronne sur la tête.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : isoler une pièce de l'image de pose validée jointe.
Reprends exactement cette image : même toile, même taille, même position, même échelle. Garde uniquement [SUJET]. Complète la partie normalement cachée par les autres pièces sur environ 10 % de sa longueur (attache, haut du bras, cou, base des mèches) pour qu'elle puisse pivoter sans trou. Efface tout le reste. Ne change ni le style, ni les couleurs, ni l'épaisseur du trait, ni la position.
CONTRAINTES : image de 1536×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/zakaria/zakaria_dort_corps` | zakaria_dort_corps.png | 1536×1024 | Zakaria endormi couché sur le côté, recroquevillé, flottant, la cape bleue doublée violet comme couverture, un petit coussin serré dans les bras, tunique bleu roi et or visible, sans la tête |
| `characters/zakaria/zakaria_dort_tete` | zakaria_dort_tete.png | 1536×1024 | Tête de Zakaria endormi sans traits ni lunettes, cheveux bruns courts compris, cou complété (pivot au cou) |
| `characters/zakaria/zakaria_dort_expr_sourire` | zakaria_dort_expr_sourire.png | 1536×1024 | Visage de Zakaria endormi : yeux fermés, sourire paisible |
| `characters/zakaria/zakaria_dort_lunettes` | zakaria_dort_lunettes.png | 1536×1024 | Lunettes de Zakaria endormi seules, à fine monture transparente gris clair, un peu de travers sur le nez, à leur place exacte au-dessus des expressions |

#### 03.03.1b — variantes dessinées sur la toile de la pose endormie (joindre la pose validée et la feuille de référence)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Zakaria, grand frère de Kenza, garçon de 11 ans nettement plus grand que sa sœur de 5 ans (environ 4 têtes de haut, silhouette plus élancée), en 3D stylisée, même famille de visage stylisé que Kenza : grands yeux brun foncé à deux reflets, sourcils bruns droits, petit nez, sourire calme et bienveillant bouche fermée, joues légèrement rosées ; teint doré clair comme sa sœur ; cheveux brun foncé courts et épais, un peu en bataille sur le dessus, petite mèche sur le front, côtés courts ; lunettes à fine monture transparente gris clair, verres sans reflet qui laissent bien voir les yeux ; tenue de prince : tunique bleu roi satinée à col montant crème, passepoils et broderies de feuillages dorés sur la poitrine, fermoir doré à pierre bleue au col, manches crème à brassards bleu roi bordés d'or, ceinture de cuir brun à grande boucle dorée carrée, pantalon bleu roi à bandes dorées, bottines brunes ; cape bleu roi doublée de violet prune, bordée d'un galon doré, attachée aux deux épaules ; blason en écu bleu bordé d'or orné d'une petite couronne dorée sur l'épaule ; pas de couronne sur la tête.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : dessiner une variante sur la même toile que l'image de pose validée jointe.
Même toile, même taille, même échelle, même point d'attache que dans l'image de pose (épaule, sommet du crâne, visage ou cou au même endroit au pixel près). Dessine uniquement [SUJET]. Rien d'autre sur l'image. Même style, mêmes couleurs, même épaisseur de trait que la pose validée.
CONTRAINTES : image de 1536×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/zakaria/zakaria_dort_expr_murmure` | zakaria_dort_expr_murmure.png | 1536×1024 | Visage de Zakaria endormi qui parle en rêvant : yeux fermés, bouche entrouverte |
| `characters/zakaria/zakaria_dort_expr_baille` | zakaria_dort_expr_baille.png | 1536×1024 | Visage de Zakaria endormi qui bâille, bouche grande ouverte ronde, yeux fermés |
| `characters/zakaria/zakaria_dort_expr_oeil_ouvert` | zakaria_dort_expr_oeil_ouvert.png | 1536×1024 | Visage de Zakaria endormi qui ouvre un œil et sourit |

#### 03.03.2a — pièces isolées de la pose debout (joindre l'image de pose validée)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Zakaria, grand frère de Kenza, garçon de 11 ans nettement plus grand que sa sœur de 5 ans (environ 4 têtes de haut, silhouette plus élancée), en 3D stylisée, même famille de visage stylisé que Kenza : grands yeux brun foncé à deux reflets, sourcils bruns droits, petit nez, sourire calme et bienveillant bouche fermée, joues légèrement rosées ; teint doré clair comme sa sœur ; cheveux brun foncé courts et épais, un peu en bataille sur le dessus, petite mèche sur le front, côtés courts ; lunettes à fine monture transparente gris clair, verres sans reflet qui laissent bien voir les yeux ; tenue de prince : tunique bleu roi satinée à col montant crème, passepoils et broderies de feuillages dorés sur la poitrine, fermoir doré à pierre bleue au col, manches crème à brassards bleu roi bordés d'or, ceinture de cuir brun à grande boucle dorée carrée, pantalon bleu roi à bandes dorées, bottines brunes ; cape bleu roi doublée de violet prune, bordée d'un galon doré, attachée aux deux épaules ; blason en écu bleu bordé d'or orné d'une petite couronne dorée sur l'épaule ; pas de couronne sur la tête.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : isoler une pièce de l'image de pose validée jointe.
Reprends exactement cette image : même toile, même taille, même position, même échelle. Garde uniquement [SUJET]. Complète la partie normalement cachée par les autres pièces sur environ 10 % de sa longueur (attache, haut du bras, cou, base des mèches) pour qu'elle puisse pivoter sans trou. Efface tout le reste. Ne change ni le style, ni les couleurs, ni l'épaisseur du trait, ni la position.
CONTRAINTES : image de 1024×1536 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/zakaria/zakaria_tq_corps` | zakaria_tq_corps.png | 1024×1536 | Corps de Zakaria debout de 3/4 vers la droite sans tête, sans bras et sans jambes : tunique bleu roi satinée à col montant crème, broderies de feuillages dorées et fermoir doré à pierre bleue, ceinture de cuir brun à boucle dorée carrée, haut du pantalon complété de 10 % sous la tunique — blason sur la cape |
| `characters/zakaria/zakaria_tq_cape` | zakaria_tq_cape.png | 1024×1536 | Cape de Zakaria seule : bleu roi doublée violet prune, galon doré, blason bleu bordé d'or à petite couronne dorée sur l'épaule, attachée aux épaules (pivot aux épaules) |
| `characters/zakaria/zakaria_tq_tete` | zakaria_tq_tete.png | 1024×1536 | Tête de Zakaria debout sans traits ni lunettes, cou complété |
| `characters/zakaria/zakaria_tq_cheveux_avant` | zakaria_tq_cheveux_avant.png | 1024×1536 | Mèches avant de Zakaria seules : cheveux bruns courts et épais, petite mèche sur le front |
| `characters/zakaria/zakaria_tq_bras_g_bas` | zakaria_tq_bras_g_bas.png | 1024×1536 | Bras gauche de Zakaria le long du corps (pivot épaule) |
| `characters/zakaria/zakaria_tq_bras_d_bas` | zakaria_tq_bras_d_bas.png | 1024×1536 | Bras droit de Zakaria le long du corps |
| `characters/zakaria/zakaria_tq_lunettes` | zakaria_tq_lunettes.png | 1024×1536 | Lunettes de Zakaria debout seules, rondes-carrées à fine monture transparente gris clair, verres sans reflet, à leur place exacte au-dessus des expressions |
| `characters/zakaria/zakaria_tq_jambe_g` | zakaria_tq_jambe_g.png | 1024×1536 | Jambe gauche (fond) de Zakaria de 3/4 vers la droite : pantalon bleu roi à bande dorée et bottine brune, haut de la cuisse complété de 10 % sous la tunique (pivot à la hanche) |
| `characters/zakaria/zakaria_tq_jambe_d` | zakaria_tq_jambe_d.png | 1024×1536 | Jambe droite (premier plan) de Zakaria de 3/4 vers la droite : pantalon bleu roi à bande dorée et bottine brune, haut de la cuisse complété de 10 % sous la tunique (pivot à la hanche) |
| `characters/zakaria/zakaria_tq_yeux_ouverts` | zakaria_tq_yeux_ouverts.png | 1024×1536 | Yeux de Zakaria debout seuls, avec sourcils et une pastille de peau fondue autour : yeux ouverts, sourcils droits, regard bienveillant — sous le calque des lunettes, posés exactement sur la tête sans traits |
| `characters/zakaria/zakaria_tq_bouche_fermee` | zakaria_tq_bouche_fermee.png | 1024×1536 | Bouche de Zakaria debout seule, avec une pastille de peau fondue autour : bouche fermée, sourire calme — posée exactement sur la tête sans traits |

#### 03.03.2b — variantes dessinées sur la toile de la pose debout (joindre la pose validée et la feuille de référence)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Zakaria, grand frère de Kenza, garçon de 11 ans nettement plus grand que sa sœur de 5 ans (environ 4 têtes de haut, silhouette plus élancée), en 3D stylisée, même famille de visage stylisé que Kenza : grands yeux brun foncé à deux reflets, sourcils bruns droits, petit nez, sourire calme et bienveillant bouche fermée, joues légèrement rosées ; teint doré clair comme sa sœur ; cheveux brun foncé courts et épais, un peu en bataille sur le dessus, petite mèche sur le front, côtés courts ; lunettes à fine monture transparente gris clair, verres sans reflet qui laissent bien voir les yeux ; tenue de prince : tunique bleu roi satinée à col montant crème, passepoils et broderies de feuillages dorés sur la poitrine, fermoir doré à pierre bleue au col, manches crème à brassards bleu roi bordés d'or, ceinture de cuir brun à grande boucle dorée carrée, pantalon bleu roi à bandes dorées, bottines brunes ; cape bleu roi doublée de violet prune, bordée d'un galon doré, attachée aux deux épaules ; blason en écu bleu bordé d'or orné d'une petite couronne dorée sur l'épaule ; pas de couronne sur la tête.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : dessiner une variante sur la même toile que l'image de pose validée jointe.
Même toile, même taille, même échelle, même point d'attache que dans l'image de pose (épaule, sommet du crâne, visage ou cou au même endroit au pixel près). Dessine uniquement [SUJET]. Rien d'autre sur l'image. Même style, mêmes couleurs, même épaisseur de trait que la pose validée.
CONTRAINTES : image de 1024×1536 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/zakaria/zakaria_tq_bras_g_tendu` | zakaria_tq_bras_g_tendu.png | 1024×1536 | Bras gauche de Zakaria tendu, main ouverte pour donner la main |
| `characters/zakaria/zakaria_tq_bras_d_salut` | zakaria_tq_bras_d_salut.png | 1024×1536 | Bras droit de Zakaria levé (salut, étirement) |
| `characters/zakaria/zakaria_tq_bras_d_avant` | zakaria_tq_bras_d_avant.png | 1024×1536 | Bras droit (premier plan) de Zakaria de 3/4 vers la droite, avant-bras ramené devant la poitrine, main ouverte (applaudir), manche crème à brassard bleu roi bordé d'or, haut du bras complété sous l'épaule (pivot à l'épaule) |
| `characters/zakaria/zakaria_tq_bras_g_avant` | zakaria_tq_bras_g_avant.png | 1024×1536 | Bras gauche (fond) de Zakaria de 3/4 vers la droite, avant-bras ramené devant la poitrine, main ouverte (applaudir), manche crème à brassard bleu roi bordé d'or, haut du bras complété sous l'épaule (pivot à l'épaule) |
| `characters/zakaria/zakaria_tq_yeux_mi_clos` | zakaria_tq_yeux_mi_clos.png | 1024×1536 | Yeux de Zakaria debout seuls, avec sourcils et une pastille de peau fondue autour : yeux mi-clos (clignement, fatigue) — sous le calque des lunettes, posés exactement sur la tête sans traits |
| `characters/zakaria/zakaria_tq_yeux_fermes` | zakaria_tq_yeux_fermes.png | 1024×1536 | Yeux de Zakaria debout seuls, avec sourcils et une pastille de peau fondue autour : yeux fermés en courbes douces (clignement) — sous le calque des lunettes, posés exactement sur la tête sans traits |
| `characters/zakaria/zakaria_tq_yeux_joie` | zakaria_tq_yeux_joie.png | 1024×1536 | Yeux de Zakaria debout seuls, avec sourcils et une pastille de peau fondue autour : yeux en arcs (joie, rire) — sous le calque des lunettes, posés exactement sur la tête sans traits |
| `characters/zakaria/zakaria_tq_yeux_surpris` | zakaria_tq_yeux_surpris.png | 1024×1536 | Yeux de Zakaria debout seuls, avec sourcils et une pastille de peau fondue autour : yeux grands ouverts, sourcils levés (surprise) — sous le calque des lunettes, posés exactement sur la tête sans traits |
| `characters/zakaria/zakaria_tq_yeux_clin` | zakaria_tq_yeux_clin.png | 1024×1536 | Yeux de Zakaria debout seuls, avec sourcils et une pastille de peau fondue autour : clin d'œil, œil du premier plan fermé (encouragement) — sous le calque des lunettes, posés exactement sur la tête sans traits |
| `characters/zakaria/zakaria_tq_bouche_a` | zakaria_tq_bouche_a.png | 1024×1536 | Bouche de Zakaria debout seule, avec une pastille de peau fondue autour : bouche ouverte en A (parole, amplitude forte) — posée exactement sur la tête sans traits |
| `characters/zakaria/zakaria_tq_bouche_o` | zakaria_tq_bouche_o.png | 1024×1536 | Bouche de Zakaria debout seule, avec une pastille de peau fondue autour : bouche en o (O/U, surprise) — posée exactement sur la tête sans traits |
| `characters/zakaria/zakaria_tq_bouche_e` | zakaria_tq_bouche_e.png | 1024×1536 | Bouche de Zakaria debout seule, avec une pastille de peau fondue autour : bouche entrouverte étirée E/I (parole, amplitude moyenne) — posée exactement sur la tête sans traits |
| `characters/zakaria/zakaria_tq_bouche_m` | zakaria_tq_bouche_m.png | 1024×1536 | Bouche de Zakaria debout seule, avec une pastille de peau fondue autour : lèvres serrées M/B/P — posée exactement sur la tête sans traits |
| `characters/zakaria/zakaria_tq_bouche_rire` | zakaria_tq_bouche_rire.png | 1024×1536 | Bouche de Zakaria debout seule, avec une pastille de peau fondue autour : grand rire, dents du haut visibles — posée exactement sur la tête sans traits |

#### 03.04 — couronne de Zakaria et bulle de cristal

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : objet seul. Joindre la feuille de Zakaria validée. Pour les quatre calques de la bulle : même toile, même centre, même diamètre
(sphère d'environ 820 px de diamètre centrée) ; transparences partielles autorisées et nécessaires.
Sujet : [SUJET]
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/zakaria/zakaria_couronne` | zakaria_couronne.png | 1024×1024 | Petite couronne dorée simple de prince assortie au blason (Zakaria n'en porte pas pendant l'aventure : posée au final, décision ouverte), seule, vue de face légèrement en 3/4 |
| `characters/zakaria/bulle_arriere` | bulle_arriere.png | 1024×1024 | Paroi du fond de la grande bulle de cristal, sphère très transparente légèrement mauve, alpha partiel |
| `characters/zakaria/bulle_avant` | bulle_avant.png | 1024×1024 | Reflets et irisations de la face avant de la bulle de cristal : grands reflets courbes blancs, liseré arc-en-ciel, alpha partiel |
| `characters/zakaria/bulle_voile` | bulle_voile.png | 1024×1024 | Brume laiteuse intérieure de la bulle, nuage mauve doux qui remplit la sphère, alpha partiel |
| `characters/zakaria/bulle_coussin_nuage` | bulle_coussin_nuage.png | 1024×1024 | Petit nuage-socle blanc et rose sous la bulle, bords moelleux |

#### 03.05.1 — composition entière de la scène tour_zakaria

Produit : `references/compositions/tour_zakaria_composition`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : décor entier d'un lieu du royaume, vu à hauteur d'enfant, en trois plans bien distincts. Joindre la vue type validée et le ciel commun validé (le décor se pose dessus, même horizon).
Sujet : Composition entière de la scène tour_zakaria (paysage 1536×1024) sur le ciel commun : Plan lointain du pied de la tour : collines mauves, bosquets ronds, étoiles pâles, ciel apaisé / Premier plan du pied de la tour : pelouse, petites fleurs et lucioles posées, chemin qui mène à la porte — centre bas dégagé
Composition : plans nettement séparés en profondeur (lointain, médian, premier plan) pour pouvoir les découper ; centre bas dégagé pour les
personnages ; éléments identifiables du lieu au centre.
CONTRAINTES : image de 1536×1024 px exactement (paysage, taille native), pleine et opaque. Tout élément important dans le rectangle central x 85→1451, y 166→857 (les bords peuvent être recadrés selon l'écran). Rien d'important dans la bande haute de 80 px ni dans le coin bas gauche (environ 150×150 px) : l'interface s'y place. Aucun texte, aucune lettre, aucun chiffre, aucune enseigne lisible. Lumière principale en haut à gauche. Pas de personnage.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 03.05.2 — plans de la scène tour_zakaria

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : isoler un plan du décor de la composition validée jointe.
Reprends exactement cette image : même toile 1536×1024, même position, même échelle. Garde uniquement : [SUJET]. Complète ce qui était caché
derrière les plans plus proches pour qu'aucun trou n'apparaisse quand les plans glissent légèrement (parallaxe). Efface tout le reste.
Pour le plan de fond (bg) seulement : image pleine et opaque ; pour les autres plans : fond transparent réel.
CONTRAINTES : 1536×1024 px exactement ; aucun texte, aucune lettre ; lumière en haut à gauche ; pas de personnage ; bord net sans halo.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `worlds/tour_zakaria/tour_zakaria_far` | tour_zakaria_far.png | 1536×1024 | Plan lointain du pied de la tour : collines mauves, bosquets ronds, étoiles pâles, ciel apaisé — fond transparent (le ciel est le plan commun ciel_royaume) |
| `worlds/tour_zakaria/tour_zakaria_near` | tour_zakaria_near.png | 1536×1024 | Premier plan du pied de la tour : pelouse, petites fleurs et lucioles posées, chemin qui mène à la porte — centre bas dégagé — fond transparent (le ciel est le plan commun ciel_royaume) |

#### 03.06.1 — composition entière de la scène tour_zakaria_sommet

Produit : `references/compositions/tour_zakaria_sommet_composition`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : décor entier d'un lieu du royaume, vu à hauteur d'enfant, en trois plans bien distincts. Joindre la vue type validée.
Sujet : Composition entière de la scène intérieure tour_zakaria_sommet (paysage 1536×1024) : Fond du sommet de la tour : chambre ronde, grande fenêtre ouverte sur un ciel mauve étoilé, murs de pierre claire, tentures / Plan médian du sommet : huit rebords de fenêtres vides (emplacements des objets magiques), coussins ronds, tapis étoilé, espace central libre pour la bulle / Premier plan du sommet : rideaux noués, guirlande de lumières, coussins dans les coins bas
Composition : plans nettement séparés en profondeur (lointain, médian, premier plan) pour pouvoir les découper ; centre bas dégagé pour les
personnages ; éléments identifiables du lieu au centre.
CONTRAINTES : image de 1536×1024 px exactement (paysage, taille native), pleine et opaque. Tout élément important dans le rectangle central x 85→1451, y 166→857 (les bords peuvent être recadrés selon l'écran). Rien d'important dans la bande haute de 80 px ni dans le coin bas gauche (environ 150×150 px) : l'interface s'y place. Aucun texte, aucune lettre, aucun chiffre, aucune enseigne lisible. Lumière principale en haut à gauche. Pas de personnage.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 03.06.2 — plans de la scène tour_zakaria_sommet

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : isoler un plan du décor de la composition validée jointe.
Reprends exactement cette image : même toile 1536×1024, même position, même échelle. Garde uniquement : [SUJET]. Complète ce qui était caché
derrière les plans plus proches pour qu'aucun trou n'apparaisse quand les plans glissent légèrement (parallaxe). Efface tout le reste.
Pour le plan de fond (bg) seulement : image pleine et opaque ; pour les autres plans : fond transparent réel.
CONTRAINTES : 1536×1024 px exactement ; aucun texte, aucune lettre ; lumière en haut à gauche ; pas de personnage ; bord net sans halo.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `worlds/tour_zakaria_sommet/tour_zakaria_sommet_bg` | tour_zakaria_sommet_bg.png | 1536×1024 | Fond du sommet de la tour : chambre ronde, grande fenêtre ouverte sur un ciel mauve étoilé, murs de pierre claire, tentures |
| `worlds/tour_zakaria_sommet/tour_zakaria_sommet_mid` | tour_zakaria_sommet_mid.png | 1536×1024 | Plan médian du sommet : huit rebords de fenêtres vides (emplacements des objets magiques), coussins ronds, tapis étoilé, espace central libre pour la bulle |
| `worlds/tour_zakaria_sommet/tour_zakaria_sommet_near` | tour_zakaria_sommet_near.png | 1536×1024 | Premier plan du sommet : rideaux noués, guirlande de lumières, coussins dans les coins bas |

#### 03.07 — objets de la narration

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : objet seul pour une application d'enfants de 5 ans. Joindre la planche d'objets validée.
Sujet : [SUJET]
Cadrage : objet centré, vu de face légèrement en 3/4, occupe environ 70 % de l'image ; s'il est recoloré par l'application, couleur claire unie
sans motif.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `worlds/tour_zakaria/tour_zakaria_brume` | tour_zakaria_brume.png | 1024×1024 | Volute de brume mauve isolée, longue écharpe nuageuse douce et lumineuse, alpha partiel |
| `ui/progression/medaillon_fragments` | medaillon_fragments.png | 1024×1024 | Médaillon rond doré avec trois emplacements en forme d'éclats de cristal vides autour d'un centre vide (l'icône du monde est posée par Flutter) — aucun texte |
| `story/narration/fragment_sort` | fragment_sort.png | 1024×1024 | Éclat de cristal du sort de sommeil, prisme allongé translucide mauve clair à facettes, lueur intérieure douce |
| `story/narration/reve_nuage` | reve_nuage.png | 1024×1024 | Grand nuage de rêve vide en forme de bulle douce, intérieur clair (Flutter y place les mini-silhouettes de Kenza et Luna) |
| `story/narration/nuage_couchette` | nuage_couchette.png | 1024×1024 | Gros nuage moelleux plat sur lequel Luna se couche |
| `items/objets_magiques/objet_arrosoir_lettres` | objet_arrosoir_lettres.png | 1024×1024 | Objet magique du monde jardin_lettres : L'arrosoir des lettres : petit arrosoir doré dont le bec verse des gouttes en étincelles — seul, centré, sans texte |
| `items/objets_magiques/objet_flute_sons` | objet_flute_sons.png | 1024×1024 | Objet magique du monde foret_sons : La flûte des sons : flûte de bois clair ornée de feuilles d'où sortent trois notes — seul, centré, sans texte |
| `items/objets_magiques/objet_sifflet_or` | objet_sifflet_or.png | 1024×1024 | Objet magique du monde gare_syllabes : Le sifflet d'or : sifflet de chef de gare doré à cordon rouge — seul, centré, sans texte |
| `items/objets_magiques/objet_plume_etoile` | objet_plume_etoile.png | 1024×1024 | Objet magique du monde academie_ecriture : La plume d'étoile : longue plume blanche dont la pointe est une étoile lumineuse — seul, centré, sans texte |
| `items/objets_magiques/objet_marque_page` | objet_marque_page.png | 1024×1024 | Objet magique du monde bibliotheque : Le marque-page lumineux : ruban de velours avec un pompon en étoile qui brille — seul, centré, sans texte |
| `items/objets_magiques/objet_bourse_enchantee` | objet_bourse_enchantee.png | 1024×1024 | Objet magique du monde village_maths : La bourse enchantée : petite bourse de tissu violet nouée d'or, d'où dépassent des étincelles — seul, centré, sans texte |
| `items/objets_magiques/objet_lanterne_cristal` | objet_lanterne_cristal.png | 1024×1024 | Objet magique du monde grotte_enigmes : La lanterne de cristal : lanterne aux parois de cristal facetté avec une lueur intérieure — seul, centré, sans texte |
| `items/objets_magiques/objet_boussole_etoile` | objet_boussole_etoile.png | 1024×1024 | Objet magique du monde ile_tresors : La boussole-étoile : boussole dorée dont l'aiguille est une étoile, sans lettres cardinales — seul, centré, sans texte |

#### 03.08 — ciel du soir

Produit : `worlds/commun/ciel_soir`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : variante du ciel commun validé (joint), même horizon, même cadrage.
Sujet : Ciel du soir doux en plein cadre : dégradé mauve et pêche, premières étoiles, lune ronde souriante sans visage effrayant, collines lointaines
CONTRAINTES : image de 1536×1024 px exactement (paysage, taille native), pleine et opaque. Tout élément important dans le rectangle central x 85→1451, y 166→857 (les bords peuvent être recadrés selon l'écran). Rien d'important dans la bande haute de 80 px ni dans le coin bas gauche (environ 150×150 px) : l'interface s'y place. Aucun texte, aucune lettre, aucun chiffre, aucune enseigne lisible. Lumière principale en haut à gauche. Pas de personnage.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 03.09.1 — feuille de référence de pompon

Produit : `references/pompon_reference`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Pompon, petit nuage de la tour de Zakaria, en 3D stylisée douce : petit nuage blanc tout rond et moelleux comme une peluche, grands yeux doux, joues roses, petits bras flous intégrés au nuage.
Demande : feuille de personnage de référence (non destinée à l'application). Joindre la feuille de Kenza validée pour l'échelle et le style.
Sujet : Feuille de personnage de Pompon le petit nuage : 3/4 vers la droite en pose neutre et en salut, rangée de têtes de ses expressions — respecte l'ADN court de ART_DIRECTION_REQUIREMENTS.md fiche D
CONTRAINTES : image de 1536×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Fond transparent ou blanc uni accepté pour cette feuille seulement.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 03.09.2 — image de pose entière de pompon

Produit : `references/poses/pompon_tq_pose`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Pompon, petit nuage de la tour de Zakaria, en 3D stylisée douce : petit nuage blanc tout rond et moelleux comme une peluche, grands yeux doux, joues roses, petits bras flous intégrés au nuage.
Demande : image de pose entière (servira à découper les calques). Joindre la feuille de référence validée.
Sujet : Image de pose entière de Pompon de 3/4 vers la droite, pose neutre, sourire (Petit nuage blanc tout rond et moelleux, joues roses, petits bras flous). Personnage entier, centré, pieds ou base à 90 % de la hauteur, il remplit la toile en respectant la marge.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 03.09.3a — pièces isolées de la pose pompon (joindre l'image de pose validée)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Pompon, petit nuage de la tour de Zakaria, en 3D stylisée douce : petit nuage blanc tout rond et moelleux comme une peluche, grands yeux doux, joues roses, petits bras flous intégrés au nuage.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : isoler une pièce de l'image de pose validée jointe.
Reprends exactement cette image : même toile, même taille, même position, même échelle. Garde uniquement [SUJET]. Complète la partie normalement cachée par les autres pièces sur environ 10 % de sa longueur (attache, haut du bras, cou, base des mèches) pour qu'elle puisse pivoter sans trou. Efface tout le reste. Ne change ni le style, ni les couleurs, ni l'épaisseur du trait, ni la position.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/pnj/pompon/pompon_tq_corps` | pompon_tq_corps.png | 1024×1024 | Pompon (Petit nuage blanc tout rond et moelleux, joues roses, petits bras flous) de 3/4 vers la droite : corps de nuage avec petits bras flous intégrés, sans visage, à sa place exacte sur la toile de pose |
| `characters/pnj/pompon/pompon_tq_expr_sourire` | pompon_tq_expr_sourire.png | 1024×1024 | Pompon (Petit nuage blanc tout rond et moelleux, joues roses, petits bras flous) de 3/4 vers la droite : visage : sourire, à sa place exacte sur la toile de pose |

#### 03.09.3b — variantes dessinées sur la toile de la pose pompon (joindre la pose validée et la feuille de référence)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Pompon, petit nuage de la tour de Zakaria, en 3D stylisée douce : petit nuage blanc tout rond et moelleux comme une peluche, grands yeux doux, joues roses, petits bras flous intégrés au nuage.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : dessiner une variante sur la même toile que l'image de pose validée jointe.
Même toile, même taille, même échelle, même point d'attache que dans l'image de pose (épaule, sommet du crâne, visage ou cou au même endroit au pixel près). Dessine uniquement [SUJET]. Rien d'autre sur l'image. Même style, mêmes couleurs, même épaisseur de trait que la pose validée.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/pnj/pompon/pompon_tq_expr_chante` | pompon_tq_expr_chante.png | 1024×1024 | Pompon (Petit nuage blanc tout rond et moelleux, joues roses, petits bras flous) de 3/4 vers la droite : visage : chante, bouche en o, à sa place exacte sur la toile de pose |
| `characters/pnj/pompon/pompon_tq_expr_rire` | pompon_tq_expr_rire.png | 1024×1024 | Pompon (Petit nuage blanc tout rond et moelleux, joues roses, petits bras flous) de 3/4 vers la droite : visage : rire, à sa place exacte sur la toile de pose |

## Lot 04 — Objets, trophées et onglets

#### 04.02 — objets du jeu (PropKind)

Le coffre ouvert (`chest_open`) se fait en reprenant l'image du coffre fermé validée : « même coffre, même position, couvercle relevé ».

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : objet seul pour une application d'enfants de 5 ans. Joindre la planche d'objets validée.
Sujet : [SUJET]
Cadrage : objet centré, vu de face légèrement en 3/4, occupe environ 70 % de l'image ; s'il est recoloré par l'application, couleur claire unie
sans motif.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `icons/props/heart` | heart.png | 1024×1024 | Objet « heart » : cœur rose bombé avec reflet — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/flower` | flower.png | 1024×1024 | Objet « flower » : fleur à cinq pétales roses, cœur jaune, tige et deux feuilles — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/apple` | apple.png | 1024×1024 | Objet « apple » : pomme rouge ronde avec une feuille — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/basket` | basket.png | 1024×1024 | Objet « basket » : panier en osier vide à anse — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/coin` | coin.png | 1024×1024 | Objet « coin » : pièce ronde épaisse à bord crénelé, une étoile en relief au centre, sans chiffre — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/fish` | fish.png | 1024×1024 | Objet « fish » : poisson rond aux grandes nageoires, couleur unie claire sans motif — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/bubble` | bubble.png | 1024×1024 | Objet « bubble » : bulle de savon irisée transparente avec deux reflets, alpha partiel — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/wagon` | wagon.png | 1024×1024 | Objet « wagon » : wagon de train ouvert de 3/4, caisse unie claire sans inscription, roues rouges — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/locomotive` | locomotive.png | 1024×1024 | Objet « locomotive » : locomotive ronde de 3/4 avec cheminée, cabine et roues, sans inscription — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/chest_closed` | chest_closed.png | 1024×1024 | Objet « chest_closed » : coffre en bois cerclé d'or fermé, serrure en cœur — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/chest_open` | chest_open.png | 1024×1024 | Objet « chest_open » : même coffre ouvert, couvercle relevé, lumière dorée qui sort — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/key` | key.png | 1024×1024 | Objet « key » : clé de cristal translucide à anneau en étoile, couleur claire unie — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/tree` | tree.png | 1024×1024 | Objet « tree » : arbre rond au feuillage en boule et tronc court — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/mushroom` | mushroom.png | 1024×1024 | Objet « mushroom » : champignon à chapeau rouge à pois blancs — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/moon` | moon.png | 1024×1024 | Objet « moon » : croissant de lune doré et doux — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/sun` | sun.png | 1024×1024 | Objet « sun » : soleil rond à rayons arrondis, sans visage — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/cloud` | cloud.png | 1024×1024 | Objet « cloud » : nuage blanc rond et moelleux — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/butterfly` | butterfly.png | 1024×1024 | Objet « butterfly » : papillon aux ailes rondes roses et lavande — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/shell` | shell.png | 1024×1024 | Objet « shell » : coquillage Saint-Jacques nacré rose — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/snowflake` | snowflake.png | 1024×1024 | Objet « snowflake » : flocon de neige à six branches arrondies, bleu glacier — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/candy` | candy.png | 1024×1024 | Objet « candy » : bonbon rond emballé dans un papier torsadé rose et blanc — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/map_pin` | map_pin.png | 1024×1024 | Objet « map_pin » : épingle de carte ronde rouge à tête brillante — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/lock` | lock.png | 1024×1024 | Objet « lock » : cadenas doré arrondi en forme de cœur, fermé — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/gift` | gift.png | 1024×1024 | Objet « gift » : paquet cadeau carré avec gros nœud — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/bridge_plank` | bridge_plank.png | 1024×1024 | Objet « bridge_plank » : planche de bois clair arrondie avec deux clous dorés — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/stair_step` | stair_step.png | 1024×1024 | Objet « stair_step » : marche en pierre claire arrondie, couleur unie — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/magnifier` | magnifier.png | 1024×1024 | Objet « magnifier » : loupe ronde à manche de bois et verre brillant — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/book` | book.png | 1024×1024 | Objet « book » : livre fermé à couverture bleue unie, sans titre — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/feather` | feather.png | 1024×1024 | Objet « feather » : plume d'oie blanche à pointe dorée — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/egg` | egg.png | 1024×1024 | Objet « egg » : œuf crème tacheté posé droit — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/leaf` | leaf.png | 1024×1024 | Objet « leaf » : feuille verte arrondie avec nervure — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/door` | door.png | 1024×1024 | Objet « door » : porte ronde en bois avec poignée dorée, dans son encadrement — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/bell` | bell.png | 1024×1024 | Objet « bell » : clochette dorée avec un ruban rose — seul, centré, vu de face légèrement en 3/4, sans texte |
| `icons/props/lantern` | lantern.png | 1024×1024 | Objet « lantern » : lanterne ronde dorée à vitres jaune doux — seul, centré, vu de face légèrement en 3/4, sans texte |

#### 04.03 — trophées

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : trophée pour enfant, sans aucun texte. Joindre la planche d'objets validée ; tous les trophées partagent la même médaille ronde dorée à ruban,
seul l'emblème change.
Sujet : [SUJET]
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `icons/trophees/trophee_first_game` | trophee_first_game.png | 1024×1024 | Trophée « Première aventure » : médaille ronde dorée à ruban portant une étoile filante dorée — emblème différent de tous les autres trophées, sans texte |
| `icons/trophees/trophee_ten_games` | trophee_ten_games.png | 1024×1024 | Trophée « Exploratrice » : médaille ronde dorée à ruban portant un petit sac à dos d'exploratrice et une boussole — emblème différent de tous les autres trophées, sans texte |
| `icons/trophees/trophee_fifty_games` | trophee_fifty_games.png | 1024×1024 | Trophée « Grande exploratrice » : médaille ronde dorée à ruban portant une coupe dorée surmontée d'une couronne et de trois étoiles — emblème différent de tous les autres trophées, sans texte |
| `icons/trophees/trophee_persevere` | trophee_persevere.png | 1024×1024 | Trophée « Persévérance » : médaille ronde dorée à ruban portant une petite pousse qui fleurit sous un nuage d'où sort un soleil — emblème différent de tous les autres trophées, sans texte |
| `icons/trophees/trophee_first_story` | trophee_first_story.png | 1024×1024 | Trophée « Amie des histoires » : médaille ronde dorée à ruban portant un livre ouvert avec un cœur — emblème différent de tous les autres trophées, sans texte |
| `icons/trophees/trophee_five_stories` | trophee_five_stories.png | 1024×1024 | Trophée « Bibliothécaire » : médaille ronde dorée à ruban portant une pile de cinq livres de couleurs différentes avec des lunettes rondes posées dessus — emblème différent de tous les autres trophées, sans texte |
| `icons/trophees/trophee_tracer` | trophee_tracer.png | 1024×1024 | Trophée « Baguette agile » : médaille ronde dorée à ruban portant une baguette qui trace une boucle d'étincelles — emblème différent de tous les autres trophées, sans texte |
| `icons/trophees/trophee_reader` | trophee_reader.png | 1024×1024 | Trophée « Lectrice » : médaille ronde dorée à ruban portant une grande loupe posée sur un livre ouvert — emblème différent de tous les autres trophées, sans texte |
| `icons/trophees/trophee_counter` | trophee_counter.png | 1024×1024 | Trophée « Reine des nombres » : médaille ronde dorée à ruban portant un petit boulier coloré coiffé d'une couronne — emblème différent de tous les autres trophées, sans texte |
| `icons/trophees/trophee_sounds5` | trophee_sounds5.png | 1024×1024 | Trophée « Oreille de fée » : médaille ronde dorée à ruban portant une oreille pointue de fée avec une note de musique — emblème différent de tous les autres trophées, sans texte |
| `icons/trophees/trophee_sounds15` | trophee_sounds15.png | 1024×1024 | Trophée « Magicienne des sons » : médaille ronde dorée à ruban portant une baguette entourée d'une spirale de notes de musique — emblème différent de tous les autres trophées, sans texte |
| `icons/trophees/trophee_castle_half` | trophee_castle_half.png | 1024×1024 | Trophée « Château à moitié restauré » : médaille ronde dorée à ruban portant un château dont la moitié gauche est colorée et la moitié droite encore pâle — emblème différent de tous les autres trophées, sans texte |
| `icons/trophees/trophee_castle_full` | trophee_castle_full.png | 1024×1024 | Trophée « Château restauré » : médaille ronde dorée à ruban portant un château complet avec drapeaux et arc-en-ciel — emblème différent de tous les autres trophées, sans texte |
| `icons/trophees/trophee_decorator` | trophee_decorator.png | 1024×1024 | Trophée « Décoratrice » : médaille ronde dorée à ruban portant une guirlande de lanternes et de fanions — emblème différent de tous les autres trophées, sans texte |
| `icons/trophees/trophee_gardener` | trophee_gardener.png | 1024×1024 | Trophée « Jardinière » : médaille ronde dorée à ruban portant un pot de fleurs avec trois fleurs et une petite pelle — emblème différent de tous les autres trophées, sans texte |
| `icons/trophees/trophee_writer` | trophee_writer.png | 1024×1024 | Trophée « Petite plume » : médaille ronde dorée à ruban portant une plume d'oie et un encrier rond — emblème différent de tous les autres trophées, sans texte |
| `icons/trophees/trophee_reveil_zakaria` | trophee_reveil_zakaria.png | 1024×1024 | Trophée « Réveil de Zakaria (nouveau, après S16) » : médaille ronde dorée à ruban portant une bulle de cristal qui éclate en bulles de savon autour d'une petite couronne de prince — emblème différent de tous les autres trophées, sans texte |

#### 04.04 — onglets de la garde-robe et badge de diplôme

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : icône d'interface, sans aucun texte. Joindre la planche d'interface validée.
Sujet : [SUJET]
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `icons/navigation/onglet_robe` | onglet_robe.png | 1024×1024 | Icône d'onglet de la garde-robe : petite robe de princesse sur un cintre — couleurs pleines, sans texte |
| `icons/navigation/onglet_coiffure` | onglet_coiffure.png | 1024×1024 | Icône d'onglet de la garde-robe : tête de petite fille de profil stylisée avec un chignon et un ruban — couleurs pleines, sans texte |
| `icons/navigation/onglet_peau` | onglet_peau.png | 1024×1024 | Icône d'onglet de la garde-robe : petite main ouverte avec une palette de trois pastilles de teintes — couleurs pleines, sans texte |
| `icons/navigation/onglet_cheveux` | onglet_cheveux.png | 1024×1024 | Icône d'onglet de la garde-robe : peigne arrondi et mèche bouclée — couleurs pleines, sans texte |
| `icons/navigation/onglet_luna_couleur` | onglet_luna_couleur.png | 1024×1024 | Icône d'onglet de la garde-robe : tête de licorne de profil avec une crinière en trois bandes de couleur — couleurs pleines, sans texte |
| `ui/progression/badge_diplome` | badge_diplome.png | 1024×1024 | Rosette de diplôme à rubans, centre rond uni vide (le son maîtrisé est écrit par Flutter) — aucun texte |

## Lot 05 — Garde-robe et palais

#### 05.01 — image de pose entière de Kenza de face

Produit : `references/poses/kenza_f_pose`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Demande : image de pose entière, de face. Joindre la feuille de référence et la pose de 3/4 validées.
Pose : Kenza debout de face, bras le long du corps, sourire, robe rose unie sans motif, cheveux de la référence (mi-longs ondulés
demi-attachés), sans diadème ni baguette.
Hauteur des pieds au sommet du crâne : 1080 px ; pieds à 1380 px du haut de l'image, centrée.
CONTRAINTES : image de 1024×1536 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 05.02a — pièces isolées de la pose Kenza de face (joindre l'image de pose validée)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : isoler une pièce de l'image de pose validée jointe.
Reprends exactement cette image : même toile, même taille, même position, même échelle. Garde uniquement [SUJET]. Complète la partie normalement cachée par les autres pièces sur environ 10 % de sa longueur (attache, haut du bras, cou, base des mèches) pour qu'elle puisse pivoter sans trou. Efface tout le reste. Ne change ni le style, ni les couleurs, ni l'épaisseur du trait, ni la position.
CONTRAINTES : image de 1024×1536 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/kenza/kenza_f_corps` | kenza_f_corps.png | 1024×1536 | Corps de Kenza de face (garde-robe, essayage) sans tête, sans bras et sans pieds : cou, torse et jambes jusqu'aux chevilles sous la robe (recouvrement de 10 % sous le col et dans les ballerines), collier doré à pendentif cœur — teint doré clair de la fiche de référence |
| `characters/kenza/kenza_f_tete` | kenza_f_tete.png | 1024×1536 | Tête de Kenza de face (garde-robe, essayage) sans traits du visage et sans cheveux : forme ronde, joues, oreilles — cou complété sous le menton (pivot à la base du cou) |
| `characters/kenza/kenza_f_bras_d_bas` | kenza_f_bras_d_bas.png | 1024×1536 | Bras droit le long du corps de Kenza de face (garde-robe, essayage), manche ballon comprise, haut du bras complété sous la manche sur 10 % de sa longueur (pivot à l'épaule) |
| `characters/kenza/kenza_f_bras_g_bas` | kenza_f_bras_g_bas.png | 1024×1536 | Bras gauche le long du corps de Kenza de face (garde-robe, essayage), manche ballon comprise, haut du bras complété sous la manche sur 10 % de sa longueur (pivot à l'épaule) |
| `characters/kenza/kenza_f_cheveux_long_arriere` | kenza_f_cheveux_long_arriere.png | 1024×1536 | Coiffure cheveux longs de Kenza de face (garde-robe, essayage), partie arrière (derrière le corps, pivot au sommet du crâne), couleur de cheveux de référence unie sans reflets imprimés |
| `characters/kenza/kenza_f_cheveux_long_avant` | kenza_f_cheveux_long_avant.png | 1024×1536 | Coiffure cheveux longs de Kenza de face (garde-robe, essayage), mèches avant et frange, couleur de cheveux de référence unie sans reflets imprimés |
| `characters/kenza/kenza_f_robe_haut` | kenza_f_robe_haut.png | 1024×1536 | Haut de la robe de Kenza de face (garde-robe, essayage) : corsage ajusté à encolure en cœur, sans les manches (les manches ballon font partie des calques de bras), satin rose royal pailleté uni par défaut, sans ornement (ornements dans la garniture), bord bas complété de 10 % sous la taille (recouvrement avec le bas de robe) |
| `characters/kenza/kenza_f_robe_haut_garniture` | kenza_f_robe_haut_garniture.png | 1024×1536 | Garnitures du haut de la robe de Kenza de face (garde-robe, essayage) seules : liserés et volutes dorés du corsage, ceinture dorée et nœud rose à cœur doré de la taille, à leur place exacte |
| `characters/kenza/kenza_f_robe_bas` | kenza_f_robe_bas.png | 1024×1536 | Bas de la robe de Kenza de face (garde-robe, essayage) : jupe en cloche jusqu'aux chevilles à volants superposés et jupon de tulle rose pâle, satin rose royal pailleté uni par défaut, sans nœud ni bordure dorée (dans la garniture), haut de la jupe complété de 10 % au-dessus de la taille, sous le haut de robe |
| `characters/kenza/kenza_f_robe_bas_garniture` | kenza_f_robe_bas_garniture.png | 1024×1536 | Garnitures du bas de la robe de Kenza de face (garde-robe, essayage) seules : bordures dorées des volants et petits nœuds roses à cœur doré de la jupe, à leur place exacte |
| `characters/kenza/kenza_f_pied_g` | kenza_f_pied_g.png | 1024×1536 | Pied gauche de Kenza de face (garde-robe, essayage) : cheville et ballerine rose pailletée à nœud, cheville complétée de 10 % vers le haut sous la jupe (pivot à la cheville) |
| `characters/kenza/kenza_f_pied_d` | kenza_f_pied_d.png | 1024×1536 | Pied droit de Kenza de face (garde-robe, essayage) : cheville et ballerine rose pailletée à nœud, cheville complétée de 10 % vers le haut sous la jupe (pivot à la cheville) |
| `characters/kenza/kenza_f_yeux_ouverts` | kenza_f_yeux_ouverts.png | 1024×1536 | Yeux de Kenza de face (garde-robe, essayage) seuls, avec sourcils et une pastille de peau fondue autour (paupières comprises) : yeux ouverts, regard vers l'avant, sourcils doux — posés exactement sur la tête sans traits |
| `characters/kenza/kenza_f_bouche_fermee` | kenza_f_bouche_fermee.png | 1024×1536 | Bouche de Kenza de face (garde-robe, essayage) seule, avec une pastille de peau fondue autour : bouche fermée souriante (repos, sourire) — posée exactement sur la tête sans traits |

#### 05.02b — variantes dessinées sur la toile de la pose Kenza de face (joindre la pose validée et la feuille de référence)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Kenza, petite princesse de 5 ans, personnage chibi en 3D stylisée (environ 3,5 têtes de haut, grosse tête ronde), visage stylisé de film d'animation : très grands yeux brun foncé chaleureux à deux reflets, cils fins, sourcils bruns doux, petit nez arrondi, joues rondes rosées, grand sourire joyeux qui montre les dents du haut ; teint doré clair légèrement hâlé ; cheveux brun foncé presque noirs, mi-longs sous les épaules, ondulés et un peu bouclés, volumineux, demi-attachés en arrière, quelques mèches libres qui encadrent le visage ; diadème doré à cœur rose sur le haut de la tête, petites boucles d'oreilles cœur roses ; robe de princesse rose royal satinée et pailletée : manches ballon courtes à liseré doré, corsage ajusté à volutes dorées et encolure en cœur, nœud rose à cœur doré à la taille, jupe en cloche jusqu'aux chevilles à volants superposés bordés d'or, jupon de tulle rose pâle, petits nœuds roses sur la jupe ; collier fin doré à pendentif cœur, bracelets dorés à pierre rose ; ballerines roses pailletées à nœud ; silhouette ronde et douce d'enfant, jamais une adulte miniature.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : dessiner une variante sur la même toile que l'image de pose validée jointe.
Même toile, même taille, même échelle, même point d'attache que dans l'image de pose (épaule, sommet du crâne, visage ou cou au même endroit au pixel près). Dessine uniquement [SUJET]. Rien d'autre sur l'image. Même style, mêmes couleurs, même épaisseur de trait que la pose validée.
CONTRAINTES : image de 1024×1536 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/kenza/kenza_f_bras_d_haut` | kenza_f_bras_d_haut.png | 1024×1536 | Bras droit levé (salut, victoire, saut) de Kenza de face (garde-robe, essayage), manche ballon comprise, haut du bras complété sous la manche sur 10 % de sa longueur (pivot à l'épaule) |
| `characters/kenza/kenza_f_bras_d_tenir` | kenza_f_bras_d_tenir.png | 1024×1536 | Bras droit plié, main fermée qui tient un objet (baguette, canne à pêche) de Kenza de face (garde-robe, essayage), manche ballon comprise, haut du bras complété sous la manche sur 10 % de sa longueur (pivot à l'épaule) |
| `characters/kenza/kenza_f_bras_g_haut` | kenza_f_bras_g_haut.png | 1024×1536 | Bras gauche levé de Kenza de face (garde-robe, essayage), manche ballon comprise, haut du bras complété sous la manche sur 10 % de sa longueur (pivot à l'épaule) |
| `characters/kenza/kenza_f_bras_g_coeur` | kenza_f_bras_g_coeur.png | 1024×1536 | Bras gauche replié, main posée sur le cœur de Kenza de face (garde-robe, essayage), manche ballon comprise, haut du bras complété sous la manche sur 10 % de sa longueur (pivot à l'épaule) |
| `characters/kenza/kenza_f_cheveux_chignon_arriere` | kenza_f_cheveux_chignon_arriere.png | 1024×1536 | Coiffure chignon de Kenza de face (garde-robe, essayage), partie arrière (derrière le corps, pivot au sommet du crâne), couleur de cheveux de référence unie sans reflets imprimés |
| `characters/kenza/kenza_f_cheveux_chignon_avant` | kenza_f_cheveux_chignon_avant.png | 1024×1536 | Coiffure chignon de Kenza de face (garde-robe, essayage), mèches avant et frange, couleur de cheveux de référence unie sans reflets imprimés |
| `characters/kenza/kenza_f_cheveux_tresses_arriere` | kenza_f_cheveux_tresses_arriere.png | 1024×1536 | Coiffure deux tresses de Kenza de face (garde-robe, essayage), partie arrière (derrière le corps, pivot au sommet du crâne), couleur de cheveux de référence unie sans reflets imprimés |
| `characters/kenza/kenza_f_cheveux_tresses_avant` | kenza_f_cheveux_tresses_avant.png | 1024×1536 | Coiffure deux tresses de Kenza de face (garde-robe, essayage), mèches avant et frange, couleur de cheveux de référence unie sans reflets imprimés |
| `characters/kenza/kenza_f_cheveux_boucles_arriere` | kenza_f_cheveux_boucles_arriere.png | 1024×1536 | Coiffure boucles de Kenza de face (garde-robe, essayage), partie arrière (derrière le corps, pivot au sommet du crâne), couleur de cheveux de référence unie sans reflets imprimés |
| `characters/kenza/kenza_f_cheveux_boucles_avant` | kenza_f_cheveux_boucles_avant.png | 1024×1536 | Coiffure boucles de Kenza de face (garde-robe, essayage), mèches avant et frange, couleur de cheveux de référence unie sans reflets imprimés |
| `characters/kenza/kenza_f_cheveux_courts_arriere` | kenza_f_cheveux_courts_arriere.png | 1024×1536 | Coiffure cheveux courts de Kenza de face (garde-robe, essayage), partie arrière (derrière le corps, pivot au sommet du crâne), couleur de cheveux de référence unie sans reflets imprimés |
| `characters/kenza/kenza_f_cheveux_courts_avant` | kenza_f_cheveux_courts_avant.png | 1024×1536 | Coiffure cheveux courts de Kenza de face (garde-robe, essayage), mèches avant et frange, couleur de cheveux de référence unie sans reflets imprimés |
| `characters/kenza/kenza_f_yeux_mi_clos` | kenza_f_yeux_mi_clos.png | 1024×1536 | Yeux de Kenza de face (garde-robe, essayage) seuls, avec sourcils et une pastille de peau fondue autour (paupières comprises) : yeux mi-clos (paupières à moitié baissées) : clignement, tendresse, fatigue — posés exactement sur la tête sans traits |
| `characters/kenza/kenza_f_yeux_fermes` | kenza_f_yeux_fermes.png | 1024×1536 | Yeux de Kenza de face (garde-robe, essayage) seuls, avec sourcils et une pastille de peau fondue autour (paupières comprises) : yeux fermés en courbes douces vers le bas : clignement, sommeil — posés exactement sur la tête sans traits |
| `characters/kenza/kenza_f_yeux_joie` | kenza_f_yeux_joie.png | 1024×1536 | Yeux de Kenza de face (garde-robe, essayage) seuls, avec sourcils et une pastille de peau fondue autour (paupières comprises) : yeux en arcs fermés vers le haut (joie, rire) — posés exactement sur la tête sans traits |
| `characters/kenza/kenza_f_yeux_surpris` | kenza_f_yeux_surpris.png | 1024×1536 | Yeux de Kenza de face (garde-robe, essayage) seuls, avec sourcils et une pastille de peau fondue autour (paupières comprises) : yeux grands ouverts et ronds, sourcils levés (surprise, émerveillement) — posés exactement sur la tête sans traits |
| `characters/kenza/kenza_f_bouche_rire` | kenza_f_bouche_rire.png | 1024×1536 | Bouche de Kenza de face (garde-robe, essayage) seule, avec une pastille de peau fondue autour : bouche grande ouverte qui rit, dents du haut visibles (joie, rire) — posée exactement sur la tête sans traits |
| `characters/kenza/kenza_f_bouche_o` | kenza_f_bouche_o.png | 1024×1536 | Bouche de Kenza de face (garde-robe, essayage) seule, avec une pastille de peau fondue autour : bouche en petit o (surprise, son O/U) — posée exactement sur la tête sans traits |

#### 05.03 — couronnes et baguettes de Kenza

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : accessoire de princesse seul. Joindre la feuille de référence de Kenza validée (mêmes dorures).
Sujet : [SUJET]
Cadrage : objet centré, entier ; la couronne est vue comme posée sur une tête invisible ; la baguette est verticale, poignée en bas.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/kenza/kenza_couronne_diademe` | kenza_couronne_diademe.png | 1024×1024 | Accessoire de Kenza seul : diadème fin doré à trois pointes et petite pierre rose, vu de face légèrement en 3/4, centré |
| `characters/kenza/kenza_couronne_royale` | kenza_couronne_royale.png | 1024×1024 | Accessoire de Kenza seul : couronne royale dorée à cinq fleurons et pierres colorées, vu de face légèrement en 3/4, centré |
| `characters/kenza/kenza_couronne_fleurs` | kenza_couronne_fleurs.png | 1024×1024 | Accessoire de Kenza seul : couronne de petites fleurs roses, blanches et jaunes avec feuilles, vu de face légèrement en 3/4, centré |
| `characters/kenza/kenza_couronne_etoile` | kenza_couronne_etoile.png | 1024×1024 | Accessoire de Kenza seul : couronne dorée surmontée d'une grande étoile, vu de face légèrement en 3/4, centré |
| `characters/kenza/kenza_baguette_etoile` | kenza_baguette_etoile.png | 1024×1024 | Accessoire de Kenza seul : baguette magique fine à pointe en étoile dorée et ruban, vu de face légèrement en 3/4, centré |
| `characters/kenza/kenza_baguette_coeur` | kenza_baguette_coeur.png | 1024×1024 | Accessoire de Kenza seul : baguette magique à pointe en cœur rose, vu de face légèrement en 3/4, centré |
| `characters/kenza/kenza_baguette_lune` | kenza_baguette_lune.png | 1024×1024 | Accessoire de Kenza seul : baguette magique à pointe en croissant de lune argenté, vu de face légèrement en 3/4, centré |
| `characters/kenza/kenza_baguette_fleur` | kenza_baguette_fleur.png | 1024×1024 | Accessoire de Kenza seul : baguette magique à pointe en fleur à cinq pétales, vu de face légèrement en 3/4, centré |

#### 05.04.1b — variantes dessinées sur la toile de la pose Luna debout (joindre la pose validée et la feuille de référence)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : dessiner une variante sur la même toile que l'image de pose validée jointe.
Même toile, même taille, même échelle, même point d'attache que dans l'image de pose (épaule, sommet du crâne, visage ou cou au même endroit au pixel près). Dessine uniquement [SUJET]. Rien d'autre sur l'image. Même style, mêmes couleurs, même épaisseur de trait que la pose validée.
CONTRAINTES : image de 1536×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/luna/luna_tq_criniere_arriere_aec` | luna_tq_criniere_arriere_aec.png | 1536×1024 | Luna arc-en-ciel : mèches arrière de la crinière en mèches arc-en-ciel (rouge, orange, jaune, vert, bleu, violet doux), mêmes formes que les tons t1+t2 réunis |
| `characters/luna/luna_tq_criniere_avant_aec` | luna_tq_criniere_avant_aec.png | 1536×1024 | Luna arc-en-ciel : mèches avant de la crinière en mèches arc-en-ciel (rouge, orange, jaune, vert, bleu, violet doux), mêmes formes que les tons t1+t2 réunis |
| `characters/luna/luna_tq_queue_aec` | luna_tq_queue_aec.png | 1536×1024 | Luna arc-en-ciel : queue en mèches arc-en-ciel (rouge, orange, jaune, vert, bleu, violet doux), mêmes formes que les tons t1+t2 réunis |
| `characters/luna/luna_acc_noeud` | luna_acc_noeud.png | 1536×1024 | Accessoire de Luna seul : gros nœud rose posé à la base de la corne, dessiné sur la toile de Luna à sa place exacte (valeur bow du code) |
| `characters/luna/luna_acc_couronne` | luna_acc_couronne.png | 1536×1024 | Accessoire de Luna seul : petite couronne dorée posée devant la corne, dessiné sur la toile de Luna à sa place exacte (valeur crown du code) |
| `characters/luna/luna_acc_fleurs` | luna_acc_fleurs.png | 1536×1024 | Accessoire de Luna seul : couronne de fleurs autour des oreilles, dessiné sur la toile de Luna à sa place exacte (valeur flowerCrown du code) |
| `characters/luna/luna_acc_echarpe` | luna_acc_echarpe.png | 1536×1024 | Accessoire de Luna seul : écharpe tricotée rayée autour du cou, dessiné sur la toile de Luna à sa place exacte (valeur scarf du code) |
| `characters/luna/luna_acc_lunettes` | luna_acc_lunettes.png | 1536×1024 | Accessoire de Luna seul : petites lunettes rondes sur le museau, dessiné sur la toile de Luna à sa place exacte (valeur glasses du code) |
| `characters/luna/luna_acc_etoile` | luna_acc_etoile.png | 1536×1024 | Accessoire de Luna seul : étoile dorée brillante accrochée à la crinière, dessiné sur la toile de Luna à sa place exacte (valeur star du code) |

#### 05.04.2b — variantes dessinées sur la toile de la pose Luna en vol (joindre la pose validée et la feuille de référence)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Luna, petite licorne ronde et douce en 3D stylisée, aspect de peluche : pelage blanc très doux, légèrement rosé dans les ombres ; grosse tête ronde (environ 45 % de sa hauteur sans la corne) ; très grands yeux violet profond brillants à grands reflets blancs, longs cils noirs recourbés, fins sourcils bruns ; joues roses, museau rond rose pâle à petites narines, bouche souriante ; oreilles pointues à intérieur rose ; corne dorée torsadée et brillante ; crinière volumineuse en grosses boucles souples rose vif et lavande, une mèche lavande sur le front ; fleur rose à cœur doré piquée à la base d'une oreille ; collier doré fin à pendentif cœur violet serti d'or ; longue queue bouclée rose et lavande ; quatre pattes courtes et rondes, petits sabots dorés ; pas d'ailes.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : dessiner une variante sur la même toile que l'image de pose validée jointe.
Même toile, même taille, même échelle, même point d'attache que dans l'image de pose (épaule, sommet du crâne, visage ou cou au même endroit au pixel près). Dessine uniquement [SUJET]. Rien d'autre sur l'image. Même style, mêmes couleurs, même épaisseur de trait que la pose validée.
CONTRAINTES : image de 1536×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/luna/luna_vol_queue_aec` | luna_vol_queue_aec.png | 1536×1024 | Luna arc-en-ciel en vol : queue arc-en-ciel étirée, mêmes formes que luna_vol_queue_t1 + t2 |

### Palais des récompenses et Étincelle

#### 05.05.1 — composition entière de la scène palais_recompenses

Produit : `references/compositions/palais_recompenses_composition`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : décor entier d'un lieu du royaume, vu à hauteur d'enfant, en trois plans bien distincts. Joindre la vue type validée.
Sujet : Composition entière de la scène intérieure palais_recompenses (paysage 1536×1024) : Fond du palais des récompenses : grand hall doré et crème, colonnes, rideaux roses, coupole lumineuse / Plan médian du palais : présentoirs, vitrines et portants vides (les objets sont posés par Flutter), miroir ovale sans reflet de personnage / Premier plan du palais : tapis rond, coussins, rubans dans les coins bas
Composition : plans nettement séparés en profondeur (lointain, médian, premier plan) pour pouvoir les découper ; centre bas dégagé pour les
personnages ; éléments identifiables du lieu au centre.
CONTRAINTES : image de 1536×1024 px exactement (paysage, taille native), pleine et opaque. Tout élément important dans le rectangle central x 85→1451, y 166→857 (les bords peuvent être recadrés selon l'écran). Rien d'important dans la bande haute de 80 px ni dans le coin bas gauche (environ 150×150 px) : l'interface s'y place. Aucun texte, aucune lettre, aucun chiffre, aucune enseigne lisible. Lumière principale en haut à gauche. Pas de personnage.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 05.05.2 — plans de la scène palais_recompenses

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : isoler un plan du décor de la composition validée jointe.
Reprends exactement cette image : même toile 1536×1024, même position, même échelle. Garde uniquement : [SUJET]. Complète ce qui était caché
derrière les plans plus proches pour qu'aucun trou n'apparaisse quand les plans glissent légèrement (parallaxe). Efface tout le reste.
Pour le plan de fond (bg) seulement : image pleine et opaque ; pour les autres plans : fond transparent réel.
CONTRAINTES : 1536×1024 px exactement ; aucun texte, aucune lettre ; lumière en haut à gauche ; pas de personnage ; bord net sans halo.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `worlds/palais_recompenses/palais_recompenses_bg` | palais_recompenses_bg.png | 1536×1024 | Fond du palais des récompenses : grand hall doré et crème, colonnes, rideaux roses, coupole lumineuse |
| `worlds/palais_recompenses/palais_recompenses_mid` | palais_recompenses_mid.png | 1536×1024 | Plan médian du palais : présentoirs, vitrines et portants vides (les objets sont posés par Flutter), miroir ovale sans reflet de personnage |
| `worlds/palais_recompenses/palais_recompenses_near` | palais_recompenses_near.png | 1536×1024 | Premier plan du palais : tapis rond, coussins, rubans dans les coins bas |
| `worlds/palais_recompenses/palais_recompenses_jardin_bg` | palais_recompenses_jardin_bg.png | 1536×1024 | Jardin du palais en plein cadre, vu en légère plongée : grande pelouse douce et vide où l'on plante, allées de gravier claires sur les bords, haie arrondie au fond, ciel en haut sur 20 % |

#### 05.06 — jardin du palais (écran Jardin)

Produit : `worlds/palais_recompenses/palais_recompenses_jardin_bg`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : fond plein cadre de l'écran où l'enfant plante ses fleurs. Joindre la vue type validée.
Sujet : Jardin du palais en plein cadre, vu en légère plongée : grande pelouse douce et vide où l'on plante, allées de gravier claires sur les bords, haie arrondie au fond, ciel en haut sur 20 %
CONTRAINTES : image de 1536×1024 px exactement (paysage, taille native), pleine et opaque. Tout élément important dans le rectangle central x 85→1451, y 166→857 (les bords peuvent être recadrés selon l'écran). Rien d'important dans la bande haute de 80 px ni dans le coin bas gauche (environ 150×150 px) : l'interface s'y place. Aucun texte, aucune lettre, aucun chiffre, aucune enseigne lisible. Lumière principale en haut à gauche. Pas de personnage. La pelouse centrale doit rester uniforme et vide.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 05.07.1 — feuille de référence de etincelle

Produit : `references/etincelle_reference`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Étincelle, gardienne du palais des récompenses, en 3D stylisée douce : petite étoile or magique à cinq branches arrondies et brillantes, visage stylisé au centre à grands yeux, deux branches qui servent de bras.
Demande : feuille de personnage de référence (non destinée à l'application). Joindre la feuille de Kenza validée pour l'échelle et le style.
Sujet : Feuille de personnage de Étincelle la petite étoile : 3/4 vers la droite en pose neutre et en salut, rangée de têtes de ses expressions — respecte l'ADN court de ART_DIRECTION_REQUIREMENTS.md fiche D
CONTRAINTES : image de 1536×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Fond transparent ou blanc uni accepté pour cette feuille seulement.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 05.07.2 — image de pose entière de etincelle

Produit : `references/poses/etincelle_tq_pose`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Étincelle, gardienne du palais des récompenses, en 3D stylisée douce : petite étoile or magique à cinq branches arrondies et brillantes, visage stylisé au centre à grands yeux, deux branches qui servent de bras.
Demande : image de pose entière (servira à découper les calques). Joindre la feuille de référence validée.
Sujet : Image de pose entière de Étincelle de 3/4 vers la droite, pose neutre, sourire (Petite étoile jaune dorée à cinq branches arrondies, visage au centre). Personnage entier, centré, pieds ou base à 90 % de la hauteur, il remplit la toile en respectant la marge.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 05.07.3a — pièces isolées de la pose etincelle (joindre l'image de pose validée)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Étincelle, gardienne du palais des récompenses, en 3D stylisée douce : petite étoile or magique à cinq branches arrondies et brillantes, visage stylisé au centre à grands yeux, deux branches qui servent de bras.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : isoler une pièce de l'image de pose validée jointe.
Reprends exactement cette image : même toile, même taille, même position, même échelle. Garde uniquement [SUJET]. Complète la partie normalement cachée par les autres pièces sur environ 10 % de sa longueur (attache, haut du bras, cou, base des mèches) pour qu'elle puisse pivoter sans trou. Efface tout le reste. Ne change ni le style, ni les couleurs, ni l'épaisseur du trait, ni la position.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/pnj/etincelle/etincelle_tq_corps` | etincelle_tq_corps.png | 1024×1024 | Étincelle (Petite étoile jaune dorée à cinq branches arrondies, visage au centre) de 3/4 vers la droite : corps en étoile sans les deux bras-branches mobiles, à sa place exacte sur la toile de pose |
| `characters/pnj/etincelle/etincelle_tq_expr_sourire` | etincelle_tq_expr_sourire.png | 1024×1024 | Étincelle (Petite étoile jaune dorée à cinq branches arrondies, visage au centre) de 3/4 vers la droite : visage au centre : sourire, à sa place exacte sur la toile de pose |
| `characters/pnj/etincelle/etincelle_tq_bras_repos` | etincelle_tq_bras_repos.png | 1024×1024 | Étincelle (Petite étoile jaune dorée à cinq branches arrondies, visage au centre) de 3/4 vers la droite : bras-branches au repos, à sa place exacte sur la toile de pose |

#### 05.07.3b — variantes dessinées sur la toile de la pose etincelle (joindre la pose validée et la feuille de référence)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Étincelle, gardienne du palais des récompenses, en 3D stylisée douce : petite étoile or magique à cinq branches arrondies et brillantes, visage stylisé au centre à grands yeux, deux branches qui servent de bras.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : dessiner une variante sur la même toile que l'image de pose validée jointe.
Même toile, même taille, même échelle, même point d'attache que dans l'image de pose (épaule, sommet du crâne, visage ou cou au même endroit au pixel près). Dessine uniquement [SUJET]. Rien d'autre sur l'image. Même style, mêmes couleurs, même épaisseur de trait que la pose validée.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/pnj/etincelle/etincelle_tq_expr_parle` | etincelle_tq_expr_parle.png | 1024×1024 | Étincelle (Petite étoile jaune dorée à cinq branches arrondies, visage au centre) de 3/4 vers la droite : visage : parle, à sa place exacte sur la toile de pose |
| `characters/pnj/etincelle/etincelle_tq_expr_joie` | etincelle_tq_expr_joie.png | 1024×1024 | Étincelle (Petite étoile jaune dorée à cinq branches arrondies, visage au centre) de 3/4 vers la droite : visage : joie, à sa place exacte sur la toile de pose |
| `characters/pnj/etincelle/etincelle_tq_bras_salut` | etincelle_tq_bras_salut.png | 1024×1024 | Étincelle (Petite étoile jaune dorée à cinq branches arrondies, visage au centre) de 3/4 vers la droite : bras-branche qui salue, à sa place exacte sur la toile de pose |

## Lot 06 — Château de Kenza

#### 06.01.1 — composition entière de la scène chateau_kenza

Produit : `references/compositions/chateau_kenza_composition`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : décor entier d'un lieu du royaume, vu à hauteur d'enfant, en trois plans bien distincts. Joindre la vue type validée et le ciel commun validé (le décor se pose dessus, même horizon).
Sujet : Composition entière de la scène chateau_kenza (paysage 1536×1024) sur le ciel commun : Plan lointain du château de Kenza : collines vert tendre, bosquets ronds, petit lac lointain, vallée / Premier plan du château : allée pavée claire, bordures de fleurs, petits buissons ronds dans les coins, bas de l'image — centre bas dégagé pour les personnages
Composition : plans nettement séparés en profondeur (lointain, médian, premier plan) pour pouvoir les découper ; centre bas dégagé pour les
personnages ; éléments identifiables du lieu au centre.
CONTRAINTES : image de 1536×1024 px exactement (paysage, taille native), pleine et opaque. Tout élément important dans le rectangle central x 85→1451, y 166→857 (les bords peuvent être recadrés selon l'écran). Rien d'important dans la bande haute de 80 px ni dans le coin bas gauche (environ 150×150 px) : l'interface s'y place. Aucun texte, aucune lettre, aucun chiffre, aucune enseigne lisible. Lumière principale en haut à gauche. Pas de personnage.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 06.01.2 — plans de la scène chateau_kenza

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : isoler un plan du décor de la composition validée jointe.
Reprends exactement cette image : même toile 1536×1024, même position, même échelle. Garde uniquement : [SUJET]. Complète ce qui était caché
derrière les plans plus proches pour qu'aucun trou n'apparaisse quand les plans glissent légèrement (parallaxe). Efface tout le reste.
Pour le plan de fond (bg) seulement : image pleine et opaque ; pour les autres plans : fond transparent réel.
CONTRAINTES : 1536×1024 px exactement ; aucun texte, aucune lettre ; lumière en haut à gauche ; pas de personnage ; bord net sans halo.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `worlds/chateau_kenza/chateau_kenza_far` | chateau_kenza_far.png | 1536×1024 | Plan lointain du château de Kenza : collines vert tendre, bosquets ronds, petit lac lointain, vallée — fond transparent (le ciel est le plan commun ciel_royaume) |
| `worlds/chateau_kenza/chateau_kenza_near` | chateau_kenza_near.png | 1536×1024 | Premier plan du château : allée pavée claire, bordures de fleurs, petits buissons ronds dans les coins, bas de l'image — centre bas dégagé pour les personnages — fond transparent (le ciel est le plan commun ciel_royaume) |

#### 06.02 — image entière du château restauré

Produit : `references/poses/chateau_pose`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : château entier, objet seul, servira à découper les parties. Joindre la vue type et la composition du château validées.
Sujet : Image entière du château de Kenza entièrement restauré avec toutes ses décorations, sur sa colline, toile paysage 1536×1024, château centré dans la zone sûre Décorations visibles : fanions à cœurs et à étoiles, lanternes, jardinières, fontaine à vasques, arc-en-ciel, ballons, guirlande,
arbustes taillés, statue de licorne, étang aux cygnes, feu d'artifice dans le ciel.
CONTRAINTES : image de 1536×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 06.03 — parties restaurées et décorations du château

Joindre l'image entière du château validée. Les toits et les drapeaux en couleur unie claire (ils seront teintés selon le thème).

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : isoler une pièce de l'image de pose validée jointe.
Reprends exactement cette image : même toile, même taille, même position, même échelle. Garde uniquement [SUJET]. Complète la partie normalement cachée par les autres pièces sur environ 10 % de sa longueur (attache, haut du bras, cou, base des mèches) pour qu'elle puisse se superposer sans trou. Efface tout le reste. Ne change ni le style, ni les couleurs, ni l'épaisseur du trait, ni la position.
CONTRAINTES : image de 1536×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. La pièce sera superposée aux autres : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `worlds/chateau_kenza/chateau_socle` | chateau_socle.png | 1536×1024 | Colline herbeuse arrondie et douves d'eau claire sur lesquelles repose le château, sans le château |
| `worlds/chateau_kenza/chateau_partie_01_porte` | chateau_partie_01_porte.png | 1536×1024 | Partie restaurée n° 1 du château : La grande porte : porte ronde en bois et arche de pierre claire, seule, exactement à sa place sur la toile du château |
| `worlds/chateau_kenza/chateau_partie_02_mur_gauche` | chateau_partie_02_mur_gauche.png | 1536×1024 | Partie restaurée n° 2 du château : Le mur de gauche avec créneaux arrondis, seule, exactement à sa place sur la toile du château |
| `worlds/chateau_kenza/chateau_partie_03_mur_droite` | chateau_partie_03_mur_droite.png | 1536×1024 | Partie restaurée n° 3 du château : Le mur de droite avec créneaux arrondis, seule, exactement à sa place sur la toile du château |
| `worlds/chateau_kenza/chateau_partie_04_tour_gauche` | chateau_partie_04_tour_gauche.png | 1536×1024 | Partie restaurée n° 4 du château : La tour de gauche ronde (sans toit), seule, exactement à sa place sur la toile du château |
| `worlds/chateau_kenza/chateau_partie_05_tour_droite` | chateau_partie_05_tour_droite.png | 1536×1024 | Partie restaurée n° 5 du château : La tour de droite ronde (sans toit), seule, exactement à sa place sur la toile du château |
| `worlds/chateau_kenza/chateau_partie_06_donjon` | chateau_partie_06_donjon.png | 1536×1024 | Partie restaurée n° 6 du château : Le donjon central (sans toit), seule, exactement à sa place sur la toile du château |
| `worlds/chateau_kenza/chateau_partie_07_toits` | chateau_partie_07_toits.png | 1536×1024 | Partie restaurée n° 7 du château : Les toits coniques colorés de toutes les tours, couleur unie, seule, exactement à sa place sur la toile du château |
| `worlds/chateau_kenza/chateau_partie_08_fenetres` | chateau_partie_08_fenetres.png | 1536×1024 | Partie restaurée n° 8 du château : Les fenêtres lumineuses jaune doux de tout le château, seule, exactement à sa place sur la toile du château |
| `worlds/chateau_kenza/chateau_partie_09_pont_levis` | chateau_partie_09_pont_levis.png | 1536×1024 | Partie restaurée n° 9 du château : Le pont-levis en bois et ses chaînes dorées, seule, exactement à sa place sur la toile du château |
| `worlds/chateau_kenza/chateau_partie_10_drapeaux` | chateau_partie_10_drapeaux.png | 1536×1024 | Partie restaurée n° 10 du château : Les drapeaux unis (sans emblème) au sommet des toits, seule, exactement à sa place sur la toile du château |
| `worlds/chateau_kenza/chateau_partie_11_fontaine` | chateau_partie_11_fontaine.png | 1536×1024 | Partie restaurée n° 11 du château : La fontaine du jardin devant le château, seule, exactement à sa place sur la toile du château |
| `worlds/chateau_kenza/chateau_partie_12_arc_en_ciel` | chateau_partie_12_arc_en_ciel.png | 1536×1024 | Partie restaurée n° 12 du château : L'arc-en-ciel au-dessus du château, alpha partiel, seule, exactement à sa place sur la toile du château |
| `items/decorations_chateau/flags_hearts` | flags_hearts.png | 1536×1024 | Décoration du château « Drapeaux cœurs : guirlande de fanions roses ornés de cœurs entre les tours » (clé flags_hearts de castleDecorationKeys), seule, à sa place exacte sur la toile du château |
| `items/decorations_chateau/flags_stars` | flags_stars.png | 1536×1024 | Décoration du château « Drapeaux étoiles : fanions bleus ornés d'étoiles dorées » (clé flags_stars de castleDecorationKeys), seule, à sa place exacte sur la toile du château |
| `items/decorations_chateau/lanterns` | lanterns.png | 1536×1024 | Décoration du château « Lanternes rondes dorées suspendues le long des murs » (clé lanterns de castleDecorationKeys), seule, à sa place exacte sur la toile du château |
| `items/decorations_chateau/flower_boxes` | flower_boxes.png | 1536×1024 | Décoration du château « Jardinières fleuries sous les fenêtres » (clé flower_boxes de castleDecorationKeys), seule, à sa place exacte sur la toile du château |
| `items/decorations_chateau/fountain` | fountain.png | 1536×1024 | Décoration du château « Fontaine décorative à vasques superposées sur la pelouse de droite » (clé fountain de castleDecorationKeys), seule, à sa place exacte sur la toile du château |
| `items/decorations_chateau/rainbow` | rainbow.png | 1536×1024 | Décoration du château « Petit arc-en-ciel décoratif qui part d'un nuage à gauche » (clé rainbow de castleDecorationKeys), seule, à sa place exacte sur la toile du château |
| `items/decorations_chateau/fireworks` | fireworks.png | 1536×1024 | Décoration du château « Bouquets de feu d'artifice figés dans le ciel, étoiles colorées » (clé fireworks de castleDecorationKeys), seule, à sa place exacte sur la toile du château |
| `items/decorations_chateau/balloons` | balloons.png | 1536×1024 | Décoration du château « Grappe de ballons colorés attachée à la tour de droite » (clé balloons de castleDecorationKeys), seule, à sa place exacte sur la toile du château |
| `items/decorations_chateau/garland` | garland.png | 1536×1024 | Décoration du château « Guirlande de fleurs et rubans au-dessus de la grande porte » (clé garland de castleDecorationKeys), seule, à sa place exacte sur la toile du château |
| `items/decorations_chateau/topiary` | topiary.png | 1536×1024 | Décoration du château « Arbustes taillés en boules et en cœur de chaque côté de l'allée » (clé topiary de castleDecorationKeys), seule, à sa place exacte sur la toile du château |
| `items/decorations_chateau/statue_unicorn` | statue_unicorn.png | 1536×1024 | Décoration du château « Statue de licorne en pierre claire sur un socle rond » (clé statue_unicorn de castleDecorationKeys), seule, à sa place exacte sur la toile du château |
| `items/decorations_chateau/pond_swans` | pond_swans.png | 1536×1024 | Décoration du château « Étang aux cygnes : petit étang rond avec deux cygnes blancs » (clé pond_swans de castleDecorationKeys), seule, à sa place exacte sur la toile du château |

#### 06.04 — château non restauré

Produit : `worlds/chateau_kenza/chateau_ruine`.

Joindre l'image entière du château validée : la ruine doit rester sous l'emprise du château restauré (chaque partie restaurée la recouvre).

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : dessiner une variante sur la même toile que l'image de pose validée jointe.
Même toile, même taille, même échelle, même point d'attache que dans l'image de pose (épaule, sommet du crâne, visage ou cou au même endroit au pixel près). Dessine uniquement Le château non restauré en une seule image, pâle et un peu abîmé mais jamais sinistre : murs et tours plus bas, pierres manquantes arrondies, échafaudage de bois, lierre doux — même emprise que le château restauré pour être recouvert par les parties restaurées. Rien d'autre sur l'image. Même style, mêmes couleurs, même épaisseur de trait que la pose validée.
CONTRAINTES : image de 1536×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 06.05 — support de jeu du château

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : élément de mini-jeu seul, sans aucun texte (les lettres, mots et nombres sont ajoutés par l'application). Joindre la composition
du monde validée et la planche d'objets validée.
Sujet : [SUJET]
Cadrage : élément centré ; s'il est recoloré par l'application, couleur claire unie sans motif ; s'il porte une lettre ou un mot, zone
centrale unie et dégagée.
CONTRAINTES : taille de la colonne « Toile » exactement ; fond transparent réel ; marge vide de 64 px sauf indication contraire du sujet
(bande raccordable bord à bord) ; aucun texte, lettre ni chiffre ; lumière en haut à gauche ; pas d'ombre au sol.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `games/ordres_reine/ordres_reine_tapis` | ordres_reine_tapis.png | 1536×1024 | Grand tapis royal rouge et or vu de haut, franges, motif sobre en bordure seulement, centre uni (la grille d'objets est posée par Flutter) |

## Lot 07 — Jardin des lettres et forêt des sons

#### 07.01.1 — composition entière de la scène jardin_lettres

Produit : `references/compositions/jardin_lettres_composition`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : décor entier d'un lieu du royaume, vu à hauteur d'enfant, en trois plans bien distincts. Joindre la vue type validée et le ciel commun validé (le décor se pose dessus, même horizon).
Sujet : Composition entière de la scène jardin_lettres (paysage 1536×1024) sur le ciel commun : Plan lointain du jardin des lettres : haies arrondies, arbres fruitiers ronds, serre de verre lointaine / Plan médian du jardin : arche de roses, parterres de grandes fleurs (sans lettres dessinées), cabane de Monsieur Radis, petit étang à gauche / Premier plan du jardin : herbe, pierres plates, arrosoir posé, fleurs dans les coins bas — centre bas dégagé
Composition : plans nettement séparés en profondeur (lointain, médian, premier plan) pour pouvoir les découper ; centre bas dégagé pour les
personnages ; éléments identifiables du lieu au centre.
CONTRAINTES : image de 1536×1024 px exactement (paysage, taille native), pleine et opaque. Tout élément important dans le rectangle central x 85→1451, y 166→857 (les bords peuvent être recadrés selon l'écran). Rien d'important dans la bande haute de 80 px ni dans le coin bas gauche (environ 150×150 px) : l'interface s'y place. Aucun texte, aucune lettre, aucun chiffre, aucune enseigne lisible. Lumière principale en haut à gauche. Pas de personnage.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 07.01.2 — plans de la scène jardin_lettres

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : isoler un plan du décor de la composition validée jointe.
Reprends exactement cette image : même toile 1536×1024, même position, même échelle. Garde uniquement : [SUJET]. Complète ce qui était caché
derrière les plans plus proches pour qu'aucun trou n'apparaisse quand les plans glissent légèrement (parallaxe). Efface tout le reste.
Pour le plan de fond (bg) seulement : image pleine et opaque ; pour les autres plans : fond transparent réel.
CONTRAINTES : 1536×1024 px exactement ; aucun texte, aucune lettre ; lumière en haut à gauche ; pas de personnage ; bord net sans halo.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `worlds/jardin_lettres/jardin_lettres_far` | jardin_lettres_far.png | 1536×1024 | Plan lointain du jardin des lettres : haies arrondies, arbres fruitiers ronds, serre de verre lointaine — fond transparent (le ciel est le plan commun ciel_royaume) |
| `worlds/jardin_lettres/jardin_lettres_mid` | jardin_lettres_mid.png | 1536×1024 | Plan médian du jardin : arche de roses, parterres de grandes fleurs (sans lettres dessinées), cabane de Monsieur Radis, petit étang à gauche — fond transparent (le ciel est le plan commun ciel_royaume) |
| `worlds/jardin_lettres/jardin_lettres_near` | jardin_lettres_near.png | 1536×1024 | Premier plan du jardin : herbe, pierres plates, arrosoir posé, fleurs dans les coins bas — centre bas dégagé — fond transparent (le ciel est le plan commun ciel_royaume) |

#### 07.02.1 — composition entière de la scène foret_sons

Produit : `references/compositions/foret_sons_composition`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : décor entier d'un lieu du royaume, vu à hauteur d'enfant, en trois plans bien distincts. Joindre la vue type validée et le ciel commun validé (le décor se pose dessus, même horizon).
Sujet : Composition entière de la scène foret_sons (paysage 1536×1024) sur le ciel commun : Plan lointain de la forêt des sons : troncs ronds et feuillages en boules dans une brume verte lumineuse, rayons doux / Plan médian de la forêt : grands arbres arrondis, gros champignons à pois, arbre creux d'où Pistache peut sortir, clairière centrale / Premier plan de la forêt : fougères, mousse, petits champignons, racines dans les coins bas — centre bas dégagé
Composition : plans nettement séparés en profondeur (lointain, médian, premier plan) pour pouvoir les découper ; centre bas dégagé pour les
personnages ; éléments identifiables du lieu au centre.
CONTRAINTES : image de 1536×1024 px exactement (paysage, taille native), pleine et opaque. Tout élément important dans le rectangle central x 85→1451, y 166→857 (les bords peuvent être recadrés selon l'écran). Rien d'important dans la bande haute de 80 px ni dans le coin bas gauche (environ 150×150 px) : l'interface s'y place. Aucun texte, aucune lettre, aucun chiffre, aucune enseigne lisible. Lumière principale en haut à gauche. Pas de personnage.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 07.02.2 — plans de la scène foret_sons

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : isoler un plan du décor de la composition validée jointe.
Reprends exactement cette image : même toile 1536×1024, même position, même échelle. Garde uniquement : [SUJET]. Complète ce qui était caché
derrière les plans plus proches pour qu'aucun trou n'apparaisse quand les plans glissent légèrement (parallaxe). Efface tout le reste.
Pour le plan de fond (bg) seulement : image pleine et opaque ; pour les autres plans : fond transparent réel.
CONTRAINTES : 1536×1024 px exactement ; aucun texte, aucune lettre ; lumière en haut à gauche ; pas de personnage ; bord net sans halo.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `worlds/foret_sons/foret_sons_far` | foret_sons_far.png | 1536×1024 | Plan lointain de la forêt des sons : troncs ronds et feuillages en boules dans une brume verte lumineuse, rayons doux — fond transparent (le ciel est le plan commun ciel_royaume) |
| `worlds/foret_sons/foret_sons_mid` | foret_sons_mid.png | 1536×1024 | Plan médian de la forêt : grands arbres arrondis, gros champignons à pois, arbre creux d'où Pistache peut sortir, clairière centrale — fond transparent (le ciel est le plan commun ciel_royaume) |
| `worlds/foret_sons/foret_sons_near` | foret_sons_near.png | 1536×1024 | Premier plan de la forêt : fougères, mousse, petits champignons, racines dans les coins bas — centre bas dégagé — fond transparent (le ciel est le plan commun ciel_royaume) |

#### 07.03.1 — feuille de référence de radis

Produit : `references/radis_reference`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Monsieur Radis, gardien du jardin des lettres, en 3D stylisée douce : radis rose rond et brillant avec des fanes vertes en guise de cheveux, grands yeux expressifs, joues roses, petits bras et petits pieds, tablier de jardinier vert féerique, chapeau de paille ; air accueillant.
Demande : feuille de personnage de référence (non destinée à l'application). Joindre la feuille de Kenza validée pour l'échelle et le style.
Sujet : Feuille de personnage de Monsieur Radis : 3/4 vers la droite en pose neutre et en salut, rangée de têtes de ses expressions — respecte l'ADN court de ART_DIRECTION_REQUIREMENTS.md fiche D
CONTRAINTES : image de 1536×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Fond transparent ou blanc uni accepté pour cette feuille seulement.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 07.03.2 — image de pose entière de radis

Produit : `references/poses/radis_tq_pose`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Monsieur Radis, gardien du jardin des lettres, en 3D stylisée douce : radis rose rond et brillant avec des fanes vertes en guise de cheveux, grands yeux expressifs, joues roses, petits bras et petits pieds, tablier de jardinier vert féerique, chapeau de paille ; air accueillant.
Demande : image de pose entière (servira à découper les calques). Joindre la feuille de référence validée.
Sujet : Image de pose entière de Monsieur Radis de 3/4 vers la droite, pose neutre, sourire (Radis rose rond, fanes vertes en cheveux, petits bras et pieds, tablier de jardinier, chapeau de paille). Personnage entier, centré, pieds ou base à 90 % de la hauteur, il remplit la toile en respectant la marge.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 07.03.3a — pièces isolées de la pose radis (joindre l'image de pose validée)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Monsieur Radis, gardien du jardin des lettres, en 3D stylisée douce : radis rose rond et brillant avec des fanes vertes en guise de cheveux, grands yeux expressifs, joues roses, petits bras et petits pieds, tablier de jardinier vert féerique, chapeau de paille ; air accueillant.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : isoler une pièce de l'image de pose validée jointe.
Reprends exactement cette image : même toile, même taille, même position, même échelle. Garde uniquement [SUJET]. Complète la partie normalement cachée par les autres pièces sur environ 10 % de sa longueur (attache, haut du bras, cou, base des mèches) pour qu'elle puisse pivoter sans trou. Efface tout le reste. Ne change ni le style, ni les couleurs, ni l'épaisseur du trait, ni la position.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/pnj/radis/radis_tq_corps` | radis_tq_corps.png | 1024×1024 | Monsieur Radis (Radis rose rond, fanes vertes en cheveux, petits bras et pieds, tablier de jardinier, chapeau de paille) de 3/4 vers la droite : corps sans tête ni bras ou ailes mobiles, à sa place exacte sur la toile de pose |
| `characters/pnj/radis/radis_tq_tete` | radis_tq_tete.png | 1024×1024 | Monsieur Radis (Radis rose rond, fanes vertes en cheveux, petits bras et pieds, tablier de jardinier, chapeau de paille) de 3/4 vers la droite : tête sans traits du visage, cou complété, à sa place exacte sur la toile de pose |
| `characters/pnj/radis/radis_tq_expr_sourire` | radis_tq_expr_sourire.png | 1024×1024 | Monsieur Radis (Radis rose rond, fanes vertes en cheveux, petits bras et pieds, tablier de jardinier, chapeau de paille) de 3/4 vers la droite : visage : sourire, à sa place exacte sur la toile de pose |
| `characters/pnj/radis/radis_tq_bras_repos` | radis_tq_bras_repos.png | 1024×1024 | Monsieur Radis (Radis rose rond, fanes vertes en cheveux, petits bras et pieds, tablier de jardinier, chapeau de paille) de 3/4 vers la droite : bras au repos tenant un arrosoir, à sa place exacte sur la toile de pose |

#### 07.03.3b — variantes dessinées sur la toile de la pose radis (joindre la pose validée et la feuille de référence)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Monsieur Radis, gardien du jardin des lettres, en 3D stylisée douce : radis rose rond et brillant avec des fanes vertes en guise de cheveux, grands yeux expressifs, joues roses, petits bras et petits pieds, tablier de jardinier vert féerique, chapeau de paille ; air accueillant.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : dessiner une variante sur la même toile que l'image de pose validée jointe.
Même toile, même taille, même échelle, même point d'attache que dans l'image de pose (épaule, sommet du crâne, visage ou cou au même endroit au pixel près). Dessine uniquement [SUJET]. Rien d'autre sur l'image. Même style, mêmes couleurs, même épaisseur de trait que la pose validée.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/pnj/radis/radis_tq_expr_parle` | radis_tq_expr_parle.png | 1024×1024 | Monsieur Radis (Radis rose rond, fanes vertes en cheveux, petits bras et pieds, tablier de jardinier, chapeau de paille) de 3/4 vers la droite : visage : bouche ouverte qui parle, à sa place exacte sur la toile de pose |
| `characters/pnj/radis/radis_tq_expr_joie` | radis_tq_expr_joie.png | 1024×1024 | Monsieur Radis (Radis rose rond, fanes vertes en cheveux, petits bras et pieds, tablier de jardinier, chapeau de paille) de 3/4 vers la droite : visage : joie, yeux en arcs, à sa place exacte sur la toile de pose |
| `characters/pnj/radis/radis_tq_bras_salut` | radis_tq_bras_salut.png | 1024×1024 | Monsieur Radis (Radis rose rond, fanes vertes en cheveux, petits bras et pieds, tablier de jardinier, chapeau de paille) de 3/4 vers la droite : bras levé qui salue (pivot à l'épaule), à sa place exacte sur la toile de pose |

#### 07.04.1 — feuille de référence de pistache

Produit : `references/pistache_reference`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Pistache, bébé dragon de la forêt des sons, en 3D stylisée douce : petit dragon rond vert pistache, ventre crème, petites ailes arrondies, crête ronde et souple, très grands yeux gentils, joues roses, dents rondes ou absentes, aucune griffe ; air très gentil et un peu maladroit.
Demande : feuille de personnage de référence (non destinée à l'application). Joindre la feuille de Kenza validée pour l'échelle et le style.
Sujet : Feuille de personnage de Pistache : 3/4 vers la droite en pose neutre et en salut, rangée de têtes de ses expressions — respecte l'ADN court de ART_DIRECTION_REQUIREMENTS.md fiche D
CONTRAINTES : image de 1536×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Fond transparent ou blanc uni accepté pour cette feuille seulement.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 07.04.2 — image de pose entière de pistache

Produit : `references/poses/pistache_tq_pose`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Pistache, bébé dragon de la forêt des sons, en 3D stylisée douce : petit dragon rond vert pistache, ventre crème, petites ailes arrondies, crête ronde et souple, très grands yeux gentils, joues roses, dents rondes ou absentes, aucune griffe ; air très gentil et un peu maladroit.
Demande : image de pose entière (servira à découper les calques). Joindre la feuille de référence validée.
Sujet : Image de pose entière de Pistache de 3/4 vers la droite, pose neutre, sourire (Bébé dragon vert pistache, ventre crème, petites ailes, crête ronde, joues roses, dents rondes). Personnage entier, centré, pieds ou base à 90 % de la hauteur, il remplit la toile en respectant la marge.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 07.04.3a — pièces isolées de la pose pistache (joindre l'image de pose validée)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Pistache, bébé dragon de la forêt des sons, en 3D stylisée douce : petit dragon rond vert pistache, ventre crème, petites ailes arrondies, crête ronde et souple, très grands yeux gentils, joues roses, dents rondes ou absentes, aucune griffe ; air très gentil et un peu maladroit.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : isoler une pièce de l'image de pose validée jointe.
Reprends exactement cette image : même toile, même taille, même position, même échelle. Garde uniquement [SUJET]. Complète la partie normalement cachée par les autres pièces sur environ 10 % de sa longueur (attache, haut du bras, cou, base des mèches) pour qu'elle puisse pivoter sans trou. Efface tout le reste. Ne change ni le style, ni les couleurs, ni l'épaisseur du trait, ni la position.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/pnj/pistache/pistache_tq_corps` | pistache_tq_corps.png | 1024×1024 | Pistache (Bébé dragon vert pistache, ventre crème, petites ailes, crête ronde, joues roses, dents rondes) de 3/4 vers la droite : corps sans tête, bras, queue ni ailes, à sa place exacte sur la toile de pose |
| `characters/pnj/pistache/pistache_tq_tete` | pistache_tq_tete.png | 1024×1024 | Pistache (Bébé dragon vert pistache, ventre crème, petites ailes, crête ronde, joues roses, dents rondes) de 3/4 vers la droite : tête sans traits, à sa place exacte sur la toile de pose |
| `characters/pnj/pistache/pistache_tq_expr_sourire` | pistache_tq_expr_sourire.png | 1024×1024 | Pistache (Bébé dragon vert pistache, ventre crème, petites ailes, crête ronde, joues roses, dents rondes) de 3/4 vers la droite : visage : sourire, à sa place exacte sur la toile de pose |
| `characters/pnj/pistache/pistache_tq_bras_repos` | pistache_tq_bras_repos.png | 1024×1024 | Pistache (Bébé dragon vert pistache, ventre crème, petites ailes, crête ronde, joues roses, dents rondes) de 3/4 vers la droite : petit bras au repos, à sa place exacte sur la toile de pose |
| `characters/pnj/pistache/pistache_tq_queue` | pistache_tq_queue.png | 1024×1024 | Pistache (Bébé dragon vert pistache, ventre crème, petites ailes, crête ronde, joues roses, dents rondes) de 3/4 vers la droite : queue seule (pivot à la base), à sa place exacte sur la toile de pose |
| `characters/pnj/pistache/pistache_tq_ailes` | pistache_tq_ailes.png | 1024×1024 | Pistache (Bébé dragon vert pistache, ventre crème, petites ailes, crête ronde, joues roses, dents rondes) de 3/4 vers la droite : petites ailes seules, à sa place exacte sur la toile de pose |

#### 07.04.3b — variantes dessinées sur la toile de la pose pistache (joindre la pose validée et la feuille de référence)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Pistache, bébé dragon de la forêt des sons, en 3D stylisée douce : petit dragon rond vert pistache, ventre crème, petites ailes arrondies, crête ronde et souple, très grands yeux gentils, joues roses, dents rondes ou absentes, aucune griffe ; air très gentil et un peu maladroit.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : dessiner une variante sur la même toile que l'image de pose validée jointe.
Même toile, même taille, même échelle, même point d'attache que dans l'image de pose (épaule, sommet du crâne, visage ou cou au même endroit au pixel près). Dessine uniquement [SUJET]. Rien d'autre sur l'image. Même style, mêmes couleurs, même épaisseur de trait que la pose validée.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/pnj/pistache/pistache_tq_expr_parle` | pistache_tq_expr_parle.png | 1024×1024 | Pistache (Bébé dragon vert pistache, ventre crème, petites ailes, crête ronde, joues roses, dents rondes) de 3/4 vers la droite : visage : parle, à sa place exacte sur la toile de pose |
| `characters/pnj/pistache/pistache_tq_expr_miam` | pistache_tq_expr_miam.png | 1024×1024 | Pistache (Bébé dragon vert pistache, ventre crème, petites ailes, crête ronde, joues roses, dents rondes) de 3/4 vers la droite : visage : gueule grande ouverte qui croque (dents rondes), à sa place exacte sur la toile de pose |
| `characters/pnj/pistache/pistache_tq_expr_hoquet` | pistache_tq_expr_hoquet.png | 1024×1024 | Pistache (Bébé dragon vert pistache, ventre crème, petites ailes, crête ronde, joues roses, dents rondes) de 3/4 vers la droite : visage : hoquet, joues gonflées, petite bulle rose, à sa place exacte sur la toile de pose |
| `characters/pnj/pistache/pistache_tq_bras_salut` | pistache_tq_bras_salut.png | 1024×1024 | Pistache (Bébé dragon vert pistache, ventre crème, petites ailes, crête ronde, joues roses, dents rondes) de 3/4 vers la droite : petit bras qui salue, à sa place exacte sur la toile de pose |

#### 07.05 — objets de jeu et de progression du lot

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : élément de mini-jeu seul, sans aucun texte (les lettres, mots et nombres sont ajoutés par l'application). Joindre la composition
du monde validée et la planche d'objets validée.
Sujet : [SUJET]
Cadrage : élément centré ; s'il est recoloré par l'application, couleur claire unie sans motif ; s'il porte une lettre ou un mot, zone
centrale unie et dégagée.
CONTRAINTES : taille de la colonne « Toile » exactement ; fond transparent réel ; marge vide de 64 px sauf indication contraire du sujet
(bande raccordable bord à bord) ; aucun texte, lettre ni chiffre ; lumière en haut à gauche ; pas d'ombre au sol.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `worlds/jardin_lettres/jardin_lettres_fleur_bouton` | jardin_lettres_fleur_bouton.png | 1024×1024 | Grande fleur-lettre fermée en bouton, tige et deux feuilles, pétales serrés de couleur unie (la lettre est ajoutée par Flutter) |
| `worlds/jardin_lettres/jardin_lettres_fleur_ouverte` | jardin_lettres_fleur_ouverte.png | 1024×1024 | Même fleur-lettre ouverte, grands pétales ronds épanouis, cœur clair vide au centre pour la lettre dessinée par Flutter — même tige et même position que le bouton |
| `games/peche_lettres/peche_lettres_etang` | peche_lettres_etang.png | 1536×1024 | Surface d'étang vue depuis la berge en bas de l'image : eau bleu-vert calme, nénuphars, roseaux sur les côtés, reflets — haut de l'image transparent (le décor du jardin reste visible) |
| `games/peche_lettres/peche_lettres_canne` | peche_lettres_canne.png | 1024×1024 | Canne à pêche en bambou clair avec moulinet doré, tenue en diagonale, sans fil (le fil et l'hameçon sont dessinés par Flutter) |
| `games/commun/carte_dos` | carte_dos.png | 1024×1024 | Dos de carte de memory : carte arrondie violet doux, cadre doré, couronne au centre et deux petites étoiles dans les coins |
| `games/foret_rimes/foret_rimes_champignon` | foret_rimes_champignon.png | 1024×1024 | Gros champignon chantant au chapeau rond uni sans pois, petite bouche ronde qui chante sous le chapeau, porte la carte du mot |
| `games/labyrinthe/labyrinthe_pierre` | labyrinthe_pierre.png | 1024×1024 | Pierre de gué plate et ronde, dessus clair uni où Flutter écrit le mot ou pose l'image |
| `games/labyrinthe/labyrinthe_eau` | labyrinthe_eau.png | 1536×1024 | Nappe d'eau de ruisseau vue de haut, bleu clair, reflets ronds, bords de mousse sur le pourtour |

## Lot 08 — Gare des syllabes et académie

#### 08.01.1 — composition entière de la scène gare_syllabes

Produit : `references/compositions/gare_syllabes_composition`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : décor entier d'un lieu du royaume, vu à hauteur d'enfant, en trois plans bien distincts. Joindre la vue type validée et le ciel commun validé (le décor se pose dessus, même horizon).
Sujet : Composition entière de la scène gare_syllabes (paysage 1536×1024) sur le ciel commun : Plan lointain de la gare : collines, viaduc de pierre arrondi, nuages de fumée ronde lointains / Plan médian de la gare : quai couvert à colonnes, horloge ronde sans chiffres ni aiguilles (Flutter les dessine), banc, lanternes, sans aucune inscription / Premier plan de la gare : bord du quai, valises rondes, bac de fleurs — centre bas dégagé pour le train
Composition : plans nettement séparés en profondeur (lointain, médian, premier plan) pour pouvoir les découper ; centre bas dégagé pour les
personnages ; éléments identifiables du lieu au centre.
CONTRAINTES : image de 1536×1024 px exactement (paysage, taille native), pleine et opaque. Tout élément important dans le rectangle central x 85→1451, y 166→857 (les bords peuvent être recadrés selon l'écran). Rien d'important dans la bande haute de 80 px ni dans le coin bas gauche (environ 150×150 px) : l'interface s'y place. Aucun texte, aucune lettre, aucun chiffre, aucune enseigne lisible. Lumière principale en haut à gauche. Pas de personnage.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 08.01.2 — plans de la scène gare_syllabes

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : isoler un plan du décor de la composition validée jointe.
Reprends exactement cette image : même toile 1536×1024, même position, même échelle. Garde uniquement : [SUJET]. Complète ce qui était caché
derrière les plans plus proches pour qu'aucun trou n'apparaisse quand les plans glissent légèrement (parallaxe). Efface tout le reste.
Pour le plan de fond (bg) seulement : image pleine et opaque ; pour les autres plans : fond transparent réel.
CONTRAINTES : 1536×1024 px exactement ; aucun texte, aucune lettre ; lumière en haut à gauche ; pas de personnage ; bord net sans halo.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `worlds/gare_syllabes/gare_syllabes_far` | gare_syllabes_far.png | 1536×1024 | Plan lointain de la gare : collines, viaduc de pierre arrondi, nuages de fumée ronde lointains — fond transparent (le ciel est le plan commun ciel_royaume) |
| `worlds/gare_syllabes/gare_syllabes_mid` | gare_syllabes_mid.png | 1536×1024 | Plan médian de la gare : quai couvert à colonnes, horloge ronde sans chiffres ni aiguilles (Flutter les dessine), banc, lanternes, sans aucune inscription — fond transparent (le ciel est le plan commun ciel_royaume) |
| `worlds/gare_syllabes/gare_syllabes_near` | gare_syllabes_near.png | 1536×1024 | Premier plan de la gare : bord du quai, valises rondes, bac de fleurs — centre bas dégagé pour le train — fond transparent (le ciel est le plan commun ciel_royaume) |

#### 08.02.1 — composition entière de la scène academie_ecriture

Produit : `references/compositions/academie_ecriture_composition`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : décor entier d'un lieu du royaume, vu à hauteur d'enfant, en trois plans bien distincts. Joindre la vue type validée.
Sujet : Composition entière de la scène intérieure academie_ecriture (paysage 1536×1024) : Fond de l'académie de magie de l'écriture : grande salle ronde aux murs lilas, hautes fenêtres en arc, ciel étoilé doux derrière / Plan médian de l'académie : grands tableaux vierges (les lettres lumineuses sont dessinées par Flutter), pupitres ronds, plumes géantes dans un pot, étagère d'encriers sans étiquettes / Premier plan de l'académie : bord de pupitre, livres fermés sans titre, chandelier dans les coins bas
Composition : plans nettement séparés en profondeur (lointain, médian, premier plan) pour pouvoir les découper ; centre bas dégagé pour les
personnages ; éléments identifiables du lieu au centre.
CONTRAINTES : image de 1536×1024 px exactement (paysage, taille native), pleine et opaque. Tout élément important dans le rectangle central x 85→1451, y 166→857 (les bords peuvent être recadrés selon l'écran). Rien d'important dans la bande haute de 80 px ni dans le coin bas gauche (environ 150×150 px) : l'interface s'y place. Aucun texte, aucune lettre, aucun chiffre, aucune enseigne lisible. Lumière principale en haut à gauche. Pas de personnage.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 08.02.2 — plans de la scène academie_ecriture

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : isoler un plan du décor de la composition validée jointe.
Reprends exactement cette image : même toile 1536×1024, même position, même échelle. Garde uniquement : [SUJET]. Complète ce qui était caché
derrière les plans plus proches pour qu'aucun trou n'apparaisse quand les plans glissent légèrement (parallaxe). Efface tout le reste.
Pour le plan de fond (bg) seulement : image pleine et opaque ; pour les autres plans : fond transparent réel.
CONTRAINTES : 1536×1024 px exactement ; aucun texte, aucune lettre ; lumière en haut à gauche ; pas de personnage ; bord net sans halo.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `worlds/academie_ecriture/academie_ecriture_bg` | academie_ecriture_bg.png | 1536×1024 | Fond de l'académie de magie de l'écriture : grande salle ronde aux murs lilas, hautes fenêtres en arc, ciel étoilé doux derrière |
| `worlds/academie_ecriture/academie_ecriture_mid` | academie_ecriture_mid.png | 1536×1024 | Plan médian de l'académie : grands tableaux vierges (les lettres lumineuses sont dessinées par Flutter), pupitres ronds, plumes géantes dans un pot, étagère d'encriers sans étiquettes |
| `worlds/academie_ecriture/academie_ecriture_near` | academie_ecriture_near.png | 1536×1024 | Premier plan de l'académie : bord de pupitre, livres fermés sans titre, chandelier dans les coins bas |

#### 08.03.1 — feuille de référence de tchoutchou

Produit : `references/tchoutchou_reference`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Chef Tchou-Tchou, chef de gare des syllabes, en 3D stylisée douce : blaireau rond et jovial au pelage gris et blanc, grands yeux expressifs, casquette de chef de gare bleue sans aucune inscription, veste bleue à boutons dorés, sifflet doré.
Demande : feuille de personnage de référence (non destinée à l'application). Joindre la feuille de Kenza validée pour l'échelle et le style.
Sujet : Feuille de personnage de Chef Tchou-Tchou : 3/4 vers la droite en pose neutre et en salut, rangée de têtes de ses expressions — respecte l'ADN court de ART_DIRECTION_REQUIREMENTS.md fiche D
CONTRAINTES : image de 1536×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Fond transparent ou blanc uni accepté pour cette feuille seulement.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 08.03.2 — image de pose entière de tchoutchou

Produit : `references/poses/tchoutchou_tq_pose`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Chef Tchou-Tchou, chef de gare des syllabes, en 3D stylisée douce : blaireau rond et jovial au pelage gris et blanc, grands yeux expressifs, casquette de chef de gare bleue sans aucune inscription, veste bleue à boutons dorés, sifflet doré.
Demande : image de pose entière (servira à découper les calques). Joindre la feuille de référence validée.
Sujet : Image de pose entière de Chef Tchou-Tchou de 3/4 vers la droite, pose neutre, sourire (Blaireau rond, casquette de chef de gare sans inscription, veste bleue à boutons dorés). Personnage entier, centré, pieds ou base à 90 % de la hauteur, il remplit la toile en respectant la marge.
CONTRAINTES : image de 1024×1536 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 08.03.3a — pièces isolées de la pose tchoutchou (joindre l'image de pose validée)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Chef Tchou-Tchou, chef de gare des syllabes, en 3D stylisée douce : blaireau rond et jovial au pelage gris et blanc, grands yeux expressifs, casquette de chef de gare bleue sans aucune inscription, veste bleue à boutons dorés, sifflet doré.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : isoler une pièce de l'image de pose validée jointe.
Reprends exactement cette image : même toile, même taille, même position, même échelle. Garde uniquement [SUJET]. Complète la partie normalement cachée par les autres pièces sur environ 10 % de sa longueur (attache, haut du bras, cou, base des mèches) pour qu'elle puisse pivoter sans trou. Efface tout le reste. Ne change ni le style, ni les couleurs, ni l'épaisseur du trait, ni la position.
CONTRAINTES : image de 1024×1536 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/pnj/tchoutchou/tchoutchou_tq_corps` | tchoutchou_tq_corps.png | 1024×1536 | Chef Tchou-Tchou (Blaireau rond, casquette de chef de gare sans inscription, veste bleue à boutons dorés) de 3/4 vers la droite : corps sans tête ni bras ou ailes mobiles, à sa place exacte sur la toile de pose |
| `characters/pnj/tchoutchou/tchoutchou_tq_tete` | tchoutchou_tq_tete.png | 1024×1536 | Chef Tchou-Tchou (Blaireau rond, casquette de chef de gare sans inscription, veste bleue à boutons dorés) de 3/4 vers la droite : tête sans traits du visage, cou complété, à sa place exacte sur la toile de pose |
| `characters/pnj/tchoutchou/tchoutchou_tq_expr_sourire` | tchoutchou_tq_expr_sourire.png | 1024×1536 | Chef Tchou-Tchou (Blaireau rond, casquette de chef de gare sans inscription, veste bleue à boutons dorés) de 3/4 vers la droite : visage : sourire, à sa place exacte sur la toile de pose |
| `characters/pnj/tchoutchou/tchoutchou_tq_bras_repos` | tchoutchou_tq_bras_repos.png | 1024×1536 | Chef Tchou-Tchou (Blaireau rond, casquette de chef de gare sans inscription, veste bleue à boutons dorés) de 3/4 vers la droite : bras au repos (pivot à l'épaule), à sa place exacte sur la toile de pose |

#### 08.03.3b — variantes dessinées sur la toile de la pose tchoutchou (joindre la pose validée et la feuille de référence)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Chef Tchou-Tchou, chef de gare des syllabes, en 3D stylisée douce : blaireau rond et jovial au pelage gris et blanc, grands yeux expressifs, casquette de chef de gare bleue sans aucune inscription, veste bleue à boutons dorés, sifflet doré.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : dessiner une variante sur la même toile que l'image de pose validée jointe.
Même toile, même taille, même échelle, même point d'attache que dans l'image de pose (épaule, sommet du crâne, visage ou cou au même endroit au pixel près). Dessine uniquement [SUJET]. Rien d'autre sur l'image. Même style, mêmes couleurs, même épaisseur de trait que la pose validée.
CONTRAINTES : image de 1024×1536 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/pnj/tchoutchou/tchoutchou_tq_expr_parle` | tchoutchou_tq_expr_parle.png | 1024×1536 | Chef Tchou-Tchou (Blaireau rond, casquette de chef de gare sans inscription, veste bleue à boutons dorés) de 3/4 vers la droite : visage : bouche ouverte qui parle, à sa place exacte sur la toile de pose |
| `characters/pnj/tchoutchou/tchoutchou_tq_expr_joie` | tchoutchou_tq_expr_joie.png | 1024×1536 | Chef Tchou-Tchou (Blaireau rond, casquette de chef de gare sans inscription, veste bleue à boutons dorés) de 3/4 vers la droite : visage : joie, yeux en arcs, à sa place exacte sur la toile de pose |
| `characters/pnj/tchoutchou/tchoutchou_tq_bras_salut` | tchoutchou_tq_bras_salut.png | 1024×1536 | Chef Tchou-Tchou (Blaireau rond, casquette de chef de gare sans inscription, veste bleue à boutons dorés) de 3/4 vers la droite : bras levé tenant le sifflet doré, à sa place exacte sur la toile de pose |

#### 08.04.1 — feuille de référence de virgule

Produit : `references/virgule_reference`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Fée Virgule, fée de l'académie de l'écriture, en 3D stylisée douce : petite fée souriante au visage stylisé à grands yeux, robe lilas satinée, cheveux en chignon tenu par une plume, longue plume-baguette à pointe étoilée dorée, ailes transparentes irisées.
Demande : feuille de personnage de référence (non destinée à l'application). Joindre la feuille de Kenza validée pour l'échelle et le style.
Sujet : Feuille de personnage de Fée Virgule : 3/4 vers la droite en pose neutre et en salut, rangée de têtes de ses expressions — respecte l'ADN court de ART_DIRECTION_REQUIREMENTS.md fiche D
CONTRAINTES : image de 1536×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Fond transparent ou blanc uni accepté pour cette feuille seulement.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 08.04.2 — image de pose entière de virgule

Produit : `references/poses/virgule_tq_pose`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Fée Virgule, fée de l'académie de l'écriture, en 3D stylisée douce : petite fée souriante au visage stylisé à grands yeux, robe lilas satinée, cheveux en chignon tenu par une plume, longue plume-baguette à pointe étoilée dorée, ailes transparentes irisées.
Demande : image de pose entière (servira à découper les calques). Joindre la feuille de référence validée.
Sujet : Image de pose entière de Fée Virgule de 3/4 vers la droite, pose neutre, sourire (Petite fée souriante, robe lilas, chignon tenu par une plume, plume-baguette à pointe étoilée, ailes transparentes). Personnage entier, centré, pieds ou base à 90 % de la hauteur, il remplit la toile en respectant la marge.
CONTRAINTES : image de 1024×1536 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 08.04.3a — pièces isolées de la pose virgule (joindre l'image de pose validée)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Fée Virgule, fée de l'académie de l'écriture, en 3D stylisée douce : petite fée souriante au visage stylisé à grands yeux, robe lilas satinée, cheveux en chignon tenu par une plume, longue plume-baguette à pointe étoilée dorée, ailes transparentes irisées.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : isoler une pièce de l'image de pose validée jointe.
Reprends exactement cette image : même toile, même taille, même position, même échelle. Garde uniquement [SUJET]. Complète la partie normalement cachée par les autres pièces sur environ 10 % de sa longueur (attache, haut du bras, cou, base des mèches) pour qu'elle puisse pivoter sans trou. Efface tout le reste. Ne change ni le style, ni les couleurs, ni l'épaisseur du trait, ni la position.
CONTRAINTES : image de 1024×1536 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/pnj/virgule/virgule_tq_corps` | virgule_tq_corps.png | 1024×1536 | Fée Virgule (Petite fée souriante, robe lilas, chignon tenu par une plume, plume-baguette à pointe étoilée, ailes transparentes) de 3/4 vers la droite : corps sans tête ni bras ou ailes mobiles, à sa place exacte sur la toile de pose |
| `characters/pnj/virgule/virgule_tq_tete` | virgule_tq_tete.png | 1024×1536 | Fée Virgule (Petite fée souriante, robe lilas, chignon tenu par une plume, plume-baguette à pointe étoilée, ailes transparentes) de 3/4 vers la droite : tête sans traits du visage, cou complété, à sa place exacte sur la toile de pose |
| `characters/pnj/virgule/virgule_tq_expr_sourire` | virgule_tq_expr_sourire.png | 1024×1536 | Fée Virgule (Petite fée souriante, robe lilas, chignon tenu par une plume, plume-baguette à pointe étoilée, ailes transparentes) de 3/4 vers la droite : visage : sourire, à sa place exacte sur la toile de pose |
| `characters/pnj/virgule/virgule_tq_bras_repos` | virgule_tq_bras_repos.png | 1024×1536 | Fée Virgule (Petite fée souriante, robe lilas, chignon tenu par une plume, plume-baguette à pointe étoilée, ailes transparentes) de 3/4 vers la droite : bras au repos (pivot à l'épaule), à sa place exacte sur la toile de pose |
| `characters/pnj/virgule/virgule_tq_ailes` | virgule_tq_ailes.png | 1024×1536 | Fée Virgule (Petite fée souriante, robe lilas, chignon tenu par une plume, plume-baguette à pointe étoilée, ailes transparentes) de 3/4 vers la droite : ailes transparentes seules, à sa place exacte sur la toile de pose |

#### 08.04.3b — variantes dessinées sur la toile de la pose virgule (joindre la pose validée et la feuille de référence)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Fée Virgule, fée de l'académie de l'écriture, en 3D stylisée douce : petite fée souriante au visage stylisé à grands yeux, robe lilas satinée, cheveux en chignon tenu par une plume, longue plume-baguette à pointe étoilée dorée, ailes transparentes irisées.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : dessiner une variante sur la même toile que l'image de pose validée jointe.
Même toile, même taille, même échelle, même point d'attache que dans l'image de pose (épaule, sommet du crâne, visage ou cou au même endroit au pixel près). Dessine uniquement [SUJET]. Rien d'autre sur l'image. Même style, mêmes couleurs, même épaisseur de trait que la pose validée.
CONTRAINTES : image de 1024×1536 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/pnj/virgule/virgule_tq_expr_parle` | virgule_tq_expr_parle.png | 1024×1536 | Fée Virgule (Petite fée souriante, robe lilas, chignon tenu par une plume, plume-baguette à pointe étoilée, ailes transparentes) de 3/4 vers la droite : visage : bouche ouverte qui parle, à sa place exacte sur la toile de pose |
| `characters/pnj/virgule/virgule_tq_expr_joie` | virgule_tq_expr_joie.png | 1024×1536 | Fée Virgule (Petite fée souriante, robe lilas, chignon tenu par une plume, plume-baguette à pointe étoilée, ailes transparentes) de 3/4 vers la droite : visage : joie, yeux en arcs, à sa place exacte sur la toile de pose |
| `characters/pnj/virgule/virgule_tq_bras_salut` | virgule_tq_bras_salut.png | 1024×1536 | Fée Virgule (Petite fée souriante, robe lilas, chignon tenu par une plume, plume-baguette à pointe étoilée, ailes transparentes) de 3/4 vers la droite : bras levé qui salue (pivot à l'épaule), à sa place exacte sur la toile de pose |

#### 08.05 — objets de jeu et de progression du lot

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : élément de mini-jeu seul, sans aucun texte (les lettres, mots et nombres sont ajoutés par l'application). Joindre la composition
du monde validée et la planche d'objets validée.
Sujet : [SUJET]
Cadrage : élément centré ; s'il est recoloré par l'application, couleur claire unie sans motif ; s'il porte une lettre ou un mot, zone
centrale unie et dégagée.
CONTRAINTES : taille de la colonne « Toile » exactement ; fond transparent réel ; marge vide de 64 px sauf indication contraire du sujet
(bande raccordable bord à bord) ; aucun texte, lettre ni chiffre ; lumière en haut à gauche ; pas d'ombre au sol.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `games/train_syllabes/train_syllabes_rails` | train_syllabes_rails.png | 1536×1024 | Voie ferrée vue de profil : rails dorés et traverses de bois sur un lit de gravier, en bande horizontale au milieu de la toile, raccord parfait entre bord gauche et bord droit |
| `games/commun/page_cahier` | page_cahier.png | 1536×1024 | Feuille de cahier crème légèrement texturée, coins arrondis, sans lignes (les lignes d'écriture sont tracées par Flutter) |
| `games/commun/tuile_lettre` | tuile_lettre.png | 1024×1024 | Tuile carrée en bois clair arrondie, bord doré, dessus uni vide (la lettre est dessinée par Flutter) |
| `games/commun/etiquette_mot` | etiquette_mot.png | 1024×1024 | Étiquette allongée en papier épais à bouts arrondis, uni crème (le mot est écrit par Flutter) |
| `games/commun/case_vide` | case_vide.png | 1024×1024 | Emplacement vide en creux, bord en pointillés arrondis doré pâle, intérieur translucide |

## Lot 09 — Bibliothèque et village

#### 09.01.1 — composition entière de la scène bibliotheque

Produit : `references/compositions/bibliotheque_composition`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : décor entier d'un lieu du royaume, vu à hauteur d'enfant, en trois plans bien distincts. Joindre la vue type validée.
Sujet : Composition entière de la scène intérieure bibliotheque (paysage 1536×1024) : Fond de la bibliothèque enchantée : salle haute aux boiseries chaudes, grande fenêtre ronde, lumière dorée / Plan médian de la bibliothèque : étagères courbes pleines de livres aux dos sans titre, échelle roulante, perchoir de Plume / Premier plan de la bibliothèque : bureau de lecture, bougies, pile de livres dans les coins bas
Composition : plans nettement séparés en profondeur (lointain, médian, premier plan) pour pouvoir les découper ; centre bas dégagé pour les
personnages ; éléments identifiables du lieu au centre.
CONTRAINTES : image de 1536×1024 px exactement (paysage, taille native), pleine et opaque. Tout élément important dans le rectangle central x 85→1451, y 166→857 (les bords peuvent être recadrés selon l'écran). Rien d'important dans la bande haute de 80 px ni dans le coin bas gauche (environ 150×150 px) : l'interface s'y place. Aucun texte, aucune lettre, aucun chiffre, aucune enseigne lisible. Lumière principale en haut à gauche. Pas de personnage.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 09.01.2 — plans de la scène bibliotheque

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : isoler un plan du décor de la composition validée jointe.
Reprends exactement cette image : même toile 1536×1024, même position, même échelle. Garde uniquement : [SUJET]. Complète ce qui était caché
derrière les plans plus proches pour qu'aucun trou n'apparaisse quand les plans glissent légèrement (parallaxe). Efface tout le reste.
Pour le plan de fond (bg) seulement : image pleine et opaque ; pour les autres plans : fond transparent réel.
CONTRAINTES : 1536×1024 px exactement ; aucun texte, aucune lettre ; lumière en haut à gauche ; pas de personnage ; bord net sans halo.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `worlds/bibliotheque/bibliotheque_bg` | bibliotheque_bg.png | 1536×1024 | Fond de la bibliothèque enchantée : salle haute aux boiseries chaudes, grande fenêtre ronde, lumière dorée |
| `worlds/bibliotheque/bibliotheque_mid` | bibliotheque_mid.png | 1536×1024 | Plan médian de la bibliothèque : étagères courbes pleines de livres aux dos sans titre, échelle roulante, perchoir de Plume |
| `worlds/bibliotheque/bibliotheque_near` | bibliotheque_near.png | 1536×1024 | Premier plan de la bibliothèque : bureau de lecture, bougies, pile de livres dans les coins bas |

#### 09.02.1 — composition entière de la scène village_maths

Produit : `references/compositions/village_maths_composition`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : décor entier d'un lieu du royaume, vu à hauteur d'enfant, en trois plans bien distincts. Joindre la vue type validée et le ciel commun validé (le décor se pose dessus, même horizon).
Sujet : Composition entière de la scène village_maths (paysage 1536×1024) sur le ciel commun : Plan lointain du village : collines, moulin à vent rond, vergers / Plan médian du village : place pavée, trois maisons rondes à colombages colorés, puits, guirlande de lanternes éteintes (allumées par Flutter) / Premier plan du village : pavés, caisses de pommes, pots de fleurs dans les coins bas — centre bas dégagé
Composition : plans nettement séparés en profondeur (lointain, médian, premier plan) pour pouvoir les découper ; centre bas dégagé pour les
personnages ; éléments identifiables du lieu au centre.
CONTRAINTES : image de 1536×1024 px exactement (paysage, taille native), pleine et opaque. Tout élément important dans le rectangle central x 85→1451, y 166→857 (les bords peuvent être recadrés selon l'écran). Rien d'important dans la bande haute de 80 px ni dans le coin bas gauche (environ 150×150 px) : l'interface s'y place. Aucun texte, aucune lettre, aucun chiffre, aucune enseigne lisible. Lumière principale en haut à gauche. Pas de personnage.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 09.02.2 — plans de la scène village_maths

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : isoler un plan du décor de la composition validée jointe.
Reprends exactement cette image : même toile 1536×1024, même position, même échelle. Garde uniquement : [SUJET]. Complète ce qui était caché
derrière les plans plus proches pour qu'aucun trou n'apparaisse quand les plans glissent légèrement (parallaxe). Efface tout le reste.
Pour le plan de fond (bg) seulement : image pleine et opaque ; pour les autres plans : fond transparent réel.
CONTRAINTES : 1536×1024 px exactement ; aucun texte, aucune lettre ; lumière en haut à gauche ; pas de personnage ; bord net sans halo.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `worlds/village_maths/village_maths_far` | village_maths_far.png | 1536×1024 | Plan lointain du village : collines, moulin à vent rond, vergers — fond transparent (le ciel est le plan commun ciel_royaume) |
| `worlds/village_maths/village_maths_mid` | village_maths_mid.png | 1536×1024 | Plan médian du village : place pavée, trois maisons rondes à colombages colorés, puits, guirlande de lanternes éteintes (allumées par Flutter) — fond transparent (le ciel est le plan commun ciel_royaume) |
| `worlds/village_maths/village_maths_near` | village_maths_near.png | 1536×1024 | Premier plan du village : pavés, caisses de pommes, pots de fleurs dans les coins bas — centre bas dégagé — fond transparent (le ciel est le plan commun ciel_royaume) |

#### 09.03.1 — feuille de référence de plume

Produit : `references/plume_reference`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Plume, chouette bibliothécaire, en 3D stylisée douce : chouette ronde au plumage caramel très doux, grands yeux ronds, petites lunettes rondes dorées, écharpe lavande, air savant et doux ; ses ailes servent de bras.
Demande : feuille de personnage de référence (non destinée à l'application). Joindre la feuille de Kenza validée pour l'échelle et le style.
Sujet : Feuille de personnage de Plume la chouette : 3/4 vers la droite en pose neutre et en salut, rangée de têtes de ses expressions — respecte l'ADN court de ART_DIRECTION_REQUIREMENTS.md fiche D
CONTRAINTES : image de 1536×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Fond transparent ou blanc uni accepté pour cette feuille seulement.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 09.03.2 — image de pose entière de plume

Produit : `references/poses/plume_tq_pose`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Plume, chouette bibliothécaire, en 3D stylisée douce : chouette ronde au plumage caramel très doux, grands yeux ronds, petites lunettes rondes dorées, écharpe lavande, air savant et doux ; ses ailes servent de bras.
Demande : image de pose entière (servira à découper les calques). Joindre la feuille de référence validée.
Sujet : Image de pose entière de Plume de 3/4 vers la droite, pose neutre, sourire (Chouette ronde caramel, petites lunettes rondes, écharpe, air savant et doux). Personnage entier, centré, pieds ou base à 90 % de la hauteur, il remplit la toile en respectant la marge.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 09.03.3a — pièces isolées de la pose plume (joindre l'image de pose validée)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Plume, chouette bibliothécaire, en 3D stylisée douce : chouette ronde au plumage caramel très doux, grands yeux ronds, petites lunettes rondes dorées, écharpe lavande, air savant et doux ; ses ailes servent de bras.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : isoler une pièce de l'image de pose validée jointe.
Reprends exactement cette image : même toile, même taille, même position, même échelle. Garde uniquement [SUJET]. Complète la partie normalement cachée par les autres pièces sur environ 10 % de sa longueur (attache, haut du bras, cou, base des mèches) pour qu'elle puisse pivoter sans trou. Efface tout le reste. Ne change ni le style, ni les couleurs, ni l'épaisseur du trait, ni la position.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/pnj/plume/plume_tq_corps` | plume_tq_corps.png | 1024×1024 | Plume (Chouette ronde caramel, petites lunettes rondes, écharpe, air savant et doux) de 3/4 vers la droite : corps sans tête ni bras ou ailes mobiles, à sa place exacte sur la toile de pose |
| `characters/pnj/plume/plume_tq_tete` | plume_tq_tete.png | 1024×1024 | Plume (Chouette ronde caramel, petites lunettes rondes, écharpe, air savant et doux) de 3/4 vers la droite : tête sans traits du visage, cou complété, à sa place exacte sur la toile de pose |
| `characters/pnj/plume/plume_tq_expr_sourire` | plume_tq_expr_sourire.png | 1024×1024 | Plume (Chouette ronde caramel, petites lunettes rondes, écharpe, air savant et doux) de 3/4 vers la droite : visage : sourire, à sa place exacte sur la toile de pose |
| `characters/pnj/plume/plume_tq_bras_repos` | plume_tq_bras_repos.png | 1024×1024 | Plume (Chouette ronde caramel, petites lunettes rondes, écharpe, air savant et doux) de 3/4 vers la droite : aile repliée au repos (les ailes servent de bras), à sa place exacte sur la toile de pose |

#### 09.03.3b — variantes dessinées sur la toile de la pose plume (joindre la pose validée et la feuille de référence)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Plume, chouette bibliothécaire, en 3D stylisée douce : chouette ronde au plumage caramel très doux, grands yeux ronds, petites lunettes rondes dorées, écharpe lavande, air savant et doux ; ses ailes servent de bras.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : dessiner une variante sur la même toile que l'image de pose validée jointe.
Même toile, même taille, même échelle, même point d'attache que dans l'image de pose (épaule, sommet du crâne, visage ou cou au même endroit au pixel près). Dessine uniquement [SUJET]. Rien d'autre sur l'image. Même style, mêmes couleurs, même épaisseur de trait que la pose validée.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/pnj/plume/plume_tq_expr_parle` | plume_tq_expr_parle.png | 1024×1024 | Plume (Chouette ronde caramel, petites lunettes rondes, écharpe, air savant et doux) de 3/4 vers la droite : visage : bouche ouverte qui parle, à sa place exacte sur la toile de pose |
| `characters/pnj/plume/plume_tq_expr_joie` | plume_tq_expr_joie.png | 1024×1024 | Plume (Chouette ronde caramel, petites lunettes rondes, écharpe, air savant et doux) de 3/4 vers la droite : visage : joie, yeux en arcs, à sa place exacte sur la toile de pose |
| `characters/pnj/plume/plume_tq_bras_salut` | plume_tq_bras_salut.png | 1024×1024 | Plume (Chouette ronde caramel, petites lunettes rondes, écharpe, air savant et doux) de 3/4 vers la droite : aile levée qui salue, à sa place exacte sur la toile de pose |

#### 09.04.1 — feuille de référence de madame_pomme

Produit : `references/madame_pomme_reference`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Madame Pomme, marchande du village des mathématiques, en 3D stylisée douce : hérissonne ronde aux piquants doux et arrondis, grands yeux gentils, tablier rouge à poche, foulard rose royal noué sur la tête.
Demande : feuille de personnage de référence (non destinée à l'application). Joindre la feuille de Kenza validée pour l'échelle et le style.
Sujet : Feuille de personnage de Madame Pomme : 3/4 vers la droite en pose neutre et en salut, rangée de têtes de ses expressions — respecte l'ADN court de ART_DIRECTION_REQUIREMENTS.md fiche D
CONTRAINTES : image de 1536×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Fond transparent ou blanc uni accepté pour cette feuille seulement.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 09.04.2 — image de pose entière de madame_pomme

Produit : `references/poses/madame_pomme_tq_pose`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Madame Pomme, marchande du village des mathématiques, en 3D stylisée douce : hérissonne ronde aux piquants doux et arrondis, grands yeux gentils, tablier rouge à poche, foulard rose royal noué sur la tête.
Demande : image de pose entière (servira à découper les calques). Joindre la feuille de référence validée.
Sujet : Image de pose entière de Madame Pomme de 3/4 vers la droite, pose neutre, sourire (Hérissonne ronde, piquants doux arrondis, tablier rouge à poche, foulard). Personnage entier, centré, pieds ou base à 90 % de la hauteur, il remplit la toile en respectant la marge.
CONTRAINTES : image de 1024×1536 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 09.04.3a — pièces isolées de la pose madame_pomme (joindre l'image de pose validée)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Madame Pomme, marchande du village des mathématiques, en 3D stylisée douce : hérissonne ronde aux piquants doux et arrondis, grands yeux gentils, tablier rouge à poche, foulard rose royal noué sur la tête.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : isoler une pièce de l'image de pose validée jointe.
Reprends exactement cette image : même toile, même taille, même position, même échelle. Garde uniquement [SUJET]. Complète la partie normalement cachée par les autres pièces sur environ 10 % de sa longueur (attache, haut du bras, cou, base des mèches) pour qu'elle puisse pivoter sans trou. Efface tout le reste. Ne change ni le style, ni les couleurs, ni l'épaisseur du trait, ni la position.
CONTRAINTES : image de 1024×1536 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/pnj/madame_pomme/madame_pomme_tq_corps` | madame_pomme_tq_corps.png | 1024×1536 | Madame Pomme (Hérissonne ronde, piquants doux arrondis, tablier rouge à poche, foulard) de 3/4 vers la droite : corps sans tête ni bras ou ailes mobiles, à sa place exacte sur la toile de pose |
| `characters/pnj/madame_pomme/madame_pomme_tq_tete` | madame_pomme_tq_tete.png | 1024×1536 | Madame Pomme (Hérissonne ronde, piquants doux arrondis, tablier rouge à poche, foulard) de 3/4 vers la droite : tête sans traits du visage, cou complété, à sa place exacte sur la toile de pose |
| `characters/pnj/madame_pomme/madame_pomme_tq_expr_sourire` | madame_pomme_tq_expr_sourire.png | 1024×1536 | Madame Pomme (Hérissonne ronde, piquants doux arrondis, tablier rouge à poche, foulard) de 3/4 vers la droite : visage : sourire, à sa place exacte sur la toile de pose |
| `characters/pnj/madame_pomme/madame_pomme_tq_bras_repos` | madame_pomme_tq_bras_repos.png | 1024×1536 | Madame Pomme (Hérissonne ronde, piquants doux arrondis, tablier rouge à poche, foulard) de 3/4 vers la droite : bras au repos (pivot à l'épaule), à sa place exacte sur la toile de pose |

#### 09.04.3b — variantes dessinées sur la toile de la pose madame_pomme (joindre la pose validée et la feuille de référence)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Madame Pomme, marchande du village des mathématiques, en 3D stylisée douce : hérissonne ronde aux piquants doux et arrondis, grands yeux gentils, tablier rouge à poche, foulard rose royal noué sur la tête.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : dessiner une variante sur la même toile que l'image de pose validée jointe.
Même toile, même taille, même échelle, même point d'attache que dans l'image de pose (épaule, sommet du crâne, visage ou cou au même endroit au pixel près). Dessine uniquement [SUJET]. Rien d'autre sur l'image. Même style, mêmes couleurs, même épaisseur de trait que la pose validée.
CONTRAINTES : image de 1024×1536 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/pnj/madame_pomme/madame_pomme_tq_expr_parle` | madame_pomme_tq_expr_parle.png | 1024×1536 | Madame Pomme (Hérissonne ronde, piquants doux arrondis, tablier rouge à poche, foulard) de 3/4 vers la droite : visage : bouche ouverte qui parle, à sa place exacte sur la toile de pose |
| `characters/pnj/madame_pomme/madame_pomme_tq_expr_joie` | madame_pomme_tq_expr_joie.png | 1024×1536 | Madame Pomme (Hérissonne ronde, piquants doux arrondis, tablier rouge à poche, foulard) de 3/4 vers la droite : visage : joie, yeux en arcs, à sa place exacte sur la toile de pose |
| `characters/pnj/madame_pomme/madame_pomme_tq_bras_salut` | madame_pomme_tq_bras_salut.png | 1024×1536 | Madame Pomme (Hérissonne ronde, piquants doux arrondis, tablier rouge à poche, foulard) de 3/4 vers la droite : bras levé tenant une pomme rouge, à sa place exacte sur la toile de pose |

#### 09.05 — objets de jeu et de progression du lot

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : élément de mini-jeu seul, sans aucun texte (les lettres, mots et nombres sont ajoutés par l'application). Joindre la composition
du monde validée et la planche d'objets validée.
Sujet : [SUJET]
Cadrage : élément centré ; s'il est recoloré par l'application, couleur claire unie sans motif ; s'il porte une lettre ou un mot, zone
centrale unie et dégagée.
CONTRAINTES : taille de la colonne « Toile » exactement ; fond transparent réel ; marge vide de 64 px sauf indication contraire du sujet
(bande raccordable bord à bord) ; aucun texte, lettre ni chiffre ; lumière en haut à gauche ; pas d'ombre au sol.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `games/commun/livre_ouvert` | livre_ouvert.png | 1536×1024 | Grand livre ouvert vu de face légèrement en plongée, deux pages crème vierges, reliure, signet ruban, couverture violette visible sur les bords |
| `games/panier_pommes/panier_pommes_pommier` | panier_pommes_pommier.png | 1024×1024 | Pommier rond et généreux au feuillage vert, sans pommes (les pommes sont posées par Flutter) |
| `games/marchand/marchand_etal` | marchand_etal.png | 1536×1024 | Étal de marché en bois à auvent rayé rose et crème, comptoir vide devant (Madame Pomme se place derrière) |
| `games/pont_calculs/pont_calculs_riviere` | pont_calculs_riviere.png | 1536×1024 | Rivière vue de profil avec deux berges et un pont de bois inachevé au milieu : un trou où manque une planche |

## Lot 10 — Grotte et île

#### 10.01.1 — composition entière de la scène grotte_enigmes

Produit : `references/compositions/grotte_enigmes_composition`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : décor entier d'un lieu du royaume, vu à hauteur d'enfant, en trois plans bien distincts. Joindre la vue type validée.
Sujet : Composition entière de la scène intérieure grotte_enigmes (paysage 1536×1024) : Fond de la grotte des énigmes : voûte violette douce (jamais noire), parois arrondies, lueurs lilas et bleues / Plan médian de la grotte : grappes de cristaux éteints (allumés par Flutter), passage voûté, flaque brillante / Premier plan de la grotte : rochers ronds, petits cristaux et champignons lumineux dans les coins bas
Composition : plans nettement séparés en profondeur (lointain, médian, premier plan) pour pouvoir les découper ; centre bas dégagé pour les
personnages ; éléments identifiables du lieu au centre.
CONTRAINTES : image de 1536×1024 px exactement (paysage, taille native), pleine et opaque. Tout élément important dans le rectangle central x 85→1451, y 166→857 (les bords peuvent être recadrés selon l'écran). Rien d'important dans la bande haute de 80 px ni dans le coin bas gauche (environ 150×150 px) : l'interface s'y place. Aucun texte, aucune lettre, aucun chiffre, aucune enseigne lisible. Lumière principale en haut à gauche. Pas de personnage.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 10.01.2 — plans de la scène grotte_enigmes

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : isoler un plan du décor de la composition validée jointe.
Reprends exactement cette image : même toile 1536×1024, même position, même échelle. Garde uniquement : [SUJET]. Complète ce qui était caché
derrière les plans plus proches pour qu'aucun trou n'apparaisse quand les plans glissent légèrement (parallaxe). Efface tout le reste.
Pour le plan de fond (bg) seulement : image pleine et opaque ; pour les autres plans : fond transparent réel.
CONTRAINTES : 1536×1024 px exactement ; aucun texte, aucune lettre ; lumière en haut à gauche ; pas de personnage ; bord net sans halo.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `worlds/grotte_enigmes/grotte_enigmes_bg` | grotte_enigmes_bg.png | 1536×1024 | Fond de la grotte des énigmes : voûte violette douce (jamais noire), parois arrondies, lueurs lilas et bleues |
| `worlds/grotte_enigmes/grotte_enigmes_mid` | grotte_enigmes_mid.png | 1536×1024 | Plan médian de la grotte : grappes de cristaux éteints (allumés par Flutter), passage voûté, flaque brillante |
| `worlds/grotte_enigmes/grotte_enigmes_near` | grotte_enigmes_near.png | 1536×1024 | Premier plan de la grotte : rochers ronds, petits cristaux et champignons lumineux dans les coins bas |

#### 10.02.1 — composition entière de la scène ile_tresors

Produit : `references/compositions/ile_tresors_composition`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : décor entier d'un lieu du royaume, vu à hauteur d'enfant, en trois plans bien distincts. Joindre la vue type validée et le ciel commun validé (le décor se pose dessus, même horizon).
Sujet : Composition entière de la scène ile_tresors (paysage 1536×1024) sur le ciel commun : Plan lointain de l'île : mer turquoise jusqu'à l'horizon, petites îles lointaines, voilier / Plan médian de l'île : île de sable, palmiers, rochers ronds, gros coffre ouvert vide sur un rocher (les perles sont un calque séparé) / Premier plan de l'île : sable doré, coquillages, étoile de mer, écume des vagues dans les coins bas — centre bas dégagé
Composition : plans nettement séparés en profondeur (lointain, médian, premier plan) pour pouvoir les découper ; centre bas dégagé pour les
personnages ; éléments identifiables du lieu au centre.
CONTRAINTES : image de 1536×1024 px exactement (paysage, taille native), pleine et opaque. Tout élément important dans le rectangle central x 85→1451, y 166→857 (les bords peuvent être recadrés selon l'écran). Rien d'important dans la bande haute de 80 px ni dans le coin bas gauche (environ 150×150 px) : l'interface s'y place. Aucun texte, aucune lettre, aucun chiffre, aucune enseigne lisible. Lumière principale en haut à gauche. Pas de personnage.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 10.02.2 — plans de la scène ile_tresors

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : isoler un plan du décor de la composition validée jointe.
Reprends exactement cette image : même toile 1536×1024, même position, même échelle. Garde uniquement : [SUJET]. Complète ce qui était caché
derrière les plans plus proches pour qu'aucun trou n'apparaisse quand les plans glissent légèrement (parallaxe). Efface tout le reste.
Pour le plan de fond (bg) seulement : image pleine et opaque ; pour les autres plans : fond transparent réel.
CONTRAINTES : 1536×1024 px exactement ; aucun texte, aucune lettre ; lumière en haut à gauche ; pas de personnage ; bord net sans halo.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `worlds/ile_tresors/ile_tresors_far` | ile_tresors_far.png | 1536×1024 | Plan lointain de l'île : mer turquoise jusqu'à l'horizon, petites îles lointaines, voilier — fond transparent (le ciel est le plan commun ciel_royaume) |
| `worlds/ile_tresors/ile_tresors_mid` | ile_tresors_mid.png | 1536×1024 | Plan médian de l'île : île de sable, palmiers, rochers ronds, gros coffre ouvert vide sur un rocher (les perles sont un calque séparé) — fond transparent (le ciel est le plan commun ciel_royaume) |
| `worlds/ile_tresors/ile_tresors_near` | ile_tresors_near.png | 1536×1024 | Premier plan de l'île : sable doré, coquillages, étoile de mer, écume des vagues dans les coins bas — centre bas dégagé — fond transparent (le ciel est le plan commun ciel_royaume) |

#### 10.03.1 — feuille de référence de lumi

Produit : `references/lumi_reference`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Lumi, luciole détective de la grotte des énigmes, en 3D stylisée douce : luciole ronde et mignonne à grosse tête et grands yeux, petites ailes transparentes, loupe dorée tenue devant elle, abdomen lumineux jaune doré.
Demande : feuille de personnage de référence (non destinée à l'application). Joindre la feuille de Kenza validée pour l'échelle et le style.
Sujet : Feuille de personnage de Lumi la luciole : 3/4 vers la droite en pose neutre et en salut, rangée de têtes de ses expressions — respecte l'ADN court de ART_DIRECTION_REQUIREMENTS.md fiche D
CONTRAINTES : image de 1536×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Fond transparent ou blanc uni accepté pour cette feuille seulement.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 10.03.2 — image de pose entière de lumi

Produit : `references/poses/lumi_tq_pose`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Lumi, luciole détective de la grotte des énigmes, en 3D stylisée douce : luciole ronde et mignonne à grosse tête et grands yeux, petites ailes transparentes, loupe dorée tenue devant elle, abdomen lumineux jaune doré.
Demande : image de pose entière (servira à découper les calques). Joindre la feuille de référence validée.
Sujet : Image de pose entière de Lumi de 3/4 vers la droite, pose neutre, sourire (Luciole ronde, grosse tête, loupe tenue devant elle, abdomen lumineux jaune). Personnage entier, centré, pieds ou base à 90 % de la hauteur, il remplit la toile en respectant la marge.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 10.03.3a — pièces isolées de la pose lumi (joindre l'image de pose validée)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Lumi, luciole détective de la grotte des énigmes, en 3D stylisée douce : luciole ronde et mignonne à grosse tête et grands yeux, petites ailes transparentes, loupe dorée tenue devant elle, abdomen lumineux jaune doré.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : isoler une pièce de l'image de pose validée jointe.
Reprends exactement cette image : même toile, même taille, même position, même échelle. Garde uniquement [SUJET]. Complète la partie normalement cachée par les autres pièces sur environ 10 % de sa longueur (attache, haut du bras, cou, base des mèches) pour qu'elle puisse pivoter sans trou. Efface tout le reste. Ne change ni le style, ni les couleurs, ni l'épaisseur du trait, ni la position.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/pnj/lumi/lumi_tq_corps` | lumi_tq_corps.png | 1024×1024 | Lumi (Luciole ronde, grosse tête, loupe tenue devant elle, abdomen lumineux jaune) de 3/4 vers la droite : corps sans tête ni bras ou ailes mobiles, à sa place exacte sur la toile de pose |
| `characters/pnj/lumi/lumi_tq_tete` | lumi_tq_tete.png | 1024×1024 | Lumi (Luciole ronde, grosse tête, loupe tenue devant elle, abdomen lumineux jaune) de 3/4 vers la droite : tête sans traits du visage, cou complété, à sa place exacte sur la toile de pose |
| `characters/pnj/lumi/lumi_tq_expr_sourire` | lumi_tq_expr_sourire.png | 1024×1024 | Lumi (Luciole ronde, grosse tête, loupe tenue devant elle, abdomen lumineux jaune) de 3/4 vers la droite : visage : sourire, à sa place exacte sur la toile de pose |
| `characters/pnj/lumi/lumi_tq_ailes` | lumi_tq_ailes.png | 1024×1024 | Lumi (Luciole ronde, grosse tête, loupe tenue devant elle, abdomen lumineux jaune) de 3/4 vers la droite : ailes seules, à sa place exacte sur la toile de pose |
| `characters/pnj/lumi/lumi_tq_lumiere` | lumi_tq_lumiere.png | 1024×1024 | Lumi (Luciole ronde, grosse tête, loupe tenue devant elle, abdomen lumineux jaune) de 3/4 vers la droite : halo lumineux jaune de l'abdomen seul, alpha partiel, à sa place exacte sur la toile de pose |

#### 10.03.3b — variantes dessinées sur la toile de la pose lumi (joindre la pose validée et la feuille de référence)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Lumi, luciole détective de la grotte des énigmes, en 3D stylisée douce : luciole ronde et mignonne à grosse tête et grands yeux, petites ailes transparentes, loupe dorée tenue devant elle, abdomen lumineux jaune doré.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : dessiner une variante sur la même toile que l'image de pose validée jointe.
Même toile, même taille, même échelle, même point d'attache que dans l'image de pose (épaule, sommet du crâne, visage ou cou au même endroit au pixel près). Dessine uniquement [SUJET]. Rien d'autre sur l'image. Même style, mêmes couleurs, même épaisseur de trait que la pose validée.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/pnj/lumi/lumi_tq_expr_parle` | lumi_tq_expr_parle.png | 1024×1024 | Lumi (Luciole ronde, grosse tête, loupe tenue devant elle, abdomen lumineux jaune) de 3/4 vers la droite : visage : bouche ouverte qui parle, à sa place exacte sur la toile de pose |
| `characters/pnj/lumi/lumi_tq_expr_joie` | lumi_tq_expr_joie.png | 1024×1024 | Lumi (Luciole ronde, grosse tête, loupe tenue devant elle, abdomen lumineux jaune) de 3/4 vers la droite : visage : joie, yeux en arcs, à sa place exacte sur la toile de pose |

#### 10.04.1 — feuille de référence de pincon

Produit : `references/pincon_reference`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Pinçon, petit crabe de l'île aux trésors, en 3D stylisée douce : petit crabe orange brillant tout rond, grands yeux sur pédoncules, deux pinces arrondies, très expressif, aucune pointe agressive.
Demande : feuille de personnage de référence (non destinée à l'application). Joindre la feuille de Kenza validée pour l'échelle et le style.
Sujet : Feuille de personnage de Pinçon le crabe : 3/4 vers la droite en pose neutre et en salut, rangée de têtes de ses expressions — respecte l'ADN court de ART_DIRECTION_REQUIREMENTS.md fiche D
CONTRAINTES : image de 1536×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Fond transparent ou blanc uni accepté pour cette feuille seulement.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 10.04.2 — image de pose entière de pincon

Produit : `references/poses/pincon_tq_pose`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Pinçon, petit crabe de l'île aux trésors, en 3D stylisée douce : petit crabe orange brillant tout rond, grands yeux sur pédoncules, deux pinces arrondies, très expressif, aucune pointe agressive.
Demande : image de pose entière (servira à découper les calques). Joindre la feuille de référence validée.
Sujet : Image de pose entière de Pinçon de 3/4 vers la droite, pose neutre, sourire (Petit crabe orange, yeux sur pédoncules, très expressif). Personnage entier, centré, pieds ou base à 90 % de la hauteur, il remplit la toile en respectant la marge.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 10.04.3a — pièces isolées de la pose pincon (joindre l'image de pose validée)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Pinçon, petit crabe de l'île aux trésors, en 3D stylisée douce : petit crabe orange brillant tout rond, grands yeux sur pédoncules, deux pinces arrondies, très expressif, aucune pointe agressive.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : isoler une pièce de l'image de pose validée jointe.
Reprends exactement cette image : même toile, même taille, même position, même échelle. Garde uniquement [SUJET]. Complète la partie normalement cachée par les autres pièces sur environ 10 % de sa longueur (attache, haut du bras, cou, base des mèches) pour qu'elle puisse pivoter sans trou. Efface tout le reste. Ne change ni le style, ni les couleurs, ni l'épaisseur du trait, ni la position.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/pnj/pincon/pincon_tq_corps` | pincon_tq_corps.png | 1024×1024 | Pinçon (Petit crabe orange, yeux sur pédoncules, très expressif) de 3/4 vers la droite : corps sans les pinces, yeux inclus dans les expressions, à sa place exacte sur la toile de pose |
| `characters/pnj/pincon/pincon_tq_expr_sourire` | pincon_tq_expr_sourire.png | 1024×1024 | Pinçon (Petit crabe orange, yeux sur pédoncules, très expressif) de 3/4 vers la droite : yeux et bouche : sourire, à sa place exacte sur la toile de pose |
| `characters/pnj/pincon/pincon_tq_pince_repos` | pincon_tq_pince_repos.png | 1024×1024 | Pinçon (Petit crabe orange, yeux sur pédoncules, très expressif) de 3/4 vers la droite : pinces au repos, à sa place exacte sur la toile de pose |

#### 10.04.3b — variantes dessinées sur la toile de la pose pincon (joindre la pose validée et la feuille de référence)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Pinçon, petit crabe de l'île aux trésors, en 3D stylisée douce : petit crabe orange brillant tout rond, grands yeux sur pédoncules, deux pinces arrondies, très expressif, aucune pointe agressive.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : dessiner une variante sur la même toile que l'image de pose validée jointe.
Même toile, même taille, même échelle, même point d'attache que dans l'image de pose (épaule, sommet du crâne, visage ou cou au même endroit au pixel près). Dessine uniquement [SUJET]. Rien d'autre sur l'image. Même style, mêmes couleurs, même épaisseur de trait que la pose validée.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/pnj/pincon/pincon_tq_expr_parle` | pincon_tq_expr_parle.png | 1024×1024 | Pinçon (Petit crabe orange, yeux sur pédoncules, très expressif) de 3/4 vers la droite : yeux et bouche : parle, à sa place exacte sur la toile de pose |
| `characters/pnj/pincon/pincon_tq_expr_joie` | pincon_tq_expr_joie.png | 1024×1024 | Pinçon (Petit crabe orange, yeux sur pédoncules, très expressif) de 3/4 vers la droite : yeux et bouche : joie, à sa place exacte sur la toile de pose |
| `characters/pnj/pincon/pincon_tq_pince_clac` | pincon_tq_pince_clac.png | 1024×1024 | Pinçon (Petit crabe orange, yeux sur pédoncules, très expressif) de 3/4 vers la droite : pinces ouvertes qui claquent, à sa place exacte sur la toile de pose |

#### 10.05 — objets de jeu et de progression du lot

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : élément de mini-jeu seul, sans aucun texte (les lettres, mots et nombres sont ajoutés par l'application). Joindre la composition
du monde validée et la planche d'objets validée.
Sujet : [SUJET]
Cadrage : élément centré ; s'il est recoloré par l'application, couleur claire unie sans motif ; s'il porte une lettre ou un mot, zone
centrale unie et dégagée.
CONTRAINTES : taille de la colonne « Toile » exactement ; fond transparent réel ; marge vide de 64 px sauf indication contraire du sujet
(bande raccordable bord à bord) ; aucun texte, lettre ni chiffre ; lumière en haut à gauche ; pas d'ombre au sol.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `worlds/grotte_enigmes/grotte_enigmes_cristal` | grotte_enigmes_cristal.png | 1024×1024 | Grappe de trois cristaux ronds et facettés de couleur claire unie, sans lumière propre |
| `worlds/ile_tresors/ile_tresors_perles` | ile_tresors_perles.png | 1024×1024 | Tas de perles nacrées et de petites pierres précieuses rondes, à poser dans le coffre ouvert de l'île |
| `games/puzzle_geo/puzzle_geo_plateau` | puzzle_geo_plateau.png | 1536×1024 | Plateau de pierre claire gravé aux bords arrondis, comme une tablette magique, centre uni (les silhouettes de formes sont tracées par Flutter) |
| `games/jardin_suites/jardin_suites_parterre` | jardin_suites_parterre.png | 1536×1024 | Parterre de terre allongé bordé de petites pierres, vide, vu de face (les éléments de la suite sont posés par Flutter) |
| `games/chasse_tresor/chasse_tresor_carte` | chasse_tresor_carte.png | 1536×1024 | Grand parchemin de carte au trésor déroulé, bords roulés, petite île, palmiers et vagues dessinés, sans aucune écriture ni croix |

## Lot 11 — Ambiances des thèmes

Une conversation « Thèmes ». Joindre à chaque demande le ciel commun validé (`worlds/commun/ciel_royaume`) et, pour les premiers plans, `worlds/commun/premier_plan_royaume` validé : même horizon, même emprise.

#### 11.01 — premier plan du thème princesses (par défaut) et particules

Produit : `worlds/commun/premier_plan_royaume`, `ui/fx/particules_royaume`.

Une image par ligne.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : [SUJET]
— Pour premier_plan_royaume (1536×1024) : touffes de roses, feuillage et petites fleurs dans les deux coins bas seulement (au plus 380 px de
  large et 300 px de haut chacun), tout le reste transparent.
— Pour particules_royaume (1024×1024) : grille 4×4 de cases de 256 px, un petit sprite centré par case : pétales de rose, petits cœurs,
  paillettes dorées, rubans.
CONTRAINTES : taille indiquée exactement ; fond transparent réel ; aucun texte ; lumière en haut à gauche ; bord net sans halo.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 11.02 — ciel, premier plan et particules des cinq autres thèmes

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : élément d'ambiance d'un thème du royaume. Reprends le cadrage de l'image commune jointe (même horizon pour un ciel, mêmes coins
pour un premier plan, même grille 4×4 pour des particules).
Sujet : [SUJET]
CONTRAINTES : taille de la colonne « Toile » exactement ; ciel : plein et opaque, rien d'important hors du rectangle central x 85→1451,
y 166→857 ; premier plan et particules : fond transparent réel ; aucun texte ; lumière en haut à gauche.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `themes/licornes/ambiance/licornes_ciel` | licornes_ciel.png | 1536×1024 | Ciel et horizon du thème licornes en plein cadre : ciel lavande et rose pâle, arc-en-ciel lointain, nuages en barbe à papa, collines lilas — aucun bâtiment, même ligne d'horizon basse que ciel_royaume |
| `themes/licornes/ambiance/licornes_premier_plan` | licornes_premier_plan.png | 1536×1024 | Premier plan d'angle du thème licornes : nuages-arcs-en-ciel et petites étoiles dans les deux coins bas, centre transparent |
| `themes/licornes/ambiance/licornes_particules` | licornes_particules.png | 1024×1024 | Planche de particules du thème licornes en grille 4×4 (cases de 256 px) : étoiles, petits arcs-en-ciel, paillettes |
| `themes/neiges/ambiance/neiges_ciel` | neiges_ciel.png | 1536×1024 | Ciel et horizon du thème neiges en plein cadre : ciel bleu glacier, montagnes enneigées arrondies, sapins blancs lointains, aurore douce — aucun bâtiment, même ligne d'horizon basse que ciel_royaume |
| `themes/neiges/ambiance/neiges_premier_plan` | neiges_premier_plan.png | 1536×1024 | Premier plan d'angle du thème neiges : sapins enneigés et congères dans les deux coins bas, centre transparent |
| `themes/neiges/ambiance/neiges_particules` | neiges_particules.png | 1024×1024 | Planche de particules du thème neiges en grille 4×4 (cases de 256 px) : flocons de trois tailles, cristaux de glace |
| `themes/sirenes/ambiance/sirenes_ciel` | sirenes_ciel.png | 1536×1024 | Ciel et horizon du thème sirenes en plein cadre : horizon marin turquoise, vagues douces, rochers ronds lointains, reflets de soleil — aucun bâtiment, même ligne d'horizon basse que ciel_royaume |
| `themes/sirenes/ambiance/sirenes_premier_plan` | sirenes_premier_plan.png | 1536×1024 | Premier plan d'angle du thème sirenes : coraux, algues et coquillages dans les deux coins bas, centre transparent |
| `themes/sirenes/ambiance/sirenes_particules` | sirenes_particules.png | 1024×1024 | Planche de particules du thème sirenes en grille 4×4 (cases de 256 px) : bulles, petits poissons, étoiles de mer |
| `themes/fees/ambiance/fees_ciel` | fees_ciel.png | 1536×1024 | Ciel et horizon du thème fees en plein cadre : ciel doré de fin de journée, forêt féerique lointaine, lucioles, champignons géants à l'horizon — aucun bâtiment, même ligne d'horizon basse que ciel_royaume |
| `themes/fees/ambiance/fees_premier_plan` | fees_premier_plan.png | 1536×1024 | Premier plan d'angle du thème fees : fougères, champignons de fée et fleurs-clochettes dans les deux coins bas, centre transparent |
| `themes/fees/ambiance/fees_particules` | fees_particules.png | 1024×1024 | Planche de particules du thème fees en grille 4×4 (cases de 256 px) : poussière de fée, lucioles, feuilles |
| `themes/bonbons/ambiance/bonbons_ciel` | bonbons_ciel.png | 1536×1024 | Ciel et horizon du thème bonbons en plein cadre : ciel rose bonbon, collines de crème, sucettes géantes et nuages de barbe à papa lointains — aucun bâtiment, même ligne d'horizon basse que ciel_royaume |
| `themes/bonbons/ambiance/bonbons_premier_plan` | bonbons_premier_plan.png | 1536×1024 | Premier plan d'angle du thème bonbons : sucres d'orge, sucettes et guimauves dans les deux coins bas, centre transparent |
| `themes/bonbons/ambiance/bonbons_particules` | bonbons_particules.png | 1024×1024 | Planche de particules du thème bonbons en grille 4×4 (cases de 256 px) : vermicelles colorés, petits bonbons, cœurs |

## Lot 12 — Personnages et histoires (P2)

#### 12.01.1 — feuille de référence de reine

Produit : `references/reine_reference`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
[DESCRIPTION_REINE]
Demande : feuille de personnage de référence (non destinée à l'application). Joindre la feuille de Kenza validée pour l'échelle et le style.
Sujet : Feuille de personnage de la Reine (rôle à valider par Marwen : maman-reine ou reine des fées) : 3/4 vers la droite, neutre et salut, expressions
CONTRAINTES : image de 1536×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Fond transparent ou blanc uni accepté pour cette feuille seulement.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 12.01.2 — image de pose entière de reine

Produit : `references/poses/reine_tq_pose`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
[DESCRIPTION_REINE]
Demande : image de pose entière (servira à découper les calques). Joindre la feuille de référence validée.
Sujet : Image de pose entière de La Reine de 3/4 vers la droite, pose neutre, sourire (Reine douce et souriante (rôle à valider), robe longue, couronne, cape). Personnage entier, centré, pieds ou base à 90 % de la hauteur, il remplit la toile en respectant la marge.
CONTRAINTES : image de 1024×1536 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 12.01.3a — pièces isolées de la pose reine (joindre l'image de pose validée)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
[DESCRIPTION_REINE]
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : isoler une pièce de l'image de pose validée jointe.
Reprends exactement cette image : même toile, même taille, même position, même échelle. Garde uniquement [SUJET]. Complète la partie normalement cachée par les autres pièces sur environ 10 % de sa longueur (attache, haut du bras, cou, base des mèches) pour qu'elle puisse pivoter sans trou. Efface tout le reste. Ne change ni le style, ni les couleurs, ni l'épaisseur du trait, ni la position.
CONTRAINTES : image de 1024×1536 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/pnj/reine/reine_tq_corps` | reine_tq_corps.png | 1024×1536 | La Reine (Reine douce et souriante (rôle à valider), robe longue, couronne, cape) de 3/4 vers la droite : corps sans tête ni bras ou ailes mobiles, à sa place exacte sur la toile de pose |
| `characters/pnj/reine/reine_tq_tete` | reine_tq_tete.png | 1024×1536 | La Reine (Reine douce et souriante (rôle à valider), robe longue, couronne, cape) de 3/4 vers la droite : tête sans traits du visage, cou complété, à sa place exacte sur la toile de pose |
| `characters/pnj/reine/reine_tq_expr_sourire` | reine_tq_expr_sourire.png | 1024×1536 | La Reine (Reine douce et souriante (rôle à valider), robe longue, couronne, cape) de 3/4 vers la droite : visage : sourire, à sa place exacte sur la toile de pose |
| `characters/pnj/reine/reine_tq_bras_repos` | reine_tq_bras_repos.png | 1024×1536 | La Reine (Reine douce et souriante (rôle à valider), robe longue, couronne, cape) de 3/4 vers la droite : bras au repos (pivot à l'épaule), à sa place exacte sur la toile de pose |

#### 12.01.3b — variantes dessinées sur la toile de la pose reine (joindre la pose validée et la feuille de référence)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
[DESCRIPTION_REINE]
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : dessiner une variante sur la même toile que l'image de pose validée jointe.
Même toile, même taille, même échelle, même point d'attache que dans l'image de pose (épaule, sommet du crâne, visage ou cou au même endroit au pixel près). Dessine uniquement [SUJET]. Rien d'autre sur l'image. Même style, mêmes couleurs, même épaisseur de trait que la pose validée.
CONTRAINTES : image de 1024×1536 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/pnj/reine/reine_tq_expr_parle` | reine_tq_expr_parle.png | 1024×1536 | La Reine (Reine douce et souriante (rôle à valider), robe longue, couronne, cape) de 3/4 vers la droite : visage : bouche ouverte qui parle, à sa place exacte sur la toile de pose |
| `characters/pnj/reine/reine_tq_expr_joie` | reine_tq_expr_joie.png | 1024×1536 | La Reine (Reine douce et souriante (rôle à valider), robe longue, couronne, cape) de 3/4 vers la droite : visage : joie, yeux en arcs, à sa place exacte sur la toile de pose |
| `characters/pnj/reine/reine_tq_bras_salut` | reine_tq_bras_salut.png | 1024×1536 | La Reine (Reine douce et souriante (rôle à valider), robe longue, couronne, cape) de 3/4 vers la droite : bras levé qui salue (pivot à l'épaule), à sa place exacte sur la toile de pose |

#### 12.02.1 — feuille de référence de marina

Produit : `references/marina_reference`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Marina, petite sirène de l'île aux trésors, en 3D stylisée douce : petite sirène au visage stylisé à grands yeux, queue turquoise brillante à écailles douces, longs cheveux roux ondulés, bijoux de coquillages nacrés.
Demande : feuille de personnage de référence (non destinée à l'application). Joindre la feuille de Kenza validée pour l'échelle et le style.
Sujet : Feuille de personnage de Marina la petite sirène : queue turquoise, cheveux roux, coquillages — 3/4 vers la droite, expressions
CONTRAINTES : image de 1536×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Fond transparent ou blanc uni accepté pour cette feuille seulement.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 12.02.2 — image de pose entière de marina

Produit : `references/poses/marina_tq_pose`.

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Marina, petite sirène de l'île aux trésors, en 3D stylisée douce : petite sirène au visage stylisé à grands yeux, queue turquoise brillante à écailles douces, longs cheveux roux ondulés, bijoux de coquillages nacrés.
Demande : image de pose entière (servira à découper les calques). Joindre la feuille de référence validée.
Sujet : Image de pose entière de Marina de 3/4 vers la droite, pose neutre, sourire (Petite sirène, queue turquoise, cheveux roux, coquillages). Personnage entier, centré, pieds ou base à 90 % de la hauteur, il remplit la toile en respectant la marge.
CONTRAINTES : image de 1024×1536 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

#### 12.02.3a — pièces isolées de la pose marina (joindre l'image de pose validée)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Marina, petite sirène de l'île aux trésors, en 3D stylisée douce : petite sirène au visage stylisé à grands yeux, queue turquoise brillante à écailles douces, longs cheveux roux ondulés, bijoux de coquillages nacrés.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : isoler une pièce de l'image de pose validée jointe.
Reprends exactement cette image : même toile, même taille, même position, même échelle. Garde uniquement [SUJET]. Complète la partie normalement cachée par les autres pièces sur environ 10 % de sa longueur (attache, haut du bras, cou, base des mèches) pour qu'elle puisse pivoter sans trou. Efface tout le reste. Ne change ni le style, ni les couleurs, ni l'épaisseur du trait, ni la position.
CONTRAINTES : image de 1024×1536 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/pnj/marina/marina_tq_corps` | marina_tq_corps.png | 1024×1536 | Marina (Petite sirène, queue turquoise, cheveux roux, coquillages) de 3/4 vers la droite : corps sans tête ni bras ou ailes mobiles, à sa place exacte sur la toile de pose |
| `characters/pnj/marina/marina_tq_tete` | marina_tq_tete.png | 1024×1536 | Marina (Petite sirène, queue turquoise, cheveux roux, coquillages) de 3/4 vers la droite : tête sans traits du visage, cou complété, à sa place exacte sur la toile de pose |
| `characters/pnj/marina/marina_tq_expr_sourire` | marina_tq_expr_sourire.png | 1024×1536 | Marina (Petite sirène, queue turquoise, cheveux roux, coquillages) de 3/4 vers la droite : visage : sourire, à sa place exacte sur la toile de pose |
| `characters/pnj/marina/marina_tq_bras_repos` | marina_tq_bras_repos.png | 1024×1536 | Marina (Petite sirène, queue turquoise, cheveux roux, coquillages) de 3/4 vers la droite : bras au repos (pivot à l'épaule), à sa place exacte sur la toile de pose |

#### 12.02.3b — variantes dessinées sur la toile de la pose marina (joindre la pose validée et la feuille de référence)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Marina, petite sirène de l'île aux trésors, en 3D stylisée douce : petite sirène au visage stylisé à grands yeux, queue turquoise brillante à écailles douces, longs cheveux roux ondulés, bijoux de coquillages nacrés.
Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l'image de pose validée (rappel : ne rien changer au personnage de ces images).
Demande : dessiner une variante sur la même toile que l'image de pose validée jointe.
Même toile, même taille, même échelle, même point d'attache que dans l'image de pose (épaule, sommet du crâne, visage ou cou au même endroit au pixel près). Dessine uniquement [SUJET]. Rien d'autre sur l'image. Même style, mêmes couleurs, même épaisseur de trait que la pose validée.
CONTRAINTES : image de 1024×1536 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/pnj/marina/marina_tq_expr_parle` | marina_tq_expr_parle.png | 1024×1536 | Marina (Petite sirène, queue turquoise, cheveux roux, coquillages) de 3/4 vers la droite : visage : bouche ouverte qui parle, à sa place exacte sur la toile de pose |
| `characters/pnj/marina/marina_tq_expr_joie` | marina_tq_expr_joie.png | 1024×1536 | Marina (Petite sirène, queue turquoise, cheveux roux, coquillages) de 3/4 vers la droite : visage : joie, yeux en arcs, à sa place exacte sur la toile de pose |
| `characters/pnj/marina/marina_tq_bras_salut` | marina_tq_bras_salut.png | 1024×1536 | Marina (Petite sirène, queue turquoise, cheveux roux, coquillages) de 3/4 vers la droite : bras levé qui salue (pivot à l'épaule), à sa place exacte sur la toile de pose |

#### 12.03 — personnages des histoires (une image chacun, sans calques)

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : personnage secondaire d'une histoire pour enfants, en pied, une seule image. Joindre la feuille de Kenza validée (échelle et style).
Sujet : [SUJET]
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `characters/pnj/histoires/histoire_perso_noisette` | histoire_perso_noisette.png | 1024×1024 | Personnage d'histoire en une seule image (sans calques) : Noisette l'écureuil roux, grosse queue en panache, de 3/4 vers la droite, sourire, en pied |
| `characters/pnj/histoires/histoire_perso_flocon` | histoire_perso_flocon.png | 1024×1024 | Personnage d'histoire en une seule image (sans calques) : la fée Flocon, robe bleu glacier, ailes givrées, de 3/4 vers la droite, sourire, en pied |
| `characters/pnj/histoires/histoire_perso_mila` | histoire_perso_mila.png | 1024×1024 | Personnage d'histoire en une seule image (sans calques) : Mila, petite fille joyeuse, de 3/4 vers la droite, sourire, en pied |
| `characters/pnj/histoires/histoire_perso_lou` | histoire_perso_lou.png | 1024×1024 | Personnage d'histoire en une seule image (sans calques) : Lou, petit garçon curieux, de 3/4 vers la droite, sourire, en pied |
| `characters/pnj/histoires/histoire_perso_lina` | histoire_perso_lina.png | 1024×1024 | Personnage d'histoire en une seule image (sans calques) : Lina, petite fille qui tient un ballon (h_04), de 3/4 vers la droite, sourire, en pied |
| `characters/pnj/histoires/histoire_perso_toto` | histoire_perso_toto.png | 1024×1024 | Personnage d'histoire en une seule image (sans calques) : Toto, petit garçon espiègle, de 3/4 vers la droite, sourire, en pied |
| `characters/pnj/histoires/histoire_perso_tortue` | histoire_perso_tortue.png | 1024×1024 | Personnage d'histoire en une seule image (sans calques) : la Tortue, carapace verte à motifs ronds, air paisible, de 3/4 vers la droite, sourire, en pied |
| `characters/pnj/histoires/histoire_perso_lutins` | histoire_perso_lutins.png | 1024×1024 | Personnage d'histoire en une seule image (sans calques) : les lutins : trois petits lutins côte à côte, bonnets pointus colorés, de 3/4 vers la droite, sourire, en pied |

#### 12.04 — couvertures des 15 histoires et scènes manquantes

Le résumé de chaque histoire est dans `assets/content/stories.json` : en tirer une scène simple (lieu, personnages, action), sans écriture.

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : illustration plein cadre d'histoire pour enfants. Joindre la vue type validée et les feuilles des personnages présents.
Exception illustration fixe : rendu cartoon cinématographique plus détaillé, visages un peu plus détaillés mais identiques aux fiches de référence, toujours dessinés.
Sujet : [SUJET]
CONTRAINTES : image de 1536×1024 px exactement (paysage, taille native), pleine et opaque. Tout élément important dans le rectangle central x 85→1451, y 166→857 (les bords peuvent être recadrés selon l'écran). Rien d'important dans la bande haute de 80 px ni dans le coin bas gauche (environ 150×150 px) : l'interface s'y place. Aucun texte, aucune lettre, aucun chiffre, aucune enseigne lisible. Lumière principale en haut à gauche. Personnages autorisés (ceux de l'histoire), jamais effrayants.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `story/histoires/h_01/histoire_h_01_couverture` | histoire_h_01_couverture.png | 1536×1024 | Illustration de couverture de l'histoire h_01 « La mûre sur le mur » : scène principale avec ses personnages, sans aucun texte ni titre |
| `story/histoires/h_02/histoire_h_02_couverture` | histoire_h_02_couverture.png | 1536×1024 | Illustration de couverture de l'histoire h_02 « La fée sur la lune » : scène principale avec ses personnages, sans aucun texte ni titre |
| `story/histoires/h_03/histoire_h_03_couverture` | histoire_h_03_couverture.png | 1536×1024 | Illustration de couverture de l'histoire h_03 « La porte du donjon » : scène principale avec ses personnages, sans aucun texte ni titre |
| `story/histoires/h_04/histoire_h_04_couverture` | histoire_h_04_couverture.png | 1536×1024 | Illustration de couverture de l'histoire h_04 « Le ballon de Lina » : scène principale avec ses personnages, sans aucun texte ni titre |
| `story/histoires/h_05/histoire_h_05_couverture` | histoire_h_05_couverture.png | 1536×1024 | Illustration de couverture de l'histoire h_05 « La perle bleue » : scène principale avec ses personnages, sans aucun texte ni titre |
| `story/histoires/h_06/histoire_h_06_couverture` | histoire_h_06_couverture.png | 1536×1024 | Illustration de couverture de l'histoire h_06 « L'ours de neige » : scène principale avec ses personnages, sans aucun texte ni titre |
| `story/histoires/h_07/histoire_h_07_couverture` | histoire_h_07_couverture.png | 1536×1024 | Illustration de couverture de l'histoire h_07 « Le pont de sucre » : scène principale avec ses personnages, sans aucun texte ni titre |
| `story/histoires/h_08/histoire_h_08_couverture` | histoire_h_08_couverture.png | 1536×1024 | Illustration de couverture de l'histoire h_08 « L'étoile qui avait glissé » : scène principale avec ses personnages, sans aucun texte ni titre |
| `story/histoires/h_09/histoire_h_09_couverture` | histoire_h_09_couverture.png | 1536×1024 | Illustration de couverture de l'histoire h_09 « Le petit nuage qui voulait jouer » : scène principale avec ses personnages, sans aucun texte ni titre |
| `story/histoires/h_10/histoire_h_10_couverture` | histoire_h_10_couverture.png | 1536×1024 | Illustration de couverture de l'histoire h_10 « Le hoquet de Pistache » : scène principale avec ses personnages, sans aucun texte ni titre |
| `story/histoires/h_11/histoire_h_11_couverture` | histoire_h_11_couverture.png | 1536×1024 | Illustration de couverture de l'histoire h_11 « La graine de Kenza » : scène principale avec ses personnages, sans aucun texte ni titre |
| `story/histoires/h_12/histoire_h_12_couverture` | histoire_h_12_couverture.png | 1536×1024 | Illustration de couverture de l'histoire h_12 « Les lettres de la bibliothèque » : scène principale avec ses personnages, sans aucun texte ni titre |
| `story/histoires/h_13/histoire_h_13_couverture` | histoire_h_13_couverture.png | 1536×1024 | Illustration de couverture de l'histoire h_13 « Pinçon veut voir le ciel » : scène principale avec ses personnages, sans aucun texte ni titre |
| `story/histoires/h_14/histoire_h_14_couverture` | histoire_h_14_couverture.png | 1536×1024 | Illustration de couverture de l'histoire h_14 « Les lanternes du palais de glace » : scène principale avec ses personnages, sans aucun texte ni titre |
| `story/histoires/h_15/histoire_h_15_couverture` | histoire_h_15_couverture.png | 1536×1024 | Illustration de couverture de l'histoire h_15 « Le pont qui chante » : scène principale avec ses personnages, sans aucun texte ni titre |
| `story/scenes/ciel/scene_ciel` | scene_ciel.png | 1536×1024 | Fond de page d'histoire, royaume des nuages : grands nuages ronds, lune et étoiles, arc-en-ciel — partie basse dégagée pour les personnages |
| `story/scenes/neige/scene_neige` | scene_neige.png | 1536×1024 | Fond de page d'histoire, paysage de neige : collines blanches, sapins, palais de glace lointain — partie basse dégagée pour les personnages |
| `story/scenes/bonbons/scene_bonbons` | scene_bonbons.png | 1536×1024 | Fond de page d'histoire, pays des bonbons : collines de crème, sucettes, pont de sucre — partie basse dégagée pour les personnages |

#### 12.05 — images de mots du merveilleux

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : objet seul pour une application d'enfants de 5 ans. Joindre la planche d'objets validée.
Sujet : [SUJET]
Cadrage : objet centré, vu de face légèrement en 3/4, occupe environ 70 % de l'image ; s'il est recoloré par l'application, couleur claire unie
sans motif.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `icons/mots/mot_fee` | mot_fee.png | 1024×1024 | Image du mot « fee » : une fée générique (différent de Luna, Kenza, Zakaria et des gardiens), en pied, centré, lisible à 80 pt, sans texte |
| `icons/mots/mot_prince` | mot_prince.png | 1024×1024 | Image du mot « prince » : un petit prince générique (différent de Luna, Kenza, Zakaria et des gardiens), en pied, centré, lisible à 80 pt, sans texte |
| `icons/mots/mot_princesse` | mot_princesse.png | 1024×1024 | Image du mot « princesse » : une petite princesse générique (différent de Luna, Kenza, Zakaria et des gardiens), en pied, centré, lisible à 80 pt, sans texte |
| `icons/mots/mot_lutin` | mot_lutin.png | 1024×1024 | Image du mot « lutin » : un lutin générique (différent de Luna, Kenza, Zakaria et des gardiens), en pied, centré, lisible à 80 pt, sans texte |
| `icons/mots/mot_dragon` | mot_dragon.png | 1024×1024 | Image du mot « dragon » : un dragon gentil générique (différent de Luna, Kenza, Zakaria et des gardiens), en pied, centré, lisible à 80 pt, sans texte |
| `icons/mots/mot_licorne` | mot_licorne.png | 1024×1024 | Image du mot « licorne » : une licorne générique (différent de Luna, Kenza, Zakaria et des gardiens), en pied, centré, lisible à 80 pt, sans texte |
| `icons/mots/mot_magicien` | mot_magicien.png | 1024×1024 | Image du mot « magicien » : un magicien générique (différent de Luna, Kenza, Zakaria et des gardiens), en pied, centré, lisible à 80 pt, sans texte |
| `icons/mots/mot_sirene` | mot_sirene.png | 1024×1024 | Image du mot « sirene » : une sirène générique (différent de Luna, Kenza, Zakaria et des gardiens), en pied, centré, lisible à 80 pt, sans texte |

#### 12.06 — diplôme et carte de la saison 2

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : [SUJET]
CONTRAINTES : image de 1536×1024 px exactement (paysage, taille native), pleine et opaque. Tout élément important dans le rectangle central x 85→1451, y 166→857 (les bords peuvent être recadrés selon l'écran). Rien d'important dans la bande haute de 80 px ni dans le coin bas gauche (environ 150×150 px) : l'interface s'y place. Aucun texte, aucune lettre, aucun chiffre, aucune enseigne lisible. Lumière principale en haut à gauche. Pas de personnage. Pour le diplôme, tout le centre reste vide (le texte est écrit par l'application).
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `ui/progression/diplome_cadre` | diplome_cadre.png | 1536×1024 | Cadre de diplôme paysage en parchemin crème, bordure de fleurs et d'étoiles dorées, sceau rond vide en bas, tout le centre vide (texte écrit par Flutter et par le PDF) |
| `story/narration/carte_saison2` | carte_saison2.png | 1536×1024 | Grande carte dépliée au-delà du royaume (saison 2) : nouvelles terres esquissées, observatoire, port, ruche, chemins en pointillés, sans écriture |

## Lot 13 — Déclinaisons complètes (P2)

#### 13.01 — premiers plans des lieux extérieurs et tuiles de carte par thème

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : reprends exactement l'image jointe (le plan ou la tuile par défaut validé) : même toile, même tracé, mêmes formes et même emprise,
et transforme seulement le sol, la végétation et les petits objets selon le thème.
Sujet : [SUJET]
CONTRAINTES : 1536×1024 px exactement ; les tuiles de carte restent pleines et opaques et se raccordent bord à bord ; les premiers plans gardent
leur fond transparent réel ; aucun texte ; lumière en haut à gauche.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `themes/licornes/worlds/chateau_kenza/licornes_chateau_kenza_near` | licornes_chateau_kenza_near.png | 1536×1024 | Premier plan du lieu chateau_kenza dans le thème licornes : mêmes formes et même emprise que chateau_kenza_near, sol et végétation transformés (nuages-arcs-en-ciel et petites étoiles) |
| `themes/licornes/worlds/jardin_lettres/licornes_jardin_lettres_near` | licornes_jardin_lettres_near.png | 1536×1024 | Premier plan du lieu jardin_lettres dans le thème licornes : mêmes formes et même emprise que jardin_lettres_near, sol et végétation transformés (nuages-arcs-en-ciel et petites étoiles) |
| `themes/licornes/worlds/foret_sons/licornes_foret_sons_near` | licornes_foret_sons_near.png | 1536×1024 | Premier plan du lieu foret_sons dans le thème licornes : mêmes formes et même emprise que foret_sons_near, sol et végétation transformés (nuages-arcs-en-ciel et petites étoiles) |
| `themes/licornes/worlds/gare_syllabes/licornes_gare_syllabes_near` | licornes_gare_syllabes_near.png | 1536×1024 | Premier plan du lieu gare_syllabes dans le thème licornes : mêmes formes et même emprise que gare_syllabes_near, sol et végétation transformés (nuages-arcs-en-ciel et petites étoiles) |
| `themes/licornes/worlds/village_maths/licornes_village_maths_near` | licornes_village_maths_near.png | 1536×1024 | Premier plan du lieu village_maths dans le thème licornes : mêmes formes et même emprise que village_maths_near, sol et végétation transformés (nuages-arcs-en-ciel et petites étoiles) |
| `themes/licornes/worlds/ile_tresors/licornes_ile_tresors_near` | licornes_ile_tresors_near.png | 1536×1024 | Premier plan du lieu ile_tresors dans le thème licornes : mêmes formes et même emprise que ile_tresors_near, sol et végétation transformés (nuages-arcs-en-ciel et petites étoiles) |
| `themes/licornes/worlds/tour_zakaria/licornes_tour_zakaria_near` | licornes_tour_zakaria_near.png | 1536×1024 | Premier plan du lieu tour_zakaria dans le thème licornes : mêmes formes et même emprise que tour_zakaria_near, sol et végétation transformés (nuages-arcs-en-ciel et petites étoiles) |
| `themes/licornes/worlds/carte/licornes_carte_tile_01` | licornes_carte_tile_01.png | 1536×1024 | Tuile 1/3 de la carte dans le thème licornes : même tracé de terrain, de chemins et d'emplacements que carte_tile_01, sol et végétation transformés (nuages-arcs-en-ciel et petites étoiles) |
| `themes/licornes/worlds/carte/licornes_carte_tile_02` | licornes_carte_tile_02.png | 1536×1024 | Tuile 2/3 de la carte dans le thème licornes : même tracé de terrain, de chemins et d'emplacements que carte_tile_02, sol et végétation transformés (nuages-arcs-en-ciel et petites étoiles) |
| `themes/licornes/worlds/carte/licornes_carte_tile_03` | licornes_carte_tile_03.png | 1536×1024 | Tuile 3/3 de la carte dans le thème licornes : même tracé de terrain, de chemins et d'emplacements que carte_tile_03, sol et végétation transformés (nuages-arcs-en-ciel et petites étoiles) |
| `themes/neiges/worlds/chateau_kenza/neiges_chateau_kenza_near` | neiges_chateau_kenza_near.png | 1536×1024 | Premier plan du lieu chateau_kenza dans le thème neiges : mêmes formes et même emprise que chateau_kenza_near, sol et végétation transformés (sapins enneigés et congères) |
| `themes/neiges/worlds/jardin_lettres/neiges_jardin_lettres_near` | neiges_jardin_lettres_near.png | 1536×1024 | Premier plan du lieu jardin_lettres dans le thème neiges : mêmes formes et même emprise que jardin_lettres_near, sol et végétation transformés (sapins enneigés et congères) |
| `themes/neiges/worlds/foret_sons/neiges_foret_sons_near` | neiges_foret_sons_near.png | 1536×1024 | Premier plan du lieu foret_sons dans le thème neiges : mêmes formes et même emprise que foret_sons_near, sol et végétation transformés (sapins enneigés et congères) |
| `themes/neiges/worlds/gare_syllabes/neiges_gare_syllabes_near` | neiges_gare_syllabes_near.png | 1536×1024 | Premier plan du lieu gare_syllabes dans le thème neiges : mêmes formes et même emprise que gare_syllabes_near, sol et végétation transformés (sapins enneigés et congères) |
| `themes/neiges/worlds/village_maths/neiges_village_maths_near` | neiges_village_maths_near.png | 1536×1024 | Premier plan du lieu village_maths dans le thème neiges : mêmes formes et même emprise que village_maths_near, sol et végétation transformés (sapins enneigés et congères) |
| `themes/neiges/worlds/ile_tresors/neiges_ile_tresors_near` | neiges_ile_tresors_near.png | 1536×1024 | Premier plan du lieu ile_tresors dans le thème neiges : mêmes formes et même emprise que ile_tresors_near, sol et végétation transformés (sapins enneigés et congères) |
| `themes/neiges/worlds/tour_zakaria/neiges_tour_zakaria_near` | neiges_tour_zakaria_near.png | 1536×1024 | Premier plan du lieu tour_zakaria dans le thème neiges : mêmes formes et même emprise que tour_zakaria_near, sol et végétation transformés (sapins enneigés et congères) |
| `themes/neiges/worlds/carte/neiges_carte_tile_01` | neiges_carte_tile_01.png | 1536×1024 | Tuile 1/3 de la carte dans le thème neiges : même tracé de terrain, de chemins et d'emplacements que carte_tile_01, sol et végétation transformés (sapins enneigés et congères) |
| `themes/neiges/worlds/carte/neiges_carte_tile_02` | neiges_carte_tile_02.png | 1536×1024 | Tuile 2/3 de la carte dans le thème neiges : même tracé de terrain, de chemins et d'emplacements que carte_tile_02, sol et végétation transformés (sapins enneigés et congères) |
| `themes/neiges/worlds/carte/neiges_carte_tile_03` | neiges_carte_tile_03.png | 1536×1024 | Tuile 3/3 de la carte dans le thème neiges : même tracé de terrain, de chemins et d'emplacements que carte_tile_03, sol et végétation transformés (sapins enneigés et congères) |
| `themes/sirenes/worlds/chateau_kenza/sirenes_chateau_kenza_near` | sirenes_chateau_kenza_near.png | 1536×1024 | Premier plan du lieu chateau_kenza dans le thème sirenes : mêmes formes et même emprise que chateau_kenza_near, sol et végétation transformés (coraux, algues et coquillages) |
| `themes/sirenes/worlds/jardin_lettres/sirenes_jardin_lettres_near` | sirenes_jardin_lettres_near.png | 1536×1024 | Premier plan du lieu jardin_lettres dans le thème sirenes : mêmes formes et même emprise que jardin_lettres_near, sol et végétation transformés (coraux, algues et coquillages) |
| `themes/sirenes/worlds/foret_sons/sirenes_foret_sons_near` | sirenes_foret_sons_near.png | 1536×1024 | Premier plan du lieu foret_sons dans le thème sirenes : mêmes formes et même emprise que foret_sons_near, sol et végétation transformés (coraux, algues et coquillages) |
| `themes/sirenes/worlds/gare_syllabes/sirenes_gare_syllabes_near` | sirenes_gare_syllabes_near.png | 1536×1024 | Premier plan du lieu gare_syllabes dans le thème sirenes : mêmes formes et même emprise que gare_syllabes_near, sol et végétation transformés (coraux, algues et coquillages) |
| `themes/sirenes/worlds/village_maths/sirenes_village_maths_near` | sirenes_village_maths_near.png | 1536×1024 | Premier plan du lieu village_maths dans le thème sirenes : mêmes formes et même emprise que village_maths_near, sol et végétation transformés (coraux, algues et coquillages) |
| `themes/sirenes/worlds/ile_tresors/sirenes_ile_tresors_near` | sirenes_ile_tresors_near.png | 1536×1024 | Premier plan du lieu ile_tresors dans le thème sirenes : mêmes formes et même emprise que ile_tresors_near, sol et végétation transformés (coraux, algues et coquillages) |
| `themes/sirenes/worlds/tour_zakaria/sirenes_tour_zakaria_near` | sirenes_tour_zakaria_near.png | 1536×1024 | Premier plan du lieu tour_zakaria dans le thème sirenes : mêmes formes et même emprise que tour_zakaria_near, sol et végétation transformés (coraux, algues et coquillages) |
| `themes/sirenes/worlds/carte/sirenes_carte_tile_01` | sirenes_carte_tile_01.png | 1536×1024 | Tuile 1/3 de la carte dans le thème sirenes : même tracé de terrain, de chemins et d'emplacements que carte_tile_01, sol et végétation transformés (coraux, algues et coquillages) |
| `themes/sirenes/worlds/carte/sirenes_carte_tile_02` | sirenes_carte_tile_02.png | 1536×1024 | Tuile 2/3 de la carte dans le thème sirenes : même tracé de terrain, de chemins et d'emplacements que carte_tile_02, sol et végétation transformés (coraux, algues et coquillages) |
| `themes/sirenes/worlds/carte/sirenes_carte_tile_03` | sirenes_carte_tile_03.png | 1536×1024 | Tuile 3/3 de la carte dans le thème sirenes : même tracé de terrain, de chemins et d'emplacements que carte_tile_03, sol et végétation transformés (coraux, algues et coquillages) |
| `themes/fees/worlds/chateau_kenza/fees_chateau_kenza_near` | fees_chateau_kenza_near.png | 1536×1024 | Premier plan du lieu chateau_kenza dans le thème fees : mêmes formes et même emprise que chateau_kenza_near, sol et végétation transformés (fougères, champignons de fée et fleurs-clochettes) |
| `themes/fees/worlds/jardin_lettres/fees_jardin_lettres_near` | fees_jardin_lettres_near.png | 1536×1024 | Premier plan du lieu jardin_lettres dans le thème fees : mêmes formes et même emprise que jardin_lettres_near, sol et végétation transformés (fougères, champignons de fée et fleurs-clochettes) |
| `themes/fees/worlds/foret_sons/fees_foret_sons_near` | fees_foret_sons_near.png | 1536×1024 | Premier plan du lieu foret_sons dans le thème fees : mêmes formes et même emprise que foret_sons_near, sol et végétation transformés (fougères, champignons de fée et fleurs-clochettes) |
| `themes/fees/worlds/gare_syllabes/fees_gare_syllabes_near` | fees_gare_syllabes_near.png | 1536×1024 | Premier plan du lieu gare_syllabes dans le thème fees : mêmes formes et même emprise que gare_syllabes_near, sol et végétation transformés (fougères, champignons de fée et fleurs-clochettes) |
| `themes/fees/worlds/village_maths/fees_village_maths_near` | fees_village_maths_near.png | 1536×1024 | Premier plan du lieu village_maths dans le thème fees : mêmes formes et même emprise que village_maths_near, sol et végétation transformés (fougères, champignons de fée et fleurs-clochettes) |
| `themes/fees/worlds/ile_tresors/fees_ile_tresors_near` | fees_ile_tresors_near.png | 1536×1024 | Premier plan du lieu ile_tresors dans le thème fees : mêmes formes et même emprise que ile_tresors_near, sol et végétation transformés (fougères, champignons de fée et fleurs-clochettes) |
| `themes/fees/worlds/tour_zakaria/fees_tour_zakaria_near` | fees_tour_zakaria_near.png | 1536×1024 | Premier plan du lieu tour_zakaria dans le thème fees : mêmes formes et même emprise que tour_zakaria_near, sol et végétation transformés (fougères, champignons de fée et fleurs-clochettes) |
| `themes/fees/worlds/carte/fees_carte_tile_01` | fees_carte_tile_01.png | 1536×1024 | Tuile 1/3 de la carte dans le thème fees : même tracé de terrain, de chemins et d'emplacements que carte_tile_01, sol et végétation transformés (fougères, champignons de fée et fleurs-clochettes) |
| `themes/fees/worlds/carte/fees_carte_tile_02` | fees_carte_tile_02.png | 1536×1024 | Tuile 2/3 de la carte dans le thème fees : même tracé de terrain, de chemins et d'emplacements que carte_tile_02, sol et végétation transformés (fougères, champignons de fée et fleurs-clochettes) |
| `themes/fees/worlds/carte/fees_carte_tile_03` | fees_carte_tile_03.png | 1536×1024 | Tuile 3/3 de la carte dans le thème fees : même tracé de terrain, de chemins et d'emplacements que carte_tile_03, sol et végétation transformés (fougères, champignons de fée et fleurs-clochettes) |
| `themes/bonbons/worlds/chateau_kenza/bonbons_chateau_kenza_near` | bonbons_chateau_kenza_near.png | 1536×1024 | Premier plan du lieu chateau_kenza dans le thème bonbons : mêmes formes et même emprise que chateau_kenza_near, sol et végétation transformés (sucres d'orge, sucettes et guimauves) |
| `themes/bonbons/worlds/jardin_lettres/bonbons_jardin_lettres_near` | bonbons_jardin_lettres_near.png | 1536×1024 | Premier plan du lieu jardin_lettres dans le thème bonbons : mêmes formes et même emprise que jardin_lettres_near, sol et végétation transformés (sucres d'orge, sucettes et guimauves) |
| `themes/bonbons/worlds/foret_sons/bonbons_foret_sons_near` | bonbons_foret_sons_near.png | 1536×1024 | Premier plan du lieu foret_sons dans le thème bonbons : mêmes formes et même emprise que foret_sons_near, sol et végétation transformés (sucres d'orge, sucettes et guimauves) |
| `themes/bonbons/worlds/gare_syllabes/bonbons_gare_syllabes_near` | bonbons_gare_syllabes_near.png | 1536×1024 | Premier plan du lieu gare_syllabes dans le thème bonbons : mêmes formes et même emprise que gare_syllabes_near, sol et végétation transformés (sucres d'orge, sucettes et guimauves) |
| `themes/bonbons/worlds/village_maths/bonbons_village_maths_near` | bonbons_village_maths_near.png | 1536×1024 | Premier plan du lieu village_maths dans le thème bonbons : mêmes formes et même emprise que village_maths_near, sol et végétation transformés (sucres d'orge, sucettes et guimauves) |
| `themes/bonbons/worlds/ile_tresors/bonbons_ile_tresors_near` | bonbons_ile_tresors_near.png | 1536×1024 | Premier plan du lieu ile_tresors dans le thème bonbons : mêmes formes et même emprise que ile_tresors_near, sol et végétation transformés (sucres d'orge, sucettes et guimauves) |
| `themes/bonbons/worlds/tour_zakaria/bonbons_tour_zakaria_near` | bonbons_tour_zakaria_near.png | 1536×1024 | Premier plan du lieu tour_zakaria dans le thème bonbons : mêmes formes et même emprise que tour_zakaria_near, sol et végétation transformés (sucres d'orge, sucettes et guimauves) |
| `themes/bonbons/worlds/carte/bonbons_carte_tile_01` | bonbons_carte_tile_01.png | 1536×1024 | Tuile 1/3 de la carte dans le thème bonbons : même tracé de terrain, de chemins et d'emplacements que carte_tile_01, sol et végétation transformés (sucres d'orge, sucettes et guimauves) |
| `themes/bonbons/worlds/carte/bonbons_carte_tile_02` | bonbons_carte_tile_02.png | 1536×1024 | Tuile 2/3 de la carte dans le thème bonbons : même tracé de terrain, de chemins et d'emplacements que carte_tile_02, sol et végétation transformés (sucres d'orge, sucettes et guimauves) |
| `themes/bonbons/worlds/carte/bonbons_carte_tile_03` | bonbons_carte_tile_03.png | 1536×1024 | Tuile 3/3 de la carte dans le thème bonbons : même tracé de terrain, de chemins et d'emplacements que carte_tile_03, sol et végétation transformés (sucres d'orge, sucettes et guimauves) |

#### 13.02 — objets d'habillage des thèmes

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : objet seul pour une application d'enfants de 5 ans. Joindre la planche d'objets validée.
Sujet : [SUJET]
Cadrage : objet centré, vu de face légèrement en 3/4, occupe environ 70 % de l'image ; s'il est recoloré par l'application, couleur claire unie
sans motif.
CONTRAINTES : image de 1024×1024 px exactement (taille native, sans agrandissement). PNG à fond transparent réel (canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d'ombre portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni coloré autour du sujet.
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `themes/princesses/props/princesses_rosier` | princesses_rosier.png | 1024×1024 | Objet d'habillage du thème princesses : rosier, seul, posé au sol, vu de face légèrement en 3/4 |
| `themes/princesses/props/princesses_carrosse_citrouille` | princesses_carrosse_citrouille.png | 1024×1024 | Objet d'habillage du thème princesses : carrosse citrouille, seul, posé au sol, vu de face légèrement en 3/4 |
| `themes/princesses/props/princesses_fontaine_coeur` | princesses_fontaine_coeur.png | 1024×1024 | Objet d'habillage du thème princesses : fontaine coeur, seul, posé au sol, vu de face légèrement en 3/4 |
| `themes/licornes/props/licornes_nuage_arc_en_ciel` | licornes_nuage_arc_en_ciel.png | 1024×1024 | Objet d'habillage du thème licornes : nuage arc en ciel, seul, posé au sol, vu de face légèrement en 3/4 |
| `themes/licornes/props/licornes_etoile_geante` | licornes_etoile_geante.png | 1024×1024 | Objet d'habillage du thème licornes : etoile geante, seul, posé au sol, vu de face légèrement en 3/4 |
| `themes/licornes/props/licornes_licorne_peluche` | licornes_licorne_peluche.png | 1024×1024 | Objet d'habillage du thème licornes : licorne peluche, seul, posé au sol, vu de face légèrement en 3/4 |
| `themes/neiges/props/neiges_bonhomme_neige` | neiges_bonhomme_neige.png | 1024×1024 | Objet d'habillage du thème neiges : bonhomme neige, seul, posé au sol, vu de face légèrement en 3/4 |
| `themes/neiges/props/neiges_cristal_glace` | neiges_cristal_glace.png | 1024×1024 | Objet d'habillage du thème neiges : cristal glace, seul, posé au sol, vu de face légèrement en 3/4 |
| `themes/neiges/props/neiges_sapin_neige` | neiges_sapin_neige.png | 1024×1024 | Objet d'habillage du thème neiges : sapin neige, seul, posé au sol, vu de face légèrement en 3/4 |
| `themes/sirenes/props/sirenes_corail` | sirenes_corail.png | 1024×1024 | Objet d'habillage du thème sirenes : corail, seul, posé au sol, vu de face légèrement en 3/4 |
| `themes/sirenes/props/sirenes_coquillage_geant` | sirenes_coquillage_geant.png | 1024×1024 | Objet d'habillage du thème sirenes : coquillage geant, seul, posé au sol, vu de face légèrement en 3/4 |
| `themes/sirenes/props/sirenes_algue` | sirenes_algue.png | 1024×1024 | Objet d'habillage du thème sirenes : algue, seul, posé au sol, vu de face légèrement en 3/4 |
| `themes/fees/props/fees_champignon_fee` | fees_champignon_fee.png | 1024×1024 | Objet d'habillage du thème fees : champignon fee, seul, posé au sol, vu de face légèrement en 3/4 |
| `themes/fees/props/fees_fleur_clochette` | fees_fleur_clochette.png | 1024×1024 | Objet d'habillage du thème fees : fleur clochette, seul, posé au sol, vu de face légèrement en 3/4 |
| `themes/fees/props/fees_maison_champignon` | fees_maison_champignon.png | 1024×1024 | Objet d'habillage du thème fees : maison champignon, seul, posé au sol, vu de face légèrement en 3/4 |
| `themes/bonbons/props/bonbons_sucre_orge` | bonbons_sucre_orge.png | 1024×1024 | Objet d'habillage du thème bonbons : sucre orge, seul, posé au sol, vu de face légèrement en 3/4 |
| `themes/bonbons/props/bonbons_sucette` | bonbons_sucette.png | 1024×1024 | Objet d'habillage du thème bonbons : sucette, seul, posé au sol, vu de face légèrement en 3/4 |
| `themes/bonbons/props/bonbons_cupcake` | bonbons_cupcake.png | 1024×1024 | Objet d'habillage du thème bonbons : cupcake, seul, posé au sol, vu de face légèrement en 3/4 |

#### 13.03 — compléments

Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :

```
STYLE « Aventure féerique premium » : rendu 3D stylisé de film d'animation familial, volumes ronds et pleins, finition brillante et soignée, ambiance de conte de fées joyeuse et lumineuse. Personnages au visage STYLISÉ, jamais photographique : très grands yeux expressifs à deux reflets blancs, nez minuscule, bouche simple, joues rosées, peau lisse sans pores ; proportions chibi à grosse tête (Kenza environ 3,5 têtes de haut, Zakaria environ 4).
PALETTE OFFICIELLE : Lavande #B49AEB, Rose royal #F49AC2, Or magique #FFC94A, Turquoise #63D9C6, Bleu ciel #8CCBFF, Vert féerique #A6DB92, Violet nuit #39245D (ombres les plus sombres, à la place du noir), Crème #FFF5E3 (lumières chaudes et blancs) ; les tenues des personnages gardent les couleurs de leur description.
LUMIÈRE : principale chaude et dorée en haut à gauche, lumière d'ambiance douce rosée, fin liseré lavande sur le bord droit des volumes ; ombres propres douces teintées de violet nuit à faible opacité, jamais grises ni noires ; petits reflets spéculaires nets sur les yeux, l'or, les pierres et le satin.
MATIÈRES : satin et tulle à fines paillettes scintillantes, or poli brillant aux bords arrondis, pierres en forme de cœur roses ou violettes translucides, pelage de peluche très doux, cheveux en mèches souples et brillantes, cristal irisé.
CONTOURS : aucun trait noir ; silhouette lisible par le contraste des volumes et un fin liseré un ton plus sombre que la couleur de la zone ; bords nets, propres, antialiasés.
DÉCORS (seulement quand un décor est demandé) : royaume féerique lumineux, château lavande aux toits violets et dorures, cascades, ponts arrondis, arbres en fleurs roses, papillons, ciel bleu clair à nuages ronds, profondeur douce.
À ÉVITER : visage photoréaliste ou peau texturée sur un personnage de jeu ; tout texte, lettre, chiffre, logo ou étiquette de prénom ; fond non transparent quand la transparence est demandée ; damier de transparence dessiné ; ombre portée au sol ; halo blanc ou coloré autour du sujet ; noir pur ; couleurs néon ; ambiance sombre ou inquiétante ; flou de profondeur sur le sujet.
Demande : [SUJET]
CONTRAINTES : taille de la colonne « Toile » exactement ; fond transparent réel sauf pour l'écran de chargement (opaque) ; aucun texte ;
lumière en haut à gauche ; joindre l'élément validé dont il dérive (emblème, planche d'objets, planche d'interface).
À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.
```

| Identifiant | Fichier à livrer | Toile | [SUJET] à recopier |
|---|---|---|---|
| `icons/navigation/nav_imprimer` | nav_imprimer.png | 1024×1024 | Pictogramme de bouton : petite imprimante ronde d'où sort une feuille ornée d'un ruban (diplôme) — dessiné en blanc crème avec contour et ombre propre, posé par Flutter sur le bouton rond teinté |
| `icons/trophees/trophee_quest` | trophee_quest.png | 1024×1024 | Trophée « Quête accomplie » : médaille ronde dorée à ruban portant un parchemin roulé et une clé — emblème différent de tous les autres trophées, sans texte |
| `app/icone_app_monochrome` | icone_app_monochrome.png | 1024×1024 | Version monochrome du premier plan (silhouette blanche unie du château et de l'étoile) pour les icônes à thème d'Android 13 |
| `ui/ecran_lancement_fond` | ecran_lancement_fond.png | 1024×1536 | Fond d'écran de chargement portrait : ciel violet pastel, nuages ronds, silhouette du château au loin en bas, centre dégagé pour l'emblème |

