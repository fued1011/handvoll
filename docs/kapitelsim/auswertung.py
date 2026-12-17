"""Auswertung der Kapitelsimulation. Aufruf: python3 auswertung.py winter*.csv fruehling*.csv
Liest die CSV-Zeilen von ./sim und druckt Markdown-Tabellen. Nur Standardbibliothek."""
import sys, csv, math
from collections import defaultdict

HN = ["Küche", "Topf", "Gerberei", "Fährhaus", "Mühle", "Lehrfeuer", "Speicher", "Brunnen", "Fährschuppen", "Tanzboden"]
FLAG = ["Rad", "Leine", "Fährhaus", "Fährfrau", "Saat", "Händler", "Lager", "Hauptmann", "Karren", "Eis", "Bote", "Markt",
        "Gutschein", "Heimweg", "Heilerin", "Hof", "Nachbarn", "Zusatz", "Umweg", "Brücke", "Glocke", "Heer", "Steg",
        "Reisende", "Heimkehr"]
FLAG += ["_b", "_s", "_m", "_f", "_t", "_sch", "Zollfrau", "Sägedach", "Sägewerk", "Linie", "Karawane", "SBrücke", "Treck", "Ritter1", "Ritter2",
         "Saaternte", "Dorfbrunnen", "Heilhaus", "Kräuterfrau", "Gestrandete", "Deich1", "Deichmühle", "Stadt", "Belagerung", "Tor", "Nachbarn2"]
FI = {n: i for i, n in enumerate(FLAG)}
ZIEHEN = {0: "offene Folge", 1: "Start fest, Ablage gemischt", 2: "Start gemischt"}
ALL = 1023


def lies(paths):
    rows = []
    for p in paths:
        for r in csv.reader(open(p)):
            if len(r) < 61:
                continue
            d = dict(ch=int(r[0]), hof=int(r[1]), p1=r[2], p2=r[3], zu=r[4], zm=int(r[5]), way=int(r[6]), kt=int(r[7]),
                     markt=int(r[8]), plan=r[9], dm=int(r[10]), hs=int(r[11]), seed=int(r[12]), ok=int(r[13]),
                     lost=int(r[14]), got=int(r[15]), wd=int(r[16]), wh=int(r[17]), tote=int(r[18]), essen=int(r[19]),
                     m1=int(r[20]), m2=int(r[21]), feuer=int(r[23]), f_wund=int(r[24]), f_bes=int(r[25]), f_einf=int(r[26]),
                     plays=int(r[27]), kette=int(r[28]), fest=int(r[29]), gesund=int(r[30]),
                     poss=[int(x) for x in r[31:51:2]], used=[int(x) for x in r[32:51:2]], limit=int(r[51]), log=r[52], tage=r[53:61])
            d["g"] = lambda n, d=d: (d["got"] >> FI[n]) & 1
            rows.append(d)
    return rows


def mw(xs):
    xs = list(xs)
    return sum(xs) / len(xs) if xs else float("nan")


def se(xs):
    xs = list(xs)
    n = len(xs)
    if n < 2:
        return float("nan")
    m = sum(xs) / n
    return math.sqrt(sum((x - m) ** 2 for x in xs) / (n - 1) / n)


def pct(x):
    return f"{100 * x:.0f} %"


def tab(kopf, zeilen):
    print("| " + " | ".join(kopf) + " |")
    print("|" + "|".join("---" if i == 0 else "---:" for i in range(len(kopf))) + "|")
    for z in zeilen:
        print("| " + " | ".join(str(c) for c in z) + " |")
    print()


def frei_w(r):
    return r["g"]("Heer") + r["g"]("Steg") + r["g"]("Reisende") + r["g"]("Heimkehr")


def frei_f(r):
    return r["g"]("Fährhaus") + r["g"]("Fährfrau") + r["g"]("Händler") + r["g"]("Hauptmann") + r["g"]("Karren")


def satz(hs):
    if hs == ALL: return "alle zehn"
    if hs == 0: return "keine"
    if hs == 0b1000000011: return "Küche, Topf, Tanzboden"
    if hs == ALL & ~3: return "ohne Küche und Topf"
    if bin(hs).count("1") == 9: return "ohne " + HN[[i for i in range(10) if not hs >> i & 1][0]]
    if bin(hs).count("1") == 1: return "nur " + HN[[i for i in range(10) if hs >> i & 1][0]]
    return str(hs)


def winter(rows):
    W = [r for r in rows if r["ch"] == 1 and r["p2"] == "S"]
    ref = [r for r in W if r["kt"] == 0 and r["markt"] == 0]
    print("## Winter\n")
    print(f"Läufe: {len([r for r in rows if r['ch'] == 1])}. Suchgrenze erreicht in {pct(mw(r['limit'] > 0 for r in W if r['hs'] == ALL))} der Läufe mit allen Häusern (mindestens ein Tag).\n")
    print("### W1 · Ausstattung, Plan und Ziehweise (Referenzdorf, beide Wege)\n")
    for dm in (0, 1, 2):
        z = []
        for hs in (ALL, 0b1000000011, ALL & ~3, 0):
            for plan in ("Versorgung", "Baugewinn", "Schonung"):
                x = [r for r in ref if r["dm"] == dm and r["hs"] == hs and r["plan"] == plan]
                if not x: continue
                z.append([satz(hs), plan, len(x), pct(mw(r["ok"] for r in x)), pct(mw(r["g"]("Heer") for r in x)), pct(mw(r["g"]("Steg") for r in x)),
                          pct(mw(r["g"]("Reisende") for r in x)), pct(mw(r["g"]("Heimkehr") for r in x)), f"{mw(r['wd'] for r in x):.1f}", f"{mw(r['wh'] for r in x):.1f}",
                          f"{mw(r['tote'] for r in x):.2f}", f"{mw(r['feuer'] for r in x):.1f}", f"{mw(r['kette'] for r in x):.1f}"])
        print(f"**{ZIEHEN[dm]}**\n")
        tab(["Häuser", "Plan", "Läufe", "überlebt", "Heer vertrieben", "Steg", "Reisende", "Heimkehr", "Wunden Gefahr", "Wunden Hunger", "Tote", "Feuer genutzt", "längste Kette"], z)

    print("### W2 · Jedes Haus einzeln (Start gemischt, Referenzdorf, je Lauf gepaart nach Startwert, Weg und Plan)\n")
    key = lambda r: (r["seed"], r["way"], r["plan"])
    base = {key(r): r for r in ref if r["dm"] == 2 and r["hs"] == ALL}
    none = {key(r): r for r in ref if r["dm"] == 2 and r["hs"] == 0}
    z = []
    for h in list(range(10)) + [-1]:
        hs = ALL & ~(1 << h) if h >= 0 else ALL & ~3
        ab = {key(r): r for r in ref if r["dm"] == 2 and r["hs"] == hs}
        ks = [k for k in base if k in ab]
        if not ks: continue
        dfrei = [frei_w(base[k]) - frei_w(ab[k]) for k in ks]
        dok = [base[k]["ok"] - ab[k]["ok"] for k in ks]
        dw = [(ab[k]["wd"] + ab[k]["wh"]) - (base[k]["wd"] + base[k]["wh"]) for k in ks]
        wahl = mw(base[k]["log"] != ab[k]["log"] for k in ks)
        erg = mw((base[k]["ok"], base[k]["got"], base[k]["wd"] + base[k]["wh"], base[k]["tote"]) != (ab[k]["ok"], ab[k]["got"], ab[k]["wd"] + ab[k]["wh"], ab[k]["tote"]) for k in ks)
        zeile = [HN[h] if h >= 0 else "Küche und Topf", len(ks)]
        if h >= 0:
            zeile += [f"{mw(base[k]['poss'][h] for k in ks):.1f}", f"{mw(base[k]['used'][h] for k in ks):.1f}", pct(mw(base[k]['used'][h] > 0 for k in ks))]
            al = {key(r): r for r in ref if r["dm"] == 2 and r["hs"] == 1 << h}
            ka = [k for k in none if k in al]
            allein = f"{mw(frei_w(al[k]) - frei_w(none[k]) for k in ka):+.2f}" if ka else "–"
        else:
            zeile += ["–", "–", "–"]; allein = "–"
        zeile += [pct(wahl), pct(erg), f"{mw(dfrei):+.2f} ± {se(dfrei):.2f}", f"{100 * mw(dok):+.0f} ± {100 * se(dok):.0f}", f"{mw(dw):+.2f} ± {se(dw):.2f}", allein]
        z.append(zeile)
    tab(["Haus", "Paare", "Tage möglich", "Tage genutzt", "Läufe mit Nutzung", "Verlauf anders ohne", "Ergebnis anders ohne",
         "freiwillige Erfolge verloren ohne (von 4)", "Überleben verloren ohne (Punkte)", "Wunden mehr ohne", "allein gegen kein Haus: Erfolge"], z)

    print("### W3 · Dorfvarianten mit allen Häusern (Start gemischt)\n")
    z = []
    for way in (0, 1):
        for kt in (0, 1):
            for mk in (0, 1, 2):
                x = [r for r in W if r["dm"] == 2 and r["hs"] == ALL and r["way"] == way and r["kt"] == kt and r["markt"] == mk]
                if not x: continue
                z.append([["steile Vorhut", "Waldweg"][way], ["zwei Knechte", "ein Knecht getauscht"][kt], ["nichts", "Knecht tauschen", "Brunnen füllen"][mk], len(x),
                          pct(mw(r["ok"] for r in x)), f"{mw(frei_w(r) for r in x):.2f}", pct(mw(r["g"]("Heer") for r in x)), f"{mw(r['wd'] + r['wh'] for r in x):.1f}", f"{mw(r['essen'] for r in x):.1f}"])
    tab(["Weg Tag 6", "Winterlager", "Markt", "Läufe", "überlebt", "freiwillige Erfolge (von 4)", "Heer vertrieben", "Wunden", "Essen am Ende"], z)

    print("### W4 · Gegenprobe ohne Senta (Tagelöhnerin an ihrem Platz, alle Häuser, Start gemischt)\n")
    z = []
    for p2, name in (("S", "mit Senta"), ("T", "Tagelöhnerin statt Senta")):
        x = [r for r in rows if r["ch"] == 1 and r["p2"] == p2 and r["dm"] == 2 and r["hs"] == ALL and r["kt"] == 0 and r["markt"] == 0]
        if x:
            z.append([name, len(x), pct(mw(r["ok"] for r in x)), f"{mw(frei_w(r) for r in x):.2f}", pct(mw(r["g"]("Heer") for r in x)), f"{mw(r['wd'] + r['wh'] for r in x):.1f}", f"{mw(r['kette'] for r in x):.1f}"])
    tab(["Dorf", "Läufe", "überlebt", "freiwillige Erfolge", "Heer vertrieben", "Wunden", "längste Kette"], z)

    print("### W5 · Spielen die drei Pläne verschieden? (alle Häuser, Start gemischt, Referenzdorf)\n")
    byk = defaultdict(dict)
    for r in ref:
        if r["dm"] == 2 and r["hs"] == ALL: byk[(r["seed"], r["way"])][r["plan"]] = r
    z = []
    for a, b in (("Versorgung", "Baugewinn"), ("Versorgung", "Schonung"), ("Baugewinn", "Schonung")):
        ks = [k for k in byk if a in byk[k] and b in byk[k]]
        z.append([f"{a} gegen {b}", len(ks), pct(mw(byk[k][a]["tage"][0] != byk[k][b]["tage"][0] for k in ks)), pct(mw(byk[k][a]["log"] != byk[k][b]["log"] for k in ks)),
                  pct(mw(byk[k][a]["got"] != byk[k][b]["got"] for k in ks))])
    tab(["Paar", "Paare", "Tag 1 anders gespielt", "Verlauf anders", "andere Gewinne"], z)
    z = []
    for plan in ("Versorgung", "Baugewinn", "Schonung"):
        x = [r for r in ref if r["dm"] == 2 and r["hs"] == ALL and r["plan"] == plan]
        z.append([plan, f"{mw(r['feuer'] for r in x):.1f}", f"{mw(r['f_bes'] for r in x):.1f}", f"{mw(r['f_einf'] for r in x):.1f}", f"{mw(r['f_wund'] for r in x):.1f}",
                  pct(mw(r["fest"] == 8 for r in x)), pct(mw(0 < r["fest"] < 8 for r in x)), pct(mw(r["fest"] == 0 for r in x))])
    tab(["Plan", "Feuer je Kapitel", "davon Besondere", "Einfache", "Verwundete", "Fest am Finale", "Fest früher", "kein Fest"], z)


def fruehling(rows):
    Fr = [r for r in rows if r["ch"] == 0]
    if not Fr: return
    print("## Frühling\n")
    print(f"Läufe: {len(Fr)}.\n")
    print("### F1 · Plan und Ziehweise über alle Dörfer\n")
    z = []
    for dm in (0, 1, 2):
        for plan in ("Versorgung", "Baugewinn", "Schonung"):
            x = [r for r in Fr if r["dm"] == dm and r["plan"] == plan]
            if not x: continue
            z.append([ZIEHEN[dm], plan, len(x), pct(mw(r["ok"] for r in x)), f"{mw(frei_f(r) for r in x):.2f}"] + [pct(mw(r["g"](n) for r in x)) for n in ("Fährhaus", "Fährfrau", "Händler", "Hauptmann", "Karren")]
                     + [f"{mw(r['wd'] for r in x):.2f}", f"{mw(r['wh'] for r in x):.2f}", f"{mw(r['tote'] for r in x):.2f}", f"{mw(r['feuer'] for r in x):.1f}", f"{mw(r['essen'] for r in x):.1f}"])
    tab(["Ziehen", "Plan", "Läufe", "überlebt", "Ortsgewinne (von 5)", "Fährhaus", "Fährfrau", "Händler", "Hauptmann", "Karren", "Wunden Gefahr", "Wunden Hunger", "Tote", "Feuer", "Essen Ende"], z)

    X = [r for r in Fr if r["dm"] == 2]
    def rand(titel, f, namen):
        z = []
        for k in sorted({f(r) for r in X}, key=str):
            x = [r for r in X if f(r) == k]
            z.append([namen.get(k, k), len(x), pct(mw(r["ok"] for r in x)), f"{mw(frei_f(r) for r in x):.2f}", f"{mw(r['wd'] + r['wh'] for r in x):.2f}", f"{mw(r['wh'] for r in x):.2f}", f"{mw(r['essen'] for r in x):.1f}"])
        print(f"**{titel}**\n")
        tab(["Wahl", "Läufe", "überlebt", "Ortsgewinne", "Wunden", "davon Hunger", "Essen Ende"], z)
    print("### F2 · Einzelne Entscheidungen (Start gemischt, über alles andere gemittelt)\n")
    rand("Hof", lambda r: r["hof"], {0: "Speicher", 1: "Brunnen", 2: "Scheune"})
    rand("Erste Startwahl", lambda r: r["p1"], {"H": "Hedda", "O": "Ottilie", "F": "Falk"})
    rand("Zweite Startwahl", lambda r: r["p2"], {"I": "Ilse", "U": "Kuno", "S": "Senta"})
    rand("Zuzug: wer", lambda r: r["zu"], {"-": "niemand", "O": "Ottilie", "F": "Falk", "U": "Kuno"})
    rand("Zuzug: wie", lambda r: "-" if r["zu"] == "-" else r["zm"], {"-": "niemand", 0: "dazunehmen", 1: "ersetzt Knecht", 2: "ersetzt Tagelöhnerin"})
    rand("Weg an Tag 4", lambda r: r["way"], {0: "Waldrand", 1: "Fischwehr"})

    print("### F3 · Kippt die beste Wahl mit dem Dorf? (Start gemischt)\n")
    for plan in ("Versorgung", "Baugewinn", "Schonung"):
        agg = defaultdict(list)
        for r in X:
            if r["plan"] == plan: agg[((r["hof"], r["p1"], r["p2"]), (r["zu"], r["zm"], r["way"]))].append(r)
        best_g, best_w, spann = defaultdict(int), defaultdict(int), []
        for dorf in sorted({k[0] for k in agg}):
            opt = {k[1]: v for k, v in agg.items() if k[0] == dorf}
            wert = {o: (mw(frei_f(r) for r in v), mw(r["ok"] for r in v), -mw(r["wd"] + r["wh"] for r in v)) for o, v in opt.items()}
            bg = max(wert, key=lambda o: wert[o]); best_g[bg] += 1
            bw = max(wert, key=lambda o: (wert[o][1], wert[o][2])); best_w[bw] += 1
            spann.append(max(w[0] for w in wert.values()) - min(w[0] for w in wert.values()))
        name = lambda o: ("niemand" if o[0] == "-" else {"O": "Ottilie", "F": "Falk", "U": "Kuno"}[o[0]] + [" dazu", " statt Knecht", " statt Tagelöhnerin"][o[1]]) + ", " + ["Waldrand", "Fischwehr"][o[2]]
        print(f"**{plan}** · beste Wahl nach Ortsgewinnen in den 27 Gründungen: " + "; ".join(f"{name(o)} {n}×" for o, n in sorted(best_g.items(), key=lambda t: -t[1])) + ".")
        print("Nach wenigsten Wunden bei gleichem Überleben: " + "; ".join(f"{name(o)} {n}×" for o, n in sorted(best_w.items(), key=lambda t: -t[1])) + f". Mittlere Spanne zwischen bester und schlechtester Wahl: {mw(spann):.2f} Ortsgewinne.\n")


if __name__ == "__main__":
    R = lies(sys.argv[1:])
    winter(R)
    fruehling(R)
