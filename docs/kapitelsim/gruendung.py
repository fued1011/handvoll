"""Gründungen im Vergleich. Aufruf: python3 gruendung.py name=datei.csv ..."""
import sys
from collections import defaultdict
from auswertung import mw, tab
from jahr import lies, rate, PL

z = []
for arg in sys.argv[1:]:
    name, pfad = arg.split("=", 1)
    R = lies([pfad])
    g = defaultdict(list)
    for r in R: g[(r["hof"], r["p1"], r["p2"])].append(r["ok"])
    w = sorted(mw(v) for v in g.values())
    z.append([name, len(R), rate(R), " / ".join(f"{100 * mw(r['ok'] for r in R if r['plan'] == p):.0f}" for p in PL),
              " / ".join(f"{100 * mw(r['ok'] for r in R if r['hof'] == h):.0f}" for h in range(3)),
              " / ".join(f"{100 * mw(r['ok'] for r in R if r['p1'] == c):.0f}" for c in "HOF"),
              " / ".join(f"{100 * mw(r['ok'] for r in R if r['p2'] == c):.0f}" for c in "IUS"),
              f"{100 * w[0]:.0f} bis {100 * w[-1]:.0f}", " / ".join(f"{100 * mw(r['ende'] == k for r in R):.0f}" for k in (0, 3)),
              f"{mw(r['tote'] for r in R):.1f}"])
tab(["Stand", "Jahre", "Jahr geschafft", "Versorgung / Baugewinn / Schonung", "Hof: Speicher / Brunnen / Scheune", "erste Wahl: Hedda / Ottilie / Falk",
     "zweite Wahl: Ilse / Kuno / Senta", "schwächste bis stärkste Gründung", "verloren im Frühling / Winter", "Tote"], z)
