"""Auswertung bestehender Handvoll-Proben. Python 3, keine Zusatzpakete."""
from collections import Counter
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
BASIC = {"knecht", "tageloehner"}

def name(value):
    return re.split(r"[+*]", value)[0]

def audit(rows):
    seen = set()
    first_full = None
    offers = Counter()
    growth = Counter()
    learn = Counter()
    for i, ev in enumerate(rows):
        if not ev["art"].startswith("wahl_") or ev["art"] == "wahl_wunde":
            continue
        kind = ev["art"][5:]
        day = ev["lage_des_spiels"]["tag"]
        offers[kind] += 1
        if kind == "zuzug":
            if seen.issuperset(ev["angebot"]):
                offers["nur_bekannt"] += 1
            seen.update(ev["angebot"])
            if len(seen)==16 and first_full is None:
                first_full = day
            offers["angenommen"] += bool(ev["genommen"])
        if kind == "tausch":
            offers["ersetzt"] += bool(ev["geht"])
        if kind == "kerbe":
            growth[name(ev["wer"]), ev["wert"]] += 1
        if kind == "ausbildung":
            offers["kraeftig_angeboten"] += "kraeftig" in ev["angebot"]
        if kind not in {"zuzug", "wer_lernt", "kerbe"}:
            continue
        who = name(ev.get("wer", ev.get("genommen","")))
        if kind == "wer_lernt":
            learn[ev["ausbildung"]] += 1
        if not who or who in BASIC:
            continue  # Keine eindeutige ID bei mehreren gleichnamigen Einfachen.
        later = rows[i+1:]
        moves = [r for r in later if r["art"]=="zug" and name(r["wer"])==who]
        master = any(r["art"]=="wahl_meister" and name(r["genommen"])==who
                     for r in later)
        print(day,kind,who,ev.get("ausbildung",ev.get("wert","")),len(moves),
              [r["auf"] for r in moves] if len(moves)<=1 else "", "Meister" if master else "")
    print("Gesehen",len(seen),"alle 16 ab Tag",first_full)
    print(offers, growth, learn)

def reach(n, draws):
    miss = 1.0
    for i in range(draws):
        miss *= 1 - 3/(n-i)
    return [round(n*miss**r*(1-miss),2) for r in range(3)], round(100*(1-miss),1)

if __name__ == "__main__":
    for start in ["15-38-15","16-25-44","19-43-54"]:
        print(start)
        path = ROOT/"proben"/f"lauf_2026-12-15T{start}.jsonl"
        audit([json.loads(l) for l in path.read_text(encoding="utf-8").splitlines() if l])
    for n, draws in [(16,12),(31,12),(31,10),(31,8)]:
        print(n,draws,reach(n,draws))
