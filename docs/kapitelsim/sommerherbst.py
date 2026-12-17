"""Sommer und Herbst. Aufruf: python3 sommerherbst.py <ordner mit so_*.csv und he_*.csv>"""
import sys, os, glob
from auswertung import lies, mw, se, pct, tab, HN

O = sys.argv[1]
PL = ("Versorgung", "Baugewinn", "Schonung")
NAME = {"H": "Hedda", "O": "Ottilie", "F": "Falk", "I": "Ilse", "U": "Kuno", "S": "Senta", "-": "niemand"}
TL = "KTHIOUFS"
SO = ["Zollfrau", "Sägewerk", "Zusatz", "Karawane", "Linie", "SBrücke", "Treck", "Ritter1", "Ritter2"]
HE = ["Saaternte", "Heilhaus", "Kräuterfrau", "Gestrandete", "Deichmühle", "Stadt", "Belagerung", "Tor", "Nachbarn2"]
frei_s = lambda r: r["g"]("Sägewerk") + max(r["g"]("Karawane"), r["g"]("Linie")) + r["g"]("SBrücke") + r["g"]("Ritter1") + r["g"]("Ritter2")
frei_h = lambda r: r["g"]("Heilhaus") + r["g"]("Gestrandete") + max(r["g"]("Deichmühle"), r["g"]("Stadt")) + r["g"]("Belagerung") + r["g"]("Tor") + r["g"]("Nachbarn2")

def hs(m):
    return ", ".join(HN[i] for i in range(10) if m >> i & 1)

def kapitel(titel, dateien, frei, nfrei, gewinne, wege):
    R = lies(dateien)
    if not R: return
    print(f"## {titel}\n\nLäufe: {len(R)}.\n")
    z = []
    for pl in PL:
        x = [r for r in R if r["plan"] == pl]
        z.append([pl, len(x), pct(mw(r["ok"] for r in x)), f"{mw(frei(r) for r in x):.2f}", f"{mw(r['wd'] for r in x):.2f}", f"{mw(r['wh'] for r in x):.2f}", f"{mw(r['tote'] for r in x):.2f}",
                  f"{mw(r['essen'] for r in x):.1f}", f"{mw(r['feuer'] for r in x):.1f}"] + [pct(mw(r["g"](g) for r in x)) for g in gewinne])
    tab(["Plan", "Läufe", "überlebt", f"dauerhafte Gewinne (von {nfrei})", "Wunden Gefahr", "Wunden Hunger", "Tote", "Essen Ende", "Nächte am Feuer"] + gewinne, z)
    def rand(t, f, nam):
        z = []
        for k in sorted({f(r) for r in R}, key=str):
            x = [r for r in R if f(r) == k]
            z.append([nam(k), len(x), " / ".join(f"{100 * mw(r['ok'] for r in x if r['plan'] == p):.0f}" for p in PL), f"{mw(frei(r) for r in x):.2f}", f"{mw(r['wd'] + r['wh'] for r in x):.2f}", f"{mw(r['tote'] for r in x):.2f}", f"{mw(r['essen'] for r in x):.1f}"])
        print(f"**{t}**\n"); tab(["Wahl", "Läufe", "überlebt % (V / B / S)", "dauerhafte Gewinne", "Wunden", "Tote", "Essen Ende"], z)
    rand("Weg nach dem Halt", lambda r: r["way"], lambda k: wege[k])
    rand("Häuser zu Beginn", lambda r: r["hs"], hs)
    rand("Erste Startwahl", lambda r: r["p1"], lambda k: NAME[k])
    rand("Zweite Startwahl", lambda r: r["p2"], lambda k: NAME[k])
    rand("Dritte Person", lambda r: r["hof"], lambda k: "niemand" if k < 0 else NAME[TL[k]])
    rand("Zuzug am Halt", lambda r: r["zu"], lambda k: NAME[k])
    # Kippt der Weg mit dem Dorf?
    from collections import defaultdict
    d = defaultdict(lambda: defaultdict(list))
    for r in R: d[(r["plan"], r["p1"], r["p2"], r["hof"], r["hs"])][r["way"]].append(frei(r) - 0.5 * (r["wd"] + r["wh"]) - 2 * r["tote"] - 5 * (1 - r["ok"]))
    w0 = sum(1 for k in d if mw(d[k][0]) > mw(d[k][1])); n = len(d)
    print(f"**Kippt der Weg mit dem Dorf?** In {w0} von {n} Dörfern (Plan × Menschen × Häuser) ist {wege[0]} besser, in {n - w0} {wege[1]}. Maß: dauerhafte Gewinne minus halbe Wunden, minus 2 je Toten, minus 5 bei Niederlage.\n")
    for pl in PL:
        k0 = [k for k in d if k[0] == pl]; print(f"- {pl}: {sum(1 for k in k0 if mw(d[k][0]) > mw(d[k][1]))} von {len(k0)} für {wege[0]}")
    print()

kapitel("Sommer (vier Handlungen, Start gemischt)", sorted(glob.glob(os.path.join(O, "so_[ab].csv"))), frei_s, 5, SO, ["Schlucht", "Talweg"])
kapitel("Herbst (vier Handlungen, Start gemischt)", sorted(glob.glob(os.path.join(O, "he_[ab].csv"))), frei_h, 6, HE, ["Deich", "Speicherweg"])
print("## Gegenproben\n")
z = []
for f, name, fr in (("so_a", "Sommer", frei_s), ("so_ohnefeuer", "Sommer ohne Feuerplatz", frei_s), ("so_act3", "Sommer mit drei Handlungen", frei_s),
                    ("he_a", "Herbst", frei_h), ("he_ohnefeuer", "Herbst ohne Feuerplatz", frei_h), ("he_act3", "Herbst mit drei Handlungen", frei_h)):
    p = os.path.join(O, f + ".csv")
    if not os.path.exists(p): continue
    R = lies([p])
    z.append([name, len(R), " / ".join(f"{100 * mw(r['ok'] for r in R if r['plan'] == q):.0f}" for q in PL), " / ".join(f"{mw(fr(r) for r in R if r['plan'] == q):.2f}" for q in PL),
              f"{mw(r['wd'] for r in R):.2f}", f"{mw(r['wh'] for r in R):.2f}", f"{mw(r['tote'] for r in R):.2f}", f"{mw(r['essen'] for r in R):.1f}"])
tab(["Variante", "Läufe", "überlebt % (V / B / S)", "dauerhafte Gewinne (V / B / S)", "Wunden Gefahr", "Wunden Hunger", "Tote", "Essen Ende"], z)
