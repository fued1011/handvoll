"""Das verbundene Jahr. Aufruf: python3 jahr.py j0.csv j1.csv [-- of0.csv of1.csv]"""
import sys, csv, math
from collections import defaultdict
from auswertung import mw, se, pct, tab, HN, FI

KAP = ["Frühling", "Sommer", "Herbst", "Winter"]
PL = ("Versorgung", "Baugewinn", "Schonung")
N = {"H": "Hedda", "O": "Ottilie", "F": "Falk", "I": "Ilse", "U": "Kuno", "S": "Senta"}

def lies(paths):
    R = []
    for p in paths:
        for r in csv.reader(open(p)):
            if len(r) < 40 or r[0] != "J": continue
            d = dict(i=int(r[1]), plan=r[2], hof=int(r[3]), p1=r[4], p2=r[5], pol=int(r[6]), way=[int(x) for x in r[7:11]], bau1=int(r[11]), bau2=int(r[12]), zu=r[13],
                     ende=int(r[14]), lostday=int(r[15]), n=int(r[16]), leben=int(r[17]), gesund=int(r[18]), tote=int(r[19]), wd=int(r[20]), wh=int(r[21]), hs=int(r[22]), got=int(r[23]),
                     kap=[(int(r[24 + 3 * k]), int(r[25 + 3 * k]), int(r[26 + 3 * k])) for k in range(4)], feuer=int(r[36]), f_wund=int(r[37]), kette=int(r[38]))
            d["ok"] = int(d["ende"] == 4)
            d["g"] = lambda n, d=d: (d["got"] >> FI[n]) & 1
            d["bauten"] = bin(d["hs"]).count("1") + d["g"]("Sägewerk") + d["g"]("Heilhaus") + d["g"]("Deichmühle")
            R.append(d)
    return R

def rate(x):
    p = mw(r["ok"] for r in x); n = len(x)
    return f"{100 * p:.0f} % ± {100 * math.sqrt(max(p * (1 - p), 1e-9) / max(n, 1)):.0f}"

def rand(R, titel, f, name):
    z = []
    for k in sorted({f(r) for r in R}, key=str):
        x = [r for r in R if f(r) == k]
        z.append([name(k), len(x), rate(x)] + [f"{100 * mw(r['ok'] for r in x if r['plan'] == p):.0f}" for p in PL] + [f"{mw(r['tote'] for r in x):.1f}", f"{mw(r['wd'] + r['wh'] for r in x):.1f}", f"{mw(r['bauten'] for r in x):.1f}"])
    print(f"**{titel}**\n"); tab(["Wahl", "Jahre", "Jahr geschafft", "Versorgung", "Baugewinn", "Schonung", "Tote", "Wunden", "Bauten am Ende"], z)

def haupt(R, titel):
    print(f"## {titel}\n\nJahre: {len(R)} ({len(R) // 3} gezogene Dörfer, je drei Pläne mit demselben Stapelzufall).\n")
    z = []
    for p in PL + ("alle",):
        x = [r for r in R if p == "alle" or r["plan"] == p]
        z.append([p, len(x), rate(x)] + [pct(mw(r["ende"] == k for r in x)) for k in range(4)] + [f"{mw(r['tote'] for r in x):.1f}", f"{mw(r['wd'] for r in x):.1f}", f"{mw(r['wh'] for r in x):.1f}",
                 f"{mw(r['n'] for r in x):.1f}", f"{mw(r['bauten'] for r in x):.1f}", f"{mw(r['feuer'] for r in x):.0f}", f"{mw(r['f_wund'] for r in x):.1f}"])
    tab(["Plan", "Jahre", "Jahr geschafft", "verloren im Frühling", "im Sommer", "im Herbst", "im Winter", "Tote", "Wunden Gefahr", "Wunden Hunger", "Menschen insgesamt", "Bauten am Ende", "Nächte am Feuer", "davon Verwundete"], z)
    print("**Zustand am Ende jedes Kapitels** (nur Jahre, die das Kapitel erreicht und überstanden haben)\n")
    z = []
    for k in range(4):
        x = [r for r in R if r["ende"] > k]
        z.append([KAP[k], pct(len(x) / len(R)), f"{mw(r['kap'][k][0] for r in x):.1f}", f"{mw(r['kap'][k][2] for r in x):.1f}", f"{mw(r['kap'][k][2] - r['kap'][k][1] for r in x):.1f}"])
    tab(["Kapitel", "überstanden", "Essen", "lebende Menschen", "davon verwundet"], z)

if __name__ == "__main__":
    a = sys.argv[1:]
    of = a[a.index("--") + 1:] if "--" in a else []
    R = lies(a[:a.index("--")] if "--" in a else a)
    haupt(R, "Das verbundene Jahr (Grundstellung, Start gemischt)")
    print("### Was entscheidet über das Jahr?\n")
    rand(R, "Hof", lambda r: r["hof"], lambda k: ["Speicher", "Brunnen", "Scheune"][k])
    rand(R, "Erste Startwahl", lambda r: r["p1"], lambda k: N[k])
    rand(R, "Zweite Startwahl", lambda r: r["p2"], lambda k: N[k])
    rand(R, "Zuzug an den drei Halten", lambda r: r["pol"], lambda k: ["niemanden nehmen", "immer dazunehmen", "immer einen Knecht ersetzen"][k])
    rand(R, "Weg im Frühling", lambda r: r["way"][0], lambda k: ["Waldrand", "Fischwehr"][k])
    rand(R, "Weg im Sommer", lambda r: r["way"][1], lambda k: ["Schlucht (Tanzboden)", "Talweg (Versorgungslinie)"][k])
    rand(R, "Weg im Herbst", lambda r: r["way"][2], lambda k: ["Deich (Deichmühle)", "Speicherweg (Stadtfreund)"][k])
    rand(R, "Weg im Winter", lambda r: r["way"][3], lambda k: ["steile Vorhut", "Waldweg"][k])
    rand(R, "Bau nach dem Hauptmann (wenn besiegt)", lambda r: r["bau1"], lambda k: ["Speicher, sonst Lehrfeuer", "Lehrfeuer"][k])
    rand(R, "Bau nach den Raubrittern (wenn beide besiegt)", lambda r: r["bau2"], lambda k: ["Küche", "Gerberei"][k])
    print("### Was bringt ein dauerhafter Gewinn über das Jahr? (Jahre, die das Kapitel des Gewinns überstanden haben)\n")
    z = []
    for name, flag, kap in (("Fährhaus", "Fährhaus", 0), ("Hauptmann besiegt (Haus)", "Hauptmann", 0), ("Sägewerk", "Sägewerk", 1), ("Tanzboden (Karawane)", "Karawane", 1), ("beide Rittergruppen (Haus)", None, 1),
                            ("Heilhaus", "Heilhaus", 2), ("Gestrandete aufgenommen", "Gestrandete", 2), ("Deichmühle", "Deichmühle", 2), ("Belagerung abgewehrt", "Belagerung", 2), ("Tor gehalten", "Tor", 2)):
        x = [r for r in R if r["ende"] > kap]
        f = (lambda r: r["g"]("Ritter1") and r["g"]("Ritter2")) if flag is None else (lambda r, flag=flag: r["g"](flag))
        mit = [r for r in x if f(r)]; ohne = [r for r in x if not f(r)]
        if not mit or not ohne: continue
        z.append([name, pct(len(mit) / len(x)), rate(mit), rate(ohne), f"{100 * (mw(r['ok'] for r in mit) - mw(r['ok'] for r in ohne)):+.0f}"])
    tab(["Gewinn", "erreicht in", "Jahr geschafft mit", "ohne", "Unterschied (Punkte)"], z)
    print("Vorsicht: Das ist kein Experiment. Wer einen Gewinn erreicht, hatte meist auch sonst das stärkere Dorf.\n")
    print("### Häuser am Jahresende\n")
    z = []
    for h in range(10):
        x = [r for r in R if r["hs"] >> h & 1]
        if x: z.append([HN[h], pct(len(x) / len(R)), rate(x), rate([r for r in R if not r["hs"] >> h & 1])])
    tab(["Haus", "im Dorf in", "Jahr geschafft mit", "ohne"], z)
    print("### Wechselwirkungen\n")
    z = []
    for p2 in "IUS":
        for w in (0, 1):
            x = [r for r in R if r["p2"] == p2 and r["way"][2] == w]; z.append([N[p2], ["Deich", "Speicherweg"][w], len(x), rate(x)])
    tab(["Zweite Startwahl", "Weg im Herbst", "Jahre", "Jahr geschafft"], z)
    z = []
    for pol in range(3):
        for hof in range(3):
            x = [r for r in R if r["pol"] == pol and r["hof"] == hof]; z.append([["niemand", "dazunehmen", "ersetzen"][pol], ["Speicher", "Brunnen", "Scheune"][hof], len(x), rate(x), f"{mw(r['wh'] for r in x):.1f}"])
    tab(["Zuzug", "Hof", "Jahre", "Jahr geschafft", "Hungerwunden"], z)
    # Gründungen
    g = defaultdict(list)
    for r in R: g[(r["hof"], r["p1"], r["p2"])].append(r["ok"])
    w = sorted(g.items(), key=lambda t: mw(t[1]))
    nm = lambda k: f"{['Speicher', 'Brunnen', 'Scheune'][k[0]]}, {N[k[1]]}, {N[k[2]]}"
    print(f"**Gründungen:** schwächste {nm(w[0][0])} mit {100 * mw(w[0][1]):.0f} % (n={len(w[0][1])}), stärkste {nm(w[-1][0])} mit {100 * mw(w[-1][1]):.0f} % (n={len(w[-1][1])}). Spanne über alle 27: {100 * mw(w[0][1]):.0f} bis {100 * mw(w[-1][1]):.0f} %.\n")
    if of:
        Q = lies(of); ids = {r["i"] for r in Q}
        P = [r for r in R if r["i"] in ids]
        print("## Gegenprobe ohne Feuerplatz (dieselben Dörfer und Startwerte)\n")
        z = []
        for p in PL + ("alle",):
            x = [r for r in P if p == "alle" or r["plan"] == p]; y = [r for r in Q if p == "alle" or r["plan"] == p]
            z.append([p, len(x), rate(x), rate(y), f"{mw(r['tote'] for r in x):.1f}", f"{mw(r['tote'] for r in y):.1f}"] + [f"{100 * mw(r['ende'] > k for r in x):.0f} / {100 * mw(r['ende'] > k for r in y):.0f}" for k in range(4)])
        tab(["Plan", "Jahre", "geschafft mit Feuer", "ohne Feuer", "Tote mit", "Tote ohne"] + [f"{k} überstanden mit / ohne" for k in KAP], z)
