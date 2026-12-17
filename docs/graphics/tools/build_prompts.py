#!/usr/bin/env python3
"""Génère docs/graphics/IMAGE_GENERATION_PROMPTS.md à partir de l'inventaire et des blocs de ART_DIRECTION_REQUIREMENTS.md.

Usage (depuis n'importe quel dossier) : python3 docs/graphics/tools/build_prompts.py, puis python3 docs/graphics/tools/build_manifest.py.
Python 3 standard, sans dépendance. Ne jamais modifier IMAGE_GENERATION_PROMPTS.md à la main : modifier ce script ou les blocs, puis régénérer.
"""
import csv
import os
import re

G = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')) + os.sep
rows = list(csv.DictReader(open(G + 'ASSETS_INVENTORY.csv', encoding='utf-8-sig'), delimiter=';'))
by_id = {r['id']: r for r in rows}
used = set()
out = []

# Textes définitifs lus dans ART_DIRECTION_REQUIREMENTS.md (mot pour mot) : bloc [STYLE] et descriptions des personnages.
ART = open(G + 'ART_DIRECTION_REQUIREMENTS.md', encoding='utf-8').read()


def bloc(name):
    m = re.search(r'<!-- bloc:%s[^>]*-->\n```text\n(.*?)\n```' % re.escape(name), ART, re.S)
    assert m, 'bloc absent de ART_DIRECTION_REQUIREMENTS.md : ' + name
    return m.group(1)


STYLE_TXT = bloc('STYLE')
DESC = {k: bloc('DESCRIPTION_' + k) for k in ('KENZA', 'ZAKARIA', 'LUNA')}
for _line in bloc('DESCRIPTIONS_GARDIENS').splitlines():
    _k, _v = _line.split(' : ', 1)
    DESC[_k.replace('DESCRIPTION_', '')] = _v
JOINDRE = ('Joindre : les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage) et l\'image de pose validée '
           '(rappel : ne rien changer au personnage de ces images).')
EXCEPTION_FIXE = 'Exception illustration fixe : rendu cartoon cinématographique plus détaillé, visages un peu plus détaillés mais identiques aux fiches de référence, toujours dessinés.'


def W(s=''):
    out.append(s)


def size(r):
    return '%s×%s' % (r['largeur_px'], r['hauteur_px'])


def sel(pred):
    return [r for r in rows if pred(r) and r['statut_existant'] != 'conserver']


def C_TR(w, h, extra=''):
    return ('CONTRAINTES : image de %s×%s px exactement (taille native, sans agrandissement). PNG à fond transparent réel '
            '(canal alpha ; aucun damier dessiné, aucun décor, aucun sol, aucune particule autour). Marge vide de 64 px sur '
            'chaque bord : rien ne touche le bord. Aucun texte, aucune lettre, aucun chiffre, aucun symbole écrit. Pas d\'ombre '
            'portée au sol. Lumière principale en haut à gauche, ombres propres en bas à droite. Bord net, sans halo blanc ni '
            'coloré autour du sujet.%s' % (w, h, (' ' + extra) if extra else ''))


def C_OP(extra=''):
    return ('CONTRAINTES : image de 1536×1024 px exactement (paysage, taille native), pleine et opaque. Tout élément important '
            'dans le rectangle central x 85→1451, y 166→857 (les bords peuvent être recadrés selon l\'écran). Rien d\'important '
            'dans la bande haute de 80 px ni dans le coin bas gauche (environ 150×150 px) : l\'interface s\'y place. Aucun texte, '
            'aucune lettre, aucun chiffre, aucune enseigne lisible. Lumière principale en haut à gauche. Pas de personnage.%s'
            % ((' ' + extra) if extra else ''))


EVITER = ('À ÉVITER : texte, lettres, chiffres, logo, filigrane, damier de transparence, ombre au sol, cadre ou bordure '
          'ajoutés, photoréalisme, éléments effrayants (dents pointues, yeux rouges, noir profond), détails plus fins que 4 px.')


def prompt(code, titre, ids, body, note=None):
    for i in ids:
        assert i in by_id, i
        used.add(i)
    W('#### %s — %s' % (code, titre))
    W()
    W('Produit : ' + ', '.join('`%s`' % i for i in ids) + '.')
    if note:
        W()
        W(note)
    W()
    W('```')
    W(body.strip())
    W('```')
    W()


def table(code, titre, template, items, cols=('Identifiant', 'Fichier à livrer', 'Toile', '[SUJET] à recopier'), subject=lambda r: r['description_visuelle'], note=None):
    if not items:
        return
    for r in items:
        used.add(r['id'])
    W('#### %s — %s' % (code, titre))
    W()
    if note:
        W(note)
        W()
    W('Prompt à coller (remplacer [SUJET] par la dernière colonne du tableau, une image par ligne, dans la même conversation) :')
    W()
    W('```')
    W(template.strip())
    W('```')
    W()
    W('| ' + ' | '.join(cols) + ' |')
    W('|' + '|'.join('---' for _ in cols) + '|')
    for r in items:
        W('| `%s` | %s | %s | %s |' % (r['id'], r['fichier'], size(r), subject(r).replace('|', '/')))
    W()


SOUS = ('[STYLE]\n[ADN]\n'
        'Demande : isoler une pièce de l\'image de pose validée jointe.\n'
        'Reprends exactement cette image : même toile, même taille, même position, même échelle. Garde uniquement [SUJET]. '
        'Complète la partie normalement cachée par les autres pièces sur environ 10 % de sa longueur (attache, haut du bras, '
        'cou, base des mèches) pour qu\'elle puisse pivoter sans trou. Efface tout le reste. Ne change ni le style, ni les '
        'couleurs, ni l\'épaisseur du trait, ni la position.\n')
VAR = ('[STYLE]\n[ADN]\n'
       'Demande : dessiner une variante sur la même toile que l\'image de pose validée jointe.\n'
       'Même toile, même taille, même échelle, même point d\'attache que dans l\'image de pose (épaule, sommet du crâne, '
       'visage ou cou au même endroit au pixel près). Dessine uniquement [SUJET]. Rien d\'autre sur l\'image. Même style, '
       'mêmes couleurs, même épaisseur de trait que la pose validée.\n')


def CH(w, h):
    return C_TR(w, h, 'Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place.') + '\n' + EVITER


def char_tables(prefix, lot, adn, code, poses, split):
    """split(r) -> 'A' (soustraction) ou 'B' (variante)"""
    items = sel(lambda r: r['id'].startswith(prefix) and r['lot'] == lot and r['categorie'] == 'personnage')
    for k, (posename, pid) in enumerate(poses, 1):
        sub = code + ('.%d' % k if len(poses) > 1 else '')
        group = [r for r in items if pid in r['dependances']]
        a = [r for r in group if split(r) == 'A']
        b = [r for r in group if split(r) == 'B']
        if a:
            w, h = a[0]['largeur_px'], a[0]['hauteur_px']
            table(sub + 'a', 'pièces isolées de la pose %s (joindre l\'image de pose validée)' % posename,
                  SOUS.replace('[ADN]', adn + '\n' + JOINDRE) + CH(w, h), a)
        if b:
            w, h = b[0]['largeur_px'], b[0]['hauteur_px']
            table(sub + 'b', 'variantes dessinées sur la toile de la pose %s (joindre la pose validée et la feuille de référence)' % posename,
                  VAR.replace('[ADN]', adn + '\n' + JOINDRE) + CH(w, h), b)


# =============================================================================== EN-TÊTE
W('# Prompts de génération d\'images (ChatGPT) — V1.1')
W()
W('Pour : Marwen (envoi des prompts à ChatGPT, validation), Claude (vérification et intégration). Direction retenue : **« Aventure féerique premium »** (`ART_DIRECTION_REQUIREMENTS.md` § 0).')
W('Chaque prompt indique les identifiants de `ASSETS_INVENTORY.csv` qu\'il produit. Toutes les ressources à produire de l\'inventaire sont couvertes (contrôlé par `tools/build_manifest.py`).')
W()
W('## Mode d\'emploi')
W()
W('**Textes déjà insérés** : chaque prompt contient le bloc de style définitif (`ART_DIRECTION_REQUIREMENTS.md` § 0.2) et, pour un personnage, sa description définitive (§ 1.8, fiches A à D), recopiés mot pour mot : ne pas les reformuler. Seuls restent à remplacer :')
W()
W('- `[SUJET]` : la dernière colonne du tableau qui suit le prompt (une image par ligne), ou la ligne « — Pour … » correspondante ;')
W('- `[N]` (lot 01 seulement, prompts 01.02 et 01.06) : le numéro de la proposition de visage choisie par Marwen ;')
W('- `[DESCRIPTION_REINE]` : pas encore figée, le rôle de la Reine est une décision ouverte (`README.md`). Écrire sa description dans `ART_DIRECTION_REQUIREMENTS.md` (fiche D) avant le lot 12.')
W()
W('**Images à joindre** : à **chaque** prompt de personnage, joindre dans ChatGPT les fiches de référence validées de ce personnage (turnaround ; planche bouches + yeux pour un visage ; pour un calque, aussi l\'image de pose validée). Pour les propositions de visage et les turnarounds du lot 01 seulement, joindre les illustrations du pack de Marwen indiquées. Pour les décors, icônes, objets et interface : la planche de style ou l\'image validée indiquée dans le prompt.')
W()
W('**Ordre** : commencer par le **lot 01 « Validation des personnages »** (visages stylisés, fiches de référence officielles de Kenza, Zakaria et Luna, première découpe test), avec sa procédure de validation ; rien d\'autre n\'est lancé avant sa validation finale. Puis suivre les lots dans l\'ordre (lot 02 → lot 13) ; dans un lot, toujours (1) la feuille de référence ou la planche de style, validée par Marwen ; (2) l\'image de pose entière ou la composition de décor, validée ; (3) les calques, plans ou objets un par un. Une conversation ChatGPT par famille (Luna, Kenza, Zakaria, chaque gardien, icônes, objets, interface, chaque monde, château, thèmes).')
W()
W('**Images de référence et photos** : les illustrations du pack de Marwen et les photos ne vont **jamais** dans le dépôt, ni dans ce document, ni dans une note : elles restent hors dépôt dans `/mnt/project-files/graphics-references/pack_parent/` et sont jointes directement dans ChatGPT. Les photos ne sont plus nécessaires (le pack fixe l\'apparence) ; si une ressemblance se perd, les rejoindre avec la phrase « Utilise la photo jointe seulement pour la couleur des cheveux, la coiffure, le teint et le sourire. Ne reproduis pas le visage photographique : garde le visage stylisé de la feuille de référence. » Après le lot 01, les images s\'appuient sur les fiches de référence stylisées, jamais sur une photo ni sur une illustration quasi réaliste.')
W()
W('**Vérifier avant de livrer** (chaque image) :')
W()
W('1. Taille exacte : 1024×1024, 1536×1024 ou 1024×1536 comme indiqué (pas de capture d\'écran : télécharger l\'original PNG).')
W('2. Fond : transparent réel quand c\'est demandé (ouvrir l\'image sur un fond sombre : aucun damier gris et blanc, aucun fond clair incrusté, aucun halo clair autour du sujet).')
W('3. Marge : rien ne touche le bord (64 px vides) ; personnage entier, oreilles, diadème et queue comprises.')
W('4. Aucun texte, aucune lettre, aucun chiffre, aucun prénom, même décoratif.')
W('5. Visage stylisé conforme à la feuille de référence (jamais photographique) ; lumière en haut à gauche ; même rendu, mêmes matières et mêmes couleurs que la référence validée.')
W('6. Calques : posés sur l\'image de pose à 50 % d\'opacité dans une visionneuse, ils tombent à leur place (Claude refait ce contrôle à 4 px près).')
W()
W('**Livrer à Claude** : déposer les PNG dans `/mnt/project-files/graphics-inbox/lot_NN_AAAAMMJJ/` (NN = numéro du lot), nommés **exactement** comme la colonne « Fichier à livrer » (`fichier` de l\'inventaire), sans sous-dossier, sauf les images de pose dans `poses/` et les compositions de décor dans `compositions/`. Les feuilles de référence et planches de style validées vont dans `/mnt/project-files/graphics-references/feuilles/` (hors dépôt, jamais dans git). Facultatif : `notes.txt` (images refaites, remarques). Une image refaite garde le même nom. Claude lance ensuite `tools/graphics/check_assets.py` (plan § 10) et renvoie un rapport et une planche contact.')
W()
W('**Si ChatGPT** dessine un damier, refuse la transparence, ajoute un prénom ou décale une pièce : répondre « Le fond doit être réellement transparent (canal alpha), sans damier ni fond incrusté », « Retire tout texte et tout prénom » ou « Reprends l\'image jointe au pixel près, même position » et redemander ; ne jamais retoucher à la main les proportions.')
W()

# =============================================================================== LOT 01 — VALIDATION DES PERSONNAGES
FEUILLES = '/mnt/project-files/graphics-references/feuilles/'
INBOX01 = '/mnt/project-files/graphics-inbox/lot_01_AAAAMMJJ/'
REF_ONLY = ('Fond transparent réel de préférence ; un fond blanc uni est accepté pour cette fiche de référence seulement '
            '(elle n\'est jamais embarquée). Aucun repère, aucune grille, aucun trait de construction dessiné.')
SHEET_AVOID = ('À ÉVITER : texte, lettres, chiffres, numéros de case, étiquettes, prénoms, cartouches, logo, filigrane, damier de transparence, '
               'ombre au sol, cadre ou bordure, visage photoréaliste ou peau texturée, expression triste, fâchée ou effrayée, personnage '
               'qui change d\'une case à l\'autre (coiffure, couleur, tenue, taille de la tête), détails plus fins que 4 px.')
COHERENCE = ('COHÉRENCE : même personnage exactement que dans les images jointes validées : même visage stylisé, même coiffure, mêmes couleurs, '
             'mêmes matières, même tenue, même lumière ; ne rien inventer ni ajouter.')

W('## Lot 01 — Validation des personnages (avant toute autre image)')
W()
W('**Contenu** : uniquement ce qu\'il faut pour valider Kenza, Zakaria et Luna (54 ressources) : propositions de visage stylisé (Kenza, Zakaria), fiches de référence officielles des trois personnages (turnaround, planche d\'expressions, planche bouches + yeux : `ART_DIRECTION_REQUIREMENTS.md` partie 2), poses 3/4 de Luna et de Kenza, puis une **première découpe test en calques** de ces deux poses (21 calques de Luna, 20 de Kenza) pour valider la méthode d\'animation sur appareil. Rien d\'autre n\'est lancé avant la validation finale de ce lot.')
W()
W('**Où ranger** : les propositions et les fiches validées dans `%s` (hors dépôt, jamais dans git, jamais embarquées) ; les poses dans `%sposes/` ; les calques test dans `%s` (même dossier que tout lot). Une conversation ChatGPT par personnage : « Kenza », « Zakaria », « Luna ».' % (FEUILLES, INBOX01, INBOX01))
W()
W('**Images du parent** : le pack (`kenza_chibi.png`, `kenza_zakaria_luna.png`) reste hors dépôt dans `/mnt/project-files/graphics-references/pack_parent/01_Illustrations/` ; Marwen le joint directement dans ChatGPT quand le prompt le demande. Ne jamais déposer une image du pack ni une photo dans le dépôt.')
W()
W('### Procédure de validation')
W()
W('Chaque étape attend la validation de Marwen avant la suivante (« V » = point de validation). Claude contrôle les critères mesurables dès la livraison et renvoie un rapport ; Marwen juge la ressemblance et le style.')
W()
W('| Étape | Prompts | Validation |')
W('|---|---|---|')
W('| 1. Visage de Kenza | 01.01 | **V1** : Marwen choisit la proposition 1, 2 ou 3 (ou demande une retouche) |')
W('| 2. Fiches de Kenza | 01.02, 01.03, 01.04 | **V2** : critères T, E, B ci-dessous ; la fiche fait foi pour toute la suite |')
W('| 3. Visage puis fiches de Zakaria | 01.05 → choix → 01.06, 01.07, 01.08 | **V3** (choix du visage), **V4** (fiches) : même style que Kenza |')
W('| 4. Fiches de Luna | 01.09, 01.10, 01.11 | **V5** : identité de la scène de groupe conservée |')
W('| 5. Poses 3/4 | 01.12 (Luna), 01.14 (Kenza) | **V6** : critères P |')
W('| 6. Découpe test | 01.13.xx (Luna), 01.15.xx (Kenza) | critères L, contrôlés par Claude au fur et à mesure |')
W('| 7. Essai sur appareil (Claude) | — | montage des deux rigs dans Flutter (plan § 5.7), clips respiration, clignement, parole sur une vraie réplique, joie, marche ; captures vidéo sur Android d\'entrée de gamme et sur le Web ; décision « yeux et bouches séparés » ou « têtes entières » ; poids mesuré. **V7** : Marwen valide la méthode → lancement du lot 02 |')
W()
W("> **Tolérance réelle (à lire avant de juger une image).** ChatGPT ne place pas un personnage au pixel près. Les positions, hauteurs et marges chiffrées ci-dessous sont des **cibles** : Claude recentre, remet à l'échelle et réaligne automatiquement chaque image livrée (script de lot) avant tout contrôle de position. Une image n'est refusée que pour ce qu'un script ne peut pas corriger : style, ressemblance, couleurs, cohérence entre vues, texte incrusté, fond non transparent, partie du personnage coupée par le bord, calque qui ne se superpose pas à la pose même après recalage.")
W('')
W('**Critères communs (toutes les images du lot, vérifiés par Claude)** :')
W()
W('- C1 Taille exacte indiquée (1536×1024 ou 1024×1536), PNG original téléchargé (pas de capture d\'écran).')
W('- C2 PNG RGBA, les quatre coins à alpha 0 (pour une fiche, fond blanc uni toléré) ; aucun damier dessiné, aucun fond incrusté semi-transparent.')
W('- C3 Marge : la boîte englobante des pixels d\'alpha > 8 reste à au moins 64 px de chaque bord.')
W('- C4 Aucun texte, chiffre, numéro, prénom, étiquette (contrôle visuel de Claude et de Marwen).')
W('- C5 Visage stylisé (jamais photographique), lumière en haut à gauche, ombres violet nuit, pas d\'ombre au sol, pas de halo clair sur fond sombre.')
W('- C6 Couleurs : robe de Kenza à ΔE ≤ 8 du Rose royal `#F49AC2`, or à ΔE ≤ 8 de `#FFC94A`, crinière de Luna rose et lavande de la palette, tunique de Zakaria bleu roi ; mêmes couleurs dans toutes les cases (écart ΔE ≤ 5 entre deux vues d\'une même zone).')
W()
W('**Critères par type de fiche** :')
W()
W('| Code | Type | Critères d\'acceptation (vérifiables) |')
W('|---|---|---|')
W('| V | Propositions de visage | 3 têtes et épaules de 3/4 vers la droite, centres à x = 288, 768, 1 248 (± 40 px), séparées d\'au moins 64 px ; même coiffure, même teint, même tenue dans les trois ; gradation visible de 1 (proche de l\'illustration) à 3 (plus stylisée) ; yeux ≥ 18 % de la hauteur de la tête ; Marwen reconnaît l\'enfant dans au moins une proposition. |')
W('| T | Turnaround | 4 vues dans l\'ordre face, 3/4, profil, dos, centrées sur les colonnes indiquées (± 24 px) ; pieds (ou sabots) de chaque vue sur y = 960 (± 4 px) ; hauteur de chaque vue égale à la valeur demandée (± 2 %) ; proportions de la partie 2 respectées : Kenza 3,5 têtes (± 0,15), Zakaria 4 têtes (± 0,15), tête de Luna 45 % (± 3 points) de la hauteur sans corne ; ligne des yeux à la position indiquée (± 2 % de la tête) ; détails identiques d\'une vue à l\'autre (diadème, boucles d\'oreilles, blason sur l\'épaule droite, fleur à l\'oreille de Luna, collier) ; profil et dos cohérents avec la face (volume des cheveux, nœud du dos, cape, queue). |')
W('| E | Planche d\'expressions | nombre de têtes demandé, dans l\'ordre, centrées sur la grille (± 24 px) ; toutes les têtes à la même hauteur (± 2 %) et au même angle de 3/4 ; chaque expression reconnaissable sans légende à 128 px de haut (test de Claude : planche réduite, Marwen nomme chaque expression) ; aucune expression triste, fâchée ou effrayée ; visage identique à la fiche turnaround validée. |')
W('| B | Planche bouches + yeux | cases dans l\'ordre de la liste, grille 5 × 3 (± 24 px) ; **en dehors de la zone de la bouche ou des yeux, la tête est identique d\'une case à l\'autre** (Claude superpose les cases : moins de 3 % de pixels différents hors de ces zones) ; les cinq bouches de parole (fermée, M, E/I, A, O/U) se distinguent à 64 px de haut de tête ; les trois états de clignement (ouverts, mi-clos, fermés) s\'enchaînent sans changer la forme de l\'œil. |')
W('| P | Pose 3/4 | toile et position exactes (Kenza : 1 080 px de haut, pieds à y = 1 380 ; Luna : 800 px, sabots à y = 920 ; ± 4 px) ; centrée horizontalement (± 16 px) ; identique à la vue 3/4 du turnaround validé ; yeux ouverts, bouche fermée souriante ; bras ou pattes bien détachés du corps (au moins 12 px d\'écart visible) pour faciliter la découpe. |')
W('| L | Calque de la découpe test | même toile que la pose, rien recadré ; superposé à la pose à 50 %, il tombe à sa place à 4 px près ; la partie cachée est complétée (au moins 10 % de la longueur de la pièce) ; aucun pixel d\'une autre pièce ; tous les calques empilés dans l\'ordre Z reconstituent la pose (écart moyen ≤ 6 niveaux sur 255 hors des zones complétées) ; rotation de ±15° autour du pivot indiqué sans trou visible ; yeux et bouches : raccord de teinte invisible à 100 % sur la tête. |')
W()
W('**En cas d\'échec** : redemander l\'image avec la phrase de correction du mode d\'emploi ; au bout de trois essais sur un même calque, Claude le découpe lui-même dans la pose (méthode de secours, à noter dans `notes.txt`).')
W()


def sheet(code, titre, rid, body, note=None):
    prompt(code, titre, [rid], body.strip('\n') + '\n' + REF_ONLY + '\n' + SHEET_AVOID, note=note)


# ---------------------------------------------------------------- Kenza
W('### Kenza (conversation « Kenza »)')
W()
sheet('01.01', 'Kenza : trois propositions de visage stylisé', 'references/kenza_visage_propositions', '''
[STYLE]
[DESCRIPTION_KENZA]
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
''' + COHERENCE)
sheet('01.02', 'Kenza : fiche turnaround (face, 3/4, profil, dos)', 'references/kenza_turnaround', '''
[STYLE]
[DESCRIPTION_KENZA]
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
''' + COHERENCE)
sheet('01.03', 'Kenza : planche d\'expressions', 'references/kenza_expressions', '''
[STYLE]
[DESCRIPTION_KENZA]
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
''' + COHERENCE)
sheet('01.04', 'Kenza : planche bouches + yeux (parole et clignement)', 'references/kenza_bouches_yeux', '''
[STYLE]
[DESCRIPTION_KENZA]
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
''' + COHERENCE)

# ---------------------------------------------------------------- Zakaria
W('### Zakaria (conversation « Zakaria »)')
W()
sheet('01.05', 'Zakaria : trois propositions de visage stylisé', 'references/zakaria_visage_propositions', '''
[STYLE]
[DESCRIPTION_ZAKARIA]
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
''' + COHERENCE)
sheet('01.06', 'Zakaria : fiche turnaround (face, 3/4, profil, dos)', 'references/zakaria_turnaround', '''
[STYLE]
[DESCRIPTION_ZAKARIA]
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
''' + COHERENCE)
sheet('01.07', 'Zakaria : planche d\'expressions', 'references/zakaria_expressions', '''
[STYLE]
[DESCRIPTION_ZAKARIA]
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
''' + COHERENCE)
sheet('01.08', 'Zakaria : planche bouches + yeux', 'references/zakaria_bouches_yeux', '''
[STYLE]
[DESCRIPTION_ZAKARIA]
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
''' + COHERENCE)

# ---------------------------------------------------------------- Luna
W('### Luna (conversation « Luna »)')
W()
sheet('01.09', 'Luna : fiche turnaround (face, 3/4, profil, dos)', 'references/luna_turnaround', '''
[STYLE]
[DESCRIPTION_LUNA]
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
''' + COHERENCE)
sheet('01.10', 'Luna : planche d\'expressions', 'references/luna_expressions', '''
[STYLE]
[DESCRIPTION_LUNA]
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
''' + COHERENCE)
sheet('01.11', 'Luna : planche bouches + yeux', 'references/luna_bouches_yeux', '''
[STYLE]
[DESCRIPTION_LUNA]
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
''' + COHERENCE)

# ---------------------------------------------------------------- poses et découpe test
PIV_LUNA = {
    'dos': ('sol (0,500 ; 0,898), soit (768, 920) px', 'cou et haut du dos lisses, sans crinière, dessinés SOUS le corps : ne se voient que si la crinière ou la tête bougent'),
    'corps': ('sol (0,500 ; 0,898), soit (768, 920) px', 'complète le haut des quatre pattes, la base du cou sous la tête, la nuque sous la crinière et la croupe sous la queue'),
    'patte_avant_g': ('épaule avant gauche (0,600 ; 0,680), soit (922, 696) px', 'complète le haut de la patte dans le corps sur 10 % de sa longueur'),
    'patte_avant_d': ('épaule avant droite (0,550 ; 0,700), soit (845, 717) px', 'complète le haut de la patte dans le corps sur 10 % de sa longueur'),
    'patte_arriere_g': ('hanche arrière gauche (0,400 ; 0,670), soit (614, 686) px', 'complète le haut de la patte dans le corps sur 10 % de sa longueur'),
    'patte_arriere_d': ('hanche arrière droite (0,360 ; 0,690), soit (553, 707) px', 'complète le haut de la patte dans le corps sur 10 % de sa longueur'),
    'tete': ('base du cou (0,560 ; 0,550), soit (860, 563) px', 'complète le cou sous la tête sur 10 % et la base de la corne ; la zone des yeux et de la bouche est un pelage lisse uni (sans yeux, sans sourcils, sans bouche), museau et joues roses gardés'),
    'corne': ('base de la corne (0,625 ; 0,270), soit (960, 276) px', 'complète la base de la corne dans la crinière'),
    'criniere_arriere_t1': ('nuque (0,530 ; 0,330), soit (814, 338) px', 'complète la base des mèches sous la tête'),
    'criniere_arriere_t2': ('nuque (0,530 ; 0,330), soit (814, 338) px', 'complète la base des mèches sous la tête'),
    'criniere_avant_t1': ('nuque (0,530 ; 0,330), soit (814, 338) px', 'complète la base des mèches sur la tête'),
    'criniere_avant_t2': ('nuque (0,530 ; 0,330), soit (814, 338) px', 'complète la base des mèches sur la tête'),
    'queue_t1': ('base de la queue (0,310 ; 0,600), soit (476, 614) px', 'complète la base de la queue dans la croupe'),
    'queue_t2': ('base de la queue (0,310 ; 0,600), soit (476, 614) px', 'complète la base de la queue dans la croupe'),
}
PIV_KENZA = {
    'bras_g_haut_manche': ('épaule gauche (0,617 ; 0,503), soit (632, 772) px', 'manche ballon seule du bras levé, teintée avec la robe'),
    'mains_jointes': ('sol (0,500 ; 0,898), soit (512, 1380) px', 'les deux bras pliés, paumes jointes devant la poitrine ; manches ballon attachées aux épaules ; remplace les quatre segments de bras'),
    'cheveux_long_arriere': ('pivot des cheveux arrière (0,500 ; 0,240), soit (512, 369) px', 'complète la masse des cheveux cachée par la tête et le corps'),
    'corps': ('sol (0,500 ; 0,898), soit (512, 1380) px', 'dessine le cou et l\'encolure, et les jambes du bas de la jupe jusqu\'aux chevilles ; sous la robe, complète une silhouette simple de torse et de jambes en justaucorps rose pâle uni (on ne la verra que si la robe bouge) ; aucun pied'),
    'pied_g': ('cheville gauche (0,560 ; 0,840), soit (573, 1290) px', 'complète la cheville vers le haut sous la jupe sur 10 % de la hauteur du pied'),
    'pied_d': ('cheville droite (0,460 ; 0,846), soit (471, 1300) px', 'complète la cheville vers le haut sous la jupe sur 10 % de la hauteur du pied'),
    'robe_bas': ('taille (0,500 ; 0,520), soit (512, 799) px', 'complète le haut de la jupe au-dessus de la taille sous le corsage, et l\'arrière de la jupe derrière les jambes'),
    'robe_bas_garniture': ('taille (0,500 ; 0,520), soit (512, 799) px', 'aucune partie cachée à compléter'),
    'robe_haut': ('sol (0,500 ; 0,898) : suit le corps', 'complète le bas du corsage sous la ceinture sur 10 % et les emmanchures sous les manches'),
    'robe_haut_garniture': ('sol (0,500 ; 0,898) : suit le corps', 'complète la ceinture derrière le bras du premier plan'),
    'avant_bras_d': ('coude (0,367 ; 0,550), soit (376, 845) px', 'coude arrondi, complété sur un disque de 27 px autour du pivot'),
    'avant_bras_g': ('coude (0,648 ; 0,548), soit (664, 842) px', 'coude arrondi, complété sur un disque de 27 px autour du pivot'),
    'bras_d_bas': ('épaule droite (0,420 ; 0,432), soit (430, 663) px', 'complète le haut du bras et de la manche ballon dans l\'épaule sur 10 % de la longueur du bras'),
    'bras_g_bas': ('épaule gauche (0,600 ; 0,425), soit (614, 653) px', 'complète le haut du bras et de la manche derrière le corps sur 10 % de la longueur'),
    'tete': ('base du cou (0,500 ; 0,414), soit (512, 636) px', 'complète le cou sous le menton sur 10 % ; crâne entier sous les cheveux ; la zone des yeux, des sourcils et de la bouche est une peau lisse unie (sans yeux, sans sourcils, sans bouche), nez et joues roses gardés, oreilles avec les boucles d\'oreilles cœur'),
    'cheveux_long_avant': ('base du cou (0,500 ; 0,414) : suit la tête', 'complète la base des mèches sous le diadème absent et sur le crâne'),
}
EYES_POS = {'kenza': 'ligne des yeux (0,530 ; 0,302), soit (543, 464) px', 'luna': 'ligne des yeux (0,660 ; 0,400), soit (1014, 410) px'}
MOUTH_POS = {'kenza': 'bouche (0,535 ; 0,367), soit (548, 564) px', 'luna': 'museau (0,710 ; 0,490), soit (1091, 502) px'}


def layer_prompts(code, perso, pose_id, lot_ids, desc_marker):
    pr = by_id[pose_id]
    w, h = pr['largeur_px'], pr['hauteur_px']
    piv = PIV_LUNA if perso == 'luna' else PIV_KENZA
    k = 0
    for i in lot_ids:
        r = by_id[i]
        k += 1
        piece = i.split('/')[-1][len(perso) + 4:]
        face = piece.startswith(('yeux_', 'bouche_'))
        extract = (not face) or piece in ('yeux_ouverts', 'bouche_fermee', 'bouche_fermee_sourire')
        if face:
            pos = EYES_POS[perso] if piece.startswith('yeux_') else MOUTH_POS[perso]
            pivtxt = 'aucun pivot propre : le calque suit la tête ; sa zone est centrée sur la %s' % pos
            rec = ('garde autour une pastille de peau (ou de pelage) de la tête, au bord progressif sur 12 px, qui recouvre exactement la zone '
                   'lisse de la tête sans traits : la teinte et l\'ombrage de cette pastille sont ceux de la tête validée, pour un raccord invisible')
        else:
            pivtxt, rec = piv[piece]
            pivtxt = 'la pièce tournera autour de ce point : ' + pivtxt
        joindre = ('Joindre : (1) l\'image de pose validée %s.png ; (2) la fiche turnaround validée ; (3) la planche bouches + yeux validée%s.'
                   % (pose_id.split('/')[-1], ' ; (4) le calque de tête validé de cette découpe' if face else ''))
        if extract:
            dem = ('Demande : isoler une pièce de l\'image de pose jointe (méthode par soustraction).\n'
                   'Reprends exactement cette image : même toile de %s×%s px, même position, même échelle, au pixel près. Garde uniquement : %s.\n'
                   'Efface tout le reste (fond transparent réel).' % (w, h, r['description_visuelle']))
        else:
            dem = ('Demande : dessiner une variante sur la même toile que l\'image de pose jointe.\n'
                   'Même toile de %s×%s px, même échelle, même tête au même endroit au pixel près. Dessine uniquement : %s. La forme est exactement '
                   'celle de la case correspondante de la planche bouches + yeux validée. Rien d\'autre sur l\'image (fond transparent réel).'
                   % (w, h, r['description_visuelle']))
        body = '''
[STYLE]
%s
%s
%s
Pivot : %s.
Parties cachées : %s.
Vue : 3/4 vers la droite, comme la pose. Expression : celle de la pièce, sinon inchangée. Éclairage : exactement celui de la pose (principal
en haut à gauche) ; ne pas ajouter d'ombre ni de lumière sur les bords découpés.
CONTRAINTES : image de %s×%s px exactement, même cadrage que la pose (ne pas recadrer, ne pas centrer la pièce, ne pas l'agrandir). PNG à fond
transparent réel (canal alpha ; aucun damier, aucun fond). Marge vide de 64 px sur chaque bord. Aucun texte. Pas d'ombre au sol. Bord net,
antialiasé, sans halo. Cette pièce sera superposée aux autres calques : elle doit tomber exactement à sa place (4 px près).
%s
''' % (desc_marker, joindre, dem, pivtxt, rec, w, h, COHERENCE) + EVITER
        prompt('%s.%02d' % (code, k), '%s — %s' % (r['fichier'], 'pièce isolée' if extract else 'variante sur la toile de la pose'), [i], body)


W('### Poses 3/4 et première découpe test (Luna, puis Kenza)')
W()
W('Les calques de la découpe test sont de vrais calques du jeu (ils ne seront pas refaits s\'ils sont acceptés). Ordre : la pose, puis les pièces isolées (« pièce isolée »), puis les variantes (yeux et bouches). Claude monte les deux rigs dès que les pièces obligatoires sont là (plan § 5.7).')
W()
prompt('01.12', 'Luna : image de pose entière, debout de 3/4', ['references/poses/luna_tq_pose'], '''
[STYLE]
[DESCRIPTION_LUNA]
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
''' + COHERENCE + '\n' + EVITER)
_l_order = ['corps', 'patte_avant_g', 'patte_avant_d', 'patte_arriere_g', 'patte_arriere_d', 'tete', 'corne',
            'criniere_arriere_t1', 'criniere_arriere_t2', 'criniere_avant_t1', 'criniere_avant_t2', 'queue_t1', 'queue_t2',
            'yeux_ouverts', 'bouche_fermee_sourire', 'yeux_mi_clos', 'yeux_fermes', 'bouche_ouverte', 'bouche_o', 'bouche_mi_ouverte', 'bouche_m',
            'bouche_i', 'bouche_u', 'bouche_f', 'bouche_ch', 'bouche_s', 'dos']
layer_prompts('01.13', 'luna', 'references/poses/luna_tq_pose', ['characters/luna/luna_tq_' + x for x in _l_order], '[DESCRIPTION_LUNA]')
prompt('01.14', 'Kenza : image de pose entière, debout de 3/4', ['references/poses/kenza_tq_pose'], '''
[STYLE]
[DESCRIPTION_KENZA]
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
''' + COHERENCE + '\n' + EVITER)
_k_order = ['cheveux_long_arriere', 'corps', 'pied_g', 'pied_d', 'robe_bas', 'robe_bas_garniture', 'robe_haut', 'robe_haut_garniture',
            'bras_d_bas', 'bras_g_bas', 'avant_bras_d', 'avant_bras_g', 'tete', 'cheveux_long_avant', 'yeux_ouverts', 'bouche_fermee', 'yeux_mi_clos', 'yeux_fermes',
            'bouche_a', 'bouche_o', 'bouche_e', 'bouche_m', 'bouche_i', 'bouche_u', 'bouche_f', 'bouche_ch', 'bouche_s', 'mains_jointes', 'bras_g_haut_manche']
layer_prompts('01.15', 'kenza', 'references/poses/kenza_tq_pose', ['characters/kenza/kenza_tq_' + x for x in _k_order], '[DESCRIPTION_KENZA]')

# =============================================================================== LOT 02
W('## Lot 02 — Accueil et compagnons')
W()
W('### Planches de style (à valider en premier)')
W()
prompt('02.01', 'vue type du royaume (style des décors)', ['references/planche_decor_style'], '''
[STYLE]
Demande : planche de style des décors, non destinée à l'application.
Sujet : une vue type du royaume de conte pour enfants de 5 ans : colline douce au premier plan, chemin clair qui serpente,
arbres ronds, petit château rose et lavande au loin, ciel du matin avec nuages ronds.
Composition : paysage, horizon au tiers bas, profondeur en trois plans nets (lointain, médian, premier plan), ambiance calme et joyeuse.
''' + C_OP() + '\n' + EVITER)
prompt('02.02', 'planche de style des icônes', ['references/planche_icones_style'], '''
[STYLE]
Demande : planche de style d'icônes pour une application d'apprentissage pour enfants de 5 ans.
Sujet : six icônes isolées, alignées sur deux rangées de trois, même taille visuelle et même cadrage : une canne à pêche avec un
poisson qui saute, une petite locomotive, trois bulles de savon, un livre ouvert, un panier de pommes, une cloche dorée.
Chaque icône est un objet seul, vu de face légèrement en 3/4, formes simples et rondes, lisible en très petit.
''' + C_TR(1536, 1024, 'Les six objets sont bien séparés les uns des autres (au moins 64 px entre eux).') + '\n' + EVITER)
prompt('02.03', 'planche de style de l\'interface', ['references/planche_ui_style'], '''
[STYLE]
Demande : planche de style d'éléments d'interface pour enfants, sans aucun texte.
Sujet, côte à côte et bien séparés : un bouton rond bombé, une carte de choix arrondie vide, une bulle de parole vide,
une barre de progression à moitié remplie, une étoile dorée, un ruban de titre vide.
Joindre la planche d'icônes validée : même lumière, même matière, même épaisseur de contour.
''' + C_TR(1536, 1024) + '\n' + EVITER)

W('### Luna (conversation « Luna »)')
W()
prompt('02.04', 'images de pose de Luna en vol et couchée', ['references/poses/luna_vol_pose', 'references/poses/luna_couchee_pose'], '''
[STYLE]
[DESCRIPTION_LUNA]
Demande : image de pose entière, même échelle que la pose debout validée (jointe).
[SUJET]
— Pour references/poses/luna_vol_pose : Luna en vol, galop en l'air, pattes repliées sous elle, crinière et queue étirées vers l'arrière, joie.
— Pour references/poses/luna_couchee_pose : Luna couchée, pattes repliées sous elle, yeux fermés souriants, tête posée.
''' + C_TR(1536, 1024) + '\n' + EVITER, note='Une image par pose, avec la ligne correspondante à la place de [SUJET].')
LUNA_A = lambda r: 'B' if any(k in r['id'] for k in ('_aec', 'yeux_', 'bouche_', 'luna_acc_')) and not r['id'].endswith(('yeux_ouverts', 'bouche_fermee_sourire')) else 'A'
char_tables('characters/luna/', 'lot_02', '[DESCRIPTION_LUNA]', '02.05',
            [('debout', 'references/poses/luna_tq_pose'), ('vol', 'references/poses/luna_vol_pose'), ('couchée', 'references/poses/luna_couchee_pose')], LUNA_A)

W('### Kenza de 3/4 (conversation « Kenza »)')
W()
W('Les fiches de référence officielles de Kenza et la pose 3/4 (`references/poses/kenza_tq_pose`) sont produites et validées au lot 01, avec les 20 premiers calques ; joindre la fiche turnaround, la planche bouches + yeux et la pose validées à chaque prompt de Kenza.')
W()
KZ = lambda r: 'A' if re.search(r'_(corps|tete|robe_haut|robe_haut_garniture|robe_bas|robe_bas_garniture|pied_g|pied_d|bras_d_bas|bras_g_bas|cheveux_long_(avant|arriere)|yeux_ouverts|bouche_fermee)$', r['id']) else 'B'
char_tables('characters/kenza/', 'lot_02', '[DESCRIPTION_KENZA]', '02.06', [('Kenza 3/4', 'references/poses/kenza_tq_pose')], KZ)
W('Note pour les coiffures autres que « long » : si la variante ne tombe pas juste, demander d\'abord la pose entière avec la nouvelle coiffure (même toile), puis isoler `_arriere` et `_avant` par le prompt de soustraction.')
W()

W('### Carte du royaume, lieux et tour')
W()
prompt('02.07', 'ciel commun du royaume', ['worlds/commun/ciel_royaume'], '''
[STYLE]
Demande : fond de ciel plein cadre, utilisé derrière tous les lieux extérieurs. Joindre la vue type validée.
Sujet : ciel clair du matin en dégradé doux, nuages ronds et moelleux, horizon bas (vers 75 % de la hauteur) fait de collines très
lointaines et pâles. Aucun bâtiment, aucun arbre au premier plan, aucun personnage.
''' + C_OP('Le bas de l\'image (sous l\'horizon) sera recouvert par les plans du décor : il peut rester simple.') + '\n' + EVITER)
for r in sel(lambda r: r['id'].startswith('worlds/carte/carte_tile_')):
    n = r['id'][-2:]
    prompt('02.08.%s' % n, 'tuile %s de la carte' % n, [r['id']], '''
[STYLE]
Demande : tuile %s sur 3 d'une carte du royaume qui défile horizontalement. Joindre la vue type validée%s.
Sujet : %s
Composition : vue de haut en perspective douce (environ 35°), terrain continu, chemin clair qui traverse la tuile de gauche à droite à
mi-hauteur, emplacements plats et dégagés (petites clairières rondes) là où seront posés les bâtiments : ne dessine aucun bâtiment.
''' % (n, ' et la tuile précédente : les 64 px de son bord droit doivent se prolonger exactement dans le bord gauche de cette tuile' if n != '01' else '', r['description_visuelle']) + C_OP('Le bord droit doit pouvoir se raccorder à une tuile suivante.') + '\n' + EVITER)
prompt('02.09', 'nuages au-dessus de la carte', ['worlds/carte/carte_nuages'], '''
[STYLE]
Demande : calque de nuages à superposer à la carte. Sujet : nuages ronds blancs et légers, en haut et en bas de l'image, centre entièrement vide.
''' + C_TR(1536, 1024, 'Nuages partiellement transparents acceptés.') + '\n' + EVITER)
table('02.10', 'repères des lieux sur la carte', '''
[STYLE]
Demande : repère illustré d'un lieu de la carte, comme une petite maquette posée sur la carte. Joindre la planche d'icônes et la tuile de carte validées.
Sujet : [SUJET]
Cadrage : vue en 3/4 plongée légère, objet entier, centré, base posée à 90 % de la hauteur.
''' + C_TR(1024, 1024, 'Lisible réduit à 80 px.') + '\n' + EVITER, sel(lambda r: r['id'].startswith('icons/lieux/')))
t0 = by_id['worlds/tour_zakaria/tour_zakaria_t0']
prompt('02.11', 'tour de Zakaria, état T0', [t0['id']], '''
[STYLE]
Demande : la tour de Zakaria, objet seul. Joindre la vue type validée.
Sujet : %s
Cadrage : tour entière, centrée, pied de la tour à 95 %% de la hauteur, la tour occupe environ 80 %% de la hauteur ; même cadrage pour les 5 états.
Ton : jolie et apaisée, jamais sinistre (brume mauve lumineuse, étoiles, lucioles).
''' % t0['description_visuelle'] + C_TR(1024, 1536) + '\n' + EVITER)
table('02.12', 'tour de Zakaria, états T1 à T4', '''
[STYLE]
Demande : reprends exactement l'image de la tour T0 jointe (même toile, même tour, même position, même échelle) et change seulement son état.
Nouvel état : [SUJET]
''' + C_TR(1024, 1536) + '\n' + EVITER, sel(lambda r: re.match(r'worlds/tour_zakaria/tour_zakaria_t[1-4]$', r['id'])))

W('### Icônes, navigation, interface, application')
W()
table('02.13', '28 icônes d\'activités (toutes différentes)', '''
[STYLE]
Demande : icône d'activité pour une application d'apprentissage d'enfants de 5 ans. Joindre la planche d'icônes validée : même famille.
Sujet : [SUJET]
Cadrage : objet seul centré, vu de face légèrement en 3/4, occupe environ 75 % de l'image, sans cadre ni pastille de fond.
Silhouette simple, reconnaissable en noir à 64 px ; couleurs franches ; deux ou trois éléments au plus.
''' + C_TR(1024, 1024) + '\n' + EVITER, sel(lambda r: r['id'].startswith('icons/activites/')))
table('02.14', 'pictogrammes des boutons de navigation', '''
[STYLE]
Demande : pictogramme de bouton, posé ensuite sur un bouton rond coloré. Joindre la planche d'interface validée.
Sujet : [SUJET]
Cadrage : pictogramme centré occupant environ 60 % de l'image, formes épaisses et arrondies, très lisible à 30 pt.
''' + C_TR(1024, 1024) + '\n' + EVITER, sel(lambda r: r['id'].startswith('icons/navigation/nav_') and r['lot'] == 'lot_02'))
table('02.15', 'éléments d\'interface', '''
[STYLE]
Demande : élément d'interface seul, vide, sans aucun texte. Joindre la planche d'interface validée.
Sujet : [SUJET]
Cadrage : élément centré ; pour les cadres étirables, coins et bordure dans les 96 px depuis chaque bord et centre parfaitement uni
(il sera étiré par l'application) ; couleur unie claire quand l'élément est teinté par l'application.
''' + C_TR(1024, 1024) + '\n' + EVITER, sel(lambda r: r['categorie'] == 'ui' and r['lot'] == 'lot_02' and r['id'].startswith(('ui/cadres', 'ui/bulles', 'ui/boutons', 'ui/barres', 'ui/progression'))))
prompt('02.16', 'planche d\'effets', ['ui/fx/fx_commun'], '''
[STYLE]
Demande : planche de petits sprites d'effets. Joindre la planche d'interface validée.
Sujet : %s
''' % by_id['ui/fx/fx_commun']['description_visuelle'] + C_TR(1024, 1024, 'Grille régulière : chaque sprite reste dans sa case de 256 px, aucun ne touche sa voisine.') + '\n' + EVITER)
prompt('02.17', 'étoile (compteur et résultats)', ['icons/props/star'], '''
[STYLE]
Demande : objet seul. Joindre la planche d'icônes validée.
Sujet : %s
''' % by_id['icons/props/star']['description_visuelle'] + C_TR(1024, 1024) + '\n' + EVITER)
prompt('02.18', 'emblème de l\'application', ['ui/logo_embleme'], '''
[STYLE]
Demande : emblème de l'application, sans aucun texte (le titre est écrit par l'application). Joindre la feuille de Luna et la planche d'icônes validées.
Sujet : %s
''' % by_id['ui/logo_embleme']['description_visuelle'] + C_TR(1024, 1024) + '\n' + EVITER)
prompt('02.19', 'icône Android adaptative (premier plan puis arrière-plan)', ['app/icone_app_premier_plan', 'app/icone_app_arriere_plan'], '''
[STYLE]
Demande : couche d'icône adaptative Android. Joindre l'emblème validé.
[SUJET]
— Pour icone_app_premier_plan : château rose et étoile dorée simplifiés de l'emblème, formes épaisses, entièrement contenus dans le cercle
  central de 676 px de diamètre, reste de l'image transparent. Aucun texte.
— Pour icone_app_arriere_plan : plein cadre opaque, dégradé violet pastel doux avec quelques étoiles très discrètes, aucun élément important.
CONTRAINTES : 1024×1024 px exactement ; premier plan en PNG à fond transparent réel ; arrière-plan opaque ; lumière en haut à gauche ; aucun texte.
''' + EVITER, note='Une image par couche, avec la ligne correspondante à la place de [SUJET].')

prompt('02.20', 'planche de style des objets', ['references/planche_objets_style'], '''
[STYLE]
Demande : planche de style d'objets (non destinée à l'application). Joindre la planche d'icônes validée.
Sujet : huit objets isolés sur deux rangées : étoile dorée, cœur rose, pomme rouge, coffre en bois fermé, clé de cristal, clochette dorée,
lanterne ronde, coquillage nacré ; même taille visuelle, même lumière, bien séparés.
''' + C_TR(1536, 1024) + '\n' + EVITER)
# =============================================================================== LOT 04
W('## Lot 04 — Objets, trophées et onglets')
W()
OBJ = '''
[STYLE]
Demande : objet seul pour une application d'enfants de 5 ans. Joindre la planche d'objets validée.
Sujet : [SUJET]
Cadrage : objet centré, vu de face légèrement en 3/4, occupe environ 70 % de l'image ; s'il est recoloré par l'application, couleur claire unie
sans motif.
''' + C_TR(1024, 1024) + '\n' + EVITER
table('04.02', 'objets du jeu (PropKind)', OBJ, sel(lambda r: r['id'].startswith('icons/props/') and r['lot'] == 'lot_04'),
      note='Le coffre ouvert (`chest_open`) se fait en reprenant l\'image du coffre fermé validée : « même coffre, même position, couvercle relevé ».')
table('04.03', 'trophées', '''
[STYLE]
Demande : trophée pour enfant, sans aucun texte. Joindre la planche d'objets validée ; tous les trophées partagent la même médaille ronde dorée à ruban,
seul l'emblème change.
Sujet : [SUJET]
''' + C_TR(1024, 1024) + '\n' + EVITER, sel(lambda r: r['id'].startswith('icons/trophees/') and r['lot'] == 'lot_04'))
table('04.04', 'onglets de la garde-robe et badge de diplôme', '''
[STYLE]
Demande : icône d'interface, sans aucun texte. Joindre la planche d'interface validée.
Sujet : [SUJET]
''' + C_TR(1024, 1024) + '\n' + EVITER, sel(lambda r: r['lot'] == 'lot_04' and (r['id'].startswith('icons/navigation/onglet_') or r['id'] == 'ui/progression/badge_diplome')))

# =============================================================================== LOT 04
W('## Lot 05 — Garde-robe et palais')
W()
prompt('05.01', 'image de pose entière de Kenza de face', ['references/poses/kenza_f_pose'], '''
[STYLE]
[DESCRIPTION_KENZA]
Demande : image de pose entière, de face. Joindre la feuille de référence et la pose de 3/4 validées.
Pose : Kenza debout de face, bras le long du corps, sourire, robe rose unie sans motif, cheveux de la référence (mi-longs ondulés
demi-attachés), sans diadème ni baguette.
Hauteur des pieds au sommet du crâne : 1080 px ; pieds à 1380 px du haut de l'image, centrée.
''' + C_TR(1024, 1536) + '\n' + EVITER)
char_tables('characters/kenza/kenza_f_', 'lot_05', '[DESCRIPTION_KENZA]', '05.02', [('Kenza de face', 'references/poses/kenza_f_pose')], KZ)
table('05.03', 'couronnes et baguettes de Kenza', '''
[STYLE]
Demande : accessoire de princesse seul. Joindre la feuille de référence de Kenza validée (mêmes dorures).
Sujet : [SUJET]
Cadrage : objet centré, entier ; la couronne est vue comme posée sur une tête invisible ; la baguette est verticale, poignée en bas.
''' + C_TR(1024, 1024) + '\n' + EVITER, sel(lambda r: re.match(r'characters/kenza/kenza_(couronne|baguette)_', r['id'])))
char_tables('characters/luna/', 'lot_05', '[DESCRIPTION_LUNA]', '05.04',
            [('Luna debout', 'references/poses/luna_tq_pose'), ('Luna en vol', 'references/poses/luna_vol_pose')], lambda r: 'B')

# =============================================================================== GARDIENS + DÉCORS génériques


def gardien(slug, code, lot):
    ref = 'references/%s_reference' % slug
    pose_id = 'references/poses/%s_tq_pose' % slug
    adn = '[DESCRIPTION_%s]' % slug.upper()
    prompt(code + '.1', 'feuille de référence de %s' % slug, [ref], '''
[STYLE]
%s
Demande : feuille de personnage de référence (non destinée à l'application). Joindre la feuille de Kenza validée pour l'échelle et le style.
Sujet : %s
''' % (adn, by_id[ref]['description_visuelle']) + C_TR(1536, 1024, 'Fond transparent ou blanc uni accepté pour cette feuille seulement.') + '\n' + EVITER)
    pr = by_id[pose_id]
    prompt(code + '.2', 'image de pose entière de %s' % slug, [pose_id], '''
[STYLE]
%s
Demande : image de pose entière (servira à découper les calques). Joindre la feuille de référence validée.
Sujet : %s. Personnage entier, centré, pieds ou base à 90 %% de la hauteur, il remplit la toile en respectant la marge.
''' % (adn, pr['description_visuelle']) + C_TR(pr['largeur_px'], pr['hauteur_px']) + '\n' + EVITER)
    split = lambda r: 'A' if re.search(r'_(corps|tete|expr_sourire|bras_repos|pince_repos|queue|ailes|lumiere)$', r['id']) else 'B'
    char_tables('characters/pnj/%s/' % slug, lot, adn, code + '.3', [(slug, pose_id)], split)


def monde(m, code, interior=False):
    comp = 'references/compositions/%s_composition' % m
    r = by_id[comp]
    prompt(code + '.1', 'composition entière de la scène %s' % m, [comp], '''
[STYLE]
Demande : décor entier d'un lieu du royaume, vu à hauteur d'enfant, en trois plans bien distincts. Joindre la vue type validée%s.
Sujet : %s
Composition : plans nettement séparés en profondeur (lointain, médian, premier plan) pour pouvoir les découper ; centre bas dégagé pour les
personnages ; éléments identifiables du lieu au centre.
''' % ('' if interior else ' et le ciel commun validé (le décor se pose dessus, même horizon)', r['description_visuelle']) + C_OP() + '\n' + EVITER)
    layers = sel(lambda x: x['id'].startswith('worlds/%s/%s_' % (m, m)) and x['id'].rsplit('_', 1)[-1] in ('bg', 'far', 'mid', 'near'))
    table(code + '.2', 'plans de la scène %s' % m, '''
[STYLE]
Demande : isoler un plan du décor de la composition validée jointe.
Reprends exactement cette image : même toile 1536×1024, même position, même échelle. Garde uniquement : [SUJET]. Complète ce qui était caché
derrière les plans plus proches pour qu'aucun trou n'apparaisse quand les plans glissent légèrement (parallaxe). Efface tout le reste.
Pour le plan de fond (bg) seulement : image pleine et opaque ; pour les autres plans : fond transparent réel.
CONTRAINTES : 1536×1024 px exactement ; aucun texte, aucune lettre ; lumière en haut à gauche ; pas de personnage ; bord net sans halo.
''' + EVITER, layers)


W('### Palais des récompenses et Étincelle')
W()
monde('palais_recompenses', '05.05', interior=True)
prompt('05.06', 'jardin du palais (écran Jardin)', ['worlds/palais_recompenses/palais_recompenses_jardin_bg'], '''
[STYLE]
Demande : fond plein cadre de l'écran où l'enfant plante ses fleurs. Joindre la vue type validée.
Sujet : %s
''' % by_id['worlds/palais_recompenses/palais_recompenses_jardin_bg']['description_visuelle'] + C_OP('La pelouse centrale doit rester uniforme et vide.') + '\n' + EVITER)
gardien('etincelle', '05.07', 'lot_05')

MINI = '''
[STYLE]
Demande : élément de mini-jeu seul, sans aucun texte (les lettres, mots et nombres sont ajoutés par l'application). Joindre la composition
du monde validée et la planche d'objets validée.
Sujet : [SUJET]
Cadrage : élément centré ; s'il est recoloré par l'application, couleur claire unie sans motif ; s'il porte une lettre ou un mot, zone
centrale unie et dégagée.
CONTRAINTES : taille de la colonne « Toile » exactement ; fond transparent réel ; marge vide de 64 px sauf indication contraire du sujet
(bande raccordable bord à bord) ; aucun texte, lettre ni chiffre ; lumière en haut à gauche ; pas d'ombre au sol.
''' + EVITER

# =============================================================================== LOT 05
W('## Lot 06 — Château de Kenza')
W()
monde('chateau_kenza', '06.01')
prompt('06.02', 'image entière du château restauré', ['references/poses/chateau_pose'], '''
[STYLE]
Demande : château entier, objet seul, servira à découper les parties. Joindre la vue type et la composition du château validées.
Sujet : %s Décorations visibles : fanions à cœurs et à étoiles, lanternes, jardinières, fontaine à vasques, arc-en-ciel, ballons, guirlande,
arbustes taillés, statue de licorne, étang aux cygnes, feu d'artifice dans le ciel.
''' % by_id['references/poses/chateau_pose']['description_visuelle'] + C_TR(1536, 1024) + '\n' + EVITER)
castle_a = sel(lambda r: r['id'].startswith(('worlds/chateau_kenza/chateau_socle', 'worlds/chateau_kenza/chateau_partie_', 'items/decorations_chateau/')))
table('06.03', 'parties restaurées et décorations du château', SOUS.replace('[ADN]\n', '').replace('pivoter sans trou', 'se superposer sans trou') + C_TR(1536, 1024, 'La pièce sera superposée aux autres : elle doit tomber exactement à sa place.') + '\n' + EVITER, castle_a,
      note='Joindre l\'image entière du château validée. Les toits et les drapeaux en couleur unie claire (ils seront teintés selon le thème).')
prompt('06.04', 'château non restauré', ['worlds/chateau_kenza/chateau_ruine'], VAR.replace('[ADN]\n', '').replace('[SUJET]', by_id['worlds/chateau_kenza/chateau_ruine']['description_visuelle']) + C_TR(1536, 1024) + '\n' + EVITER,
       note='Joindre l\'image entière du château validée : la ruine doit rester sous l\'emprise du château restauré (chaque partie restaurée la recouvre).')
table('06.05', 'support de jeu du château', MINI, sel(lambda r: r['lot'] == 'lot_06' and r['categorie'] == 'mini_jeu'))

# =============================================================================== LOT 06
W('## Lot 03 — Zakaria et la tour')
W()
W('Les fiches de référence officielles de Zakaria (`references/zakaria_turnaround`, `references/zakaria_expressions`, `references/zakaria_bouches_yeux`) sont produites au lot 01. Les joindre à chaque prompt de Zakaria.')
W()
prompt('03.02', 'images de pose de Zakaria', ['references/poses/zakaria_dort_pose', 'references/poses/zakaria_tq_pose'], '''
[STYLE]
[DESCRIPTION_ZAKARIA]
Demande : image de pose entière. Joindre la feuille de référence validée.
[SUJET]
— Pour zakaria_dort_pose (1536×1024) : endormi, couché sur le côté et recroquevillé, flottant, la cape comme couverture, un petit coussin
  serré dans les bras, lunettes un peu de travers, yeux fermés, sourire paisible ; centré.
— Pour zakaria_tq_pose (1024×1536) : debout de 3/4 vers la droite, comme la vue 3/4 du turnaround, bras le long du corps légèrement écartés, jambes légèrement écartées, yeux ouverts, bouche fermée souriante, lunettes, cape entière visible ; 4 têtes, hauteur 1300 px, pieds à 1400 px du haut, centré.
CONTRAINTES : taille indiquée exactement ; fond transparent réel ; marge vide de 64 px ; aucun texte ; pas d'ombre au sol ; lumière en haut à gauche.
''' + EVITER, note='Une image par pose.')
ZK = lambda r: 'A' if re.search(r'_(dort_corps|dort_tete|dort_expr_sourire|tq_corps|tq_jambe_g|tq_jambe_d|tq_cape|tq_tete|tq_cheveux_avant|tq_bras_g_bas|tq_bras_d_bas|tq_yeux_ouverts|tq_bouche_fermee|dort_lunettes|tq_lunettes)$', r['id']) else 'B'
char_tables('characters/zakaria/zakaria_', 'lot_03', '[DESCRIPTION_ZAKARIA]', '03.03',
            [('endormie', 'references/poses/zakaria_dort_pose'), ('debout', 'references/poses/zakaria_tq_pose')], ZK)
table('03.04', 'couronne de Zakaria et bulle de cristal', '''
[STYLE]
Demande : objet seul. Joindre la feuille de Zakaria validée. Pour les quatre calques de la bulle : même toile, même centre, même diamètre
(sphère d'environ 820 px de diamètre centrée) ; transparences partielles autorisées et nécessaires.
Sujet : [SUJET]
''' + C_TR(1024, 1024) + '\n' + EVITER, sel(lambda r: r['id'] == 'characters/zakaria/zakaria_couronne' or r['id'].startswith('characters/zakaria/bulle_')))
monde('tour_zakaria', '03.05')
monde('tour_zakaria_sommet', '03.06', interior=True)
table('03.07', 'objets de la narration', OBJ, sel(lambda r: r['lot'] == 'lot_03' and (r['id'].startswith(('story/narration/', 'items/objets_magiques/', 'ui/progression/')) or r['id'] == 'worlds/tour_zakaria/tour_zakaria_brume')))
prompt('03.08', 'ciel du soir', ['worlds/commun/ciel_soir'], '''
[STYLE]
Demande : variante du ciel commun validé (joint), même horizon, même cadrage.
Sujet : %s
''' % by_id['worlds/commun/ciel_soir']['description_visuelle'] + C_OP() + '\n' + EVITER)
gardien('pompon', '03.09', 'lot_03')

# =============================================================================== LOTS 07–09
for lot, code, title, mondes, gardiens in [
        ('lot_07', '07', 'Jardin des lettres et forêt des sons', ['jardin_lettres', 'foret_sons'], ['radis', 'pistache']),
        ('lot_08', '08', 'Gare des syllabes et académie', ['gare_syllabes', 'academie_ecriture'], ['tchoutchou', 'virgule']),
        ('lot_09', '09', 'Bibliothèque et village', ['bibliotheque', 'village_maths'], ['plume', 'madame_pomme']),
        ('lot_10', '10', 'Grotte et île', ['grotte_enigmes', 'ile_tresors'], ['lumi', 'pincon'])]:
    W('## Lot %s — %s' % (code, title))
    W()
    n = 1
    for m in mondes:
        monde(m, '%s.%02d' % (code, n), interior=m in ('academie_ecriture', 'bibliotheque', 'grotte_enigmes'))
        n += 1
    for g in gardiens:
        gardien(g, '%s.%02d' % (code, n), lot)
        n += 1
    table('%s.%02d' % (code, n), 'objets de jeu et de progression du lot', MINI,
          sel(lambda r: r['lot'] == lot and r['categorie'] in ('mini_jeu', 'decor') and not re.search(r'_(bg|far|mid|near)$', r['id'])))

# =============================================================================== LOT 11
W('## Lot 11 — Ambiances des thèmes')
W()
W('Une conversation « Thèmes ». Joindre à chaque demande le ciel commun validé (`worlds/commun/ciel_royaume`) et, pour les premiers plans, `worlds/commun/premier_plan_royaume` validé : même horizon, même emprise.')
W()
prompt('11.01', 'premier plan du thème princesses (par défaut) et particules', ['worlds/commun/premier_plan_royaume', 'ui/fx/particules_royaume'], '''
[STYLE]
Demande : [SUJET]
— Pour premier_plan_royaume (1536×1024) : touffes de roses, feuillage et petites fleurs dans les deux coins bas seulement (au plus 380 px de
  large et 300 px de haut chacun), tout le reste transparent.
— Pour particules_royaume (1024×1024) : grille 4×4 de cases de 256 px, un petit sprite centré par case : pétales de rose, petits cœurs,
  paillettes dorées, rubans.
CONTRAINTES : taille indiquée exactement ; fond transparent réel ; aucun texte ; lumière en haut à gauche ; bord net sans halo.
''' + EVITER, note='Une image par ligne.')
table('11.02', 'ciel, premier plan et particules des cinq autres thèmes', '''
[STYLE]
Demande : élément d'ambiance d'un thème du royaume. Reprends le cadrage de l'image commune jointe (même horizon pour un ciel, mêmes coins
pour un premier plan, même grille 4×4 pour des particules).
Sujet : [SUJET]
CONTRAINTES : taille de la colonne « Toile » exactement ; ciel : plein et opaque, rien d'important hors du rectangle central x 85→1451,
y 166→857 ; premier plan et particules : fond transparent réel ; aucun texte ; lumière en haut à gauche.
''' + EVITER, sel(lambda r: r['lot'] == 'lot_11' and r['id'].startswith('themes/')))

# =============================================================================== LOT 12
W('## Lot 12 — Personnages et histoires (P2)')
W()
gardien('reine', '12.01', 'lot_12')
gardien('marina', '12.02', 'lot_12')
table('12.03', 'personnages des histoires (une image chacun, sans calques)', '''
[STYLE]
Demande : personnage secondaire d'une histoire pour enfants, en pied, une seule image. Joindre la feuille de Kenza validée (échelle et style).
Sujet : [SUJET]
''' + C_TR(1024, 1024) + '\n' + EVITER, sel(lambda r: r['id'].startswith('characters/pnj/histoires/')))
table('12.04', 'couvertures des 15 histoires et scènes manquantes', '''
[STYLE]
Demande : illustration plein cadre d'histoire pour enfants. Joindre la vue type validée et les feuilles des personnages présents.
''' + EXCEPTION_FIXE + '''
Sujet : [SUJET]
''' + C_OP().replace(' Pas de personnage.', ' Personnages autorisés (ceux de l\'histoire), jamais effrayants.') + '\n' + EVITER,
      sel(lambda r: r['id'].startswith('story/histoires/') or r['id'].startswith('story/scenes/')),
      note='Le résumé de chaque histoire est dans `assets/content/stories.json` : en tirer une scène simple (lieu, personnages, action), sans écriture.')
table('12.05', 'images de mots du merveilleux', OBJ, sel(lambda r: r['id'].startswith('icons/mots/')))
table('12.06', 'diplôme et carte de la saison 2', '''
[STYLE]
Demande : [SUJET]
''' + C_OP('Pour le diplôme, tout le centre reste vide (le texte est écrit par l\'application).') + '\n' + EVITER,
      sel(lambda r: r['id'] in ('ui/progression/diplome_cadre', 'story/narration/carte_saison2')))

# =============================================================================== LOT 13
W('## Lot 13 — Déclinaisons complètes (P2)')
W()
table('13.01', 'premiers plans des lieux extérieurs et tuiles de carte par thème', '''
[STYLE]
Demande : reprends exactement l'image jointe (le plan ou la tuile par défaut validé) : même toile, même tracé, mêmes formes et même emprise,
et transforme seulement le sol, la végétation et les petits objets selon le thème.
Sujet : [SUJET]
CONTRAINTES : 1536×1024 px exactement ; les tuiles de carte restent pleines et opaques et se raccordent bord à bord ; les premiers plans gardent
leur fond transparent réel ; aucun texte ; lumière en haut à gauche.
''' + EVITER, sel(lambda r: r['lot'] == 'lot_13' and r['id'].startswith('themes/') and '/worlds/' in r['id']))
table('13.02', 'objets d\'habillage des thèmes', OBJ, sel(lambda r: r['lot'] == 'lot_13' and '/props/' in r['id']))
table('13.03', 'compléments', '''
[STYLE]
Demande : [SUJET]
CONTRAINTES : taille de la colonne « Toile » exactement ; fond transparent réel sauf pour l'écran de chargement (opaque) ; aucun texte ;
lumière en haut à gauche ; joindre l'élément validé dont il dérive (emblème, planche d'objets, planche d'interface).
''' + EVITER, sel(lambda r: r['lot'] == 'lot_13' and not r['id'].startswith('themes/')))

# =============================================================================== contrôle
missing = [r['id'] for r in rows if r['statut_existant'] != 'conserver' and r['id'] not in used]
assert not missing, missing
_txt = '\n'.join(out)
_parts = re.split(r'(?m)^(?=## Lot \d\d)', _txt)
_head, _secs = _parts[0], _parts[1:]
_secs.sort(key=lambda t: int(t[7:9]))
out = [_head + ''.join(_secs)]
lines, in_code, left = [], False, set()
for line in '\n'.join(out).split('\n'):
    if line.startswith('```'):
        in_code = not in_code
    elif in_code and line == '[STYLE]':
        line = STYLE_TXT
    elif in_code:
        m = re.fullmatch(r'\[DESCRIPTION_([A-Z_]+)\]', line)
        if m and m.group(1) in DESC:
            line = DESC[m.group(1)]
        elif m:
            left.add(m.group(0))
    lines.append(line)
open(G + 'IMAGE_GENERATION_PROMPTS.md', 'w', encoding='utf-8').write('\n'.join(lines) + '\n')
print('marqueurs non figés :', sorted(left))
print('ok', len(used), 'ressources couvertes')
