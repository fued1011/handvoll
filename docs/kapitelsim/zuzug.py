"""Entwurfsrunde Zuzug und Einfache. Aufruf: python3 zuzug.py <ordner>"""
import sys, os, math
from collections import defaultdict
from auswertung import mw, pct, tab
from jahr import lies

O = sys.argv[1]
VAR = [("basis", "A · heute"), ("bes2", "B · Besondere essen für zwei"), ("zaeh", "C · Einfache arbeiten auch verwundet"), ("hausknecht", "D · jedes Haus braucht einen Einfachen"),
       ("bes2_zaeh", "B + C"), ("bes2_hausknecht", "B + D"), ("zaeh_hausknecht", "C + D"), ("alle3", "B + C + D"),
       ("bes2_zaeh_k", "B + C, Besondere essen erst ab dem dritten doppelt"), ("portion3", "E · Zugezogene essen für zwei"), ("portion3_zaeh", "E + C")]
POL = ["niemand", "immer dazu", "immer ersetzen", "einmal dazu", "einmal ersetzen"]
HOF = ["Speicher", "Brunnen", "Scheune"]; N2 = {"I": "Ilse", "U": "Kuno", "S": "Senta"}

print("## Zuzugsregeln im Vergleich (je Variante 3 000 gezogene Dörfer × 3 Pläne, ganze Jahre)\n")
z = []; z2 = []
for k, name in VAR:
    p = os.path.join(O, k + ".csv")
    if not os.path.exists(p): continue
    R = lies([p])
    q = [mw(r["ok"] for r in R if r["pol"] == i) for i in range(5)]
    n = min(sum(1 for r in R if r["pol"] == i) for i in range(5))
    z.append([name, pct(mw(r["ok"] for r in R))] + [f"{100 * x:.0f}" for x in q] + [f"{100 * (max(q) - min(q)):.0f}", f"{mw(r['wh'] for r in R):.1f}", f"{mw(r['tote'] for r in R):.1f}"])
    # je Dorfgruppe
    best = defaultdict(int); klar = 0; gruppen = 0; det = []
    for hof in range(3):
        for p2 in "IUS":
            x = [r for r in R if r["hof"] == hof and r["p2"] == p2]
            m = {i: [r["ok"] for r in x if r["pol"] == i] for i in range(5)}
            mm = {i: mw(v) for i, v in m.items() if v}
            o = sorted(mm, key=lambda i: -mm[i]); b, s2 = o[0], o[1]
            sd = math.sqrt(mm[b] * (1 - mm[b]) / len(m[b]) + mm[s2] * (1 - mm[s2]) / len(m[s2]) + 1e-9)
            best[b] += 1; gruppen += 1; klar += (mm[b] - mm[s2]) > 2 * sd
            det.append(f"{HOF[hof]}/{N2[p2]}: {POL[b]} {100 * mm[b]:.0f}")
    z2.append([name] + [best[i] for i in range(5)] + [f"{klar} von {gruppen}", f"je Regel mindestens {n} Jahre"])
tab(["Variante", "Jahr geschafft"] + POL + ["Spanne beste gegen schlechteste Regel", "Hungerwunden", "Tote"], z)
print("**In wie vielen der neun Dorfgruppen (Hof × zweite Startwahl) ist welche Regel die beste?**\n")
tab(["Variante"] + POL + ["davon klar vorn (über 2 Standardfehler)", "Stichprobe"], z2)

print("## Je Plan und Regel (geschaffte Jahre in Prozent)\n")
for k, name in VAR:
    p = os.path.join(O, k + ".csv")
    if not os.path.exists(p): continue
    R = lies([p])
    print(f"**{name}**\n")
    tab(["Plan"] + POL, [[pl] + [f"{100 * mw(r['ok'] for r in R if r['pol'] == i and r['plan'] == pl):.0f}" for i in range(5)] for pl in ("Versorgung", "Baugewinn", "Schonung")])
