"""Entwurfsrunde 11. Python 3.10+, keine Godot-Simulation."""
from itertools import combinations
from collections import Counter

# Knecht, Tagelöhnerin, Hedda, Falk, Kuno, Ilse, Berta, Ottilie
WERTE = dict(K=(2,1), T=(1,2), H=(2,2), F=(3,0),
             U=(1,1), I=(3,1), B=(0,2), O=(1,1))


def spielen(hand, tisch):
    # Auch kostenlose Einsätze zählen. Das Paar aus Person und Ziel bestimmt den Zug.
    gut = {art: set() for art in ("frei", "pluenderer", "flut", "treiber", "pferde")}

    def zug(karten, rest, aktionen, pfad, arten):
        if not any(rest):
            for art in arten:
                gut[art].add(pfad)
            return
        vorher = pfad[-1][0] if pfad else ""
        for p in karten:
            for i, offen in enumerate(rest):
                preis = int(not (p == "U" and i == 0))
                if not offen or aktionen < preis:
                    continue
                wert = WERTE[p][int(i > 0)]
                if p == "F" and i == 0 and any(x[1] == "G" for x in pfad):
                    wert *= 2
                if vorher == "H":
                    wert *= 2
                neu = list(rest)
                neu[i] = max(0, offen - wert)
                aktiv = arten
                if i == 0 and not neu[0] and neu[2]:
                    aktiv = aktiv - {"pferde"}
                if not aktiv:
                    continue
                if len(pfad) == 1 and neu[0]:
                    if neu[1] == tisch[1] or neu[2] == tisch[2]:
                        aktiv = aktiv - {"pluenderer"}
                    if neu[1] and neu[2]:
                        aktiv = aktiv - {"flut"}
                    if (neu[1] or neu[2]) and not (i == 0 and pfad[0][1] == "G"):
                        aktiv = aktiv - {"treiber"}
                hand_neu = karten.replace(p, "") + (vorher if p == "B" else "")
                erstattung = int(p == "O" and neu[i] == 0)
                zug(hand_neu, neu, aktionen - preis + erstattung,
                    pfad + (p + "GAS"[i],), aktiv)

    zug(hand, tisch, 4, (), set(gut))
    return gut


def messen():
    gesamt = Counter()
    wahl = {}
    basis = {}
    for g in (4, 6, 8):
        for a in (2, 3, 4):
            tisch = (g, a, a)
            n = Counter()
            alle = {}
            for h in combinations(WERTE, 5):
                hand = "".join(h)
                frei, pl, fl, tr, pf = spielen(hand, tisch).values()
                alle[hand] = pl, tr
                basis[tisch,hand] = bool(frei)
                assert (pl | fl | tr | pf) <= frei
                for name, wege in zip("RPFTS", (frei, pl, fl, tr, pf)):
                    n[name] += bool(wege)
                for name, andere in (("F", fl), ("T", tr), ("S", pf)):
                    if not pl or not andere:
                        continue
                    n["P+" + name] += 1
                    n["ganz_" + name] += not (pl & andere)
                    for k in (1, 2):
                        n[str(k)+name] += not ({x[:k] for x in pl} & {x[:k] for x in andere})
            wahl[tisch] = alle
            for h,(p,t) in alle.items():
                if p and not t:
                    partner = next((j for j,(q,u) in alle.items()
                                    if u and not q and len(set(h) & set(j)) == 4), None)
                    if partner:
                        print("Wahl", tisch, h, min(p), partner, min(alle[partner][1]))
                        break
            gesamt.update(n)
            print(tisch, *(n[k] for k in ("R","P","F","T","S","P+T","2T","ganz_T")))
    print(dict(gesamt))
    assert gesamt["P+T"] == 216 and gesamt["1T"] == 8
    for links,rechts in [((4,4,4),(8,2,2)), ((4,3,3),(6,2,2))]:
        a = {h:p for h,(p,_) in wahl[links].items() if p}
        b = {h:t for h,(_,t) in wahl[rechts].items() if t}
        paare = [(h,j) for h in sorted(a.keys()-b.keys()) for j in sorted(b.keys()-a.keys())
                 if len(set(h) & set(j)) == 4]
        print(links, rechts, len(a.keys()-b.keys()), len(b.keys()-a.keys()), len(paare))
        print("Auch ohne Vorhaben", sum(not basis[rechts,h] and not basis[links,j] for h,j in paare))
        for h,j in paare[:5]:
            print(h, min(a[h]), j, min(b[j]))


if __name__ == "__main__":
    messen()
    for h in ("KTHBO", "KTFBO", "KTHUB"):
        for t in ((4,4,4),(8,2,2)):
            print(h, t, {k: len(v) for k,v in spielen(h,t).items()})
    assert ("HA","BS","HA","KG") in spielen("KTHBO",(4,4,4))["pluenderer"]
    assert ("BA","TS","KG","FG") in spielen("KTFBO",(8,2,2))["treiber"]
    beispiel = spielen("KTHUB", (4,4,4))
    assert ("HA","TS","KG","UG","BA","UG") in beispiel["pluenderer"]
    assert ("KG","UG","BA","HA","TS","UG") in beispiel["treiber"]
    assert not {p[0] for p in beispiel["pluenderer"]} & {p[0] for p in beispiel["treiber"]}
