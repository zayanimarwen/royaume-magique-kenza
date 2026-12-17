#!/usr/bin/env python3
"""Création initiale de docs/graphics/ASSETS_INVENTORY.csv (V1.1).

Ce script a servi à écrire la première version de l'inventaire à partir des
documents de référence (ART_DIRECTION_REQUIREMENTS.md, STORYBOARD.md,
GRAPHICS_INTEGRATION_PLAN.md, GRAPHICS_AUDIT.md) et du code (activities.dart,
rewards.dart, props.dart, castle.dart, themes.dart, écrans).

Ensuite, c'est le CSV qui fait foi : on le modifie (Excel ou éditeur), puis on
lance tools/build_manifest.py. Ne relancer ce script qu'avec --force, en
sachant qu'il ÉCRASE le CSV.

Usage : python3 docs/graphics/tools/seed_inventory.py --force
"""
import csv
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
CSV_PATH = os.path.join(HERE, '..', 'ASSETS_INVENTORY.csv')

COLUMNS = ['id', 'fichier', 'categorie', 'description_visuelle', 'largeur_px', 'hauteur_px', 'ratio',
           'format_livraison', 'format_integration', 'fond', 'orientation', 'zone_securite', 'ancrage',
           'calques', 'animation', 'ecran_ou_jeu', 'chemin_flutter', 'poids_max_ko', 'priorite', 'lot',
           'dependances', 'mutualise_avec', 'statut_existant']

ROWS = []

# --------------------------------------------------------------------------- constantes
P, L, C = (1024, 1536), (1536, 1024), (1024, 1024)   # portrait, paysage, carré
M64 = 'marge vide 64 px sur chaque bord'
ZS_BG = 'zone sûre paysage 1365×691 centrée (x 85→1451, y 166→857) ; bandeau haut 80 pt et coin bas-gauche 150×150 pt sans élément important'
ZS_PLAN = 'plan à sa place sur la toile 1536×1024 ; éléments identifiables dans la zone sûre 1365×691 ; ' + M64 + ' pour les bords non coupés'
ZS_9 = 'cadre 9-slice : coins et bordure dans 96 px depuis chaque bord, centre uni étirable ; ' + M64
ZS_ICONE = M64 + ' ; sujet centré lisible à 54 pt ; silhouette identifiable en noir à 64 px'
FLUTTER_ETATS = ('états normal / sélectionné / correct / incorrect faits par Flutter '
                 '(halo teinté, échelle, secousse, étincelles) : pas d\'image distincte')
GRIS = 'livré en couleur par défaut sans motif ; Claude dérive une version en niveaux de gris clairs teintée par Flutter (ColorFilter modulate)'

FMT_LIV = 'PNG RGBA 8 bits sRGB (fond transparent réel)'
FMT_LIV_OPAQUE = 'PNG RGB 8 bits sRGB (opaque)'
NON_EMB = 'non embarqué (PNG conservé hors application)'


def rel(w, h):
    if w == h:
        return '1:1', 'carré'
    if w > h:
        return '3:2', 'paysage'
    return '2:3', 'portrait'


def add(id, cat, desc, size, *, fond='transparent', zone=M64, ancre='0.500/0.500 centre', calques='unique',
        anim='aucune', ecrans='', poids=60, prio='P1', lot='lot_02', deps='', mutu='', statut='creer',
        fmt_int=None, fmt_liv=None, fichier=None, chemin=None):
    w, h = size
    ratio, orient = rel(w, h)
    base = id.split('/')[-1]
    if fichier is None:
        fichier = base + '.png'
    if chemin is None:
        chemin = 'assets/graphics/' + id + '.webp'
    if fmt_liv is None:
        fmt_liv = FMT_LIV if fond != 'opaque' else FMT_LIV_OPAQUE
    if fmt_int is None:
        fmt_int = 'WebP q90 avec alpha' if fond != 'opaque' else 'WebP q85 opaque'
    # Le « ; » est le séparateur du CSV : dans les textes, il devient « — ».
    desc, zone, calques, anim, mutu, fmt_int = (v.replace(' ; ', ' — ') for v in (desc, zone, calques, anim, mutu, fmt_int))
    for v in (desc, zone, calques, anim, ecrans, deps, mutu, fmt_int, ancre):
        assert ';' not in v and '\n' not in v, (id, v)
    ROWS.append({
        'id': id, 'fichier': fichier, 'categorie': cat, 'description_visuelle': desc,
        'largeur_px': w, 'hauteur_px': h, 'ratio': ratio, 'format_livraison': fmt_liv,
        'format_integration': fmt_int, 'fond': fond, 'orientation': orient, 'zone_securite': zone,
        'ancrage': ancre, 'calques': calques, 'animation': anim, 'ecran_ou_jeu': ecrans,
        'chemin_flutter': chemin, 'poids_max_ko': poids, 'priorite': prio, 'lot': lot,
        'dependances': deps, 'mutualise_avec': mutu, 'statut_existant': statut,
    })


# =========================================================================== RÉFÉRENCES (non embarquées)
def reference(id, desc, size, lot, prio, deps='', ecrans='production'):
    name = id.split('/')[-1]
    add(id, 'reference', desc, size, zone=M64, ancre='0.000/0.000 sans objet', calques='sans objet',
        anim='aucune', ecrans=ecrans, poids=0, prio=prio, lot=lot, deps=deps, statut='creer',
        fmt_int=NON_EMB, chemin='/mnt/project-files/graphics-references/feuilles/' + name + '.png (hors dépôt)')


def pose(id, desc, size, lot, prio, deps, derive):
    name = id.split('/')[-1]
    add(id, 'pose_maitresse', desc, size, zone=M64, ancre='0.000/0.000 sans objet', calques=derive,
        anim='aucune', ecrans='production', poids=0, prio=prio, lot=lot, deps=deps, statut='creer',
        fmt_int=NON_EMB + ' ; sert au contrôle par superposition à 50 % des calques',
        chemin='/mnt/project-files/graphics-inbox/' + lot + '/poses/' + name + '.png (hors dépôt)')


def composition(id, desc, lot, prio, derive, deps='references/planche_decor_style'):
    name = id.split('/')[-1]
    add(id, 'composition_decor', desc, L, fond='opaque', zone=ZS_BG, ancre='0.000/0.000 sans objet',
        calques=derive, anim='aucune', ecrans='production', poids=0, prio=prio, lot=lot, deps=deps,
        statut='creer', fmt_int=NON_EMB + ' ; image entière validée avant découpe en plans',
        chemin='/mnt/project-files/graphics-inbox/' + lot + '/compositions/' + name + '.png (hors dépôt)')


# Feuilles de référence (ART § 1.3 : 15, non embarquées) + planches de style.
reference('references/kenza_reference', 'Feuille de personnage de Kenza : pose neutre de face et de 3/4 vers la droite, rangée de 6 têtes montrant sourire, joie, émerveillée, concentrée, tendresse, clignement ; robe rose unie, garnitures dorées, cheveux longs ; dessin seulement, jamais de photo', L, 'lot_01', 'P0')
reference('references/luna_reference', 'Feuille de personnage de Luna : 3/4 vers la droite debout, en vol et couchée, rangée de têtes (yeux ouverts, fermés, joie, réflexion, écoute, clin) et 4 bouches ; corps blanc nacré, crinière rose et lavande', L, 'lot_01', 'P0')
reference('references/zakaria_reference', 'Feuille de personnage de Zakaria : face et 3/4 vers la droite debout, rangée de têtes (sourire, rire, surprise, clin d\'œil, endormi) ; tunique bleue à boutons dorés, cape, petite couronne', L, 'lot_05', 'P0')
GARDIENS_REF = [
    ('radis', 'Monsieur Radis', 'lot_06'), ('pistache', 'Pistache', 'lot_06'),
    ('tchoutchou', 'Chef Tchou-Tchou', 'lot_07'), ('virgule', 'Fée Virgule', 'lot_07'),
    ('plume', 'Plume la chouette', 'lot_08'), ('madame_pomme', 'Madame Pomme', 'lot_08'),
    ('lumi', 'Lumi la luciole', 'lot_09'), ('pincon', 'Pinçon le crabe', 'lot_09'),
    ('etincelle', 'Étincelle la petite étoile', 'lot_03'), ('pompon', 'Pompon le petit nuage', 'lot_05'),
]
for slug, nom, lot in GARDIENS_REF:
    reference('references/%s_reference' % slug, 'Feuille de personnage de %s : 3/4 vers la droite en pose neutre et en salut, rangée de têtes de ses expressions ; respecte l\'ADN court de ART_DIRECTION_REQUIREMENTS.md fiche D' % nom, L, lot, 'P1', deps='references/kenza_reference')
reference('references/reine_reference', 'Feuille de personnage de la Reine (rôle à valider par Marwen : maman-reine ou reine des fées) : 3/4 vers la droite, neutre et salut, expressions', L, 'lot_11', 'P2', deps='references/kenza_reference')
reference('references/marina_reference', 'Feuille de personnage de Marina la petite sirène : queue turquoise, cheveux roux, coquillages ; 3/4 vers la droite, expressions', L, 'lot_11', 'P2', deps='references/kenza_reference')
reference('references/planche_icones_style', 'Planche de style des icônes : 6 icônes d\'activités d\'essai (pêche, train, bulles, livre, panier, cloche) alignées sur 2 rangées, même cadrage, même lumière haut-gauche, même épaisseur de contour ; sert à valider la famille avant les icônes une à une', L, 'lot_01', 'P0', deps='references/luna_reference')
reference('references/planche_ui_style', 'Planche de style de l\'interface : un bouton rond, une carte de choix, une bulle de parole, une barre de progression, une étoile, un ruban de titre, côte à côte, sans aucun texte', L, 'lot_01', 'P0', deps='references/planche_icones_style')
reference('references/planche_objets_style', 'Planche de style des objets : 8 objets (étoile, cœur, pomme, coffre fermé, clé de cristal, cloche, lanterne, coquillage) sur 2 rangées, même échelle visuelle et même lumière', L, 'lot_02', 'P1', deps='references/planche_icones_style')
reference('references/planche_decor_style', 'Vue type du royaume pour valider la lumière, la perspective et la palette des décors : colline, château lointain, chemin, arbres, ciel ; sert de modèle de rendu à toutes les compositions de décor', L, 'lot_01', 'P0', deps='references/luna_reference')

# =========================================================================== PERSONNAGES
# ---- Kenza (ART fiche A : 61 fichiers)
KENZA_EXPR = {
    'sourire': 'sourire content neutre (expression par défaut)',
    'joie': 'yeux en arcs fermés, bouche ouverte qui rit',
    'emerveillee': 'yeux grands et brillants, bouche en o',
    'concentree': 'regard vers le bas, petite moue, bout de langue',
    'tendresse': 'yeux mi-clos, sourire doux',
    'clignement': 'yeux fermés neutres pour le clignement automatique',
}
KENZA_STYLES = {'long': 'cheveux longs', 'chignon': 'chignon', 'tresses': 'deux tresses',
                'boucles': 'boucles', 'courts': 'cheveux courts'}


def kenza_set(o):
    lot = 'lot_01' if o == 'tq' else 'lot_03'
    prio = 'P0' if o == 'tq' else 'P1'
    vue = 'de 3/4 tournée vers la droite' if o == 'tq' else 'de face (garde-robe, essayage)'
    posee = 'references/poses/kenza_%s_pose' % o
    deps = 'references/kenza_reference, ' + posee
    ecr = ('accueil, jeu, resultats, chateau, onboarding, S00, S01, S02, S03, S04, S05, S06, S07, S08, S12, S13, S14, S16, S18'
           if o == 'tq' else 'garde_robe, onboarding')
    anc = '0.500/0.898 pieds au sol de la toile (y = 1380)'
    rig = 'calque du rig kenza (toile %s 1024×1536, position conservée, canvasPos)' % o
    parts = [
        ('corps', 'Corps de Kenza %s sans tête ni bras : cou, torse, jambes et ballerines, sous la robe ; peau au teint de référence' % vue, 'respiration (scaleY 1 ± 0,012), saut, balancement'),
        ('tete', 'Tête de Kenza %s sans traits du visage et sans cheveux : forme ronde, joues, oreilles ; cou complété sous le menton (pivot à la base du cou)' % vue, 'hochement, inclinaison, levée vers la tour'),
        ('robe', 'Robe de princesse de Kenza %s : manches ballon courtes, corsage ajusté, jupe en cloche jusqu\'aux chevilles, couleur rose unie par défaut sans aucun motif' % vue, 'ondulation légère de la jupe (scaleX), teinte des 8 robes de la boutique'),
        ('robe_garniture', 'Garnitures dorées de la robe de Kenza %s seules : ceinture, col, ourlet et petits ornements dorés, à leur place exacte' % vue, 'suit la robe'),
    ]
    arms = [('bras_d_bas', 'Bras droit le long du corps'), ('bras_d_haut', 'Bras droit levé (salut, victoire, saut)'),
            ('bras_d_tenir', 'Bras droit plié, main fermée qui tient un objet (baguette, canne à pêche)'),
            ('bras_g_bas', 'Bras gauche le long du corps'), ('bras_g_haut', 'Bras gauche levé'),
            ('bras_g_coeur', 'Bras gauche replié, main posée sur le cœur')]
    if o == 'tq':
        arms.append(('bras_g_tendu', 'Bras gauche tendu vers l\'avant, main ouverte pour donner la main à Zakaria'))
    for name, d, a in parts:
        add('characters/kenza/kenza_%s_%s' % (o, name), 'personnage', d, P, ancre=anc, calques=rig, anim=a,
            ecrans=ecr, poids=200, prio=prio, lot=lot, deps=deps,
            mutu=(GRIS if name == 'robe' else ('teinte de peau par Flutter : 7 préréglages, à tester au premier lot' if name in ('corps', 'tete') else '')),
            statut='remplacer', fmt_int='WebP q90 avec alpha, rogné (canvasPos)')
    for name, d in arms:
        add('characters/kenza/kenza_%s_%s' % (o, name), 'personnage',
            '%s de Kenza %s, manche ballon comprise, haut du bras complété sous la manche sur 10 %% de sa longueur (pivot à l\'épaule)' % (d, vue),
            P, ancre=anc, calques=rig, anim='rotation à l\'épaule (salut, saut, tenir), échange de bras', ecrans=ecr,
            poids=200, prio=prio, lot=lot, deps=deps, mutu='teinte de peau et de manche par Flutter', statut='remplacer',
            fmt_int='WebP q90 avec alpha, rogné (canvasPos)')
    for st, lab in KENZA_STYLES.items():
        for side, sd in (('arriere', 'partie arrière (derrière le corps, pivot au sommet du crâne)'), ('avant', 'mèches avant et frange')):
            add('characters/kenza/kenza_%s_cheveux_%s_%s' % (o, st, side), 'personnage',
                'Coiffure %s de Kenza %s, %s, couleur de cheveux de référence unie sans reflets imprimés' % (lab, vue, sd),
                P, ancre=anc, calques=rig, anim='balancement des cheveux (rotation ±3°)' if side == 'arriere' else 'suit la tête',
                ecrans=ecr + ', garde_robe', poids=200, prio=prio, lot=lot, deps=deps,
                mutu=GRIS + ' (8 couleurs de cheveux)', statut='remplacer', fmt_int='WebP q90 avec alpha, rogné (canvasPos)')
    for ex, d in KENZA_EXPR.items():
        add('characters/kenza/kenza_%s_expr_%s' % (o, ex), 'personnage',
            'Visage de Kenza %s, expression %s : yeux, sourcils, nez, bouche et joues roses seuls, posés exactement sur la tête sans traits' % (vue, d),
            P, ancre=anc, calques=rig, anim='échange d\'expression ; clignement automatique (2,5–5,5 s)' if ex in ('sourire', 'clignement') else 'échange d\'expression',
            ecrans=ecr, poids=200, prio=prio, lot=lot, deps=deps, statut='remplacer',
            fmt_int='WebP q90 avec alpha, rogné (canvasPos)')


kenza_set('tq')
kenza_set('f')
pose('references/poses/kenza_tq_pose', 'Image de pose entière de Kenza de 3/4 vers la droite, debout, bras le long du corps, sourire, robe rose, cheveux longs, sur la toile 1024×1536, pieds à y = 1380, hauteur 1080 px', P, 'lot_01', 'P0', 'references/kenza_reference', 'les 27 calques kenza_tq_*')
pose('references/poses/kenza_f_pose', 'Image de pose entière de Kenza de face, debout, bras le long du corps, sourire, robe rose, cheveux longs, sur la toile 1024×1536, pieds à y = 1380', P, 'lot_03', 'P1', 'references/kenza_reference, references/poses/kenza_tq_pose', 'les 26 calques kenza_f_*')
for kind, lab, d in [('couronne', 'diademe', 'diadème fin doré à trois pointes et petite pierre rose'),
                     ('couronne', 'royale', 'couronne royale dorée à cinq fleurons et pierres colorées'),
                     ('couronne', 'fleurs', 'couronne de petites fleurs roses, blanches et jaunes avec feuilles'),
                     ('couronne', 'etoile', 'couronne dorée surmontée d\'une grande étoile'),
                     ('baguette', 'etoile', 'baguette magique fine à pointe en étoile dorée et ruban'),
                     ('baguette', 'coeur', 'baguette magique à pointe en cœur rose'),
                     ('baguette', 'lune', 'baguette magique à pointe en croissant de lune argenté'),
                     ('baguette', 'fleur', 'baguette magique à pointe en fleur à cinq pétales')]:
    mutu = ''
    ecr = 'garde_robe, jeu, accueil'
    if (kind, lab) == ('couronne', 'royale'):
        mutu = 'remplace aussi icons/props crown (PropKind.crown : trophées, ordres de la reine, mot couronne)'
        ecr += ', act:ordres_reine, meca:instructions, trophees'
    if (kind, lab) == ('baguette', 'etoile'):
        mutu = 'remplace aussi icons/props wand (PropKind.wand) et sert de curseur de tracé (baguette équipée)'
        ecr += ', act:baguette_tracer, meca:trace, meca:instructions'
    if kind == 'baguette':
        ecr += ', act:baguette_tracer'
    add('characters/kenza/kenza_%s_%s' % (kind, lab), 'personnage',
        'Accessoire de Kenza seul : %s, vu de face légèrement en 3/4, centré' % d, C,
        ancre='0.500/0.900 base de la couronne' if kind == 'couronne' else '0.500/0.850 poignée (main de Kenza)',
        calques='accessoire attaché au rig kenza (point sommet_tete ou main)',
        anim='suit la tête ; scintillement Flutter' if kind == 'couronne' else 'suit la main ; étincelles Flutter au bout',
        ecrans=ecr, poids=100, prio='P1', lot='lot_03', deps='references/kenza_reference',
        mutu=mutu, statut='remplacer', fmt_int='WebP q90 avec alpha, rogné ; vignette de la garde-robe = ce fichier')

# ---- Luna (ART fiche C : 37 fichiers)
LUNA_ECR = 'accueil, jeu, resultats, pause, onboarding, garde_robe, chateau, S00, S01, S09, S10, S11, S12, S13, S14, S15, S16, S18, S19, meca:maze, meca:order'
LUNA_ANC = '0.500/0.898 sabots au sol de la toile (y = 920)'
LUNA_RIG = 'calque du rig luna (toile 1536×1024, position conservée, canvasPos)'
LUNA_DEPS = 'references/luna_reference, references/poses/luna_tq_pose'
LUNA_FMT = 'WebP q90 avec alpha, rogné (canvasPos)'


def luna(name, desc, anim, prio='P0', lot='lot_01', mutu='', deps=LUNA_DEPS, ecr=LUNA_ECR):
    add('characters/luna/' + name, 'personnage', desc, L, ancre=LUNA_ANC, calques=LUNA_RIG, anim=anim,
        ecrans=ecr, poids=200, prio=prio, lot=lot, deps=deps, mutu=mutu, statut='remplacer', fmt_int=LUNA_FMT)


luna('luna_tq_corps', 'Corps de Luna de 3/4 vers la droite sans tête, pattes, crinière ni queue : ventre rond blanc nacré, attaches des pattes et du cou complétées', 'respiration (scaleY 1 ± 0,012), saut de célébration, danse', mutu=GRIS + ' (5 couleurs de Luna)')
for p_, d in [('avant_g', 'avant gauche (côté du fond)'), ('avant_d', 'avant droite (côté du spectateur)'), ('arriere_g', 'arrière gauche'), ('arriere_d', 'arrière droite')]:
    luna('luna_tq_patte_' + p_, 'Patte %s de Luna seule, courte et ronde, sabot doré, haut de la patte complété dans le corps (pivot hanche ou épaule)' % d, 'marche, sautillement (rotation au pivot)', mutu='teinte du corps par Flutter')
luna('luna_tq_tete', 'Tête de Luna sans yeux ni bouche : grosse tête ronde, oreilles, joues roses, museau rose, cou complété (pivot à la base du cou)', 'hochement, inclinaison par humeur, hochement de parole ±1,5°', mutu='teinte du corps par Flutter')
luna('luna_tq_corne', 'Corne dorée en spirale de Luna seule, base complétée sous la crinière', 'brillance (reflet qui glisse, Flutter)')
for part, d in [('criniere_arriere', 'mèches arrière de la crinière, sur la nuque'), ('criniere_avant', 'mèches avant de la crinière et toupet'), ('queue', 'queue en boucles rondes')]:
    for t, td in (('t1', 'premier ton (mèches roses)'), ('t2', 'second ton (mèches lavande)')):
        luna('luna_tq_%s_%s' % (part, t), 'Luna : %s, seulement les mèches du %s, à leur place exacte' % (d, td), 'ondulation (rotation ±4° au pivot de base)' if part != 'queue' else 'balancement de queue ±12°', mutu=GRIS + ' (ton %s des 5 couleurs)' % t[-1])
for part, d in [('criniere_arriere', 'mèches arrière de la crinière'), ('criniere_avant', 'mèches avant de la crinière'), ('queue', 'queue')]:
    luna('luna_tq_%s_aec' % part, 'Luna arc-en-ciel : %s en mèches arc-en-ciel (rouge, orange, jaune, vert, bleu, violet doux), mêmes formes que les tons t1+t2 réunis' % d, 'comme la version teintable', prio='P1', lot='lot_03', mutu='non teinté (préréglage Luna arc-en-ciel, shopItem luna_4)', ecr='garde_robe, accueil, jeu')
luna('luna_vol_queue_aec', 'Luna arc-en-ciel en vol : queue arc-en-ciel étirée, mêmes formes que luna_vol_queue_t1 + t2', 'ondulation en vol', prio='P1', lot='lot_03', mutu='non teinté (Luna arc-en-ciel)', deps='references/luna_reference, references/poses/luna_vol_pose', ecr='S00, S16')
for y, d in [('ouverts', 'grands yeux violets ouverts avec reflets (défaut)'), ('fermes', 'yeux fermés en courbes douces (clignement, sommeil)'), ('joie', 'yeux en arcs de joie'), ('reflexion', 'regard vers le haut, un sourcil levé'), ('ecoute', 'grands yeux ronds attentifs'), ('clin', 'clin d\'œil (encouragement)')]:
    luna('luna_tq_yeux_' + y, 'Yeux de Luna seuls : %s, posés exactement sur la tête sans traits' % d, 'emplacement yeux échangé par le rig (clignement 90 ms, humeurs)')
for b, d in [('fermee_sourire', 'bouche fermée souriante (repos)'), ('mi_ouverte', 'bouche mi-ouverte'), ('ouverte', 'bouche grande ouverte'), ('o', 'bouche en o')]:
    luna('luna_tq_bouche_' + b, 'Bouche de Luna seule : %s, sur le museau, à sa place exacte' % d, 'emplacement bouche synchronisé sur AudioManager.speaking (90–140 ms)')
for a, d, v in [('noeud', 'gros nœud rose posé à la base de la corne', 'bow'), ('couronne', 'petite couronne dorée posée devant la corne', 'crown'), ('fleurs', 'couronne de fleurs autour des oreilles', 'flowerCrown'), ('echarpe', 'écharpe tricotée rayée autour du cou', 'scarf'), ('lunettes', 'petites lunettes rondes sur le museau', 'glasses'), ('etoile', 'étoile dorée brillante accrochée à la crinière', 'star')]:
    luna('luna_acc_' + a, 'Accessoire de Luna seul : %s, dessiné sur la toile de Luna à sa place exacte (valeur %s du code)' % (d, v), 'suit la tête (ou le cou pour l\'écharpe)', prio='P1', lot='lot_03', mutu='vignette de la garde-robe = ce calque rogné', ecr='garde_robe, accueil, jeu')
luna('luna_vol_corps', 'Corps de Luna en pose de vol (galop en l\'air, pattes repliées sous elle), sans tête ni crinière ni queue', 'entrée en arc, vol en cercle', deps='references/luna_reference, references/poses/luna_vol_pose', ecr='S00, S16, accueil', mutu=GRIS)
for t in ('t1', 't2'):
    luna('luna_vol_queue_' + t, 'Queue de Luna en vol, étirée vers l\'arrière, mèches du ton %s seulement' % t[-1], 'ondulation en vol', deps='references/luna_reference, references/poses/luna_vol_pose', ecr='S00, S16, accueil', mutu=GRIS)
luna('luna_couchee_corps', 'Corps de Luna couchée, pattes repliées sous elle, pour la pause et le sommeil ; tête rattachée par le rig', 'respiration lente 4,2 s', deps='references/luna_reference, references/poses/luna_couchee_pose', ecr='pause, accueil, S18', mutu=GRIS)
pose('references/poses/luna_tq_pose', 'Image de pose entière de Luna de 3/4 vers la droite, debout, yeux ouverts, bouche fermée souriante, crinière rose et lavande, sabots à y = 920, hauteur 800 px', L, 'lot_01', 'P0', 'references/luna_reference', 'calques luna_tq_*')
pose('references/poses/luna_vol_pose', 'Image de pose entière de Luna en vol, pattes repliées, même tête que la pose debout', L, 'lot_01', 'P0', 'references/luna_reference, references/poses/luna_tq_pose', 'luna_vol_corps, luna_vol_queue_t1, luna_vol_queue_t2, luna_vol_queue_aec')
pose('references/poses/luna_couchee_pose', 'Image de pose entière de Luna couchée, pattes repliées, yeux fermés souriants', L, 'lot_01', 'P0', 'references/luna_reference, references/poses/luna_tq_pose', 'luna_couchee_corps')

# ---- Zakaria (ART fiche B : 19 fichiers) + bulle (4)
ZD = 'references/zakaria_reference, references/poses/zakaria_dort_pose'
ZT = 'references/zakaria_reference, references/poses/zakaria_tq_pose'
for n, d, a in [('dort_corps', 'Zakaria endormi couché sur le côté, recroquevillé, flottant, la cape comme couverture, un petit coussin serré dans les bras, sans la tête', 'flottement, respiration 4,2 s'),
                ('dort_tete', 'Tête de Zakaria endormi sans traits, couronne de travers, cheveux compris, cou complété (pivot au cou)', 'respiration, bâillement (échelle)'),
                ('dort_expr_sourire', 'Visage de Zakaria endormi : yeux fermés, sourire paisible', 'échange d\'expression'),
                ('dort_expr_murmure', 'Visage de Zakaria endormi qui parle en rêvant : yeux fermés, bouche entrouverte', 'alterne avec sourire pendant les répliques'),
                ('dort_expr_baille', 'Visage de Zakaria endormi qui bâille, bouche grande ouverte ronde, yeux fermés', 'bâillement S14'),
                ('dort_expr_oeil_ouvert', 'Visage de Zakaria endormi qui ouvre un œil et sourit', 'S14')]:
    add('characters/zakaria/zakaria_' + n, 'personnage', d, L, ancre='0.500/0.500 centre de la bulle', calques='calque du rig zakaria_dort (toile 1536×1024)',
        anim=a, ecrans='tour, accueil, S00, S12, S13, S14, S16', poids=200, prio='P0', lot='lot_05', deps=ZD, fmt_int='WebP q90 avec alpha, rogné (canvasPos)')
for n, d, a in [('tq_corps', 'Corps de Zakaria debout de 3/4 vers la droite sans tête ni bras : tunique bleue à boutons dorés, ceinture, pantalon, bottines', 'respiration, saut de joie'),
                ('tq_cape', 'Cape de Zakaria seule, attachée aux épaules (pivot aux épaules)', 'flotte (rotation et scaleX)'),
                ('tq_tete', 'Tête de Zakaria debout sans traits, petite couronne non comprise, cou complété', 'hochement'),
                ('tq_cheveux_avant', 'Mèches avant et frange de Zakaria seules', 'suit la tête'),
                ('tq_bras_g_bas', 'Bras gauche de Zakaria le long du corps (pivot épaule)', 'échange de bras'),
                ('tq_bras_g_tendu', 'Bras gauche de Zakaria tendu, main ouverte pour donner la main', 'S16 plan 4'),
                ('tq_bras_d_bas', 'Bras droit de Zakaria le long du corps', 'échange de bras'),
                ('tq_bras_d_salut', 'Bras droit de Zakaria levé (salut, étirement)', 'salut, étirement S16'),
                ('tq_expr_sourire', 'Visage de Zakaria : sourire', 'échange'), ('tq_expr_rire', 'Visage de Zakaria : rire, yeux en arcs', 'S16'),
                ('tq_expr_surprise', 'Visage de Zakaria : surprise joyeuse, bouche en o', 'S16'), ('tq_expr_clin_oeil', 'Visage de Zakaria : clin d\'œil complice', 'S17, défi du grand frère')]:
    add('characters/zakaria/zakaria_' + n, 'personnage', d, P, ancre='0.500/0.911 pieds au sol (y = 1400)', calques='calque du rig zakaria (toile 1024×1536)',
        anim=a, ecrans='S16, S17, tour', poids=200, prio='P1', lot='lot_05', deps=ZT, fmt_int='WebP q90 avec alpha, rogné (canvasPos)')
add('characters/zakaria/zakaria_couronne', 'personnage', 'Petite couronne dorée simple de prince, seule, vue de face légèrement en 3/4', C, ancre='0.500/0.900 base', calques='accessoire du rig zakaria (sommet_tete)', anim='suit la tête', ecrans='S16, S17, tour', poids=100, prio='P1', lot='lot_05', deps='references/zakaria_reference')
pose('references/poses/zakaria_dort_pose', 'Image de pose entière de Zakaria endormi flottant, recroquevillé avec son coussin, cape-couverture, couronne de travers, yeux fermés souriants', L, 'lot_05', 'P0', 'references/zakaria_reference', 'zakaria_dort_*')
pose('references/poses/zakaria_tq_pose', 'Image de pose entière de Zakaria debout de 3/4 vers la droite, bras le long du corps, sourire, hauteur 1300 px, pieds à y = 1400', P, 'lot_05', 'P1', 'references/zakaria_reference', 'zakaria_tq_*')
for n, d, a in [('bulle_arriere', 'Paroi du fond de la grande bulle de cristal, sphère très transparente légèrement mauve, alpha partiel', 'monte et descend (période 4 s)'),
                ('bulle_avant', 'Reflets et irisations de la face avant de la bulle de cristal : grands reflets courbes blancs, liseré arc-en-ciel, alpha partiel', 'reflets qui glissent ; vibration S16 ; éclatement en bulles (fx)'),
                ('bulle_voile', 'Brume laiteuse intérieure de la bulle, nuage mauve doux qui remplit la sphère, alpha partiel', 'opacité réglée par l\'état de la tour : T0 opaque → T3 presque transparent'),
                ('bulle_coussin_nuage', 'Petit nuage-socle blanc et rose sous la bulle, bords moelleux', 'flottement léger')]:
    add('characters/zakaria/' + n, 'narration', d, C, zone=M64 + ' ; même toile et même centre pour les 4 calques', ancre='0.500/0.500 centre de la sphère',
        calques='4 calques superposés de la bulle (arriere, voile, Zakaria, avant, coussin)', anim=a, ecrans='tour, S00, S12, S13, S14, S16', poids=150, prio='P0', lot='lot_05',
        deps='references/zakaria_reference', fmt_int='WebP q90 avec alpha partiel')

# ---- Gardiens (ART fiche D)
G = {
    'radis': ('Monsieur Radis', C, 'lot_06', 'monde:jardin_lettres, S01, S11, S15', 'P1', 'Radis rose rond, fanes vertes en cheveux, petits bras et pieds, tablier de jardinier, chapeau de paille'),
    'pistache': ('Pistache', C, 'lot_06', 'monde:foret_sons, act:dragon_sons, meca:sort, S02, S11, S15', 'P1', 'Bébé dragon vert pistache, ventre crème, petites ailes, crête ronde, joues roses, dents rondes'),
    'tchoutchou': ('Chef Tchou-Tchou', P, 'lot_07', 'monde:gare_syllabes, act:train_syllabes, S03, S11, S15', 'P1', 'Blaireau rond, casquette de chef de gare sans inscription, veste bleue à boutons dorés'),
    'virgule': ('Fée Virgule', P, 'lot_07', 'monde:academie_ecriture, act:baguette_tracer, act:dictee_fee, S04, S11, S15', 'P1', 'Petite fée souriante, robe lilas, chignon tenu par une plume, plume-baguette à pointe étoilée, ailes transparentes'),
    'plume': ('Plume', C, 'lot_08', 'monde:bibliotheque, act:histoires, S05, S11, S15', 'P1', 'Chouette ronde caramel, petites lunettes rondes, écharpe, air savant et doux'),
    'madame_pomme': ('Madame Pomme', P, 'lot_08', 'monde:village_maths, act:marchand, act:panier_pommes, S06, S11, S15', 'P1', 'Hérissonne ronde, piquants doux arrondis, tablier rouge à poche, foulard'),
    'lumi': ('Lumi', C, 'lot_09', 'monde:grotte_enigmes, act:detective, S07, S11, S15', 'P1', 'Luciole ronde, grosse tête, loupe tenue devant elle, abdomen lumineux jaune'),
    'pincon': ('Pinçon', C, 'lot_09', 'monde:ile_tresors, act:chasse_tresor, S08, S11, S15', 'P1', 'Petit crabe orange, yeux sur pédoncules, très expressif'),
    'etincelle': ('Étincelle', C, 'lot_03', 'garde_robe, trophees, jardin, monde:palais_recompenses', 'P1', 'Petite étoile jaune dorée à cinq branches arrondies, visage au centre'),
    'pompon': ('Pompon', C, 'lot_05', 'tour, S14, S16', 'P1', 'Petit nuage blanc tout rond et moelleux, joues roses, petits bras flous'),
    'reine': ('La Reine', P, 'lot_11', 'act:ordres_reine, meca:instructions, monde:chateau_kenza', 'P2', 'Reine douce et souriante (rôle à valider), robe longue, couronne, cape'),
    'marina': ('Marina', P, 'lot_11', 'monde:ile_tresors, histoire', 'P2', 'Petite sirène, queue turquoise, cheveux roux, coquillages'),
}
KIT = [('corps', 'corps sans tête ni bras ou ailes mobiles', 'respiration, sautillement'),
       ('tete', 'tête sans traits du visage, cou complété', 'hochement'),
       ('expr_sourire', 'visage : sourire', 'expression par défaut'),
       ('expr_parle', 'visage : bouche ouverte qui parle', 'alterne avec sourire pendant la voix'),
       ('expr_joie', 'visage : joie, yeux en arcs', 'applaudit les clés (S11)'),
       ('bras_repos', 'bras au repos (pivot à l\'épaule)', 'échange de bras'),
       ('bras_salut', 'bras levé qui salue (pivot à l\'épaule)', 'salut ±20°')]
SPECIAL = {
    'radis': {'bras_repos': 'bras au repos tenant un arrosoir'},
    'tchoutchou': {'bras_salut': 'bras levé tenant le sifflet doré'},
    'madame_pomme': {'bras_salut': 'bras levé tenant une pomme rouge'},
    'plume': {'bras_repos': 'aile repliée au repos (les ailes servent de bras)', 'bras_salut': 'aile levée qui salue'},
}
for slug, (nom, size, lot, ecr, prio, adn) in G.items():
    if slug == 'pistache':
        parts = [('corps', 'corps sans tête, bras, queue ni ailes', 'respiration'), ('tete', 'tête sans traits', 'hochement'),
                 ('expr_sourire', 'visage : sourire', 'défaut'), ('expr_parle', 'visage : parle', 'voix'),
                 ('expr_miam', 'visage : gueule grande ouverte qui croque (dents rondes)', 'croque les cartes du bon son (dragon_sons)'),
                 ('expr_hoquet', 'visage : hoquet, joues gonflées, petite bulle rose', 'hoquet S02'),
                 ('bras_repos', 'petit bras au repos', 'échange'), ('bras_salut', 'petit bras qui salue', 'salut'),
                 ('queue', 'queue seule (pivot à la base)', 'balancement ±10°'), ('ailes', 'petites ailes seules', 'battement')]
    elif slug == 'lumi':
        parts = KIT[:5] + [('ailes', 'ailes seules', 'battement rapide'), ('lumiere', 'halo lumineux jaune de l\'abdomen seul, alpha partiel', 'pulsation Flutter (opacité)')]
    elif slug == 'pincon':
        parts = [('corps', 'corps sans les pinces, yeux inclus dans les expressions', 'sautillement latéral'), ('expr_sourire', 'yeux et bouche : sourire', 'défaut'),
                 ('expr_parle', 'yeux et bouche : parle', 'voix'), ('expr_joie', 'yeux et bouche : joie', 'S08'),
                 ('pince_repos', 'pinces au repos', 'échange'), ('pince_clac', 'pinces ouvertes qui claquent', 'clac S08')]
    elif slug == 'etincelle':
        parts = [('corps', 'corps en étoile sans les deux bras-branches mobiles', 'scintillement, rotation légère'),
                 ('expr_sourire', 'visage au centre : sourire', 'défaut'), ('expr_parle', 'visage : parle', 'voix'), ('expr_joie', 'visage : joie', 'boutique'),
                 ('bras_repos', 'bras-branches au repos', 'échange'), ('bras_salut', 'bras-branche qui salue', 'salut')]
    elif slug == 'pompon':
        parts = [('corps', 'corps de nuage avec petits bras flous intégrés, sans visage', 'flottement, gonflement'),
                 ('expr_sourire', 'visage : sourire', 'défaut'), ('expr_chante', 'visage : chante, bouche en o', 'berceuse S16'),
                 ('expr_rire', 'visage : rire', 'S16 plan 5')]
    elif slug == 'virgule':
        parts = KIT + [('ailes', 'ailes transparentes seules', 'battement')]
    else:
        parts = KIT
    sp = SPECIAL.get(slug, {})
    anc = '0.500/0.900 pieds ou base au sol de la toile'
    for pn, pd, pa in parts:
        pd = sp.get(pn, pd)
        add('characters/pnj/%s/%s_tq_%s' % (slug, slug, pn), 'personnage',
            '%s (%s) de 3/4 vers la droite : %s, à sa place exacte sur la toile de pose' % (nom, adn, pd), size, ancre=anc,
            calques='calque du rig %s (toile %d×%d)' % (slug, size[0], size[1]), anim=pa, ecrans=ecr, poids=200, prio=prio, lot=lot,
            deps='references/%s_reference, references/poses/%s_tq_pose' % (slug, slug), fmt_int='WebP q90 avec alpha, rogné (canvasPos)')
    pose('references/poses/%s_tq_pose' % slug, 'Image de pose entière de %s de 3/4 vers la droite, pose neutre, sourire (%s)' % (nom, adn), size, lot, prio, 'references/%s_reference' % slug, 'calques %s_tq_*' % slug)

# Personnages des histoires seulement (pas de calques, P2)
for slug, d in [('noisette', 'Noisette l\'écureuil roux, grosse queue en panache'), ('flocon', 'la fée Flocon, robe bleu glacier, ailes givrées'),
                ('mila', 'Mila, petite fille joyeuse'), ('lou', 'Lou, petit garçon curieux'), ('lina', 'Lina, petite fille qui tient un ballon (h_04)'),
                ('toto', 'Toto, petit garçon espiègle'), ('tortue', 'la Tortue, carapace verte à motifs ronds, air paisible'),
                ('lutins', 'les lutins : trois petits lutins côte à côte, bonnets pointus colorés')]:
    add('characters/pnj/histoires/histoire_perso_' + slug, 'personnage', 'Personnage d\'histoire en une seule image (sans calques) : %s, de 3/4 vers la droite, sourire, en pied' % d, C,
        ancre='0.500/0.900 pieds au sol', calques='unique', anim='translation et petit rebond Flutter', ecrans='act:histoires, meca:story, histoire', poids=120, prio='P2', lot='lot_11',
        deps='references/kenza_reference', fmt_int='WebP q90 avec alpha, rogné')

# =========================================================================== DÉCORS
WORLD_LAYER_ANIM = {'far': 'parallaxe 0,15 (dérive ±8 px)', 'mid': 'parallaxe 0,3', 'near': 'parallaxe 0,5', 'bg': 'fixe'}
ZS_NEAR = ZS_PLAN


def world(monde, role, desc, lot, prio, ecr, fond='transparent', deps=None, mutu='', statut='creer'):
    id = 'worlds/%s/%s_%s' % (monde, monde, role)
    if deps is None:
        deps = 'references/compositions/%s_composition' % monde
    poids = 450 if fond == 'opaque' else 300
    add(id, 'decor', desc, L, fond=fond, zone=ZS_BG if fond == 'opaque' else ZS_PLAN,
        ancre='0.000/0.000 toile de conception 1536×1024 (canvasPos)', calques='plan %s de la scène %s (scene.json)' % (role, monde),
        anim=WORLD_LAYER_ANIM[role], ecrans=ecr, poids=poids, prio=prio, lot=lot, deps=deps, mutu=mutu, statut=statut,
        fmt_int=('WebP q85 opaque 1536×1024' if fond == 'opaque' else 'WebP q85 avec alpha, rogné (canvasPos)'))


# Ciel commun et carte
add('worlds/commun/ciel_royaume', 'decor', 'Ciel du royaume en plein cadre : dégradé de ciel clair du matin, nuages ronds, horizon bas de collines douces très lointaines ; aucun bâtiment ; sert de fond à tous les lieux extérieurs (thème princesses par défaut)', L, fond='opaque', zone=ZS_BG,
    ancre='0.000/0.000 plein cadre', calques='plan bg commun des scènes extérieures (themable)', anim='fixe ; nuages Flutter possibles', ecrans='accueil, monde:chateau_kenza, monde:jardin_lettres, monde:foret_sons, monde:gare_syllabes, monde:village_maths, monde:ile_tresors, monde:tour_zakaria, jeu, theme:princesses, S00, S01, S03, S06, S08', poids=450, prio='P0', lot='lot_01', deps='references/planche_decor_style',
    mutu='surchargé par themes/<t>/ambiance/<t>_ciel ; vignette du thème princesses dans la garde-robe', statut='remplacer', fmt_int='WebP q85 opaque 1536×1024')
add('worlds/commun/ciel_soir', 'decor', 'Ciel du soir doux en plein cadre : dégradé mauve et pêche, premières étoiles, lune ronde souriante sans visage effrayant, collines lointaines', L, fond='opaque', zone=ZS_BG,
    ancre='0.000/0.000 plein cadre', calques='plan bg (variante soir)', anim='étoiles qui s\'allument (Flutter)', ecrans='pause, accueil, S18', poids=450, prio='P1', lot='lot_05', deps='worlds/commun/ciel_royaume', fmt_int='WebP q85 opaque 1536×1024')
add('worlds/commun/premier_plan_royaume', 'decor', 'Premier plan d\'angle du thème princesses : touffes de roses, feuillage et petites fleurs dans les deux coins bas, centre vide et transparent', L, zone='coins bas seulement (≤ 380 px de large, ≤ 300 px de haut), tout le reste transparent',
    ancre='0.000/0.000 plein cadre', calques='plan fg (themable)', anim='parallaxe 0,7, léger balancement', ecrans='accueil, monde:chateau_kenza, monde:jardin_lettres, monde:gare_syllabes, monde:village_maths, monde:tour_zakaria, theme:princesses', poids=300, prio='P1', lot='lot_10',
    deps='worlds/commun/ciel_royaume', mutu='surchargé par themes/<t>/ambiance/<t>_premier_plan', fmt_int='WebP q85 avec alpha, rogné (canvasPos)')
for i, d in enumerate(['partie ouest : château de Kenza sur sa colline, jardin des lettres en fleurs, début du chemin',
                       'partie centrale : forêt enchantée des sons, gare des syllabes avec ses rails, académie de magie, bibliothèque, au centre la tour de Zakaria',
                       'partie est : village des mathématiques, grotte des énigmes dans la falaise, île aux trésors dans la mer, palais des récompenses'], 1):
    add('worlds/carte/carte_tile_%02d' % i, 'decor',
        'Tuile %d/3 de la carte du royaume vue de haut en perspective douce, %s ; terrain, chemins sinueux, rivière, collines ; les bâtiments ne sont que des emplacements plats (ils sont des calques séparés) ; raccord bord à bord exact avec la tuile voisine' % (i, d), L, fond='opaque',
        zone=ZS_BG + ' ; bords gauche et droit raccordés (64 px recopiés de la tuile précédente)', ancre='0.000/0.000 tuile n° %d de la bande horizontale' % i,
        calques='tuile de la scène carte (défilement horizontal)', anim='défilement horizontal, parallaxe 0,0 par rapport aux lieux', ecrans='accueil, S00, S09, S11, S16', poids=450, prio='P0', lot='lot_01',
        deps='references/planche_decor_style' + (', worlds/carte/carte_tile_%02d' % (i - 1) if i > 1 else ''), statut='remplacer',
        mutu='déclinaisons de thème P2 (themes/<t>/worlds/carte)', fmt_int='WebP q85 opaque 1536×1024')
add('worlds/carte/carte_nuages', 'decor', 'Nuages ronds et légers qui flottent au-dessus de la carte, répartis sur les bords haut et bas, centre dégagé', L, zone=ZS_PLAN, ancre='0.000/0.000 toile', calques='plan near de la carte', anim='parallaxe 1,2 au défilement, dérive lente', ecrans='accueil', poids=300, prio='P1', lot='lot_01', deps='worlds/carte/carte_tile_01', fmt_int='WebP q85 avec alpha, rogné')

LIEUX = {
    'chateau_kenza': ('Château de Kenza : château rose et lavande à tours rondes et toits pointus sur sa colline', 'castleSmall', 'remplacer'),
    'jardin_lettres': ('Jardin des lettres : arche de fleurs, parterres de grandes fleurs-lettres en boutons, cabane de jardinier', 'flower', 'remplacer'),
    'foret_sons': ('Forêt enchantée des sons : bosquet d\'arbres ronds, gros champignons chantants, notes de musique', 'tree', 'remplacer'),
    'gare_syllabes': ('Gare des syllabes : petite gare ronde avec horloge sans chiffres, quai et locomotive', '', 'creer'),
    'academie_ecriture': ('Académie de magie de l\'écriture : bâtisse à tourelle en forme d\'encrier, plume géante sur le toit', 'feather', 'remplacer'),
    'bibliotheque': ('Bibliothèque enchantée : bâtiment en forme de pile de livres colorés, fenêtre ronde lumineuse', 'book', 'remplacer'),
    'village_maths': ('Village des mathématiques : trois maisons rondes, étal de marché à auvent, pommier', 'shell', 'remplacer'),
    'grotte_enigmes': ('Grotte des énigmes : entrée de grotte arrondie dans un rocher violet, cristaux lumineux, lucioles', '', 'creer'),
    'ile_tresors': ('Île aux trésors : petite île de sable, palmier, coffre, vaguelettes autour', '', 'creer'),
    'palais_recompenses': ('Palais des récompenses : petit palais doré à coupole, rubans et étoile au sommet', '', 'creer'),
}
for monde, (d, old, st) in LIEUX.items():
    mutu = 'repère sur la carte, icône de lieu en mode liste, médaillon des fragments (S10)'
    ecr = 'accueil, S00, S09, S10, S11'
    if monde == 'chateau_kenza':
        mutu += ', remplace icons/props castleSmall (bouton Château, trophées, arrivée du labyrinthe, mot château)'
        ecr += ', chateau, trophees, act:labyrinthe, meca:maze, garde_robe'
    add('icons/lieux/lieu_' + monde, 'icone_lieu', 'Repère illustré de lieu, vu en 3/4 plongée légère comme sur une maquette : %s ; posé sur une petite pastille de terrain ronde' % d, C, zone=ZS_ICONE, ancre='0.500/0.900 base posée sur la carte',
        calques='calque posé sur une ancre de la carte', anim='scintillement séquentiel (S00), rebond au toucher, lueur des mondes à clé', ecrans=ecr, poids=60, prio='P0', lot='lot_01',
        deps='references/planche_icones_style, worlds/carte/carte_tile_01', mutu=mutu, statut=st, fmt_int='WebP q90 avec alpha, réduit 512×512')

# Tour de Zakaria : 5 états
TOUR = {
    't0': 'brume mauve enroulée autour de toute la tour, fenêtres éteintes, petites étoiles autour, bulle laiteuse visible au sommet',
    't1': 'la brume a quitté le bas de la tour, fleurs au pied, une fenêtre allumée, bulle translucide',
    't2': 'brume à mi-hauteur, lianes fleuries le long des murs, deux fenêtres allumées, bulle transparente à reflets arc-en-ciel',
    't3': 'il ne reste qu\'un petit nuage rond au sommet, drapeaux qui se lèvent, bulle très fine et irisée',
    't4': 'tour lumineuse sans brume, guirlandes de fanions et de lumières, toutes les fenêtres allumées, sommet ouvert',
}
for k, d in TOUR.items():
    add('worlds/tour_zakaria/tour_zakaria_' + k, 'narration', 'Tour de Zakaria, haute tour ronde de conte, état %s : %s ; même cadrage et même silhouette pour les 5 états' % (k.upper(), d), P, zone=M64 + ' ; même toile et même position de tour pour les 5 états',
        ancre='0.500/0.950 pied de la tour', calques='plan mid de la scène tour_zakaria et repère de la carte (échange d\'état)', anim='fondu enchaîné entre états, scintillement, brume qui tourne (calque brume)',
        ecrans='accueil, tour, monde:tour_zakaria, S00, S09, S11, S16', poids=200, prio='P0', lot='lot_01',
        deps='references/planche_decor_style' + ('' if k == 't0' else ', worlds/tour_zakaria/tour_zakaria_t0'), mutu='la même image sert sur la carte (réduite) et au pied de la tour', fmt_int='WebP q90 avec alpha, rogné')
add('worlds/tour_zakaria/tour_zakaria_brume', 'narration', 'Volute de brume mauve isolée, longue écharpe nuageuse douce et lumineuse, alpha partiel', C, ancre='0.500/0.500 centre', calques='calque d\'effet dupliqué 3 fois autour de la tour', anim='rotation lente et dérive ; recule à chaque clé (S11)', ecrans='accueil, tour, S00, S11, S12', poids=80, prio='P1', lot='lot_05', deps='worlds/tour_zakaria/tour_zakaria_t0', fmt_int='WebP q90 avec alpha partiel')

# Mondes : plans
EXT = {
    'chateau_kenza': ('lot_04', 'P1', 'chateau, onboarding, act:ordres_reine, monde:chateau_kenza, S00, S18',
                      {'far': 'Plan lointain du château de Kenza : collines vert tendre, bosquets ronds, petit lac lointain, vallée',
                       'near': 'Premier plan du château : allée pavée claire, bordures de fleurs, petits buissons ronds dans les coins, bas de l\'image ; centre bas dégagé pour les personnages'}),
    'jardin_lettres': ('lot_06', 'P1', 'monde:jardin_lettres, act:peche_lettres, act:coffres_secrets, act:memory_mots, jeu, S01',
                       {'far': 'Plan lointain du jardin des lettres : haies arrondies, arbres fruitiers ronds, serre de verre lointaine',
                        'mid': 'Plan médian du jardin : arche de roses, parterres de grandes fleurs (sans lettres dessinées), cabane de Monsieur Radis, petit étang à gauche',
                        'near': 'Premier plan du jardin : herbe, pierres plates, arrosoir posé, fleurs dans les coins bas ; centre bas dégagé'}),
    'foret_sons': ('lot_06', 'P1', 'monde:foret_sons, act:foret_rimes, act:dragon_sons, act:labyrinthe, act:memory_sonore, jeu, S02',
                   {'far': 'Plan lointain de la forêt des sons : troncs ronds et feuillages en boules dans une brume verte lumineuse, rayons doux',
                    'mid': 'Plan médian de la forêt : grands arbres arrondis, gros champignons à pois, arbre creux d\'où Pistache peut sortir, clairière centrale',
                    'near': 'Premier plan de la forêt : fougères, mousse, petits champignons, racines dans les coins bas ; centre bas dégagé'}),
    'gare_syllabes': ('lot_07', 'P1', 'monde:gare_syllabes, act:train_syllabes, act:bulles, act:mot_disparu, jeu, S03',
                      {'far': 'Plan lointain de la gare : collines, viaduc de pierre arrondi, nuages de fumée ronde lointains',
                       'mid': 'Plan médian de la gare : quai couvert à colonnes, horloge ronde sans chiffres ni aiguilles (Flutter les dessine), banc, lanternes, sans aucune inscription',
                       'near': 'Premier plan de la gare : bord du quai, valises rondes, bac de fleurs ; centre bas dégagé pour le train'}),
    'village_maths': ('lot_08', 'P1', 'monde:village_maths, act:panier_pommes, act:marchand, act:pont_calculs, act:escaliers, act:nombres_chateau, jeu, S06',
                      {'far': 'Plan lointain du village : collines, moulin à vent rond, vergers',
                       'mid': 'Plan médian du village : place pavée, trois maisons rondes à colombages colorés, puits, guirlande de lanternes éteintes (allumées par Flutter)',
                       'near': 'Premier plan du village : pavés, caisses de pommes, pots de fleurs dans les coins bas ; centre bas dégagé'}),
    'ile_tresors': ('lot_09', 'P1', 'monde:ile_tresors, act:chasse_tresor, jeu, S08',
                    {'far': 'Plan lointain de l\'île : mer turquoise jusqu\'à l\'horizon, petites îles lointaines, voilier',
                     'mid': 'Plan médian de l\'île : île de sable, palmiers, rochers ronds, gros coffre ouvert vide sur un rocher (les perles sont un calque séparé)',
                     'near': 'Premier plan de l\'île : sable doré, coquillages, étoile de mer, écume des vagues dans les coins bas ; centre bas dégagé'}),
    'tour_zakaria': ('lot_05', 'P1', 'tour, monde:tour_zakaria, act:mots_magiques, S00, S16',
                     {'far': 'Plan lointain du pied de la tour : collines mauves, bosquets ronds, étoiles pâles, ciel apaisé',
                      'near': 'Premier plan du pied de la tour : pelouse, petites fleurs et lucioles posées, chemin qui mène à la porte ; centre bas dégagé'}),
}
INT = {
    'academie_ecriture': ('lot_07', 'P1', 'monde:academie_ecriture, act:baguette_tracer, act:dictee_fee, act:atelier_lettres, act:puzzle_phrases, jeu, S04',
                          {'bg': 'Fond de l\'académie de magie de l\'écriture : grande salle ronde aux murs lilas, hautes fenêtres en arc, ciel étoilé doux derrière',
                           'mid': 'Plan médian de l\'académie : grands tableaux vierges (les lettres lumineuses sont dessinées par Flutter), pupitres ronds, plumes géantes dans un pot, étagère d\'encriers sans étiquettes',
                           'near': 'Premier plan de l\'académie : bord de pupitre, livres fermés sans titre, chandelier dans les coins bas'}),
    'bibliotheque': ('lot_08', 'P1', 'monde:bibliotheque, act:histoires, act:livre_phrases, act:chronologie, jeu, S05',
                     {'bg': 'Fond de la bibliothèque enchantée : salle haute aux boiseries chaudes, grande fenêtre ronde, lumière dorée',
                      'mid': 'Plan médian de la bibliothèque : étagères courbes pleines de livres aux dos sans titre, échelle roulante, perchoir de Plume',
                      'near': 'Premier plan de la bibliothèque : bureau de lecture, bougies, pile de livres dans les coins bas'}),
    'grotte_enigmes': ('lot_09', 'P1', 'monde:grotte_enigmes, act:puzzle_geo, act:jardin_suites, act:detective, jeu, S07',
                       {'bg': 'Fond de la grotte des énigmes : voûte violette douce (jamais noire), parois arrondies, lueurs lilas et bleues',
                        'mid': 'Plan médian de la grotte : grappes de cristaux éteints (allumés par Flutter), passage voûté, flaque brillante',
                        'near': 'Premier plan de la grotte : rochers ronds, petits cristaux et champignons lumineux dans les coins bas'}),
    'palais_recompenses': ('lot_03', 'P1', 'garde_robe, trophees, monde:palais_recompenses',
                           {'bg': 'Fond du palais des récompenses : grand hall doré et crème, colonnes, rideaux roses, coupole lumineuse',
                            'mid': 'Plan médian du palais : présentoirs, vitrines et portants vides (les objets sont posés par Flutter), miroir ovale sans reflet de personnage',
                            'near': 'Premier plan du palais : tapis rond, coussins, rubans dans les coins bas'}),
    'tour_zakaria_sommet': ('lot_05', 'P0', 'tour, act:mots_magiques, S00, S12, S13, S14, S15, S16',
                            {'bg': 'Fond du sommet de la tour : chambre ronde, grande fenêtre ouverte sur un ciel mauve étoilé, murs de pierre claire, tentures',
                             'mid': 'Plan médian du sommet : huit rebords de fenêtres vides (emplacements des objets magiques), coussins ronds, tapis étoilé, espace central libre pour la bulle',
                             'near': 'Premier plan du sommet : rideaux noués, guirlande de lumières, coussins dans les coins bas'}),
}
for monde, (lot, prio, ecr, layers) in EXT.items():
    derive = ', '.join('worlds/%s/%s_%s' % (monde, monde, r) for r in layers)
    if monde == 'chateau_kenza':
        derive += ', château en calques (chateau_*)'
    if monde == 'tour_zakaria':
        derive += ', tour_zakaria_t0'
    composition('references/compositions/%s_composition' % monde,
                'Composition entière de la scène %s (paysage 1536×1024) sur le ciel commun : %s' % (monde, ' / '.join(layers.values())), lot, prio, derive,
                deps='references/planche_decor_style, worlds/commun/ciel_royaume')
    for role, d in layers.items():
        world(monde, role, d + ' ; fond transparent (le ciel est le plan commun ciel_royaume)', lot, prio, ecr,
              mutu=('teinté par l\'ambiance du thème (voile secondary)' if role == 'far' else ('déclinaisons de thème P2 (themes/<t>/worlds/%s)' % monde if role == 'near' else '')))
for monde, (lot, prio, ecr, layers) in INT.items():
    derive = ', '.join('worlds/%s/%s_%s' % (monde, monde, r) for r in layers)
    composition('references/compositions/%s_composition' % monde, 'Composition entière de la scène intérieure %s (paysage 1536×1024) : %s' % (monde, ' / '.join(layers.values())), lot, prio, derive)
    for role, d in layers.items():
        world(monde, role, d, lot, prio, ecr, fond='opaque' if role == 'bg' else 'transparent',
              mutu='intérieur : le thème agit par la teinte, les particules et les props de thème, pas de surcharge' if role == 'bg' else '')
add('worlds/palais_recompenses/palais_recompenses_jardin_bg', 'decor', 'Jardin du palais en plein cadre, vu en légère plongée : grande pelouse douce et vide où l\'on plante, allées de gravier claires sur les bords, haie arrondie au fond, ciel en haut sur 20 %', L, fond='opaque', zone=ZS_BG + ' ; pelouse centrale uniforme (les objets sont posés par l\'enfant)',
    ancre='0.000/0.000 plein cadre (coordonnées 0..1 de GardenItem)', calques='fond de l\'écran Jardin', anim='fixe', ecrans='jardin', poids=450, prio='P1', lot='lot_03', deps='references/planche_decor_style', statut='remplacer', fmt_int='WebP q85 opaque 1536×1024')
# objets de progression des mondes
add('worlds/jardin_lettres/jardin_lettres_fleur_bouton', 'decor', 'Grande fleur-lettre fermée en bouton, tige et deux feuilles, pétales serrés de couleur unie (la lettre est ajoutée par Flutter)', C, ancre='0.500/0.950 pied de la tige', calques='objet de progression posé sur les ancres du jardin', anim='balancement ; fondu vers la fleur ouverte', ecrans='monde:jardin_lettres, S01', poids=60, prio='P1', lot='lot_06', deps='references/compositions/jardin_lettres_composition', mutu=GRIS, fmt_int='WebP q90 avec alpha, réduit 512×512')
add('worlds/jardin_lettres/jardin_lettres_fleur_ouverte', 'decor', 'Même fleur-lettre ouverte, grands pétales ronds épanouis, cœur clair vide au centre pour la lettre dessinée par Flutter ; même tige et même position que le bouton', C, ancre='0.500/0.950 pied de la tige', calques='état ouvert de la fleur-lettre', anim='éclosion (échelle), balancement', ecrans='monde:jardin_lettres, S01', poids=60, prio='P1', lot='lot_06', deps='worlds/jardin_lettres/jardin_lettres_fleur_bouton', mutu=GRIS, fmt_int='WebP q90 avec alpha, réduit 512×512')
add('worlds/grotte_enigmes/grotte_enigmes_cristal', 'decor', 'Grappe de trois cristaux ronds et facettés de couleur claire unie, sans lumière propre', C, ancre='0.500/0.950 base', calques='objet de progression posé sur les ancres de la grotte', anim='s\'allume (teinte + halo Flutter) quand un fragment est gagné', ecrans='monde:grotte_enigmes, S07', poids=60, prio='P1', lot='lot_09', deps='references/compositions/grotte_enigmes_composition', mutu=GRIS + ' : une seule grappe pour toutes les couleurs', fmt_int='WebP q90 avec alpha, réduit 512×512')
add('worlds/ile_tresors/ile_tresors_perles', 'decor', 'Tas de perles nacrées et de petites pierres précieuses rondes, à poser dans le coffre ouvert de l\'île', C, ancre='0.500/0.900 base du tas', calques='posé dans le coffre du plan mid', anim='révélé par paliers (masque Flutter) avec les révisions réussies', ecrans='monde:ile_tresors, S08', poids=60, prio='P1', lot='lot_09', deps='worlds/ile_tresors/ile_tresors_mid', fmt_int='WebP q90 avec alpha, réduit 512×512')

# =========================================================================== CHÂTEAU (calques)
CH_ECR = 'chateau, monde:chateau_kenza, accueil, S00, S18'
CH_DEPS = 'references/poses/chateau_pose'
pose('references/poses/chateau_pose', 'Image entière du château de Kenza entièrement restauré avec toutes ses décorations, sur sa colline, toile paysage 1536×1024, château centré dans la zone sûre', L, 'lot_04', 'P1', 'references/planche_decor_style', 'chateau_socle, chateau_ruine, 12 parties, 12 décorations')
add('worlds/chateau_kenza/chateau_socle', 'chateau', 'Colline herbeuse arrondie et douves d\'eau claire sur lesquelles repose le château, sans le château', L, zone=ZS_PLAN, ancre='0.000/0.000 toile du château (canvasPos)', calques='calque de base du château (castle.json)', anim='eau des douves (reflets Flutter)', ecrans=CH_ECR, poids=300, prio='P1', lot='lot_04', deps=CH_DEPS, statut='remplacer', fmt_int='WebP q85 avec alpha, rogné (canvasPos)')
add('worlds/chateau_kenza/chateau_ruine', 'chateau', 'Le château non restauré en une seule image, pâle et un peu abîmé mais jamais sinistre : murs et tours plus bas, pierres manquantes arrondies, échafaudage de bois, lierre doux ; même emprise que le château restauré pour être recouvert par les parties restaurées', L, zone=ZS_PLAN, ancre='0.000/0.000 toile du château (canvasPos)', calques='calque ruine, recouvert pièce par pièce par les 12 parties', anim='désaturation Flutter le matin (S00)', ecrans=CH_ECR, poids=300, prio='P1', lot='lot_04', deps=CH_DEPS, statut='remplacer', mutu='un seul calque ruine au lieu de 12 états « ruine » séparés', fmt_int='WebP q85 avec alpha, rogné (canvasPos)')
PARTS = [('porte', 'La grande porte : porte ronde en bois et arche de pierre claire'), ('mur_gauche', 'Le mur de gauche avec créneaux arrondis'), ('mur_droite', 'Le mur de droite avec créneaux arrondis'),
         ('tour_gauche', 'La tour de gauche ronde (sans toit)'), ('tour_droite', 'La tour de droite ronde (sans toit)'), ('donjon', 'Le donjon central (sans toit)'),
         ('toits', 'Les toits coniques colorés de toutes les tours, couleur unie'), ('fenetres', 'Les fenêtres lumineuses jaune doux de tout le château'),
         ('pont_levis', 'Le pont-levis en bois et ses chaînes dorées'), ('drapeaux', 'Les drapeaux unis (sans emblème) au sommet des toits'),
         ('fontaine', 'La fontaine du jardin devant le château'), ('arc_en_ciel', 'L\'arc-en-ciel au-dessus du château, alpha partiel')]
for i, (k, d) in enumerate(PARTS, 1):
    mutu = ''
    if k in ('toits', 'drapeaux'):
        mutu = GRIS + ' (palettes de thème CastlePalette)'
    add('worlds/chateau_kenza/chateau_partie_%02d_%s' % (i, k), 'chateau', 'Partie restaurée n° %d du château : %s, seule, exactement à sa place sur la toile du château' % (i, d), L, zone=ZS_PLAN,
        ancre='0.000/0.000 toile du château (canvasPos)', calques='partie %d/12 (castlePartLabels)' % i, anim='apparition avec rebond et étincelles quand la partie est gagnée' + (' ; ondulation des drapeaux' if k == 'drapeaux' else '') + (' ; jet d\'eau (fx)' if k == 'fontaine' else ''),
        ecrans=CH_ECR, poids=200, prio='P1', lot='lot_04', deps=CH_DEPS, mutu=mutu, statut='remplacer', fmt_int='WebP q85 avec alpha, rogné (canvasPos)')
DECOS = [('flags_hearts', 'Drapeaux cœurs : guirlande de fanions roses ornés de cœurs entre les tours'), ('flags_stars', 'Drapeaux étoiles : fanions bleus ornés d\'étoiles dorées'),
         ('lanterns', 'Lanternes rondes dorées suspendues le long des murs'), ('flower_boxes', 'Jardinières fleuries sous les fenêtres'),
         ('fountain', 'Fontaine décorative à vasques superposées sur la pelouse de droite'), ('rainbow', 'Petit arc-en-ciel décoratif qui part d\'un nuage à gauche'),
         ('fireworks', 'Bouquets de feu d\'artifice figés dans le ciel, étoiles colorées'), ('balloons', 'Grappe de ballons colorés attachée à la tour de droite'),
         ('garland', 'Guirlande de fleurs et rubans au-dessus de la grande porte'), ('topiary', 'Arbustes taillés en boules et en cœur de chaque côté de l\'allée'),
         ('statue_unicorn', 'Statue de licorne en pierre claire sur un socle rond'), ('pond_swans', 'Étang aux cygnes : petit étang rond avec deux cygnes blancs')]
for k, d in DECOS:
    add('items/decorations_chateau/' + k, 'chateau', 'Décoration du château « %s » (clé %s de castleDecorationKeys), seule, à sa place exacte sur la toile du château' % (d, k), L, zone=ZS_PLAN,
        ancre='0.000/0.000 toile du château (canvasPos)', calques='décoration posée sur le château', anim={'fireworks': 'éclats animés (fx) en plus de l\'image', 'flags_hearts': 'ondulation', 'flags_stars': 'ondulation', 'balloons': 'flottement', 'fountain': 'jet d\'eau (fx)', 'pond_swans': 'cygnes qui glissent'}.get(k, 'apparition avec étincelles'),
        ecrans='chateau, S16' if k == 'fireworks' else 'chateau', poids=150, prio='P1', lot='lot_04', deps=CH_DEPS, mutu='vignette de l\'étagère de décorations = ce calque rogné (remplace les Prop substituts)', statut='remplacer', fmt_int='WebP q85 avec alpha, rogné (canvasPos)')

# =========================================================================== ICÔNES D'ACTIVITÉS (28, toutes différentes)
ACT = [
    ('peche_lettres', 'lot_06', 'canne à pêche courbée dont le fil tient un poisson orange qui saute hors d\'une vaguelette', 'choice'),
    ('bulles', 'lot_07', 'trois bulles de savon irisées de tailles différentes qui montent, la plus grosse avec un reflet en étoile', 'choice'),
    ('train_syllabes', 'lot_07', 'petite locomotive ronde de 3/4 tirant un wagon, panache de fumée en nuages ronds', 'order'),
    ('memory_mots', 'lot_06', 'deux cartes à jouer inclinées : l\'une montre son dos à couronne, l\'autre une pomme rouge', 'pairs'),
    ('mot_disparu', 'lot_07', 'livre ouvert dont un petit nuage magique s\'échappe de la page de droite, laissant une ligne vide en pointillés', 'choice'),
    ('dragon_sons', 'lot_06', 'tête de Pistache le bébé dragon vert, gueule ronde ouverte qui croque une carte blanche', 'sort'),
    ('foret_rimes', 'lot_06', 'deux champignons jumeaux à chapeau rouge à pois qui chantent, deux notes de musique entre eux', 'choice'),
    ('labyrinthe', 'lot_06', 'chemin de pierres plates qui serpente entre des buissons jusqu\'à un petit drapeau', 'maze'),
    ('chasse_tresor', 'lot_09', 'parchemin de carte au trésor déroulé avec un chemin en pointillés qui mène à un petit coffre', 'choice'),
    ('coffres_secrets', 'lot_06', 'petit coffre en bois entrouvert d\'où sort une lumière dorée, une clé dans la serrure', 'choice'),
    ('mots_magiques', 'lot_05', 'cloche dorée qui tinte au centre d\'une spirale d\'étincelles violettes', 'choice'),
    ('baguette_tracer', 'lot_07', 'baguette magique à étoile qui laisse une traînée lumineuse ondulée en vague', 'trace'),
    ('dictee_fee', 'lot_07', 'petite aile de fée transparente à côté d\'une tuile vierge, trois arcs sonores qui sortent de l\'aile', 'order'),
    ('atelier_lettres', 'lot_07', 'trois tuiles de bois vierges de couleurs différentes empilées en désordre, petites étincelles', 'order'),
    ('puzzle_phrases', 'lot_07', 'deux pièces de puzzle allongées en forme d\'étiquettes qui s\'emboîtent', 'order'),
    ('livre_phrases', 'lot_08', 'gros livre fermé à couverture violette ornée d\'une étoile dorée, ruban marque-page rose', 'choice'),
    ('panier_pommes', 'lot_08', 'panier en osier débordant de pommes rouges et vertes', 'quantity'),
    ('marchand', 'lot_08', 'petit étal de marché à auvent rayé avec une bourse et trois pièces dorées devant', 'quantity'),
    ('escaliers', 'lot_08', 'escalier de cinq marches de couleurs différentes qui montent vers une étoile', 'order'),
    ('pont_calculs', 'lot_08', 'petit pont de planches arqué au-dessus d\'un ruisseau bleu', 'choice'),
    ('nombres_chateau', 'lot_04', 'tour de château ronde avec une bannière montrant cinq points disposés comme sur un dé', 'choice'),
    ('puzzle_geo', 'lot_09', 'triangle, cercle et carré colorés assemblés en petite maison', 'shapes'),
    ('jardin_suites', 'lot_09', 'rangée de fleurs alternées tulipe, marguerite, tulipe, marguerite dans un parterre', 'choice'),
    ('detective', 'lot_09', 'grande loupe au-dessus de petites empreintes de pattes en étoile', 'choice'),
    ('memory_sonore', 'lot_06', 'deux cartes à jouer : l\'une avec une clochette, l\'autre avec un petit haut-parleur et des ondes', 'pairs'),
    ('histoires', 'lot_08', 'livre ouvert d\'où surgit en relief un petit château avec des étoiles', 'story'),
    ('ordres_reine', 'lot_04', 'couronne de reine posée sur un coussin rouge, parchemin roulé scellé à côté', 'instructions'),
    ('chronologie', 'lot_08', 'trois petites cartes en éventail montrant une graine, une pousse puis une fleur, reliées par une flèche courbe', 'order'),
]
assert len(ACT) == 28 and len({a[0] for a in ACT}) == 28
for aid, _lot, d, meca in ACT:
    add('icons/activites/' + aid, 'icone_activite', 'Icône de l\'activité « %s » : %s ; objet seul, sans cadre, sans texte ni lettre ni chiffre, lisible à 54 pt' % (aid, d), C, zone=ZS_ICONE,
        ancre='0.500/0.500 centre', calques='unique', anim='rebond au toucher, lueur pulsée sur la carte de suggestion', ecrans='accueil, monde, act:%s, meca:%s, S10' % (aid, meca), poids=60, prio='P0', lot='lot_01',
        deps='references/planche_icones_style', statut='remplacer', mutu='remplace le champ icon (PropKind) partagé entre plusieurs activités', fmt_int='WebP q90 avec alpha, réduit 512×512')

# =========================================================================== NAVIGATION ET ONGLETS
NAV = [
    ('nav_maison', 'petite maison-château rose à porte ronde (bouton accueil de ChildTopBar)', 'P0', 'accueil, chateau, jardin, garde_robe, trophees', 'remplace Icons.home_rounded'),
    ('nav_fleche', 'grosse flèche ronde et douce pointant vers la droite (suivant) ; la flèche retour est la même image retournée par Flutter', 'P0', 'onboarding, act:histoires, meca:story, meca:maze', 'remplace arrow_forward, arrow_back et directions_walk (symétrie)'),
    ('nav_pause', 'deux barres verticales arrondies dans une goutte de lune', 'P0', 'jeu, pause', 'remplace Icons.pause_rounded'),
    ('nav_lecture', 'triangle de lecture arrondi avec une petite étoile', 'P0', 'accueil, jeu', 'remplace Icons.play_arrow_rounded'),
    ('nav_haut_parleur', 'haut-parleur rond avec trois ondes sonores (réécouter, carte sonore)', 'P0', 'jeu, meca:choice, meca:sort, meca:pairs, meca:order, act:memory_sonore', 'remplace Icons.volume_up_rounded et SpeakerIcon'),
    ('nav_micro', 'petit micro rond rose sur pied (reconnaissance vocale)', 'P1', 'jeu', 'remplace Icons.mic_rounded ; état écoute = pulsation Flutter'),
    ('nav_oreille', 'oreille ronde avec deux ondes (écouter la consigne)', 'P1', 'jeu, meca:story', 'remplace Icons.hearing_rounded'),
    ('nav_rejouer', 'flèche circulaire qui fait le tour d\'une étoile (rejouer)', 'P0', 'resultats', 'remplace Icons.replay_rounded'),
    ('nav_valider', 'coche ronde et épaisse dans un cercle vert doux (« C\'est celui-là »)', 'P0', 'meca:choice, meca:quantity, jeu', 'remplace Icons.check_circle_rounded'),
    ('nav_baguette_demo', 'baguette magique d\'où sortent trois étincelles (« Montre-moi »)', 'P1', 'act:baguette_tracer, meca:trace', 'remplace Icons.auto_fix_high_rounded'),
    ('nav_acheter', 'petit panier de boutique avec une étoile dorée', 'P1', 'garde_robe, chateau, jardin', 'remplace Icons.add_shopping_cart_rounded'),
    ('nav_imprimer', 'petite imprimante ronde d\'où sort une feuille ornée d\'un ruban (diplôme)', 'P2', 'trophees', 'remplace Icons.print_rounded'),
]
for nid, d, prio, ecr, mutu in NAV:
    add('icons/navigation/' + nid, 'icone_navigation', 'Pictogramme de bouton : %s ; dessiné en blanc crème avec contour et ombre propre, posé par Flutter sur le bouton rond teinté' % d, C, zone=ZS_ICONE,
        ancre='0.500/0.500 centre', calques='glyphe posé sur ui/boutons/bouton_rond', anim='enfoncement (échelle 0,92) par Flutter', ecrans=ecr, poids=40, prio=prio,
        lot='lot_12' if prio == 'P2' else 'lot_01', deps='references/planche_ui_style', mutu=mutu, statut='remplacer', fmt_int='WebP q90 avec alpha, réduit 512×512')
for oid, d, mutu in [('onglet_robe', 'petite robe de princesse sur un cintre', 'remplace Icons.checkroom_rounded ; teintée de la robe portée'),
                     ('onglet_coiffure', 'tête de petite fille de profil stylisée avec un chignon et un ruban', 'remplace Icons.face_retouching_natural_rounded'),
                     ('onglet_peau', 'petite main ouverte avec une palette de trois pastilles de teintes', 'remplace Icons.back_hand_rounded'),
                     ('onglet_cheveux', 'peigne arrondi et mèche bouclée', 'remplace Icons.brush_rounded ; teinté de la couleur de cheveux'),
                     ('onglet_luna_couleur', 'tête de licorne de profil avec une crinière en trois bandes de couleur', 'remplace le Prop de l\'onglet couleurs de Luna')]:
    add('icons/navigation/' + oid, 'icone_navigation', 'Icône d\'onglet de la garde-robe : %s ; couleurs pleines, sans texte' % d, C, zone=ZS_ICONE, ancre='0.500/0.500 centre', calques='unique',
        anim='rebond à la sélection', ecrans='garde_robe, onboarding', poids=40, prio='P1', lot='lot_02', deps='references/planche_icones_style', mutu=mutu + ' ; onglets couronnes, baguettes, accessoires et thème réutilisent kenza_couronne_diademe, kenza_baguette_etoile, luna_acc_noeud et lieu_chateau_kenza', statut='remplacer', fmt_int='WebP q90 avec alpha, réduit 512×512')

# =========================================================================== OBJETS (PropKind, icons/props)
PROPS = [
    ('star', 'étoile dorée à cinq branches arrondies, reflet brillant', 'P0', 'lot_01', 'accueil, jeu, resultats, trophees, garde_robe, meca:pairs, meca:sort, meca:shapes, act:nombres_chateau, act:ordres_reine, meca:instructions', 'StarCounter, étoiles des résultats (vide = même image grisée par Flutter), dos de carte'),
    ('heart', 'cœur rose bombé avec reflet', 'P1', 'lot_02', 'act:ordres_reine, jardin, meca:instructions, act:nombres_chateau', 'objet du jardin jar_coeur'),
    ('flower', 'fleur à cinq pétales roses, cœur jaune, tige et deux feuilles', 'P1', 'lot_02', 'jardin, act:jardin_suites, act:ordres_reine, meca:instructions', 'objet du jardin jar_fleur'),
    ('apple', 'pomme rouge ronde avec une feuille', 'P1', 'lot_02', 'act:panier_pommes, meca:quantity, act:ordres_reine, act:nombres_chateau', ''),
    ('basket', 'panier en osier vide à anse', 'P1', 'lot_02', 'act:panier_pommes, act:dragon_sons, meca:sort, meca:quantity', 'bac « autre son » du dragon'),
    ('coin', 'pièce ronde épaisse à bord crénelé, une étoile en relief au centre, sans chiffre', 'P1', 'lot_02', 'act:marchand, meca:quantity', 'une seule pièce pour coin1, coin2 et coin5 : teinte bronze, argent ou or et taille par Flutter, valeur écrite par Flutter (au lieu de 3 images)'),
    ('fish', 'poisson rond aux grandes nageoires, couleur unie claire sans motif', 'P1', 'lot_02', 'act:peche_lettres, meca:choice, act:ordres_reine', 'un seul poisson recoloré par Flutter (niveaux de gris) pour toutes les cartes de la pêche, au lieu de 4 poissons'),
    ('bubble', 'bulle de savon irisée transparente avec deux reflets, alpha partiel', 'P1', 'lot_02', 'act:bulles, meca:choice', 'sert directement de bulle porteuse dans « Les bulles magiques » (la syllabe est dessinée par Flutter)'),
    ('wagon', 'wagon de train ouvert de 3/4, caisse unie claire sans inscription, roues rouges', 'P1', 'lot_02', 'act:train_syllabes, meca:order', 'un seul wagon recoloré par Flutter (palette _wagonColors), syllabe dessinée par Flutter'),
    ('locomotive', 'locomotive ronde de 3/4 avec cheminée, cabine et roues, sans inscription', 'P1', 'lot_02', 'act:train_syllabes, meca:order', 'sert aussi dans le jeu (pas de locomotive séparée)'),
    ('chest_closed', 'coffre en bois cerclé d\'or fermé, serrure en cœur', 'P1', 'lot_02', 'act:coffres_secrets, act:chasse_tresor, act:ordres_reine, meca:choice, meca:instructions', 'état fermé du coffre des coffres secrets'),
    ('chest_open', 'même coffre ouvert, couvercle relevé, lumière dorée qui sort', 'P1', 'lot_02', 'act:coffres_secrets, meca:choice', 'état ouvert (image distincte) ; sert aussi au mot « trésor »'),
    ('key', 'clé de cristal translucide à anneau en étoile, couleur claire unie', 'P1', 'lot_02', 'act:ordres_reine, meca:instructions, act:atelier_lettres, S11, S16, tour', 'est aussi la clé de cristal de l\'histoire : une seule clé teintée par Flutter selon le monde (au lieu de 8 clés)'),
    ('tree', 'arbre rond au feuillage en boule et tronc court', 'P1', 'lot_02', 'jardin, act:foret_rimes, meca:choice', 'objet du jardin jar_arbre'),
    ('mushroom', 'champignon à chapeau rouge à pois blancs', 'P1', 'lot_02', 'jardin, act:ordres_reine, meca:instructions, meca:story', 'objet du jardin jar_champignon'),
    ('moon', 'croissant de lune doré et doux', 'P1', 'lot_02', 'act:ordres_reine, meca:instructions', ''),
    ('sun', 'soleil rond à rayons arrondis, sans visage', 'P1', 'lot_02', 'act:ordres_reine, meca:instructions', ''),
    ('cloud', 'nuage blanc rond et moelleux', 'P1', 'lot_02', 'act:ordres_reine, meca:instructions, meca:story', ''),
    ('butterfly', 'papillon aux ailes rondes roses et lavande', 'P1', 'lot_02', 'jardin, act:ordres_reine, meca:instructions, meca:story, S01', 'objet du jardin jar_papillon ; papillon d\'ambiance animé par Flutter'),
    ('shell', 'coquillage Saint-Jacques nacré rose', 'P1', 'lot_02', 'jardin, act:ordres_reine, meca:instructions, meca:story', 'objet du jardin jar_coquillage'),
    ('snowflake', 'flocon de neige à six branches arrondies, bleu glacier', 'P1', 'lot_02', 'act:ordres_reine, meca:instructions, meca:story', ''),
    ('candy', 'bonbon rond emballé dans un papier torsadé rose et blanc', 'P1', 'lot_02', 'act:ordres_reine, meca:instructions, meca:story', ''),
    ('map_pin', 'épingle de carte ronde rouge à tête brillante', 'P1', 'lot_02', 'act:chasse_tresor, meca:choice', 'PropKind.mapPin'),
    ('lock', 'cadenas doré arrondi en forme de cœur, fermé', 'P1', 'lot_02', 'accueil, garde_robe, parents_porte', 'PropKind.lock ; sert aussi de bouton cadenas des parents (remplace Icons.lock_rounded)'),
    ('gift', 'paquet cadeau carré avec gros nœud', 'P1', 'lot_02', 'act:marchand, meca:quantity, garde_robe', 'article du comptoir du marchand'),
    ('bridge_plank', 'planche de bois clair arrondie avec deux clous dorés', 'P1', 'lot_02', 'act:pont_calculs, meca:choice', 'PropKind.bridgePlank ; sert de planche choisie dans le jeu'),
    ('stair_step', 'marche en pierre claire arrondie, couleur unie', 'P1', 'lot_02', 'act:escaliers, meca:order', 'PropKind.stairStep ; une seule marche recolorée par Flutter'),
    ('magnifier', 'loupe ronde à manche de bois et verre brillant', 'P1', 'lot_02', 'jeu, act:detective, meca:choice, trophees', 'sert aussi de bouton Indice'),
    ('book', 'livre fermé à couverture bleue unie, sans titre', 'P1', 'lot_02', 'trophees, meca:story, act:histoires', ''),
    ('feather', 'plume d\'oie blanche à pointe dorée', 'P1', 'lot_02', 'trophees, meca:story', ''),
    ('egg', 'œuf crème tacheté posé droit', 'P1', 'lot_02', 'act:ordres_reine, act:nombres_chateau, meca:instructions', ''),
    ('leaf', 'feuille verte arrondie avec nervure', 'P1', 'lot_02', 'act:jardin_suites, act:nombres_chateau', ''),
    ('door', 'porte ronde en bois avec poignée dorée, dans son encadrement', 'P1', 'lot_02', 'meca:story, act:histoires', ''),
    ('bell', 'clochette dorée avec un ruban rose', 'P1', 'lot_02', 'act:mots_magiques, act:memory_sonore, jardin, meca:choice, meca:pairs, meca:instructions', 'objet du jardin jar_cloche ; cloche des mots magiques'),
    ('lantern', 'lanterne ronde dorée à vitres jaune doux', 'P1', 'lot_02', 'jardin, monde:village_maths, meca:story', 'objet du jardin jar_lanterne ; allumée = halo Flutter'),
]
assert len(PROPS) == 35
for pid, d, prio, lot, ecr, mutu in PROPS:
    m = mutu
    if pid in ('fish', 'wagon', 'stair_step', 'key') and 'gris' not in mutu:
        m = 'livré en couleur unie sans motif, recoloré par Flutter à partir d\'une version en niveaux de gris ; ' + mutu
    add('icons/props/' + pid, 'objet', 'Objet « %s » : %s ; seul, centré, vu de face légèrement en 3/4, sans texte' % (pid, d), C, zone=ZS_ICONE,
        ancre='0.500/0.900 base posée' if pid in ('tree', 'mushroom', 'flower', 'lantern', 'door', 'basket', 'chest_closed', 'chest_open', 'locomotive', 'wagon') else '0.500/0.500 centre',
        calques='unique (Prop(kind:) du registre)', anim=FLUTTER_ETATS if 'meca:' in ecr else 'rebond, scintillement par Flutter', ecrans=ecr, poids=60, prio=prio, lot=lot,
        deps='references/planche_objets_style' if lot != 'lot_01' else 'references/planche_icones_style', mutu=m, statut='remplacer', fmt_int='WebP q90 avec alpha, réduit 512×512')

# =========================================================================== MINI-JEUX (objets propres, fonds partiels)
MJ = [
    ('games/peche_lettres/peche_lettres_etang', 'Surface d\'étang vue depuis la berge en bas de l\'image : eau bleu-vert calme, nénuphars, roseaux sur les côtés, reflets ; haut de l\'image transparent (le décor du jardin reste visible)', L, 'zone basse 1536×600 ; centre dégagé pour 4 poissons-cartes', '0.000/0.000 toile de conception', 'reflets et vaguelettes (Flutter)', 'act:peche_lettres, meca:choice', 'P1', 'lot_06', 300, 'references/compositions/jardin_lettres_composition', ''),
    ('games/peche_lettres/peche_lettres_canne', 'Canne à pêche en bambou clair avec moulinet doré, tenue en diagonale, sans fil (le fil et l\'hameçon sont dessinés par Flutter)', C, M64, '0.200/0.850 poignée (main de Kenza, bras_d_tenir)', 'suit la main ; ferrage (rotation)', 'act:peche_lettres', 'P1', 'lot_06', 60, 'references/kenza_reference', 'accessoire tenu par kenza_tq_bras_d_tenir'),
    ('games/commun/carte_dos', 'Dos de carte de memory : carte arrondie violet doux, cadre doré, couronne au centre et deux petites étoiles dans les coins', C, M64 + ' ; carte en portrait 3:4 centrée', '0.500/0.500 centre', 'retournement 3D (Matrix4) par Flutter', 'act:memory_mots, act:memory_sonore, meca:pairs', 'P1', 'lot_06', 60, 'references/planche_ui_style', 'la face est ui/cadres/cadre_carte'),
    ('games/foret_rimes/foret_rimes_champignon', 'Gros champignon chantant au chapeau rond uni sans pois, petite bouche ronde qui chante sous le chapeau, porte la carte du mot', C, M64, '0.500/0.950 pied', FLUTTER_ETATS + ' ; chante (échelle) au toucher', 'act:foret_rimes, meca:choice, monde:foret_sons, S02', 'P1', 'lot_06', 60, 'references/compositions/foret_sons_composition', GRIS + ' : un seul champignon pour toutes les cartes et pour la progression de la forêt'),
    ('games/labyrinthe/labyrinthe_pierre', 'Pierre de gué plate et ronde, dessus clair uni où Flutter écrit le mot ou pose l\'image', C, M64, '0.500/0.600 centre du dessus', FLUTTER_ETATS + ' ; pierre visitée teintée par Flutter', 'act:labyrinthe, meca:maze', 'P1', 'lot_06', 60, 'references/compositions/foret_sons_composition', 'une seule pierre répétée sur toute la grille'),
    ('games/labyrinthe/labyrinthe_eau', 'Nappe d\'eau de ruisseau vue de haut, bleu clair, reflets ronds, bords de mousse sur le pourtour', L, 'plein cadre utile, bords de mousse dans 64 px', '0.000/0.000 toile de conception', 'reflets (Flutter)', 'act:labyrinthe, meca:maze', 'P1', 'lot_06', 300, 'references/compositions/foret_sons_composition', 'arrivée = icons/lieux/lieu_chateau_kenza ; jeton = rig Luna'),
    ('games/train_syllabes/train_syllabes_rails', 'Voie ferrée vue de profil : rails dorés et traverses de bois sur un lit de gravier, en bande horizontale au milieu de la toile, raccord parfait entre bord gauche et bord droit', L, 'bande de 1536×200 centrée verticalement, raccord horizontal sans marge', '0.000/0.500 bande répétée', 'défilement au départ du train', 'act:train_syllabes, meca:order, monde:gare_syllabes', 'P1', 'lot_07', 150, 'references/compositions/gare_syllabes_composition', 'répétée horizontalement par Flutter'),
    ('games/commun/livre_ouvert', 'Grand livre ouvert vu de face légèrement en plongée, deux pages crème vierges, reliure, signet ruban, couverture violette visible sur les bords', L, M64 + ' ; pages vierges (le texte et l\'illustration sont placés par Flutter)', '0.500/0.500 centre', 'tourne-page (Flutter)', 'act:mot_disparu, act:livre_phrases, act:histoires, act:chronologie, meca:story, meca:choice', 'P1', 'lot_08', 300, 'references/planche_ui_style', 'remplace les habillages nominaux book et story (E4)'),
    ('games/commun/page_cahier', 'Feuille de cahier crème légèrement texturée, coins arrondis, sans lignes (les lignes d\'écriture sont tracées par Flutter)', L, ZS_9, '0.500/0.500 centre', 'aucune', 'act:baguette_tracer, act:dictee_fee, act:atelier_lettres, act:puzzle_phrases, meca:trace, meca:order', 'P1', 'lot_07', 150, 'references/planche_ui_style', 'support commun du tracé et des lettres mobiles'),
    ('games/commun/tuile_lettre', 'Tuile carrée en bois clair arrondie, bord doré, dessus uni vide (la lettre est dessinée par Flutter)', C, ZS_9, '0.500/0.500 centre', FLUTTER_ETATS + ' ; soulèvement (échelle 1,1)', 'act:dictee_fee, act:atelier_lettres, meca:order', 'P1', 'lot_07', 30, 'references/planche_ui_style', GRIS),
    ('games/commun/etiquette_mot', 'Étiquette allongée en papier épais à bouts arrondis, uni crème (le mot est écrit par Flutter)', C, ZS_9, '0.500/0.500 centre', FLUTTER_ETATS, 'act:puzzle_phrases, act:chronologie, meca:order', 'P1', 'lot_07', 30, 'references/planche_ui_style', GRIS),
    ('games/commun/case_vide', 'Emplacement vide en creux, bord en pointillés arrondis doré pâle, intérieur translucide', C, ZS_9, '0.500/0.500 centre', 'lueur quand une pièce survole (Flutter)', 'act:train_syllabes, act:dictee_fee, act:atelier_lettres, act:chronologie, act:escaliers, meca:order', 'P1', 'lot_07', 30, 'references/planche_ui_style', ''),
    ('games/panier_pommes/panier_pommes_pommier', 'Pommier rond et généreux au feuillage vert, sans pommes (les pommes sont posées par Flutter)', C, M64, '0.500/0.950 pied du tronc', 'secousse si erreur (Flutter)', 'act:panier_pommes, meca:quantity', 'P1', 'lot_08', 60, 'references/compositions/village_maths_composition', 'remplace l\'arbre translucide'),
    ('games/marchand/marchand_etal', 'Étal de marché en bois à auvent rayé rose et crème, comptoir vide devant (Madame Pomme se place derrière)', L, M64, '0.500/0.950 pied du comptoir', 'auvent qui ondule (Flutter)', 'act:marchand, meca:quantity, monde:village_maths, S06', 'P1', 'lot_08', 200, 'references/compositions/village_maths_composition', 'sert aussi de visuel de progression du village (étals qui se remplissent)'),
    ('games/pont_calculs/pont_calculs_riviere', 'Rivière vue de profil avec deux berges et un pont de bois inachevé au milieu : un trou où manque une planche', L, 'bande basse 1536×500 ; trou du pont dans la zone sûre', '0.000/0.000 toile de conception', 'la planche choisie vient boucher le trou (Flutter)', 'act:pont_calculs, meca:choice', 'P1', 'lot_08', 300, 'references/compositions/village_maths_composition', 'planche = icons/props/bridge_plank'),
    ('games/puzzle_geo/puzzle_geo_plateau', 'Plateau de pierre claire gravé aux bords arrondis, comme une tablette magique, centre uni (les silhouettes de formes sont tracées par Flutter)', L, ZS_9, '0.500/0.500 centre', 'aucune', 'act:puzzle_geo, meca:shapes', 'P1', 'lot_09', 150, 'references/compositions/grotte_enigmes_composition', 'les 10 formes restent vectorielles (shapes.dart, conservé)'),
    ('games/jardin_suites/jardin_suites_parterre', 'Parterre de terre allongé bordé de petites pierres, vide, vu de face (les éléments de la suite sont posés par Flutter)', L, 'bande 1536×300 centrée', '0.500/0.500 centre', 'aucune', 'act:jardin_suites, meca:choice', 'P1', 'lot_09', 150, 'references/compositions/grotte_enigmes_composition', ''),
    ('games/chasse_tresor/chasse_tresor_carte', 'Grand parchemin de carte au trésor déroulé, bords roulés, petite île, palmiers et vagues dessinés, sans aucune écriture ni croix', L, ZS_9, '0.500/0.500 centre', 'apparition déroulée (Flutter)', 'act:chasse_tresor, meca:choice, monde:ile_tresors', 'P1', 'lot_09', 300, 'references/compositions/ile_tresors_composition', 'épingle = icons/props/map_pin'),
    ('games/ordres_reine/ordres_reine_tapis', 'Grand tapis royal rouge et or vu de haut, franges, motif sobre en bordure seulement, centre uni (la grille d\'objets est posée par Flutter)', L, ZS_9, '0.500/0.500 centre', 'aucune', 'act:ordres_reine, meca:instructions', 'P1', 'lot_04', 300, 'references/compositions/chateau_kenza_composition', 'les 16 objets sont icons/props ; la Reine (P2) se place à côté'),
]
for (id, d, size, zone, anc, anim, ecr, prio, lot, poids, deps, mutu) in MJ:
    add(id, 'mini_jeu', d, size, zone=zone, ancre=anc, calques='unique', anim=anim, ecrans=ecr, poids=poids, prio=prio, lot=lot, deps=deps, mutu=mutu,
        statut='creer', fmt_int='WebP q90 avec alpha' + (', réduit 384×384, 9-slice' if poids == 30 else (', réduit 512×512' if size == C and poids <= 60 else (', 9-slice' if '9-slice' in zone else ''))))

# =========================================================================== UI
UI = [
    ('ui/cadres/cadre_carte', 'Carte de choix arrondie blanche crème, bord épais coloré uni et léger volume, centre uni', C, ZS_9, 'cadres 9-slice teintés (theme.secondary)', 'meca:choice, meca:pairs, meca:order, meca:sort, jeu', 'P0', 30, 'remplace ChoiceCard (BoxDecoration) ; face des cartes de memory', 'slice 96/96/96/96'),
    ('ui/cadres/cadre_panneau', 'Panneau d\'information arrondi crème avec liseré doré fin et léger relief', C, ZS_9, 'cadre 9-slice teinté', 'accueil, chateau, jardin, garde_robe, trophees, onboarding', 'P0', 30, 'carte de suggestion, carte d\'info du château, cartes de lieux en mode liste', 'slice 96/96/96/96'),
    ('ui/cadres/cadre_medaillon', 'Médaillon rond doré à perles, centre vide transparent (avatar ou tête de Luna composés par Flutter)', C, M64 + ' ; centre transparent de 70 % du diamètre', 'cadre posé sur l\'avatar', 'accueil, jeu, S01, S15', 'P0', 30, 'médaillon avatar de l\'accueil, tête de Luna dans la consigne, gardien en médaillon', ''),
    ('ui/cadres/cadre_fenetre_recompense', 'Grande fenêtre de récompense en parchemin crème bordé d\'or, ruban en haut sans texte, petites étoiles aux coins', C, ZS_9, 'fenêtre 9-slice', 'resultats, S10, trophees', 'P0', 60, 'écran « Bravo » des résultats, nouveau trophée', 'slice 128/128/128/128'),
    ('ui/cadres/ruban_titre', 'Ruban de titre horizontal rose à bouts fourchus, uni au centre (le titre est écrit par Flutter)', C, ZS_9 + ' ; étirement horizontal seulement', 'ruban 3-slice horizontal teinté', 'chateau, jardin, garde_robe, trophees, resultats', 'P1', 30, 'ChildTopBar', 'slice 0/160/0/160'),
    ('ui/cadres/etiquette_prix', 'Petite étiquette de prix arrondie avec un œillet et une ficelle, unie (prix et étoile ajoutés par Flutter)', C, ZS_9, 'cadre 9-slice teinté', 'garde_robe, chateau, jardin', 'P1', 30, 'PriceTag', ''),
    ('ui/bulles/bulle_parole', 'Bulle de parole ronde blanche à bord doux, sans pointe (la pointe est un calque séparé)', C, ZS_9, 'cadre 9-slice', 'accueil, jeu, onboarding, S01, S09', 'P0', 30, 'SpeechBubble de Luna', 'slice 128/128/128/128'),
    ('ui/bulles/bulle_parole_pointe', 'Pointe de bulle de parole seule, courbée vers le bas à gauche, même couleur et même bord que la bulle', C, M64, 'pointe accolée à la bulle', 'accueil, jeu, onboarding', 'P0', 20, 'retournée par Flutter pour l\'autre côté (symétrie)', ''),
    ('ui/bulles/bulle_pensee', 'Bulle de pensée en nuage blanc avec deux petits ronds qui descendent', C, M64, 'calque d\'effet', 'jeu, accueil, S13', 'P1', 30, 'humeur thinking de Luna ; bulle de rêve de Zakaria (S13, teintée)', ''),
    ('ui/boutons/bouton_rond', 'Bouton rond bombé de couleur unie claire, reflet en haut à gauche, liseré plus foncé', C, M64, 'base de RoundIconButton (≥ 64 pt)', 'accueil, jeu, resultats, garde_robe, chateau, jardin, trophees, onboarding', 'P0', 30, GRIS + ' (couleurs du thème) ; glyphes icons/navigation posés dessus', ''),
    ('ui/boutons/bouton_pilule', 'Bouton en pilule bombé de couleur unie, reflet en haut', C, ZS_9 + ' ; étirement horizontal', 'base de PillButton', 'resultats, jeu, onboarding, garde_robe', 'P0', 30, GRIS, 'slice 0/200/0/200'),
    ('ui/barres/barre_fond', 'Rail de barre de progression arrondi en creux, crème avec liseré', C, ZS_9 + ' ; étirement horizontal', 'barre 3-slice', 'jeu, trophees, chateau', 'P1', 20, '', 'slice 0/160/0/160'),
    ('ui/barres/barre_remplissage', 'Remplissage de barre de progression arrondi, couleur unie avec reflet', C, ZS_9 + ' ; étirement horizontal', 'remplissage 3-slice teinté', 'jeu, trophees, chateau', 'P1', 20, GRIS, 'slice 0/160/0/160'),
    ('ui/barres/pastille_progression', 'Petite pastille ronde bombée unie (points de progression de 18 px)', C, M64, 'pastille', 'jeu', 'P1', 10, GRIS + ' : faite / en cours / à venir par teinte et taille', ''),
    ('ui/progression/medaillon_fragments', 'Médaillon rond doré avec trois emplacements en forme d\'éclats de cristal vides autour d\'un centre vide (l\'icône du monde est posée par Flutter)', C, M64, 'médaillon + fragments posés par Flutter', 'resultats, S10, S11, tour, parents', 'P1', 60, 'les éclats sont story/narration/fragment_sort', ''),
    ('ui/progression/rayons_lumiere', 'Rayons de lumière dorés doux qui partent du centre en éventail circulaire, alpha partiel', C, 'centré, bords fondus dans 64 px', 'effet derrière la récompense', 'resultats, S10, S11, S15, trophees', 'P1', 60, 'tourne lentement (Flutter)', ''),
    ('ui/progression/badge_diplome', 'Rosette de diplôme à rubans, centre rond uni vide (le son maîtrisé est écrit par Flutter)', C, M64, 'badge', 'trophees', 'P1', 60, 'diplômes de sons dip_gpc.* et du château', ''),
]
for (id, d, size, zone, cal, ecr, prio, poids, mutu, sl) in UI:
    lot = 'lot_01' if prio == 'P0' else ('lot_05' if 'medaillon_fragments' in id else ('lot_02' if 'badge' in id else 'lot_01'))
    fi = 'WebP q90 avec alpha, réduit 384×384' + (', 9-slice ' + sl if sl else '')
    add(id, 'ui', d + ' ; aucun texte', size, zone=zone, ancre='0.500/0.500 centre', calques=cal,
        anim='enfoncement, apparition élastique (Flutter)' if 'bouton' in id else ('rotation lente' if 'rayons' in id else 'apparition (Flutter)'),
        ecrans=ecr, poids=poids, prio=prio, lot=lot, deps='references/planche_ui_style', mutu=mutu, statut='remplacer' if prio == 'P0' else 'creer', fmt_int=fi)
add('ui/fx/fx_commun', 'fx', 'Planche de 16 petits sprites d\'effets en grille 4×4 régulière (cases de 256 px, sujet centré dans chaque case, 32 px vides autour) : étincelle à 4 branches, étoile, cœur, 3 confettis (rond, rectangle, spirale), bulle de savon, note de musique, goutte d\'eau, bouffée de fumée ronde, étoile zzz, halo doux, éclat de cristal, pétale, feuille, paillette', C,
    zone='grille 4×4 de cases de 256 px, rien ne déborde d\'une case', ancre='0.500/0.500 centre de chaque case', calques='planche de sprites (Canvas.drawAtlas)', anim='particules Flutter (≤ 60 à l\'écran), désactivées en animations réduites',
    ecrans='jeu, resultats, accueil, S00, S02, S03, S04, S10, S11, S12, S13, S14, S16, theme:princesses', poids=160, prio='P0', lot='lot_01', deps='references/planche_ui_style', statut='creer', fmt_int='WebP q90 avec alpha, planche réduite 512×512 (16 sprites 128 px)')
add('ui/fx/particules_royaume', 'fx', 'Planche de particules du thème princesses en grille 4×4 (cases de 256 px) : pétales de rose, petits cœurs, paillettes dorées, rubans', C, zone='grille 4×4 de cases de 256 px', ancre='0.500/0.500 centre de chaque case', calques='planche de sprites du thème',
    anim='pluie douce de particules (Flutter)', ecrans='accueil, monde, theme:princesses', poids=160, prio='P1', lot='lot_10', deps='ui/fx/fx_commun', mutu='surchargée par themes/<t>/ambiance/<t>_particules', fmt_int='WebP q90 avec alpha, planche réduite 512×512')

# =========================================================================== RÉCOMPENSES (trophées)
TROPHEES = [
    ('first_game', 'Première aventure', 'une étoile filante dorée'), ('ten_games', 'Exploratrice', 'un petit sac à dos d\'exploratrice et une boussole'),
    ('fifty_games', 'Grande exploratrice', 'une coupe dorée surmontée d\'une couronne et de trois étoiles'), ('persevere', 'Persévérance', 'une petite pousse qui fleurit sous un nuage d\'où sort un soleil'),
    ('first_story', 'Amie des histoires', 'un livre ouvert avec un cœur'), ('five_stories', 'Bibliothécaire', 'une pile de cinq livres de couleurs différentes avec des lunettes rondes posées dessus'),
    ('tracer', 'Baguette agile', 'une baguette qui trace une boucle d\'étincelles'), ('reader', 'Lectrice', 'une grande loupe posée sur un livre ouvert'),
    ('counter', 'Reine des nombres', 'un petit boulier coloré coiffé d\'une couronne'), ('sounds5', 'Oreille de fée', 'une oreille pointue de fée avec une note de musique'),
    ('sounds15', 'Magicienne des sons', 'une baguette entourée d\'une spirale de notes de musique'), ('castle_half', 'Château à moitié restauré', 'un château dont la moitié gauche est colorée et la moitié droite encore pâle'),
    ('castle_full', 'Château restauré', 'un château complet avec drapeaux et arc-en-ciel'), ('decorator', 'Décoratrice', 'une guirlande de lanternes et de fanions'),
    ('gardener', 'Jardinière', 'un pot de fleurs avec trois fleurs et une petite pelle'), ('quest', 'Quête accomplie', 'un parchemin roulé et une clé'),
    ('writer', 'Petite plume', 'une plume d\'oie et un encrier rond'), ('reveil_zakaria', 'Réveil de Zakaria (nouveau, après S16)', 'une bulle de cristal qui éclate en bulles de savon autour d\'une petite couronne de prince'),
]
for tid, lab, d in TROPHEES:
    prio, lot = ('P2', 'lot_12') if tid == 'quest' else ('P1', 'lot_02')
    note = 'trophée inatteignable tant que la quête du jour n\'existe pas (audit E7)' if tid == 'quest' else ('nouveau trophée à ajouter au code (STORYBOARD S16)' if tid == 'reveil_zakaria' else 'non gagné = même image désaturée par Flutter')
    add('icons/trophees/trophee_' + tid, 'recompense', 'Trophée « %s » : médaille ronde dorée à ruban portant %s ; emblème différent de tous les autres trophées, sans texte' % (lab, d), C, zone=ZS_ICONE,
        ancre='0.500/0.500 centre', calques='unique', anim='apparition avec rayons de lumière et étincelles', ecrans='trophees, resultats', poids=60, prio=prio, lot=lot,
        deps='references/planche_objets_style', mutu=note, statut='creer' if tid == 'reveil_zakaria' else 'remplacer', fmt_int='WebP q90 avec alpha, réduit 512×512')
add('ui/progression/diplome_cadre', 'recompense', 'Cadre de diplôme paysage en parchemin crème, bordure de fleurs et d\'étoiles dorées, sceau rond vide en bas, tout le centre vide (texte écrit par Flutter et par le PDF)', L, fond='opaque', zone='bordure ornée dans les 180 px du bord, centre 1176×664 vide',
    ancre='0.000/0.000 plein cadre', calques='unique', anim='aucune', ecrans='trophees', poids=300, prio='P2', lot='lot_11', deps='references/planche_ui_style', mutu='utilisé aussi comme image de fond dans diploma_pdf.dart', fmt_int='WebP q85 opaque 1536×1024 (PNG pour le PDF)')

# =========================================================================== NARRATION
NARR = [
    ('story/narration/fragment_sort', 'Éclat de cristal du sort de sommeil, prisme allongé translucide mauve clair à facettes, lueur intérieure douce', 'resultats, S10, S11, tour', 'P1', 'teinte du monde par Flutter, un seul éclat pour les 24 fragments ; tient lieu des « diamants » des maquettes (monnaie unique : étoiles)', 'rotation, traînée d\'étincelles, vol vers le médaillon'),
    ('story/narration/reve_nuage', 'Grand nuage de rêve vide en forme de bulle douce, intérieur clair (Flutter y place les mini-silhouettes de Kenza et Luna)', 'S13', 'P1', 'composé avec ui/bulles/bulle_pensee pour les petits ronds', 'grossit puis disparaît'),
    ('story/narration/nuage_couchette', 'Gros nuage moelleux plat sur lequel Luna se couche', 'pause, S18, accueil', 'P1', 'devient le nuage-oreiller avec Pompon (S16)', 'flottement'),
]
for id, d, ecr, prio, mutu, anim in NARR:
    add(id, 'narration', d, C, ancre='0.500/0.500 centre', calques='unique', anim=anim, ecrans=ecr, poids=60, prio=prio, lot='lot_05', deps='references/planche_objets_style', mutu=mutu, fmt_int='WebP q90 avec alpha, réduit 512×512')
OBJETS_MAG = [
    ('arrosoir_lettres', 'L\'arrosoir des lettres : petit arrosoir doré dont le bec verse des gouttes en étincelles', 'jardin_lettres'),
    ('flute_sons', 'La flûte des sons : flûte de bois clair ornée de feuilles d\'où sortent trois notes', 'foret_sons'),
    ('sifflet_or', 'Le sifflet d\'or : sifflet de chef de gare doré à cordon rouge', 'gare_syllabes'),
    ('plume_etoile', 'La plume d\'étoile : longue plume blanche dont la pointe est une étoile lumineuse', 'academie_ecriture'),
    ('marque_page', 'Le marque-page lumineux : ruban de velours avec un pompon en étoile qui brille', 'bibliotheque'),
    ('bourse_enchantee', 'La bourse enchantée : petite bourse de tissu violet nouée d\'or, d\'où dépassent des étincelles', 'village_maths'),
    ('lanterne_cristal', 'La lanterne de cristal : lanterne aux parois de cristal facetté avec une lueur intérieure', 'grotte_enigmes'),
    ('boussole_etoile', 'La boussole-étoile : boussole dorée dont l\'aiguille est une étoile, sans lettres cardinales', 'ile_tresors'),
]
for oid, d, monde in OBJETS_MAG:
    add('items/objets_magiques/objet_' + oid, 'narration', 'Objet magique du monde %s : %s ; seul, centré, sans texte' % (monde, d), C, zone=ZS_ICONE, ancre='0.500/0.900 base posée sur le rebord',
        calques='unique', anim='halo pulsé, tourne une fois, se pose sur son rebord (S15)', ecrans='tour, chateau, S15, monde:%s' % monde, poids=60, prio='P1', lot='lot_05',
        deps='references/planche_objets_style', fmt_int='WebP q90 avec alpha, réduit 512×512')
add('story/narration/carte_saison2', 'narration', 'Grande carte dépliée au-delà du royaume (saison 2) : nouvelles terres esquissées, observatoire, port, ruche, chemins en pointillés, sans écriture', L, fond='opaque', zone=ZS_BG,
    ancre='0.000/0.000 plein cadre', calques='unique', anim='dépliage (échelle horizontale)', ecrans='S17', poids=450, prio='P2', lot='lot_11', deps='worlds/carte/carte_tile_01', fmt_int='WebP q85 opaque 1536×1024')

# =========================================================================== APPLICATION
add('ui/logo_embleme', 'app', 'Emblème du Royaume Magique de Kenza sans aucun texte : petit château rose sur un nuage, étoile dorée au-dessus, Luna en petit à côté ; le titre est écrit par Flutter', C, zone=ZS_ICONE,
    ancre='0.500/0.500 centre', calques='unique', anim='apparition (Flutter)', ecrans='lancement, onboarding, parents_porte, parents', poids=80, prio='P0', lot='lot_01', deps='references/luna_reference, references/planche_icones_style', statut='creer', fmt_int='WebP q90 avec alpha, réduit 512×512')
add('app/icone_app_premier_plan', 'app', 'Premier plan de l\'icône adaptative Android : château rose et étoile dorée (simplification de l\'emblème), formes épaisses, sans texte', C,
    zone='sujet entièrement dans le cercle central de 66 % (676 px de diamètre) ; reste transparent', ancre='0.500/0.500 centre', calques='couche foreground de l\'icône adaptative',
    anim='aucune', ecrans='lancement', poids=0, prio='P0', lot='lot_01', deps='ui/logo_embleme', statut='remplacer', mutu='sert aussi d\'icône de l\'écran de démarrage Android 12+ et de source des icônes Web (make_icons.py)',
    fmt_int='PNG source → mipmaps et icônes Web générés par tools/icons/make_icons.py', chemin='tools/icons/source/icone_app_premier_plan.png (source — mipmap-* générés)')
add('app/icone_app_arriere_plan', 'app', 'Arrière-plan de l\'icône adaptative Android : dégradé violet pastel doux avec quelques étoiles très discrètes, plein cadre', C, fond='opaque',
    zone='plein cadre, aucun élément important (masqué selon le lanceur)', ancre='0.500/0.500 centre', calques='couche background de l\'icône adaptative', anim='aucune', ecrans='lancement', poids=0,
    prio='P0', lot='lot_01', deps='app/icone_app_premier_plan', statut='remplacer', fmt_int='PNG source → mipmaps générés par make_icons.py', chemin='tools/icons/source/icone_app_arriere_plan.png (source — mipmap-* générés)')
add('app/icone_app_monochrome', 'app', 'Version monochrome du premier plan (silhouette blanche unie du château et de l\'étoile) pour les icônes à thème d\'Android 13', C,
    zone='cercle central de 66 %', ancre='0.500/0.500 centre', calques='couche monochrome de l\'icône adaptative', anim='aucune', ecrans='lancement', poids=0, prio='P2', lot='lot_12',
    deps='app/icone_app_premier_plan', statut='creer', fmt_int='PNG source → drawable généré', chemin='tools/icons/source/icone_app_monochrome.png (source)')
add('ui/ecran_lancement_fond', 'app', 'Fond d\'écran de chargement portrait : ciel violet pastel, nuages ronds, silhouette du château au loin en bas, centre dégagé pour l\'emblème', P, fond='opaque',
    zone='centre 600×600 dégagé ; utilisable recadré en paysage', ancre='0.500/0.500 centre', calques='unique', anim='aucune', ecrans='lancement', poids=300, prio='P2', lot='lot_12',
    deps='ui/logo_embleme', mutu='le démarrage Android natif garde launch_background.xml (couleur + premier plan de l\'icône)', fmt_int='WebP q85 opaque')

# =========================================================================== THÈMES
THEMES = {
    'licornes': ('ciel lavande et rose pâle, arc-en-ciel lointain, nuages en barbe à papa, collines lilas', 'nuages-arcs-en-ciel et petites étoiles', 'étoiles, petits arcs-en-ciel, paillettes', ['nuage_arc_en_ciel', 'etoile_geante', 'licorne_peluche']),
    'neiges': ('ciel bleu glacier, montagnes enneigées arrondies, sapins blancs lointains, aurore douce', 'sapins enneigés et congères', 'flocons de trois tailles, cristaux de glace', ['bonhomme_neige', 'cristal_glace', 'sapin_neige']),
    'sirenes': ('horizon marin turquoise, vagues douces, rochers ronds lointains, reflets de soleil', 'coraux, algues et coquillages', 'bulles, petits poissons, étoiles de mer', ['corail', 'coquillage_geant', 'algue']),
    'fees': ('ciel doré de fin de journée, forêt féerique lointaine, lucioles, champignons géants à l\'horizon', 'fougères, champignons de fée et fleurs-clochettes', 'poussière de fée, lucioles, feuilles', ['champignon_fee', 'fleur_clochette', 'maison_champignon']),
    'bonbons': ('ciel rose bonbon, collines de crème, sucettes géantes et nuages de barbe à papa lointains', 'sucres d\'orge, sucettes et guimauves', 'vermicelles colorés, petits bonbons, cœurs', ['sucre_orge', 'sucette', 'cupcake']),
}
for t, (ciel, fg, part, props) in THEMES.items():
    add('themes/%s/ambiance/%s_ciel' % (t, t), 'theme', 'Ciel et horizon du thème %s en plein cadre : %s ; aucun bâtiment, même ligne d\'horizon basse que ciel_royaume' % (t, ciel), L, fond='opaque', zone=ZS_BG,
        ancre='0.000/0.000 plein cadre', calques='surcharge du plan bg commun (ciel_royaume)', anim='fixe', ecrans='accueil, monde, jeu, garde_robe, theme:%s' % t, poids=450, prio='P1', lot='lot_10',
        deps='worlds/commun/ciel_royaume', mutu='vignette du thème dans la garde-robe = ce fichier réduit', statut='remplacer', fmt_int='WebP q85 opaque 1536×1024')
    add('themes/%s/ambiance/%s_premier_plan' % (t, t), 'theme', 'Premier plan d\'angle du thème %s : %s dans les deux coins bas, centre transparent' % (t, fg), L,
        zone='coins bas seulement (≤ 380 px de large, ≤ 300 px de haut)', ancre='0.000/0.000 plein cadre', calques='surcharge du plan fg commun', anim='parallaxe 0,7, léger balancement',
        ecrans='accueil, monde, theme:%s' % t, poids=300, prio='P1', lot='lot_10', deps='worlds/commun/premier_plan_royaume', fmt_int='WebP q85 avec alpha, rogné (canvasPos)')
    add('themes/%s/ambiance/%s_particules' % (t, t), 'theme', 'Planche de particules du thème %s en grille 4×4 (cases de 256 px) : %s' % (t, part), C, zone='grille 4×4 de cases de 256 px',
        ancre='0.500/0.500 centre de chaque case', calques='surcharge de ui/fx/particules_royaume', anim='particules d\'ambiance (Flutter)', ecrans='accueil, monde, jeu, theme:%s' % t, poids=160, prio='P1', lot='lot_10',
        deps='ui/fx/particules_royaume', fmt_int='WebP q90 avec alpha, planche réduite 512×512')
    for m in EXT:
        add('themes/%s/worlds/%s/%s_%s_near' % (t, m, t, m), 'theme', 'Premier plan du lieu %s dans le thème %s : mêmes formes et même emprise que %s_near, sol et végétation transformés (%s)' % (m, t, m, fg), L, zone=ZS_PLAN,
            ancre='0.000/0.000 toile de conception (canvasPos)', calques='surcharge du plan near', anim='parallaxe 0,5', ecrans='monde:%s, theme:%s' % (m, t), poids=300, prio='P2', lot='lot_12',
            deps='worlds/%s/%s_near' % (m, m), fmt_int='WebP q85 avec alpha, rogné (canvasPos)')
    for i in (1, 2, 3):
        add('themes/%s/worlds/carte/%s_carte_tile_%02d' % (t, t, i), 'theme', 'Tuile %d/3 de la carte dans le thème %s : même tracé de terrain, de chemins et d\'emplacements que carte_tile_%02d, sol et végétation transformés (%s)' % (i, t, i, fg), L, fond='opaque', zone=ZS_BG,
            ancre='0.000/0.000 tuile', calques='surcharge de la tuile de carte', anim='défilement', ecrans='accueil, theme:%s' % t, poids=450, prio='P2', lot='lot_12', deps='worlds/carte/carte_tile_%02d' % i,
            fmt_int='WebP q85 opaque 1536×1024')
for t, props in [('princesses', ['rosier', 'carrosse_citrouille', 'fontaine_coeur'])] + [(k, v[3]) for k, v in THEMES.items()]:
    for p_ in props:
        add('themes/%s/props/%s_%s' % (t, t, p_), 'theme', 'Objet d\'habillage du thème %s : %s, seul, posé au sol, vu de face légèrement en 3/4' % (t, p_.replace('_', ' ')), C, zone=ZS_ICONE, ancre='0.500/0.950 base posée',
            calques='posé sur les ancres libres des scènes', anim='léger balancement', ecrans='monde, theme:%s' % t, poids=60, prio='P2', lot='lot_12', deps='references/planche_objets_style',
            fmt_int='WebP q90 avec alpha, réduit 512×512')

# =========================================================================== HISTOIRES ET MOTS (P2)
STORIES = ['La mûre sur le mur', 'La fée sur la lune', 'La porte du donjon', 'Le ballon de Lina', 'La perle bleue', 'L\'ours de neige', 'Le pont de sucre',
           'L\'étoile qui avait glissé', 'Le petit nuage qui voulait jouer', 'Le hoquet de Pistache', 'La graine de Kenza', 'Les lettres de la bibliothèque',
           'Pinçon veut voir le ciel', 'Les lanternes du palais de glace', 'Le pont qui chante']
for i, title in enumerate(STORIES, 1):
    add('story/histoires/h_%02d/histoire_h_%02d_couverture' % (i, i), 'histoire', 'Illustration de couverture de l\'histoire h_%02d « %s » : scène principale avec ses personnages, sans aucun texte ni titre' % (i, title), L, fond='opaque', zone=ZS_BG,
        ancre='0.000/0.000 plein cadre', calques='unique', anim='zoom lent (Flutter)', ecrans='act:histoires, meca:story, histoire', poids=450, prio='P2', lot='lot_11',
        deps='references/planche_decor_style', fmt_int='WebP q85 opaque 1536×1024')
for key, d in [('ciel', 'royaume des nuages : grands nuages ronds, lune et étoiles, arc-en-ciel'), ('neige', 'paysage de neige : collines blanches, sapins, palais de glace lointain'), ('bonbons', 'pays des bonbons : collines de crème, sucettes, pont de sucre')]:
    add('story/scenes/%s/scene_%s' % (key, key), 'histoire', 'Fond de page d\'histoire, %s ; partie basse dégagée pour les personnages' % d, L, fond='opaque', zone=ZS_BG,
        ancre='0.000/0.000 plein cadre', calques='fond de page (storySceneKind)', anim='fixe', ecrans='act:histoires, meca:story, histoire', poids=450, prio='P2', lot='lot_11', deps='references/planche_decor_style',
        mutu='les clés castle, garden, forest, cave, library, village, sea réutilisent les scènes chateau_kenza, jardin_lettres, foret_sons, grotte_enigmes, bibliotheque, village_maths, ile_tresors', fmt_int='WebP q85 opaque 1536×1024')
for slug, d in [('fee', 'une fée'), ('prince', 'un petit prince'), ('princesse', 'une petite princesse'), ('lutin', 'un lutin'), ('dragon', 'un dragon gentil'),
                ('licorne', 'une licorne'), ('magicien', 'un magicien'), ('sirene', 'une sirène')]:
    add('icons/mots/mot_' + slug, 'illustration_pedagogique', 'Image du mot « %s » : %s générique (différent de Luna, Kenza, Zakaria et des gardiens), en pied, centré, lisible à 80 pt, sans texte' % (slug, d), C, zone=ZS_ICONE,
        ancre='0.500/0.500 centre', calques='unique', anim='aucune', ecrans='meca:choice, meca:pairs, meca:sort, act:memory_mots', poids=60, prio='P2', lot='lot_11', deps='references/planche_objets_style',
        mutu='surcharge par mot du pictogramme OpenMoji (registre) ; château, couronne, trésor réutilisent lieu_chateau_kenza, kenza_couronne_royale, chest_open', statut='remplacer', fmt_int='WebP q90 avec alpha, réduit 512×512')
add('existant/mots_openmoji', 'illustration_pedagogique', 'Les 310 pictogrammes OpenMoji des mots (champ picture de words.json), conservés tels quels ; pictogrammes des nombres (touches 0–9) remplacés par les constellations de dé déjà dessinées par Flutter (_CountView), sans image nouvelle', C, zone='sans objet',
    ancre='0.500/0.500 centre', calques='unique', anim='aucune', ecrans='meca:choice, meca:pairs, meca:sort, meca:maze, act:memory_mots', poids=0, prio='P0', lot='lot_00', deps='',
    mutu='aucune production', statut='conserver', fmt_liv='SVG existants (CC BY-SA 4.0)', fmt_int='SVG via flutter_svg (inchangé)', fichier='<code_unicode>.svg (310 fichiers)', chemin='assets/images/words/')


def main():
    if '--force' not in sys.argv:
        print('Ce script écrase ASSETS_INVENTORY.csv : relancer avec --force.')
        return 1
    ids = [r['id'] for r in ROWS]
    assert len(ids) == len(set(ids)), [i for i in ids if ids.count(i) > 1]
    with open(CSV_PATH, 'w', encoding='utf-8-sig', newline='') as f:
        w = csv.DictWriter(f, fieldnames=COLUMNS, delimiter=';', lineterminator='\r\n')
        w.writeheader()
        for r in ROWS:
            w.writerow(r)
    print('%d lignes écrites dans %s' % (len(ROWS), os.path.normpath(CSV_PATH)))
    return 0


if __name__ == '__main__':
    sys.exit(main())
