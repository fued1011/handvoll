#!/usr/bin/env python3
"""Wertet aufgezeichnete Proben aus: python3 game/tools/auswertung.py proben/*.jsonl"""
import json, sys, statistics
from collections import Counter

ART = {}
try:
    L = json.load(open(__file__.rsplit("/tools/", 1)[0] + "/content/lagen.json"))
    ART = {k: v["art"] for k, v in L.items()}
except Exception:
    pass

def kern(name):
    return name.split("*")[0].split("+")[0]

def lauf(path):
    ev = [json.loads(z) for z in open(path) if z.strip()]
    if not ev:
        return
    start = ev[0]; ende = next((e for e in ev if e["art"] == "ende"), None)
    zuege = [e for e in ev if e["art"] == "zug"]
    tage = [e for e in ev if e["art"] == "tag_beendet"]
    print(f"\n== {path}  Stand {start.get('stand','?')}  {start.get('zeit','')}")
    letzter = ev[-1]
    print(f"   Dauer {letzter['t']/60:.1f} min, {len(tage)} Tage beendet, {len(zuege)} Züge"
          + (f", {'gewonnen' if ende['gewonnen'] else 'verloren'}, Wertung {ende['wertung']}, Tote {ende['tote']}" if ende else ", nicht zu Ende gespielt"))
    if tage:
        print(f"   Züge je Tag {len(zuege)/len(tage):.1f}; Bedenkzeit je Zug Median {statistics.median([z['sek'] for z in zuege]) if zuege else 0:.1f} s; "
              f"Tag gesamt Median {statistics.median(_tagdauer(ev)):.0f} s")
    wohin = Counter(ART.get(z["auf"], "?") for z in zuege)
    print("   Züge nach Sorte: " + ", ".join(f"{k} {v}" for k, v in wohin.most_common()))
    gespielt = Counter(kern(z["wer"]) for z in zuege)
    liegen = Counter(kern(n) for t in tage for n in t["nicht_gespielt"])
    print("   gespielt / auf der Hand liegen gelassen:")
    for k in sorted(set(gespielt) | set(liegen), key=lambda k: -(gespielt[k] + liegen[k])):
        ges = gespielt[k]; lie = liegen[k]
        print(f"      {k:12s} {ges:3d} / {lie:3d}   ({100*ges/max(1,ges+lie):.0f} % gespielt)")
    wunden = Counter(kern(e["getroffen"]) for e in ev if e["art"] == "wahl_wunde")
    if wunden:
        print("   Wunden gewählt für: " + ", ".join(f"{k} {v}" for k, v in wunden.most_common()))
    zuzug = [e for e in ev if e["art"] == "wahl_zuzug"]
    if zuzug:
        print("   Zuzug: " + "; ".join(f"Tag {e['lage_des_spiels']['tag']}: {e['genommen'] or 'abgelehnt'} aus {'/'.join(e['angebot'])}" for e in zuzug))
    for art, text in (("wahl_ausbildung", "Ausbildung"), ("wahl_wer_lernt", "bekommt"), ("wahl_meister", "Meister")):
        for e in ev:
            if e["art"] == art:
                print(f"   Tag {e['lage_des_spiels']['tag']}: {text} {e.get('genommen') or e.get('wer')}" + (f" ({e['ausbildung']})" if art == "wahl_wer_lernt" else ""))
    verfallen = Counter(b["k"] for e in ev if e["art"] == "abend" for b in e["bericht"] if b["art"] == "verfallen")
    if verfallen:
        print("   ungenutzt verfallen: " + ", ".join(f"{k} {v}" for k, v in verfallen.most_common()))
    feuer = Counter(kern(t["feuer"]) for t in tage if t["feuer"])
    if feuer:
        print("   am Feuer: " + ", ".join(f"{k} {v}" for k, v in feuer.most_common()))

def _tagdauer(ev):
    out = []; t0 = None
    for e in ev:
        if e["art"] == "morgen":
            t0 = e["t"]
        elif e["art"] == "tag_beendet" and t0 is not None:
            out.append(e["t"] - t0)
    return out or [0]

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print(__doc__); sys.exit(1)
    for p in sys.argv[1:]:
        lauf(p)
