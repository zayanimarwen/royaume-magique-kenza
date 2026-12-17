# Storyboard narratif — Le Royaume Magique de Kenza (V1.1)

Document de travail pour Marwen (validation), ChatGPT (illustrations) et Claude (intégration Flutter).
Direction artistique validée par Marwen le 17/12 : « Aventure féerique premium » (personnages jouables en chibi 3D stylisé, scènes narratives en rendu cartoon cinématographique plus détaillé, aucun texte dans les images).
Les exigences de dessin (fiches personnages, formats, calques) sont dans `ART_DIRECTION_REQUIREMENTS.md`.

> **Statut** : narration **validée par Marwen le 17/12** (réveiller Zakaria, sommeil enchanté) ; rien de ce qui suit n'est encore codé. Les déclencheurs s'appuient uniquement sur des données qui existent déjà dans le code (voir § 3.3) ; il faudra ajouter un petit module de progression narrative (calculé, jamais retiré) et des répliques de Luna dans `assets/content/dialogues.json`.

---

## 1. Prémisse

### 1.1 Version retenue : le sort de sommeil et la bulle de cristal

Un matin, Kenza (5 ans, princesse, personnage principal) découvre que son grand frère, le prince Zakaria, s'est endormi tout en haut de sa tour, dans une **grande bulle de cristal** qui flotte doucement. Il dort profondément **en souriant** : il fait un beau rêve. Un enchantement mystérieux s'est posé sur le royaume ; il a aussi rendu le château de Kenza pâle et un peu abîmé.

Luna, la licorne magique qui parle, explique : le sort est fait de **huit fragments de sommeil**, dispersés dans les huit mondes du royaume. Dans chaque monde, en jouant et en apprenant, Kenza réveille un morceau du sort : il se transforme en **clé de cristal**. Chaque clé fait fondre un peu la brume de la tour et rend la bulle plus transparente. Avec les huit clés, la bulle devient une pluie de bulles de savon et Zakaria se réveille.

Révélation finale (facultative, à valider) : le sort venait de **Pompon, le petit nuage** (personnage déjà présent dans l'histoire `h_09` « Le petit nuage qui voulait jouer »). Il avait chanté une berceuse pour que Zakaria fasse de beaux rêves, mais elle était « trop douce ». Pompon n'est pas grondé : tout le monde rit, et Pompon devient le nuage-oreiller de la tour. **Il n'y a aucun méchant.**

### 1.2 Alternative « prisonnier de la tour » : écartée

Écartée par Marwen le 17/12 ; conservée pour mémoire en annexe.

### 1.3 Ton

- Jamais de peur : pas de méchant, pas de noir, pas de cri, pas d'orage, pas de musique angoissante. La tour endormie est **jolie** (brume mauve, étoiles, lucioles), pas sinistre.
- Jamais de culpabilité ni de pression : Zakaria **n'attend pas**, il rêve et il est bien. On ne dit jamais « dépêche-toi », « il compte sur toi », « sans toi il ne se réveillera pas ».
- Les erreurs n'ont **aucune conséquence narrative négative** : rien ne se rendort, rien ne s'éteint, aucune clé ni aucun fragment ne se perd. Tout ce qui est gagné est gardé (comme les étoiles aujourd'hui : `rewards.dart`, « Aucune perte : rien ne se retire, rien n'expire »).
- Humour doux et émerveillement : Zakaria parle en dormant, ronfle des petites étoiles, Pistache a le hoquet, Plume la chouette range les livres depuis cent ans.

---

## 2. Les lieux du royaume (carte)

Onze lieux sur la carte, ceux des maquettes v1.1. Trois sont des lieux « maison » (sans clé), huit sont des **mondes à clé**.

| Lieu | Rôle narratif | Clé ? |
|---|---|---|
| Château de Kenza | Maison, point de départ, château à restaurer (mécanisme existant, 12 parties) | non |
| Jardin des lettres | Monde 1 | oui |
| Forêt enchantée des sons | Monde 2 | oui |
| Gare des syllabes | Monde 3 | oui |
| Académie de magie de l'écriture | Monde 4 | oui |
| Bibliothèque enchantée | Monde 5 | oui |
| Village des mathématiques | Monde 6 | oui |
| Grotte des énigmes | Monde 7 | oui |
| Île aux trésors | Monde 8 | oui |
| Palais des récompenses | Boutique, garde-robe, trophées, diplômes | non |
| Tour de Zakaria | But de l'histoire, montre l'avancée du réveil | non (reçoit les clés) |

**Tous les mondes sont ouverts dès le début.** Les clés récompensent, elles ne verrouillent rien. Le moteur adaptatif continue de choisir les compétences (`AdaptiveEngine.unlockedSkills`) : un monde peut donc proposer peu de choses au début, mais chaque monde a au moins une compétence sans prérequis (vérifié dans `curriculum.json`), donc il y a toujours quelque chose à jouer partout.

**Les six thèmes** (`lib/app/themes.dart` aujourd'hui : princesses, licornes, neiges, sirènes, forêt, bonbons ; le thème « forêt » deviendra « forêt des fées » avec migration de l'identifiant `foret`) changent l'habillage des décors de tous les lieux (le jardin des lettres devient enneigé, sous-marin, en bonbons…). L'histoire, les personnages et les scènes sont les mêmes dans tous les thèmes ; seuls les fonds changent. Les personnages ne dépendent pas du thème.

---

## 3. Structure en mondes et progression

### 3.1 Ce que l'enfant gagne

| Récompense | Existe déjà ? | Comment on la gagne | À quoi elle sert |
|---|---|---|---|
| **Étoiles** | oui (`starsForActivity`) | 1 à 3 par activité terminée : 1 pour avoir terminé, +1 si la moitié au premier essai, +1 si tout au premier essai **ou** réussite après erreur (persévérance) | Acheter robes, couronnes, décorations… au palais des récompenses |
| **Fragments du sort** (3 par monde, 24 au total) | non (à coder) | Déclenchés par les progrès réels du moteur dans le monde (§ 3.2) | Se rassemblent en clé |
| **Clés de cristal** (8) | non (à coder) | Automatique quand les 3 fragments d'un monde sont réunis | Réveil progressif de Zakaria (tour) |
| **Objets magiques** (1 par monde, 8) | non (à coder) | **Maîtrise** prouvée (`SkillState.mastered` : contenus validés par le parent, premier essai, sans aide, ≥ 2 jeux, ≥ 2 séances) d'une compétence du monde | Bonus : brille dans la tour de Zakaria et dans le château ; jamais nécessaire au réveil |
| Parties du château (12) | oui (`castleParts`) | Inchangé : 1 dès la première activité puis 1 par 2 points de progrès réels | Le château « se réveille » en parallèle (récit : le sort l'avait pâli) |
| Trophées, diplômes | oui | Inchangés | Palais des récompenses |

Pourquoi les clés dépendent de l'**entraînement** et les objets magiques de la **maîtrise** : la maîtrise exige des contenus validés par Marwen (~1 450 à valider, `IMPLEMENTATION_STATUS.md` n° 33). Si les clés dépendaient de la maîtrise, l'histoire de Kenza serait bloquée par le travail de validation du parent. L'entraînement (`SkillState.practiced` : ≥ 6 réponses et niveau ≥ 0,75) avance toujours avec le jeu.

### 3.2 Les huit mondes et leurs déclencheurs

Notations du code : *entraînée* = `SkillState.practiced(rules)` ; *maîtrisée* = `SkillState.mastered(rules)` ; une compétence déclarée connue par le parent (`parentMarkedKnown`) compte comme entraînée et maîtrisée. « Activité du monde terminée » = `finishActivity` appelé pour une activité de la liste du monde.

Règle commune : **Fragment 1** = première activité du monde terminée (immédiat, il suffit d'essayer). Les fragments 2 et 3 suivent les progrès. Les seuils sont des constantes à régler après essai avec Kenza ; ils visent un réveil complet en plusieurs mois de jeu à 15 min/jour.

#### Monde 1 — Jardin des lettres (lecture : correspondances lettres-sons)
- Activités : `peche_lettres` (La pêche aux lettres), `coffres_secrets` (Les coffres secrets), `memory_mots` (Le memory des mots).
- Compétences : `gpc.*` et `rule.*` dans l'ordre CSEN (`gpc.a`, `gpc.i`, `gpc.o`, `gpc.u`, `gpc.e_acute`, `gpc.ou`, puis `gpc.l`, `gpc.r`, `gpc.f`, `gpc.s`, `gpc.ch`, `gpc.v`, `gpc.j`, `gpc.e_schwa`, `gpc.m`, `gpc.n` en GS, puis `gpc.p`… `gpc.h` en CP).
- Fragment 2 : 3 correspondances **après les 6 voyelles de démarrage** entraînées (en pratique `gpc.l`, `gpc.r`, `gpc.f`).
- Fragment 3 : 8 correspondances après les voyelles entraînées.
- Objet magique : **l'arrosoir des lettres** — premier son maîtrisé (même condition que le diplôme de son existant `dip_gpc.*`).
- Gardien : **Monsieur Radis**, le jardinier (personnage de l'histoire `h_11`).
- Visuel de progrès : les fleurs-lettres du jardin s'ouvrent une à une.

#### Monde 2 — Forêt enchantée des sons (phonologie)
- Activités : `foret_rimes`, `dragon_sons`, `labyrinthe`, `memory_sonore`.
- Compétences : `phono.rimes`, `phono.attaque`, `phono.son_dans_mot`, `phono.discrimination`, plus les sons entendus (compétences `gpc.*` avec mots illustrés, `_soundSkills`).
- Fragment 2 : 5 sons entraînés au moins 3 fois (`soundsPracticed ≥ 5`, même seuil que le trophée « Oreille de fée »).
- Fragment 3 : `phono.rimes` entraînée **et** `soundsPracticed ≥ 10`.
- Objet magique : **la flûte des sons** — `phono.rimes` ou `phono.son_dans_mot` maîtrisée.
- Gardien : **Pistache**, le bébé dragon vert (histoires `h_10`, `h_14`), qui est aussi le dragon gourmand de `dragon_sons`.
- Visuel de progrès : les champignons chantent, des notes flottent entre les arbres.

#### Monde 3 — Gare des syllabes (structure syllabique, fusion)
- Activités : `train_syllabes`, `bulles`, `mot_disparu`.
- Compétences : `struct.cv`, `struct.vc`, `struct.cvc`, `struct.ccv`, `struct.ccvc`, `phono.syllabes`, `phono.fusion`, `write.syllabe_manquante`.
- Fragment 2 : syllabes inversées accessibles (`struct.vc` dans `allowedStructures`, soit 3 consonnes connues).
- Fragment 3 : syllabes fermées accessibles (`struct.cvc`, soit 6 consonnes connues) **et** 5 activités de la gare terminées.
- Objet magique : **le sifflet d'or** — `write.syllabe_manquante` maîtrisée.
- Gardien : **Chef Tchou-Tchou**, le blaireau chef de gare.
- Visuel de progrès : de nouveaux rails et wagons apparaissent sur le quai.

#### Monde 4 — Académie de magie de l'écriture
- Activités : `baguette_tracer`, `dictee_fee`, `atelier_lettres`, `puzzle_phrases`.
- Compétences : `write.trace_capitales`, `write.trace_script`, `write.trace_cursive`, `write.encode_syllabe`, `write.encode_mot`, `write.phrase`.
- Fragment 2 : `write.trace_capitales` entraînée.
- Fragment 3 : `write.trace_script` entraînée **et** 10 mots écrits avec les lettres mobiles (compteur `written`, trophée « Petite plume »).
- Objet magique : **la plume d'étoile** — `write.encode_syllabe` maîtrisée.
- Gardienne : **la fée Virgule**, fée de l'écriture.
- Visuel de progrès : les tableaux de l'académie se couvrent de lettres lumineuses (dessinées par Flutter).

#### Monde 5 — Bibliothèque enchantée (compréhension)
- Activités : `histoires`, `livre_phrases`, `chronologie`.
- Compétences : `comp.orale`, `comp.chronologie`, `comp.personnages`, `comp.phrase`, `comp.histoire_lue` (15 histoires dans `stories.json` : `h_01`–`h_07` à lire, `h_08`–`h_15` à écouter).
- Fragment 2 : 3 histoires terminées (compteur `stories`).
- Fragment 3 : `comp.orale` **et** `comp.chronologie` entraînées.
- Objet magique : **le marque-page lumineux** — `comp.orale` maîtrisée.
- Gardienne : **Plume**, la chouette bibliothécaire (histoire `h_12`).
- Visuel de progrès : les livres rangés reprennent leurs couleurs sur les étagères.

#### Monde 6 — Village des mathématiques
- Activités : `panier_pommes`, `marchand`, `pont_calculs`, `escaliers`, `nombres_chateau`.
- Compétences : `math.nombres_10`, `math.denombrer_10`, `math.quantite_10`, `math.comparer_10`, `math.suite_10`, `math.decomposer_10`, `math.addition_10`, `math.soustraction_10`, `math.probleme_10`, `math.monnaie`, puis CP (`math.nombres_20`… `math.nombres_100`).
- Fragment 2 : 3 compétences mathématiques entraînées (hors `math.formes` et `math.motifs`).
- Fragment 3 : 6 compétences mathématiques entraînées.
- Objet magique : **la bourse enchantée** — `math.quantite_10` ou `math.monnaie` maîtrisée.
- Gardienne : **Madame Pomme**, la hérissonne marchande.
- Visuel de progrès : les étals du marché se remplissent, des lanternes s'allument.

#### Monde 7 — Grotte des énigmes (logique, formes, discrimination fine)
- Activités : `puzzle_geo`, `jardin_suites`, `detective`.
- Compétences : `math.formes`, `math.motifs`, `phono.discrimination`.
- Fragment 2 : `math.formes` **ou** `math.motifs` entraînée.
- Fragment 3 : `math.formes` **et** `math.motifs` entraînées **et** 3 activités `detective` terminées.
- Objet magique : **la lanterne de cristal** — `math.motifs` maîtrisée.
- Gardienne : **Lumi**, la luciole détective.
- Visuel de progrès : les cristaux de la grotte s'allument en couleurs (jamais de noir complet : la grotte est d'abord violette et douce).

#### Monde 8 — Île aux trésors (premier son, syllabes, révisions)
- Activités : `chasse_tresor` ; l'île est aussi le lieu des **révisions espacées** et de la **quête du jour** (à créer : seuls le document de stockage `quest` et un trophée existent, aucune quête n'est implémentée).
- Compétences : `phono.attaque`, `phono.syllabes`, et toutes les compétences en révision (`Bucket.revision`).
- Fragment 2 : `phono.syllabes` entraînée.
- Fragment 3 : 5 compétences ayant passé au moins une révision réussie (`reviewStage ≥ 2`) — « les souvenirs reviennent comme des trésors ».
- Objet magique : **la boussole-étoile** — `phono.attaque` maîtrisée.
- Gardien : **Pinçon**, le crabe (histoire `h_13`), avec Marina la sirène en invitée (P2).
- Visuel de progrès : le coffre de l'île se remplit de perles.

#### Lieux sans clé
- **Château de Kenza** : activité `ordres_reine` (`comp.consignes`) ; restauration en 12 parties (`castlePartLabels`) inchangée ; décorations achetées.
- **Palais des récompenses** : garde-robe (`wardrobe_screen.dart`), trophées, diplômes, jardin. Hôtesse : **Étincelle**, la petite étoile (histoire `h_08`).
- **Tour de Zakaria** : activité `mots_magiques` (pseudo-mots, « les mots magiques n'existent que dans le royaume ») : narrativement, ce sont les formules du contre-sort que Kenza lit à son frère. Lire des mots magiques fait scintiller la bulle (effet visuel uniquement, sans effet sur les clés).

### 3.3 Règles de déclenchement (pour l'intégration)

- Les fragments et clés sont **calculés** à partir des données existantes (`LearnerModel.skills`, `RewardsState.counters`, `soundsPracticed`, `engine.allowedStructures`), comme `castleParts` aujourd'hui, puis **mémorisés dès qu'ils sont gagnés** (nouvel ensemble dans `RewardsState`, par exemple `fragments`). Un fragment gagné n'est jamais retiré, même si une compétence repasse « À retravailler ».
- Vérification à la fin de chaque activité (`finishActivity`), au même moment que les trophées.
- Un monde dont le domaine est désactivé par le parent (`config.enabledDomains`) ou hors du niveau maximal réglé : sa clé est **offerte** au premier passage (« Ce monde dort aussi : il te donne sa clé ! »). Le réveil ne doit jamais dépendre d'un réglage parent.
- Un compteur par monde (`world_<id>`, incrémenté dans `finishActivity`) suffit pour les conditions « N activités terminées ».
- Première visite d'un monde : `RewardsState.seenWorlds` existe déjà et sert à déclencher la scène d'arrivée une seule fois.
- Espace parents : une ligne « Histoire : 3 clés sur 8 » avec l'explication du déclencheur de chaque fragment (transparence, comme les décisions expliquées du moteur).

### 3.4 Réveil progressif de Zakaria (états de la tour)

| État | Clés | Tour (carte et écran de la tour) | Bulle | Zakaria |
|---|---|---|---|---|
| T0 | 0–1 | Brume mauve enroulée autour de la tour, fenêtres éteintes, petites étoiles qui tournent | Laiteuse, on devine une silhouette | Endormi, sourire, « zzz » en petites étoiles |
| T1 | 2–3 | La brume quitte le bas de la tour, fleurs au pied, une fenêtre allumée | Translucide | Endormi, on voit bien son visage ; il serre son coussin |
| T2 | 4–5 | Brume à mi-hauteur, lianes fleuries, deux fenêtres allumées | Transparente, reflets arc-en-ciel | Parle en dormant (bulle de rêve : il rêve de Kenza et Luna) |
| T3 | 6–7 | Il reste un petit nuage au sommet (Pompon), drapeaux qui se lèvent | Très fine, irisée, monte et descend | Bâille, ouvre un œil puis le referme en souriant |
| T4 | 8 | Tour lumineuse, plus de brume, guirlandes | Éclate en bulles de savon | Réveillé (scène finale) |

Les objets magiques gagnés s'affichent sur les rebords des fenêtres de la tour (8 emplacements fixes).

### 3.5 Les chapitres : apprendre vraiment et avancer dans l'aventure

Chaque monde est un **chapitre** qui fait progresser **en même temps** les compétences réelles de Kenza (celles du moteur adaptatif, § 3.2) et le réveil de Zakaria (fragments → clé → état de la tour, § 3.4). Aucun chapitre ne se termine : on peut y revenir pour toujours ; les fragments arrivent quand les progrès réels arrivent.

**Déroulé type d'un chapitre** (les personnages parlent, réagissent, se déplacent et célèbrent ; toutes les répliques sont **affichées dans une bulle et dites par l'application**, jamais écrites dans les images) :

1. **Départ sur la carte** : Kenza et Luna **marchent** (Luna trottine ou vole) du château jusqu'au lieu, en 3/4 retourné selon le sens (clip `marcher`, plan § 5.7.4) ; Luna : « On va au jardin des lettres ? » ; Kenza : « Oui, on y va ! ».
2. **Arrivée** (première visite : scène S01 à S08) : le gardien **apparaît** (clip `apparition_magique`), salue, présente sa mission ; Kenza s'émerveille et répond une courte phrase.
3. **Activités** : Luna explique la consigne (existant), le gardien réagit dans un coin de l'écran (hoche la tête, sourit, parle quand on le touche) ; Kenza est en bas de l'écran pendant le jeu (expression concentrée, joie quand elle réussit).
4. **Bravo** : Luna, Kenza et le gardien **célèbrent** (clips `joie`, `applaudir`, `danse` selon le nombre d'étoiles, sans jamais classer) ; si un progrès réel est atteint, un fragment arrive (S10).
5. **Clé** (3 fragments) : S11, puis, si l'état de la tour change, la scène de réveil (S12–S14, S16) : **Zakaria réagit** à chaque étape (il sourit, parle en rêvant, bâille, ouvre un œil).
6. **Retour** : Kenza et Luna repartent vers le château ou le lieu suivant proposé par le moteur.

**Quand Kenza se trompe (tous les chapitres)** : rien ne se perd, rien ne recule, aucune scène ne se déclenche (S19). Luna encourage (répliques existantes `incorrect_first`, `incorrect_second`, `encourage_effort`, clip `encouragement`), le gardien fait un petit signe bienveillant (sourire, hochement), Kenza prend l'air de réfléchir (clip `reflexion`), puis l'aide existante se déclenche au deuxième essai. Jamais de son d'échec, de gardien triste, de brume qui revient ni de compte à rebours. La persévérance rapporte une étoile (`starsForActivity`).

| Chapitre | Ce que Kenza apprend vraiment (compétences du moteur) | Ce qui avance dans l'aventure | Qui parle, bouge et réagit | Célébration | Quand Kenza se trompe |
|---|---|---|---|---|---|
| 1. Jardin des lettres | Correspondances lettres-sons (`gpc.*` dans l'ordre CSEN), lecture de mots (`peche_lettres`, `coffres_secrets`, `memory_mots`) | Fragments 1–3 (première activité ; 3 puis 8 correspondances après les voyelles) → **clé 1** ; les fleurs-lettres s'ouvrent | Monsieur Radis arrose, présente les fleurs-lettres (« Cette fleur fait le son [a] ! ») ; Kenza : « Je l'ai trouvée ! » ; Luna explique | Radis lève son arrosoir, les fleurs dansent | Radis : « On regarde encore la fleur ? » ; la fleur reste en bouton, sans faner |
| 2. Forêt des sons | Phonologie : rimes, son d'attaque, son dans le mot, discrimination (`foret_rimes`, `dragon_sons`, `labyrinthe`, `memory_sonore`) | Fragments (5 puis 10 sons entraînés, rimes) → **clé 2** ; les champignons chantent | Pistache mange les bons mots (« Miam, il y a le son [ch] ! ») et a le hoquet ; Kenza rit | Pistache fait des bulles roses, Kenza et Luna dansent | Pistache, gentil : « Pas celui-là, il chatouille ! », sans grimace |
| 3. Gare des syllabes | Structure syllabique et fusion : CV, VC, CVC, syllabe manquante (`train_syllabes`, `bulles`, `mot_disparu`) | Fragments (syllabes inversées puis fermées accessibles, 5 activités) → **clé 3** ; nouveaux wagons sur le quai | Chef Tchou-Tchou siffle le départ ; Kenza lit le mot du train (voix de l'application) ; Luna encourage | Le train part en tchou-tchou, le chef salue de sa casquette | Le chef : « Ce wagon cherche sa place, on essaie l'autre ? » ; le train attend, sans s'impatienter |
| 4. Académie de l'écriture | Tracé des lettres, encodage de syllabes et de mots, phrase (`baguette_tracer`, `dictee_fee`, `atelier_lettres`, `puzzle_phrases`) | Fragments (capitales entraînées ; script et 10 mots écrits) → **clé 4** ; les tableaux s'allument | Fée Virgule montre le tracé avec sa plume ; Kenza trace avec sa baguette (bras `tenir`) | Étincelles de la plume, la fée virevolte | La fée refait le tracé lentement : « Regarde ma plume, à toi ! » |
| 5. Bibliothèque enchantée | Compréhension orale et écrite, chronologie, personnages (`histoires`, `livre_phrases`, `chronologie`) | Fragments (3 histoires ; compréhension et chronologie entraînées) → **clé 5** ; les livres reprennent leurs couleurs | Plume raconte et pose des questions ; Kenza écoute (yeux attentifs), répond | Les livres volent en rond, Plume ouvre ses ailes | Plume : « Écoutons encore ce passage » ; l'histoire se relit, aucune page ne se ferme |
| 6. Village des maths | Nombres, dénombrement, comparaison, décomposition, additions et soustractions, monnaie (`panier_pommes`, `marchand`, `pont_calculs`, `escaliers`, `nombres_chateau`) | Fragments (3 puis 6 compétences entraînées) → **clé 6** ; lanternes et étals | Madame Pomme compte avec Kenza ; Kenza : « Il y en a cinq ! » | Les pommes sautent dans le panier, lanternes allumées | Madame Pomme : « On recompte ensemble, une, deux… » ; aucune pomme ne tombe ni ne se perd |
| 7. Grotte des énigmes | Formes, suites logiques, discrimination fine (`puzzle_geo`, `jardin_suites`, `detective`) | Fragments (formes ou motifs ; les deux et 3 enquêtes) → **clé 7** ; cristaux colorés | Lumi éclaire et cherche avec sa loupe ; Kenza réfléchit (main sous le menton) | Les cristaux s'allument en arc-en-ciel | Lumi : « Hmm, un autre indice ? » ; la lumière reste allumée, la grotte ne s'assombrit jamais |
| 8. Île aux trésors | Premier son, syllabes, **révisions espacées** de tout ce qui a été appris (`chasse_tresor`, révisions du moteur) | Fragments (syllabes ; 5 révisions réussies) → **clé 8** ; le coffre se remplit de perles | Pinçon garde le coffre aux souvenirs et claque des pinces ; Kenza : « Je m'en souviens ! » | Perles qui brillent, Pinçon danse sur le coffre | Pinçon : « Ce souvenir se cache, on le cherche encore ? » ; aucun trésor ne s'en va |
| Château, palais, tour | Consignes (`ordres_reine`), pseudo-mots (`mots_magiques`) | Château restauré pièce par pièce (existant) ; les mots magiques font scintiller la bulle | La Reine (P2) donne les ordres ; Kenza lit les mots magiques à son frère ; Zakaria murmure en rêvant à partir de T2 | Château qui brille, bulle qui scintille | Comme ailleurs : encouragement, rien ne se perd |

**Paroles de Kenza et de Zakaria** : Kenza dit de courtes répliques (6 mots au plus) dans les scènes narratives et aux moments de célébration, jamais pendant une consigne ni à la place d'une réponse de l'enfant (la reconnaissance vocale ne fait jamais avancer l'histoire). Zakaria parle en rêvant à partir de T2 (« Kenza… les jolies fleurs… »), puis normalement après le final. Le choix des voix de Kenza et de Zakaria (voix d'enfant de synthèse, voix enregistrée par la famille, ou Luna qui rapporte leurs paroles) est une **décision ouverte** (`README.md`) ; tant qu'elle n'est pas prise, leurs répliques sont affichées dans leur bulle et lues provisoirement avec la voix existante de l'application ; la bouche du personnage qui parle suit l'amplitude.

---

## 4. Scènes narratives

Règles communes à toutes les scènes :
- Composées dans Flutter à partir des calques livrés (fond, personnages découpés, objets) : déplacements, rotations, mises à l'échelle, fondus, particules. Pas de vidéo.
- Les personnages **parlent** : surtout Luna (synthèse existante, « Kénza » prononcé correctement), mais aussi le gardien du monde, Kenza (courtes exclamations) et Zakaria (en rêvant, puis réveillé) ; voix de Kenza et de Zakaria : décision ouverte (§ 3.5). Une réplique = une phrase courte, 12 mots maximum (6 pour Kenza), à ajouter dans `dialogues.json`, **affichée dans une bulle par Flutter et dite par l'application** ; la bouche du personnage qui parle suit l'amplitude de la voix. Le texte écrit n'est jamais dans les images.
- Les personnages **bougent** dans chaque scène (entrées, marche, sauts, gestes) par les clips communs du rig (`GRAPHICS_INTEGRATION_PLAN.md` § 5.7.4), sans image supplémentaire.
- Toucher l'écran passe au plan suivant ; un bouton « Revoir l'histoire » dans la tour rejoue toutes les scènes déjà vues.
- Avec « animations réduites » (réglage existant) : images fixes en fondu, voix inchangée.
- Une scène n'est jamais lancée quand le plafond quotidien est atteint ; si le temps se termine pendant une scène, la scène finit puis la pause est proposée.

### S00 — Introduction (une seule fois, après l'accueil initial)
Durée totale : 30 s environ, 4 plans.

| Plan | Décor | Personnages, poses, expressions | Luna dit | Durée | Animé |
|---|---|---|---|---|---|
| 1 | Château de Kenza au matin, couleurs un peu pâles (château non restauré) | Kenza 3/4, bras levé, émerveillée ; Luna arrive en volant (pose vol), joie | « Bonjour Kenza ! Je suis Luna, ta licorne magique. » | 6 s | Luna entre par la gauche en arc, crinière qui ondule, étincelles ; nuages qui glissent |
| 2 | Pied de la tour de Zakaria, état T0 | Kenza 3/4, tête levée vers la tour (rotation du calque tête, pas de vue de dos), expression « émerveillée » ; Luna à côté, réflexion | « Regarde, ton frère Zakaria dort dans une bulle de cristal. » | 7 s | Bulle qui monte et descend, petites étoiles « zzz », brume qui tourne lentement |
| 3 | Gros plan sur la bulle | Zakaria endormi, sourire ; Luna en médaillon, parole | « Il fait un beau rêve. Un sort de sommeil s'est posé sur le royaume. » | 8 s | Zakaria respire (léger gonflement), reflets qui glissent sur la bulle |
| 4 | Carte du royaume, les huit mondes scintillent l'un après l'autre | Kenza et Luna au château, joie | « Dans chaque monde, en jouant, on réveille un morceau du sort. On y va ? » | 9 s | Scintillement séquentiel des 8 lieux, chemin qui se dessine |

### S01 à S08 — Arrivée dans chaque monde (première visite, `seenWorlds`)
Durée : 8–10 s, 2 plans : (1) Kenza et Luna arrivent, (2) le gardien les salue. Décor = fond du monde dans le thème choisi.

| Scène | Monde | Gardien : pose, expression | Luna dit (plan 1 / plan 2) | Animé |
|---|---|---|---|---|
| S01 | Jardin des lettres | Monsieur Radis, arrosoir levé, sourire | « Voici le jardin des lettres ! » / « Monsieur Radis fait pousser des lettres. Aidons-le ! » | Fleurs qui se balancent, gouttes d'eau, papillons |
| S02 | Forêt des sons | Pistache sort de derrière un arbre, hoquet (bulle rose), joie | « Écoute… la forêt chante ! » / « C'est Pistache, le bébé dragon. Il adore les sons. » | Notes qui flottent, feuilles, bulle rose qui monte et éclate |
| S03 | Gare des syllabes | Chef Tchou-Tchou, bras levé avec son sifflet, parle | « Tchou tchou ! La gare des syllabes ! » / « Le chef de gare a besoin de wagons bien rangés. » | Fumée en petits nuages ronds, horloge, locomotive qui entre |
| S04 | Académie de l'écriture | Fée Virgule, plume-baguette tendue, sourire | « Bienvenue à l'académie de magie ! » / « La fée Virgule t'apprend à écrire avec ta baguette. » | Ailes de la fée qui battent, traînée d'étincelles |
| S05 | Bibliothèque enchantée | Plume la chouette, aile levée, lunettes, sourire | « Chut… c'est la bibliothèque enchantée. » / « Plume connaît toutes les histoires du royaume. » | Livres qui volent doucement vers les étagères, bougies |
| S06 | Village des maths | Madame Pomme derrière son étal, salut, joie | « Le village des mathématiques ! » / « Madame Pomme compte ses pommes. Tu l'aides ? » | Auvent qui ondule, pommes qui roulent, pièces qui brillent |
| S07 | Grotte des énigmes | Lumi la luciole, loupe, lumière qui pulse, sourire | « Oh, la grotte des énigmes ! » / « Lumi éclaire le chemin. Elle aime les mystères. » | Cristaux qui s'allument, lumière de Lumi qui pulse |
| S08 | Île aux trésors | Pinçon le crabe sur le coffre, pinces qui claquent, joie | « Ahoy, l'île aux trésors ! » / « Pinçon garde le coffre aux souvenirs. » | Vagues, palmier, sable qui scintille |

Kenza dans ces scènes : 3/4, elle **arrive en marchant** avec Luna depuis le bord de l'écran (clip `marcher`), expression « surprise » (émerveillée) au plan 1, « joie » au plan 2, bras qui salue ; elle répond au gardien par une courte réplique (« Bonjour ! », « D'accord, on t'aide ! »). Le gardien entre par le clip `apparition_magique`.

### S09 — Retour de Luna (début de chaque séance)
Remplace l'accueil actuel (`welcome_*`, `welcome_back`) par une version narrative courte.
- Décor : carte du royaume (écran d'accueil), tour visible dans son état actuel.
- Luna en bas de l'écran, pose debout, « parole », puis « joie ».
- Luna dit, selon l'état : « Te revoilà, Kenza ! On continue l'aventure ? » ; ou, s'il y a du nouveau depuis la dernière fois : « Regarde la tour : il y a moins de brume ! ». **Jamais** de remarque sur le temps passé loin du jeu.
- Durée : 3–5 s. Animé : Luna sautille, la tour scintille une fois, la suggestion du moteur s'affiche (carte de suggestion existante).

### S10 — Fragment trouvé (après l'écran « Bravo »)
- Décor : écran de résultat de l'activité, assombri légèrement (voile clair, pas noir).
- Un éclat de cristal sort de l'activité, tourne et vole vers l'icône du monde sur un petit médaillon (3 emplacements : 1, 2 ou 3 fragments).
- Luna, pose « joie » : « Un morceau du sort ! » (fragment 1 ou 2) ; « Le troisième morceau ! » (fragment 3). Kenza saute de joie et applaudit (clips `joie`, `applaudir`) ; Kenza : « Encore un ! ».
- Durée : 3 s. Animé : rotation de l'éclat, traînée d'étincelles, remplissage du médaillon.

### S11 — Clé de cristal obtenue (3 fragments réunis)
- Décor : fond du monde, puis vue de la tour.
- Plan 1 (4 s) : les 3 fragments se rassemblent et forment une clé ; le gardien du monde applaudit (pose salut, « joie »). Luna : « Les trois morceaux font une clé ! »
- Plan 2 (5 s) : la clé s'envole vers la tour sur la carte et entre dans la brume. Luna : « Elle part réveiller Zakaria. »
- Si cette clé fait changer l'état de la tour (passage à T1, T2, T3 ou T4), enchaîner la scène de réveil correspondante (S12–S14 ou S16).
- Animé : fusion des fragments (mise à l'échelle + flash doux), vol en courbe, brume qui recule.

### S12 — Réveil, étape 1 (passage à T1, 2 clés)
- Décor : intérieur du sommet de la tour, bulle au centre.
- Zakaria endormi, « serre son coussin », sourire ; Kenza 3/4, main sur le cœur, expression « tendresse » ; Luna, joie.
- Luna : « La bulle devient toute claire. On voit son sourire ! »
- Durée : 8 s. Animé : la bulle passe de laiteuse à translucide (fondu du calque « voile »), brume qui descend, une fenêtre s'allume.

### S13 — Réveil, étape 2 (passage à T2, 4 clés)
- Même décor ; bulle transparente avec reflets arc-en-ciel.
- Zakaria « parle en dormant » (expression `dort_murmure`), une bulle de rêve montre Kenza et Luna (petites silhouettes) ; Kenza rit ; Luna rit.
- Luna : « Il parle en rêvant… il rêve de toi ! »
- Durée : 9 s. Animé : bulle de rêve qui grossit, lianes fleuries qui poussent le long des fenêtres.

### S14 — Réveil, étape 3 (passage à T3, 6 clés)
- Même décor ; Pompon, le petit nuage, flotte au-dessus de la tour (première apparition).
- Zakaria bâille (`baille`), ouvre un œil (`oeil_ouvert`), le referme en souriant ; Kenza, expression « émerveillée » ; Luna, joie.
- Luna : « Il a ouvert un œil ! Il est presque réveillé. »
- Durée : 10 s. Animé : bâillement (échelle de la tête), drapeaux qui se lèvent, la bulle monte et descend plus vite.

### S15 — Objet magique (maîtrise d'une compétence)
- Décor : tour, rebord de fenêtre.
- L'objet magique du monde apparaît dans un halo et se pose sur son emplacement ; le gardien du monde en médaillon, sourire.
- Luna : « Tu sais vraiment bien le faire ! Voici l'arrosoir des lettres. » (nom de l'objet variable)
- Durée : 4 s. Animé : halo pulsé, l'objet tourne une fois.
- Précision : cette scène peut arriver des jours après le jeu concerné (la maîtrise exige plusieurs séances et des contenus validés) ; c'est normal.

### S16 — Final (8 clés)
Durée totale : 40 s environ, 5 plans, jamais interrompue par la pause (elle passe avant).

| Plan | Décor | Personnages | Luna dit | Durée | Animé |
|---|---|---|---|---|---|
| 1 | Carte : la 8e clé vole vers la tour | Kenza et Luna au pied de la tour, émerveillées | « La huitième clé ! » | 6 s | Vol de la clé, les 7 autres clés apparaissent autour de la tour et tournent |
| 2 | Sommet de la tour | Bulle irisée ; Zakaria endormi ; Kenza main sur le cœur, expression « tendresse » | « Écoute… » | 6 s | Les 8 clés touchent la bulle, la bulle vibre doucement |
| 3 | Même décor | La bulle éclate en bulles de savon ; Zakaria s'étire (pose debout, bras haut, rire) | — (son de bulles, musique joyeuse) | 8 s | Particules de bulles, Zakaria descend en douceur |
| 4 | Même décor | Zakaria 3/4 gauche, bras tendu, sourire ; Kenza 3/4 droite, main tendue : ils se donnent la main et sautent de joie | Zakaria (voix à valider, sinon Luna) : « Merci, petite sœur ! Tu as appris plein de choses ! » | 10 s | Saut des deux enfants, confettis, Luna qui vole en cercle |
| 5 | Tour lumineuse, Pompon le nuage confus puis souriant | Pompon « rire », tout le monde rit | « C'était la berceuse de Pompon, trop douce ! » (si la révélation est validée) | 10 s | Pompon passe à l’expression « rire » et devient nuage-oreiller, feu d'artifice (décoration existante `fireworks`) |

Après le final : diplôme « Réveil de Zakaria » (même mécanisme que `dip_castle`) et nouveau trophée.

### S17 — Après le final
- **Le jeu continue à l'identique** : toutes les activités restent, le moteur continue (CP puis CE1). La tour devient la chambre de Zakaria, que l'on peut visiter.
- **Zakaria devient second compagnon** : il peut apparaître en médaillon pour proposer un « défi du grand frère » (s'appuie sur la quête du jour, à créer).
- **Saison 2 (CE1, à écrire plus tard)** : Zakaria montre une carte au-delà du royaume, avec de nouveaux mondes liés aux compétences CE1 du référentiel : `gpc.ill`, `gpc.oin`, `gpc.ien`, `gpc.w`, `rule.ent_verbal` (lecture) ; `math.addition_100`, `math.soustraction_100`, `math.multiplication`, `math.nombres_1000` (maths). Idées de lieux : l'Observatoire des grands nombres, le Port des mots longs, la Ruche des multiplications. Même règle : on ouvre tout, les clés récompensent.
- Scène de transition (12 s) : Zakaria déplie la carte ; Luna : « Et si on allait voir plus loin, tous les trois ? »

### S18 — Pause et fin de séance (complète l'existant `pause_suggest`, `session_cap_reached`)
- Décor : château le soir, ciel doux.
- Luna couchée sur un nuage (pose couchée), yeux fermés en souriant ; Kenza fait coucou.
- Luna : « On se repose. Le royaume nous attend, tout est bien gardé. »
- Durée : 5 s. Animé : étoiles qui s'allument, Luna respire.
- Ne pas associer la pause au sommeil de Zakaria (éviter « toi aussi tu vas dormir comme lui »).

### S19 — Erreur (micro-scène, pendant le jeu)
- Aucune conséquence dans l'histoire. Luna « encouragement » avec les répliques existantes (`incorrect_first`, `incorrect_second`, `encourage_effort`) ; le gardien du monde sourit et hoche la tête ; Kenza prend l'air de réfléchir (clip `reflexion`), jamais l'air triste. Aide existante au deuxième essai ; pas de limite de temps.
- Interdit : le gardien triste, la brume qui revient, un fragment qui tremble ou s'éteint.

---

## 5. Personnages

### 5.1 Principaux
| Personnage | Rôle |
|---|---|
| **Princesse Kenza** (5 ans) | Héroïne, personnalisable (robe, couronne, baguette, coiffure, accessoires) ; ses traits naturels, son teint et la couleur de ses cheveux sont conservés et ne se personnalisent pas (décision de Marwen du 17/12). L'enfant joue Kenza : elle ne parle jamais à la place de l'enfant pendant les exercices ; dans les scènes, elle dit de courtes répliques (§ 3.5). |
| **Prince Zakaria** (grand frère) | Endormi dans la bulle, puis réveillé ; second compagnon après le final. Apparence (référence du parent) : nettement plus grand que Kenza, lunettes à fine monture transparente, cheveux bruns courts, tenue de prince bleu roi et or, cape bleue doublée violet, blason à couronne sur l'épaule, ceinture de cuir à boucle dorée ; endormi, ses lunettes sont un peu de travers. Âge apparent à confirmer par Marwen. |
| **Luna** | Licorne blanche « peluche » en 3D, grands yeux violets brillants, crinière et queue rose et lavande, corne dorée torsadée, fleur rose à l'oreille, collier doré à cœur violet. Licorne magique qui parle : guide, explique les missions (`intro` de chaque activité), encourage, raconte. Humeurs existantes : `idle`, `talking`, `listening`, `thinking`, `happy`, `celebrating`, `encouraging`, `sleeping`. Personnalisable (5 couleurs, 6 accessoires). |

### 5.2 Gardiens des mondes et personnages secondaires
| Personnage | Lieu | Rôle | Origine |
|---|---|---|---|
| Monsieur Radis (radis jardinier, arrosoir) | Jardin des lettres | Accueille, fait pousser les fleurs-lettres, applaudit les clés | histoire `h_11` |
| Pistache (bébé dragon vert, hoquet de bulles roses) | Forêt des sons | Mange les mots qui contiennent le son (`dragon_sons`), joue dans la forêt | histoires `h_10`, `h_14` |
| Chef Tchou-Tchou (blaireau chef de gare, casquette, sifflet) | Gare des syllabes | Donne le départ du train des syllabes | nouveau |
| Fée Virgule (fée de l'écriture, plume-baguette) | Académie | Montre le tracé (remplace ou accompagne la baguette de `baguette_tracer`), dicte (`dictee_fee` = « La dictée de la fée ») | nouveau (la fée de la dictée existe dans les textes) |
| Plume (chouette bibliothécaire, lunettes) | Bibliothèque | Présente les histoires | histoire `h_12` |
| Madame Pomme (hérissonne marchande) | Village des maths | Tient l'étal du `marchand`, remplit le `panier_pommes` | nouveau (le « marchand du château » existe) |
| Lumi (luciole détective, loupe) | Grotte des énigmes | Éclaire, présente `detective` et les suites | nouveau |
| Pinçon (crabe) | Île aux trésors | Garde le coffre aux souvenirs (révisions) | histoire `h_13` |
| Étincelle (petite étoile) | Palais des récompenses | Hôtesse de la boutique et des trophées | histoire `h_08` |
| Pompon (petit nuage) | Tour | Apparaît en T3 ; révélation finale facultative | histoire `h_09` |
| La Reine (P2) | Château | Donne les consignes de `ordres_reine` | Rôle à valider par Marwen (maman-reine ou reine des fées) |
| Marina (sirène, P2) | Île aux trésors | Invitée | histoires `h_05`, `h_13` |

Personnages des histoires seulement (illustrations de couverture, P2) : Noisette l'écureuil, la fée Flocon, Mila, Lou, Lina, Toto, la Tortue, les lutins.

---

## 6. Règles de bienveillance

1. **Erreurs** : jamais de son d'échec, de croix rouge plein écran, de vie perdue ni de recul dans l'histoire. Luna encourage (répliques existantes) ; la persévérance rapporte même une étoile (`starsForActivity`).
2. **Rien ne se perd** : étoiles, fragments, clés, objets, parties du château restent acquis pour toujours. Pas d'objet qui expire, pas de série de jours qui se casse.
3. **Pas de blocage** : tous les mondes ouverts dès le début ; aucune activité réservée aux détenteurs d'une clé ; le parent peut désactiver un domaine sans bloquer l'histoire (clé offerte, § 3.3).
4. **Temps** : on garde les réglages existants (séance de 15 min par défaut, plafond quotidien de 30 min par défaut, pause de 20 min, « À demain »). Pas de scène-cliffhanger avant la pause ; pas de « reviens vite » ; pas de notification.
5. **Pas d'addiction** : pas de récompense aléatoire (déjà la règle de `rewards.dart` : « jamais de tirage au sort »), pas de coffre surprise payant, pas d'achat en argent réel, pas de publicité, pas de classement, pas de chronomètre (les trophées ne récompensent jamais la vitesse).
6. **Pression** : phrases interdites dans les répliques — « Zakaria compte sur toi », « dépêche-toi », « il est triste », « tu n'as pas réussi », « ça fait longtemps ». Zakaria ne souffre jamais, il rêve.
7. **Honnêteté pédagogique** : les clés suivent l'entraînement réel, les objets magiques la maîtrise réelle ; aucune récompense narrative n'est donnée pour du jeu « vide » (sauf le premier fragment de chaque monde, qui récompense la découverte).
8. **Reconnaissance vocale** : ne sert jamais à noter ni à faire avancer l'histoire (règle existante).
9. **Animations réduites** respectées dans toutes les scènes ; toutes les scènes peuvent être passées d'un toucher.

---

## Annexe — Alternative écartée : « prisonnier de la tour »

Écartée le 17/12 (narration validée : sommeil enchanté). Aucune ressource n'est inventoriée pour elle. Texte d'origine :

Zakaria est enfermé dans sa tour derrière une porte magique à huit serrures ; chaque monde donne une clé qui ouvre une serrure. Même structure (huit clés, mêmes déclencheurs) et mêmes écrans, seuls changent les visuels de la tour (serrures au lieu de la bulle) et quelques répliques.
**Raison** : l'idée d'enfermement est plus inquiétante pour un enfant de 5 ans (« qui l'a enfermé ? », « il a peur ? ») et elle appelle un geôlier. Si Marwen la choisit : pas de geôlier, porte « coincée par magie », Zakaria joue tranquillement derrière la fenêtre et fait coucou.
