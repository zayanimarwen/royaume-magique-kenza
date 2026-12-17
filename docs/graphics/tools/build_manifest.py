#!/usr/bin/env python3
"""Inventaire graphique : vérification du CSV et génération du manifeste JSON (V1.1).

Source unique : docs/graphics/ASSETS_INVENTORY.csv (séparateur « ; », UTF-8 avec BOM).
Sorties :
  - docs/graphics/ASSETS_MANIFEST.json (même inventaire, exploitable par code) ;
  - la partie générée de docs/graphics/README.md (totaux, lots, couverture).

Contrôles : en-tête exact, identifiants / fichiers / chemins uniques, nommage,
toiles natives ChatGPT, cohérence chemin ↔ identifiant ↔ fichier, dépendances
connues, couverture du code (28 activités, mécaniques, PropKind, boutique,
trophées, thèmes, écrans, scènes du storyboard), concordance CSV ↔ JSON,
présence de chaque ressource dans IMAGE_GENERATION_PROMPTS.md.

Usage (depuis la racine du dépôt ou d'ailleurs) :
  python3 docs/graphics/tools/build_manifest.py          # vérifie et écrit
  python3 docs/graphics/tools/build_manifest.py --check  # vérifie seulement (code 1 si écart)
Python 3 standard, sans dépendance.
"""
import csv
import json
import os
import re
import sys
from collections import Counter, OrderedDict, defaultdict

HERE = os.path.dirname(os.path.abspath(__file__))
GDIR = os.path.normpath(os.path.join(HERE, '..'))
REPO = os.path.normpath(os.path.join(GDIR, '..', '..'))
CSV_PATH = os.path.join(GDIR, 'ASSETS_INVENTORY.csv')
JSON_PATH = os.path.join(GDIR, 'ASSETS_MANIFEST.json')
README_PATH = os.path.join(GDIR, 'README.md')
PROMPTS_PATH = os.path.join(GDIR, 'IMAGE_GENERATION_PROMPTS.md')

COLUMNS = ['id', 'fichier', 'categorie', 'description_visuelle', 'largeur_px', 'hauteur_px', 'ratio',
           'format_livraison', 'format_integration', 'fond', 'orientation', 'zone_securite', 'ancrage',
           'calques', 'animation', 'ecran_ou_jeu', 'chemin_flutter', 'poids_max_ko', 'priorite', 'lot',
           'dependances', 'mutualise_avec', 'statut_existant']

NATIVE = {(1024, 1024): ('1:1', 'carré'), (1536, 1024): ('3:2', 'paysage'), (1024, 1536): ('2:3', 'portrait')}
THEMES = ['princesses', 'licornes', 'neiges', 'sirenes', 'fees', 'bonbons']
ASSET_ROOTS = ['characters', 'worlds', 'games', 'ui', 'icons', 'items', 'themes', 'story']
NON_EMBEDDED_CATS = {'reference', 'pose_maitresse', 'composition_decor'}

BUDGET_MO, REFUS_MO = 60, 70          # plan § 7.2
EST_PERSO, EST_AUTRES = 0.35, 0.80     # part réelle estimée des plafonds (plan § 7.2)

LOTS = OrderedDict([
    ('lot_00', ('Existant conservé', 'Ressources déjà présentes et gardées telles quelles (rien à produire).')),
    ('lot_01', ('Validation des personnages', 'Uniquement ce qu\'il faut pour valider Kenza, Zakaria et Luna avant toute autre image : propositions de visage stylisé (Kenza, Zakaria), fiches de référence officielles (turnaround, planche d\'expressions, planche bouches + yeux) des trois personnages, et première découpe test en calques (Luna 3/4 et Kenza 3/4) pour valider la méthode d\'animation sur appareil.')),
    ('lot_02', ('Accueil et compagnons', 'Planches de style, Luna complète (hors garde-robe), Kenza de 3/4 complète, carte du royaume avec les lieux et la tour, 28 icônes d\'activités, navigation, interface de base, logo et icône de l\'application.')),
    ('lot_03', ('Objets, trophées et onglets', 'Remplacer les 41 PropKind (35 images), les 18 trophées, le badge de diplôme et les onglets de la garde-robe.')),
    ('lot_04', ('Garde-robe et palais', 'Kenza de face, couronnes, baguettes, accessoires et Luna arc-en-ciel, palais des récompenses, jardin, Étincelle.')),
    ('lot_05', ('Château de Kenza', 'Château en calques (socle, ruine, 12 parties, 12 décorations), décor du château, tapis des ordres de la reine.')),
    ('lot_06', ('Zakaria et la tour', 'Zakaria, bulle de cristal, scènes de la tour, fragments, objets magiques, Pompon : débloque S00 et S10–S16.')),
    ('lot_07', ('Jardin des lettres et forêt des sons', 'Deux premiers mondes, Monsieur Radis, Pistache, objets de la pêche, du memory, des rimes et du labyrinthe.')),
    ('lot_08', ('Gare des syllabes et académie', 'Mondes 3 et 4, Chef Tchou-Tchou, fée Virgule, rails, supports d\'écriture communs.')),
    ('lot_09', ('Bibliothèque et village', 'Mondes 5 et 6, Plume, Madame Pomme, livre ouvert, pommier, étal, rivière.')),
    ('lot_10', ('Grotte et île', 'Mondes 7 et 8, Lumi, Pinçon, plateau des formes, parterre, carte au trésor.')),
    ('lot_11', ('Ambiances des thèmes', 'Ciel, premier plan et particules des 6 thèmes : le thème change vraiment l\'extérieur.')),
    ('lot_12', ('Personnages et histoires (P2)', 'La Reine, Marina, personnages et couvertures des 15 histoires, scènes manquantes, mots du merveilleux, diplôme, carte de la saison 2.')),
    ('lot_13', ('Déclinaisons complètes (P2)', 'Premiers plans et carte redessinés par thème, objets d\'habillage des thèmes, icône monochrome, écran de chargement, trophée de quête, imprimer.')),
])

DIRECTIONS = [
    {'id': 'aventure_feerique_premium', 'nom': 'Aventure féerique premium', 'statut': 'retenue',
     'bloc_style': 'ART_DIRECTION_REQUIREMENTS.md § 0.2 (bloc [STYLE] définitif)', 'tetes_kenza': 3,
     'rendu': '3D stylisée brillante, visages stylisés pour les personnages du jeu',
     'palette': {'Lavande': '#B49AEB', 'Rose royal': '#F49AC2', 'Or magique': '#FFC94A', 'Turquoise': '#63D9C6',
                 'Bleu ciel': '#8CCBFF', 'Vert féerique': '#A6DB92', 'Violet nuit': '#39245D', 'Crème': '#FFF5E3'}},
    {'id': 1, 'nom': 'Royaume enchanté 2,5D', 'statut': 'non retenue', 'bloc_style': 'ART_DIRECTION_REQUIREMENTS.md, annexe, direction 1', 'tetes_kenza': 3},
    {'id': 2, 'nom': 'Livre de contes', 'statut': 'non retenue', 'bloc_style': 'ART_DIRECTION_REQUIREMENTS.md, annexe, direction 2', 'tetes_kenza': 3.5},
    {'id': 3, 'nom': 'Aventure cartoon premium', 'statut': 'non retenue', 'bloc_style': 'ART_DIRECTION_REQUIREMENTS.md, annexe, direction 3', 'tetes_kenza': 2.5},
]
DESIGN = {
    'scene': [1536, 1024],
    'toiles_natives': [[1024, 1024], [1536, 1024], [1024, 1536]],
    'marge_px': 64,
    'zone_sure_paysage': {'x': 85, 'y': 166, 'w': 1365, 'h': 691},
    'zones_reservees_pt': {'bandeau_haut': 80, 'coin_bas_gauche': [150, 150]},
    'sol_personnages': 0.9,
    'lumiere': 'haut-gauche (45°), chaude et dorée',
    'webp_qualite': {'personnages_icones_ui_objets': 90, 'decors_plein_cadre_et_plans': 85},
    'resolution_unique': True,
}

SCREENS = ['lancement', 'onboarding', 'accueil', 'jeu', 'resultats', 'pause', 'chateau', 'jardin', 'garde_robe',
           'trophees', 'parents_porte', 'parents', 'tour', 'monde', 'histoire']
SCENES = ['S%02d' % i for i in range(20)]
WORLDS = ['chateau_kenza', 'jardin_lettres', 'foret_sons', 'gare_syllabes', 'academie_ecriture', 'bibliotheque',
          'village_maths', 'grotte_enigmes', 'ile_tresors', 'palais_recompenses', 'tour_zakaria']
PROP_ALIASES = {'coin1': 'coin', 'coin2': 'coin', 'coin5': 'coin', 'crown': 'kenza_couronne_royale',
                'wand': 'kenza_baguette_etoile', 'castle_small': 'lieu_chateau_kenza', 'dragon': 'pistache (rig)'}

ID_RE = re.compile(r'^[a-z0-9_]+(/[a-z0-9_]+)*$')
FILE_RE = re.compile(r'^[a-z0-9]+(_[a-z0-9]+)*\.png$')
ANCHOR_RE = re.compile(r'^(\d\.\d+)/(\d\.\d+)')

errors, warnings = [], []


def err(msg):
    errors.append(msg)


def snake(name):
    return re.sub(r'(?<=[a-z0-9])([A-Z])', r'_\1', name).lower()


def split_list(v):
    return [t.strip() for t in v.split(',') if t.strip()] if v.strip() else []


# --------------------------------------------------------------------------- lecture
def read_csv():
    with open(CSV_PATH, 'rb') as f:
        raw = f.read()
    if not raw.startswith(b'\xef\xbb\xbf'):
        err('CSV : BOM UTF-8 absent (Excel affichera mal les accents)')
    with open(CSV_PATH, encoding='utf-8-sig', newline='') as f:
        reader = csv.reader(f, delimiter=';')
        header = next(reader)
        if header != COLUMNS:
            err('CSV : en-tête différent des colonnes attendues : %s' % header)
        rows = []
        for n, values in enumerate(reader, 2):
            if not values:
                continue
            if len(values) != len(COLUMNS):
                err('CSV ligne %d : %d colonnes au lieu de %d' % (n, len(values), len(COLUMNS)))
                continue
            rows.append(OrderedDict(zip(COLUMNS, values)))
    return rows


# --------------------------------------------------------------------------- code du dépôt
def read(path):
    try:
        with open(os.path.join(REPO, path), encoding='utf-8') as f:
            return f.read()
    except OSError:
        warnings.append('code introuvable : %s (couverture non vérifiée)' % path)
        return ''


def code_facts():
    acts = read('lib/games/activities.dart')
    activity_ids = re.findall(r"ActivityDef\(\s*id:\s*'([a-z_]+)'", acts)
    mech = re.search(r'enum Mechanic\s*\{(.*?);', acts, re.S)
    mechanics = re.findall(r'(?:^|,)\s*([a-z]+)\s*\(', mech.group(1)) if mech else []
    props_src = read('lib/ui/art/props.dart')
    pk = re.search(r'enum PropKind\s*\{([^}]*)\}', props_src)
    propkinds = [snake(p.strip()) for p in pk.group(1).split(',') if p.strip()] if pk else []
    rewards = read('lib/core/rewards/rewards.dart')
    shop = re.findall(r"ShopItem\('([a-z_0-9]+)', ItemCategory\.(\w+), '[^']*', \d+, '([^']*)'\)", rewards)
    trophies = re.findall(r"Trophy\('([a-z_0-9]+)'", rewards)
    castle = read('lib/ui/art/castle.dart')
    deco = re.search(r'castleDecorationKeys = \[([^\]]*)\]', castle)
    decos = re.findall(r"'([a-z_]+)'", deco.group(1)) if deco else []
    themes_src = read('lib/app/themes.dart')
    theme_ids = re.findall(r"id: '([a-z]+)'", themes_src)
    return dict(activities=activity_ids, mechanics=mechanics, propkinds=propkinds, shop=shop,
                trophies=trophies, decorations=decos, themes=theme_ids)


# --------------------------------------------------------------------------- contrôles
def validate(rows):
    ids = [r['id'] for r in rows]
    by_id = {r['id']: r for r in rows}
    for name, values in (('id', ids), ('fichier', [r['fichier'] for r in rows]), ('chemin_flutter', [r['chemin_flutter'] for r in rows])):
        dup = [k for k, c in Counter(values).items() if c > 1]
        if dup:
            err('%s en double : %s' % (name, dup))
    stems = defaultdict(list)
    for r in rows:
        stems[r['fichier'].rsplit('.', 1)[0]].append(r['id'])
    for r in rows:
        i = r['id']
        status = r['statut_existant']
        if status not in ('conserver', 'remplacer', 'creer'):
            err('%s : statut_existant invalide « %s »' % (i, status))
        if r['priorite'] not in ('P0', 'P1', 'P2'):
            err('%s : priorité invalide' % i)
        if r['lot'] not in LOTS:
            err('%s : lot inconnu %s' % (i, r['lot']))
        for col in COLUMNS:
            if ';' in r[col] or '\n' in r[col]:
                err('%s : « ; » ou saut de ligne dans %s' % (i, col))
        if not r['description_visuelle'].strip():
            err('%s : description vide' % i)
        if status == 'conserver':
            continue
        if not ID_RE.match(i):
            err('%s : identifiant hors convention' % i)
        if not FILE_RE.match(r['fichier']):
            err('%s : nom de fichier hors convention (%s)' % (i, r['fichier']))
        if r['fichier'] != i.split('/')[-1] + '.png':
            err('%s : fichier %s ≠ dernier segment de l\'identifiant' % (i, r['fichier']))
        try:
            w, h = int(r['largeur_px']), int(r['hauteur_px'])
        except ValueError:
            err('%s : dimensions non numériques' % i)
            continue
        if (w, h) not in NATIVE:
            err('%s : toile %dx%d hors tailles natives ChatGPT' % (i, w, h))
        elif (r['ratio'], r['orientation']) != NATIVE[(w, h)]:
            err('%s : ratio/orientation incohérents avec %dx%d' % (i, w, h))
        if r['fond'] not in ('transparent', 'opaque'):
            err('%s : fond invalide' % i)
        if r['fond'] == 'transparent' and 'RGBA' not in r['format_livraison']:
            err('%s : fond transparent mais livraison sans alpha' % i)
        if not ANCHOR_RE.match(r['ancrage']):
            err('%s : ancrage illisible (attendu x/y normalisés)' % i)
        else:
            ax, ay = (float(v) for v in ANCHOR_RE.match(r['ancrage']).groups())
            if not (0 <= ax <= 1 and 0 <= ay <= 1):
                err('%s : ancrage hors 0..1' % i)
        root = i.split('/')[0]
        cat = r['categorie']
        if cat in NON_EMBEDDED_CATS:
            if 'non embarqué' not in r['format_integration']:
                err('%s : référence/pose sans mention « non embarqué »' % i)
            if r['poids_max_ko'] != '0':
                err('%s : poids d\'une ressource non embarquée ≠ 0' % i)
        elif root == 'app':
            if not r['chemin_flutter'].startswith('tools/icons/source/'):
                err('%s : chemin de source d\'icône inattendu' % i)
        else:
            if root not in ASSET_ROOTS:
                err('%s : dossier racine %s absent de l\'arborescence du plan' % (i, root))
            if r['chemin_flutter'] != 'assets/graphics/%s.webp' % i:
                err('%s : chemin_flutter incohérent (%s)' % (i, r['chemin_flutter']))
            if root == 'themes' and i.split('/')[1] not in THEMES:
                err('%s : thème inconnu' % i)
            if root == 'themes' and not r['fichier'].startswith(i.split('/')[1] + '_'):
                err('%s : une surcharge de thème doit commencer par le nom du thème' % i)
            if not r['format_integration'].startswith('WebP'):
                err('%s : format d\'intégration non WebP' % i)
            if int(r['poids_max_ko']) <= 0:
                err('%s : poids maximal manquant' % i)
        for d in split_list(r['dependances']):
            if d not in by_id:
                err('%s : dépendance inconnue %s' % (i, d))
            elif d == i:
                err('%s : dépend de lui-même' % i)
    # lots : une ressource ne dépend pas d'un lot postérieur pour s'afficher (sauf ressources non embarquées)
    order = list(LOTS)
    for r in rows:
        for d in split_list(r['dependances']):
            if d in by_id and order.index(by_id[d]['lot']) > order.index(r['lot']):
                err('%s (%s) dépend de %s livré plus tard (%s)' % (r['id'], r['lot'], d, by_id[d]['lot']))
    return by_id, stems


def coverage(rows, facts, by_id, stems):
    tokens = defaultdict(set)
    for r in rows:
        for t in split_list(r['ecran_ou_jeu']):
            tokens[t].add(r['id'])
    cov = OrderedDict()
    # activités
    acts = facts['activities']
    if acts and len(acts) != 28:
        warnings.append('activities.dart contient %d activités (28 attendues)' % len(acts))
    for a in acts:
        if 'icons/activites/' + a not in by_id:
            err('activité %s : pas d\'icône icons/activites/%s' % (a, a))
        if not tokens.get('act:' + a):
            err('activité %s : aucune ressource ne la cite (act:%s)' % (a, a))
    cov['activites'] = OrderedDict((a, sorted(tokens.get('act:' + a, ()))) for a in acts)
    icons = [r for r in rows if r['id'].startswith('icons/activites/')]
    if len(icons) != 28 or len({r['description_visuelle'] for r in icons}) != 28:
        err('il faut 28 icônes d\'activités toutes différentes')
    for m in facts['mechanics']:
        if not tokens.get('meca:' + m):
            err('mécanique %s : aucune ressource (meca:%s)' % (m, m))
    cov['mecaniques'] = OrderedDict((m, sorted(tokens.get('meca:' + m, ()))) for m in facts['mechanics'])
    # PropKind
    for p in facts['propkinds']:
        target = PROP_ALIASES.get(p, p)
        if target == 'pistache (rig)':
            continue
        if 'icons/props/' + target not in by_id and target not in stems:
            err('PropKind %s : ni icons/props/%s ni alias' % (p, target))
    # boutique
    for sid, cat, val in facts['shop']:
        need = None
        if cat == 'couronne':
            need = {'tiara': 'diademe', 'crown': 'royale', 'flowers': 'fleurs', 'star': 'etoile'}.get(val)
            need = need and 'kenza_couronne_' + need
        elif cat == 'baguette':
            need = {'star': 'etoile', 'heart': 'coeur', 'moon': 'lune', 'flower': 'fleur'}.get(val)
            need = need and 'kenza_baguette_' + need
        elif cat == 'coiffure':
            need = {'long': 'long', 'bun': 'chignon', 'braids': 'tresses', 'curly': 'boucles', 'short': 'courts'}.get(val)
            need = need and 'kenza_tq_cheveux_%s_avant' % need
        elif cat == 'lunaAccessoire' and val != 'none':
            need = 'luna_acc_' + {'bow': 'noeud', 'crown': 'couronne', 'flowerCrown': 'fleurs', 'scarf': 'echarpe', 'glasses': 'lunettes', 'star': 'etoile'}.get(val, val)
        elif cat == 'decoration':
            need = val
        elif cat == 'jardin':
            need = val
        elif cat == 'lunaCouleur' and val == '4':
            need = 'luna_tq_criniere_avant_aec'
        if need and need not in stems:
            err('objet de boutique %s (%s) : ressource %s absente' % (sid, cat, need))
    for t in facts['trophies']:
        if 'trophee_' + t not in stems:
            err('trophée %s : icône absente' % t)
    for d in facts['decorations']:
        if 'items/decorations_chateau/' + d not in by_id:
            err('décoration %s absente' % d)
    code_themes = [('fees' if t == 'foret' else t) for t in facts['themes']]
    for t in code_themes or THEMES:
        if not tokens.get('theme:' + t):
            err('thème %s : aucune ressource' % t)
    cov['themes'] = OrderedDict((t, sorted(tokens.get('theme:' + t, ()))) for t in THEMES)
    for s in SCREENS:
        if not tokens.get(s) and not any(k.startswith(s + ':') for k in tokens):
            err('écran %s : aucune ressource' % s)
    cov['ecrans'] = OrderedDict((s, sorted(tokens.get(s, set()) | {x for k, v in tokens.items() if k.startswith(s + ':') for x in v})) for s in SCREENS)
    for s in SCENES:
        if not tokens.get(s):
            err('scène %s : aucune ressource' % s)
    cov['scenes'] = OrderedDict((s, sorted(tokens.get(s, ()))) for s in SCENES)
    for w in WORLDS:
        if not tokens.get('monde:' + w):
            err('monde %s : aucune ressource' % w)
    cov['mondes'] = OrderedDict((w, sorted(tokens.get('monde:' + w, ()))) for w in WORLDS)
    unknown = sorted(t for t in tokens if t not in SCREENS + SCENES + ['production']
                     and not re.match(r'^(act|meca|theme|monde):[a-z_]+$', t))
    if unknown:
        err('valeurs inconnues dans ecran_ou_jeu : %s' % unknown)
    return cov


def check_prompts(rows):
    if not os.path.exists(PROMPTS_PATH):
        warnings.append('IMAGE_GENERATION_PROMPTS.md absent : couverture des prompts non vérifiée')
        return
    with open(PROMPTS_PATH, encoding='utf-8') as f:
        text = f.read()
    cited = set(re.findall(r'`([a-z0-9_]+(?:/[a-z0-9_]+)+)`', text))
    ids = {r['id'] for r in rows}
    for r in rows:
        if r['statut_existant'] != 'conserver' and r['id'] not in cited:
            err('prompts : %s n\'est produit par aucun prompt' % r['id'])
    known_prefix = tuple(x + '/' for x in ASSET_ROOTS + ['references', 'app'])
    for c in sorted(cited):
        if c.startswith(known_prefix) and c not in ids:
            err('prompts : identifiant inconnu de l\'inventaire `%s`' % c)


# --------------------------------------------------------------------------- manifeste
def to_asset(r, by_id, stems):
    m = ANCHOR_RE.match(r['ancrage'])
    ax, ay = (float(m.group(1)), float(m.group(2))) if m else (0.5, 0.5)
    shared = []
    for tok in re.findall(r'[a-z0-9_]+(?:/[a-z0-9_]+)*', r['mutualise_avec']):
        if tok in by_id and tok != r['id']:
            shared.append(tok)
        elif tok in stems and r['id'] not in stems[tok]:
            shared.extend(stems[tok])
    shared = list(OrderedDict.fromkeys(shared))
    cal = split_list(r['calques'])
    layers = cal if cal and all(c in by_id for c in cal) else [r['calques']]
    return OrderedDict([
        ('id', r['id']), ('file', r['fichier']), ('category', r['categorie']),
        ('description', r['description_visuelle']),
        ('size', OrderedDict([('w', int(r['largeur_px'])), ('h', int(r['hauteur_px']))])),
        ('ratio', r['ratio']), ('orientation', r['orientation']),
        ('format', OrderedDict([('delivery', r['format_livraison']), ('integration', r['format_integration'])])),
        ('transparent', r['fond'] == 'transparent'),
        ('anchor', OrderedDict([('x', ax), ('y', ay)])), ('anchor_note', r['ancrage']),
        ('safe_area', r['zone_securite']), ('layers', layers), ('animation', r['animation']),
        ('screens', split_list(r['ecran_ou_jeu'])), ('path', r['chemin_flutter']),
        ('max_kb', int(r['poids_max_ko'])), ('priority', r['priorite']), ('lot', r['lot']),
        ('depends_on', split_list(r['dependances'])), ('shared_with', shared),
        ('sharing_note', r['mutualise_avec']), ('status', r['statut_existant']),
    ])


def build_manifest(rows, by_id, stems):
    lots = []
    for lid, (nom, obj) in LOTS.items():
        lots.append(OrderedDict([('id', lid), ('nom', nom), ('objectif', obj),
                                 ('ressources', [r['id'] for r in rows if r['lot'] == lid])]))
    return OrderedDict([
        ('version', 1), ('source', 'docs/graphics/ASSETS_INVENTORY.csv'),
        ('design_canvas', DESIGN), ('directions', DIRECTIONS), ('lots', lots),
        ('assets', [to_asset(r, by_id, stems) for r in rows]),
    ])


def concordance(rows, manifest_path):
    with open(manifest_path, encoding='utf-8') as f:
        man = json.load(f)
    assets = man['assets']
    if len(assets) != len(rows):
        err('concordance : %d ressources JSON pour %d lignes CSV' % (len(assets), len(rows)))
        return
    for r, a in zip(rows, assets):
        pairs = [('id', a['id']), ('fichier', a['file']), ('categorie', a['category']), ('description_visuelle', a['description']),
                 ('largeur_px', str(a['size']['w'])), ('hauteur_px', str(a['size']['h'])), ('ratio', a['ratio']),
                 ('orientation', a['orientation']), ('format_livraison', a['format']['delivery']),
                 ('format_integration', a['format']['integration']), ('ancrage', a['anchor_note']),
                 ('zone_securite', a['safe_area']), ('animation', a['animation']), ('chemin_flutter', a['path']),
                 ('poids_max_ko', str(a['max_kb'])), ('priorite', a['priority']), ('lot', a['lot']),
                 ('mutualise_avec', a['sharing_note']), ('statut_existant', a['status'])]
        for col, val in pairs:
            if r[col] != val:
                err('concordance %s : %s CSV « %s » ≠ JSON « %s »' % (r['id'], col, r[col], val))
        if (r['fond'] == 'transparent') != a['transparent']:
            err('concordance %s : fond' % r['id'])
        if split_list(r['dependances']) != a['depends_on'] or split_list(r['ecran_ou_jeu']) != a['screens']:
            err('concordance %s : dépendances ou écrans' % r['id'])
    lot_ids = [x for lot in man['lots'] for x in lot['ressources']]
    if sorted(lot_ids) != sorted(r['id'] for r in rows):
        err('concordance : les lots du JSON ne couvrent pas exactement l\'inventaire')


# --------------------------------------------------------------------------- README
def md_table(header, lines):
    out = ['| ' + ' | '.join(header) + ' |', '|' + '|'.join('---' for _ in header) + '|']
    out += ['| ' + ' | '.join(str(c) for c in line) + ' |' for line in lines]
    return '\n'.join(out)


def readme_section(rows, cov):
    produce = [r for r in rows if r['statut_existant'] != 'conserver']
    emb = [r for r in produce if r['categorie'] not in NON_EMBEDDED_CATS and not r['id'].startswith('app/')]
    nonemb = [r for r in produce if r not in emb]
    prios = ['P0', 'P1', 'P2']
    cats = sorted({r['categorie'] for r in produce}, key=lambda c: (-sum(1 for r in produce if r['categorie'] == c), c))
    lines = []
    for c in cats:
        cnt = Counter(r['priorite'] for r in produce if r['categorie'] == c)
        lines.append(['`%s`' % c] + [cnt.get(p, 0) for p in prios] + [sum(cnt.values())])
    tot = Counter(r['priorite'] for r in produce)
    lines.append(['**Total**'] + ['**%d**' % tot.get(p, 0) for p in prios] + ['**%d**' % len(produce)])
    s = []
    s.append('## Totaux (calculés par `tools/build_manifest.py`, ne pas modifier à la main)\n')
    s.append('Lignes de l\'inventaire : **%d**, dont **%d ressources uniques à produire** (%d embarquées dans l\'application, %d non embarquées : feuilles de référence, poses maîtresses, compositions de décor, sources de l\'icône Android) et %d ressource existante conservée (310 pictogrammes OpenMoji, une ligne).\n'
             % (len(rows), len(produce), len(emb), len(nonemb), len(rows) - len(produce)))
    s.append('### Par catégorie et par priorité (ressources à produire)\n')
    s.append(md_table(['Catégorie', 'P0', 'P1', 'P2', 'Total'], lines) + '\n')
    st = Counter(r['statut_existant'] for r in rows)
    s.append('Statut par rapport à l\'existant : créer %d, remplacer %d, conserver %d.\n' % (st['creer'], st['remplacer'], st['conserver']))
    kb, est = Counter(), Counter()
    for r in emb:
        kb[r['priorite']] += int(r['poids_max_ko'])
        # poids réel estimé (mesure sur l'illustration de référence de Kenza en 3D brillante, WebP q90/q85) :
        # calques de personnage ≈ 35 % du plafond (calques rognés, souvent petits), autres ressources ≈ 80 %.
        est[r['priorite']] += int(r['poids_max_ko']) * (EST_PERSO if r['categorie'] == 'personnage' else EST_AUTRES)
    p01 = (kb['P0'] + kb['P1']) / 1024
    e01 = (est['P0'] + est['P1']) / 1024
    s.append('Poids embarqué maximal (somme des plafonds `poids_max_ko`, WebP) : P0 %.1f Mo, P1 %.1f Mo, P2 %.1f Mo, total %.1f Mo. '
             'Poids réel estimé (calques de personnage à %d %% de leur plafond, autres ressources à %d %%, d\'après la mesure du plan § 7.2) : '
             'P0 %.1f Mo, P1 %.1f Mo, P2 %.1f Mo, total %.1f Mo. Budget du plan (§ 7.2) : %d Mo de poids réel mesuré, refus au-delà de %d Mo. %s\n'
             % (kb['P0'] / 1024, kb['P1'] / 1024, kb['P2'] / 1024, sum(kb.values()) / 1024,
                round(EST_PERSO * 100), round(EST_AUTRES * 100),
                est['P0'] / 1024, est['P1'] / 1024, est['P2'] / 1024, sum(est.values()) / 1024, BUDGET_MO, REFUS_MO,
                ('Les plafonds P0 + P1 (%.1f Mo) dépassent le budget : le poids réel doit être mesuré dès les lots 01 et 02 avant d\'engager les déclinaisons P2.' % p01)
                if p01 > BUDGET_MO else
                'Les plafonds P0 + P1 (%.1f Mo, estimés à %.1f Mo réels) tiennent dans le budget ; les déclinaisons P2 (surtout les thèmes) ne sont engagées que si le poids mesuré des lots 01 à 11 le permet.' % (p01, e01)))
    s.append('### Ordre de production par lots\n')
    s.append('Chaque lot est intégrable seul : un rig (personnage, château) n\'est activé que si toutes ses parties obligatoires sont présentes, sinon l\'art programmatique actuel s\'affiche (repli du registre, plan § 2.3). Les dépendances d\'une ressource sont toujours dans le même lot ou dans un lot antérieur (vérifié par le script).\n')
    ll = []
    for lid, (nom, obj) in LOTS.items():
        lr = [r for r in rows if r['lot'] == lid]
        pr = Counter(r['priorite'] for r in lr if r['statut_existant'] != 'conserver')
        e = [r for r in lr if r in emb]
        ll.append([lid, nom, len([r for r in lr if r['statut_existant'] != 'conserver']), len(e),
                   ' / '.join('%s %d' % (p, pr[p]) for p in prios if pr[p]) or '—',
                   '%.1f Mo' % (sum(int(r['poids_max_ko']) for r in e) / 1024), obj])
    s.append(md_table(['Lot', 'Nom', 'À produire', 'Embarquées', 'Priorités', 'Poids max', 'Objectif'], ll) + '\n')
    s.append('### Couverture du code et du storyboard\n')
    s.append('Nombre de ressources de l\'inventaire qui servent à chaque élément (colonne `ecran_ou_jeu`). Le script échoue si un élément n\'a aucune ressource.\n')
    for key, title in (('activites', 'Activités (`lib/games/activities.dart`)'), ('mecaniques', 'Mécaniques (`lib/games/mechanics/`)'),
                       ('ecrans', 'Écrans'), ('mondes', 'Mondes'), ('themes', 'Thèmes'), ('scenes', 'Scènes du storyboard')):
        items = cov.get(key, {})
        s.append('**%s** : ' % title + ', '.join('`%s` %d' % (k, len(v)) for k, v in items.items()) + '.\n')
    return '\n'.join(s)


def write_readme(section):
    start, end = '<!-- >>> généré par tools/build_manifest.py -->', '<!-- <<< généré -->'
    if os.path.exists(README_PATH):
        with open(README_PATH, encoding='utf-8') as f:
            text = f.read()
    else:
        text = '# Ressources graphiques\n\n%s\n%s\n' % (start, end)
    if start not in text or end not in text:
        text += '\n%s\n%s\n' % (start, end)
    a, b = text.index(start) + len(start), text.index(end)
    new = text[:a] + '\n' + section + '\n' + text[b:]
    return text, new


def main():
    check_only = '--check' in sys.argv
    rows = read_csv()
    by_id, stems = validate(rows)
    facts = code_facts()
    cov = coverage(rows, facts, by_id, stems)
    check_prompts(rows)
    manifest = build_manifest(rows, by_id, stems)
    payload = json.dumps(manifest, ensure_ascii=False, indent=1) + '\n'
    old_readme, new_readme = write_readme(readme_section(rows, cov))
    if check_only:
        current = open(JSON_PATH, encoding='utf-8').read() if os.path.exists(JSON_PATH) else ''
        if current != payload:
            err('ASSETS_MANIFEST.json n\'est pas à jour : relancer sans --check')
        if old_readme != new_readme:
            err('README.md (partie générée) n\'est pas à jour : relancer sans --check')
        if os.path.exists(JSON_PATH):
            concordance(rows, JSON_PATH)
    elif not errors:
        with open(JSON_PATH, 'w', encoding='utf-8') as f:
            f.write(payload)
        with open(README_PATH, 'w', encoding='utf-8') as f:
            f.write(new_readme)
        concordance(rows, JSON_PATH)
    for w in warnings:
        print('AVERTISSEMENT :', w)
    for e in errors:
        print('ERREUR :', e)
    produce = [r for r in rows if r['statut_existant'] != 'conserver']
    print('%d lignes, %d ressources à produire, %d erreur(s), %d avertissement(s).' % (len(rows), len(produce), len(errors), len(warnings)))
    return 1 if errors else 0


if __name__ == '__main__':
    sys.exit(main())
