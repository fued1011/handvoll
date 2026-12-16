"""Entwurf 12. Python 3.10+. Vollständige Suche im beschriebenen Tagesmodell."""
from itertools import combinations, product

WERTE = dict(K=(2,1), T=(1,2), H=(2,2), F=(3,0),
             U=(1,1), I=(3,1), R=(2,1), O=(1,1))
BAUTEN = ("-", "G", "K", "T", "D", "GK", "GT", "KT", "GD", "KD", "TD")


def spiele(hand, tisch, bauten, schwelle=3, einzeln=False):
    erfolg = {}

    def zug(karten, rest, aktionen, essen, frei, pfad, leute):
        if pfad and pfad[0] in erfolg:
            return
        if not any(rest):
            erfolg.setdefault(pfad[0], pfad)
            return
        if "D" in frei and len(leute) >= schwelle:
            for i, offen in enumerate(rest):
                if not offen:
                    continue
                hilfe = len(leute) if einzeln else sum(wert(p, i) for p in leute)
                if hilfe:
                    neu = list(rest)
                    neu[i] = max(0, offen - hilfe)
                    zug(karten, neu, aktionen, essen, frei.replace("D",""),
                        pfad + ("D"+"GAZ"[i],), leute)
        for p in karten:
            for i, offen in enumerate(rest):
                if not offen:
                    continue
                kosten = int(not (p == "U" and i == 0))
                topf = "T" in frei and p in "KT" and p not in leute and essen >= 2
                if kosten > aktionen and not topf:
                    continue
                kraft = wert(p, i)
                if p == "F" and i == 0 and rest[0] < tisch[0]:
                    kraft *= 2
                if pfad and pfad[-1-int(pfad[-1][0] == "D")][0] == "H":
                    kraft *= 2
                neu = list(rest)
                neu[i] = max(0, offen - kraft)
                ende = neu[i] == 0
                kueche = ende and i == 1 and "K" in frei
                vorrat = essen + (min(kraft, offen) if i == 1 else 0)
                if ende and i == 0:
                    vorrat += 1 + 3 * (p == "I")
                    if "G" in frei:
                        neu[2] = max(0, neu[2] - (kraft - offen))
                neue_hand = karten.replace(p,"") + (p if kueche else "")
                uebrig = frei.replace("K","") if kueche else frei
                for bezahlen in ([False, True] if topf else [False]):
                    if not bezahlen and kosten > aktionen:
                        continue
                    ap = aktionen - kosten + bezahlen + kueche + (ende and p == "O")
                    zug(neue_hand, neu, ap, vorrat - 2*bezahlen,
                        uebrig.replace("T","") if bezahlen else uebrig,
                        pfad + (p+"GAZ"[i]+("*" if bezahlen else ""),), leute | {p})

    zug(hand, tisch, 3, 0, bauten, (), set())
    return erfolg


def wert(p, i):
    return max(WERTE[p]) if i == 2 else WERTE[p][i]


def messen():
    faelle = [("".join(h), t) for h in combinations(WERTE,5)
              for t in product((5,9,13),(2,4),(3,5))]
    gut = {}
    for b in BAUTEN:
        gut[b] = {fall: w for fall in faelle if (w := spiele(*fall,b))}
        print(b, len(gut[b]))
    print("D4", sum(bool(spiele(*fall,"D",4)) for fall in faelle))
    klein = {fall for fall in faelle if spiele(*fall,"D",einzeln=True)}
    print("Ein Punkt", len(klein), "allein",len(klein-set(gut["G"])-set(gut["K"])-set(gut["T"])))
    for b in "GKT":
        print(b, "ohne kleine Glocke", len(gut[b].keys()-klein))
    for b in "GKTD":
        eigen = set(gut[b]) - set(gut["-"])
        for c in "GKTD".replace(b,""):
            eigen -= set(gut[c])
        print("exklusiv", b, len(eigen))
        for fall in sorted(eigen)[:2]:
            print(fall, min(gut[b][fall].values()))
    for a,b in combinations("GKTD",2):
        beide = gut[a].keys() & gut[b].keys()
        anders = [fall for fall in sorted(beide)
                  if not {x[:2] for x in gut[a][fall]} & {x[:2] for x in gut[b][fall]}]
        print(a+b, len(beide), len(anders), len(gut[a+b].keys()-gut[a].keys()-gut[b].keys()))
        if anders:
            fall = anders[0]
            print(fall, min(gut[a][fall].values()), min(gut[b][fall].values()))


if __name__ == "__main__":
    winter = ("KTHFU", (13,4,5))
    assert not spiele(*winter,"K") and not spiele(*winter,"T")
    assert spiele(*winter,"KT")
    probe = ("KHFIR",(9,2,5))
    assert "IG" in spiele(*probe,"G") and "HA" in spiele(*probe,"K")
    messen()
