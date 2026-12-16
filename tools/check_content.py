#!/usr/bin/env python3
"""Contrôle des référentiels de contenus du Royaume de Kenza.

Usage : python3 tools/check_content.py [dossier_contenus]
Code retour non nul si une erreur bloquante est trouvée.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent / "assets" / "content"
errors: list[str] = []
warnings: list[str] = []


def load(name):
    p = ROOT / name
    if not p.exists():
        warnings.append(f"{name} absent")
        return None
    try:
        return json.loads(p.read_text(encoding="utf-8"))
    except json.JSONDecodeError as e:
        errors.append(f"{name}: JSON invalide ({e})")
        return None


cur = load("curriculum.json")
units = {u["token"]: u for u in cur["units"]} if cur else {}
skills = {s["id"]: s for s in cur["skills"]} if cur else {}
order = {s["id"]: s["order"] for s in cur["skills"]} if cur else {}

for s in skills.values():
    for p in s.get("prerequisites", []):
        if p not in skills:
            errors.append(f"compétence {s['id']}: prérequis inconnu {p}")
    for c in s.get("confusables", []):
        if c not in skills:
            errors.append(f"compétence {s['id']}: confusable inconnu {c}")


def check_gpcs(kind, item):
    text = item["text"]
    g = item.get("gpcs", "")
    toks = [t for t in re.split(r"[./]", g) if t]
    letters = ""
    req = set()
    for t in toks:
        u = units.get(t)
        if not u:
            errors.append(f"{kind} {item['id']} ({text}): unité inconnue « {t} »")
            return None
        letters += u["letters"]
        req.add(u["skill"])
    if letters != text.lower().replace("'", "").replace("-", "").replace(" ", ""):
        errors.append(f"{kind} {item['id']}: règle d'or violée « {letters} » ≠ « {text} »")
    return req


def ids_unique(name, items):
    seen = set()
    for it in items:
        if it["id"] in seen:
            errors.append(f"{name}: id dupliqué {it['id']}")
        seen.add(it["id"])


words = load("words.json") or []
words_sent = load("words_sentences.json") or []  # mots complémentaires des phrases et histoires
pseudo = load("pseudowords.json") or []
sentences = load("sentences.json") or []
stories = load("stories.json") or []
dialogues = load("dialogues.json") or []

ids_unique("words", words + words_sent)
ids_unique("pseudowords", pseudo)
ids_unique("sentences", sentences)
ids_unique("stories", stories)

texts = set()
for w in words:
    if w["text"] in texts:
        errors.append(f"mot dupliqué « {w['text']} »")
    texts.add(w["text"])
    if w.get("status") not in ("auto", "human"):
        errors.append(f"mot {w['id']}: status invalide")
    check_gpcs("mot", w)
for w in words_sent:
    if w["text"] in texts:
        errors.append(f"mot complémentaire « {w['text']} » déjà présent dans words.json")
    texts.add(w["text"])
    if w.get("status") not in ("auto", "human"):
        errors.append(f"mot {w['id']}: status invalide")
    check_gpcs("mot", w)
for p in pseudo:
    if p["text"] in texts:
        errors.append(f"pseudo-mot « {p['text']} » est aussi un mot réel de la banque")
    check_gpcs("pseudo-mot", p)

lex = {w["text"].lower() for w in words + words_sent}
for s in sentences:
    q = s.get("question")
    if q and not (0 <= q["answer"] < len(q["choices"])):
        errors.append(f"phrase {s['id']}: réponse hors des choix")
    for w in s.get("words", []):
        if w.lower() not in lex:
            warnings.append(f"phrase {s['id']}: mot « {w} » absent de words.json (déchiffrabilité non calculable)")

for st in stories:
    for q in st.get("questions", []):
        if not (0 <= q["answer"] < len(q["choices"])):
            errors.append(f"histoire {st['id']}: réponse hors des choix")

n_dlg = sum(len(v) for v in dialogues.values()) if isinstance(dialogues, dict) else len(dialogues)
print(f"Unités: {len(units)}  Compétences: {len(skills)}  Mots: {len(words)} (+{len(words_sent)} compl.)  Pseudo-mots: {len(pseudo)}  "
      f"Phrases: {len(sentences)}  Histoires: {len(stories)}  Répliques: {n_dlg}")
uniq_warn = sorted(set(warnings))
print(f"{len(errors)} erreur(s), {len(uniq_warn)} avertissement(s)")
for e in errors:
    print("ERREUR", e)
for w in uniq_warn[:200]:
    print("avert.", w)
sys.exit(1 if errors else 0)
