"""Neue Teststrecke und Entwurfsvarianten. Aufruf: python3 strecke.py <ordner mit w_*.csv und f_*.csv>"""
import sys, os
from auswertung import lies, mw, se, pct, tab, frei_w, frei_f, satz, ALL

O = sys.argv[1]
W = [("w_basis", "Entwurf (unter vier Gesunde)"), ("w_ohnefeuer", "Entwurf, ohne Feuerplatz"), ("w_min6", "unter sechs Gesunde"), ("w_min6_ohnefeuer", "unter sechs Gesunde, ohne Feuerplatz"),
     ("w_min7", "unter sieben Gesunde"), ("w_skal4", "je 4 Restpunkte Gefahr eine Wunde mehr"), ("w_faul", "Wunden schwären bis zur Mahlzeit"), ("w_faul_ohnefeuer", "schwärende Wunden, ohne Feuerplatz"),
     ("w_h_skal", "Hälfte gesund und wachsende Wunden"), ("w_h_skal_ohnefeuer", "Hälfte und wachsende Wunden, ohne Feuerplatz"), ("w_h_faul", "Hälfte gesund und schwärende Wunden"),
     ("w_h_skal_senta2", "Hälfte, wachsende Wunden, Senta schiebt"), ("w_senta1", "Senta: Gefahr ausgenommen"), ("w_senta2", "Senta: zwei Punkte schieben"), ("w_senta3", "Senta: nur ähnliche Reste (±3)")]
F = [("f_basis", "3 Handlungen"), ("f_ohnefeuer", "ohne Feuerplatz"), ("f_ilse2", "Ilse +2 Essen"), ("f_ilse1", "Ilse +1 Essen"), ("f_falk2", "Falk Kampf 2"), ("f_senta1", "Senta: Gefahr ausgenommen"), ("f_faul", "Wunden schwären bis zur Mahlzeit"), ("f_haelfte", "Niederlage unter der Hälfte"),
     ("f_otti2", "Ottilie Arbeit 2"), ("f_lager", "Ilse +2, Lager gibt 3 Essen"), ("f_paket", "Paket: Ilse +2, Lager 3, Ottilie 2, Senta schiebt, Hälfte"), ("f_paket_ohnefeuer", "Paket, ohne Feuerplatz")]
PL = ("Versorgung", "Baugewinn", "Schonung")

print("## Winter mit zwölf Menschen (Start gemischt, beide Wege, je Zelle 180 Läufe)\n")
z = []
for k, name in W:
    p = os.path.join(O, k + ".csv")
    if not os.path.exists(p): continue
    R = lies([p])
    for hs in (ALL, 0b1000000011, 0):
        for p2, sn in (("S", "mit Senta"), ("T", "ohne Senta")):
            x = [r for r in R if r["hs"] == hs and r["p2"] == p2]
            if not x: continue
            ue = [mw(r["ok"] for r in x if r["plan"] == pl) for pl in PL]
            z.append([name, satz(hs), sn, " / ".join(f"{100 * u:.0f}" for u in ue), f"{mw(frei_w(r) for r in x):.2f}", pct(mw(r["g"]("Heer") for r in x)),
                      f"{mw(r['wd'] for r in x):.1f}", f"{mw(r['wh'] for r in x):.1f}", f"{mw(r['tote'] for r in x):.2f}", f"{mw(r['feuer'] for r in x):.1f}", f"{mw(r['f_wund'] for r in x):.1f}"])
tab(["Variante", "Häuser", "Dorf", "überlebt % (Versorgung / Baugewinn / Schonung)", "freiwillige Erfolge", "Heer vertrieben", "Wunden Gefahr", "Wunden Hunger", "Tote", "Nächte am Feuer", "davon Verwundete"], z)

print("## Frühling mit drei Handlungen (alle Dörfer, Start gemischt)\n")
z = []
for k, name in F:
    p = os.path.join(O, k + ".csv")
    if not os.path.exists(p): continue
    R = [r for r in lies([p]) if r["dm"] == 2]
    ue = [mw(r["ok"] for r in R if r["plan"] == pl) for pl in PL]
    og = [mw(frei_f(r) for r in R if r["plan"] == pl) for pl in PL]
    z.append([name, len(R), " / ".join(f"{100 * u:.0f}" for u in ue), " / ".join(f"{u:.2f}" for u in og), f"{mw(r['wd'] for r in R):.2f}", f"{mw(r['wh'] for r in R):.2f}", f"{mw(r['tote'] for r in R):.2f}"]
             + [f"{mw(frei_f(r) for r in R if r['p2'] == c):.2f} · {mw(r['wd'] + r['wh'] for r in R if r['p2'] == c):.1f}" for c in "IUS"])
tab(["Variante", "Läufe", "überlebt % (V / B / S)", "Ortsgewinne (V / B / S)", "Wunden Gefahr", "Wunden Hunger", "Tote", "mit Ilse: Gewinne · Wunden", "mit Kuno", "mit Senta"], z)

print("### Zuzug: wie oft ist wer die beste Anwerbung? (Gründungen ohne diese Person, drei Pläne)\n")
from collections import defaultdict
z = []
for k, name in F:
    p = os.path.join(O, k + ".csv")
    if not os.path.exists(p): continue
    R = [r for r in lies([p]) if r["dm"] == 2]
    cnt = defaultdict(int); n = 0
    for pl in PL:
        for hof in range(3):
            for p1 in "HO":
                for p2 in "IS":
                    by = defaultdict(list)
                    for r in R:
                        if r["plan"] == pl and r["hof"] == hof and r["p1"] == p1 and r["p2"] == p2: by[r["zu"]].append(frei_f(r) - 0.5 * (r["wd"] + r["wh"]) - 2 * r["tote"])
                    if by: cnt[max(by, key=lambda q: mw(by[q]))] += 1; n += 1
    z.append([name, n] + [cnt[q] for q in "FOU-"])
tab(["Variante", "Fälle", "Falk", "Ottilie", "Kuno", "niemand"], z)
