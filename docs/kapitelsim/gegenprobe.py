"""Gegenproben: dieselben Kapitel mit weniger Handlungen oder stärkeren Gefahren. Aufruf: python3 gegenprobe.py <ordner>"""
import sys, glob, os
from auswertung import lies, mw, pct, tab, frei_w, frei_f, satz, ALL

NAME = {"HVACT4": "Entwurf: 4 Handlungen", "HVACT3": "3 Handlungen", "HVACT2": "2 Handlungen", "HVGMUL150": "Gefahren ×1,5", "HVOHNEFEUER1": "ohne Feuerplatz",
        "HVACT3HVOHNEFEUER1": "3 Handlungen, ohne Feuerplatz", "HVMEHR3": "zwölf statt neun Menschen", "HVMEHR3HVOHNEFEUER1": "zwölf Menschen, ohne Feuerplatz"}
ordner = sys.argv[1]
print("## Gegenproben\n\n### G1 · Winter (Start gemischt, beide Wege, drei Pläne zusammen)\n")
z = []
for k, name in NAME.items():
    p = os.path.join(ordner, f"g_w_{k}.csv")
    if not os.path.exists(p): continue
    R = lies([p])
    for hs in (ALL, 0b1000000011, 0):
        for p2, sn in (("S", "mit Senta"), ("T", "ohne Senta")):
            x = [r for r in R if r["hs"] == hs and r["p2"] == p2]
            if not x: continue
            z.append([name, satz(hs), sn, len(x), pct(mw(r["ok"] for r in x)), f"{mw(frei_w(r) for r in x):.2f}", pct(mw(r["g"]("Heer") for r in x)),
                      f"{mw(r['wd'] for r in x):.1f}", f"{mw(r['wh'] for r in x):.1f}", f"{mw(r['tote'] for r in x):.2f}", f"{mw(r['gesund'] for r in x):.1f}"])
tab(["Variante", "Häuser", "Dorf", "Läufe", "überlebt", "freiwillige Erfolge (von 4)", "Heer vertrieben", "Wunden Gefahr", "Wunden Hunger", "Tote", "Gesunde am Ende"], z)
print("### G2 · Frühling (alle Dörfer, Start gemischt)\n")
z = []
for k, name in NAME.items():
    p = os.path.join(ordner, f"g_f_{k}.csv")
    if not os.path.exists(p): continue
    R = [r for r in lies([p]) if r["dm"] == 2]
    for plan in ("Versorgung", "Baugewinn", "Schonung"):
        x = [r for r in R if r["plan"] == plan]
        z.append([name, plan, len(x), pct(mw(r["ok"] for r in x)), f"{mw(frei_f(r) for r in x):.2f}", pct(mw(r["g"]("Hauptmann") for r in x)),
                  f"{mw(r['wd'] for r in x):.1f}", f"{mw(r['wh'] for r in x):.1f}", f"{mw(r['tote'] for r in x):.2f}"])
tab(["Variante", "Plan", "Läufe", "überlebt", "Ortsgewinne (von 5)", "Hauptmann los", "Wunden Gefahr", "Wunden Hunger", "Tote"], z)

h12 = sorted(glob.glob(os.path.join(ordner, "h12_*.csv")))
if h12:
    from auswertung import HN, se
    R = lies(h12)
    key = lambda r: (r["seed"], r["way"], r["plan"])
    base = {key(r): r for r in R if r["hs"] == ALL}
    print("### G3 · Jedes Haus einzeln im Dorf mit zwölf Menschen (Start gemischt, gepaart)\n")
    z = []
    for h in range(10):
        ab = {key(r): r for r in R if r["hs"] == ALL & ~(1 << h)}
        ks = [k for k in base if k in ab]
        df = [frei_w(base[k]) - frei_w(ab[k]) for k in ks]
        dw = [(ab[k]["wd"] + ab[k]["wh"]) - (base[k]["wd"] + base[k]["wh"]) for k in ks]
        z.append([HN[h], len(ks), f"{mw(base[k]['poss'][h] for k in ks):.1f}", f"{mw(base[k]['used'][h] for k in ks):.1f}", pct(mw(base[k]["log"] != ab[k]["log"] for k in ks)),
                  f"{mw(df):+.2f} ± {se(df):.2f}", f"{mw(dw):+.2f} ± {se(dw):.2f}"])
    tab(["Haus", "Paare", "Tage möglich", "Tage genutzt", "Verlauf anders ohne", "freiwillige Erfolge verloren ohne", "Wunden mehr ohne"], z)
