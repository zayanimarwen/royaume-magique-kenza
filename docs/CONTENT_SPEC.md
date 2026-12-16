# Spécification des contenus (référentiels JSON)

Tous les contenus vivent dans `assets/content/` (JSON UTF-8, versionnés). Le code UI ne contient aucun contenu pédagogique en dur.

## 1. `curriculum.json`

- `units` : unités graphémiques utilisables dans la décomposition des mots. Chaque unité a un `token` (identifiant unique), les `letters` écrites, la compétence `skill` qu'elle exige, et un `type` (`vowel`, `consonant`, `silent`).
- `skills` : graphe de compétences. `kind` ∈ `gpc` (correspondance graphème-phonème), `rule` (règle contextuelle), `struct` (structure syllabique), `phono`, `write`, `comp`, `math`. `order` = ordre d'introduction par défaut (CSEN note n°14 pour la lecture), modifiable par le parent dans l'application.

## 2. Notation de décomposition (`gpcs`)

Un mot est décrit par la suite de ses unités, séparées par `.`, avec `/` aux frontières de syllabes écrites.

| Notation | Sens | Exemple |
|---|---|---|
| `ch` | unité standard | `ch.a.t#` = chat |
| `t#`, `s#`, `x#`, `d#`, `p#`, `z#`, `c#`, `g#`, `ts#`, `ds#` | consonne(s) muette(s) finale(s) | `r.i.z#` |
| `e#`, `es#` | e muet final (ou `es` muet final) | `l.u/n.e#` |
| `e=è` | lettre e prononcée è (mer, elle, bec) | `m.e=è.r` |
| `et#` | -et final prononcé è | `j.ou/e=è.t#`… préférer `et#` : `j.ou/et#` |
| `s=z` | s entre deux voyelles prononcé z | `r.o/s=z.e#` |
| `c=s` | c devant e/i/y prononcé s | `c=s.i/t.r.on` |
| `g=j`, `ge=j` | g doux | `g=j.i/r.a/f.e#` |
| `en=in` | en dans -ien | `ch.i.en=in` |
| `y=j` | y consonne (yaourt) | `y=j.a.ou.r.t#` |
| `ent#` | -ent verbal muet | `ch.an/t.ent#` |
| `h` | h muet | `h.i/b.ou` |

Les lettres doubles s'écrivent avec l'unité double quand elles sont dans la même syllabe écrite (`b.u.ll.e#` est interdit car `bul/le`) : on coupe `b.u.l/l.e#`. Les unités `ll`, `mm`, `nn`, `pp`, `tt`, `ff`, `rr`, `ss`, `dd`, `cc`, `gg` existent pour les cas où l'on ne coupe pas (rare).

**Règle d'or** : la concaténation des `letters` de toutes les unités doit redonner exactement l'orthographe du mot (sans les `.` et `/`). Un test automatique le vérifie, ainsi que l'existence de chaque unité.

## 3. `words.json`

```json
{"id":"w_chat","text":"chat","gpcs":"ch.a.t#","picture":"chat","category":"animal","level":"GS","status":"auto"}
```
- `picture` : clé d'illustration (facultative) ; seuls les mots imageables en ont une.
- `status` : `auto` (rédigé par l'IA, contrôlé automatiquement, **non validé par un humain**) ou `human` (validé par le parent). Seuls les items `human` comptent dans le calcul de maîtrise.

## 4. `pseudowords.json`

```json
{"id":"p_lifo","text":"lifo","gpcs":"l.i/f.o","ipa":"lifo","status":"auto"}
```
Pseudo-mots prononçables, sans homophone d'un mot réel courant, orthographe régulière. `ipa` sert au rendu audio exact (Piper accepte une entrée phonétique).

## 5. `sentences.json`

```json
{"id":"s_001","text":"Le chat a vu la lune.","words":["le","chat","a","vu","la","lune"],"question":{"prompt":"Qui a vu la lune ?","choices":["le chat","le loup","la vache"],"answer":0},"level":1,"status":"auto"}
```

## 6. `stories.json`

Histoires originales, chacune avec pages (texte + clé de scène), questions de compréhension (explicites, inférences, personnages, actions) et liste d'événements à remettre en ordre.

## 7. `dialogues.json`

Répliques de Luna par contexte (`welcome`, `correct`, `incorrect_first`, `hint`, `pause`, `session_end`, …). Variables autorisées : `{name}` (prénom de l'enfant), `{companion}`, `{sound}`, `{stars}`, `{world}`.

## 8. Contrôle

`dart test test/content` et `python3 tools/check_content.py` vérifient : JSON valide, identifiants uniques, règle d'or, déchiffrabilité calculée, phrases dont tous les mots existent, réponses dans les choix, absence de doublons.
