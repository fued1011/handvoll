"""Papierprobe. Python 3.10+, keine Godot-Simulation."""
from itertools import combinations_with_replacement, product
from functools import lru_cache
from collections import Counter

# Knecht, Tagelöhnerin, Hedda, Falk, Kuno, Ilse, Berta, Marit
werte = dict(K=(2,1), T=(1,2), H=(2,2), F=(3,0), U=(1,1),
             I=(3,1), B=(0,2), M=(1,2))

@lru_cache(None)
def weg(hand, g, a, aktionen=3, vorher="", besetzt=False, gast="IB", bonus=False):
    if g == a == 0:
        return None if bonus else ()
    for p in sorted(set(hand)):
        for ziel, rest in enumerate((g, a)):
            kosten = int(p != "U" or ziel != 0)
            if not rest or kosten > aktionen:
                continue
            wert = werte[p][ziel] * (2 if vorher == "H" else 1)
            if p == "F" and ziel == 0 and besetzt:
                wert *= 2
            neu = hand.replace(p, "", 1) + (vorher if p == "B" else "")
            for besuch in (gast if p == "M" and gast else "-"):
                zusatz = besuch if p == "M" and besuch != "-" else ""
                folge = weg("".join(sorted(neu + zusatz)),
                            max(0, g-wert) if ziel == 0 else g,
                            max(0, a-wert) if ziel == 1 else a,
                            aktionen-kosten, p, besetzt or ziel == 0,
                            "" if p == "M" else gast,
                            bonus and not (p == "I" and ziel == 0 and wert >= g))
                if folge is not None:
                    return (p + "GA"[ziel] + zusatz,) + folge
    return None

def probe(hand, g, a, gast="IB", bonus=False):
    return {p: w for p in "IBM" if (w := weg("".join(sorted(hand+p)), g, a,
                                            gast=gast if p == "M" else "", bonus=bonus)) is not None}

def messen():
    haende = ["".join(h) for h in combinations_with_replacement("KTHFU", 4)
              if all(h.count(p) <= 1 for p in "HFU")]
    zahlen = Counter()
    essen = Counter()
    beispiele = {}
    for g, a in product(range(1, 17), range(1, 7)):
        for h in haende:
            ergebnis = probe(h,g,a)
            satt = probe(h,g,a,bonus=True)
            assert satt.keys() <= ergebnis.keys()
            essen["".join(satt) or "-"] += 1
            sieger = "".join(ergebnis)
            zahlen[sieger or "-"] += 1
            if len(sieger) == 1:
                beispiele.setdefault((g,a), {}).setdefault(sieger, []).append((h,ergebnis[sieger]))
            if sieger == "M":
                for gast in ("I","B",""):
                    zahlen["Gast "+gast] += int("M" in probe(h,g,a,gast))
        weg.cache_clear()
    print(len(haende), zahlen, essen)
    for t, auswahl in beispiele.items():
        if len(auswahl) == 3:
            print(t, {k:v[:2] for k,v in auswahl.items()})
    return beispiele

if __name__ == "__main__":
    messen()
    assert set(probe("KKHF", 15, 2)) == {"I"}
    assert set(probe("KKFU", 13, 2)) == {"B"}
    for h, gast in [("KKKH", "I"), ("KKFU", "B")]:
        assert set(probe(h, 6, 4)) == {"M"}
        assert "M" not in probe(h, 6, 4, "IB".replace(gast, ""))
    assert set(probe("KKFU", 9, 2, bonus=True)) == {"M"}
    assert "M" in probe("KKFU", 9, 2, "")
